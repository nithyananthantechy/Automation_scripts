# Install WinSCP .NET assembly first: https://winscp.net/eng/docs/library_powershell

Add-Type -Path "C:\Program Files (x86)\WinSCP\WinSCPnet.dll"

$sessionOptions = New-Object WinSCP.SessionOptions -Property @{
    Protocol = [WinSCP.Protocol]::Sftp
    HostName = "192.168.7.45"
    UserName = "dell"
    Password = "Desicrew@2025"
    SshHostKeyPolicy = [WinSCP.SshHostKeyPolicy]::GiveUpSecurityAndAcceptAny
}

$session = New-Object WinSCP.Session
$session.Open($sessionOptions)

$remotePath = "C:/Users/dell/AIOpsCpuMitigation_Report.json"
$localPath = "C:\WINDOWS\TEMP\AIOpsCpuMitigation_Report.json"

$session.PutFiles($localPath, $remotePath).Check()
$session.Dispose()

Write-Host "✅ Report file uploaded to $remotePath"
