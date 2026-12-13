# Dirt Town Vehicle Framework

Vehicle Framework 2.0 modular runtime with Jolt Dynamic rigid bodies, 64-part hierarchical DAG kinematics, closed-spline track/chain/conveyor loops, procedural/hydraulic animations, multi-shape collisions, chain/winch hooks, built-in 48 kHz stereo 3D engine & spatial SFX synthesizer (with shared wheeled/tracked undercarriage loops), buy/spawn/paint, 16-player co-op sync, exit-crash fix, and vanilla-safe sidecar persistence. Ready for Quartz QH-400 Helicopter, S70 Skid-Steer, STRATA TX240 Trencher, and Sport Buggy.

Universal build supporting Steam Public `27184849`, Staging `27314317`, `27290801`, `27267753`, Legacy `27140130` in one download; requires Dirt Town Native Mod Loader / Runtime Only `0.6.10-rc8`.

## Installation (Manual Drag-and-Drop or Mod Loader)

**Manual install:**
1. Close the game. In Steam, use **Manage -> Browse local files** to open the Dirt Town game folder.
2. From **Runtime Only**, copy `runtime/version.dll` beside `dirttown.exe` once.
3. Extract this ZIP and copy its `mods` folder into the game folder, merging with any existing `mods` folder so the plugin is at `mods/vehicle-framework/`.
4. Launch Dirt Town. The **MODS** menu (`F6`) is built into **Runtime Only (`version.dll`)** — no separate `In-game Mod Control` install is required (auto-shifts to `F8` when chainloading another loader; labeled `UNIVERSAL MODS` on Staging). Use **MODS / F6** and **Apply** to toggle installed mods on restart.

**Or via Dirt Town Native Mod Loader:** click **Import Mod ZIP...** and select this ZIP directly.

On Steam Proton set the launch option `WINEDLLOVERRIDES="version=n,b" %command%`.
To remove this mod, close the game and remove `mods/vehicle-framework/` from the game folder.

[Source, build instructions and credits](https://github.com/RaresKeY/dirt-town-mods/tree/066f01612c899eaadc90cb625f66f6531c0baa5a/mods/vehicle-framework)
