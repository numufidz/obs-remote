@echo off
title Launcher OBS Remote Mobile
setlocal enabledelayedexpansion

:: Pindah ke folder script
cd /d "%~dp0"

echo ==========================================
echo    LAUNCHER OBS REMOTE (LOCAL SERVER)
echo ==========================================
echo.
echo DEBUG: Tekan tombol apapun untuk mulai mencari IP dan menjalankan server...
pause

:: [1] Mencari Alamat IP
echo.
echo [1] Mencari Alamat IP...
echo ------------------------------------------
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /i "IPv4"') do (
    set ip=%%a
    set ip=!ip: ^=!
    echo Alamat IP ditemukan: http://!ip!:3000
)
echo ------------------------------------------
echo.

:: [2] Instruksi
echo [2] Buka alamat di atas pada browser HP.
echo (Pastikan HP dan PC berada di WiFi yang sama)
echo.

:: [3] Cek Python
python --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 goto use_node

:use_python
echo [3] Menjalankan Server (Python - Hemat RAM)...
echo.
if not exist "public" (
    echo [ERROR] Folder "public" tidak ditemukan!
    goto error_end
)
cd public
python -m http.server 3000
goto finished

:use_node
echo [3] Menjalankan Server (Node.js/Serve)...
echo.
npx serve "public" -l 3000
goto finished

:error_end
echo.
echo [ERROR] Gagal menjalankan server.
echo.

:finished
echo.
echo Server telah berhenti.
pause


