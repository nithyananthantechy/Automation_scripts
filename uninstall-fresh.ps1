# Script: Check, Uninstall and Confirm Freshservice Discovery Agent removal

$AppName = "Freshservice Discovery Agent"

function Get-FreshserviceApp {
    $app = Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* |
        Where-Object { $_.DisplayName -like "*$AppName*" }
    if (-not $app) {
        $app = Get-ItemProperty HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\* |
            Where-Object { $_.DisplayName -like "*$AppName*" }
    }
    return $app
}

# Check if installed
$installedApp = Get-FreshserviceApp

if ($installedApp) {
    Write-Output "✅ '$AppName' is installed."
    Write-Output "Display Version: $($installedApp.DisplayVersion)"
    Write-Output "Uninstall String: $($installedApp.UninstallString)"

    # Extract uninstall command and product GUID if possible
    $uninstallCmd = $installedApp.UninstallString

    if ($uninstallCmd -match 'MsiExec.exe /I\{([A-F0-9\-]+)\}') {
        # Extract product code GUID from uninstall string
        $productCode = $matches[1]
        Write-Output "Attempting to uninstall using product code: {$productCode}"

        # Run uninstall command silently
        $uninstallProcess = Start-Process -FilePath "msiexec.exe" -ArgumentList "/x{$productCode} /quiet /norestart" -Wait -PassThru

        if ($uninstallProcess.ExitCode -eq 0) {
            Write-Output "Uninstall command executed successfully."
        } else {
            Write-Output "Uninstall command finished with exit code: $($uninstallProcess.ExitCode)"
        }
    }
    else {
        Write-Output "Uninstall string format not recognized or unsupported. Please uninstall manually."
        exit 1
    }

    # Wait a moment to allow uninstall to complete properly
    Start-Sleep -Seconds 5

    # Re-check if still installed

    $installedAppAfter = Get-FreshserviceApp

    if (-not $installedAppAfter) {
        Write-Output "✅ '$AppName' has been completely uninstalled."
    } else {
        Write-Output "❌ '$AppName' is still installed after uninstall attempt."
    }

} else {
    Write-Output "❌ '$AppName' is NOT installed."
}
