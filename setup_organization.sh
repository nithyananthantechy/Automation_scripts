#!/bin/bash
# Quick organization setup script

mkdir -p ~/Projects/{Automation,Monitoring,Tools,Personal,Learning,Archive}
mkdir -p ~/Projects/Automation/{Scripts,Backup,Archive}
mkdir -p ~/Temp

# Add aliases to bashrc
cat >> ~/.bashrc << 'ALIASES'

# Maintenance aliases
alias maintenance='~/Projects/Automation/Scripts/ultimate_maintenance.sh'
alias cleanup='find ~/Temp -type f -mtime +7 -delete; find ~/Projects -name "tempCodeRunnerFile*" -delete'
alias check-projects='tree -L 2 ~/Projects/'
ALIASES

echo "Organization setup complete! Reload shell with: source ~/.bashrc"
