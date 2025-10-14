Write-Output "Starting non-admin disk cleanup..."

# Clear user's temp folder
$envTemp = [System.IO.Path]::GetTempPath()
Write-Output "Clearing your temp folder: $envTemp"
Get-ChildItem -Path $envTemp -Recurse -Force -ErrorAction SilentlyContinue | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue

# Optionally clear your Downloads folder (uncomment if you want to wipe it too)
# Write-Output "Clearing your Downloads folder..."
# $downloadsPath = "$envUserProfile\Downloads"
# Get-ChildItem -Path $downloadsPath -Recurse -Force -ErrorAction SilentlyContinue | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue

Write-Output "Non-admin disk cleanup completed!"
