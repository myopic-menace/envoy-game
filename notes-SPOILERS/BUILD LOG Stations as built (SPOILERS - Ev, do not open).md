# BUILD LOG: Three stations as built (SPOILERS - Ev, do not open)

Build 9. Art batch 10. Three more short calls under "The smaller lights" on the star map, plus an art upgrade for the flight and spacewalk mini-games. None of the three counts towards `worlds`.

## What exists

Every station has the same plan, six rooms, no exterior map:
dock (airlock at top = the Wren; exit at bottom) -> corridor (top = dock, left = market, right = office, bottom = "lift" prompt -> special room or quarters). Map ids: `cdock ccorr cmarket coffice cquart cobs`, `vdock vcorr vmarket voffice vquart vauct`, `ddock dcorr dmarket doffice dquart dbar`. The hatch warps straight into the dock.

### Concord Station (loc `concord`, prefixes `cs_` / `ecs_`) - appears when `worlds>=1`
- Station Chief Amara Osei (office), Dock Officer Petrov (dock), botanist Anouk (market).
- Petrov's customs gag reads keepsakes (fragments, mitten, glow seed, rosette) and mentions forty crates of medical stores "lost in transit" (variants if Mags' Rest is already done).
- Anouk will pot the Verdance glow seed: `cs_seed`.
- Core: first meeting with **Envoy Thessaly**, the Meridian's ambassador, in the observation lounge. She reacts to Sedge (Sael), Gala (Vesh), Verdance (Thane), Halcyon (Orlo) outcomes. Her case: "We always pay. We never stay. We have never once told a people what they ought to want."
- She proposes an unsigned protocol: wherever one envoy is called, the other is told.
- State: `protocol` = yes | no | later; `th_r` rapport; `th_honest`, `th_accuse`; `thessaly` = colleague | rival | wary. She gives a chipped clay cup (no flag of its own; it is given in every ending, so `concord_done` = has the cup).

### The Meridian Exchange (loc `exchange`, `mx_` / `emx_`)
- Auctioneer Maris (office), Clerk Ilve (dock), Factor Kesh again (who key `kesh2`; lots on view), Lot 9 in the lots room.
- Lot 9 is a Tender fragment, sawn out of a garden on **Tessera**: three peaks under a ringed sun = the unknown sixth pedestal in the Quiet Moon vault. Uninhabited now; terraces, waterworks, ringed gardens, still weeded. This is the world where the gardeners' help went wrong. Not yet explained; only named.
- Helping Ilve with the ledgers gives `mx_irregular` (no salvage licence; consignor "W.").
- Sale outcomes, `exchange` = impound (needs `mx_irregular`) | marker (`frag_lot`, `marker_owed`: one unspecified favour owed to the Exchange) | told (`varr_know`: the Varr now know what fragments are and are hunting them) | sold (a collector's shelf).
- `tessera` = the ambassador knows the name.

### Mags' Rest (loc `mags`, `mr_` / `emr_`)
- Old Mags (office), Tumm the four-armed mechanic (dock), Flea the kid (corridor), Otti the cook (market), Wynn the grounded pilot (bar).
- The tug Marigold is adrift with six aboard: flight mini `shoals` (three legs; result = 100 - seconds; `mr_clean` if >= 30), or let Tumm call the rocks (skip). Sets `mr_rescued`.
- Her hold has Concord's forty relief crates. Mags asked the Service eleven times for a place on the relief list: "only recognised polities". Flea keeps the letters (`mr_letters`).
- Outcome `mags` = legit (needs the letters; the ambassador recognises the station as a polity) | quiet | reported.
- Wynn salvaged the fragment from Tessera and sold it to the Varr for a reactor coil (`mr_wynn`, sets `tessera`). Flea trades a real chart of Tessera for a story about rain: `chart_tessera`.

## Threads left open for later
- Thessaly: `thessaly`, `protocol`. If yes, she should tell the player before a later world, and should notice if the player did not tell her. If later, she asks again.
- `marker_owed`: Maris names her favour at the worst possible time.
- `varr_know`: Varr ships hunting fragments; should cost something at the finale.
- `frag_lot`: a third fragment for the finale count (with `frag_oum` / not `frag_gone`, `frag_quiet`).
- Tessera: `tessera`, `chart_tessera`. A place to go, or to be told not to. "Something there is still weeding the gardens."
- `mags==legit` changes Petrov's line and should be raised at the Assembly (an ambassador recognised a polity without authority). `mags==reported`: Petrov wrote "Cause of loss: need."
- Quill's line in the quiet ending: it found it could leave something out of the log.
- Keepsakes for the ship shelf: chipped cup (`concord_done`), Flea's chart (`chart_tessera`), the potted seed is on Concord if `cs_seed`.

## Engine changes
- `story_stations.gd` (new), hooked as `Story.Stations` (missions, journal, hint, nodes, ending); `PLACES` excluded from the `worlds` counter in main.gd.
- `small_fly` (story_small.gd) has three more choices.
- minigames.gd: new kind `shoals` (pilot with `H_STAGES`, timed like the skiff); flight games now draw the starfield, asteroid/ice sprites, the new Wren sprite and a docking ring; the spacewalk draws hull plating, damaged/repaired panels, the hatch and an antenna.
- Music: `concord`, `exchange`, `mags`.
- Exchange corridor: the plinth in front of the top door is solid; the door triggers just below it.

## Tests added
`stations` (all ten endings, gates, save/load), `move7` (every door, side door and lift on all three), `tour9` (screenshots). Full regression run before packaging.

## Not verified
Audio unheard; nothing run on a real Steam Deck; the Shoals tuned against an autopilot (it finishes in about 70 s; "clean" needs 70 s or better, which may be too strict or too easy for a person).
