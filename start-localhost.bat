@echo off
title Amsterdam Roleplay - Localhost
cd /d "%~dp0"

set PORT=8080

REM Stop oude server op dezelfde poort (anders werkt status niet)
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":%PORT% " ^| findstr "LISTENING"') do (
  taskkill /F /PID %%a >nul 2>nul
)

echo ============================================
echo   Amsterdam Roleplay - lokale webserver
echo   Site:  http://localhost:%PORT%
echo   Store: http://localhost:%PORT%/store.html
echo   Admin: http://localhost:%PORT%/admin.html
echo   Status: live spelers via /api/status
echo   (sluit dit venster om te stoppen)
echo ============================================
echo.

start "" "http://localhost:%PORT%"

where py >nul 2>nul
if %errorlevel%==0 (
    py -3 server.py
    goto :eof
)

echo.
echo Python (py) niet gevonden.
echo Installeer Python via https://www.python.org/downloads/
echo.
pause
