@echo off
chcp 65001 >nul
title Instalador AureumAI (PT-BR)
echo.
echo ====================================================================
echo   AureumAI - Instalador Automatico para Ragnarok Online (PT-BR)
echo ====================================================================
echo.
powershell -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0instalar.ps1"
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo [ERRO] O instalador terminou com codigo %ERRORLEVEL%.
)
echo.
pause
