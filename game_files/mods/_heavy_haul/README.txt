HEAVY HAUL - Long-hood tractor, lowboy, flatbed pipe, end-dump and water tanker trailers for Dirt Town (staging 0.1.0 9b728dc85f75)

Our own models, made for this game from scratch in its flat-colour style. No other game's or mod's assets, no real brand names.

NEW IN 2.0
  - Made for the Dirt Town Mod Loader 2.0: the ramps, the end dump and the load straps run in this mod's own
    heavy_haul.dll. The zip no longer carries version.dll: install the loader once, on its own.
  - Every key can be changed in mod_configs\heavy_haul.ini (next to dirttown.exe; the loader writes it the first
    time the game starts with this mod). The tanker's fill and spray keys are in mod_configs\water_tanks.ini.

IN 1.2
  - Trailer wheels: the polished faces now show on the outside of every dual pair, on both sides of all four
    trailers (the game turns one side's trailer wheels round; each dual pair now looks right either way).
  - Exhaust smoke moved to its own mod, Diesel Smoke.
  - F10 spawner: machines and trailers from mods are listed first; the game's own are folded away under a
    bar at the bottom of each tab (click it to show them).
  - Trailer controls on paper cards: the hoist panel, tailgate, ramps, load straps and the water tanker show
    their state and keys on cards in the same style as the spawner; short notes confirm each change. The ramps
    note no longer stays on screen.

WHAT YOU GET
  Long-hood tractor (tractor_haul)
    Long-hood day cab in the classic conventional style: 127 in from the bumper to the back of the cab,
    set-forward front axle, tall chrome grille, sweeping fenders, outside air cleaners, twin 8 in straight stacks,
    stainless drum visor with cab lights, polished tanks and wheels, tandem drive on duals, chrome quarter fenders.
    Red with chrome (change [body] color in machines/tractor_haul.toml).
    No maker's name or emblem on it. 9 t, 4x4 drive on the physics wheels, 7 gears with a low range for loading,
    fifth wheel. Drawn tandem rear wheels turn and bounce with the physics rear wheel.
    Full cab interior (C for the cab view): burl gauge panel with tachometer, speedometer and six small gauges,
    switch panel, radio, air brake knobs, overhead console with a CB, sun visors, air-ride seats, tall shifter,
    pedals, door panels. The steering wheel turns with the front wheels and the rev and speed needles move
   . Mild all-terrain tyres on the polished wheels.
    Behind the cab: tread-plate catwalk, coiled red / blue air lines and the electric line on a pogo stick with
    their gladhands parked, air tanks, and a detailed sliding fifth wheel (slider rails, pedestal brackets,
    trunnions, ramped top plate with its throat and lock jaws, release handle) with ramps up from the frame end.
    The three trailers run the same polished wheels on highway tyres.
    It is a variant of the game's tractor class, the only class the game lets tow trailers. No front loader or
    plough on it (implements are switched off).
    Sound: it uses the game's hauler diesel (the big recorded straight six) with its turbo whistle and
    intake about twice as loud and a slightly quicker spool, and a little more overall volume; the real hauler keeps
    its own sound.
    Exhaust smoke from the twin stacks: install the Diesel Smoke mod (its own download). It smokes every diesel
    machine in the game, this tractor's two stacks included, and tunes on F11.
  Lowboy trailer (lowboy)
    Gooseneck low-loader. Well deck 0.75 m high, 8.45 m long, 2.54 m wide (wood planks); rear deck 1.10 m over
    the two axles; steel ramps at the back that fold up (PgUp) and down (PgDn); landing legs that come down when you
    unhitch. 7.5 t.
    Carries the dozer, the excavator (its tracks overhang the deck, like a real oversize load), the loaders and the
    roller. A culvert pipe does fit, but it bridges from the rear deck to the gooseneck above the well: use the
    flatbed for pipe.
  Flatbed pipe trailer (flatbed)
    48 ft steel flatbed, the trailer pipe really goes out on: red I-beam frame, wood deck 1.62 m high, rub rails with
    stake pockets, strap winches down both sides, headache rack, tandem on the polished wheels, landing legs.
    Three pairs of pipe saddles (rubber-padded chocks) cradle a culvert pipe along the centre so it cannot roll.
    Strap the pipe down with L (below). 5.6 t.
  End-dump trailer (enddump)
    11.7 m steel tub (about 38 m3) on a tandem, tipped to 42 deg by a front telescopic hoist (in a pocket at the foot
    of the front wall, so it clears the tub all the way up). Outside control panel by the front left landing leg.
    Tailgate with a manual lock and spreader chains (15 / 25 / 35 / 50 deg, or off). Heavy, low-built frame (ballast
    in the rails) and a fifth wheel that holds it level with the tractor, so it stays upright with a full tub
    raised all the way. It is the game's tipping trailer with its own spec and model.
  Water tanker (tanker)
    34 m3 round tank on a tandem, catwalk and ladder on top, rear spray bar. Works like the hook truck's water tank:
    fill it from a pond or the creek, spray it out behind to wet the ground.

INSTALL
  1. Install the Dirt Town Mod Loader 2.0 first (its own download): version.dll next to dirttown.exe.
     This zip has no version.dll in it; the one loader runs all of the mods.
  2. In Steam, right-click Dirt Town > Manage > Browse local files (the folder with dirttown.exe).
  3. Open the zip and drag the mods folder in it into that folder.
  4. Start the game, load a site, press F10.
  Uninstall: delete mods\heavy_haul.

HOW TO USE
  F10 spawner (or the editor): spawn the tractor and a trailer (Machines and Trailers tabs, at the top under
  "From mods"; "Bring to me" puts them next to you). Back the tractor's fifth wheel under the trailer's
  kingpin and hitch with T, as with any tractor trailer.
  Walk up to a trailer's control and a card at the bottom of the screen shows its state and keys (E / R on foot).
  Lowboy: at the back of the trailer, E folds the ramps up or lays them down. From the cab (towing it or parked
  beside it) PgUp / PgDn do the same. Ramps up, they are out of the way of the ground (their collision moves onto
  the deck). Drive machines up the ramps in low range, slowly.
  End-dump, in the cab: Up raises the bed, Down lowers it (O / I too); Y locks / unlocks the tailgate. The machine
  panel at the bottom left shows a BED and a GATE row with those keys.
  End-dump, on foot: at the control panel by the front left landing leg hold E to raise, R to lower (the trailer
  must be hitched: the tractor's hydraulics drive the hoist, and the parked tractor's engine runs the pump while
  you hold the button, like an idling truck on PTO). At the tailgate E locks / unlocks it and R sets the
  chains: they stop the tailgate at 15, 25, 35 or 50 deg for spreading, or off to let it swing wide open.
  The tailgate starts locked: unlock it before you tip, or the load stays in. It can only be locked when closed.
  Load straps (lowboy and flatbed): park, get out and walk up beside the deck. The card says how many loads are
  loose on the deck, "L  Strap it down". Press L: everything resting on the deck (a machine, a pipe, pallets) is strapped down and locked to the
  trailer: it goes where the trailer goes, over bumps, on slopes and through turns, and cannot slide or fall off.
  Yellow straps show it: over-the-top straps on low or long loads (pipe), four corner chains on tall ones
  (machines). Press L again to take the straps off before you unload. Load the trailer first, then strap.
  Water tanker: from the tractor, Alt+I fills it while the spray bar is within 2.5 m of water (about 1 m3 a second,
  stops when full); Alt+O sprays it out. The "Water tanker" card at the top left shows the load and
  whether it is filling or spraying.
  Keys: all of the keys above are in mod_configs\heavy_haul.ini (Notepad, save, no restart needed); the tanker's
  Alt+I / Alt+O are in mod_configs\water_tanks.ini.

NEEDS
  The staging branch of Dirt Town (0.1.0 9b728dc85f75) and the Dirt Town Mod Loader 2.0 or newer (version.dll
  next to dirttown.exe, its own download). It appends
  machines/lowboy.toml, flatbed.toml, enddump.toml and tanker.toml to the tractor's trailer list and builds
  machines named lowboy / flatbed / enddump / tanker (or <name>_N) with them; anything else stays a stock trailer.
  The loader makes the trailer classes these are built on spawnable on every map (this build does not ship
  the tipping trailer or the bale trailer), so nothing in the game's files is changed.

FILES
  machines/tractor_haul.toml/.mesh/.walk.toml   the tractor (overlay of machines/tractor.toml)
  machines/lowboy.toml/.mesh/.walk.toml         the lowboy (name = "bale_trailer")
  machines/flatbed.toml/.mesh/.walk.toml        the flatbed pipe trailer (name = "bale_trailer")
  machines/enddump.toml/.mesh/.walk.toml        the end-dump (name = "trailer", the tipping trailer)
  machines/tanker.toml/.mesh/.walk.toml         the water tanker (name = "bale_trailer")
  ui/machines/*.jpg                             menu pictures
  heavy_haul.dll                                the ramps, the end dump's hoist, tailgate and chains, the straps
  mod.toml                                      what the loader reads: the machines, the keys (mod_configs)

SHOUT-OUTS
  Thanks to EpiclyZiggy on Nexus Mods: the water tanker's filling is built on the water tank filling code
  from their Hooklift Working Water Tank mod (https://www.nexusmods.com/dirttown/mods/65), modified for the trailer.

KNOWN LIMITS
  - Ramps down: watch the back of the lowboy over sharp humps and ditch edges (fold them up to drive).
  - Trailers spawned from the spawner are yours: when you reload a save they can go back to your depot (the forward
    station), like the game's own bought machines (a trailer left hitched to the tractor stayed put in testing).
  - Tip the end-dump on level ground; the stock tipping trailer does not hitch to this tractor (its eye is too low).
  - The tanker's water, the ramps' state and the tailgate's lock and chains are not saved with the site (a trailer
    you spawn again starts with ramps down, tailgate locked, chains off).
  - Straps are not saved with the site: after reloading, walk up and press L again. They also come off by
    themselves if the load is taken off the deck another way (picked up, removed, or turned into scenery).
  - Only things resting on the deck get strapped; someone standing on the deck is never strapped.
  - The tractor's rear axle physics is one wheel per side at the tandem's centre.
