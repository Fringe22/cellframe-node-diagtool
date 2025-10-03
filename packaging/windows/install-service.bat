@echo off
REM Install Cellframe Diagtool as Windows Service
REM This script must be run as Administrator

REM Check if running in silent mode (from NSIS)
set "SILENT_MODE=0"
if "%1"=="/SILENT" set "SILENT_MODE=1"

if "%SILENT_MODE%"=="0" echo Installing Cellframe Diagtool Service...

REM Check if running as administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    if "%SILENT_MODE%"=="0" (
        echo Error: This script must be run as Administrator
        echo Right-click and select "Run as administrator"
        pause
    )
    exit /b 1
)

REM Get the installation directory
set "INSTALL_DIR=%~dp0.."
set "EXE_PATH=%INSTALL_DIR%\cellframe-diagtool.exe"

REM Check if executable exists
if not exist "%EXE_PATH%" (
    if "%SILENT_MODE%"=="0" (
        echo Error: cellframe-diagtool.exe not found at %EXE_PATH%
        pause
    )
    exit /b 1
)

REM Stop service if it exists
sc query "CellframeDiagtool" >nul 2>&1
if %errorLevel% equ 0 (
    if "%SILENT_MODE%"=="0" echo Stopping existing service...
    sc stop "CellframeDiagtool" >nul 2>&1
    timeout /t 5 /nobreak >nul
)

REM Delete existing service
sc delete "CellframeDiagtool" >nul 2>&1

REM Create the service
if "%SILENT_MODE%"=="0" echo Creating service...
sc create "CellframeDiagtool" ^
    binPath= "\"%EXE_PATH%\"" ^
    DisplayName= "Cellframe Node Diagnostic Tool" ^
    description= "Diagnostic and monitoring tool for Cellframe Node" ^
    start= auto ^
    depend= "Tcpip/Afd"

if %errorLevel% neq 0 (
    if "%SILENT_MODE%"=="0" (
        echo Error: Failed to create service
        pause
    )
    exit /b 1
)

REM Configure service recovery options
if "%SILENT_MODE%"=="0" echo Configuring service recovery options...
sc failure "CellframeDiagtool" reset= 86400 actions= restart/10000/restart/30000/restart/60000 >nul 2>&1

REM Set service to restart on failure
sc config "CellframeDiagtool" failure= restart >nul 2>&1

REM Start the service
if "%SILENT_MODE%"=="0" echo Starting service...
sc start "CellframeDiagtool" >nul 2>&1

if %errorLevel% equ 0 (
    if "%SILENT_MODE%"=="0" (
        echo Service installed and started successfully!
        echo You can manage the service through Windows Services (services.msc)
    )
) else (
    if "%SILENT_MODE%"=="0" echo Service created but failed to start. Check Windows Event Log for details.
)

if "%SILENT_MODE%"=="0" (
    echo.
    echo Installation complete.
    pause
)
