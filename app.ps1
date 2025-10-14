$date=Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
Compress-Archive -Path "C:\Users\DELL\Desktop\Automation_Scripts\Powershell" -CompressionLevel "Fastest" -DestinationPath "C:\Users\DELL\Desktop\Automation_Scripts\Backup_$date.zip"
Write-Host "Backup created at C:\Users\DELL\Desktop\Automation_Scripts\Backup_powershell_folder_$date.zip"