@echo off
rem Builds the RELEASE portable ZIP (with license checks). For publishing.
cd /d "%~dp0"
echo Building the Elementa release - this can take a while. Please wait...
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "scripts\make-portable.ps1"
echo.
echo ------------------------------------------------------------
echo If you see an ERROR above, copy it and send it to Claude.
echo ------------------------------------------------------------
pause
