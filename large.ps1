Get-ChildItem C:\ -Directory -Recurse -ErrorAction SilentlyContinue | 
  Sort-Object @{Expression={($_ | Get-ChildItem -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum}} -Descending |
  Select-Object FullName, @{Name="Size(GB)";Expression={"{0:N2}" -f (($_ | Get-ChildItem -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum /1GB)}} -First 10
