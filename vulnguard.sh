#!/bin/bash
# VulnGuard: check installed Kali packages against CISA KEV.
set -o pipefail
shopt -s lastpipe   # Keep variables set by the final loop in a pipeline.
umask 077
export LC_ALL=C
VERSION="0.2.0"
MAX_CATALOG_AGE_DAYS=30
URL="https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json"

fail() {
    printf 'Error: %s\n' "$1" >&2
    exit "${2:-1}"
}

show_version() {
    printf 'VulnGuard v%s\n' "$VERSION"
}

show_help() {
    show_version || return 1
    printf '%s\n' "Usage: ./vulnguard.sh [OPTION]" \
        "  --help       Display help" \
        "  --version    Display version" \
        "Run without options to check Kali packages against CISA KEV." \
        "Reports are saved in reports/ next to vulnguard.sh."
}

# Options work offline, even if the scan tools are missing.
(( $# <= 1 )) || fail "Expected at most one argument. Use --help." 2
if (( $# == 1 )); then
    case "$1" in
        --help) show_help || exit 1 ;;
        --version) show_version || exit 1 ;;
        *) fail "Unknown argument. Use --help." 2 ;;
    esac
    exit 0
fi

echo "Welcome to VulnGuard!" || exit 1
for tool in grep dpkg-query curl jq realpath mkdir stat mktemp; do
    command -v "$tool" >/dev/null || fail "Missing command: $tool"
done
[[ -r /etc/os-release ]] || fail "Cannot read operating system information."
grep -Eq "^ID=(kali|\"kali\"|'kali')$" /etc/os-release || fail "Kali Linux is required."

# Index installed packages by name. Keep each architecture and version.
declare -A packages=()
count=0
format="\${db:Status-Status}\t\${Package}\t\${Architecture}\t\${Version}\n"
dpkg-query -W -f="$format" |
while IFS=$'\t' read -r status name arch version; do
    [[ $status == installed ]] || continue
    [[ $name =~ ^[a-z0-9][a-z0-9+.-]+$ && $arch =~ ^[a-z0-9-]+$ &&
       $version =~ ^[A-Za-z0-9.+:~_-]+$ ]] || fail "Invalid package record."
    packages[$name]+=" $arch=$version"
    (( count += 1 ))
done || fail "Cannot read installed packages."
(( count > 0 )) || fail "No installed packages found."

# Only the public catalog is requested. Send the response directly to jq.
# Group product names so a name shared by multiple vendors can be skipped.
catalog=$(curl -qfsS --proto '=https' --connect-timeout 10 --max-time 60 \
    --max-filesize 20971520 "$URL" |
    jq -ser --argjson max_days "$MAX_CATALOG_AGE_DAYS" '
        def safe: type == "string" and test("\\S") and
            (test("[[:cntrl:]\u007f-\u009f\u202a-\u202e\u2066-\u2069]") | not);
        def key: gsub("^\\s+|\\s+$"; "") | ascii_downcase;
        select(length == 1) | .[0] |
        # Parse UTC seconds separately because fromdateiso8601 rejects fractions.
        (.dateReleased | capture("\\A(?<seconds>[0-9T:-]+)(?<fraction>\\.[0-9]+)?Z\\z")) as $date |
        ($date.seconds + "Z") as $utc |
        ($utc | fromdateiso8601) as $released |
        # Reject invalid calendar dates that the parser normalizes.
        select(($released | todateiso8601) == $utc) |
        ("0" + ($date.fraction // "") | tonumber) as $fraction |
        (now - ($released + $fraction)) as $age |
        select($age >= 0) |
        select((.vulnerabilities | type == "array") and
               .count > 0 and .count == (.vulnerabilities | length)) |
        select(all(.vulnerabilities[]; (.product | safe) and
            (.vendorProject | safe) and (.cveID | safe and test("^CVE-[0-9]{4}-[0-9]{4,}$")))) |
        ([.dateReleased, ($age > $max_days * 86400)] | @tsv),
        (.vulnerabilities | group_by(.product | key)[] |
            (map(.vendorProject | key) | unique | length) as $vendors |
            .[] | [(.product | key), .vendorProject, $vendors, .cveID,
                   (.vulnerabilityName | if safe then . else "Title unavailable" end)] | @tsv)
    ' 2>/dev/null) || fail "Could not download or validate CISA KEV."

# The first line contains catalog metadata, followed by vulnerability records.
IFS=$'\t' read -r catalog_date outdated <<< "${catalog%%$'\n'*}" ||
    fail "Cannot read CISA KEV release date."
catalog="${catalog#*$'\n'}"
if [[ $outdated == true ]]; then
    printf 'Warning: CISA KEV catalog is older than %s days (released %s). Continuing scan.\n' \
        "$MAX_CATALOG_AGE_DAYS" "$catalog_date" >&2
fi

# Compare whole names locally. A name match cannot confirm an affected version.
declare -A seen=()
matches=""
printf '%s\n' "$catalog" |
while IFS=$'\t' read -r product vendor vendors cve title; do
    candidates=()
    if [[ $vendors == 1 && $product =~ ^[a-z0-9][a-z0-9+.-]+$ ]]; then
        candidates+=("$product")
    fi
    case "${vendor,,}:$product" in
        mozilla:firefox) candidates+=(firefox-esr) ;;
        "apache:http server") candidates+=(apache2) ;;
    esac
    for name in "${candidates[@]}"; do
        [[ -n ${packages[$name]:-} && -z ${seen[$name:$cve]:-} ]] || continue
        seen[$name:$cve]=1
        matches+="$name${packages[$name]} | $vendor $product | $cve | $title"$'\n'
    done
done || fail "Product matching failed."

# Print results first so they remain visible even if saving fails.
if [[ -z $matches ]]; then
    matches="No potential product matches found."
fi
printf -v report '%s\n' "VulnGuard v$VERSION | Kali Linux | CISA KEV" \
    "Catalog released: $catalog_date" \
    "Installed packages: $count" "Potential package/CVE matches: ${#seen[@]}" \
    "" "$matches" "Only dpkg packages were checked. Name differences can hide matches." \
    "Verify versions and patches with the vendor. Zero matches do not guarantee safety."
printf '%s' "$report" || fail "Cannot display results."

# Create a private report directory next to the script.
script_path=$(realpath -e -- "${BASH_SOURCE[0]}") || fail "Cannot locate script."
dir="${script_path%/*}/reports"

[[ -e $dir ]] || mkdir -m 700 -- "$dir" || fail "Cannot create report directory."
[[ -d $dir && ! -L $dir && -O $dir && $(stat -c %a -- "$dir") == 700 ]] ||
    fail "Report directory must be private (700) and owned by you."

file=$(mktemp -- "$dir/vulnguard-XXXXXXXXXX.txt") || fail "Cannot create report."
printf '%s' "$report" > "$file" || fail "Write failed. The report may be incomplete."
printf 'Report saved to %q\n' "$file" || exit 1
