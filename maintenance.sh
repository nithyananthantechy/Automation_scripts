#!/bin/bash

echo "🔧 Monthly Maintenance Script"
echo "============================"

# Clean temporary files
echo "🧹 Cleaning temp files..."
find ~/Temp -type f -mtime +30 -delete 2>/dev/null

# Archive old backups (keep only last 3)
echo "📚 Archiving old backups..."
cd ~/Projects/Automation/Backup/
ls -t Backup_*.zip | tail -n +4 | xargs rm -f 2>/dev/null

# Update git repositories
echo "🔄 Updating git repositories..."
for dir in ~/Projects/*/; do
    if [ -d "$dir/.git" ]; then
        echo "Updating $(basename $dir)"
        cd "$dir" && git pull
    fi
done

# Check disk space
echo "💾 Disk usage:"
du -sh ~/Projects/

# Remove old log files
find ~/Projects -name "*.log" -size +10M -exec gzip {} \; 2>/dev/null

echo "✅ Maintenance complete!"
