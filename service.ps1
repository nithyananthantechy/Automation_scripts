# Restart-AIOpsAgent.ps1
# Script to restart the AIOpsAgent service

$serviceName = "AIOpsAgent"

Write-Host "Stopping service $serviceName ..."
net stop $serviceName

Start-Sleep -Seconds 5   # wait a few seconds before starting

Write-Host "Starting service $serviceName ..."
net start $serviceName

Write-Host "$serviceName has been restarted successfully."
