#!/bin/bash
# This script is used to update the application
echo "Starting update process..."
sudo apt-get update && sudo apt-get upgrade -y
if [ $? -eq 0 ]; then
    echo "Update completed successfully."
else
    echo "Update failed!"
    exit 1
fi
echo "Update process finished."
