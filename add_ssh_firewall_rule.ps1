# Check if running as administrator
if (-not ([Security.Principal.WindowsPrincipal] `
    [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(`
    [Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Warning "You must run this script as Administrator."
    exit 1
}

# Define rule parameters
$ruleName = "ssh"

# Check if the rule already exists
$existingRule = Get-NetFirewallRule -Name $ruleName -ErrorAction SilentlyContinue

if ($existingRule) {
    Write-Host "⚠️ Firewall rule '$ruleName' already exists. Skipping creation." -ForegroundColor Yellow
} else {
    # Create new inbound rule for port 22
    New-NetFirewallRule -DisplayName $ruleName `
        -Name $ruleName `
        -Direction Inbound `
        -Action Allow `
        -Protocol TCP `
        -LocalPort 22 `
        -Enabled True

    Write-Host "✅ Firewall rule '$ruleName' created to allow SSH (port 22)." -ForegroundColor Green
}
