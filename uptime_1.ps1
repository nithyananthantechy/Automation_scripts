# ----------------------------
# Calculate uptime for a specific date
# ----------------------------

# Set the date you want to check (change here)
$targetDate = Get-Date "2025-08-12"

# Date range for the target date
$dayStart = $targetDate.Date
$dayEnd = $dayStart.AddDays(1)

# Get power on/off events from System log
$events = Get-WinEvent -FilterHashtable @{
    LogName   = 'System'
    Id        = 6005, 6006
    StartTime = $dayStart.AddDays(-1) # a day earlier to catch carry-over
    EndTime   = $dayEnd
} | Sort-Object TimeCreated

# Track uptime
$uptime = [TimeSpan]::Zero
$lastStart = $null

foreach ($event in $events) {
    if ($event.Id -eq 6005) {
        # System started
        $startTime = $event.TimeCreated
        if ($startTime -lt $dayStart) { $startTime = $dayStart }
        $lastStart = $startTime
    }
    elseif ($event.Id -eq 6006 -and $lastStart) {
        # System shutdown
        $stopTime = $event.TimeCreated
        if ($stopTime -gt $dayEnd) { $stopTime = $dayEnd }
        $uptime += ($stopTime - $lastStart)
        $lastStart = $null
    }
}

# If system was still running past midnight into next day
if ($lastStart -and $lastStart -lt $dayEnd) {
    $uptime += ($dayEnd - $lastStart)
}

Write-Host "$($targetDate.ToString('dd-MMM-yyyy')) uptime: $($uptime.Hours) hours $($uptime.Minutes) minutes" -ForegroundColor Cyan
