#!/bin/bash

# Password Strength Analyzer

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
source "$SCRIPT_DIR/src/core/lib/colors.sh"

check_password_strength() {
    local password="$1"
    local score=0
    local feedback=()
    
    # Length check
    if [[ ${#password} -ge 12 ]]; then
        ((score+=3))
        feedback+=("✅ Length: ${#password} characters (good)")
    elif [[ ${#password} -ge 8 ]]; then
        ((score+=2))
        feedback+=("⚠️  Length: ${#password} characters (adequate)")
    else
        feedback+=("❌ Length: ${#password} characters (too short)")
    fi
    
    # Complexity checks
    if [[ "$password" =~ [A-Z] ]]; then
        ((score+=1))
        feedback+=("✅ Contains uppercase letters")
    else
        feedback+=("❌ Missing uppercase letters")
    fi
    
    if [[ "$password" =~ [a-z] ]]; then
        ((score+=1))
        feedback+=("✅ Contains lowercase letters")
    else
        feedback+=("❌ Missing lowercase letters")
    fi
    
    if [[ "$password" =~ [0-9] ]]; then
        ((score+=1))
        feedback+=("✅ Contains numbers")
    else
        feedback+=("❌ Missing numbers")
    fi
    
    # Special characters check (simplified to avoid regex issues)
    if [[ "$password" =~ [!@#\$%^\&*\(\)_\+\-] ]]; then
        ((score+=2))
        feedback+=("✅ Contains special characters")
    else
        feedback+=("❌ Missing special characters")
    fi
    
    # Common pattern checks
    if [[ "$password" =~ (123|abc|password|admin|qwerty) ]]; then
        ((score-=2))
        feedback+=("🚨 Contains common patterns")
    fi
    
    # Display results
    echo -e "${BLUE}Password Analysis:${NC}"
    for item in "${feedback[@]}"; do
        echo "  $item"
    done
    
    echo ""
    echo -e "${BLUE}Strength Score: $score/8${NC}"
    
    # Rating
    if [[ $score -ge 7 ]]; then
        echo -e "🏆 ${GREEN}VERY STRONG${NC}"
    elif [[ $score -ge 5 ]]; then
        echo -e "✅ ${GREEN}STRONG${NC}"
    elif [[ $score -ge 3 ]]; then
        echo -e "⚠️  ${YELLOW}MODERATE${NC}"
    else
        echo -e "❌ ${RED}WEAK${NC}"
    fi
}

generate_password() {
    local length=${1:-16}
    local use_special=${2:-true}
    
    echo -e "${GREEN}Generating secure password...${NC}"
    
    if [[ "$use_special" == "true" ]]; then
        # With special characters
        LC_ALL=C tr -dc 'A-Za-z0-9!@#$%^&*()_+-=' < /dev/urandom | head -c "$length"
    else
        # Alphanumeric only
        LC_ALL=C tr -dc 'A-Za-z0-9' < /dev/urandom | head -c "$length"
    fi
    echo
}

check_common_passwords() {
    local password="$1"
    
    # Check against common passwords (basic check)
    local common_passwords=("password" "123456" "admin" "qwerty" "letmein" "welcome" "monkey")
    
    for common in "${common_passwords[@]}"; do
        if [[ "$password" == "$common" ]]; then
            echo -e "🚨 ${RED}CRITICAL: Password is extremely common!${NC}"
            return 1
        fi
    done
    
    echo -e "✅ ${GREEN}Not in common passwords list${NC}"
}

main() {
    case "${1:-}" in
        check)
            if [[ -z "$2" ]]; then
                echo -e "${RED}Please provide a password to check${NC}"
                echo "Usage: $0 check 'your_password'"
                return 1
            fi
            check_password_strength "$2"
            echo ""
            check_common_passwords "$2"
            ;;
        generate)
            generate_password "$2" "$3"
            ;;
        bulk-check)
            if [[ -f "$2" ]]; then
                echo -e "${GREEN}Checking passwords from file: $2${NC}"
                while IFS= read -r password; do
                    if [[ -n "$password" ]]; then
                        echo "---"
                        check_password_strength "$password"
                    fi
                done < "$2"
            else
                echo -e "${RED}File not found: $2${NC}"
            fi
            ;;
        *)
            echo "Usage: $0 [COMMAND]"
            echo ""
            echo "Commands:"
            echo "  check 'password'      Analyze password strength"
            echo "  generate [len] [special]  Generate secure password"
            echo "  bulk-check file.txt   Check multiple passwords from file"
            echo ""
            echo "Examples:"
            echo "  $0 check 'MyPass123!'"
            echo "  $0 generate 20 true"
            echo "  $0 bulk-check passwords.txt"
            ;;
    esac
}

main "$@"
