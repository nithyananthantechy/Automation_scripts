# Define variables
$binPath = "C:\Program Files\Algomox\Bin\aiops"
$backupPath = Join-Path $binPath "am_aiops_agent_backup_$(Get-Date -Format 'yyyyMMddHHmmss').exe"
$newBinaryUrl = "https://algomox-download.s3.ap-south-1.amazonaws.com/Desicrew/am_aiops_agent.exe"
$newBinaryPath = Join-Path $binPath "am_aiops_agent.exe"
$serviceName = "AIOpsAgentService"  # Replace with actual service name if different

# Step 1: Check if BIN folder exists
if (-Not (Test-Path $binPath)) {
    Write-Host "❌ BIN folder not found at $binPath"
    exit 1
}

# Step 2: Backup existing binary
if (Test-Path $newBinaryPath) {
    Rename-Item -Path $newBinaryPath -NewName $backupPath
    Write-Host "✅ Backup created at $backupPath"
} else {
    Write-Host "⚠️ No existing binary found to backup."
}

# Step 3: Download new binary
try {
    Invoke-WebRequest -Uri $newBinaryUrl -OutFile $newBinaryPath -UseBasicParsing
    Write-Host "✅ New binary downloaded to $newBinaryPath"
} catch {
    Write-Host "❌ Failed to download new binary: $_"
    exit 1
}

# Step 4: Restart the agent service
try {
    Write-Host "🔄 Restarting agent service..."
    Stop-Service -Name $serviceName -Force -ErrorAction Stop
    Start-Sleep -Seconds 3
    Start-Service -Name $serviceName -ErrorAction Stop
    Write-Host "✅ Agent service restarted successfully."
} catch {
    Write-Host "❌ Failed to restart agent service: $_"
    exit 1
}
