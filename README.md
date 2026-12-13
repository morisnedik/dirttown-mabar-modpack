# Dirt Town 0.2.0 — Mabar Modpack

Modpack siap pakai untuk **Dirt Town `0.2.0` (`5c25db8fe242`, Steam Build `27290801`)** — semua file 100% sinkron supaya bisa mabar tanpa error *"game data differs"*.

## Isi Modpack
1. **Native Mod Runtime `0.6.10-rc9`** (`version.dll`) + **Core Optimizations `0.5.0`** (`dt_mods/core-optimizations/`) — D3D12 pipeline cache, background shader compile, CPU & AVX2 tow-chain optimization.
2. **Mod Loader `3.0.0`** (`dt_chainload_modloader3.dll`) — otomatis di-chainload bareng Runtime `0.6.10-rc9`.
3. **Class 8 Crawler Dozer V1.0** (`class8_dozer` & `class8_dozer_bare`, official format 2 — semi-U blade + ripper / bare).
4. **CAT 395 V24 Excavator** (`cat395`, official format 2 — 4 varian add-on fixed bucket: GP G5, GP G7, Mass M4, Mass M5).
5. **Road Grading — CAT 140H Motor Grader** (`dtm_road_grading`, official format 2 — fixed untuk build `27290801`).
6. **CAEG Smooth Grading `1.2.0`** (`mods/caeg_smooth_grading/`) — kurva grade stick halus (`F7` on/off, `G` snap to grade, `L` anchor).
7. **Caterpillar 374F + AMI XMOR Bucket** (`mods/Caterpillar/`) + **Real-Life Liveries** (Komatsu WA500, HM460, extra paints).
8. **Performance Optimizer** (`mods/PerformanceOptimizer/`) — tweak performa tanah/pohon/map (`valley.toml` fixed untuk `0.2.0`).

## Cara Install (Untuk Teman Mabar — 1 Klik!)
1. Download **`Install_DirtTown_Mods.bat`**: https://raw.githubusercontent.com/morisnedik/dirttown-mabar-modpack/main/Install_DirtTown_Mods.bat
2. Pastikan game **Dirt Town** sedang ditutup.
3. **Double-click `Install_DirtTown_Mods.bat`** — otomatis deteksi folder Steam Dirt Town, backup mod lama, download & install seluruh modpack + sync semua official format 2 mods ke `%APPDATA%\Dirt Town\<SteamID>\mods\`.
4. Buka Dirt Town lewat Steam dan langsung mabar!

## Kontrol In-Game
- **`F10`**: Spawner (FROM MODS: Class 8 Dozer, CAT 395 × 4, Road Grader 140H; Stock: Excavator = CAT 374F, Planing Bucket = AMI XMOR)
- **`F8`**: Menu Native Mods / Core Optimizations
- **`F7` / `G` / `L`**: CAEG Smooth Grading (Smooth on/off, Snap to Grade, Anchor)
