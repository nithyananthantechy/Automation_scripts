# Install OpenSSH Server
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0 -ErrorAction Stop

# Set the OpenSSH Server service to automatic and start it
Set-Service -Name sshd -StartupType Automatic
Start-Service -Name sshd

# Optional: enable the agent service if you want it too
Set-Service -Name ssh-agent -StartupType Automatic
Start-Service -Name ssh-agent

# Configure Windows Defender Firewall to allow inbound SSH (TCP 22)
# First check if a rule already exists
$rule = Get-NetFirewallRule -DisplayName "OpenSSH-Server-In-TCP" -ErrorAction SilentlyContinue

if (-not $rule) {
    New-NetFirewallRule -Name "OpenSSH-Server-In-TCP" `
        -DisplayName "OpenSSH-Server-In-TCP" `
        -Enabled True -Direction Inbound -Protocol TCP `
        -Action Allow -LocalPort 22
} else {
    # Make sure the existing rule is enabled
    Set-NetFirewallRule -DisplayName "OpenSSH-Server-In-TCP" -Enabled True
}

Write-Host "✅ OpenSSH installed, service started, and firewall port 22 opened."
