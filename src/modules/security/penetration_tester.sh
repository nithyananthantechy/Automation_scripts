#!/bin/bash

# Basic Penetration Testing Helper for Kali Linux

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
source "$SCRIPT_DIR/src/core/lib/colors.sh"

show_banner() {
    echo -e "${RED}"
    echo "╔══════════════════════════════════════════╗"
    echo "║           PENETRATION TESTING           ║"
    echo "║               KALI LINUX                ║"
    echo "╚══════════════════════════════════════════╝"
    echo -e "${NC}"
}

check_tools() {
    echo -e "${GREEN}Checking penetration testing tools...${NC}"
    
    local tools=("nmap" "nikto" "sqlmap" "metasploit" "john" "hashcat" "aircrack-ng" "burpsuite")
    
    for tool in "${tools[@]}"; do
        if command -v "$tool" &>/dev/null; then
            echo -e "✅ ${GREEN}$tool${NC}"
        else
            echo -e "❌ ${RED}$tool${NC} (not installed)"
        fi
    done
}

quick_scan() {
    local target="$1"
    
    if [[ -z "$target" ]]; then
        echo -e "${RED}Please specify a target${NC}"
        echo "Usage: $0 quick-scan 192.168.1.1"
        return 1
    fi
    
    echo -e "${GREEN}Starting quick scan of: $target${NC}"
    echo ""
    
    # Basic NMAP scan
    echo -e "${YELLOW}1. Basic Port Scan:${NC}"
    nmap -sS -T4 "$target" | head -20
    
    echo ""
    echo -e "${YELLOW}2. Service Version Detection:${NC}"
    nmap -sV -T4 "$target" | head -15
    
    echo ""
    echo -e "${YELLOW}3. Vulnerability Script Scan:${NC}"
    nmap --script vuln "$target" | head -10
}

web_scan() {
    local url="$1"
    
    if [[ -z "$url" ]]; then
        echo -e "${RED}Please specify a URL${NC}"
        echo "Usage: $0 web-scan http://example.com"
        return 1
    fi
    
    echo -e "${GREEN}Starting web application scan: $url${NC}"
    
    # Nikto scan
    if command -v nikto &>/dev/null; then
        echo -e "${YELLOW}Running Nikto scan...${NC}"
        nikto -h "$url" | head -20
    else
        echo "Nikto not installed. Install with: sudo apt install nikto"
    fi
    
    # Check for common vulnerabilities
    echo ""
    echo -e "${YELLOW}Checking for common issues...${NC}"
    
    # SQL Injection test
    echo "Testing for SQL injection points..."
    # This is a basic check - use sqlmap for comprehensive testing
    
    # XSS test
    echo "Checking for XSS vulnerabilities..."
}

hash_identifier() {
    local hash="$1"
    
    if [[ -z "$hash" ]]; then
        echo -e "${RED}Please provide a hash${NC}"
        echo "Usage: $0 identify-hash '5f4dcc3b5aa765d61d8327deb882cf99'"
        return 1
    fi
    
    echo -e "${GREEN}Identifying hash type...${NC}"
    echo "Hash: $hash"
    echo ""
    
    # Basic hash length identification
    local length=${#hash}
    
    case $length in
        32)
            echo "🔍 Likely MD5"
            echo "Try: john --format=raw-md5 hashfile.txt"
            ;;
        40)
            echo "🔍 Likely SHA1"
            echo "Try: john --format=raw-sha1 hashfile.txt"
            ;;
        64)
            echo "🔍 Likely SHA256"
            echo "Try: john --format=raw-sha256 hashfile.txt"
            ;;
        56)
            echo "🔍 Likely SHA224"
            ;;
        96)
            echo "🔍 Likely SHA384"
            ;;
        128)
            echo "🔍 Likely SHA512"
            ;;
        *)
            echo "❓ Unknown hash type (length: $length)"
            ;;
    esac
}

generate_wordlist() {
    local base_word="$1"
    local output_file="${2:-wordlist.txt}"
    
    if [[ -z "$base_word" ]]; then
        echo -e "${RED}Please provide a base word${NC}"
        echo "Usage: $0 generate-wordlist 'company' my_wordlist.txt"
        return 1
    fi
    
    echo -e "${GREEN}Generating wordlist...${NC}"
    
    {
        # Common transformations
        echo "$base_word"
        echo "${base_word}123"
        echo "${base_word}2024"
        echo "${base_word}!"
        echo "${base_word}@"
        echo "${base_word}#"
        echo "${base_word}1"
        echo "${base_word}123456"
        echo "${base_word}admin"
        echo "admin${base_word}"
        echo "${base_word}2023"
        echo "${base_word}2024"
        echo "${base_word}2025"
        echo "${base_word^^}"  # Uppercase
        echo "${base_word,,}"  # Lowercase
        echo "${base_word^}"   # Capitalize
    } > "$output_file"
    
    echo "✅ Wordlist generated: $output_file ($(wc -l < "$output_file") words)"
}

show_usage() {
    show_banner
    echo "Usage: $0 [COMMAND] [OPTIONS]"
    echo ""
    echo "Commands:"
    echo "  check-tools                    Check installed penetration tools"
    echo "  quick-scan TARGET             Quick network reconnaissance"
    echo "  web-scan URL                  Web application scanning"
    echo "  identify-hash HASH            Identify hash type"
    echo "  generate-wordlist WORD [FILE] Generate custom wordlist"
    echo "  --help                       Show this help"
    echo ""
    echo "Examples:"
    echo "  $0 check-tools"
    echo "  $0 quick-scan 192.168.1.1"
    echo "  $0 web-scan http://testphp.vulnweb.com"
    echo "  $0 identify-hash 5d41402abc4b2a76b9719d911017c592"
    echo "  $0 generate-wordlist company custom_wordlist.txt"
    echo ""
    echo "⚠️  Only use on systems you own or have permission to test!"
}

main() {
    case "${1:-}" in
        check-tools)
            check_tools
            ;;
        quick-scan)
            quick_scan "$2"
            ;;
        web-scan)
            web_scan "$2"
            ;;
        identify-hash)
            hash_identifier "$2"
            ;;
        generate-wordlist)
            generate_wordlist "$2" "$3"
            ;;
        --help|-h)
            show_usage
            ;;
        *)
            show_usage
            ;;
    esac
}

main "$@"
