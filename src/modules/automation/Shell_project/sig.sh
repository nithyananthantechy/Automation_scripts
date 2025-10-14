#!/bin/bash

generate_cyber_sig() {
    local script_name="$1"
    local purpose="$2"
    
    echo "#!/bin/bash"
    echo "#"
    echo "# █▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀█"
    echo "#   AUTOMATION SCRIPT"
    echo "# █▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄█"
    echo "#   Name: $script_name"
    echo "#   Type: $purpose"
    echo "#   Author: HK_Anantan"
    echo "#   Created: $(date +"%Y-%m-%d")"
    echo "#   Platform: $(uname -o)"
    echo "# ▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄"
    echo "#"
}