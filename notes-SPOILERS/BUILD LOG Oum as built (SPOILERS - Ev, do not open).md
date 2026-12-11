# Oum / Lowtide: as built (Nov 24, 2026). SPOILERS: Claude's continuity notes

Status: **Oum is complete and tested.** Build 3 = Chapter One + Sedge + Oum (either order from the star map). Art return 4 (zip named "4_5") contained brief 4 only. Next needed: brief 5 (Kiln), then 6 onward.

## What exists
- Map `lowtide` (64x52) + rooms `keeper, school, weaver, dabhome, keshtent, saltshed, oldshore`. Music `lowtide` (new), Old Shore uses `source`. Voice `voice_o` (Oumi).
- Story file `story_oum.gd`: the original glimpse story kept almost word for word (seven outcomes: hood = Woven Light, own = Their Own Hands, dark, gift, hood_half = Loose Knots, wrong, kesh = The Meridian's Season) and expanded with Orrel, Mim, Dab's parent, interiors, and the Old Shore.
- The cloth test needs a night: sleep in the Wren's bunk (`e_bunk` -> `u_bunk`) after placing the cloth. Sleeping also drops the tide and opens the Old Shore door.
- Greeting changed for a helmetless player: close left eye, right eye, and Quill dims its lens for the third.
- All Oum state keys start `u_`, node ids `u_`/`eu_`, codex ids `u_` (Sedge uses bare names like `tk`, `ev`; keep future worlds prefixed too). One stray node `eu_stud` lives in story.gd after the merges.
- Engine: `!end:<world>` now generic via `Story.world_ending(world, S)` and sets `<world>_done`; Y/Hint opens that world's Quill conversation (`e_quill_sedge`, `eu_quill`); ground chars f,e,c,y,q; `prep_world.py` spec supports renamed outputs (`"oum_fish_rack":["w",4.2,"fish_rack"]`) and `_figs` target heights.
- Player name: `{name}` token everywhere (see Design Decisions).

## State carried forward
`oum` = hood | own | dark | gift | hood_half | wrong | kesh; `u_wrong` = salt | song | sick
`frag_oum` = the second spiral fragment is aboard (`u_frag_took` = taken unasked, `u_frag_given` = Sennah gave it after a hood/own ending when the player had left it; `u_frag_left` and not given = still on Oum)
`u_shore` (read the Old Shore), `u_told_shore` (told Sennah the song is the manual), `u_mim` = self | carried | wait, `u_promised`, `u_told_cores`, `u_parent`, `u_met_dab` (stowaway gag)
Kesh: "I have a stall on a station two jumps from here" (brief 10). If `met_sael`, Kesh says their reports go to the same desk and it now knows the player's name.
If `maren==home`, Maren stays aboard ("I'll stay with the kettle").

## Canon fixed while building
- The glowmoss is a Tender gift. The Old Shore chamber is its manual: moss with closed eyes under stars, a loom, singing figures, and four lines of marks in the rhythm of the dusk song (long, long, short, long = also Ishe's weave pattern). "They left the instructions as a lullaby and a weaving pattern, because those outlast everything else."
- Contrast for later: on Sedge the Tenders left a machine that needs nobody; on Oum a plant that needs a village.
- A second fragment sat in the dais: "a different piece of the same curve" (first proof there are several; finale spine).
- Tavi learned the Coalition's name from a trader; school exists because a trader once cheated illiterate salt-sellers.
- The lamps have burned 41 nights; ledger note in Kesh's tent the same night: "Water filters: not yet. Soon."

## Art notes
- `salt_rock_b` came back as a little glass house, `salt_pans` as a pan-roofed building, `boat_upturned` as a boat-roofed shelter: used as such or left out. `pool_shaded` is bright, so it is shown only after the night's rest. Scene `far_pool` shows a village, used for the "dark"/"kesh" endings rather than the scan.
- `fish_rack` clashed with Sedge's sprite name: saved as `oum_fish_rack`. Future briefs: prefix every file name with the world.

## Tests
`ENVOY_TEST=oum`: eight routes (all seven outcomes, both world orders, save/load mid-way); `move2` now walks Lowtide's doors too; `tour3` screenshots; `validate` 777 nodes / 62 codex. All pass.
