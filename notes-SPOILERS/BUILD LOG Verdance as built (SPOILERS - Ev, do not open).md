# BUILD LOG: Verdance as built (SPOILERS - Ev, do not open)

Built from Art Return 8. Shipped in Build 7. Request (from the Service, not from a world): "A ruling is required under Article 9: are the inhabitants persons?"

## Files
- `game/story_verdance.gd` (nodes `vd_`/`evd_`, state `vd_`, codex `vd_`), `tools/maps_verdance.py`, `tools/spec_verdance.json`, `tools/audio_verdance.py`, `tools/patch_verdance.py` (engine hooks).
- Engine: ground chars J jungle_floor, M mud, O moss_carpet (unused), H shallow_stream (walkable, shimmer), C camp_decking, Q glow_moss (unused). `!end:<world>` now also counts `worlds`. Hint map `verdance -> evd_quill`. Ship nodes branch on `loc==verdance` (`vd_qs`, `vd_comms`, `vd_starmap`, `vd_hatch`, `vd_helm`).
- Star map: VERDANCE appears only when `worlds>=2` (keeps the list to six rows and makes it arrive as a late request).
- Mini-game: `lumen` (translation engine, puzzle set `L_PUZZLES`, three clips, over scene the_garden). Skippable ("You read them").
- Audio: `fern` (camp), `wild` (forest; the long-short-long pulse is in the music). No new voices.
- Art notes: `glow_bloom_b` came back as a building and is unused. Lumen walking figures are drawn larger than true scale so they can be seen.

## Maps
- `fern` (60x46): landing pad south; walkways; comms hut north (Ansah), lab NW (Okafor), quarters NE (Lindholm), mess SW (Bao), store SE; stream and the Surveyor's blue tent in the far south-west (Thane); path east to `wild`.
- `wild` (64x50): path in from the west (Bright waits on it); ringed garden with the hide south of it; platform tree NW (canopy room: telescope, Lindholm's field notes); nest; the great tree with the heap of stones (east); stream; root arch NE; Grey near the garden, an adult with infant, two others.
- Rooms: `comms`, `lab`, `quarters`, `mess`, `vtent`, `hide`, `canopy`.

## Canon
- Open Worlds Convention, Article 9 (Coalition and Meridian both signed; Earth helped write it): where inhabitants are not persons, a world's resources are open; the finding is an accredited ambassador's, binding, final when sealed. Annex C: a director's finding of "serious unresolved indication", which with an ambassador gives a ten-year stay that cannot be appealed. Eleven earlier Article 9 findings, all "not persons", none revisited.
- Camp Fern: four staff, six years, about forty Lumen in the troop, thirty-one light patterns. Bao has fed them four years. Lindholm ran thirty-one torch sessions with "Bright", rewarded with blue tape, and named subject 008 "Grey".
- The Lumen: a sign for Bao used in Bao's absence; a sign for "not here"; a sign for one of their own, used of the living two years ago and since only at the stones followed by "not here". River stones carried two kilometres, one a season. A ringed garden replanted after every storm: nine rings.
- The arch in the roots is Tender glass; its spiral has nine turns, like the garden. Open question, deliberately: did the Tenders teach the Lumen to garden, or copy them? Quill: it does not change what the Lumen are.
- Thane (Varr surveyor, not a factor) is honest and would rather lose on good evidence; the harvest is glow-sap from the great trees, plot seven first. He refers to Vesh's report if `gala_done`.

## State
- Clean evidence, `vd_ev` counts it (max 6): `vd_e_garden` (hide), `vd_e_lesson` (stayed in the hide), `vd_e_vigil` (waited at the stones; impossible if the stone was taken), `vd_e_lang` (recordings), `vd_e_carry` (stone dated: either taken, `vd_stone`, or scanned in place at the player's request), `vd_e_gift` (Grey's seed; needs `vd_tl>=3`).
- Tainted grounds: `vd_t_lind` (cleared by `vd_lind_clean` if the player faces Lindholm with it), `vd_t_bao`.
- `vd_tl` troop trust (max 4): stay in the hide; sit down for Bright; keep still for the infant; lay a flower at the stones. `vd_lured` (used fruit). `vd_ansah` (asked what would count; told her about Lindholm; showed her the language result) and `vd_stay_ok` (needs `vd_ansah>=2`).
- `verdance` = `recognised` (solid if the stated ground is clean and `vd_ev>=3`; otherwise `vd_shaky`: stands but under appeal) | `stay` (only with `vd_stay_ok`; otherwise Thane forces yes or no) | `cleared`.
- `vd_arch`, `vd_cairn`, `vd_fruit`, `vd_hide_done`, `vd_bright`, `vd_infant`.

## Tests
`verdance` (gating check, 7 routes, save/load), `move5` (all doors, the east exit, ship), `tour7` (screenshots); all earlier suites pass. Packaged Build 7 ran 25 s with no script errors. Audio unheard; nothing tested on a real Steam Deck.

## Open threads
- Keepsake: the glow seed (`k_glowseed`, and seed/plant icons, are in brief 11; the ship's garden room could grow it).
- `vd_shaky`: the appeal should be heard in a later chapter (five years is too long; treat as "when the Assembly sits").
- Mentee Sefa (brief 11) was meant to be along for this world; not present in this build.
