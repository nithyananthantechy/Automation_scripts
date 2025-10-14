#!/bin/bash

echo "🔧 Quick Test of Shell Projects Tools"
echo "====================================="

# Test if scripts are executable
echo ""
echo "Checking script permissions..."
find src -name "*.sh" -executable | wc -l
echo "scripts are executable"

# Test basic commands without dependencies
echo ""
echo "Testing basic CLI commands..."

echo "1. Testing main help:"
./src/cli/main.sh --help > /dev/null && echo "✅ Main CLI working" || echo "❌ Main CLI failed"

echo ""
echo "2. Testing network info:"
./src/cli/main.sh network info > /dev/null && echo "✅ Network info working" || echo "❌ Network info failed"

echo ""
echo "3. Testing security tools check:"
./src/cli/main.sh security pentest check-tools > /dev/null && echo "✅ Security tools check working" || echo "❌ Security tools check failed"

echo ""
echo "4. Testing system monitor stats:"
./src/cli/main.sh monitor system stats > /dev/null && echo "✅ System monitor working" || echo "❌ System monitor failed"

echo ""
echo "5. Testing port scanner:"
./src/cli/main.sh network ports localhost 22 > /dev/null && echo "✅ Port scanner working" || echo "❌ Port scanner failed"

echo ""
echo "🎉 Basic functionality test completed!"
echo ""
echo "Note: Some advanced features may require additional dependencies."
echo "Run: sudo apt install inotify-tools bc for full functionality"
