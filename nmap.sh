#!/bin/bash

echo "Enter the website URL to scan with nmap:"
read web_site

nmap $web_site > nmap_scan_results.txt

if [ $? -eq 0 ] ;
then
    echo "nmap scan completed successfully!"
else
    echo "nmap scan failed!"
fi

echo "nmap scan process completed."

echo "nmap scan results saved in nmap_scan_results.txt"

echo "Displaying the contents of nmap_scan_results.txt:"
cat nmap_scan_results.txt
echo "nmap scan results displayed."
