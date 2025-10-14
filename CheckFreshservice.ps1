# Script: Check if "Freshservice Discovery Agent" is installed

$AppName = "Freshservice Discovery Agent"

# Search in both 32-bit and 64-bit Uninstall registry paths
$installedApp = Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* |
    Where-Object { $_.DisplayName -like "*$AppName*" }

if (-not $installedApp) {
    $installedApp = Get-ItemProperty HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\* |
        Where-Object { $_.DisplayName -like "*$AppName*" }
}

if ($installedApp) {
    Write-Output "✅ '$AppName' is installed."
    Write-Output "Display Version: $($installedApp.DisplayVersion)"
    Write-Output "Uninstall String: $($installedApp.UninstallString)"
} else {
    Write-Output "❌ '$AppName' is NOT installed."
}
