@echo off
REM Uninstall Cellframe Diagtool Windows Service
REM This script must be run as Administrator

echo Uninstalling Cellframe Diagtool Service...

REM Check if running as administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Error: This script must be run as Administrator
    echo Right-click and select "Run as administrator"
    pause
    exit /b 1
)

REM Check if service exists
sc query "CellframeDiagtool" >nul 2>&1
if %errorLevel% neq 0 (
    echo Service "CellframeDiagtool" is not installed
    pause
    exit /b 0
)

REM Stop the service
echo Stopping service...
sc stop "CellframeDiagtool"
if %errorLevel% equ 0 (
    echo Waiting for service to stop...
    timeout /t 10 /nobreak >nul
) else (
    echo Service was not running or failed to stop
)

REM Delete the service
echo Removing service...
sc delete "CellframeDiagtool"

if %errorLevel% equ 0 (
    echo Service uninstalled successfully!
) else (
    echo Error: Failed to uninstall service
    pause
    exit /b 1
)

echo.
echo Uninstallation complete.
pause
