# BUILD LOG: Earth, the Recall (finale) as built (SPOILERS - Ev, do not open)

Build 10. Art batch 11. The finale, six Earth rooms, and four new rooms aboard the Wren.

## What exists

### The Recall (loc `earth`, prefixes `ea_` / `eea_`)
- On the star map as "EARTH: 'The Assembly is recalled. You are summoned.'" once `worlds>=3`. Quill warns that the vote ends the year. It does not count towards `worlds`. **The game continues afterwards**: any unfinished lights can still be answered; Earth leaves the map (`earth_done`).
- Rooms (no exterior): the hatch opens on the **antechamber** (`ante`), which is the hub. Its bottom exit is a "colonnade" prompt to the hearing room (`hearing`), Archive vault (`avault`), Academy lecture room (`aclass`), the house on Wisteria Row (`home`) and the Wren. The double doors (top right) open onto the floor (`afloor`) only after the hearing.
- Only the hearing and the floor are required. Everything else changes what can be said, and how the vote goes.

**Antechamber.** Clerk (order paper; mentions the Kiln record if `kiln==assembly`). Imogen Reyes of the Rift Courier (one sentence: `ea_quote`). Delegate Voss (fifty ambassadors and a fleet), Delegate Tanaka (close the Service), Delegate Ruiz (nine votes; asks for one small thing you got wrong). Kiran. Envoy Thessaly if met: she offers to stand beside you (`ea_th_stand`), or asks about the protocol again (can turn `protocol` to yes here).

**The Review Board** (Lindqvist, Okonkwo, Hale). Three questions:
1. Your worst decision, chosen from the save by `tally()` (`ea_worst`: kiln_sealed, verdance, kiln_exodus, halcyon, oum_wrong, oum_gift, sedge, gala, or none). Answers: own it (`ea_own`, +1), least bad, or would do it again (`ea_firm`).
2. Exceeding authority, if any (`ea_over`: mags, marker, protocol, tycho).
3. The Hale/Okonkwo question: a people ask you to leave and leaving will hurt them. `ea_creed` = guest | guardian | bridge.

**The Archive vault.** Guard; Noor, who has been reading the relic for nine days. The lore payoff:
- The relic is **not Asterian**. It was left on Asterion by the Tenders for whoever came next. Humans carried it home unread. Its rim is writing, and most of the writing is on the fragments the Service broke off as keepsakes for two hundred years.
- Fragments carried (`ea_frags`: own unless left on Sedge, the Lowtide shard, the Quiet Moon piece, Lot 9) can be set back (`ea_set`) or kept (`ea_kept`). The rim reads further with each: `ea_lvl` 0 "WHEN THEY ASK YOU TO GO" / 1 "...GO." / 2 "WE DID NOT." / 3 "SEE WHAT IS LEFT" and the mark of Tessera (three peaks under a ringed sun). `ea_truth` = the player knows.
- If Ines was sworn (`ines==self`) Noor passes on her message.

**The Academy.** Bronagh Sato (retired ambassador, teaches loudly). The mentee, **Sefa Tuilagi**: froze in a mock first contact when the "people" refused his gift. The player's advice sets `sefa` = listen | fix | book, and the exercise is re-run accordingly. He asks what the year was for (`ea_for`). `ea_sefa_done`.

**Home.** Mum and Dad took a house on the hill for the week (the text uses `{home}` so it works for any origin). Dad's one question: were you lonely? Dinner (scene `family_table`): are you coming home? `home` = stay | go | unsure. `ea_dinner`.

