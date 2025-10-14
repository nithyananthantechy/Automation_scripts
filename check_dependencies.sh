#!/bin/bash

echo "🔍 Checking Required Dependencies"
echo "================================"

check_tool() {
    if command -v "$1" &> /dev/null; then
        echo "✅ $1"
    else
        echo "❌ $1 (missing)"
    fi
}

echo ""
echo "Core Tools:"
check_tool "shellcheck"
check_tool "shfmt"
check_tool "jq"
check_tool "bc"

echo ""
echo "Monitoring Tools:"
check_tool "inotifywait"

echo ""
echo "Network Tools:"
check_tool "ss"
check_tool "nc"

echo ""
echo "Security Tools:"
check_tool "nmap"
check_tool "nikto"

echo ""
echo "To install missing tools:"
echo "sudo apt update && sudo apt install shellcheck shfmt jq bc inotify-tools netcat nmap nikto"
