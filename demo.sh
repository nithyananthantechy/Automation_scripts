#!/bin/bash

echo "🚀 SHELL PROJECTS DEMO"
echo "======================"

echo ""
echo "1. 🔐 PASSWORD SECURITY"
echo "-----------------------"
echo "Testing password 'Weak123':"
./src/cli/main.sh security passwords check 'Weak123'

echo ""
echo "Generating secure password:"
./src/cli/main.sh security passwords generate 16

echo ""
echo "2. 🛡️  SECURITY ASSESSMENT"
echo "-------------------------"
echo "Checking installed security tools:"
./src/cli/main.sh security pentest check-tools | head -10

echo ""
echo "3. 🌐 NETWORK ANALYSIS"
echo "---------------------"
echo "Network interfaces:"
./src/cli/main.sh network info | grep -E "(eth|wlan|inet)" | head -5

echo ""
echo "4. 📊 SYSTEM MONITORING"
echo "----------------------"
echo "Current system stats:"
./src/cli/main.sh monitor system stats

echo ""
echo "5. 🔍 FILE INTEGRITY"
echo "-------------------"
echo "Creating baseline of critical files:"
./src/cli/main.sh security integrity create-baseline > /dev/null && echo "✅ Baseline created successfully"

echo ""
echo "🎯 DEMO COMPLETE!"
echo ""
echo "Next: Explore individual tools with --help"
echo "Example: ./src/cli/main.sh security --help"
