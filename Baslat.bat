@echo off
title Emberlog - Boss Olum Sayaci
cd /d "%~dp0"

rem Emberlog olum sayisini oyunun belleginden kendisi okur.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0BossSayac.ps1"
pause
