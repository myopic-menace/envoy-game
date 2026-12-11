# BUILD LOG: Tessera (epilogue) and the second ambassador as built (SPOILERS - Ev, do not open)

Build 12 = version 1.0. Art batch 12. This is the finished game.

## The second ambassador
- `ev_f` portrait and figure are in; the candidate file screen now offers L1/R1 (or left/right on the Name row) to switch ambassador. Saved in `look["avatar"]`.
- Scene twins installed: for her `family_table_f`, `the_cook_off_f`, `outpost_founded_f`, `assembly_in_session_f`, `the_vote_f`; for him `recognised_m`, `two_envoys_m`, `first_sight_m`, `the_relic_m`, `assembly_in_session_m`, `the_vote_m`. `_scene()` picks `<name>_f` or `<name>_m` when it exists. With both sets present, every painting that shows the ambassador now shows the right one; the cropped `assembly_in_session` / `the_vote` are no longer reached.
- The relic line in the vault was put back to the player's own hand on the glass, since the painting now matches either ambassador.
- Text: searches for sir / ma'am / son / lad / mister and for he/she/his/her beside `{name}` found nothing addressed to or about the player. Not read line by line.
- The field suit sheet is shared (helmeted).

## Tessera (`story_tessera.gd`, `maps_tessera.py`; loc `tessera`; prefixes `tz_` / `etz_`)
- Star map: "TESSERA. (Nobody has asked.)" once `earth_done`. Does not count towards `worlds`. Sefa Tuilagi comes along: the second half of his mentoring. If the Service was closed (`earth==withdraw`) he came anyway.
- Arrival notes `varr_know` (a Meridian claim stake on the landing terrace) or `protocol==yes` (Thessaly was told, and did not land).
- Maps: `tessera` (the terrace city: the long hall, three houses, seed store, the great garden with its sawn centre, the laid table, the Keeper's seat, the stair by the water), `thouse`, `tschool`, `thall`, `theart` (under the garden; opens after the Keeper's story).
- **The table**: ten places laid; a minder brings two more chairs. Sefa reacts in his own style from the Recall (`sefa` = listen: sits; fix: starts repairing a stopped minder; book: writes "uninhabited"). The player lets him (`tz_sefa=led`) or holds him back (`held`). Sets `tz_table`.
- **The Keeper** (the one tall minder; who key `tkeeper`, figure `t_keeper`). Its story, asked for in order: the Tenders found the Tesserans hungry and quarrelling and loved them at once; did everything for nine generations; were asked to go and said "soon, when you are ready"; so the Tesserans laid the table themselves, badly, did not sit, and left in the Tenders' own ships. Nobody knows where: "that was the point of going." The Tenders, ashamed, withdrew from every world and left a stone at each (the relic is one; Quill says so if `ea_truth`). The Keeper has laid the table every evening for forty thousand years, in case, and because nobody has asked it to stop. `tz_went`, `tz_told`, `tz_heart_open`; codex `tz_r_went`.
- The garden's centre was the Keeper's "ear"; Wynn sawed it out (Lot 9). `tz_canmend` if the player still carries any fragment (not if they were set into the relic, `ea_set`).
- **The decision**, at the cradle: "What should I do?"
  - `tz_out=wait`: give it the fragment; it can hear again and goes on waiting. (Needs `tz_canmend`.)
  - `rest`: "Stop. They are not coming back." "Is that a request?" It knows what is done with a request.
  - `stay`: send people to live there. "Your children will never carry water." The warning ignored.
  - `left`: came to look; nobody asked us to stay.
  - Or hand it to Sefa (`tz_who=sefa`): listen -> he asks the Keeper what it wants ("I should like, once, for somebody to sit"; they sit; it decides the rest itself: `asked`); fix -> he rebuilds the ear unasked (`wait`, `tz_sefa_fix`; "that is how it began, you know. Tell him. Gently."); book -> regulation nine, withdraw (`left`), and he notices it is the same rule as the stone.
- Endings: "The Right Dark", "A Request", "The Table Is Laid", "As We Were Not Asked", "What Do You Want?". Cards: the outcome; Sefa's one-page report ("When they ask you to go, go. When nobody asks: ask."); Noor on 'guest' and 'stranger' if `ns1`; Quill at its alcove; the last card over the title painting.
- Deliberately left open: where the Tesserans went, and whether any people met during the year descend from them (Noor's shared words hint at it).

## Engine
- Ground chars: 7 jade_paving, 8 jade_moss, 9 garden_soil, 0 tessera_water, U peak_scree.
- `wren_ladder` sprite at the below-decks spot on the ship.
- Music: `tessera`, `heart`.
- Name clashes handled at conversion: `keeper` -> `t_keeper` (the Earth groundskeeper already uses `keeper`); `terrace_house_a/b/c` -> `tz_house_a/b/c` (Sedge already has `terrace_house_a`).

## Tests
`tessera` (seven routes: all four player choices, Sefa's three, gating, save/load under the garden, every look; plus the second-ambassador check: art present, hero switches, eleven twins found) and `tour12` (screenshots, including her on the candidate screen and at the family table). Full regression of every suite before packaging.

## Never verified by Claude
- Audio: every track and sound was synthesised blind.
- Real hardware: nothing has run on a Steam Deck from these builds. Tests run under a virtual display at 1280x800.
- Difficulty and pacing: mini-games and the Recall vote were tuned against autopilots and by reasoning, never by a person.
- Total playtime is an estimate.

## Possible later work (nothing depends on it)
More side stories; hull paint and name plate; garden seeds as a system; friendship stories; "what if" replays; a post-Tessera return visit.

## Added last: two save slots
- `tools/patch_slots.py`: the title screen shows "Save 1: <name>" or "Save 2: <name>" and L1/R1 switches between them (`user://envoy_save.json`, `user://envoy_save_2.json`). Each save keeps its own name, ambassador and story, so two people can play on one Deck. Test `slots`.
- The chapter-one subtitle on the title screen was replaced by the save line.
