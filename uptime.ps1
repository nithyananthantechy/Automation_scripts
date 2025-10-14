# PowerShell Script: Find PCs that were powered on between 10-Aug-2025 and 11-Aug-2025
# Run as admin on a domain controller or with admin rights to target machines

# Set your custom date range here
$startDate = Get-Date "2025-08-10"
$endDate   = Get-Date "2025-08-11"

Write-Host "Checking systems powered on between $startDate and $endDate ..." -ForegroundColor Cyan

# Get list of all computers in the domain
$computers = Get-ADComputer -Filter * -Property Name | Select-Object -ExpandProperty Name

foreach ($computer in $computers) {
    try {
        # Query the System Event Log for boot events (ID 6005 = Event Log service start)
        $events = Get-WinEvent -ComputerName $computer -FilterHashtable @{
            LogName   = 'System'
            ID        = 6005
            StartTime = $startDate
            EndTime   = $endDate
        } -ErrorAction Stop

        if ($events) {
            Write-Host "[$computer] Powered ON in this date range at:" -ForegroundColor Green
            $events | ForEach-Object {
                Write-Host "    $($_.TimeCreated)"
            }
        }
    }
    catch {
        Write-Host "Could not query $computer ($_)" -ForegroundColor Yellow
    }
}
