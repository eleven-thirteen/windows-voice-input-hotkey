@echo off
title Voice Input Hotkey - Install
cd /d "%~dp0"
echo Installing, please wait...
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"
echo.
pause
