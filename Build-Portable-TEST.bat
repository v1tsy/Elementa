@echo off
rem Builds Elementa.exe + a portable ZIP for LOCAL TESTING (license check skipped).
cd /d "%~dp0"
echo Building Elementa - the first build can take 5-15 minutes. Please wait...
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "scripts\make-portable.ps1" -SkipLicenseCheck
echo.
echo ------------------------------------------------------------
echo If the build succeeded, a folder with Elementa.exe opened.
echo If you see an ERROR above, copy it and send it to Claude.
echo ------------------------------------------------------------
pause
