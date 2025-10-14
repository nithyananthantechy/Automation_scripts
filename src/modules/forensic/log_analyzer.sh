#!/bin/bash

# Log File Analyzer

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
source "$SCRIPT_DIR/src/core/lib/colors.sh"

analyze_log() {
    local log_file=$1
    local output_file="${2:-log_analysis_$(date +%Y%m%d_%H%M%S).txt}"
    
    if [[ ! -f "$log_file" ]]; then
        echo -e "${RED}Error: Log file '$log_file' not found${NC}"
        return 1
    fi
    
    echo -e "${GREEN}Analyzing log file: $log_file${NC}"
    echo -e "Output: $output_file"
    echo ""
    
    {
        echo "Log Analysis Report"
        echo "==================="
        echo "File: $log_file"
        echo "Date: $(date)"
        echo "Analyzed by: $(whoami)@$(hostname)"
        echo ""
        
        echo "📊 BASIC STATISTICS"
        echo "-------------------"
        echo "Total lines: $(wc -l < "$log_file")"
        echo "File size: $(du -h "$log_file" | cut -f1)"
        echo ""
        
        echo "🔍 ERROR ANALYSIS"
        echo "-----------------"
        echo "Error count: $(grep -i "error" "$log_file" | wc -l)"
        grep -i "error" "$log_file" | head -10
        echo ""
        
        echo "⚠️  WARNING ANALYSIS"
        echo "-------------------"
        echo "Warning count: $(grep -i "warning" "$log_file" | wc -l)"
        grep -i "warning" "$log_file" | head -10
        echo ""
        
        echo "🚨 CRITICAL EVENTS"
        echo "------------------"
        grep -i -E "(critical|fatal|panic)" "$log_file" | head -10
        echo ""
        
        echo "👤 USER ACTIVITY"
        echo "----------------"
        grep -E "(user|login|session)" "$log_file" | head -10
        echo ""
        
        echo "🌐 NETWORK ACTIVITY"
        echo "-------------------"
        grep -E "(connection|port|socket|http)" "$log_file" | head -10
        
    } > "$output_file"
    
    echo -e "${GREEN}✅ Analysis complete! View results: ${YELLOW}$output_file${NC}"
}

real_time_monitor() {
    local log_file=$1
    
    if [[ ! -f "$log_file" ]]; then
        echo -e "${RED}Error: Log file '$log_file' not found${NC}"
        return 1
    fi
    
    echo -e "${GREEN}🔍 Real-time monitoring: $log_file${NC}"
    echo -e "${YELLOW}Press Ctrl+C to stop${NC}"
    echo ""
    
    tail -f "$log_file" | while read -r line; do
        if echo "$line" | grep -qi "error"; then
            echo -e "🚨 ${RED}$line${NC}"
        elif echo "$line" | grep -qi "warning"; then
            echo -e "⚠️  ${YELLOW}$line${NC}"
        elif echo "$line" | grep -qi "success\|connected\|started"; then
            echo -e "✅ ${GREEN}$line${NC}"
        else
            echo "   $line"
        fi
    done
}

show_usage() {
    echo "Usage: $0 [COMMAND] [OPTIONS]"
    echo ""
    echo "Commands:"
    echo "  analyze FILE [OUTPUT]   Analyze log file"
    echo "  monitor FILE           Real-time log monitoring"
    echo "  stats FILE             Show log statistics"
    echo "  --help                 Show this help"
    echo ""
    echo "Examples:"
    echo "  $0 analyze /var/log/syslog"
    echo "  $0 monitor /var/log/auth.log"
    echo "  $0 stats /var/log/kern.log"
}

main() {
    case "${1:-}" in
        analyze)
            analyze_log "$2" "$3"
            ;;
        monitor)
            real_time_monitor "$2"
            ;;
        stats)
            if [[ -f "$2" ]]; then
                echo -e "${GREEN}Log Statistics: $2${NC}"
                echo "Lines: $(wc -l < "$2")"
                echo "Size: $(du -h "$2" | cut -f1)"
                echo "Errors: $(grep -i "error" "$2" | wc -l)"
                echo "Warnings: $(grep -i "warning" "$2" | wc -l)"
            else
                echo -e "${RED}File not found: $2${NC}"
            fi
            ;;
        --help|-h)
            show_usage
            ;;
        *)
            echo "Please specify a command"
            show_usage
            ;;
    esac
}

main "$@"
