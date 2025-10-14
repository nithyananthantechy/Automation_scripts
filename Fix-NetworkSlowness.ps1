# =========================================
# Fix-NetworkSlowness.ps1
# Script to resolve common Windows network slowness issues
# Use via Algomox AIOps workflow
# =========================================

Write-Output "=== Starting Network Slowness Fix Script ==="

# 1. Flush DNS cache
Write-Output "Flushing DNS cache..."
ipconfig /flushdns | Out-Null

# 2. Reset Winsock (fixes socket corruption)
Write-Output "Resetting Winsock..."
netsh winsock reset | Out-Null

# 3. Reset TCP/IP stack
Write-Output "Resetting TCP/IP stack..."
netsh int ip reset | Out-Null

# 4. Clear ARP cache
Write-Output "Clearing ARP cache..."
arp -d * | Out-Null

# 5. Release and renew IP address
Write-Output "Releasing and renewing IP..."
ipconfig /release | Out-Null
Start-Sleep -Seconds 3
ipconfig /renew | Out-Null

# 6. Flush NetBIOS cache
Write-Output "Flushing NetBIOS cache..."
nbtstat -R | Out-Null
nbtstat -RR | Out-Null

# 7. Optional – Disable/Enable network adapter (soft reset)
$adapter = Get-NetAdapter | Where-Object { $_.Status -eq "Up" } | Select-Object -First 1
if ($adapter) {
    Write-Output "Restarting network adapter: $($adapter.Name)"
    Disable-NetAdapter -Name $adapter.Name -Confirm:$false
    Start-Sleep -Seconds 5
    Enable-NetAdapter -Name $adapter.Name -Confirm:$false
} else {
    Write-Output "No active adapter found to restart."
}

Write-Output "=== Network Slowness Fix Completed. A reboot may be required. ==="
