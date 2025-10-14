# =====================================
# Fix-GTStudioWebSaveIssue.ps1
# Web client cleanup for GT Studio saving issues
# =====================================

Write-Output "=== Starting GT Studio WebApp Fix ($(Get-Date)) ==="

# 1. Clear Edge/Chrome/Chromium cache (adjust browser name if needed)
$browserData = @(
    "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache",
    "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache"
)

foreach ($path in $browserData) {
    if (Test-Path $path) {
        Write-Output "Clearing browser cache: $path"
        Remove-Item -Path $path\* -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# 2. Flush DNS cache
Write-Output "Flushing DNS cache..."
ipconfig /flushdns | Out-Null

# 3. Reset Winsock (network stack)
Write-Output "Resetting Winsock..."
netsh winsock reset | Out-Null

# 4. Check connectivity to GT Studio URL
$gtUrl = "https://jarvis.playment.io/#/?redirect_uri=https%3A%2F%2Fjarvis.playment.io%2F%23%2F"   # <-- Replace with actual GT Studio URL
try {
    $response = Invoke-WebRequest -Uri $gtUrl -UseBasicParsing -TimeoutSec 10
    if ($response.StatusCode -eq 200) {
        Write-Output "GT Studio site reachable: $gtUrl"
    } else {
        Write-Output "GT Studio responded with status: $($response.StatusCode)"
    }
} catch {
    Write-Output "Failed to reach GT Studio: $($_.Exception.Message)"
}

Write-Output "=== Fix Completed ==="
