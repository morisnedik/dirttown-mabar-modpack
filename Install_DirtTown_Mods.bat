@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul 2>&1
title Dirt Town 0.2.0 - Mabar Modpack Installer

set "REPO_OWNER=morisnedik"
set "REPO_NAME=dirttown-mabar-modpack"
set "REPO_BRANCH=main"
set "ZIP_URL=https://github.com/%REPO_OWNER%/%REPO_NAME%/archive/refs/heads/%REPO_BRANCH%.zip"

echo ====================================================================
echo   DIRT TOWN 0.2.0 - MABAR MODPACK INSTALLER
echo   Repo: https://github.com/%REPO_OWNER%/%REPO_NAME%
echo ====================================================================
echo.
echo   Mod yang akan dipasang:
echo     1. Native Mod Runtime 0.7.0 + Core Optimizations 0.5.0
echo     2. Multiplayer Optimizations 0.2.2 (Co-op netcode ^& 16-player)
echo     3. Mod Loader 3.0.0 (chainloaded otomatis)
echo     4. Vehicle Framework 0.2.2 (Terra Companion) + Terra G240 0.1.1 (dt_mods)
echo     5. CAT 374F XMOR Excavator (Official Format 2 — curved XMOR shell, cab HUD)
echo     6. Class 8 Crawler Dozer V1.0 x2 (3D CAT badge, 2-axis sticks ^& grade HUD)
echo     7. Bouteur Combrune 0.6.3 (Official Format 2 Dozer + soundpack)
echo     8. Hino 500 FM 260 JD (Official Format 2 — steering, twin rams, RHD cab)
echo     9. CAEG Smooth Grading 1.2.0 (F7 smooth, G snap, L anchor)
echo    10. Real-Life Liveries (Komatsu WA500, HM460) + Performance Optimizer
echo     * CAT 395 ^& Cat 140H Road Grading otomatis dibersihkan saat update.
echo     * Excavator ^& semua bucket vanilla TETAP utuh (tidak ditimpa).
echo.
echo   * Aman: dirttown.exe, data.pack, dan save game TIDAK disentuh.
echo   * Backup otomatis dibuat jika sudah ada mod sebelumnya.
echo ====================================================================
echo.

:: 1. Pastikan dirttown.exe tidak sedang berjalan
tasklist /FI "IMAGENAME eq dirttown.exe" 2>nul | find /I "dirttown.exe" >nul
if %ERRORLEVEL%==0 (
    echo [PERINGATAN] Dirt Town sedang berjalan!
    echo Tutup game Dirt Town terlebih dahulu, lalu tekan tombol apa saja...
    pause
    tasklist /FI "IMAGENAME eq dirttown.exe" 2>nul | find /I "dirttown.exe" >nul
    if !ERRORLEVEL!==0 (
        echo [GAGAL] dirttown.exe masih berjalan. Tutup game dulu lalu jalankan ulang.
        pause
        exit /b 1
    )
)

:: 2. Deteksi otomatis folder Dirt Town (Steam Registry + scan drive C..H)
set "GAME_DIR="
for /f "usebackq delims=" %%P in (`powershell -NoProfile -ExecutionPolicy Bypass -Command "$found = $null; $paths = @(); try { $sp = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction Stop).SteamPath; if ($sp) { $paths += $sp; $vdf = Join-Path $sp 'steamapps\libraryfolders.vdf'; if (Test-Path $vdf) { $c = Get-Content $vdf -Raw; [regex]::Matches($c, '\"path\"\s+\"([^\"]+)\"') | ForEach-Object { $paths += ($_.Groups[1].Value -replace '\\\\', '\') } } } } catch {}; foreach ($drv in @('C','D','E','F','G','H')) { $paths += ($drv + ':\SteamLibrary'); $paths += ($drv + ':\Program Files (x86)\Steam'); $paths += ($drv + ':\Steam') }; foreach ($base in ($paths | Select-Object -Unique)) { $cand = Join-Path $base 'steamapps\common\Dirt Town'; if (Test-Path (Join-Path $cand 'dirttown.exe')) { $found = $cand; break } }; if ($found) { Write-Output $found }"`) do (
    set "GAME_DIR=%%P"
)

