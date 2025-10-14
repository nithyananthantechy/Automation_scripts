#!/bin/bash

# Advanced Port Scanner

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
source "$SCRIPT_DIR/src/core/lib/colors.sh"

# Common ports to scan
COMMON_PORTS="21,22,23,25,53,80,110,111,135,139,143,443,445,993,995,1723,3306,3389,5432,5900,8080"

scan_port() {
    local host=$1
    local port=$2
    
    timeout 1 bash -c "echo >/dev/tcp/$host/$port" 2>/dev/null && return 0 || return 1
}

scan_host() {
    local host=$1
    local ports=$2
    
    echo -e "${GREEN}Scanning host: $host${NC}"
    echo "Ports: $ports"
    echo "----------------------------------------"
    
    local open_ports=()
    
    # Convert port list to array
    IFS=',' read -ra PORT_ARRAY <<< "$ports"
    
    for port in "${PORT_ARRAY[@]}"; do
        if scan_port "$host" "$port"; then
            echo -e "✅ ${GREEN}Port $port/open${NC}"
            open_ports+=("$port")
        else
            echo -e "❌ ${RED}Port $port/closed${NC}"
        fi
    done
    
    echo "----------------------------------------"
    echo -e "${YELLOW}Open ports: ${open_ports[*]}${NC}"
}

scan_range() {
    local host=$1
    local start_port=$2
    local end_port=$3
    
    echo -e "${GREEN}Scanning $host ports $start_port-$end_port${NC}"
    
    for ((port=start_port; port<=end_port; port++)); do
        if scan_port "$host" "$port"; then
            echo -e "✅ ${GREEN}Port $port/open${NC}"
        fi
    done
}

show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -h HOST          Target host (default: localhost)"
    echo "  -p PORTS         Ports to scan (default: common ports)"
    echo "  -r START END     Port range to scan"
    echo "  --help          Show this help"
    echo ""
    echo "Examples:"
    echo "  $0 -h 192.168.1.1 -p 80,443,22"
    echo "  $0 -h scanme.nmap.org -r 20 100"
    echo "  $0 -h localhost"
}

main() {
    local host="localhost"
    local ports="$COMMON_PORTS"
    local range_start=""
    local range_end=""
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--host)
                host="$2"
                shift 2
                ;;
            -p|--ports)
                ports="$2"
                shift 2
                ;;
            -r|--range)
                range_start="$2"
                range_end="$3"
                shift 3
                ;;
            --help)
                show_usage
                return 0
                ;;
            *)
                echo "Unknown option: $1"
                show_usage
                return 1
                ;;
        esac
    done
    
    if [[ -n "$range_start" && -n "$range_end" ]]; then
        scan_range "$host" "$range_start" "$range_end"
    else
        scan_host "$host" "$ports"
    fi
}

main "$@"
