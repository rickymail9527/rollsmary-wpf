$start = (get-date).AddMonths(-6) 
Get-ChildItem -Path c:\inetpub\logs\logfiles\w3svc*\*.log | where {$_.LastWriteTime -lt $start} | Remove-Item