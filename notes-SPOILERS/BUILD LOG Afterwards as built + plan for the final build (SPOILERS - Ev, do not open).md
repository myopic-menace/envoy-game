# BUILD LOG: Afterwards (return visits, outposts, small jobs, second ambassador) as built (SPOILERS - Ev, do not open)

Build 11. No new art. Everything here is optional play; none of it gates the story.

## Return visits and outposts (`story_after.gd`, `maps_after.py`)
- Star map: "Return to a world you know." (after one world is done) -> the six large worlds that are finished. `loc` becomes `r_<world>`; map `r_<world>` is a small landing ground with the Wren, two people from that world, and an empty plot. The helm offers "Lift off" (no ending card, no summary).
- Nobody has asked for anything. Each visit shows what the player's outcome did, in one arrival line and one conversation that vary by outcome:
  - **Sedge**: Maren Ostrow (Quill's fourth ambassador), an Ilu citizen.
  - **Oum**: Keeper Sennah, Dab.
  - **Kiln**: Keeper Asha, Luma (absent if `kiln==exodus`, flag `rv_kiln_gone`).
  - **Halcyon**: Matron Ovessa, Pipit.
  - **Gala**: Speaker Tik, Grand Marshal Bolo.
  - **Verdance**: Dr Ansah, Bao.
- **Outposts are asked for, and can be refused.** `opa_<w>` asked; `opy_<w>` they said yes; `op_<w>` built (the kit appears on the plot, with an interior `rin_<w>` and a keeper).
  - Sedge: yes if shared or machine. Oum: yes if own, hood, hood_half or dark ("no lamps"). Kiln: yes only if names ("in Anvil, on the square"). Halcyon: yes unless silence ("tie up alongside"). Gala: yes unless lost or lease ("stall one thousand and one"). Verdance: never an outpost; if recognised, Ansah asks instead to make Camp Fern smaller (`op_verdance` = the camp taken down to one hut).
- **The Verdance appeal**: if `vd_shaky`, Ansah raises it on the return visit and it is upheld at the stones (`vd_upheld`).
- Codex: `rv_r_outposts`.

## Small jobs (every Quill ship menu -> "Messages and small jobs.")
- **Kiran's courier runs** (in space; flags `kc1` `kc2` `kc3`): three flights with the docking game, each with its own short story (seed potatoes for a mining moon; a cello for a relay keeper; a retired Meridian factor as passenger).
- **Noor's survey requests** (in space; `ns1` `ns2` `ns3`): three translations (`translate`, `song2`, `vault` puzzle sets) with lore crumbs: 'guest' and 'stranger' are one word in four of six languages, as are 'leave' and 'flow'; the Halcyon song has a written nine-beat rest where somebody is meant to come in; 'WE DO NOT COME' is nearer 'WE WILL NOT COME, UNLESS', and the stone is worn at 'unless'.
- **Maris calls in the favour** (if `marker_owed`): attend a sale of disputed forest sap and be seen not to object. `mf` = kept | refused | objected.
- **Music player**: tracks unlock with the places visited.

## The second ambassador (engine only; art comes in round 12)
- `look["avatar"]` 0 = him (`ev`), 1 = her (`ev_f`). The choice appears on the candidate file screen (L1/R1, or left/right on the Name row) only when `hd/figs/ev_f.png` and `hd/face/ev_f.jpg` exist; otherwise the game behaves exactly as before.
- Scene paintings: `_scene(n)` uses `n_f.jpg` for her or `n_m.jpg` for him when that file exists, else `n.jpg`. Installed now: `assembly_in_session_f`, `the_vote_f` (the uncropped paintings, which show a woman on the floor). The plain files stay cropped.
- Existing paintings that show a woman: recognised, two_envoys, first_sight, the_relic, assembly_in_session, the_vote (plus bystanders in homecoming, envoys_fleet). Existing paintings that show a man: family_table, the_cook_off, outpost_founded. Brief 12 asks for the missing twin of each.
- Text: a search of every story file for sir / ma'am / madam / young man / son / lad / mister found nothing addressed to the player. Third-person "he"/"she" said about the player by other characters has not been checked line by line; do that when the art arrives.

## Art brief 12 (sent to Ev; generator `tools/make_brief12.py`)
- Part 1: `ev_f` portrait and figure sheet from his wife's photo (Phase A, they approve it); scene twins `family_table_f`, `the_cook_off_f`, `outpost_founded_f`, and `recognised_m`, `two_envoys_m`, `first_sight_m`, `the_relic_m`, `assembly_in_session_m`, `the_vote_m`.
- Part 2: **Tessera**, the last world: terraces of pale jade stone and dark spiral glass, ringed gardens, perfectly kept, nobody there. The minders (tending machines; one tall Keeper with a cracked lens). Sefa in field kit. Sprites, grounds, four rooms (`kept_house`, `school_room`, `minders_hall`, `heart_chamber`), seven scenes, and `wren_ladder` for the ship's below-decks hatch.

## Plan for the final build (when Return 12 arrives)
- Convert art; `ev_f` switches the second ambassador on.
- **Tessera**: an epilogue chapter after the Recall, and the second half of Sefa's mentoring (he comes along; the player advises and he acts, echoing `sefa` = listen | fix | book). What the Tenders did there, in the Keeper's words; what the minders are still doing and for whom; what to do with the fragment(s) (`frag_lot`, `frag_quiet`, own, `ea_set`) and with the garden's cut heart (Wynn cut it out; Lot 9). Hooks already in saves: `tessera`, `chart_tessera`, `ea_lvl`, `relic`, `varr_know` (Varr survey ships may get there first), `protocol`/`thessaly`, `mr_wynn`, Noor's "unless".
- Put `wren_ladder` on the ship map at the below-decks spot.

## Tests added
`after` (every world: a yes route through to a built outpost and its interior, a no route, the appeal, Kiln exodus, all nine small jobs, hero fallback) and `tour11` (screenshots, including the candidate file screen with stand-in art, since removed). Full regression before packaging.

## Not verified
Audio unheard; nothing run on a real Steam Deck; the second ambassador has only been seen with stand-in art.
