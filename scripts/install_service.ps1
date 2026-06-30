$ErrorActionPreference = "Stop"

$ServiceName = "ShutdownAgent"
$ProjectDir = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$NssmUrl = "https://nssm.cc/release/nssm-2.24.zip"
$NssmDir = Join-Path $ProjectDir "nssm"
$NssmExe = Join-Path $NssmDir "nssm-2.24\win64\nssm.exe"
$PythonExe = (Get-Command python).Source
$AppDir = $ProjectDir
$LogFile = Join-Path $ProjectDir "logs\service.log"
$LogDir = Join-Path $ProjectDir "logs"

if (-not (Test-Path $LogDir)) {
    New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
}

if (-not (Test-Path $NssmExe)) {
    Write-Host "Downloading NSSM..." -ForegroundColor Yellow
    $ZipPath = Join-Path $ProjectDir "nssm.zip"
    Invoke-WebRequest -Uri $NssmUrl -OutFile $ZipPath
    Expand-Archive -Path $ZipPath -DestinationPath $NssmDir -Force
    Remove-Item $ZipPath -Force
    Write-Host "NSSM downloaded successfully." -ForegroundColor Green
} else {
    Write-Host "NSSM already present." -ForegroundColor Green
}

Write-Host "Installing $ServiceName service..." -ForegroundColor Yellow

& $NssmExe install $ServiceName $PythonExe "-m uvicorn app.main:app --host 127.0.0.1 --port 8765"
& $NssmExe set $ServiceName AppDirectory $AppDir
& $NssmExe set $ServiceName DisplayName "Shutdown Agent Service"
& $NssmExe set $ServiceName Description "Local HTTP agent for controlled shutdown/restart operations"
& $NssmExe set $ServiceName Start SERVICE_AUTO_START
& $NssmExe set $ServiceName AppStdout $LogFile
& $NssmExe set $ServiceName AppStderr $LogFile
& $NssmExe set $ServiceName AppRotateFiles 1
& $NssmExe set $ServiceName AppRotateBytes 5242880
& $NssmExe set $ServiceName AppStopMethodSkip 0
& $NssmExe set $ServiceName AppStopMethodConsole 5000
& $NssmExe set $ServiceName AppStopMethodWindow 5000
& $NssmExe set $ServiceName AppStopMethodThreads 5000
& $NssmExe set $ServiceName AppExit Default Restart
& $NssmExe set $ServiceName AppRestartDelay 5000

Write-Host "Service '$ServiceName' installed successfully." -ForegroundColor Green
Write-Host "Start it with: nssm start $ServiceName" -ForegroundColor Cyan
