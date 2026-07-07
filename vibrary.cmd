@echo off
rem Vibrary project skill picker launcher (Windows).
rem Put this folder on PATH, then run `vibrary <cmd>` from any project directory.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bin\project.ps1" %*