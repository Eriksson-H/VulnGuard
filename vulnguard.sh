#!/bin/bash
# VulnGuard: Compare installed dpkg packages against CISA KEV.

# Script can find errors in a pipeline.
# This prevent success if curl "$URL" fails and | jq succeds and shows exitcode 1.
set -o pipefail

# Keep the results from loops after a pipe. See dpkg-query -W -f="$format" |.
shopt -s lastpipe 

# security implementation for future script that create files.
umask 077 # Restrict access to new files and directories to the owner.
# Using same rules for text processing regardless of system language eg.spanish.
export LC_ALL=C

# Variabels 
VERSION="0.2.0"
MAX_CATALOG_AGE_DAYS=30 # Age warning of the CISA KEV .json catalog (URL).
URL="https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json"

# Function fail.
fail() {
    printf 'Error: %s\n' "$1" >&2 # Fetching error from arguments from "fail".
    exit "${2:-1}" # Use the exit 1 if the other argument is missing/empty.
}

# Function show version, displays the current script version.
show_version() {
    printf 'VulnGuard v%s\n' "$VERSION" # fetching variabel version if function is used.
}

# function show help, dispays the text after "printf".
show_help() {
    # If function show_version fails. The script sends it back to the sender.
    show_version || return 1
    # %s Placeholder for the text below.
    printf '%s\n' "Usage: ./vulnguard.sh [OPTION]" \
        "  --help       Display help" \
        "  --version    Display version" \
        "Run without options to start the scan." \
        "Reports are saved in reports/ next to vulnguard.sh."
}

