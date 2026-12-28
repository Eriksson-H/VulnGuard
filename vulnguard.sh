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

# Main

# Validate number of arguments
if [[ $# -gt 1 ]]; then
    echo "Error: Expected at most one argument." >&2
    echo "Use --help for usage information." >&2
    exit 2
fi

# Preserve existing default behavior
if [[ $# -eq 0 ]]; then
    printf 'Welcome to %s!\n' "$SCRIPT_NAME" || exit 1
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
