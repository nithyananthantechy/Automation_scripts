# Output file path
$outputFile = "$env:USERPROFILE\Desktop\SystemInfo.txt"

# Get system information
"===== SYSTEM INFORMATION =====" | Out-File $outputFile
systeminfo | Out-File $outputFile -Append

# Get IP details
"`n===== IP DETAILS =====" | Out-File $outputFile -Append
Get-NetIPAddress | Out-File $outputFile -Append

# Optional: Also include default gateway & DNS info
"`n===== NETWORK CONFIGURATION =====" | Out-File $outputFile -Append
ipconfig /all | Out-File $outputFile -Append

Write-Host "System and IP information saved to: $outputFile"
