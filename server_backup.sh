#!/bin/bash
# Script to backup the server
# This script will be executed by the cron job  
backup_dir="/var/log/bakup"

mkdir -p "$backup_dir"

date=$(date +'%Y-%m-%d_%H-%M-%S')

backup_file="$backup_dir/syslog_server_backup_$date.tar.gz"

echo "Starting backup process...:$backup_file"

sudo tar -czf "$backup_file" \
    /etc \
    /home/desicrew_syslog_server \
    /opt \
    /root \
    /boot \
    /usr

if [ $? -eq 0 ]; then
    echo "Backup completed successfully: $backup_file"
else
    echo "Backup failed!"
    exit 1
fi

# Optional: Remove backups older than 3 days
find "$backup_dir" -type f -name "syslog_server_backup_*.tar.gz" -mtime +3 -exec rm -f {} \;
echo "Old backups removed."
echo "Backup process finished."
