#!/bin/bash

# Network Tools CLI

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

show_network_help() {
    echo "Network Tools"
    echo "============="
    echo ""
    echo "Usage: $0 [COMMAND] [OPTIONS]"
    echo ""
    echo "Commands:"
    echo "  scan [host] [ports]    Port scanning"
    echo "  monitor [interface]    Network traffic monitoring"
    echo "  connections           Active network connections"
    echo "  info                  Network interface information"
    echo "  --help               Show this help"
    echo ""
    echo "Examples:"
    echo "  $0 scan localhost 80,443,22"
    echo "  $0 scan 192.168.1.1"
    echo "  $0 monitor eth0"
    echo "  $0 connections"
}

case "${1:-}" in
    scan)
        "$SCRIPT_DIR/src/modules/network/port_scanner.sh" -h "${2:-localhost}" -p "${3:-21,22,80,443}"
        ;;
    monitor)
        echo "Network traffic monitoring for ${2:-all interfaces}"
        sudo tcpdump -i "${2:-any}" -c 10 || echo "Try running with sudo"
        ;;
    connections)
        echo "Active Network Connections:"
        ss -tupn
        ;;
    info)
        echo "Network Interface Information:"
        ip addr show
        ;;
    --help|-h)
        show_network_help
        ;;
    *)
        echo "Please specify a network command"
        show_network_help
        ;;
esac
