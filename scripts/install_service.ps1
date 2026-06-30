$ErrorActionPreference = "Stop"

$ServiceName = "ShutdownAgent"
$ProjectDir = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$NssmUrls = @(
    "https://nssm.cc/release/nssm-2.24.zip",
    "https://www.nssm.cc/release/nssm-2.24.zip",
    "https://mirror.ghproxy.com/https://github.com/nssm/nssm/releases/download/2.24/nssm-2.24.zip"
)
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
    $downloaded = $false
    
    foreach ($url in $NssmUrls) {
        try {
            Write-Host "Trying: $url" -ForegroundColor Gray
            Invoke-WebRequest -Uri $url -OutFile $ZipPath -TimeoutSec 30
            $downloaded = $true
            break
        } catch {
            Write-Host "Failed: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    
    if (-not $downloaded) {
        Write-Host ""
        Write-Host "ERROR: Could not download NSSM automatically." -ForegroundColor Red
        Write-Host "Please download manually from: https://nssm.cc/builds/nssm-2.24.zip" -ForegroundColor Yellow
        Write-Host "Extract to: $NssmDir" -ForegroundColor Yellow
        exit 1
    }
    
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
