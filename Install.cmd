@echo off
setlocal
title AE Paste Image - Install

set "SRC=%~dp0files"
set "DEST=%LOCALAPPDATA%\AEPasteImage"

if not exist "%SRC%\AEPasteImage.exe" (
    echo Could not find the "files" folder next to this installer.
    echo Extract the whole zip first, then run Install.cmd from the extracted folder.
    echo.
    pause
    exit /b 1
)

rem Stop a copy that is already running, so its files can be replaced.
taskkill /f /im AEPasteImage.exe >nul 2>&1

if not exist "%DEST%" mkdir "%DEST%"
rem One file at a time: a wildcard copy fails on Google Drive folders.
set "FAIL="
for %%F in ("%SRC%\*") do copy /y "%%~fF" "%DEST%\" >nul || set "FAIL=1"
if defined FAIL (
    echo Could not copy the files to:
    echo   %DEST%
    echo.
    pause
    exit /b 1
)

rem Start with Windows (current user only, no administrator rights needed).
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v AEPasteImage /t REG_SZ /d "\"%DEST%\AEPasteImage.exe\"" /f >nul

start "" "%DEST%\AEPasteImage.exe"

echo AE Paste Image is installed and running.
echo.
echo   In After Effects: copy an image anywhere, then press Alt+Shift+V.
echo   In Photoshop: press Shift+F7 to show or hide the Layer Comps panel.
echo.
echo   Installed to: %DEST%
echo   To remove it, run Uninstall.cmd.
echo.
pause
