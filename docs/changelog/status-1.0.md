# Envoy: status at version 1.0 (spoiler-free)

Nov 25, 2026. The game is complete: Build 12 = version 1.0 (`Envoy-1.0-SteamDeck.zip`).

## What is in it
- The opening chapter, six large worlds, four small places, three stations, a finale, and an epilogue.
- Optional play after any world is finished: return visits, outposts (where they are wanted), courier runs, translation requests, a few loose ends, four extra rooms aboard the ship (garden, gallery, galley, observation), a music player.
- Two playable ambassadors. On the Candidate File screen, L1/R1 switches between them. The name can be changed on the same screen.
- Two save slots. On the title screen, L1/R1 switches between Save 1 and Save 2; each keeps its own name, ambassador and story.
- The story continues after the finale; nothing is locked out by finishing it.

## What Claude could and could not check
- Checked: every scripted story route, every door, save and load, in automated tests; the packaged build launches and runs without script errors.
- Not checked: sound and music (made without being heard); a real Steam Deck (tests ran on a virtual 1280x800 display); difficulty and pacing (tuned against autopilots, never by a person); total playtime.

## If something is wrong while playing
Describe it without story details if possible (for example "the flying game on the third small job is too hard" or "music too loud on the second world") and it can be adjusted without spoiling anything. Saves should carry over between fixes.

## Where things are
- Source for every chapter, the map builders, the engine patches and a build log per chapter are in this project under `Envoy/`. Files marked SPOILERS give away the story.
- Art briefs 3 to 12 and their generators are recorded in `Envoy/source/make_briefs.py` and the "afterwards" patch doc.
