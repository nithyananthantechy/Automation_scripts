# List missing Windows Updates using Windows Update API
 
# Create the Windows Update Session

$updateSession = New-Object -ComObject Microsoft.Update.Session

$updateSearcher = $updateSession.CreateUpdateSearcher()
 
# Search for missing updates (not installed and not hidden)

Write-Host "Searching for missing updates...`n(This may take a minute)"
 
$searchResult = $updateSearcher.Search("IsInstalled=0 and Type='Software'")
 
# Display update details

if ($searchResult.Updates.Count -eq 0) {

    Write-Host "All updates are installed. No missing updates found."

} else {

    Write-Host "`nMissing Updates:"

    $searchResult.Updates | Select-Object `

        @{Name="Title"; Expression={$_.Title}},

        @{Name="KB"; Expression={

            if ($_.Title -match "KB\d{6,7}") {

                ($_.Title -match "KB\d{6,7}") | Out-Null

                $matches[0]

            } else {

                ""

            }

        }},

        @{Name="Category"; Expression={$_.Categories | ForEach-Object { $_.Name } -join ", "}},

        @{Name="Severity"; Expression={$_.MsrcSeverity}},

        @{Name="LastDeploymentChange"; Expression={$_.LastDeploymentChangeTime}} |

    Format-Table -AutoSize

}

 