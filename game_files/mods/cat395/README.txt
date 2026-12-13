CAT 395 native first registration test. Four fixed-bucket variants. Slew limited to +/-175 degrees. Meshes further reduced to fit combined tools; visual detail and alignment require game testing. No old DLL needed. Original model: Roughneck Modding Crew. 335F reference audio/configuration: gabri.

V7: original meshes rebuilt with vertex clustering, no random face deletion. V6 physics unchanged. Visual test required.

V10: experimental driven four-bar rocker and visual link rig; pin locations estimated from mesh.

V11: clear remaining center base mesh faces; explicitly bind frame to base. Collision dimensions and V10 linkage unchanged.

V12: shortened bucket rod rear visual geometry only; pin eye, rig, linkage and physics unchanged. In-game testing required.

V13: reparent both boom rod visuals to house (same parent as barrels), preserving rest position and separate moving boom pin markers. Shorten rear boom rod geometry to 2.85m and Mass bucket rods to 1.55m. No physics or linkage changes. In-game validation required.

V14: align boom rod mesh lateral center to barrel mouth center, both sides on all variants. No rig or physics changes. In-game validation required.

V15: shortened boom cylinder rod rear section to stop bottom protrusion when boom is raised.

V16 experimental: shorten boom shaft axial mesh to 1.35m with pin geometry unchanged, and match native rig barrel_length_m to measured 2.30m barrel end. Preserve all body/joint/ram settings and V14 lateral alignment. In-game validation required.

V17: shortened stick shaft axially to 1.65 m, retained pin geometry, updated stick barrel length. Other cylinder meshes and physics unchanged. Experimental visual fix.

V18: Removed both hammer variants and their files; all four V17 bucket variants and shared audio are unchanged.

V19: remove explicit slew limits (native default behavior requires testing); restore V7 base triangle geometry, retaining V18 bucket and linkage settings. Earlier center geometry may reappear.
