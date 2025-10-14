<#
.SYNOPSIS
  Mitigate high CPU by lowering priority and limiting CPU affinity for offending processes.
.DESCRIPTION
  - Samples process CPU for a short interval to compute per-process CPU%.
  - For processes above threshold and not in excluded list, it:
      * Sets PriorityClass to BelowNormal or Idle (configurable)
      * Reduces ProcessorAffinity to use only a subset of logical processors
  - Produces a JSON report at $ReportPath that Algomox/your workflow can consume.
  - Optionally restores original PriorityClass & ProcessorAffinity after RevertAfter seconds.

.PARAMETER Threshold
  CPU% threshold per process to consider as "offending". Default 30.
.PARAMETER MonitorInterval
  Sampling interval in seconds to compute CPU% (default 1).
.PARAMETER DurationMonitor
  How long to run the detection loop in seconds (default 60). Script samples repeatedly during this period.
.PARAMETER AffinityMaxCores
  Maximum number of logical cores to allow offending process to use (default: half of logical processors).
.PARAMETER RevertAfter
  Seconds after which to restore changed processes. 0 = do not auto-restore. Default 300.
.PARAMETER DryRun
  Switch: if present, do not actually change processes; only log what would be done.
#>

param(
    [int]$Threshold = 30,
    [int]$MonitorInterval = 1,
    [int]$DurationMonitor = 60,
    [int]$AffinityMaxCores = 0,
    [int]$RevertAfter = 300,
    [switch]$DryRun
)

# -------------------------
# Configuration / Exclusions
# -------------------------
# Processes that should never be touched (add names as needed)
$Global:ExcludedNames = @(
    'chrome','msedge','MicrosoftEdgeCP','explorer','dwm','System','Idle',
    'lsass','csrss','services','svchost','wininit','winlogon','spoolsv'
) 

# Log/report file (JSON) that the AIOps workflow can ingest
$ReportPath = Join-Path $env:TEMP 'AIOpsCpuMitigation_Report.json'

# Store state on disk to allow Restore (if RevertAfter > 0)
$StatePath = Join-Path $env:TEMP 'AIOpsCpuMitigation_State.json'

# Minimum allowed affinity cores (cannot be 0)
if ($AffinityMaxCores -le 0) {
    $logical = [Environment]::ProcessorCount
    $AffinityMaxCores = [Math]::Max(1, [Math]::Floor($logical/2))
}

# Helper: compute affinity mask for N first logical processors (lowest bits)
function Get-AffinityMaskForCores {
    param([int]$cores)
    if ($cores -le 0) { return [intptr]0 }
    # Example: cores=3 -> mask bits 0b111 = 7
    [long]$mask = ([math]::Pow(2, $cores) - 1)
    return [intptr]$mask
}

# Helper: sample total CPU time per process
function Get-ProcessCpuSnapshot {
    Get-Process | Where-Object { $_.Id -ne 0 } | Select-Object Id, ProcessName, @{Name='TotalSeconds';Expression={ if ($_.CPU -ne $null) { [double]$_.CPU } else { 0 } } }
}

# Helper: compute CPU% between two snapshots
function Compute-ProcessCpuPercent {
    param(
        [array]$before,
        [array]$after,
        [int]$intervalSeconds
    )
    $procMap = @{}
    foreach ($b in $before) { $procMap[$b.Id] = $b }
    $logical = [Environment]::ProcessorCount
    $results = @()
    foreach ($a in $after) {
        $id = $a.Id
        if ($procMap.ContainsKey($id)) {
            $b = $procMap[$id]
            $delta = $a.TotalSeconds - $b.TotalSeconds
            if ($delta -lt 0) { $delta = 0 } # process restarted maybe
            $cpuPercent = 0
            if ($intervalSeconds -gt 0) {
                $cpuPercent = ($delta / $intervalSeconds) * 100.0 / $logical
            }
            $results += [pscustomobject]@{
                Id = $id
                Name = $a.ProcessName
                CpuPercent = [math]::Round($cpuPercent,2)
            }
        }
    }
    return $results
}

# Check admin rights
if (-not ([bool](New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator))) {
    Write-Warning "This script is not running as Administrator. Affinity/priority changes may fail. Please re-run elevated."
}

# Main logic: monitor loop
$endTime = (Get-Date).AddSeconds($DurationMonitor)
$actions = @()
Write-Host "Monitoring processes for $DurationMonitor seconds (threshold: $Threshold% per process). DryRun=$($DryRun.IsPresent)."

