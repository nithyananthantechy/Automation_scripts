# Patch Rollback Script for AlgomoX AIOps Patch Management
# Requires Administrator privileges

param(
    [Parameter(Mandatory=$true)]
    [string]$RollbackID,
    
    [Parameter(Mandatory=$false)]
    [string]$LogPath = "C:\Logs\PatchRollback",
    
    [Parameter(Mandatory=$false)]
    [switch]$WhatIf = $false,
    
    [Parameter(Mandatory=$false)]
    [switch]$Force = $false
)

# Script Configuration
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# Logging Function
function Write-Log {
    param(
        [string]$Message,
        [string]$Level = "INFO"
    )
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] [$Level] $Message"
    Write-Host $logEntry
    $logEntry | Out-File -FilePath $logFile -Append -Encoding UTF8
}

# Initialize Logging
try {
    if (-not (Test-Path $LogPath)) {
        New-Item -Path $LogPath -ItemType Directory -Force | Out-Null
    }
    $logFile = Join-Path $LogPath "PatchRollback_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"
}
catch {
    Write-Host "Error creating log directory: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Admin Check
function Test-Administrator {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $adminRole = [Security.Principal.WindowsBuiltInRole]::Administrator
    return ([Security.Principal.WindowsPrincipal]$currentUser).IsInRole($adminRole)
}

if (-not (Test-Administrator)) {
    Write-Log "This script requires Administrator privileges. Please run as Administrator." "ERROR"
    exit 1
}

Write-Log "Starting patch rollback process for RollbackID: $RollbackID"
Write-Log "Script initiated by: $env:USERNAME on $env:COMPUTERNAME"

# Main Rollback Function
function Invoke-PatchRollback {
    param(
        [string]$TargetRollbackID
    )
    
    Write-Log "Initializing rollback process..."
    
    try {
        # 1. Get installed patches information
        Write-Log "Retrieving installed patches information..."
        $installedPatches = Get-HotFix | Sort-Object InstalledOn -Descending
        
        if ($WhatIf) {
            Write-Log "WHATIF: Would roll back patches installed after $TargetRollbackID"
            $patchesToRollback = $installedPatches | Where-Object { $_.HotFixID -like "*$TargetRollbackID*" }
            foreach ($patch in $patchesToRollback) {
                Write-Log "WHATIF: Would remove patch: $($patch.HotFixID) - $($patch.Description)"
            }
            return
        }
        
        # 2. Identify patches to rollback (modify this based on your AlgomoX implementation)
        $patchesToRollback = $installedPatches | Where-Object { 
            $_.HotFixID -like "*$TargetRollbackID*" -or 
            $_.Description -like "*$TargetRollbackID*" 
        }
        
        if (-not $patchesToRollback) {
            Write-Log "No patches found matching RollbackID: $TargetRollbackID" "WARNING"
            return
        }
        
        Write-Log "Found $($patchesToRollback.Count) patch(es) to rollback"
        
        # 3. Rollback process
        foreach ($patch in $patchesToRollback) {
            Write-Log "Processing patch: $($patch.HotFixID) - $($patch.Description)"
            
            try {
                # Use wusa.exe for Windows Update rollback
                $uninstallArgs = "/uninstall /kb:$($patch.HotFixID.Replace('KB','')) /quiet /norestart"
                
                if ($Force) {
                    $uninstallArgs += " /forcerestart"
                }
                
                Write-Log "Executing: wusa.exe $uninstallArgs"
                
                $process = Start-Process -FilePath "wusa.exe" -ArgumentList $uninstallArgs -Wait -PassThru -NoNewWindow
                
                if ($process.ExitCode -eq 0) {
                    Write-Log "Successfully rolled back patch: $($patch.HotFixID)" "SUCCESS"
                }
                else {
                    Write-Log "Failed to roll back patch: $($patch.HotFixID). Exit code: $($process.ExitCode)" "ERROR"
                }
            }
            catch {
                Write-Log "Error rolling back patch $($patch.HotFixID): $($_.Exception.Message)" "ERROR"
            }
        }
        
        # 4. Optional: System cleanup after rollback
        Write-Log "Performing post-rollback cleanup..."
        try {
            # Clean Windows Update cache
            Stop-Service -Name wuauserv -Force -ErrorAction SilentlyContinue
            Remove-Item "C:\Windows\SoftwareDistribution\*" -Recurse -Force -ErrorAction SilentlyContinue
            Start-Service -Name wuauserv -ErrorAction SilentlyContinue
            Write-Log "Windows Update cache cleaned successfully"
        }
        catch {
            Write-Log "Warning: Could not clean Windows Update cache: $($_.Exception.Message)" "WARNING"
        }
        
    }
    catch {
        Write-Log "Critical error during rollback process: $($_.Exception.Message)" "ERROR"
        throw
    }
}

# Alternative method using DISM (for newer Windows versions)
function Invoke-DISMRollback {
    param(
        [string]$TargetRollbackID
    )
    
    Write-Log "Attempting rollback using DISM..."
    
    try {
        # Get packages that match the rollback ID
        $packages = dism /Online /Get-Packages | Where-Object { $_ -like "*$TargetRollbackID*" }
        
        foreach ($package in $packages) {
            if ($package -match "Package Identity : (.*)") {
                $packageName = $matches[1].Trim()
                Write-Log "Removing package: $packageName"
                
                if (-not $WhatIf) {
                    $result = dism /Online /Remove-Package /PackageName:$packageName /NoRestart
                    if ($LASTEXITCODE -eq 0) {
                        Write-Log "Successfully removed package: $packageName" "SUCCESS"
                    }
                    else {
                        Write-Log "Failed to remove package: $packageName" "ERROR"
                    }
                }
                else {
                    Write-Log "WHATIF: Would remove package: $packageName"
                }
            }
        }
    }
    catch {
        Write-Log "DISM rollback failed: $($_.Exception.Message)" "ERROR"
    }
}

# Execute Rollback
try {
    Write-Log "Starting rollback operations..."
    
    # Method 1: Standard rollback
    Invoke-PatchRollback -TargetRollbackID $RollbackID
    
    # Method 2: DISM-based rollback (optional)
    # Invoke-DISMRollback -TargetRollbackID $RollbackID
    
    Write-Log "Rollback process completed. Review log for details: $logFile"
    
    # Prompt for restart if needed
    if (-not $WhatIf -and -not $Force) {
        $restart = Read-Host "Do you want to restart the system now? (y/n)"
        if ($restart -eq 'y' -or $restart -eq 'Y') {
            Write-Log "Initiating system restart..."
            Restart-Computer -Force
        }
    }
    
}
catch {
    Write-Log "Rollback process failed with error: $($_.Exception.Message)" "ERROR"
    Write-Log "Stack trace: $($_.ScriptStackTrace)" "ERROR"
    exit 1
}

Write-Log "Patch rollback script execution finished"