Write-Host "`n=== Missing Updates ===" -ForegroundColor Yellow
Get-WindowsUpdate -MicrosoftUpdate -IgnoreReboot |
    Where-Object {$_.IsInstalled -eq $false} |
    Select-Object KB, Title |
    Format-Table -AutoSize
