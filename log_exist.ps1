# Define the log file path
$logFile = "C:\Program Files\Algomox\Log\aiops\aiops-agent\aiops-agent.log"

# Check if the log file exists
if (Test-Path -Path $logFile) {
    Write-Output "Yes"
} else {
    Write-Output "No"
}
