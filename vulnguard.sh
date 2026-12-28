#!/bin/bash
# VulnGuard: check installed Kali packages against CISA KEV.
set -o pipefail
shopt -s lastpipe   # Keep variables set by the final loop in a pipeline.
umask 077
export LC_ALL=C
VERSION="0.2.0"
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
        "Reports are saved in ~/VulnGuard/reports/."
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
for tool in grep dpkg-query curl jq; do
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
