# =====================================
# Fix-GTStudioAnnotationSave.ps1
# Extended fix + browser restart
# =====================================

Write-Output "=== Starting GT Studio Annotation Save Fix ($(Get-Date)) ==="

# Kill browser processes
Write-Output "Closing browsers..."
Stop-Process -Name "msedge","chrome" -Force -ErrorAction SilentlyContinue

# Clear browser storage (IndexedDB + Service Worker cache)
$edgeProfile   = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default"
$chromeProfile = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default"

$browserStores = @(
    "$edgeProfile\IndexedDB",
    "$edgeProfile\Service Worker\CacheStorage",
    "$chromeProfile\IndexedDB",
    "$chromeProfile\Service Worker\CacheStorage"
)

foreach ($path in $browserStores) {
    if (Test-Path $path) {
        Write-Output "Clearing browser storage: $path"
        Remove-Item -Path $path\* -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# Flush DNS
Write-Output "Flushing DNS cache..."
ipconfig /flushdns | Out-Null

# Reset Winsock
Write-Output "Resetting Winsock..."
netsh winsock reset | Out-Null

# Relaunch browser with GT Studio login page
$gtUrl = "https://jarvis.playment.io/"
Write-Output "Reopening GT Studio login page..."
Start-Process "msedge.exe" $gtUrl  # Change to chrome.exe if using Chrome

Write-Output "=== Fix Completed (please re-login to GT Studio) ==="
