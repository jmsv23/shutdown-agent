$ErrorActionPreference = "Stop"

# Verificar privilegios de administrador
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "ERROR: This script requires administrator privileges." -ForegroundColor Red
    Write-Host "Run PowerShell as Administrator and try again." -ForegroundColor Yellow
    exit 1
}

$ServiceName = "ShutdownAgent"
$ProjectDir = Split-Path -Parent $PSScriptRoot
$PythonExe = (Get-Command python).Source
$LogDir = Join-Path $ProjectDir "logs"
$LogFile = Join-Path $LogDir "service.log"

if (-not (Test-Path $LogDir)) {
    New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
}

Write-Host "Installing $ServiceName as scheduled task..." -ForegroundColor Yellow

# Crear acción
$action = New-ScheduledTaskAction `
    -Execute $PythonExe `
    -Argument "-m uvicorn app.main:app --host 127.0.0.1 --port 8765" `
    -WorkingDirectory $ProjectDir

# Crear trigger: al inicio del sistema
$trigger = New-ScheduledTaskTrigger -AtStartup

# Configuración
$settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -StartWhenAvailable `
    -ExecutionTimeLimit 0 `
    -RestartCount 3 `
    -RestartInterval (New-TimeSpan -Minutes 1)

# Registrar tarea
Register-ScheduledTask `
    -TaskName $ServiceName `
    -Action $action `
    -Trigger $trigger `
    -Settings $settings `
    -Description "Shutdown Agent Service" `
    -User "SYSTEM" `
    -RunLevel Highest `
    -Force

Write-Host "Task '$ServiceName' created successfully." -ForegroundColor Green
Write-Host ""
Write-Host "Start now with: Start-ScheduledTask -TaskName '$ServiceName'" -ForegroundColor Cyan
Write-Host "Check status: Get-ScheduledTask -TaskName '$ServiceName'" -ForegroundColor Cyan
Write-Host "Stop: Stop-ScheduledTask -TaskName '$ServiceName'" -ForegroundColor Cyan
Write-Host "Uninstall: Unregister-ScheduledTask -TaskName '$ServiceName' -Confirm:`$false" -ForegroundColor Cyan
