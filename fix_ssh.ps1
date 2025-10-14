# Ensure the script is run as Administrator
if (-not ([Security.Principal.WindowsPrincipal] `
    [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(`
    [Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Warning "Please run this script as Administrator."
    exit 1
}

Write-Host ""
Write-Host "STEP 1: Checking SSH service status..."
$sshd = Get-Service -Name "sshd" -ErrorAction SilentlyContinue

if ($sshd -and $sshd.Status -eq "Running") {
    Write-Host "SSH service is running."
} elseif ($sshd) {
    Write-Host "SSH service is found but not running. Starting it..."
    Start-Service sshd
    Set-Service sshd -StartupType Automatic
} else {
    Write-Host "SSH service not found. It may require reinstallation."
}

Write-Host ""
Write-Host "STEP 2: Checking if port 22 is listening..."
$portListening = netstat -an | findstr ":22"

if ($portListening) {
    Write-Host "Port 22 is listening."
} else {
    Write-Host "Port 22 is not listening. SSH server may need to be reinstalled."
}

Write-Host ""
Write-Host "STEP 3: Checking Firewall Rule for port 22..."
$firewallRule = Get-NetFirewallRule -Name "ssh" -ErrorAction SilentlyContinue

if ($firewallRule) {
    Write-Host "Firewall rule 'ssh' exists. Enabling it..."
    Enable-NetFirewallRule -Name "ssh"
} else {
    Write-Host "Creating new firewall rule for port 22..."
    New-NetFirewallRule -DisplayName "ssh" -Name "ssh" -Direction Inbound `
        -Action Allow -Protocol TCP -LocalPort 22 -Enabled True
}

Write-Host ""
Write-Host "STEP 4: Displaying IP configuration..."
Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike "169.*" } | Format-Table -AutoSize

Write-Host ""
Write-Host "STEP 5: Testing local SSH access..."
try {
    ssh localhost -o ConnectTimeout=5
    Write-Host "Local SSH access to localhost works."
} catch {
    Write-Host "Local SSH access failed. Reinstalling OpenSSH Server..."

    Write-Host "Removing OpenSSH Server if installed..."
    Remove-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0 -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 5

    Write-Host "Installing OpenSSH Server..."
    Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0

    Write-Host "Starting and enabling SSH services..."
    Start-Service sshd
    Set-Service sshd -StartupType Automatic
    Set-Service ssh-agent -StartupType Automatic
    Start-Service ssh-agent

    Write-Host "Checking if port 22 is now listening..."
    netstat -an | findstr ":22"
}

Write-Host ""
Write-Host "Script execution completed. SSH service should now be active."
