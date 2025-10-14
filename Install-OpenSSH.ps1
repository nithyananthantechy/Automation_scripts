# ====================================================
# Install-OpenSSH.ps1
# Fix OpenSSH installation + configure service + firewall
# ====================================================

Write-Output "=== Installing OpenSSH Server ==="

# Step 1: Try to install OpenSSH Server via Windows Capability
try {
    Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0 -ErrorAction Stop
    Write-Output "OpenSSH capability installed successfully."
}
catch {
    Write-Warning "OpenSSH capability installation failed. Error: $_"
    Write-Output "Attempting installation via optional features (DISM)..."

    # Alternate DISM installation method
    dism /Online /Add-Capability /CapabilityName:OpenSSH.Server~~~~0.0.1.0

    if ($LASTEXITCODE -ne 0) {
        Write-Error "OpenSSH installation failed using DISM. Please check if Windows Update or local sources are available."
        exit 1
    }
}

# Step 2: Configure SSHD Service
try {
    Set-Service -Name sshd -StartupType Automatic -ErrorAction Stop
    Start-Service -Name sshd
    Write-Output "sshd service configured and started."
}
catch {
    Write-Error "Failed to configure/start sshd service. Please verify installation."
    exit 1
}

# Step 3: Configure Firewall Rule for SSH
try {
    # Remove existing rule if any
    if (Get-NetFirewallRule -DisplayName "OpenSSH-Server-In-TCP" -ErrorAction SilentlyContinue) {
        Remove-NetFirewallRule -DisplayName "OpenSSH-Server-In-TCP"
    }

    # Add rule for port 22 inbound
    New-NetFirewallRule -Name "OpenSSH-Server-In-TCP" `
        -DisplayName "OpenSSH-Server-In-TCP" `
        -Enabled True -Direction Inbound `
        -Protocol TCP -Action Allow -LocalPort 22

    Write-Output "Firewall rule created for SSH (port 22)."
}
catch {
    Write-Error "Failed to configure firewall rule. Error: $_"
    exit 1
}

Write-Output "=== OpenSSH installation and configuration completed successfully ==="
