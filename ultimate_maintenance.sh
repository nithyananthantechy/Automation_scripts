#!/bin/bash

echo "🔧 ULTIMATE SYSTEM MAINTENANCE"
echo "=============================="

# 1. System cleanup
echo "🧹 Cleaning system..."
find ~/Temp -type f -mtime +7 -delete 2>/dev/null
find /tmp -user $USER -name "*.tmp" -mtime +1 -delete 2>/dev/null

# 2. Project maintenance
echo "📁 Maintaining projects..."
find ~/Projects -name "*.log" -size +10M -exec gzip {} \; 2>/dev/null
find ~/Projects -name "tempCodeRunnerFile*" -delete 2>/dev/null

# 3. Backup management
echo "💾 Managing backups..."
cd ~/Projects/Automation/Backup/
ls -t Backup_*.zip | tail -n +4 | xargs rm -f 2>/dev/null

# 4. Permission fixes
echo "🔒 Fixing permissions..."
find ~/Projects -name "*.sh" -exec chmod +x {} \; 2>/dev/null
find ~/Projects -name "*.ps1" -exec chmod +x {} \; 2>/dev/null

# 5. Disk usage report
echo "📊 Disk usage report:"
echo "Projects: $(du -sh ~/Projects/)"
echo "Home: $(du -sh ~/)"
echo "Temp: $(du -sh ~/Temp/)"

# 6. Large files check
echo "📦 Large files (>10MB):"
find ~/Projects -type f -size +10M -exec ls -lh {} \; 2>/dev/null

echo ""
echo "🎉 ULTIMATE MAINTENANCE COMPLETE!"
