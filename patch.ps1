# Filename: Check-WindowsUpdateStatus.ps1

# Run as Administrator

# Check if the script is run with admin privileges
If (-NOT ([Security.Principal.WindowsPrincipal] `
    [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(`
    [Security.Principal.WindowsBuiltinRole]::Administrator)) {
    Write-Warning "Please run this script as Administrator!"
    exit
}

# Get Installed Updates
Write-Host "Fetching installed updates..." -ForegroundColor Cyan
$installedUpdates = Get-HotFix | Select-Object Description, HotFixID, InstalledOn

# Display Installed Updates
Write-Host "`n====== Installed Updates ======" -ForegroundColor Green
$installedUpdates | Format-Table -AutoSize

# Check for Pending Updates
Write-Host "`nChecking for pending or failed updates..." -ForegroundColor Cyan

# Use Windows Update Session COM object
$updateSession = New-Object -ComObject Microsoft.Update.Session
$updateSearcher = $updateSession.CreateUpdateSearcher()
$searchResult = $updateSearcher.Search("IsInstalled=0")

# Display Pending Updates
Write-Host "`n====== Pending / Not Installed Updates ======" -ForegroundColor Yellow
if ($searchResult.Updates.Count -eq 0) {
    Write-Host "No pending updates found!" -ForegroundColor Green
} else {
    foreach ($update in $searchResult.Updates) {
        Write-Host "Title       : $($update.Title)"
        Write-Host "KB Article  : $($update.KBArticleIDs -join ', ')"
        Write-Host "Description : $($update.Description.Substring(0, [Math]::Min(100, $update.Description.Length)))`n"
    }
}

# Optional: Save the results to a file
$logPath = "$env:USERPROFILE\Desktop\WindowsUpdateStatus.txt"
"====== Installed Updates ======" | Out-File $logPath
$installedUpdates | Format-Table | Out-File -Append $logPath

"====== Pending / Not Installed Updates ======" | Out-File -Append $logPath
if ($
