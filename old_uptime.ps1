# PowerShell Script: Find PCs that were powered on yesterday
# Run as admin on a domain controller or with admin rights to target machines

# Get yesterday's date (midnight to midnight range)
$yesterdayStart = (Get-Date).AddDays(-1).Date
$yesterdayEnd = $yesterdayStart.AddDays(1)

# Get list of all computers in the domain
$computers = Get-ADComputer -Filter * -Property Name | Select-Object -ExpandProperty Name

Write-Host "Checking systems powered on between $yesterdayStart and $yesterdayEnd ..." -ForegroundColor Cyan

foreach ($computer in $computers) {
    try {
        # Query the System Event Log for boot events (ID 6005 = Event Log service start)
        $events = Get-WinEvent -ComputerName $computer -FilterHashtable @{
            LogName   = 'System'
            ID        = 6005
            StartTime = $yesterdayStart
            EndTime   = $yesterdayEnd
        } -ErrorAction Stop

        if ($events) {
            Write-Host "[$computer] Powered ON yesterday at:" -ForegroundColor Green
            $events | ForEach-Object {
                Write-Host "    $($_.TimeCreated)"
            }
        }
    }
    catch {
        Write-Host "Could not query $computer ($_)" -ForegroundColor Yellow
    }
}
