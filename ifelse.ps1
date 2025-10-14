param(
    $Path
)

if ($Path -ne ''){
    Write-Host "Path is not empty"
    New-Item $Path # Creates a new file at $Path.
    Write-Host "File $Path was created"
}
Else{
    Write-Host "Path is empty"
}