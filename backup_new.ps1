param(
    [string]$Path="C:\Users\DELL\Desktop\Automation_Scripts\api.py",
    [string]$Destination="C:\Users\DELL\Desktop\Automation_Scripts\Backup"
)
$date=Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
Compress-Archive -Path $Path -CompressionLevel "Fastest" -DestinationPath "$Destination\Backup_$date.zip"
Write-Host "Backup created at $Destination\Backup_$date.zip"