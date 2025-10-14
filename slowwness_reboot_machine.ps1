Write-Output "=== Memory Check & Reboot Script Started ==="

# Threshold in MB (reboot if free memory < 200 MB)
$threshold = 200
$freeMemory = (Get-WmiObject Win32_OperatingSystem).FreePhysicalMemory / 1MB

Write-Output "Free Memory Available: $([math]::Round($freeMemory,2)) MB"
Write-Output "Threshold: $threshold MB"

if ($freeMemory -lt $threshold) {
    Write-Output "⚠️ Free memory is critically low. Initiating system reboot..."
    Restart-Computer -Force
} else {
    Write-Output "✅ Memory is healthy. No reboot required."
}

Write-Output "=== Script Completed ==="
