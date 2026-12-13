# Dirt Town Multiplayer Optimizations & 16-Player Co-op

Reworked multiplayer networking pipeline and 16-player co-op expansion. Includes stock-safe 16-bit P2P link sync (0xF1), 16-slot bed deposit sequence sync (0xF2), terrain backpressure, pooled compression, adaptive ghost updates, higher send limits, cached connection info, and tow-chain ownership handoff. Requires Core Optimizations, which includes the optional tow-chain solver.

Universal build supporting Steam Public `27184849`, Staging `27314317`, `27290801`, `27267753`, Legacy `27140130` in one download; requires Dirt Town Native Mod Loader / Runtime Only `0.6.10-rc8`.

## Installation (Manual Drag-and-Drop or Mod Loader)

**Manual install:**
1. Close the game. In Steam, use **Manage -> Browse local files** to open the Dirt Town game folder.
2. From **Runtime Only**, copy `runtime/version.dll` beside `dirttown.exe` once.
3. Extract this ZIP and copy its `mods` folder into the game folder, merging with any existing `mods` folder so the plugin is at `mods/multiplayer-optimizations/`.
4. Launch Dirt Town. The **MODS** menu (`F6`) is built into **Runtime Only (`version.dll`)** — no separate `In-game Mod Control` install is required (auto-shifts to `F8` when chainloading another loader; labeled `UNIVERSAL MODS` on Staging). Use **MODS / F6** and **Apply** to toggle installed mods on restart.

**Or via Dirt Town Native Mod Loader:** click **Import Mod ZIP...** and select this ZIP directly.

On Steam Proton set the launch option `WINEDLLOVERRIDES="version=n,b" %command%`.
To remove this mod, close the game and remove `mods/multiplayer-optimizations/` from the game folder.

Required plugins: `core-optimizations`.

[Source, build instructions and credits](https://github.com/RaresKeY/dirt-town-mods/tree/066f01612c899eaadc90cb625f66f6531c0baa5a/mods/multiplayer-optimizations)
