@echo off
rem Installeert Sean's Karaoke Show. Dubbelklik op dit bestand.
rem
rem Het eigenlijke werk doet windows\installeer.ps1. Windows blokkeert zulke
rem PowerShell-scripts vaak; "-ExecutionPolicy Bypass" maakt een uitzondering
rem voor alleen dit ene script. De instelling van je computer verandert niet.

chcp 65001 >nul
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0windows\installeer.ps1" %*
echo.
pause
