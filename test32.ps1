$Threshold=80
$CPU_usage = (Get-Counter '\processor(_total)\% processor time').CounterSamples
Write-Host "CPU usage: $($CPU_usage)"
if ($CPU_usage -gt $Threshold)
{
Write-Host "CPU usage detected! : $CPU_usage"
}
Start-Sleep -Seconds 180