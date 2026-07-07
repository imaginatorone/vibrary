@echo off
rem Vibrary - one-click repair/heal (Windows). Double-click to run.
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bin\repair.ps1" %*
echo.
pause
