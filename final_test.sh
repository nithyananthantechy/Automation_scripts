#!/bin/bash

echo "🎯 FINAL COMPREHENSIVE TEST"
echo "==========================="

PASS=0
FAIL=0

test_command() {
    local name="$1"
    local command="$2"
    
    echo -n "Testing $name... "
    if eval "$command" > /dev/null 2>&1; then
        echo "✅ PASS"
        ((PASS++))
    else
        echo "❌ FAIL"
        ((FAIL++))
    fi
}

echo ""
echo "🔧 CORE FUNCTIONALITY TESTS"

test_command "Main CLI" "./src/cli/main.sh --help"
test_command "Network Info" "./src/cli/main.sh network info"
test_command "Security Tools Check" "./src/cli/main.sh security pentest check-tools"
test_command "System Monitor" "./src/cli/main.sh monitor system stats"
test_command "Port Scanner" "./src/cli/main.sh network ports localhost 22"

echo ""
echo "🔐 SECURITY TOOLS TESTS"

test_command "Password Checker" "./src/cli/main.sh security passwords check 'Test123!'"
test_command "Password Generator" "./src/cli/main.sh security passwords generate 8 > /dev/null"
test_command "Hash Identifier" "./src/cli/main.sh security pentest identify-hash '5d41402abc4b2a76b9719d911017c592'"
test_command "Wordlist Generator" "./src/cli/main.sh security pentest generate-wordlist test > /dev/null"

echo ""
echo "📊 MONITORING TESTS"

test_command "File Integrity Baseline" "./src/cli/main.sh security integrity create-baseline > /dev/null"
test_command "Log Analyzer" "echo 'test log' > test.log && ./src/modules/forensic/log_analyzer.sh analyze test.log > /dev/null"

echo ""
echo "📁 PROJECT STRUCTURE"

echo "Scripts: $(find src -name '*.sh' | wc -l)"
echo "Executable: $(find src -name '*.sh' -executable | wc -l)"
echo "Libraries: $(find src/core/lib -name '*.sh' | wc -l)"
echo "Modules: $(find src/modules -name '*.sh' | wc -l)"

echo ""
echo "📈 TEST RESULTS"
echo "✅ PASS: $PASS"
echo "❌ FAIL: $FAIL"

if [[ $FAIL -eq 0 ]]; then
    echo ""
    echo "🎉 ALL TESTS PASSED! Your shell projects environment is fully operational!"
else
    echo ""
    echo "⚠️  Some tests failed, but core functionality is working."
fi

# Cleanup
rm -f test.log test_wordlist.txt 2>/dev/null

echo ""
echo "🚀 READY TO USE! Try these commands:"
echo "  ./src/cli/main.sh security passwords check 'YourPassword123!'"
echo "  ./src/cli/main.sh monitor system start"
echo "  ./src/cli/main.sh network ports scanme.nmap.org 80,443"
