param (
    [string]$TargetDate = (Get-Date -Format "yyyy-MM-dd"),
    [string[]]$Computers = @()
)

# Parse target date
$targetDateObj = [datetime]::ParseExact($TargetDate, "yyyy-MM-dd", $null)
$startOfDay = $targetDateObj
$endOfDay = $targetDateObj.AddDays(1)

Write-Host "Checking uptime between $startOfDay and $endOfDay ..." -ForegroundColor Cyan

# Function: Get uptime for a given computer
function Get-UptimeForDay {
    param (
        [string]$ComputerName
    )

    try {
        $events = Get-WinEvent -ComputerName $ComputerName -FilterHashtable @{
            LogName   = 'System'
            ID        = 6005, 6006
            StartTime = $startOfDay
            EndTime   = $endOfDay
        } -ErrorAction Stop | Sort-Object TimeCreated

        if ($events.Count -eq 0) {
            $bootTime = (Get-CimInstance Win32_OperatingSystem -ComputerName $ComputerName -ErrorAction Stop).LastBootUpTime
            if ($bootTime -lt $startOfDay) {
                $uptime = $endOfDay - $startOfDay
            }
            elseif ($bootTime -ge $startOfDay -and $bootTime -lt $endOfDay) {
                $uptime = $endOfDay - $bootTime
            }
            else {
                $uptime = [timespan]::Zero
            }
        }
        else {
            $uptime = [timespan]::Zero
            for ($i = 0; $i -lt $events.Count; $i++) {
                if ($events[$i].Id -eq 6005) {
                    $start = $events[$i].TimeCreated
                    if ($i + 1 -lt $events.Count -and $events[$i + 1].Id -eq 6006) {
                        $stop = $events[$i + 1].TimeCreated
                        $uptime += $stop - $start
                    }
                    else {
                        $uptime += $endOfDay - $start
                    }
                }
            }
        }

        return [PSCustomObject]@{
            ComputerName = $ComputerName
            Date         = $targetDateObj.ToString("dd-MMM-yyyy")
            Hours        = [math]::Floor($uptime.TotalHours)
            Minutes      = $uptime.Minutes
        }
    }
    catch {
        return [PSCustomObject]@{
            ComputerName = $ComputerName
            Date         = $targetDateObj.ToString("dd-MMM-yyyy")
            Hours        = "Error"
            Minutes      = "Error"
        }
    }
}

# Check if AD module exists
$adAvailable = Get-Module -ListAvailable -Name ActiveDirectory

if ($adAvailable) {
    Write-Host "Active Directory module found. Querying domain computers..." -ForegroundColor Green
    if (-not $Computers -or $Computers.Count -eq 0) {
        $Computers = (Get-ADComputer -Filter * -Property Name | Select-Object -ExpandProperty Name)
    }
}
else {
    Write-Host "Active Directory module not found. Checking only local computer..." -ForegroundColor Yellow
    if (-not $Computers -or $Computers.Count -eq 0) {
        $Computers = @($env:COMPUTERNAME)
    }
}

# Process each computer
$result = foreach ($comp in $Computers) {
    Get-UptimeForDay -ComputerName $comp
}

# Display result
$result | Format-Table -AutoSize
