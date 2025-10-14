# =========================================
# Fix-WindowsSlowness.ps1
# Script to reduce Windows slowness
# Use via Algomox AIOps workflow
# =========================================

Write-Output "=== Starting Slowness Fix Script ==="

# 1. Kill high CPU processes
$highCPU = "chrome","Teams","OneDrive","am_aiops_agent_restart"
foreach ($proc in $highCPU) {
    Get-Process -Name $proc -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Write-Output "Stopped process: $proc (if running)"
}

# 2. Restart AIOps Agent (to release memory)
Write-Output "Restarting AIOps Agent..."
Stop-Process -Name "am_aiops_agent" -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 3
$agentPath = "C:\Program Files\Algomox\Bin\aiops\am_aiops_agent.exe"
if (Test-Path $agentPath) {
    Start-Process $agentPath
    Write-Output "AIOps Agent restarted successfully."
} else {
    Write-Output "Agent binary not found at $agentPath"
}

# 3. Clear Temp files
$temps = @("C:\Windows\Temp","$env:TEMP")
foreach ($path in $temps) {
    if (Test-Path $path) {
        try {
            Get-ChildItem -Path $path -Recurse -Force -ErrorAction SilentlyContinue | 
                Remove-Item -Force -Recurse -ErrorAction SilentlyContinue
            Write-Output "Cleared temp files at: $path"
        } catch {
            Write-Output "Failed to clear temp files at: $path"
        }
    }
}

# 4. Restart Windows Explorer (UI refresh if laggy)
$explorer = Get-Process explorer -ErrorAction SilentlyContinue
if ($explorer) {
    Stop-Process -Name explorer -Force
    Start-Sleep -Seconds 2
    Start-Process explorer.exe
    Write-Output "Windows Explorer restarted."
}

# 5. Flush DNS cache (small performance boost for network)
ipconfig /flushdns | Out-Null
Write-Output "Flushed DNS cache."

Write-Output "=== Slowness Fix Completed. Reboot if issue continues. ==="
