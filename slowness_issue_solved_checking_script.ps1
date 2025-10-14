# Check CPU usage
Get-Counter '\Processor(_Total)\% Processor Time' -SampleInterval 2 -MaxSamples 5

# Check memory usage
Get-Counter '\Memory\Available MBytes'

# Top 10 processes by CPU
Get-Process | Sort-Object CPU -Descending | Select-Object -First 10 ProcessName, CPU

# Check disk performance
Get-Counter '\PhysicalDisk(_Total)\% Disk Time'
