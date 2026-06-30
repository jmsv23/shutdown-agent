$ErrorActionPreference = "Stop"

$ServiceName = "ShutdownAgent"

Write-Host "Removing $ServiceName scheduled task..." -ForegroundColor Yellow

try {
    $task = Get-ScheduledTask -TaskName $ServiceName -ErrorAction SilentlyContinue
    if ($null -eq $task) {
        Write-Host "Task '$ServiceName' not found." -ForegroundColor Yellow
        exit 0
    }
    
    Unregister-ScheduledTask -TaskName $ServiceName -Confirm:$false
    Write-Host "Task '$ServiceName' removed." -ForegroundColor Green
} catch {
    Write-Host "ERROR: Failed to remove task - $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
