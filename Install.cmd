@echo off
rem Vibrary - one-click install (Windows). Double-click to run.
rem Optional args pass through, e.g.:  Install.cmd -Tool claude -Categories threejs,telegram
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bin\install.ps1" %*
echo.
pause
