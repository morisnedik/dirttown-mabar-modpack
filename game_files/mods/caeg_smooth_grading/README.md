# CAEG Smooth Grading 1.2
by Control Alt Elite Gamers

## New in 1.2
- **Snap to Grade (G)**
- **Anchors (L)**
- Anchor and check icons next to the stick panel
- The grade lines now update on their own

Picture guides are in the `guide` folder.

## What it does
In Dirt Town, grade sticks are joined by straight lines. Every stick makes a sharp bend in your road, like a V.

Smooth Grading turns those straight lines into one smooth curve. Your road rises and dips gently instead of bending sharply at every stick.

The grade lines on the ground and your dozer's grade hold both follow the new curve, so what you see is what you dig.

## How to use it
1. Place three or more road grade sticks at different heights.
2. Turn on the grade lines. The smooth curve is already on.
3. That's it. Grade as normal.

## The 3 keys
Use these while standing next to a grade stick.

**F7 - Smoothing on / off**
Switch between the smooth curve and the game's normal straight lines. Handy for comparing.

**G - Snap to Grade**
Walk up to a stick and press F to open its panel. Then press G.
The stick's height moves to match the ground, and the curve line turns green.
A teal anchor icon appears next to the panel. This stick is now locked to that height, and the road flows smoothly through it.

**L - Anchor**
Use this at a starting point, or anywhere you don't want the road to curve.
A gold anchor icon appears next to the panel. This stick is now locked, and the road stays flat at that spot.
Press L again to remove the anchor.

## Teal or gold?
Both lock the stick's height. The difference is what the road does at that stick:
- **Teal (G):** the road keeps its slope through the stick. Use it anywhere, even halfway up a hill.
- **Gold (L):** the road flattens out at the stick. Use it where your road starts, or where it meets a flat area.

Whichever key you press last wins. G makes it teal, L makes it gold.

## What the colors mean
The grade lines on the ground:
- **Red:** too high, dig here
- **Green:** on grade, done
- **Blue:** too low, fill here

The icons next to the stick panel:
- **Gold anchor:** locked, road flat here (L)
- **Teal anchor:** locked, road flows through (G)
- **Green check:** this stick is on grade

## Good to know
- The first and last sticks of a road are always locked. You don't need to anchor them.
- Want a longer, gentler bend? Add an extra stick in between and raise or lower it.
- Snap to Grade uses the game's Up and Down arrow keys. If you changed those keys in the game's settings, Snap to Grade won't work.
- Nothing is saved into your game file. Remove the mod and everything goes back to normal.

## Multiplayer
The mod won't stop you joining anyone's game. For crews, everyone should install it so you all see the same curve.

## Requirements
- Dirt Town 0.2.0
- Dirt Town Mod Loader 2.4.0 or newer (3.0.0 recommended)

## Installing
1. Close Dirt Town.
2. In Steam, right-click Dirt Town, then Manage, then Browse local files.
3. Copy the `caeg_smooth_grading` folder into the `mods` folder.
4. Start the game.

## Settings (for advanced users)
In `mod_configs\caeg_smooth_grading.ini`, which you can open in Notepad:
- `smoothing` = on / off
- `strength` = 5 to 100. How long the bends are. 100 = smoothest (default).
- `level_ends` = on / off. off = the road leaves the first stick straight instead of flat.
- `snap anchors` = on / off. off = G doesn't add the teal anchor.
- You can change any key there too.

## Credits
- Control Alt Elite Gamers: design and code.
- Dear ImGui (MIT), through the Dirt Town Mod Loader SDK (MIT), for the icons.
- Built with Ai assistance.
