#!/bin/bash

# System Monitoring CLI Tool

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/core/lib/colors.sh"
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/core/lib/logging.sh"

show_monitor_help() {
    echo "Usage: monitor [OPTION]"
    echo ""
    echo "Options:"
    echo "  system      System resource monitoring"
    echo "  processes   Process monitoring"
    echo "  network     Network monitoring"
    echo "  continuous  Continuous monitoring dashboard"
    echo "  --help      Show this help"
}

system_monitor() {
    echo -e "${GREEN}=== System Resource Monitor ===${NC}"
    echo "Timestamp: $(date)"
    echo "----------------------------------------"
    
    # CPU Usage
    cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)
    echo -e "CPU Usage: ${YELLOW}${cpu_usage}%${NC}"
    
    # Memory Usage
    memory_info=$(free -h | awk 'NR==2{printf "Memory: %s/%s (%.2f%%)", $3,$2,$3*100/$2}')
    echo -e "Memory: ${YELLOW}${memory_info}${NC}"
    
    # Disk Usage
    disk_usage=$(df -h / | awk 'NR==2{print $5}')
    echo -e "Disk Usage: ${YELLOW}${disk_usage}${NC}"
    
    # Load Average
    load_avg=$(uptime | awk -F'load average:' '{print $2}')
    echo -e "Load Average: ${YELLOW}${load_avg}${NC}"
}

continuous_monitor() {
    while true; do
        clear
        system_monitor
        sleep 3
    done
}

main() {
    case "${1:-}" in
        system)
            system_monitor
            ;;
        continuous)
            continuous_monitor
            ;;
        --help|-h)
            show_monitor_help
            ;;
        *)
            echo "Please specify a monitoring option"
            show_monitor_help
            ;;
    esac
}

main "$@"
