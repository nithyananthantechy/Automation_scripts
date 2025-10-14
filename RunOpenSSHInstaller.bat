<<<<<<< HEAD
@echo off
:: Auto-elevate PowerShell script to run with admin rights

:: Get script folder path
set "script_dir=%~dp0"
set "ps1_file=%script_dir%Enable-OpenSSH.ps1"

:: Check if PS1 file exists
if not exist "%ps1_file%" (
    echo ❌ PowerShell script not found: "%ps1_file%"
    pause
    exit /b
)

:: Run the PowerShell script as admin
echo 🔄 Launching PowerShell script with elevated rights...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "Start-Process PowerShell -ArgumentList '-ExecutionPolicy Bypass -File \"%ps1_file%\"' -Verb RunAs"

pause
=======
@echo off
:: Auto-elevate PowerShell script to run with admin rights

:: Get script folder path
set "script_dir=%~dp0"
set "ps1_file=%script_dir%Enable-OpenSSH.ps1"

:: Check if PS1 file exists
if not exist "%ps1_file%" (
    echo ❌ PowerShell script not found: "%ps1_file%"
    pause
    exit /b
)

:: Run the PowerShell script as admin
echo 🔄 Launching PowerShell script with elevated rights...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "Start-Process PowerShell -ArgumentList '-ExecutionPolicy Bypass -File \"%ps1_file%\"' -Verb RunAs"

pause
>>>>>>> b3d5992 (Initial commit)
