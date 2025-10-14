#!/bin/bash

echo "System Uptime:"

uptime > ./uptime.txt

if [ $? -eq 0 ] ;
then
    echo "Uptime command executed and output saved successfully."
else
    echo "Failed to execute uptime command or save output!"        
    exit 1
fi

echo "Process completed."

echo "Uptime command output saved in /home/uptime.txt"


echo "Displaying the contents of ./uptime.txt:"
cat ./uptime.txt

echo "Display the uptime for only running time"
uptime -p > ./uptime_running.txt

echo "Displaying the contents of ./uptime_running.txt:"
cat ./uptime_running.txt
echo "Uptime for only running time saved in ./uptime_running.txt"


