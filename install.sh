#!/bin/bash
# This script will install the required packages for the project
echo "Starting installation process..."
sudo apt-get update
echo "Which package do you want to install?"
read package_name
sudo apt-get install -y $package_name
if [ $? -eq 0 ]; then
    echo "Installation successful!"
else
    echo "Installation failed!"
fi
echo "Installation process completed."
