# Dirt Town 0.2.0 — Mabar Modpack

Modpack siap pakai untuk **Dirt Town `0.2.0` (`5c25db8fe242`, Steam Build `27290801`)** — semua file 100% sinkron supaya bisa mabar tanpa error *"game data differs"*.

## Isi Modpack (Total 5 Mesin Official Add-on + Optimasi + Framework)
1. **Native Mod Runtime `0.7.0`** (`version.dll`) + **Core Optimizations `0.5.0`** + **Multiplayer Optimizations `0.2.2`** (`dt_mods/` — D3D12 PSO cache, background shader compile, AVX2 tow-chain solver, rework multiplayer netcode & 16-player co-op).
2. **Mod Loader `3.0.0`** (`dt_chainload_modloader3.dll`) — otomatis di-chainload bareng Runtime `0.7.0`.
3. **Vehicle Framework `0.2.2` (Terra Companion)** + **Terra G240 `0.1.1`** (`dt_mods/` — wajib pakai companion `0.2.2` agar blueprint **Terra G240 Road Grader** aktif; beli/spawn lewat **Forward Station → tab `CUSTOM VEHICLES` / `SHOP`**).
4. **CAT 374F XMOR Excavator** (`cat374f`, official format 2 — shell `grains = true` melengkung + back/side-cheek tertutup rapat bebas tembus tanah, preview card `640×480`, `ground = true` carbody/house/boom, kamera eye pas & cab HUD tegak, 2-axis stick + pedal animasi; excavator & bucket vanilla tetap utuh!).
5. **Class 8 Crawler Dozer V1.0** (`class8_dozer` & `class8_dozer_bare`, official format 2 — badge 3D `CAT`-only rata bebas overlap, joystick 2-axis arah normal + tangan menempel pas di knob armrest, grade HUD tegak + light bar kiri/kanan di dash).
6. **Bouteur Combrune `0.6.3`** (`bouteur_combrune`, official format 2 crawler dozer lengkap dengan soundpack D10).
7. **Hino 500 FM 260 JD** (`hino500`, official format 2 — preview card `640×480`, steering `front_steer` ±22° rapi tanpa mentok bumper, twin telescopic hydraulic tipping cylinders, spakbor arch sejajar roda tandem, RHD cab animasi setir ±55° bebas tangan melintir, & `ground = true` chassis/cab/bak).
8. **CAEG Smooth Grading `1.2.0`** (`mods/caeg_smooth_grading/`) — kurva grade stick halus (`F7` on/off, `G` snap to grade, `L` anchor).
9. **Real-Life Liveries** (`mods/RealLifeLiveries/` — Komatsu WA500, HM460, extra paints) + **Performance Optimizer** (`0.2.0` fixed).

## Cara Install (Untuk Teman Mabar — 1 Klik!)
1. Download **`Install_DirtTown_Mods.bat`**: https://raw.githubusercontent.com/morisnedik/dirttown-mabar-modpack/main/Install_DirtTown_Mods.bat
2. Pastikan game **Dirt Town** sedang ditutup (jalankan Dirt Town dari Steam App ID asli `5275590`).
3. **Double-click `Install_DirtTown_Mods.bat`** — otomatis deteksi folder Steam Dirt Town, backup mod lama, bersihkan mod yang dihapus, download & install seluruh modpack + sync semua 5 official format 2 mods ke `%APPDATA%\Dirt Town\<SteamID>\mods\`.
4. Buka Dirt Town lewat Steam dan langsung mabar!

## Kontrol In-Game
- **`F10`**: Spawner (**FROM MODS**: CAT 374F XMOR, Class 8 Dozer × 2, Bouteur Combrune, Hino 500; semua mesin & bucket vanilla tetap utuh!)
- **Forward Station → `CUSTOM VEHICLES` / `SHOP`**: Tempat beli & spawn **Terra G240 Road Grader** (Vehicle Framework)
- **`F8`**: Menu Native Mods (Core & Multiplayer Optimizations, Vehicle Framework `0.2.2`, Terra G240)
- **`F7` / `G` / `L`**: CAEG Smooth Grading (Smooth on/off, Snap to Grade, Anchor)
