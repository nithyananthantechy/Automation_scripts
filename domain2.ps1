# Check domain info
$domainInfo = Get-CimInstance Win32_ComputerSystem
$domain = $domainInfo.Domain
$domainIsJoined = $domainInfo.PartOfDomain
$loggedInUser = $domainInfo.UserName  # Format: DOMAIN\username

Write-Host ""
Write-Host "Checking domain and logged-in employee ID format..."

if ($domainIsJoined -and $domain -ieq "desicrew.in") {
    if ($loggedInUser -match '^DESICREW\\dc\d{4,6}$') {
        Write-Host "Domain: $domain"
        Write-Host "Valid employee ID format: $loggedInUser"
    } else {
        Write-Host "Domain is correct but logged-in user format is invalid: $loggedInUser"
        exit 2
    }
} else {
    Write-Host "System is not joined to required domain. Current domain: $domain"
    exit 1
}
