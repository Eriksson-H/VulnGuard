#!/bin/bash

# Script information
SCRIPT_NAME="VulnGuard"
VERSION="0.1.0"

# Display script version
show_version() {
    printf '%s v%s\n' "$SCRIPT_NAME" "$VERSION"
}

# Display help information
show_help() {
    show_version || return 1
    printf '%s\n' \
        "" \
        "A Bash-based vulnerability lookup tool." \
        "" \
        "Usage: ./vulnguard.sh [OPTION]" \
        "" \
        "Options:" \
        "  --help       Display help information" \
        "  --version    Display script version" \
        "" \
        "Without arguments, display a welcome message." \
        ""
}

# Display error message and exit
fail() {
    printf 'Error: %s\n' "$1" >&2
    exit "${2:-1}"
}

# Check required commands
require_commands() {
    local tool
    for tool in "$@"; do
        command -v "$tool" >/dev/null || fail "Missing command: $tool"
    done
}

# Verify operating system
check_environment() {
    local line
    [[ -r /etc/os-release ]] || fail "Cannot read operating system information."

    while IFS= read -r line; do
        case $line in
            ID=kali|'ID="kali"'|"ID='kali'") return 0 ;;
        esac
    done < /etc/os-release

    fail "This version supports Kali Linux only."
}

# Main

# Validate number of arguments
if [[ $# -gt 1 ]]; then
    echo "Error: Expected at most one argument." >&2
    echo "Use --help for usage information." >&2
    exit 2
fi

# Check the scan environment
if [[ $# -eq 0 ]]; then
    printf 'Welcome to %s!\n' "$SCRIPT_NAME" || exit 1
    check_environment
    require_commands dpkg-query curl jq mktemp rm cat
    exit 0
fi

# Handle command-line options
case "$1" in
    --help)
        show_help || exit 1
        exit 0
        ;;
    --version)
        show_version || exit 1
        exit 0
        ;;
    *)
        echo "Error: Unknown argument." >&2
        echo "Use --help for usage information." >&2
        exit 2
        ;;
esac
