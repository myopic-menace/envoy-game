# BUILD LOG: Halcyon Deep as built (SPOILERS - Ev, do not open)

Built from Art Return 6. Shipped in Build 5. Request: "Something below us is singing. Our children have started singing back."

## Files
- `game/story_halcyon.gd` (nodes `h_`/`eh_`, state `h_`, codex `h_`), `tools/maps_halcyon.py`, `tools/spec_halcyon.json`, `tools/audio_halcyon.py`, `tools/patch_halcyon.py` (engine hooks).
- Engine: ground chars S open_sea (solid, shimmer), D deck_planks, W woven_deck, X deep_water (solid), F sea_floor (soft rim), K kelp_floor (unused); hint map `halcyon -> eh_quill`; ship nodes branch on `loc==halcyon` (`h_qs`, `h_comms`, `h_starmap`, `h_hatch`, `h_helm`); star-map choice in `story_sedge.gd` -> `h_go`.
- Mini-games: `song1`, `song2` (translation with their own puzzle sets `S1_PUZZLES`/`S2_PUZZLES`, three phrases each, drawn over scenes singing_dock / the_choir), `dive` (reskin of the spacewalk: recorders, bell, air). All optional; each has a skip choice.
- Audio: `halcyon`, `deep`, `choir` tracks; voices `voice_a` (Auren), `voice_c` (the Choir). Orlo uses the Varr voice.

## Maps
- `halcyon` (66x52): seven rafts joined by rope bridges. Landing raft (S), home raft (Corrin's home, sail loft), harbour raft (W; office), east raft (houses, Orlo, Varr cutter), council raft (N; dome, Quillon, harps), school raft (NW), Singing Dock raft (NE; ladder hole, Pipit, Sorrel, Noor once called, diving bell locked until `h_bell_key`).
- Rooms: `dome`, `ahome`, `hschool`, `loft`, `hoffice`, `bell` (hatch = way down), and underwater (field suit): `deep` (48x40; anchor stone W, blue-strap mask SE, kelp wall with one gap N), `kelpcath`, `choirhall`.

## Flow
Council (Ovessa) -> listen (Corrin, Tuck, Quillon, children, Orlo) -> Quillon summons Noor (`h_noor`) -> dusk song translated at the dock (`h_tr1`: "We hear the small ones above... Are the small ones above afraid?") -> Ovessa permits the bell (`h_bell_ok`), Tuck gives key (`h_bell_key`) -> below: anchor stone (`h_stone`; optional: seat the fragment, `h_first`, the first song/duet wakes; not offered if the player has no fragment), kelp cathedral, the Choir (`h_tr2`, `h_quiet_offer`, `h_gard` if asked about the gardeners) -> council. The council can be called any time after `h_tr1` (going below is optional).

## Lore set here (keep consistent)
- The Choir was taught to sing by "the gardeners" (the Tenders). They tied the stone, brought the Auren to live above and taught them to sing down. Then: "We have helped too much. We will listen now." They removed the bright piece from the stone and went silent. The Choir kept the place.
- The anchor stone has a thumb-sized hollow that fits a fragment. Halcyon (harps + Singing Dock) is the other half of the instrument.
- The Auren "Fall" = a storm eleven generations ago that took the diving families; the city then forgot it ever went below. Storm-hitch knots on the stone prove it.
- Quill notes the Tender line is close to, but not the same as, the sealed human line.
- Noor stays on Halcyon "a month, maybe two". Orlo is a junior Varr factor who reports to Sael.

## Trust and outcomes
- `h_ta` (adults, max 6): Ovessa on the Fall; telling her it's a greeting; Quillon after the stone; Corrin's harness; Corrin after the Choir; agreeing with Tuck.
- `h_tk` (children, max 4): learn the hum from Pipit; ask Sorrel "what did it ask you"; ask Pipit to speak; tell the Choir "it's theirs to answer".
- `halcyon=duet`: "Sing back" with `h_ta>=3`, or `h_first & h_ta>=2`; or "you decide" with `h_ta>=3` (`h_own`); or asking for the children without the harness/children's trust but `h_ta>=3` (`h_part`).
- `halcyon=bridge`: needs `h_tr2`, `h_ta>=3`, `h_tk>=2`, `h_harness` (Corrin told to finish it).
- `halcyon=silence`, `h_silence=asked`: only if the Choir made its offer. `h_silence=baffles`: bought from Orlo, or any refused proposal (`h_fail`).
- Other carried flags: `h_pipit_speaks`, `h_sorrel_guide`, `h_mask` (the fifteenth mask), `h_asked_quiet` (said yes to the Choir directly), `h_met_orlo`.

## Tests
`halcyon` (7 routes + save/load below), `move3` (all doors, locked bell, bridges, ship), `tour5` (screenshots), plus all earlier suites: all pass. Packaged Build 5 launched for 25 s with no script errors. Audio still unheard; nothing tested on a real Steam Deck.

## Open threads for later
- Return visit: what the city sounds like a year on; the hollow in the stone; whether the second fragment belongs there.
- "The other lights" on the star map still points to the placeholder line.