if defined GAME_DIR (
    echo [OK] Folder Dirt Town ditemukan otomatis:
    echo      "%GAME_DIR%"
    echo.
    set /p "CONFIRM=Gunakan folder ini? (Y/N, default Y): "
    if /I "!CONFIRM!"=="N" set "GAME_DIR="
)

if not defined GAME_DIR (
    echo.
    echo Masukkan path lengkap folder Dirt Town (contoh: D:\SteamLibrary\steamapps\common\Dirt Town)
    set /p "GAME_DIR=Path folder Dirt Town: "
    set "GAME_DIR=!GAME_DIR:"=!"
)

if not exist "%GAME_DIR%\dirttown.exe" (
    echo.
    echo [GAGAL] dirttown.exe tidak ditemukan di: "%GAME_DIR%"
    echo Pastikan path mengarah ke folder utama game Dirt Town.
    pause
    exit /b 1
)

echo.
echo [INFO] Target instalasi: "%GAME_DIR%"

:: 3. Tentukan sumber file (lokal game_files\ jika ada, atau download dari GitHub)
set "SCRIPT_DIR=%~dp0"
set "SRC_FILES="
set "TEMP_WORK="

if exist "%SCRIPT_DIR%game_files\version.dll" (
    echo [INFO] Menggunakan file modpack lokal dari folder installer...
    set "SRC_FILES=%SCRIPT_DIR%game_files"
) else (
    set "TEMP_WORK=%TEMP%\dt_mabar_install_%RANDOM%"
    mkdir "!TEMP_WORK!" >nul 2>&1
    set "ZIP_FILE=!TEMP_WORK!\modpack.zip"
    echo [1/4] Mengunduh modpack terbaru dari GitHub...
    echo       %ZIP_URL%
    curl.exe -L --fail --progress-bar -o "!ZIP_FILE!" "%ZIP_URL%"
    if errorlevel 1 (
        echo.
        echo [GAGAL] Tidak bisa mengunduh dari GitHub. Cek koneksi internet atau pastikan repo sudah public.
        rmdir /s /q "!TEMP_WORK!" >nul 2>&1
        pause
        exit /b 1
    )
    echo [2/4] Mengekstrak modpack...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -Path '!ZIP_FILE!' -DestinationPath '!TEMP_WORK!\ext' -Force"
    if errorlevel 1 (
        echo [GAGAL] Gagal mengekstrak ZIP modpack.
        rmdir /s /q "!TEMP_WORK!" >nul 2>&1
        pause
        exit /b 1
    )
    set "SRC_FILES=!TEMP_WORK!\ext\%REPO_NAME%-%REPO_BRANCH%\game_files"
    if not exist "!SRC_FILES!\version.dll" (
        echo [GAGAL] Struktur game_files tidak ditemukan di dalam ZIP.
        rmdir /s /q "!TEMP_WORK!" >nul 2>&1
        pause
        exit /b 1
    )
)

:: 4. Backup aman mod/loader lama jika ada
for /f "usebackq delims=" %%T in (`powershell -NoProfile -Command "Get-Date -Format 'yyyyMMdd_HHmmss'"`) do set "STAMP=%%T"
set "BAK_DIR=%GAME_DIR%\_mod_backup_%STAMP%"
set "NEED_BAK=0"
if exist "%GAME_DIR%\version.dll" set "NEED_BAK=1"
if exist "%GAME_DIR%\mods" set "NEED_BAK=1"
if exist "%GAME_DIR%\dt_mods" set "NEED_BAK=1"

