# Ensure running as Administrator
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Restarting script with Administrator privileges..."
    Start-Process powershell.exe "-ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

# Step 1: Check if OpenSSH Server is installed
$sshServer = Get-WindowsCapability -Online | Where-Object Name -like 'OpenSSH.Server*'
if ($sshServer.State -ne 'Installed') {
    Write-Host "Installing OpenSSH Server..."
    Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0 -ErrorAction Stop
    Write-Host "OpenSSH Server installed successfully."
} else {
    Write-Host "OpenSSH Server is already installed."
}

# Step 2: Start sshd service
Write-Host "Starting sshd service..."
Start-Service sshd -ErrorAction SilentlyContinue

# Step 3: Configure sshd to start automatically
Write-Host "Setting sshd service to Automatic startup..."
Set-Service -Name sshd -StartupType Automatic

# Step 4: Configure Firewall for SSH on port 322322
$ruleName = "OpenSSH Server (Custom Port 322322)"
if (-not (Get-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue)) {
    Write-Host "Adding firewall rule for SSH on port 322322..."
    New-NetFirewallRule -Name "sshd-322322" -DisplayName $ruleName `
        -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 322322
} else {
    Write-Host "Firewall rule for port 322322 already exists."
}

# Step 5: Success message
Write-Host "OpenSSH Server setup completed successfully."
Write-Host "You can now connect using: ssh <your_windows_username>@<machine_ip> -p 322322"