**The floor.** Speaker Folake Adeyemi (Tomas's aunt; reacts to `tomas`). Then, in session:
- If `kiln==assembly`, the Kiln record is laid before the Assembly: `kiln_heard` = read (+1) | sanction | withdrawn.
- Optional questions from Voss and Tanaka: a new debate, `fdebate` (four rounds, alternating; result in `mg_fdebate`).
- If `ea_truth`: tell the Assembly what the rim says (`ea_told`, +1), and move to return the relic to Asterion, to take the bell off and read it aloud, or nothing (`ea_rel_motion`).
- The recommendation, `ea_rec`: expand | withdraw | guest ("stay small; go when asked, leave when asked") | protocol (only if `protocol==yes`).
- **The vote** (`vote()`): score = `ea_good` - `ea_harm` + `ea_p` (honesty and candour during the visit) + up to 2 for the debate.
  - expand carries if score >= 2 or the Meridian won at least twice (`ea_lost>=2`);
  - withdraw carries if score >= 2 or `ea_harm>=3`;
  - guest needs score >= 4; protocol needs 4 (3 with Thessaly standing).
  - If the player's motion fails: a harmful year closes the Service anyway; a year of Meridian wins sends the fleet anyway; otherwise the house ties and the Speaker votes for what exists.
  - `earth` = expand | withdraw | guest | protocol | steady; `ea_won` = the player's motion carried.
  - `relic` = returned | read | published (Noor publishes later) | unread.
- Endings: "Fifty Ships", "The Last Ambassador", "Go When Asked", "Both of Us", "One More Year". Cards also cover the relic, Tessera (if known), Sefa's first report, home, and Quill cutting a fifth name beside its alcove.

`tally()` definitions (in `story_earth.gd`): good = sedge shared; oum own/hood; kiln names/reading; halcyon duet/bridge; gala rules/own; verdance recognised; brink trade; ember share; mags legit. harm = sedge dry/flood; oum gift/wrong/dark/kesh; kiln sealed/exodus; halcyon silence; gala lost/lease; verdance cleared; ember closed.

### The Wren's other rooms (`wr_` / `ewr_`)
- Reached from a "Below decks" spot on the main deck (left of the boarding hatch), or from a new choice in every Quill ship menu: "The other rooms. (Below decks.)".
- **Garden** (`wgarden`): a pot appears on the bench for each of Oum, Kiln, Halcyon, Gala, Sedge, and the Verdance glow seed if it was not left on Concord.
- **Gallery** (`wgallery`): twelve niches. Reed knot (Sedge), shell (Oum), tally slate (Kiln), feather (Halcyon), rosette (Gala), seed husk (Verdance gift), mitten (Tycho), ice chip (Brink), harmonica (`ember==share`), chipped cup (Concord), Flea's chart, the Assembly's medal (`earth_done`).
- **Galley** (`wgalley`) and **observation** (`wobs`): a few things to look at.

## Art notes
- The painted ambassador in `assembly_in_session`, `the_vote`, `the_relic`, `homecoming` and `envoys_fleet` is a woman with a dark braid; the player sprite and `family_table` show a man. `assembly_in_session` and `the_vote` are cropped so the figure on the floor is out of frame. `the_relic` is used as Noor at the bell.
- Not used yet: the outpost kit (`outpost_*` sprites, `outpost_interior` room, scene `outpost_founded`), seeds `seed_a-f`, keepsakes `k_beads`, `k_letter`, `k_mango`, `k_pebble`, `k_shard`, `k_toy`, sprites `assembly_exterior` and `earth_shuttle`. All are converted and in the build.

## Still open after this build
- Return visits to changed worlds; outposts; the second half of Sefa's mentoring (a mission on another world); Tessera as a place; Maris's favour (`marker_owed`); the Varr hunting fragments (`varr_know`); the Verdance appeal (`vd_shaky`); Kiran's courier contracts and Noor's surveys. None is needed for the story to be complete.
- Thessaly's protocol after the finale: `earth==protocol` is the strongest form; `protocol==yes` without it remains private.

## Tests added
`earth` (six routes covering all five outcomes, both failure fallbacks, every relic result, save/load mid-visit, every ship-room object), `move8` (barred doors, the floor, the colonnade hub to all rooms, the four ship rooms), `tour10` (screenshots). Full regression before packaging.

## Not verified
Audio unheard; nothing run on a real Steam Deck; the vote thresholds are tuned by reasoning and by the autopilot's debate scores, not by a person playing a whole year.
