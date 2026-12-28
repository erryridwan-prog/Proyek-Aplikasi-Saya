@echo off
title Server Intranet Kontrol Invoice - PT Lindu Putra Utama
cd /d "%~dp0"
echo ========================================================
echo   MENYALAKAN SERVER WEB KONTROL INVOICE PT LINDU PUTRA UTAMA
echo   Akses Lokal : http://localhost:8001
echo   Akses LAN   : http://192.168.2.9:8001
echo ========================================================
echo Jangan tutup jendela ini selama aplikasi digunakan.
echo.
start "" "http://localhost:8001"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0server_lpu.ps1"
pause