while ((Get-Date) -lt $endTime) {
    $snap1 = Get-ProcessCpuSnapshot
    Start-Sleep -Seconds $MonitorInterval
    $snap2 = Get-ProcessCpuSnapshot
    $cpus = Compute-ProcessCpuPercent -before $snap1 -after $snap2 -intervalSeconds $MonitorInterval

    # find offenders
    $offenders = $cpus | Where-Object {
        $_.CpuPercent -ge $Threshold -and
        (-not ($Global:ExcludedNames -contains $_.Name))
    } | Sort-Object -Property CpuPercent -Descending

    foreach ($off in $offenders) {
        try {
            $proc = Get-Process -Id $off.Id -ErrorAction Stop
        } catch {
            continue
        }

        # Skip critical system PIDs or session 0 processes
        if ($proc.SessionId -eq 0) { continue }

        # Capture original attributes
        $origPriority = $proc.PriorityClass
        $origAffinity = $proc.ProcessorAffinity

        # Desired modifiers
        $newPriority = 'BelowNormal'   # or 'Idle' if you prefer even lower
        $affinityMask = Get-AffinityMaskForCores -cores $AffinityMaxCores

        $action = [pscustomobject]@{
            Timestamp = (Get-Date).ToString('o')
            Id = $proc.Id
            Name = $proc.ProcessName
            ObservedCpuPercent = $off.CpuPercent
            OriginalPriority = $origPriority.ToString()
            OriginalAffinity = [string]$origAffinity
            NewPriority = $newPriority
            NewAffinity = [string]$affinityMask
            Applied = $false
            Error = $null
        }

        if ($DryRun) {
            $action.Applied = $false
            $actions += $action
            Write-Host "[DRYRUN] Would change PID $($proc.Id) $($proc.ProcessName): CPU $($off.CpuPercent)% -> Priority $newPriority, Affinity $AffinityMaxCores cores."
            continue
        }

        try {
            # Apply new priority
            try { $proc.PriorityClass = $newPriority } catch { throw "Failed to set PriorityClass: $_" }

            # Apply new affinity
            try { $proc.ProcessorAffinity = $affinityMask } catch { throw "Failed to set ProcessorAffinity: $_" }

            $action.Applied = $true
            $actions += $action
            Write-Host "Mitigated PID $($proc.Id) $($proc.ProcessName): CPU $($off.CpuPercent)% -> Priority $newPriority, Affinity cores=$AffinityMaxCores."
        } catch {
            $action.Error = $_.ToString()
            $actions += $action
            Write-Warning "Failed to mitigate PID $($proc.Id) $($proc.ProcessName): $_"
        }

        # Save state for potential restore
        if ($action.Applied) {
            $stateObj = @{
                Id = $proc.Id
                Name = $proc.ProcessName
                AppliedAt = (Get-Date).ToString('o')
                OriginalPriority = $origPriority.ToString()
                OriginalAffinity = [string]$origAffinity
            }
            # Append or create state file
            if (-not (Test-Path $StatePath)) {
                $array = @($stateObj)
                $array | ConvertTo-Json -Depth 5 | Out-File -FilePath $StatePath -Encoding UTF8
            } else {
                $existing = Get-Content $StatePath -Raw | ConvertFrom-Json
                $list = @()
                if ($existing -is [System.Array]) { $list = $existing } else { $list = @($existing) }
                $list += $stateObj
                $list | ConvertTo-Json -Depth 5 | Out-File -FilePath $StatePath -Encoding UTF8
            }
        }
    }

    Start-Sleep -Milliseconds 500
}

# Write final report JSON
$report = @{
    RunAt = (Get-Date).ToString('o')
    Threshold = $Threshold
    MonitorInterval = $MonitorInterval
    DurationMonitor = $DurationMonitor
    AffinityMaxCores = $AffinityMaxCores
    DryRun = $DryRun.IsPresent
    Actions = $actions
}
$report | ConvertTo-Json -Depth 6 | Out-File -FilePath $ReportPath -Encoding UTF8
Write-Host "Report written to $ReportPath"

# If requested, schedule a restore after RevertAfter seconds
if (-not $DryRun -and $RevertAfter -gt 0 -and (Test-Path $StatePath)) {
    Write-Host "Will attempt to restore original priorities/affinities after $RevertAfter seconds."
    Start-Sleep -Seconds $RevertAfter
    try {
        $states = Get-Content $StatePath -Raw | ConvertFrom-Json
        if ($states -isnot [System.Array]) { $states = @($states) }
        foreach ($s in $states) {
            try {
                $p = Get-Process -Id $s.Id -ErrorAction Stop
                # Restore Priority
                try { $p.PriorityClass = [System.Diagnostics.ProcessPriorityClass]::$($s.OriginalPriority) } catch { Write-Warning "Could not restore priority for PID $($s.Id): $_" }
                # Restore Affinity
                try { $p.ProcessorAffinity = [intptr]::Zero; $p.ProcessorAffinity = [intptr]([long]$s.OriginalAffinity) } catch { Write-Warning "Could not restore affinity for PID $($s.Id): $_" }
                Write-Host "Restored PID $($s.Id) $($s.Name)"
            } catch {
                Write-Warning "Process $($s.Id) not found at restore time."
            }
        }
        # Clean up state file
        Remove-Item $StatePath -ErrorAction SilentlyContinue
    } catch {
        Write-Warning "Restore failed: $_"
    }
}

Write-Host "Done."
