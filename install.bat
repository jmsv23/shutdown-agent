@echo off
echo ================================
echo   ShutdownAgent Installer
echo ================================
echo.

echo [1/3] Installing dependencies...
pip install -r requirements.txt
if %errorlevel% neq 0 (
    echo ERROR: Failed to install dependencies.
    pause
    exit /b 1
)

echo.
echo [2/3] Checking .env file...
if not exist .env (
    echo .env not found. Copying from .env.example...
    copy .env.example .env
    echo.
    echo IMPORTANT: Edit .env and set your TOKEN before starting the service.
    echo.
    pause
)

echo.
echo [3/3] Installing Windows service...
powershell -ExecutionPolicy Bypass -File scripts\install_service.ps1
if %errorlevel% neq 0 (
    echo ERROR: Failed to install service.
    pause
    exit /b 1
)

echo.
echo ================================
echo   Installation complete!
echo ================================
pause
