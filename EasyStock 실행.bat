@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul

set "ROOT=%~dp0"
set "APP=%ROOT%portfolio-app"

if not exist "%APP%\portfolio-backend\.venv\Scripts\python.exe" (
    echo Backend Python environment was not found.
    echo Please check that portfolio-app\portfolio-backend\.venv exists.
    pause
    exit /b 1
)

where npm >nul 2>nul
if errorlevel 1 (
    echo Node.js and npm are required. Install Node.js, then run this file again.
    pause
    exit /b 1
)

if not exist "%APP%\portfolio-frontend\node_modules" (
    echo Installing frontend packages for the first run...
    pushd "%APP%\portfolio-frontend"
    call npm install
    if errorlevel 1 (
        popd
        echo Frontend package installation failed.
        pause
        exit /b 1
    )
    popd
)

"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -Command "try { $health = Invoke-RestMethod 'http://127.0.0.1:8001/health' -TimeoutSec 2; if ($health.status -eq 'ok') { exit 0 } } catch {}; exit 1" >nul 2>nul
if errorlevel 1 (
    start "EasyStock Backend" /D "%APP%\portfolio-backend" "%APP%\portfolio-backend\.venv\Scripts\python.exe" -m uvicorn app.main:app --reload --host 127.0.0.1 --port 8001
    set "BACKEND_READY=0"
    for /l %%I in (1,1,30) do (
        "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -Command "try { $health = Invoke-RestMethod 'http://127.0.0.1:8001/health' -TimeoutSec 1; if ($health.status -eq 'ok') { exit 0 } } catch {}; exit 1" >nul 2>nul
        if not errorlevel 1 set "BACKEND_READY=1"
        if "!BACKEND_READY!"=="1" goto backend_ready
        timeout /t 1 /nobreak >nul
    )
    echo EasyStock backend did not become ready on port 8001.
    echo Check whether another program is using port 8001 and review the backend window.
    pause
    exit /b 1
)

:backend_ready
powershell -NoProfile -ExecutionPolicy Bypass -File "%APP%\portfolio-frontend\start-demo.ps1" -Live
if errorlevel 1 (
    echo EasyStock frontend could not be started.
    pause
    exit /b 1
)
endlocal
