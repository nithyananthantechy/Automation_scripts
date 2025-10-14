#!/bin/bash

# Main CLI Interface for Shell Projects

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# Try to source colors, but don't fail if not available
if [[ -f "$SCRIPT_DIR/src/core/lib/colors.sh" ]]; then
    source "$SCRIPT_DIR/src/core/lib/colors.sh"
else
    # Fallback colors if file doesn't exist
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[1;33m'
    BLUE='\033[0;34m'
    NC='\033[0m'
fi

show_banner() {
    echo -e "${GREEN}"
    echo "╔══════════════════════════════════════════╗"
    echo "║           SHELL PROJECTS FRAMEWORK       ║"
    echo "║         Automation • Monitoring • Security ║"
    echo "╚══════════════════════════════════════════╝"
    echo -e "${NC}"
}

show_help() {
    echo "Usage: $0 [CATEGORY] [COMMAND] [OPTIONS]"
    echo ""
    echo "Categories:"
    echo "  monitor    System monitoring and performance"
    echo "  security   Security scanning and assessment"
    echo "  automate   Automation and task scheduling"
    echo "  network    Network analysis and monitoring"
    echo "  --help     Show this help message"
    echo "  --version  Show version information"
    echo ""
    echo "Examples:"
    echo "  $0 monitor system start"
    echo "  $0 security scan /home"
    echo "  $0 automate backup create"
    echo ""
    echo "Run '$0 [CATEGORY] --help' for category-specific help"
}

main() {
    case "${1:-}" in
        monitor)
            "$SCRIPT_DIR/src/cli/monitor.sh" "${@:2}"
            ;;
        security)
            "$SCRIPT_DIR/src/cli/scan.sh" "${@:2}"
            ;;
        automate)
            "$SCRIPT_DIR/src/cli/automate.sh" "${@:2}"
            ;;
        network)
            "$SCRIPT_DIR/src/cli/network.sh" "${@:2}"
            ;;
        --help|-h)
            show_banner
            show_help
            ;;
        --version|-v)
            echo "Shell Projects Framework v1.0.0"
            ;;
        *)
            show_banner
            show_help
            ;;
    esac
}

main "$@"
