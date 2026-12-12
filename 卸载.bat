@echo off
title Voice Input Hotkey - Uninstall
cd /d "%~dp0"
echo Uninstalling...
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0uninstall.ps1"
echo.
pause
