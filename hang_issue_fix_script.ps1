# ===================================================
# Fix-SystemHangPermanent.ps1
# Monitor + Auto-fix high CPU/RAM without killing production apps
# ===================================================

$LogPath = "C:\HangMonitor"
if (-not (Test-Path $LogPath)) { New-Item -Path $LogPath -ItemType Directory }
$LogFile = "$LogPath\HangLog.txt"

Write-Output "=== Permanent Hang Fix Started ($(Get-Date)) ===" | Tee-Object -FilePath $LogFile -Append

# Track consecutive high CPU cycles
$HighCpuCount = 0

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

    return @{CPU=$cpu; RAM=$ram}
}

function Cleanup-System {
    Write-Output "[$(Get-Date)] Running Cleanup..." | Tee-Object -FilePath $LogFile -Append
    Remove-Item "C:\Windows\SoftwareDistribution\Download\*" -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
}

function Mitigate-HighCPU {
    Write-Output "[$(Get-Date)] Mitigation Triggered (High CPU detected)..." | Tee-Object -FilePath $LogFile -Append

    # Restart Windows Update services
    Write-Output "Stopping Windows Update services..." | Tee-Object -FilePath $LogFile -Append
    Stop-Service -Name wuauserv -Force -ErrorAction SilentlyContinue
    Stop-Service -Name trustedinstaller -Force -ErrorAction SilentlyContinue

    # Restart Bitdefender service if found
    if (Get-Service -Name BDSSVC -ErrorAction SilentlyContinue) {
        Write-Output "Restarting Bitdefender service..." | Tee-Object -FilePath $LogFile -Append
        Restart-Service -Name BDSSVC -Force -ErrorAction SilentlyContinue
    }

    # Run cleanup
    Cleanup-System
}

try {
    while ($true) {
        $stats = Log-Status
        $cpu = $stats.CPU
        $ram = $stats.RAM

        if ($cpu -ge 90) {
            $HighCpuCount++
            Write-Output "[$(Get-Date)] High CPU count = $HighCpuCount" | Tee-Object -FilePath $LogFile -Append
        } else {
            $HighCpuCount = 0
        }

        # If CPU high for 3 consecutive checks → run mitigation
        if ($HighCpuCount -ge 3) {
            Mitigate-HighCPU
            $HighCpuCount = 0
        }

        # If RAM > 90% → cleanup immediately
        if ($ram -gt 90) { Cleanup-System }

        Start-Sleep -Seconds 30
    }
} finally {
    Write-Output "=== Permanent Hang Fix Stopped ($(Get-Date)) ===" | Tee-Object -FilePath $LogFile -Append
}
