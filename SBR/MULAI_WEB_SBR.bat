@echo off
title Server Intranet Pembukuan - PT Sinar Budi Rahayu
cd /d "%~dp0"
echo ========================================================
echo   MENYALAKAN SERVER WEB INTRANET PT SINAR BUDI RAHAYU
echo   Akses Lokal : http://localhost:8002
echo   Akses LAN   : http://192.168.2.9:8002
echo ========================================================
echo Jangan tutup jendela ini selama aplikasi digunakan.
echo.
start "" "http://localhost:8002"
python "%~dp0server_sbr.py"
pause
