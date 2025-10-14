# Get domain and login details
$domainInfo = Get-WmiObject Win32_ComputerSystem
$domain = $domainInfo.Domain
$domainIsJoined = $domainInfo.PartOfDomain
$currentUsername = $env:USERNAME
$currentUserDomain = $env:USERDOMAIN
$currentUser = "$currentUserDomain\$currentUsername"

Write-Host ""
Write-Host "Checking domain and employee ID format..." -ForegroundColor Cyan

# Check if system is domain-joined and to the correct domain
if ($domainIsJoined -and $domain -ieq "desicrew.in") {

    # Check if username starts with 'dc' and followed by digits
    if ($currentUsername -match '^dc\d{4,6}$') {
        Write-Host "Domain: $domain"
        Write-Host "✅ Logged-in employee ID format valid: $currentUsername"
    } else {
        Write-Host "⚠️ Domain is correct but username format is invalid."
        Write-Host "Username '$currentUsername' does not match expected 'dcXXXX' style."
        exit 2
    }

} else {
    Write-Host "❌ System is not joined to the required domain: desicrew.in"
    Write-Host "Current domain: $domain"
    exit 1
}
