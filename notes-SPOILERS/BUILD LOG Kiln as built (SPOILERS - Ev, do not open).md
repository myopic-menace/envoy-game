# Kiln: as built (Nov 24, 2026). SPOILERS: Claude's continuity notes

Status: **Kiln is complete and tested.** Build 4 = Chapter One + Sedge + Oum + Kiln, any order from the star map. Next needed: art brief 6 (Halcyon Deep), then 7 onward.

## What exists
- Maps `anvil` (64x56 city, three bridges over the Channel) and `glass` (56x47 Glass Field; north gate of Anvil <-> south edge of the field); rooms `speakers, kschool, archive_k, imehome, foundry, refuge, memhall, buried`. The refuge's back opening leads to the Memory Hall; Asha's dialogue warps to the buried house, whose exit returns to the hall.
- Player wears the field suit on every Kiln map (map property `suit: true`; `Map.extra` dict is merged into the map json).
- Music `anvil`, `glass`, `refuge` (tools/audio_kiln.py, reuses helpers from audio_sedge.py; adds a `brass()` voice). Voice blip `voice_y` (Vey).
- Ground chars A ash, B basalt paving, G black glass, L lava (solid, glows), R rough basalt, T tunnel floor.
- Engine additions since the Oum log: lava glow, suit switch, `"kiln": "ek_quill"` in the hint map, `Story.Kiln` preload + `world_ending`/`hint` branches, ship nodes branch on `loc==kiln` (k_hatch, k_helm, k_starmap, k_comms, k_qs), star map choice in story_sedge.gd `starmap_fly`.
- Spec: tools/spec_kiln.json (lava_canal is h 2.1 so it covers a two-tile canal; canal_bridge w 3.8; `_figs` heights: adults 86-92, pell 62, luma 54).

## Story shape
Nobody in Anvil sent the request. Find Brannoc (foundry) -> cairn at the glass -> tunnel -> Asha. She asks only for a witness. Five things to witness (`k_w`): the names (Memory Hall; "say them" vs "count them"), the house under the glass, the glass itself (scan a mound), Elder Ket's account, and the Removal Order (Warden Coss, who yields only to the right account of what happened: taken first, then the channel). Side threads: Pell's bead -> Asha reads it -> Ime (her grandmother's pattern); Luma and the sky; Dren's plan to open the head-gate; Halane's request for a year of silence.
Decision at the stele (needs k_w>=2). Outcomes (`kiln`):
- `names` The Names: read with Asha's consent AND one of Anvil's own standing up (Coss if asked as a witness not a judge; or Ime if she was asked rather than told / shown the bead). Memorial; a second stele.
- `reading`: with Asha but nobody of Anvil's own. City split, not healed.
- `alone`: read without Asha's consent. Survivors found and "cared for" again.
- `sealed` Witnessed: exactly what was asked. Foundry built. The record exists.
- `year`: Halane's year of silence. Unresolved on purpose: **settle it on a return visit** (did she tell them?).
- `assembly` Referred: Earth judges; feeds the Assembly missions (brief 11). 
- `exodus` The Second Removal: about half leave; Asha, Ket, Dren stay.
Asha's consent needs k_w_hall, k_w_house and k_ta>=3; asked too early she refuses (can be asked only once: `k_asked_asha`).

## State carried forward
`kiln` outcome; `k_w` 0..5; `k_order`; `k_asha_yes`; `k_coss_stand`; `k_ime` = teach | told; `k_dren` = calm | told | loose (loose = he opens the gate after you leave, unless names/reading); `k_luma` = sky | told; `k_offer`; `k_hal_earth` (the player told Halane that Earth has a sealed line too); `k_bead`, `k_bead_read`.

## Canon fixed while building
- Year of the Flow, ~40 years ago. First order: empty the highland towns "for their safety" (a small eruption really was coming). Second order, nine days later: "Open the channel westward, that the matter be closed and no claim remain." Coss, a clerk of nineteen, carried both and has kept them behind three seals since, waiting to be asked.
- 4,112 bead strings. Nine days' walk to the low camps; children were washed of ash and given Concord names; some families passed (Ime's grandmother, Brannoc's mother).
- The "Channel of Safety" that runs down the face of the Speaker's Hall is the same diverted channel.
- Echo of Earth's own sealed Asterion line is explicit (Quill, and the option with Halane).
- No Tender/precursor element on Kiln by design: this one is entirely the Vey's own.

## Tests
`ENVOY_TEST=kiln`: eight routes (all seven outcomes + refusal case, save/load mid-way, then on to Oum); `move2` walks Kiln's doors, the gate and the hall passage; `tour4` screenshots; `validate` 978 nodes / 83 codex. All pass, along with the earlier suites.

## Art notes
Unused sprites: refuge_tent, bead_rack (the room paintings already include them). The Glass Field ground is nearly black on purpose; mounds and spires carry it.
