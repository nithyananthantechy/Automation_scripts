#!/bin/bash

# Shell Projects Framework - Main Entry Point

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load core libraries
source "$SCRIPT_DIR/src/core/lib/colors.sh"
source "$SCRIPT_DIR/src/core/lib/logging.sh"

show_banner() {
    echo "=========================================="
    echo "    SHELL PROJECTS FRAMEWORK"
    echo "    Automation • Monitoring • Security"
    echo "=========================================="
    echo ""
}

show_help() {
    echo "Usage: $0 [COMMAND] [OPTIONS]"
    echo ""
    echo "Commands:"
    echo "  monitor    System monitoring tools"
    echo "  scan       Security scanning tools"
    echo "  automate   Automation scripts"
    echo "  network    Network utilities"
    echo "  --help     Show this help"
    echo "  --version  Show version"
    echo ""
    echo "Examples:"
    echo "  $0 monitor system"
    echo "  $0 scan vulnerability"
    echo "  $0 automate backup"
}

main() {
    case "${1:-}" in
        monitor)
            "$SCRIPT_DIR/src/cli/monitor.sh" "${@:2}"
            ;;
        scan)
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
