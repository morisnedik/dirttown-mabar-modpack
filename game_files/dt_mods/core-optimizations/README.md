# Dirt Town Core Optimizations

GPU, pipeline cache, CPU simulation, and tow-chain optimizations. Includes exact graphics and compute pipeline caching, D3D12 background compute compilation and pre-warm, and background graphics compilation on native Windows. The integrated solver accelerates tow-chain physics on AVX2 and FMA CPUs.

Universal build supporting Steam Public `27184849`, Staging `27314317`, `27290801`, `27267753`, Legacy `27140130` in one download; requires Dirt Town Native Mod Loader / Runtime Only `0.6.10-rc7`.

## Installation (Manual Drag-and-Drop or Mod Loader)

**Manual install:**
1. Close the game. In Steam, use **Manage -> Browse local files** to open the Dirt Town game folder.
2. From **Runtime Only**, copy `runtime/version.dll` beside `dirttown.exe` once.
3. Extract this ZIP and copy its `mods` folder into the game folder, merging with any existing `mods` folder so the plugin is at `mods/core-optimizations/`.
4. Launch Dirt Town. The **MODS** menu (`F6`) is built into **Runtime Only (`version.dll`)** — no separate `In-game Mod Control` install is required (auto-shifts to `F8` when chainloading another loader; labeled `UNIVERSAL MODS` on Staging). Use **MODS / F6** and **Apply** to toggle installed mods on restart.

**Or via Dirt Town Native Mod Loader:** click **Import Mod ZIP...** and select this ZIP directly.

On Steam Proton set the launch option `WINEDLLOVERRIDES="version=n,b" %command%`.
To remove this mod, close the game and remove `mods/core-optimizations/` from the game folder.

**Mutually exclusive with tow-optimization.**
Install only one of these mods at a time. When switching, remove the old mod folder before launching.

[Source, build instructions and credits](https://github.com/RaresKeY/dirt-town-mods/tree/e68b6e538b2affdd85550c9ad7878608af2773cd/mods/core-optimizations)
