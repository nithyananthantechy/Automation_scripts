#!/bin/bash

# Comprehensive System Monitor

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
source "$SCRIPT_DIR/src/core/lib/colors.sh" 2>/dev/null || {
    # Fallback colors if sourcing fails
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[1;33m'
    BLUE='\033[0;34m'
    CYAN='\033[0;36m'
    NC='\033[0m'
}

# Configuration
UPDATE_INTERVAL=${1:-5}
ALERT_THRESHOLD_CPU=80
ALERT_THRESHOLD_MEM=85
ALERT_THRESHOLD_DISK=90

get_cpu_usage() {
    local cpu_usage
    cpu_usage=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print 100 - $1}' 2>/dev/null || echo "0")
    printf "%.1f" "$cpu_usage" 2>/dev/null || echo "0"
}

get_memory_usage() {
    free 2>/dev/null | awk 'NR==2{printf "%.1f", $3*100/$2}' 2>/dev/null || echo "0"
}

get_disk_usage() {
    df -h / 2>/dev/null | awk 'NR==2{print $5}' | sed 's/%//' 2>/dev/null || echo "0"
}

get_running_processes() {
    ps aux --no-headers 2>/dev/null | wc -l
}

get_network_connections() {
    ss -tun 2>/dev/null | tail -n +2 | wc -l
}

get_system_uptime() {
    uptime -p 2>/dev/null | sed 's/up //' || echo "unknown"
}

check_alerts() {
    local cpu=$1 mem=$2 disk=$3
    
    # Use bc if available, else use basic comparison
    if command -v bc >/dev/null 2>&1; then
        if (( $(echo "$cpu > $ALERT_THRESHOLD_CPU" | bc -l 2>/dev/null) )); then
            echo -e "🚨 ${RED}High CPU usage: ${cpu}%${NC}"
        fi
        
        if (( $(echo "$mem > $ALERT_THRESHOLD_MEM" | bc -l 2>/dev/null) )); then
            echo -e "🚨 ${RED}High Memory usage: ${mem}%${NC}"
        fi
    else
        # Basic comparison without bc
        if [[ ${cpu%.*} -gt $ALERT_THRESHOLD_CPU ]]; then
            echo -e "🚨 ${RED}High CPU usage: ${cpu}%${NC}"
        fi
        
        if [[ ${mem%.*} -gt $ALERT_THRESHOLD_MEM ]]; then
            echo -e "🚨 ${RED}High Memory usage: ${mem}%${NC}"
        fi
    fi
    
    if [[ ${disk%.*} -gt $ALERT_THRESHOLD_DISK ]]; then
        echo -e "🚨 ${RED}High Disk usage: ${disk}%${NC}"
    fi
}

display_dashboard() {
    local cpu_usage memory_usage disk_usage processes network_connections uptime
    
    cpu_usage=$(get_cpu_usage)
    memory_usage=$(get_memory_usage)
    disk_usage=$(get_disk_usage)
    processes=$(get_running_processes)
    network_connections=$(get_network_connections)
    uptime=$(get_system_uptime)
    
    clear
    echo -e "${GREEN}🖥️  SYSTEM MONITORING DASHBOARD${NC}"
    echo -e "${BLUE}=========================================${NC}"
    echo -e "🕐 $(date)"
    echo -e "⏱️  Uptime: $uptime"
    echo ""
    
    # CPU
    echo -e "⚡ CPU Usage: $(draw_bar $cpu_usage) ${YELLOW}${cpu_usage}%${NC}"
    
    # Memory
    echo -e "💾 Memory Usage: $(draw_bar $memory_usage) ${YELLOW}${memory_usage}%${NC}"
    
    # Disk
    echo -e "💿 Disk Usage: $(draw_bar $disk_usage) ${YELLOW}${disk_usage}%${NC}"
    
    echo ""
    echo -e "📊 Processes: ${CYAN}${processes}${NC}"
    echo -e "🌐 Connections: ${CYAN}${network_connections}${NC}"
    echo ""
    
    # Alerts
    check_alerts "$cpu_usage" "$memory_usage" "$disk_usage"
    
    echo -e "${BLUE}=========================================${NC}"
    echo -e "Press Ctrl+C to exit | Update every ${UPDATE_INTERVAL}s"
}

draw_bar() {
    local value=$1
    local filled=$(( ${value%.*} / 10 ))
    local empty=$((10 - filled))
    
    # Ensure values are within bounds
    (( filled > 10 )) && filled=10
    (( filled < 0 )) && filled=0
    (( empty < 0 )) && empty=0
    
    local bar="["
    for ((i=0; i<filled; i++)); do bar+="█"; done
    for ((i=0; i<empty; i++)); do bar+="░"; done
    bar+="]"
    
    echo "$bar"
}

continuous_monitor() {
    echo -e "${GREEN}Starting system monitor...${NC}"
    echo -e "Update interval: ${UPDATE_INTERVAL} seconds"
    echo -e "Press Ctrl+C to stop monitoring"
    sleep 2
    
    while true; do
        display_dashboard
        sleep "$UPDATE_INTERVAL"
    done
}

case "${1:-}" in
    start)
        continuous_monitor
        ;;
    stats)
        display_dashboard
        ;;
    alert-test)
        ALERT_THRESHOLD_CPU=0
        ALERT_THRESHOLD_MEM=0
        ALERT_THRESHOLD_DISK=0
        display_dashboard
        ;;
    *)
        echo "Usage: $0 {start|stats|alert-test}"
        echo "  start      - Start continuous monitoring"
        echo "  stats      - Show current stats once"
        echo "  alert-test - Test alert system"
        ;;
esac
