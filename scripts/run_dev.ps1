$ProjectDir = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)

Set-Location $ProjectDir

Write-Host "Starting ShutdownAgent in dev mode..." -ForegroundColor Cyan
Write-Host "Listening on http://127.0.0.1:8765" -ForegroundColor Green
Write-Host "Press Ctrl+C to stop." -ForegroundColor Yellow

python -m uvicorn app.main:app --host 127.0.0.1 --port 8765 --reload
