# Ensure the script is run as Administrator
if (-not ([Security.Principal.WindowsPrincipal] `
    [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(`
    [Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Warning "You must run this script as Administrator."
    exit 1
}

# Define the firewall rule name
$ruleName = "OpenSSH-Server-In-TCP"

# Check if the rule already exists
$existingRule = Get-NetFirewallRule -Name $ruleName -ErrorAction SilentlyContinue

if ($existingRule) {
    # If the rule exists, ensure it is enabled
    Enable-NetFirewallRule -Name $ruleName
    Write-Host "✅ Existing SSH firewall rule enabled." -ForegroundColor Green
} else {
    # Create a new rule for port 22
    New-NetFirewallRule -Name $ruleName `
        -DisplayName "OpenSSH Server (Inbound on TCP 22)" `
        -Enabled True -Direction Inbound -Protocol TCP `
        -Action Allow -LocalPort 22
    Write-Host "✅ New firewall rule created to allow SSH (port 22)." -ForegroundColor Green
}