# Allow max one command-line argument.
(( $# <= 1 )) || fail "Expected at most one argument. Use --help." 2
# Check if the user provided one argument.
if (( $# == 1 )); then
    # Check which option the user provided.
    case "$1" in
        --help) show_help || exit 1 ;;
        --version) show_version || exit 1 ;;
        *) fail "Unknown argument. Use --help." 2 ;;
    esac
    exit 0
fi

# Verify that the operating system is Kali Linux.
[[ -r /etc/os-release ]] || fail "Cannot read operating system information."
# Check if command grep is installed.
command -v grep >/dev/null || fail "Missing command: grep"
# Check if righ OS is being used.
grep -Eq "^ID=(kali|\"kali\"|'kali')$" /etc/os-release || fail "Kali Linux is required."

# Check that all remaining required commands are available.
for tool in dpkg-query curl jq realpath mkdir stat mktemp; do
    command -v "$tool" >/dev/null || fail "Missing command: $tool"
done

# If script is starting scan, this message will appear. 
echo "Welcome to VulnGuard, starting scan..." || exit 1

# Collect and count installed packages using an associative array.
# Use package names as keys to store architecture and version information.
declare -A packages=()
count=0
# Variabel for later in this order.
format="\${db:Status-Status}\t\${Package}\t\${Architecture}\t\${Version}\n"
# Fetch information from package database. Here is shopt -s lastpipe implemented.
dpkg-query -W -f="$format" |
# While because there is more than one package to read.
while IFS=$'\t' read -r status name arch version; do
    # Skip packages that are not installed.
    [[ $status == installed ]] || continue
    # Validate package names, architectures and version before sorting them.
    [[ $name =~ ^[a-z0-9][a-z0-9+.-]+$ && $arch =~ ^[a-z0-9-]+$ &&
       $version =~ ^[A-Za-z0-9.+:~_-]+$ ]] || fail "Invalid package record."
    # Keep all installed architectures and versions for each package.
    packages[$name]+=" $arch=$version"
    # Count each installed package record.
    (( count += 1 ))
# Stop the scan if package collection fails.
done || fail "Cannot read installed packages."
# Stop the scan if no installed packages were found.
(( count > 0 )) || fail "No installed packages found."

# Download the CISA KEV catalog over HTTPS with time and size limits.
# Group product names so a name shared by multiple vendors can be skipped.
# Validate the KEV catalog, check its age and prepare vulnerability data for local matching.
catalog=$(curl -qfsS --proto '=https' --connect-timeout 10 --max-time 60 \
    --max-filesize 20971520 "$URL" |
    jq -ser --argjson max_days "$MAX_CATALOG_AGE_DAYS" '
        def safe: type == "string" and test("\\S") and
            (test("[[:cntrl:]\u007f-\u009f\u202a-\u202e\u2066-\u2069]") | not);
        # Remove leading and trailing whitespace and convert names to lowercase.
        def key: gsub("^\\s+|\\s+$"; "") | ascii_downcase;
        # Require exactly one JSON document and extract its contents.
        select(length == 1) | .[0] |
        # Separate the date and time from fractional seconds.
        (.dateReleased | capture("\\A(?<seconds>[0-9T:-]+)(?<fraction>\\.[0-9]+)?Z\\z")) as $date |
        ($date.seconds + "Z") as $utc |
        # Convert the release date to Unix time.
        ($utc | fromdateiso8601) as $released |
        # Verify that the release date is valid.
        select(($released | todateiso8601) == $utc) |
        # Convert fractional seconds to a number, defaulting to zero.
        ("0" + ($date.fraction // "") | tonumber) as $fraction |
        # Calculate the catalog age in seconds.
        (now - ($released + $fraction)) as $age |
        # Reject release dates in the future.
        select($age >= 0) |
        # Verify that the catalog is not empty and the vulnerability count matches.
        select((.vulnerabilities | type == "array") and
               .count > 0 and .count == (.vulnerabilities | length)) |
        # Validate product names, vendors and CVE IDs in all vulnerability records.
        select(all(.vulnerabilities[]; (.product | safe) and
            (.vendorProject | safe) and (.cveID | safe and test("^CVE-[0-9]{4}-[0-9]{4,}$")))) |
        # Output the release date and whether the catalog is older than 30 days.
        ([.dateReleased, ($age > $max_days * 86400)] | @tsv),
        # Group vulnerabilities by product name.
        (.vulnerabilities | group_by(.product | key)[] |
            # Count unique vendors for each product.
            (map(.vendorProject | key) | unique | length) as $vendors |
            # Extract and format vulnerability details for matching.
            .[] | [(.product | key), (.vendorProject | gsub("^\\s+|\\s+$"; "")), $vendors, .cveID,
                   (.vulnerabilityName | if safe then . else "Title unavailable" end)] | @tsv)
    # Hiding jq error messages.
    ' 2>/dev/null) || fail "Could not download or validate CISA KEV."

# Read the catalog release date and age warning flag.
IFS=$'\t' read -r catalog_date outdated <<< "${catalog%%$'\n'*}" ||
    fail "Cannot read CISA KEV release date."
# Remove catalog metadata before matching.
catalog="${catalog#*$'\n'}"

# Warn the user if the catalog is outdated and continue the scan.
if [[ $outdated == true ]]; then
    printf 'Warning: CISA KEV catalog is older than %s days (released %s). Continuing scan.\n' \
        "$MAX_CATALOG_AGE_DAYS" "$catalog_date" >&2
fi

# Track unique package/CVE matches and prepare the report output.
declare -A seen=()
matches=""
printf '%s\n' "$catalog" |
# Read and process one vulnerability record at a time.
while IFS=$'\t' read -r product vendor vendors cve title; do
    # Reset the list of possible package names for each vulnerability.
    candidates=()
    # Add valid product names associated with a single vendor.
    if [[ $vendors == 1 && $product =~ ^[a-z0-9][a-z0-9+.-]+$ ]]; then
        candidates+=("$product")
    fi
    # Handle products with different package names in Kali Linux.
    case "${vendor,,}:$product" in
        mozilla:firefox) candidates+=(firefox-esr) ;;
        "apache:http server") candidates+=(apache2) ;;
    esac
    # Check each possible package name.
    for name in "${candidates[@]}"; do
        # Skip missing packages and duplicate matches.
        [[ -n ${packages[$name]:-} && -z ${seen[$name:$cve]:-} ]] || continue
        # Mark this package and CVE combination as seen.
        seen[$name:$cve]=1
        # Append the match and package details to the report output.
        matches+="$name${packages[$name]} | $vendor $product | $cve | $title"$'\n'
    done
done || fail "Product matching failed."

# Inform the user if no potential matches were found.
if [[ -z $matches ]]; then
    matches="No potential product matches found."
fi

# Build the report with scan results and security limitations.
printf -v report '%s\n' "VulnGuard v$VERSION | Kali Linux | CISA KEV" \
    "Catalog released: $catalog_date" \
    "Installed packages: $count" "Potential package/CVE matches: ${#seen[@]}" \
    "" "$matches" "Only dpkg packages were checked. Name differences can hide matches." \
    "Verify versions and patches with the vendor. Zero matches do not guarantee safety."

# Display results before saving the report.
printf '%s' "$report" || fail "Cannot display results."

# Get the absolute path to the script.
script_path=$(realpath -e -- "${BASH_SOURCE[0]}") || fail "Cannot locate script."
# Set the report directory next to the script.
dir="${script_path%/*}/reports"

# Create a private report directory if it does not exist.
[[ -e $dir ]] || mkdir -m 700 -- "$dir" || fail "Cannot create report directory."
# Verify directory ownership, permissions and symbolic link status.
[[ -d $dir && ! -L $dir && -O $dir && $(stat -c %a -- "$dir") == 700 ]] ||
    fail "Report directory must be private (700) and owned by you."

# Create a unique report file with private permissions.
file=$(mktemp -- "$dir/vulnguard-XXXXXXXXXX.txt") || fail "Cannot create report."
# Save the scan results to the report file.
printf '%s' "$report" > "$file" || fail "Write failed. The report may be incomplete."
# Display the saved report location.
printf 'Report saved to %q\n' "$file" || exit 1
