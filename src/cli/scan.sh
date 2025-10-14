#!/bin/bash

# Security Scanning CLI

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

show_scan_help() {
    echo "Security Scanning Tools"
    echo "======================"
    echo ""
    echo "Usage: $0 [COMMAND] [OPTIONS]"
    echo ""
    echo "Commands:"
    echo "  vulnerability [dir]  Scan for vulnerabilities"
    echo "  ports [host] [ports] Port scanning"
    echo "  files [dir]         Scan suspicious files"
    echo "  integrity           File integrity monitoring"
    echo "  passwords           Password strength analysis"
    echo "  quick               Quick home directory scan"
    echo "  --help             Show this help"
    echo ""
    echo "Examples:"
    echo "  $0 vulnerability /var/www"
    echo "  $0 ports scanme.nmap.org 22,80,443"
    echo "  $0 integrity create-baseline"
    echo "  $0 passwords check 'MyPass123!'"
}

case "${1:-}" in
    vulnerability|vuln)
        "$SCRIPT_DIR/src/modules/security/vulnerability_scanner.sh" scan "${2:-}"
        ;;
    files)
        "$SCRIPT_DIR/src/modules/security/vulnerability_scanner.sh" scan "${2:-}"
        ;;
    ports)
        "$SCRIPT_DIR/src/modules/network/port_scanner.sh" -h "${2:-localhost}" -p "${3:-22,80,443}"
        ;;
    integrity)
        "$SCRIPT_DIR/src/modules/security/file_integrity_monitor.sh" "${@:2}"
        ;;
    passwords)
        "$SCRIPT_DIR/src/modules/security/password_analyzer.sh" "${@:2}"
        ;;
    quick)
        "$SCRIPT_DIR/src/modules/security/vulnerability_scanner.sh" quick
        ;;
    --help|-h)
        show_scan_help
        ;;
    *)
        echo "Please specify a security command"
        show_scan_help
        ;;
esac
