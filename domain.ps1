# Get domain name from system
$domain = (Get-WmiObject Win32_ComputerSystem).Domain
$domainIsJoined = (Get-WmiObject Win32_ComputerSystem).PartOfDomain

# Get currently logged-in user (in format DOMAIN\Username)
$currentUser = $env:USERDOMAIN + "\" + $env:USERNAME

Write-Host ""
Write-Host "Checking domain membership..." -ForegroundColor Cyan

if ($domainIsJoined -and $domain -ieq "desicrew.in") {
    Write-Host "✅ System is joined to domain: $domain" -ForegroundColor Green
    Write-Host "✅ Logged-in user: $currentUser"
} else {
    Write-Host "❌ System is NOT joined to the required domain (desicrew.in)." -ForegroundColor Red
    Write-Host "Current domain: $domain"
    exit 1
}
