@echo off
rem Haalt Sean's Karaoke Show weer weg. Dubbelklik op dit bestand.
rem Je gewone Firefox blijft zoals hij is.

chcp 65001 >nul
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0windows\verwijder.ps1" %*
echo.
pause
