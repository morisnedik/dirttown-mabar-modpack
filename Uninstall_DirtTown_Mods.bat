@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul 2>&1
title Dirt Town 0.2.0 - Uninstall Modpack

echo ====================================================================
echo   DIRT TOWN 0.2.0 - UNINSTALL MODPACK (KEMBALI KE VANILLA)
echo ====================================================================
echo   Script ini hanya menghapus file mod/loader.
echo   Save game, dirttown.exe, dan data.pack TIDAK akan dihapus.
echo ====================================================================
echo.

tasklist /FI "IMAGENAME eq dirttown.exe" 2>nul | find /I "dirttown.exe" >nul
if %ERRORLEVEL%==0 (
    echo [GAGAL] Tutup game Dirt Town terlebih dahulu!
    pause
    exit /b 1
)

set "GAME_DIR="
for /f "usebackq delims=" %%P in (`powershell -NoProfile -ExecutionPolicy Bypass -Command "$found = $null; $paths = @(); try { $sp = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction Stop).SteamPath; if ($sp) { $paths += $sp; $vdf = Join-Path $sp 'steamapps\libraryfolders.vdf'; if (Test-Path $vdf) { $c = Get-Content $vdf -Raw; [regex]::Matches($c, '\"path\"\s+\"([^\"]+)\"') | ForEach-Object { $paths += ($_.Groups[1].Value -replace '\\\\', '\') } } } } catch {}; foreach ($drv in @('C','D','E','F','G','H')) { $paths += ($drv + ':\SteamLibrary'); $paths += ($drv + ':\Program Files (x86)\Steam'); $paths += ($drv + ':\Steam') }; foreach ($base in ($paths | Select-Object -Unique)) { $cand = Join-Path $base 'steamapps\common\Dirt Town'; if (Test-Path (Join-Path $cand 'dirttown.exe')) { $found = $cand; break } }; if ($found) { Write-Output $found }"`) do (
    set "GAME_DIR=%%P"
)

if not defined GAME_DIR (
    set /p "GAME_DIR=Path folder Dirt Town: "
    set "GAME_DIR=!GAME_DIR:"=!"
)

if not exist "%GAME_DIR%\dirttown.exe" (
    echo [GAGAL] dirttown.exe tidak ditemukan di "%GAME_DIR%".
    pause
    exit /b 1
)

set /p "OK=Hapus semua mod di "%GAME_DIR%"? (Y/N): "
if /I not "%OK%"=="Y" exit /b 0

if exist "%GAME_DIR%\version.dll" del /F /Q "%GAME_DIR%\version.dll"
for %%F in ("%GAME_DIR%\dt_chainload_*.dll") do del /F /Q "%%~fF"
if exist "%GAME_DIR%\dt_mods.toml" del /F /Q "%GAME_DIR%\dt_mods.toml"
if exist "%GAME_DIR%\dt_mods.ingame.toml" del /F /Q "%GAME_DIR%\dt_mods.ingame.toml"
if exist "%GAME_DIR%\dt_mods" rmdir /s /q "%GAME_DIR%\dt_mods"
if exist "%GAME_DIR%\mods" rmdir /s /q "%GAME_DIR%\mods"

for /d %%U in ("%APPDATA%\Dirt Town\*") do (
    for %%O in (dtm_road_grading class8_dozer class8_dozer_bare bouteur_combrune cat395 cat374f hino500) do (
        if exist "%%~fU\mods\%%O" rmdir /s /q "%%~fU\mods\%%O"
    )
)

echo.
echo [SELESAI] Semua mod sudah dibersihkan. Dirt Town kembali ke vanilla!
pause
exit /b 0
