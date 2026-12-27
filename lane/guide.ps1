# The events of the DNS server's log, from the program that writes them: whether one has a number that the directory
# or DFS Replication uses for a replication that fails.
$ErrorActionPreference = 'Continue'
New-Item -ItemType Directory -Force C:\evidence | Out-Null
Install-WindowsFeature DNS | Format-Table -AutoSize Success, RestartNeeded
'==> who writes to the log DNS Server'
$log = Get-WinEvent -ListLog 'DNS Server'
$log.ProviderNames
$events = foreach ($name in $log.ProviderNames) {
    $provider = Get-WinEvent -ListProvider $name -ErrorAction SilentlyContinue
    foreach ($event in $provider.Events) {
        [pscustomobject]@{ Provider = $name; Id = $event.Id; Log = $event.LogLink.LogName; Level = $event.Level.DisplayName; Text = $event.Description }
    }
}
$events | ConvertTo-Json -Depth 3 | Set-Content -Encoding UTF8 C:\evidence\messages.json
"$(@($events).Count) events"
'==> with a number of the guide'
$events | Where-Object { $_.Id -in 1311, 1388, 1864, 1925, 1988, 2042, 2087, 2088, 2213, 4012 } | Format-List
'==> the errors and warnings from 4000 on'
$events | Where-Object { $_.Id -ge 4000 -and $_.Id -lt 4100 } | Sort-Object Id | ForEach-Object { "$($_.Id) | $($_.Level) | $($_.Log) | $(($_.Text -replace '\s+', ' ').Substring(0, [Math]::Min(170, ($_.Text -replace '\s+', ' ').Length)))" }
exit 0
