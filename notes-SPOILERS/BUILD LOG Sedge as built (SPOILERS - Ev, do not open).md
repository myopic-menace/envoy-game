# Sedge: as built (Nov 24, 2026). SPOILERS: Claude's continuity notes

Status: **Sedge is complete and tested.** Build 2 = Chapter One + Sedge. Art return 3 (zip named "3_4") contained brief 3 only; Oum (brief 4) not yet received.

## What exists
- Maps: `lume` (68x50, boardwalk city on water), `hathe` (60x50, two terraces + stair), `source` (44x48); rooms `tide, maren_home, boatshop, nursery, barge, measures, archive, weir, elder, chamber`.
- Travel: star map (when `loc==space`) -> Sedge; hatch -> Lume; ferry NPC Lume <-> Hathe; Kiran's courier **Kestrel** (prop appears when `kiran_here`) -> Source, optional `land` mini-game (pilot reskin); courier back.
- Music: `lume`, `hathe`, `source` (synth, tools/audio_sedge.py). Voices: `voice_i` (Ilu), `voice_k` (Korr), `voice_v` (Varr).
- Y/Hint on Sedge opens a Quill conversation (hint, opinion by stage, Maren, proverbs) instead of a bare hint.
- New engine features: ground types r,b,u,a,t,o,v,h,k,s with soft edges; map `base` ground; entity kind `prop` (conditional solid sprite); `!mini:kind>node`; `!end:sedge` (generic end cards + summary via end_info head/title/scene); summary now continues play aboard the ship.
- New cast added beyond the outline: Nolo (nursery keeper), Elder Hesk (Accord signer), Korr clerk, ferry singer, market sellers.

## State carried to later worlds
`sedge` = dry | flood | machine | shared | meridian (+`collapse` if the truth was told without trust)
`reg` = left | primed | none; `frag_gone` if the Asterion fragment was left in the regulator (cradle is then empty!)
`maren` = home (aboard the Wren, bunk that rattles) | stays; `maren_speaks`
`rill` = calm | told (+`tii_rill`) | left; `named_rill`; `gift` 0..3 (Orrin/Sisi); `sluice` fixed | wrong
`ti`, `tk` trust counters (shared outcome needs ti>=3, tk>=3, maren_speaks, reg none)
`met_sael`; Sael's line: "We shall, I think, meet on others."
Do not test numbers with `==` (saves reload ints as floats); use `>=`.

## Canon fixed while building
- Floods every **412 days** exactly for 26 centuries; faltered **61 years ago**; weir begun the next year, finished **5 years ago**; four floods held; eggs survive 5 years (one year left).
- Accord (30 years ago): floods guaranteed "for the lifetime of the signers". Ilu signers all dead within 12 years (last one 18 years ago). Korr kept every word.
- Regulator: Tender machine at the Source; door and socket answer the fragment (first proof the spiral glass is a network: the arc on the door continues the arc on the fragment). Korr cairns record centuries of measurers who declined to look.
- Sael knows the river is artificial: "cheaper to own a clock than to understand one."
- Quill: three of its four ambassadors "would have pushed it in".

## Tests (tests.gd)
`ENVOY_TEST=sedge` six scripted routes A-F (shared, flood, machine, collapse, dry, meridian) incl. save/load mid-way; `move2` walks every door and the stair; `tour2` screenshots; `validate` 532 nodes / 38 codex. All pass.

## Follow-up patch applied after the source doc was saved
`tools/patch_sedge_story2.py` (the saved story_sedge.gd doc is the version BEFORE this patch): Hesk codex "long dead"; Accord codex wording as above; Maren "dead in twelve years"; Hesk's names (Wen-Ara instead of Little Wen); Hesk: "last Ilu signer died eighteen years ago. The weir was finished five years ago..."; choice "And nobody thought to ask the Ilu again?" -> "Ask whom? ... great-grandchildren were strangers who had signed nothing."

## maps_hd.py changes (not in the saved diff)
`Map.base='l'` and dump `base`; after the Earth maps: `import maps_sedge; _sm,_ss = maps_sedge.build(Map, room, EXIT, SZ)`; `starts.update(_ss)`; reachability skips `prop`; preview now takes map ids as arguments.

## Known rough edges
- Snow edge and island edges are tile-stepped. `moss_pine` sprites read as small shrines (kept as such). `alpine_shrub_b` reads as a planter (used twice by the ruin).
- Two figure sheets (sisi, old_wen) came back with a glow; removed with an alpha cut in prep_world.py. Ask future briefs for "no glow, no halo, hard edge" on W sheets.
- Audio is unheard by Claude; needs Ev's ears eventually (music player / sound check can cover it spoiler-free).
