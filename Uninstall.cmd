@echo off
setlocal
title AE Paste Image - Uninstall

set "DEST=%LOCALAPPDATA%\AEPasteImage"

taskkill /f /im AEPasteImage.exe >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v AEPasteImage /f >nul 2>&1
if exist "%DEST%" rmdir /s /q "%DEST%"

echo AE Paste Image has been removed.
echo Images you already pasted stay in the "Pasted" folders next to your projects.
echo.
pause
