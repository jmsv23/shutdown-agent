$ErrorActionPreference = "Stop"

$ServiceName = "ShutdownAgent"
$ProjectDir = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$NssmExe = Join-Path $ProjectDir "nssm\nssm-2.24\win64\nssm.exe"

if (-not (Test-Path $NssmExe)) {
    Write-Host "NSSM not found. Cannot uninstall service." -ForegroundColor Red
    exit 1
}

Write-Host "Stopping $ServiceName service..." -ForegroundColor Yellow
& $NssmExe stop $ServiceName 2>$null

Write-Host "Removing $ServiceName service..." -ForegroundColor Yellow
& $NssmExe remove $ServiceName confirm

Write-Host "Service '$ServiceName' uninstalled." -ForegroundColor Green
