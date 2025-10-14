<#
========================================================================
Fix-WindowsSystemIssues.ps1
Comprehensive Windows system repair script
Features:
- Fix system slowness
- Kill high CPU/memory processes
- Clear temp files
- Fix network slowness
- Repair corrupted system files (SFC/DISM)
- Reset Windows Update components
- Check and install pending updates
- Optional reboot reminder
========================================================================
#>

param(
    [switch]$ForceNetworkReset,  # Restart NIC if specified
    [switch]$ForceReboot         # Reboot after script if specified
)

Write-Output "=== Starting Comprehensive System Fix Script ==="

# =========================
# 1. Kill High CPU/Memory Processes
# =========================
$highCPU = "chrome","Teams","OneDrive","am_aiops_agent_restart"
foreach ($proc in $highCPU) {
    Get-Process -Name $proc -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Write-Output "Stopped process: $proc (if running)"
}

# =========================
# 2. Restart AIOps Agent
# =========================
$agentPath = "C:\Program Files\Algomox\Bin\aiops\am_aiops_agent.exe"
if (Test-Path $agentPath) {
    Stop-Process -Name "am_aiops_agent" -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 3
    Start-Process $agentPath
    Write-Output "AIOps Agent restarted successfully."
} else {
    Write-Output "Agent binary not found at $agentPath"
}

# =========================
# 3. Clear Temp Files
# =========================
$temps = @("C:\Windows\Temp","$env:TEMP")
foreach ($path in $temps) {
    if (Test-Path $path) {
        try {
            Get-ChildItem -Path $path -Recurse -Force -ErrorAction SilentlyContinue | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue
            Write-Output "Cleared temp files at: $path"
        } catch {
            Write-Output "Failed to clear temp files at: $path"
        }
    }
}

# =========================
# 4. Fix Network Slowness
# =========================
Write-Output "Flushing DNS cache..."
ipconfig /flushdns | Out-Null

Write-Output "Resetting Winsock..."
netsh winsock reset | Out-Null

Write-Output "Resetting TCP/IP stack..."
netsh int ip reset | Out-Null

Write-Output "Clearing ARP cache..."
arp -d * | Out-Null

Write-Output "Releasing and renewing IP..."
ipconfig /release | Out-Null
Start-Sleep -Seconds 3
ipconfig /renew | Out-Null

Write-Output "Flushing NetBIOS cache..."
nbtstat -R | Out-Null
nbtstat -RR | Out-Null

if ($ForceNetworkReset) {
    $adapter = Get-NetAdapter | Where-Object { $_.Status -eq "Up" } | Select-Object -First 1
    if ($adapter) {
        Write-Output "Restarting network adapter: $($adapter.Name)"
        Disable-NetAdapter -Name $adapter.Name -Confirm:$false
        Start-Sleep -Seconds 5
        Enable-NetAdapter -Name $adapter.Name -Confirm:$false
    }
}

# =========================
# 5. Repair System Files (SFC + DISM)
# =========================
Write-Output "Running SFC /scannow..."
sfc /scannow

Write-Output "Running DISM RestoreHealth..."
DISM /Online /Cleanup-Image /RestoreHealth

# =========================
# 6. Reset Windows Update Components
# =========================
Write-Output "Resetting Windows Update components..."
net stop wuauserv
net stop cryptSvc
net stop bits
net stop msiserver

ren C:\Windows\SoftwareDistribution SoftwareDistribution.old
ren C:\Windows\System32\catroot2 catroot2.old

net start wuauserv
net start cryptSvc
net start bits
net start msiserver

# =========================
# 7. Optional: Install Pending Updates
# =========================
try {
    Install-Module PSWindowsUpdate -Force -Confirm:$false -ErrorAction Stop
    Import-Module PSWindowsUpdate -ErrorAction Stop
    Write-Output "Checking for Windows Updates..."
    Get-WindowsUpdate -MicrosoftUpdate -AcceptAll -IgnoreReboot | Out-Null
    Write-Output "Windows Updates checked/applied if pending."
} catch {
    Write-Output "PSWindowsUpdate module could not run. Manual update may be required."
}

# =========================
# 8. Optional Reboot Reminder
# =========================
if ($ForceReboot) {
    Write-Output "Rebooting system as requested..."
    Restart-Computer -Force
} else {
    Write-Output "=== System Fix Completed. Reboot may be required if issues persist. ==="
}
