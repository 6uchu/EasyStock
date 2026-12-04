@echo off
setlocal
chcp 65001 >nul

set "ROOT=%~dp0"
set "APP=%ROOT%portfolio-app"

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

powershell -NoProfile -ExecutionPolicy Bypass -File "%APP%\portfolio-frontend\start-demo.ps1"
if errorlevel 1 (
    echo EasyStock demo server could not be started.
    pause
    exit /b 1
)
endlocal
