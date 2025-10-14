# Get Windows Update history with KB numbers
 
# Run as administrator for full access
 
$updateSession = New-Object -ComObject Microsoft.Update.Session

$updateSearcher = $updateSession.CreateUpdateSearcher()

$historyCount = $updateSearcher.GetTotalHistoryCount()

$updateHistory = $updateSearcher.QueryHistory(0, $historyCount)
 
# Display update history with relevant info

$updateHistory | Select-Object Date, Title, Description, @{Name="KB"; Expression={

    if ($_ -match "KB\d{6,7}") {

        ($_.Title -match "KB\d{6,7}") | Out-Null

        $matches[0]

    } else {

        ""

    }

}} | Format-Table -AutoSize

 