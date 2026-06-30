$ErrorActionPreference = "Stop"

$ServiceName = "ShutdownAgent"

Write-Host "Removing $ServiceName scheduled task..." -ForegroundColor Yellow

Unregister-ScheduledTask -TaskName $ServiceName -Confirm:$false

Write-Host "Task '$ServiceName' removed." -ForegroundColor Green
