# Dirt Town 0.2.0 — Mabar Modpack

Modpack siap pakai untuk **Dirt Town `0.2.0` (`5c25db8fe242`, Steam Build `27290801`)** — semua file 100% sinkron supaya bisa mabar tanpa error *"game data differs"*.

## Isi Modpack
1. **Dirt Town Native Mod Runtime `0.6.10-rc9`** (`version.dll`) + **Core Optimizations `0.5.0`** (`dt_mods/core-optimizations/`) — D3D12 pipeline cache, background shader compile, CPU & AVX2 tow-chain optimization.
2. **Mod Loader `3.0.0`** (`dt_chainload_modloader3.dll`) — otomatis di-chainload bareng Runtime `0.6.10-rc9`.
3. **Caterpillar Pack v1.7.0** (`mods/Caterpillar/`):
   - **CAT D8T Dozer** (slot `Crawler dozer`) — blade, silinder lift/tilt, dan lampu depan sudah diperbaiki.
   - **CAT 374F Excavator** (slot `Excavator`) + Tiltrotator.
   - **AMI XMOR Bucket** (slot `Planing bucket` & bucket CAT 374F) — arah vertikal sudah diperbaiki.
4. **Road Grading — CAT 140H Motor Grader** (`mods/RoadGrading/` & AppData `dtm_road_grading`, official format 2 — hanya motor grader tanpa heavy haul tractor).
5. **Real-Life Liveries** (`mods/RealLifeLiveries/`) — Komatsu WA500 Wheel Loader, Komatsu HM460 Hauler, dan pilihan cat tambahan.
6. **Performance Optimizer** (`mods/PerformanceOptimizer/`) — tweak performa tanah/pohon/map (`valley.toml` sudah fix untuk `0.2.0`).

## Cara Install (Untuk Teman Mabar — 1 Klik!)
1. Download file **`Install_DirtTown_Mods.bat`** dari repo ini (klik file-nya → tombol **Download raw file**).
2. Pastikan game **Dirt Town** sedang ditutup.
3. **Double-click `Install_DirtTown_Mods.bat`**:
   - Otomatis mendeteksi folder Steam Dirt Town kamu.
   - Otomatis mem-backup mod lama (kalau ada) ke folder `_mod_backup_...`.
   - Otomatis mengunduh & memasang seluruh modpack + Road Grading ke profil game kamu.
   - **Aman:** `dirttown.exe`, `data.pack`, dan save game tidak pernah diubah.
4. Buka Dirt Town lewat Steam dan langsung mabar!

## Kontrol In-Game
- **`F10`**: Spawner (Crawler Dozer = CAT D8T, Excavator = CAT 374F, Planing Bucket = AMI XMOR, Road Grader = CAT 140H)
- **`F8`**: Menu Native Mods / Core Optimizations

## Cara Uninstall (Kembali ke Vanilla)
Jalankan **`Uninstall_DirtTown_Mods.bat`** untuk menghapus semua mod tanpa menyentuh save game.
