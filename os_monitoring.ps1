# os_monitoring.ps1
# Collects CPU, memory, disk, and network usage from Windows endpoint

$cpu = Get-Counter '\Processor(_Total)\% Processor Time' | Select-Object -ExpandProperty CounterSamples | Select-Object -ExpandProperty CookedValue
$memory = Get-Counter '\Memory\Available MBytes' | Select-Object -ExpandProperty CounterSamples | Select-Object -ExpandProperty CookedValue
$totalMem = (Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1MB
$usedMem = $totalMem - $memory
$memUsagePercent = [math]::Round(($usedMem / $totalMem) * 100, 2)
$disk = Get-Counter '\PhysicalDisk(_Total)\% Disk Time' | Select-Object -ExpandProperty CounterSamples | Select-Object -ExpandProperty CookedValue
$netIn = (Get-Counter '\Network Interface(*)\Bytes Received/sec').CounterSamples.CookedValue | Measure-Object -Sum | Select-Object -ExpandProperty Sum
$netOut = (Get-Counter '\Network Interface(*)\Bytes Sent/sec').CounterSamples.CookedValue | Measure-Object -Sum | Select-Object -ExpandProperty Sum

$result = @{
    CPU_Usage_Percent    = [math]::Round($cpu,2)
    Memory_Usage_Percent = $memUsagePercent
    Disk_Usage_Percent   = [math]::Round($disk,2)
    Network_In_BytesSec  = [math]::Round($netIn,2)
    Network_Out_BytesSec = [math]::Round($netOut,2)
    Timestamp            = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
}
$result | ConvertTo-Json
