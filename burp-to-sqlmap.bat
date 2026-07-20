@echo off
REM Convert Burp Suite captured requests to sqlmap format
REM Usage: burp-to-sqlmap.bat [input-file] [output-dir]

setlocal enabledelayedexpansion

set "SCRIPT_DIR=%~dp0"
set "PS_SCRIPT=%SCRIPT_DIR%burp-to-sqlmap.ps1"

REM Get input and output arguments
if "%1"=="" (
    echo Usage: burp-to-sqlmap.bat [captured-requests.txt] [output-directory]
    echo.
    echo Example:
    echo   burp-to-sqlmap.bat captured-requests_20260718.txt C:\sqlmap\requests
    echo.
    exit /b 1
)

set "INPUT_FILE=%1"
set "OUTPUT_DIR=%2"

if "!OUTPUT_DIR!"=="" (
    set "OUTPUT_DIR=sqlmap_requests"
)

cls
echo.
echo ============================================================
echo     BURP TO SQLMAP REQUEST CONVERTER
echo ============================================================
echo.
echo Input File:      !INPUT_FILE!
echo Output Directory: !OUTPUT_DIR!
echo.

if not exist "!PS_SCRIPT!" (
    echo [ERROR] PowerShell script not found: !PS_SCRIPT!
    exit /b 1
)

if not exist "!INPUT_FILE!" (
    echo [ERROR] Input file not found: !INPUT_FILE!
    exit /b 1
)

REM Run the PowerShell script
powershell -NoProfile -ExecutionPolicy Bypass -Command "& '!PS_SCRIPT!' -InputFile '!INPUT_FILE!' -OutputDir '!OUTPUT_DIR!' -SeparateFiles"

if %ERRORLEVEL% neq 0 (
    echo.
    echo [ERROR] Conversion failed.
    pause
    exit /b 1
)

echo.
echo [SUCCESS] Requests ready for sqlmap!
echo.
pause
exit /b 0
