#!/bin/bash

# File Integrity Monitor for Critical System Files

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
source "$SCRIPT_DIR/src/core/lib/colors.sh"

BASELINE_DIR="$SCRIPT_DIR/var/file_baselines"
LOG_FILE="$SCRIPT_DIR/logs/integrity.log"

# Critical files to monitor (Kali Linux specific)
CRITICAL_FILES=(
    "/etc/passwd"
    "/etc/shadow"
    "/etc/group"
    "/etc/sudoers"
    "/etc/hosts"
    "/etc/resolv.conf"
    "/etc/ssh/sshd_config"
    "/bin/bash"
    "/usr/bin/sudo"
    "/usr/bin/passwd"
)

ensure_directories() {
    mkdir -p "$BASELINE_DIR" "$(dirname "$LOG_FILE")"
}

log_integrity_event() {
    local message="$1"
    echo "$(date): $message" >> "$LOG_FILE"
    echo "$message"
}

create_baseline() {
    local baseline_file="$BASELINE_DIR/baseline_$(date +%Y%m%d_%H%M%S).txt"
    
    echo -e "${GREEN}Creating integrity baseline...${NC}"
    
    {
        echo "# File Integrity Baseline"
        echo "# Created: $(date)"
        echo "# System: $(uname -a)"
        echo ""
    } > "$baseline_file"
    
    for file in "${CRITICAL_FILES[@]}"; do
        if [[ -f "$file" ]]; then
            local checksum=$(sha256sum "$file" 2>/dev/null | cut -d' ' -f1)
            local permissions=$(stat -c "%a %U:%G" "$file" 2>/dev/null)
            local size=$(stat -c "%s" "$file" 2>/dev/null)
            
            if [[ -n "$checksum" ]]; then
                echo "$file|$checksum|$permissions|$size" >> "$baseline_file"
                echo "✅ Baseline created for: $file"
            else
                echo "❌ Could not access: $file"
            fi
        else
            echo "⚠️  File not found: $file"
        fi
    done
    
    echo -e "${GREEN}Baseline saved: $baseline_file${NC}"
    log_integrity_event "Baseline created: $baseline_file"
}

verify_integrity() {
    local baseline_file="$1"
    
    if [[ -z "$baseline_file" ]]; then
        # Use latest baseline
        baseline_file=$(ls -t "$BASELINE_DIR"/baseline_*.txt 2>/dev/null | head -1)
    fi
    
    if [[ ! -f "$baseline_file" ]]; then
        echo -e "${RED}No baseline found. Create one first.${NC}"
        return 1
    fi
    
    echo -e "${GREEN}Verifying integrity against: $(basename "$baseline_file")${NC}"
    echo ""
    
    local changes_detected=0
    
    while IFS='|' read -r file expected_checksum expected_perms expected_size; do
        # Skip comments and empty lines
        [[ "$file" =~ ^# ]] && continue
        [[ -z "$file" ]] && continue
        
        if [[ -f "$file" ]]; then
            local current_checksum=$(sha256sum "$file" 2>/dev/null | cut -d' ' -f1)
            local current_perms=$(stat -c "%a %U:%G" "$file" 2>/dev/null)
            local current_size=$(stat -c "%s" "$file" 2>/dev/null)
            
            if [[ "$current_checksum" != "$expected_checksum" ]]; then
                echo -e "🚨 ${RED}CHECKSUM MISMATCH: $file${NC}"
                echo "   Expected: $expected_checksum"
                echo "   Current:  $current_checksum"
                log_integrity_event "CHECKSUM MISMATCH: $file"
                ((changes_detected++))
            elif [[ "$current_perms" != "$expected_perms" ]]; then
                echo -e "⚠️  ${YELLOW}PERMISSIONS CHANGED: $file${NC}"
                echo "   Expected: $expected_perms"
                echo "   Current:  $current_perms"
                log_integrity_event "PERMISSIONS CHANGED: $file"
                ((changes_detected++))
            else
                echo -e "✅ ${GREEN}Verified: $file${NC}"
            fi
        else
            echo -e "❌ ${RED}MISSING: $file${NC}"
            log_integrity_event "FILE MISSING: $file"
            ((changes_detected++))
        fi
    done < "$baseline_file"
    
    echo ""
    if [[ $changes_detected -eq 0 ]]; then
        echo -e "🎉 ${GREEN}All files verified - No changes detected${NC}"
    else
        echo -e "🚨 ${RED}$changes_detected changes detected!${NC}"
        echo -e "View details: ${YELLOW}$LOG_FILE${NC}"
    fi
}

monitor_changes() {
    echo -e "${GREEN}Starting real-time file monitoring...${NC}"
    echo -e "${YELLOW}Monitoring critical files for changes${NC}"
    echo -e "Press Ctrl+C to stop"
    echo ""
    
    # Use inotifywait to monitor files
    if ! command -v inotifywait &>/dev/null; then
        echo "Installing inotify-tools..."
        sudo apt update && sudo apt install -y inotify-tools
    fi
    
    while true; do
        inotifywait -q -e modify,attrib,delete "${CRITICAL_FILES[@]}" 2>/dev/null && {
            echo -e "🚨 ${RED}File change detected!${NC}"
            verify_integrity
            echo ""
            echo "Continuing monitoring..."
        }
        sleep 1
    done
}

show_usage() {
    echo "Usage: $0 [COMMAND]"
    echo ""
    echo "Commands:"
    echo "  create-baseline    Create new integrity baseline"
    echo "  verify [file]      Verify against baseline"
    echo "  monitor            Real-time file monitoring"
    echo "  list-baselines     Show available baselines"
    echo "  --help            Show this help"
    echo ""
    echo "Examples:"
    echo "  $0 create-baseline"
    echo "  $0 verify"
    echo "  $0 monitor"
}

main() {
    ensure_directories
    
    case "${1:-}" in
        create-baseline)
            create_baseline
            ;;
        verify)
            verify_integrity "$2"
            ;;
        monitor)
            monitor_changes
            ;;
        list-baselines)
            echo -e "${GREEN}Available baselines:${NC}"
            ls -la "$BASELINE_DIR"/baseline_*.txt 2>/dev/null | while read -r file; do
                echo "  $(basename "$file") - $(date -r "$file")"
            done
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
