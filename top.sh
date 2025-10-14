#!/bin/bash
# This script will  print and save the outptu txt in one document
echo "Starting top command and saving output to top_output.txt..."
top -b -n 1 > top_output.txt
if [ $? -eq 0 ]; then
    echo "Top command executed and output saved successfully."
else
    echo "Failed to execute top command or save output!"        
    exit 1
fi
echo "Process completed."
echo "Top command output saved in top_output.txt"

# Display the contents of the saved file