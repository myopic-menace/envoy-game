# BUILD LOG: the four small places as built (SPOILERS - Ev, do not open)

Built from Art Return 9. Shipped in Build 8. Four short calls (about 15 to 25 minutes each), reached from a new star-map choice, "The smaller lights. (Short calls.)", which opens a sub-menu. They do not count towards `worlds` (so they do not unlock Verdance).

## Files
- `game/story_small.gd` (all four; `Small.PLACES`; `Small.ending(world, s)`), `tools/maps_small.py`, `tools/spec_small.json`, `tools/audio_small.py`, `tools/patch_small.py`.
- Engine: ground chars are now digits as well: 1 regolith_grey, 2 black_dust, 3 ice_plain, 4 packed_snow, 5 rust_ground, 6 dock_plating. Every exterior here sets `suit`. Y/Hint on these places goes straight to a short Quill node (`ty_qs`, `qm_qs`, `bk_qs`, `em_qs`). The choice panel grows upward and holds about eleven rows; the earlier worry about six was wrong.
- Mini-game: `vault` (translation engine, `V_PUZZLES`, three lines). Skippable.
- Audio: `tycho`, `vault`, `brink`, `ember`. No new voices (Lune uses the Varr voice).
- Outdoor people use the suit figures (`suit_orange` for Astrid, `suit_yellow` for the pit-head miner); `suit_slate` is unused so far.

## Tycho Relay (`ty_`, loc `tycho`; maps `tycho`, `relay`)
- Halima Diallo, keeper for eleven years, being replaced by an automatic relay next month. She has delayed 214 messages of bad news until the ambassador concerned had finished their work. Nobody knew.
- She is holding one for the player: a letter from the player's mother (father had a fall, is mending; "the tree fruited; he saved you one"). The mother asked for it to be held. Sets `ty_letter`. (Parents and the mango are in brief 11.)
- Decision `tycho` = `rule` (senders and ambassadors choose in advance; Annex D) | `told` (she reports herself) | `taught` (the box is given her rules) | `kept` (it ends with her).
- The player's own standing preference `msg_pref` = `all` | `held` | `sender`. Later chapters should honour it when news from home arrives.
- The wall of undeliverable slips includes a letter to "Amb. R. Castellan, courier Wren": Quill's second ambassador, whose ship "came home without her". `ty_quill_letter` if read to Quill. Keep Castellan vague until the finale decides what happened.
- Keepsake: one very small knitted mitten (`k_knitting`).

## The Quiet Moon (`qm_`, loc `quiet`; maps `quiet`, `vault1`, `vault2`)
- No people. A Tender vault. The door opens only for someone carrying a fragment (`!frag_gone` or `frag_oum`); otherwise `quiet=shut`.
- 412 empty niches (the Sedge flood period; Quill notices if `sedge_done`). The fragments were sent out from here deliberately.
- The spiral wall, read (`qm_read`): "We tended too much. Now we listen. We do not come." This is the Tenders' own statement and matches what the Choir reports on Halcyon.
- The ring: seven pedestals, each with a world-picture: a river with a wheel (Sedge), a pool under stars (Oum), a wave with a spiral (Halcyon), nine rings (Verdance), a disc with an eye (Earth), and one unknown: three peaks under a ringed sun (reserved for a later world). The seventh still holds a fragment; its picture is an empty circle.
- `quiet` = `took` (`frag_quiet`: the player now carries an extra fragment) | `left` | `unread` (opened but went no further) | `shut`. The world ends from the helm ("Leave the Quiet Moon").
- Noor is furious to have been left out (ending card). She should bring it up when next met.

## Brink (`bk_`, loc `brink`; maps `brink`, `bcommon`, `binf`)
- Thirty people who left Earth because nothing they did there was needed. Tobias Kell (founder), Astrid (daughter, welder, bred a bean that fruits at ten below), Dr Ravi Menon (sent the second message), Sol (child building a radio to Earth).
- `brink` = `trade` (needs `bk_bean`: Earth's seed vault buys the beans; recorded as a sale, rate set by the seller) | `gift` (only if Ravi has said he would take it by the back door, `bk_backdoor`; Tobias looks away) | `nothing`.
- `bk_astrid` = `goes` (to see Earth, by courier; `bk_astrid_own` if the player said it was nobody's call but hers) | `stays`. A later Earth chapter can have her there.

## Ember Dock (`em_`, loc `ember`; maps `ember`, `eoffice`, `ecanteen`)
- A joint Coalition/Meridian mine; forty humans who came to earn wages. The lift cable is fraying; clause 14 leaves it nobody's.
- Dolores Reyes (foreman), Factor Lune (Varr quartermaster, fond of the miners, has flagged the cable nine times), Kwame (miner, harmonica).
- `ember` = `share` (needs Kwame's idea, `em_share`: the miners buy the cable and take a share) | `meridian` (needs Lune's numbers, `em_ledger`) | `earth` (Coalition pays; a precedent the Meridian will remember) | `closed` (the player recommends withdrawing the licence; the miners stay and work for the Meridian direct).
- Keepsake on `share`: a dented harmonica (`k_harmonica`).

## Tests
`small` (every outcome of all four, chained visits, save/load), `move6` (doors, the vault's two conditional doors, ship), `tour8` (screenshots); all earlier suites pass. Packaged Build 8 ran 25 s with no script errors. Audio unheard; nothing tested on a real Steam Deck.
