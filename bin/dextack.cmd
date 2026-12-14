@echo off
rem dextack command for cmd and PowerShell. The real logic is in ..\tools\dextack.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\tools\dextack.ps1" %*
exit /b %ERRORLEVEL%
