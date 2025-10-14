Write-Output "=== System Remediation Script Started ==="

# 1. Collect system resource usage
$cpu = (Get-Counter '\Processor(_Total)\% Processor Time').CounterSamples.CookedValue
$mem = (Get-WmiObject Win32_OperatingSystem).FreePhysicalMemory / 1MB
$disk = Get-WmiObject Win32_LogicalDisk -Filter "DeviceID='C:'"

Write-Output "CPU Usage: $([math]::Round($cpu,2)) %"
Write-Output "Free Memory: $([math]::Round($mem,2)) MB"
Write-Output "Free Disk Space: $([math]::Round(($disk.FreeSpace/1GB),2)) GB"

# 2. Find top 5 processes consuming CPU
Write-Output "`nTop 5 High CPU Processes:"
Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 | Format-Table -AutoSize

# 3. Kill any "Not Responding" processes
$hung = Get-Process | Where-Object { $_.Responding -eq $false }
if ($hung) {
    Write-Output "`nKilling hung processes..."
    $hung | ForEach-Object { Stop-Process -Id $_.Id -Force }
} else {
    Write-Output "`nNo hung processes found."
}

# 4. Clear temp files
Write-Output "`nClearing temporary files..."
Remove-Item "C:\Windows\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item "$env:LOCALAPPDATA\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue

# 5. Restart Windows Update services (common cause of patch slowness)
Write-Output "`nRestarting Windows Update related services..."
$services = "wuauserv","bits","cryptsvc","msiserver"
foreach ($svc in $services) {
    if (Get-Service -Name $svc -ErrorAction SilentlyContinue) {
        Restart-Service -Name $svc -Force
    }
}

Write-Output "`n=== Remediation Completed ==="
