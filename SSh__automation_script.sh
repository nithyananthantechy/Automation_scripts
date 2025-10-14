#!/bin/bash

# Server Checklist Script

# This script checks the status of various server components and services.\

# It is intended to be run on a Linux server.

Host_name="192.168.2.21"

# Define the host and user for SSH login

User="dc-cvat-server"

# Function to check if a service is running

#ssh -i ~/.ssh/id_rsa $User@$Host_name

#sshpass -p 'your_password_here' ssh $User@$Host_name

# It's not secure to keep passwords in plain text.
# Instead, use SSH keys for authentication and avoid exposing passwords in scripts.
# If you must use a password, you can read it from a protected file or prompt the user.

# Example: Read password from a file with restricted permissions
# Make sure only the owner can read the file: chmod 600 ~/.ssh/sshpass_secret
# echo 'Desicrew@2025' > ~/.ssh/sshpass_secret
export My_laptop_hostname="192.168.7.45"

export My_laptop_username="Dc_AIOps"

# ...existing code...

# Step 1: Run du -h on the remote server and save to disk.txt (without sudo)
sshpass -f ~/.ssh/sshpass_secret ssh $User@$Host_name "du -h / 2>/dev/null > ~/disk_1.txt"

# Step 2: Copy disk.txt from the server to your laptop
sshpass -f ~/.ssh/sshpass_secret scp $My_laptop_username@$My_laptop_hostname:~/disk.txt /mnt/c/Users/Dc_AIOps/disk.txt

echo "Disk usage details copied to your laptop at /mnt/c/Users/Dc_AIOps/disk.txt"
# ...existing code...
