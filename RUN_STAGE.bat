@echo off
setlocal enabledelayedexpansion
title Patch and Ping - Workbench Stage Direct Launcher

:: ==============================================================================
:: PATCH & PING - WORKBENCH STAGE DIRECT LAUNCHER
:: Jalankan praktikum langsung ke Tahap 1 s/d 5 tanpa perlu lewat Overworld.
:: Setiap revisi kode GDScript otomatis langsung ter-update tanpa recompile!
:: ==============================================================================

:: 1. Deteksi executable Godot (Console atau Windowed)
set "GODOT_BIN="

if exist "C:\Users\WA\Downloads\TUGAS PKKMB\Workshop Pengembangan Gim\Godot_v4.7.2-stable_win64_console.exe" (
    set "GODOT_BIN=C:\Users\WA\Downloads\TUGAS PKKMB\Workshop Pengembangan Gim\Godot_v4.7.2-stable_win64_console.exe"
) else if exist "C:\Users\WA\Downloads\TUGAS PKKMB\Workshop Pengembangan Gim\Godot_v4.7.2-stable_win64.exe" (
    set "GODOT_BIN=C:\Users\WA\Downloads\TUGAS PKKMB\Workshop Pengembangan Gim\Godot_v4.7.2-stable_win64.exe"
) else (
    where godot >nul 2>nul
    if %errorlevel% equ 0 (
        for /f "tokens=*" %%i in ('where godot') do set "GODOT_BIN=%%i"
    )
)

if "%GODOT_BIN%"=="" (
    echo [ERROR] Executable Godot 4 tidak ditemukan!
    echo Pastikan Godot_v4.7.2-stable_win64.exe terpasang di folder Workshop Pengembangan Gim.
    pause
    exit /b 1
)

:MENU
cls
echo ==============================================================================
echo                 PATCH ^& PING - WORKBENCH STAGE DIRECT LAUNCHER
echo ==============================================================================
echo  Pilih Stage Praktikum yang ingin langsung dites:
echo.
echo    [1] Tahap 1 : Kupas Jaket Luar ^& Urai Twisted-Pair
echo    [2] Tahap 2 : Susun Urutan Pinout (T568A / T568B) ^& Potong Rata 12mm
echo    [3] Tahap 3 : Sisip RJ-45 ^& Crimp Ratchet Jaw (Revamped TKJ Simulation)
echo    [4] Tahap 4 : Uji LAN Tester Handheld (TX/RX) ^& Matriks Live 8-Pin
echo    [5] Tahap 5 : Interkoneksi Dual Laptop, Ping CLI ^& Laporan Praktikum
echo.
echo    [T] Jalankan Full Automated Test Suite (Unit Test Headless)
echo    [Q] Keluar
echo ==============================================================================
set /p "CHOICE=Masukkan pilihan Anda [1-5 / T / Q]: "

if /i "%CHOICE%"=="Q" goto EXIT
if /i "%CHOICE%"=="T" goto RUN_TESTS
if "%CHOICE%"=="1" goto LAUNCH_STAGE
if "%CHOICE%"=="2" goto LAUNCH_STAGE
if "%CHOICE%"=="3" goto LAUNCH_STAGE
if "%CHOICE%"=="4" goto LAUNCH_STAGE
if "%CHOICE%"=="5" goto LAUNCH_STAGE

echo Pilihan tidak valid! Silakan masukkan 1, 2, 3, 4, 5, T, atau Q.
timeout /t 2 >nul
goto MENU

:LAUNCH_STAGE
cls
echo ==============================================================================
echo Membuka Workbench langsung pada TAHAP %CHOICE%...
echo [TIPS]: Di dalam window game, Anda juga bisa klik tombol [STG 1-5] di kanan atas
echo         untuk langsung berganti stage secara instan tanpa menutup game!
echo ==============================================================================
echo.
"%GODOT_BIN%" --path "%~dp0." -s "res://tests/tools/stage_direct_launcher.gd" -- --stage %CHOICE%
goto MENU

:RUN_TESTS
cls
echo ==============================================================================
echo Menjalankan Seluruh Unit Test Workbench...
echo ==============================================================================
echo.
echo [1/3] Menjalankan Pipeline Lengkap Tahap 1 s/d 5...
"%GODOT_BIN%" --headless --path "%~dp0." --script tests/test_workbench_full_pipeline.gd
echo.
echo [2/3] Menjalankan Pengujian Mekanik Crimping ^& Indikator...
"%GODOT_BIN%" --headless --path "%~dp0." --script tests/test_crimp_squeeze_and_yellow_indicator.gd
echo.
echo [3/3] Menjalankan Pengujian Scramble Pinout ^& Stage 4 LAN Tester Handheld...
"%GODOT_BIN%" --headless --path "%~dp0." --script tests/test_stage3_scramble_and_stage4_tester.gd
echo.
echo ==============================================================================
echo Pengujian selesai.
pause
goto MENU

:EXIT
echo Terima kasih!
exit /b 0
