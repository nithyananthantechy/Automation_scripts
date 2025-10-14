# =====================================
# Fix-GTStudioAnnotationSave.ps1
# Extended fix for retry saving issue in GT Studio (web app)
# =====================================

Write-Output "=== Starting GT Studio Annotation Save Fix ($(Get-Date)) ==="

# 1. Clear browser cache + IndexedDB (important for annotation saves)
$chromeProfile = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default"
$edgeProfile   = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default"

$browserStores = @(
    "$chromeProfile\IndexedDB",
    "$chromeProfile\Service Worker\CacheStorage",
    "$edgeProfile\IndexedDB",
    "$edgeProfile\Service Worker\CacheStorage"
)

foreach ($path in $browserStores) {
    if (Test-Path $path) {
        Write-Output "Clearing browser storage: $path"
        Remove-Item -Path $path\* -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# 2. Flush DNS cache
Write-Output "Flushing DNS cache..."
ipconfig /flushdns | Out-Null

# 3. Reset Winsock
Write-Output "Resetting Winsock..."
netsh winsock reset | Out-Null

# 4. Test connectivity to GT Studio API (annotation service)
$apiUrl = "https://jarvis.playment.io/api/annotations"   # <-- Adjust if needed
try {
    $response = Invoke-WebRequest -Uri $apiUrl -UseBasicParsing -TimeoutSec 10
    Write-Output "GT Studio API status: $($response.StatusCode)"
} catch {
    Write-Output "Failed to reach GT Studio API: $($_.Exception.Message)"
}

Write-Output "=== Fix Completed ==="
