# ================================================
# Fix-SystemHang.ps1
# Monitors for system hangs and mitigates issues
# ================================================

# Create log directory
$LogPath = "C:\HangMonitor"
if (-not (Test-Path $LogPath)) { New-Item -Path $LogPath -ItemType Directory }

$LogFile = "$LogPath\HangLog.txt"

Write-Output "=== Hang Monitor Started ($(Get-Date)) ===" | Tee-Object -FilePath $LogFile -Append

# Function: Log system status
function Log-Status {
    $cpu = [math]::Round((Get-Counter '\Processor(_Total)\% Processor Time').CounterSamples.CookedValue,2)
    $ram = Get-CimInstance Win32_OperatingSystem | ForEach-Object { 
        [math]::Round((($_.TotalVisibleMemorySize - $_.FreePhysicalMemory) / $_.TotalVisibleMemorySize) * 100,2) 
    }
    $gpu = try { 
        (Get-Counter '\GPU Engine(*)\Utilization Percentage' -ErrorAction Stop).CounterSamples |
        Where-Object { $_.CookedValue -gt 0 } |
        Measure-Object -Property CookedValue -Average |
        Select-Object -ExpandProperty Average
    } catch { 0 }
    $gpu = [math]::Round($gpu,2)

    $status = "[$(Get-Date)] CPU: $cpu% | RAM: $ram% | GPU: $gpu%"
    Write-Output $status | Tee-Object -FilePath $LogFile -Append

    # If CPU ≥ 90%, log top 5 processes
    if ($cpu -ge 90) {
        Write-Output "[$(Get-Date)] High CPU detected, top 5 processes:" | Tee-Object -FilePath $LogFile -Append
        Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 Id, ProcessName, CPU |
        ForEach-Object {
            "   PID: $($_.Id) | Name: $($_.ProcessName) | CPU Time: $([math]::Round($_.CPU,2))"
        } | Tee-Object -FilePath $LogFile -Append
    }
}

# Function: Alert if Chrome/GtStudio are heavy
function Alert-HeavyProcess {
    $procs = Get-Process | Where-Object { $_.Name -match "chrome|gtstudio" -and $_.CPU -gt 300 }
    foreach ($p in $procs) {
        $msg = "[$(Get-Date)] ALERT: $($p.Name) (PID $($p.Id)) is consuming high CPU ($([math]::Round($p.CPU,2)))"
        Write-Output $msg | Tee-Object -FilePath $LogFile -Append

        # Popup notification for user
        Add-Type -AssemblyName PresentationFramework
        [System.Windows.MessageBox]::Show($msg, "High CPU Alert", "OK", "Warning")
    }
}

# Function: Cleanup temp + update cache (safe)
function Cleanup-System {
    Write-Output "[$(Get-Date)] Cleaning Temp + Update Cache..." | Tee-Object -FilePath $LogFile -Append
    Remove-Item "C:\Windows\SoftwareDistribution\Download\*" -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
}

# Main loop: Monitor every 30 sec
try {
    while ($true) {
        Log-Status
        Alert-HeavyProcess   # Instead of killing, alert only

        # Auto cleanup if RAM > 90%
        $ramUsage = Get-CimInstance Win32_OperatingSystem | ForEach-Object { 
            [math]::Round((($_.TotalVisibleMemorySize - $_.FreePhysicalMemory) / $_.TotalVisibleMemorySize) * 100,2) 
        }
        if ($ramUsage -gt 90) { Cleanup-System }

        Start-Sleep -Seconds 30
    }
} finally {
    Write-Output "=== Hang Monitor Stopped ($(Get-Date)) ===" | Tee-Object -FilePath $LogFile -Append
}
