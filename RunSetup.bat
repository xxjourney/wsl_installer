@echo off
:: Check for Administrator privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ========================================================
    echo   ERROR: Administrator Privileges Required
    echo ========================================================
    echo This script requires administrative permissions to install WSL.
    echo Please right-click on this file and select "Run as administrator".
    echo If passing arguments, please open an Administrator command prompt first.
    echo.
    pause
    exit /b 1
)

echo Administrator privileges confirmed.
echo Starting AutoSetup...

:: Check if a parameter was passed
if "%~1"=="" (
    echo No distribution specified, using default ^(Ubuntu^).
    powershell.exe -ExecutionPolicy Bypass -NoProfile -File "%~dp0AutoSetup.ps1"
) else (
    echo Using specified distribution: %~1
    powershell.exe -ExecutionPolicy Bypass -NoProfile -File "%~dp0AutoSetup.ps1" -WslDistroName "%~1"
)

echo.
pause
