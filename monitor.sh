#!/bin/bash
# This script is to monitor the status of the application
# and send the email if the status is not okay
echo "Starting monitoring process..."
top -bn1 | grep "Cpu(s)" | awk '{print "CPU Usage: " 100-$8 "%"}'


free -m | awk 'NR==2{printf "Memory Usage: %.2f%%\n", $3*100/$2 }'


df -h / | awk 'NR==2{print "Disk Usage: "$5}'

if [ $? -eq 0 ]; then
    echo "Monitoring completed successfully."
else
    echo "Monitoring failed!"
    exit 1
fi
echo "Monitoring process finished."
# If any of the above commands fail, you can add email notification logic here
# For example, using mail command (ensure mailutils is installed):
# echo "Subject: Alert - Application Issue" | sendmail
# echo "The application is not running as expected." | sendmail
# exit 1
# echo "Alert email sent."
# exit 0