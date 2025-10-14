# -------- CONFIG ---------
$WebhookURL = "https://script.google.com/macros/s/AKfycbw-eWzskx0q-ENjGkQRyz8YZ5ZQ5QcR2OzdYpdKtbTKA0pD0UeaBdAbKsazTAtzq0U/exec"
$AppName = "Freshservice Discovery Agent"
# -------------------------

# Get IP address
$IP = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.InterfaceAlias -notlike "*Loopback*"} | Select-Object -First 1).IPAddress

# Get system info
$Hostname = $env:COMPUTERNAME
$Username = $env:USERNAME
$Domain = $env:USERDOMAIN

# Check if the app is installed
$installedApp = Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* |
    Where-Object { $_.DisplayName -like "*$AppName*" }

if (-not $installedApp) {
    $installedApp = Get-ItemProperty HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\* |
        Where-Object { $_.DisplayName -like "*$AppName*" }
}

if ($installedApp) {
    $AppStatus = "Installed"
    $AppVersion = $installedApp.DisplayVersion
    $UninstallString = $installedApp.UninstallString
} else {
    $AppStatus = "Not Installed"
    $AppVersion = ""
    $UninstallString = ""
}

# Prepare JSON payload
$payload = @{
    IP = $IP
    Hostname = $Hostname
    Username = $Username
    Domain = $Domain
    AppStatus = $AppStatus
    AppVersion = $AppVersion
    UninstallString = $UninstallString
} | ConvertTo-Json -Depth 5

# Send to Google Sheet
try {
    Invoke-RestMethod -Uri $WebhookURL -Method Post -Body $payload -ContentType 'application/json'
    Write-Output "✅ Log sent to Google Sheet successfully."
} catch {
    Write-Output "❌ Failed to send log: $_"
}
