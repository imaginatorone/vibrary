@echo off
rem Vibrary - uninstall (Windows). Double-click shows usage (safe, does nothing).
rem To actually remove, pass args, e.g.:  Uninstall.cmd -All   or   Uninstall.cmd -Tool codex
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bin\uninstall.ps1" %*
echo.
pause
