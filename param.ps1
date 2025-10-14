# CreateFile.ps1
Param (
  $Path
)
New-Item $Path # Creates a new file at $Path.
Write-Host "File $Path was created"
#New-Item used create file
#write-Host used to print  the double quotes