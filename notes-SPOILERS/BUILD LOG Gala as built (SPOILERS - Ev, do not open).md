# BUILD LOG: Gala as built (SPOILERS - Ev, do not open)

Built from Art Return 7. Shipped in Build 6. Request (new fifth light on the star map): "We are told we may win if we are taller. Please send someone tall."

## Files
- `game/story_gala.gd` (nodes `g_`/`eg_`, state `g_`, codex `g_`), `tools/maps_gala.py`, `tools/spec_gala.json`, `tools/audio_gala.py`, `tools/patch_gala.py` (engine hooks), `tools/patch_gala_mini.py` (mini-games).
- Engine: ground chars N canyon_sand, P packed_fairground, I striped_carpet, Z sandstone_floor (solid border, dark rim), E race_track, Y burrow_clay (unused). Doors now also work sideways (`dir` l / r); a side exit is two stacked 1-tile doors. Hint map `gala -> eg_quill`. Ship nodes branch on `loc==gala` (`g_qs`, `g_comms`, `g_starmap`, `g_hatch`, `g_helm`).
- Star map: the placeholder choice "The other lights." was replaced by GALA (so the list is five worlds + "Not yet."; six rows is the most the choice panel shows; later worlds will need the list to scroll or done worlds to drop out, which they already do). `starmap_look` gained a fourth page introducing the fifth light; "Four requests" became "Five requests"; the `r_requests` codex entry lists Gala.
- Mini-games (all optional: every contest also has "…and trust to luck"):
  - `cook` (new): six timing presses, band narrows. Result = steps done well (0-6).
  - `skiff`: reskin of the flight game with its own three-gate course `K_STAGES` and fixed rocks. Result = 100 minus seconds (so story conditions can use `>=`).
  - `tumble` / `tumblep` (new): the game of Nim. 21 stones, take 1-3, last stone wins, player first. The opponent plays perfectly whenever it can. `tumblep` is the practice game against Tik.
  - `gdebate`: the debate engine with a second round set `G_ROUNDS` against Vesh.
- Audio: `gala` (brass march), `burrow`; voices `voice_j` (Jubb), `voice_n` (Nim). Vesh uses the Varr voice.
- Art notes: several "scenery" sprites came back as tents (canyon rocks, palm). `desert_palm` is used as the skiff garage; the canyon-rock tents are edge dressing. Nim walking figures are drawn larger than true scale (about 56 px against a human's 88) so they can be seen on the Deck.

## Maps
- `fair` (70x54): the Wren at the south end of the striped carpet; big top north (Bolo stands outside it); judges' pavilion and game tent west; cook tent, grandstand, garage and race track east; Vesh's blue caravan south-west; ticket booth with Dot; four stalls; west gap in the rocks leads to `burrows`.
- `burrows` (44x34): canyon wall with the burrow hall door, Fenn's workshop, a look-only door, the boundary stone with the Meridian flag.
- Rooms: `arena`, `judges` (Wamba; First Ledger on the far-left shelf), `kitchen` (Odo, Bix), `parlour`, `garage` (Tully), `caravan` (Vesh), `burrowhall` (Tik), `workshop` (Fenn).

## Premise and canon
- The Thousand-Stall Fair, every thirty years; every quarrel settled by contest; Gala has never had a war.
- Fair-law is the same for everyone and impossible for anyone sixty centimetres tall. The Nim do nearly all the Fair's work and keep the canyon's only spring.
- Factor Vesh (Varr Meridian) read the whole Rulebook, found the canyon wall unregistered (the Ledger must be signed unassisted on a lectern two paces high) and entered a claim. A claim is a four-contest match; the defender must win three; a party needs a champion "of regulation stature" (Amendment of Marshal Gubb, 306 years ago, "for the dignity of the Fair").
- The First Ledger (900 years old) has forty Nim pawprints in the bottom margin: the Nim co-founded the Fair. Rule 1: a founder's ground cannot be claimed.
- Rules with gaps: 212 (a cook may furnish their own station), 3,340 (skiffs have a maximum length, no minimum), 88 ("the cushion provided", by the Marshal).
- Tumble is the game of Nim; the Nim know the fours.
- Cast: Grand Marshal Bolo, Head Judge Wamba, Chef Odo (his prize stew is Bix's grandmother's), Tully, Speaker Tik (104), Fenn (engineer; companion candidate later), Bix, Dot (child at the ticket booth), Factor Vesh. Vesh quotes Sael if `met_sael`. Quill echoes the Choir's "we have helped too much" if `h_gard`.

## State
- `g_stance` champ | own. Rules heard: `g_rule_station`, `g_rule_skiff`, `g_rule_cushion`, `g_rule_gubb` (`g_rules` counts them).
- Nim can stand for themselves: `g_station` (Wamba rule + met Bix + Fenn builds), `g_skiff_ready` (Wamba rule -> Fenn needs a pin -> Tully gives one -> Fenn), `g_cushion` (Wamba rule + Bolo, who must first have been asked who runs the Fair: `g_bolo>=1`).
- Tips for the player's own attempts: `g_tip_cook` (Bix), `g_tip_race` (Tully), `g_tip_tumble` (Tik, after the practice game); `g_odo` (Odo told whose recipe it is; he cries into the pot).
- Ledger route: `g_ledger` (only readable after hearing about Gubb), `g_wamba_ok`, `g_bo_ledger`, `g_bolo_motion` (needs `g_bolo>=1`).
- Contest results `g_c1..g_c4` = nim | you | lost; `g_w` burrow wins; `g_own` wins in person. Win thresholds: cook 4 of 6 (3 with a tip or `g_odo`); skiff under 75 s (under 90 with the tip); tumble win; debate total 5 (3 if three rules were read). "Trust to luck" wins only with the matching tip.
- `gala` = `rules` (Ledger laid on the bar with Wamba and Bolo both ready: claim void, stature rule struck) | `own` (3+ wins, 2+ in person) | `champion` (3+ wins) | `lost` | `lease` (Vesh's 99-year lease, signed on the player's advice; ends the world early). The Ledger without both backers counts only as a won debate point.
- `g_dot` = lift | round (ending card). `g_lease_offer`, `g_lease_no`.

## Tests
`gala` (7 routes + save/load), `move4` (all doors, the sideways exits, ship), `tour6` (screenshots incl. each mini-game and the summary); all earlier suites pass. Packaged Build 6 ran 25 s with no script errors. Audio unheard; nothing tested on a real Steam Deck; the mini-game difficulty thresholds are calibrated against an autopilot, not a person.

## Open threads
- Keepsake: the PARTICIPANT / BEST ROBOT rosette (icon `k_rosette` is in brief 11).
- Fenn as a companion candidate. A return visit in thirty years is implied by the champion ending.
