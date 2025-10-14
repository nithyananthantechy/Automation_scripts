@echo off
:: Batch file to launch PowerShell script as Administrator

:: Get full path to this batch file's directory
set "SCRIPT_DIR=%~dp0"
set "PS_SCRIPT=%SCRIPT_DIR%Uninstall-OpenSSH.ps1"

:: Launch PowerShell with elevated privileges
powershell -Command "Start-Process PowerShell -ArgumentList '-ExecutionPolicy Bypass -File \"%PS_SCRIPT%\"' -Verb RunAs"
