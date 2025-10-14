@echo off
echo === Starting Algomox Agent Removal on %COMPUTERNAME% ===

:: Uninstall the Algomox AIOps Agent
echo [1/4] Uninstalling Algomox AIOps Agent...
wmic product where "Name='Algomox AIOps Agent'" call uninstall /nointeractive >nul 2>&1

:: Wait a bit for uninstall to complete
timeout /t 5 /nobreak >nul

echo [2/4] Stopping AIOps services (if running)...
net stop "AIOpsAgent" /y >nul 2>&1
net stop "AIOpsAgentMonitoringTool" /y >nul 2>&1
net stop "AIOpsTraceCollector" /y >nul 2>&1

taskkill /f /im AIOpsAgentMonitoringTool.exe >nul 2>&1
taskkill /f /im AIOpsAgent.exe >nul 2>&1
taskkill /f /im AIOpsTraceCollector.exe >nul 2>&1

timeout /t 5 /nobreak >nul

echo [3/4] Deleting Algomox folders...

IF EXIST "C:\Program Files\Algomox" (
    takeown /f "C:\Program Files\Algomox" /r /d y >nul
    icacls "C:\Program Files\Algomox" /grant administrators:F /t >nul
    rmdir /s /q "C:\Program Files\Algomox"
) ELSE (
    echo Algomox folder not found.
)

:: Final message
echo [4/4] Cleanup complete on %COMPUTERNAME%
pause
