#!/bin/bash

# Script information
SCRIPT_NAME="VulnGuard"
VERSION="0.1.0"

echo $1

# Display script version
show_version() {
    echo "$SCRIPT_NAME v$VERSION"
}

# Display help information
show_help() {
    show_version
    echo ""
    echo "A Bash-based vulnerability lookup tool."
    echo ""
    echo "Usage: ./vulnguard.sh [OPTION]"
    echo ""
    echo "Options:"
    echo "  --help       Display help information"
    echo "  --version    Display script version"
    echo ""
    echo "Without arguments, display a welcome message."
    echo ""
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
    echo "Welcome to $SCRIPT_NAME!"
    exit 0
fi

# Handle command-line options
case "$1" in
    --help)
        show_help
        exit 0
        ;;
    --version)
        show_version
        exit 0
        ;;
    *)
        echo "Error: Unknown argument: $1" >&2
        echo "Use --help for usage information." >&2
        exit 2
        ;;
esac
