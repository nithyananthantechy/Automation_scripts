@echo off
REM Ensure C:\Temp exists
if not exist C:\Temp mkdir C:\Temp

REM Output file path
set OUTPUTFILE=C:\Temp\SystemInfo.txt

REM Add system info
echo ===== SYSTEM INFORMATION ===== > "%OUTPUTFILE%"
systeminfo >> "%OUTPUTFILE%"

REM Add IP details
echo. >> "%OUTPUTFILE%"
echo ===== IP DETAILS ===== >> "%OUTPUTFILE%"
ipconfig >> "%OUTPUTFILE%"

REM Add full network configuration
echo. >> "%OUTPUTFILE%"
echo ===== NETWORK CONFIGURATION ===== >> "%OUTPUTFILE%"
ipconfig /all >> "%OUTPUTFILE%"

echo.
echo System and IP information saved to: %OUTPUTFILE%
pause