if "%NEED_BAK%"=="1" (
    echo [3/4] Membuat backup mod lama ke "_mod_backup_%STAMP%"...
    mkdir "%BAK_DIR%" >nul 2>&1
    if exist "%GAME_DIR%\version.dll" move /Y "%GAME_DIR%\version.dll" "%BAK_DIR%\" >nul
    for %%F in ("%GAME_DIR%\dt_chainload_*.dll") do (
        if exist "%%~fF" move /Y "%%~fF" "%BAK_DIR%\" >nul
    )
    if exist "%GAME_DIR%\dt_mods.toml" move /Y "%GAME_DIR%\dt_mods.toml" "%BAK_DIR%\" >nul
    if exist "%GAME_DIR%\dt_mods" move /Y "%GAME_DIR%\dt_mods" "%BAK_DIR%\" >nul
    if exist "%GAME_DIR%\mods" move /Y "%GAME_DIR%\mods" "%BAK_DIR%\" >nul
)

:: 5. Pasang file modpack bersih (100% identik untuk mabar)
echo [4/4] Memasang modpack ke "%GAME_DIR%"...
copy /Y "%SRC_FILES%\version.dll" "%GAME_DIR%\version.dll" >nul
copy /Y "%SRC_FILES%\dt_chainload_modloader3.dll" "%GAME_DIR%\dt_chainload_modloader3.dll" >nul
copy /Y "%SRC_FILES%\dt_mods.toml" "%GAME_DIR%\dt_mods.toml" >nul
xcopy /E /I /Y /Q "%SRC_FILES%\dt_mods" "%GAME_DIR%\dt_mods" >nul
xcopy /E /I /Y /Q "%SRC_FILES%\mods" "%GAME_DIR%\mods" >nul

:: 6. Sinkronkan SEMUA official format 2 mods ke semua profil AppData Dirt Town
set "DT_APPDATA=%APPDATA%\Dirt Town"
if exist "%DT_APPDATA%" (
    for /d %%U in ("%DT_APPDATA%\*") do (
        if exist "%%~fU" (
            if not exist "%%~fU\mods" mkdir "%%~fU\mods" >nul 2>&1
            for %%S in (cat395 dtm_road_grading) do (
                if exist "%%~fU\mods\%%S" rmdir /s /q "%%~fU\mods\%%S" >nul 2>&1
            )
            for /d %%M in ("%GAME_DIR%\mods\*") do (
                if exist "%%~fM\official" (
                    for /d %%O in ("%%~fM\official\*") do (
                        if exist "%%~fO\mod.toml" (
                            echo [INFO] Sinkronisasi official mod %%~nxO ke profil: %%~nxU
                            if exist "%%~fU\mods\%%~nxO" rmdir /s /q "%%~fU\mods\%%~nxO" >nul 2>&1
                            xcopy /E /I /Y /Q "%%~fO" "%%~fU\mods\%%~nxO" >nul
                        )
                    )
                )
            )
        )
    )
)

:: Bersihkan folder sementara
if defined TEMP_WORK (
    rmdir /s /q "%TEMP_WORK%" >nul 2>&1
)

echo.
echo ====================================================================
echo   SELESAI! Modpack Dirt Town 0.2.0 siap dimainkan ^& mabar!
echo ====================================================================
echo   Kontrol in-game:
echo     - F10 : Spawner (FROM MODS: CAT 374F XMOR, Class 8 Dozer x2,
echo             Bouteur Combrune, Hino 500; Stock vanilla tetap utuh!)
echo     - F8  : Menu Native Mods (Core/MP Opts, Vehicle Framework 0.2.2, Terra G240)
echo     - Forward Station ^> CUSTOM VEHICLES / SHOP : Spawn Terra G240 Grader
echo     - F7 / G / L : CAEG Smooth Grading (Smooth / Snap / Anchor)
echo.
echo   Catatan mabar:
echo     Pastikan semua teman juga menjalankan Install_DirtTown_Mods.bat
echo     agar file mod 100%% sama (tidak kena error "game data differs").
echo ====================================================================
pause
exit /b 0
