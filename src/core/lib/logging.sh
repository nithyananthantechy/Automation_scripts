#!/bin/bash

# Robust Logging Library

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd 2>/dev/null || echo "$PWD")"
DEFAULT_LOG_DIR="$SCRIPT_DIR/logs"
DEFAULT_LOG_FILE="$DEFAULT_LOG_DIR/shell-projects.log"

# Ensure log directory exists safely
ensure_log_dir() {
    local log_file="${1:-$DEFAULT_LOG_FILE}"
    local log_dir=$(dirname "$log_file")
    
    # Try to create log directory, but don't fail if we can't
    mkdir -p "$log_dir" 2>/dev/null || {
        # Fallback to /tmp if we can't create in project directory
        log_file="/tmp/shell-projects-$(whoami).log"
    }
    
    echo "$log_file"
}

# Safe logging function
log_message() {
    local level="$1"
    local message="$2"
    local log_file="${3:-$DEFAULT_LOG_FILE}"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    # Ensure we can write to log file
    log_file=$(ensure_log_dir "$log_file")
    
    # Log to file and stdout
    echo "[$timestamp] [$level] $message" | tee -a "$log_file" 2>/dev/null || echo "[$timestamp] [$level] $message"
}

# Convenience functions
log_info() { log_message "INFO" "$1" "$2"; }
log_warn() { log_message "WARN" "$1" "$2"; }
log_error() { log_message "ERROR" "$1" "$2"; }
log_debug() { log_message "DEBUG" "$1" "$2"; }

# Get the current log file path
get_log_file() {
    ensure_log_dir "$1"
}
