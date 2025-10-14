# Run as Administrator

Write-Host "=== Installing OpenSSH Server ==="
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0

Write-Host "=== Starting and Enabling SSH Server ==="
Start-Service sshd
Set-Service -Name sshd -StartupType Automatic

# Optional: Enable SSH-Agent service if you use key authentication
Set-Service -Name ssh-agent -StartupType Automatic
Start-Service ssh-agent

Write-Host "=== Allowing Port 22 in Windows Firewall ==="
if (-not (Get-NetFirewallRule -DisplayName "OpenSSH Port 22" -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -Name "OpenSSH-Port-22" `
        -DisplayName "OpenSSH Port 22" `
        -Enabled True `
        -Direction Inbound `
        -Protocol TCP `
        -Action Allow `
        -LocalPort 22
}

Write-Host "=== Verifying SSH Service Status ==="
Get-Service sshd

Write-Host "=== Setup Complete. You can now connect via SSH on port 22. ==="
