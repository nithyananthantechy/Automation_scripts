@echo off
set SERVER=103.192.65.59
set USER=aiops_app_server
set BACKUP_DIR=D:\centos-backup
set PPK_FILE=C:\Users\Dc_AIOps\.ssh\id_rsa.ppk

echo Starting full server backup from %SERVER% to %BACKUP_DIR%...
echo.

"C:\Program Files (x86)\WinSCP\WinSCP.com" ^
  /command ^
  "open sftp://%USER%@%SERVER%/ -privatekey=""%PPK_FILE%"" -hostkey=* " ^
  "option batch abort" ^
  "option confirm off" ^
  "synchronize local %BACKUP_DIR%\backup-%date:~10,4%-%date:~4,2%-%date:~7,2% / -delete" ^
  "close" ^
  "exit"

echo.
echo Backup finished. Press any key to exit...
pause >nul
