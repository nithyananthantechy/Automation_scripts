# ==============================================
# fresh_install.ps1
# Automates Freshservice Discovery Agent installation
# Run this script in Administrator PowerShell
# ==============================================

# ========================
# CONFIGURATION
# ========================
$InstallerUrl  = "https://github.com/nithyananthantechy/fresh_service_agent/raw/main/fs-windows-agent-3.8.0.msi"
$InstallerPath = "C:\Windows\Temp\fs-windows-agent.msi"
$LogPath       = "C:\freshservice_install.log"

# Replace with your Freshservice registration token
$Token = "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJwb3J0YWxfdXJsIjoiaHR0cHM6Ly9kaXNjb3ZlcnktaW5kLmZyZXNoc2VydmljZS5jb20iLCJhY2NvdW50X2Z1bGxfZG9tYWluIjoiaHR0cHM6Ly9kZXNpY3Jldy5mcmVzaHNlcnZpY2UuY29tIiwiYWNjb3VudF9pZCI6NDA2MzI4LCJyZWdfa2V5X3JlZ2VuZXJhdGVkX2Vwb2NoIjoxNzQ5MjA1NTA2fQ._1dlZBPgoduLNdue4Glz9XRMAz_ZhWXD0TBV2JC_5e4"

# Replace with your Freshservice tenant URL
$ServerUrl = "https://desicrew.freshservice.com"

Write-Output "=== Freshservice Agent Installation Started ==="

# ========================
# CHECK IF ALREADY INSTALLED
# ========================
$service = Get-Service -Name "FreshserviceAgent" -ErrorAction SilentlyContinue
if ($service) {
    Write-Output "Freshservice Agent service already exists. Skipping installation."
    exit 0
}

# ========================
# DOWNLOAD MSI
# ========================
if (-Not (Test-Path $InstallerPath)) {
    Write-Output "Downloading Freshservice Agent installer..."
    try {
        Invoke-WebRequest -Uri $InstallerUrl -OutFile $InstallerPath -UseBasicParsing
        Write-Output "✅ Download completed: $InstallerPath"
    } catch {
        Write-Error "❌ Failed to download installer. Please verify the URL: $InstallerUrl"
        exit 1
    }
} else {
    Write-Output "Installer already exists at $InstallerPath"
}

# Validate file size (must be > 1MB)
if ((Get-Item $InstallerPath).Length -lt 1000000) {
    Write-Error "❌ Downloaded file is too small. Likely invalid MSI."
    exit 1
}

# ========================
# RUN INSTALLER
# ========================
Write-Output "Running installer..."
$msiArgs = "/i `"$InstallerPath`" REGISTRATION_TOKEN=`"$Token`" SERVER_URL=`"$ServerUrl`" /qn /norestart /l*v `"$LogPath`""
$process = Start-Process msiexec.exe -ArgumentList $msiArgs -Wait -PassThru

if ($process.ExitCode -eq 0 -or $process.ExitCode -eq 3010) {
    Write-Output "✅ MSI installation command completed (Exit code: $($process.ExitCode))"
} else {
    Write-Error "❌ MSI installer failed with exit code $($process.ExitCode). Check $LogPath for details."
    exit 1
}

# ========================
# VERIFY SERVICE
# ========================
Start-Sleep -Seconds 5
$service = Get-Service -Name "FreshserviceAgent" -ErrorAction SilentlyContinue
if (-not $service) {
    # fallback: search by name or display name containing "fresh"
    $service = Get-Service | Where-Object { $_.Name -match "fresh" -or $_.DisplayName -match "fresh" }
}

if ($service) {
    Write-Output "✅ Freshservice Agent service detected: $($service.DisplayName) (Status: $($service.Status))"
} else {
    Write-Error "❌ Freshservice Agent service not found. Check $LogPath for errors."
}

Write-Output "=== Installation Script Completed ==="
