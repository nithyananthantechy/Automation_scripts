# Check if running as Administrator
if (-not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()
   ).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {

    Write-Host "⚠️  This script needs to run as administrator. Restarting as admin..." -ForegroundColor Yellow
    Start-Process powershell.exe "-ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

Write-Host "`n🛑 Stopping SSH service if running..." -ForegroundColor Cyan
Stop-Service sshd -ErrorAction SilentlyContinue

Write-Host "📦 Removing OpenSSH capability..." -ForegroundColor Cyan
Remove-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0

Write-Host "🧹 Removing firewall rule (if exists)..." -ForegroundColor Cyan
Remove-NetFirewallRule -DisplayName "OpenSSH Server (sshd)" -ErrorAction SilentlyContinue

Write-Host "🧼 Deleting leftover folders (if any)..." -ForegroundColor Cyan
Remove-Item -Path "C:\ProgramData\ssh" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item -Path "$env:ProgramFiles\OpenSSH" -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "`n✅ OpenSSH has been fully uninstalled and cleaned up." -ForegroundColor Green
