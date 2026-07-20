@echo off
REM Burp Suite Request Capture - Batch Wrapper
REM This script provides an easy command-line interface to the PowerShell capture tool

setlocal enabledelayedexpansion

set "SCRIPT_DIR=%~dp0"
set "PS_SCRIPT=%SCRIPT_DIR%burp-capture-advanced.ps1"
set "OUTPUT_PATH=%USERPROFILE%\Documents"
set "DURATION=300"
set "PROXY_PORT=8080"

:parse_args
if "%1"=="" goto run_capture
if /i "%1"=="-h" goto show_help
if /i "%1"=="--help" goto show_help
if /i "%1"=="-o" (
    set "OUTPUT_PATH=%2"
    shift
    shift
    goto parse_args
)
if /i "%1"=="-d" (
    set "DURATION=%2"
    shift
    shift
    goto parse_args
)
if /i "%1"=="-p" (
    set "PROXY_PORT=%2"
    shift
    shift
    goto parse_args
)
shift
goto parse_args

:run_capture
cls
echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║     BURP SUITE REQUEST CAPTURE AND EXPORT                  ║
echo ╚════════════════════════════════════════════════════════════╝
echo.
echo Output Path:   %OUTPUT_PATH%
echo Duration:      %DURATION% seconds
echo Proxy Port:    %PROXY_PORT%
echo.

if not exist "%PS_SCRIPT%" (
    echo [ERROR] PowerShell script not found: %PS_SCRIPT%
    goto error
)

REM Check if PowerShell execution policy allows running scripts
powershell -NoProfile -ExecutionPolicy Bypass -Command "& '%PS_SCRIPT%' -OutputPath '%OUTPUT_PATH%' -Duration %DURATION% -ProxyPort %PROXY_PORT%"

if %ERRORLEVEL% neq 0 (
    goto error
)

echo.
echo [SUCCESS] Capture completed. Check output directory for results.
echo Output: %OUTPUT_PATH%
echo.
pause
exit /b 0

:show_help
cls
echo.
echo Burp Suite Request Capture Tool
echo ════════════════════════════════════════
echo.
echo USAGE:
echo   burp-capture.bat [OPTIONS]
echo.
echo OPTIONS:
echo   -o PATH       Output directory for captured requests (default: Documents)
echo   -d SECONDS    Capture duration in seconds (default: 300)
echo   -p PORT       Burp proxy port (default: 8080)
echo   -h, --help    Show this help message
echo.
echo EXAMPLES:
echo   burp-capture.bat
echo     Captures requests for 5 minutes to Documents folder
echo.
echo   burp-capture.bat -d 120 -o C:\Requests
echo     Captures requests for 2 minutes to C:\Requests
echo.
echo   burp-capture.bat -p 9090 -d 60
echo     Captures from port 9090 for 1 minute
echo.
pause
exit /b 0

:error
echo.
echo [ERROR] An error occurred during capture.
echo Please check that:
echo   1. Burp Suite Community Edition is installed
echo   2. The output directory exists or can be created
echo   3. You have proper permissions
echo.
pause
exit /b 1
