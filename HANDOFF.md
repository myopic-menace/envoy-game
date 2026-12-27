# Handoff log

Both AIs add an entry **at the top** at the end of every working session, newest first. Spoiler-free.

Template:

```
## YYYY-MM-DD · Claude or ChatGPT
- Changed:
- Next:
- Questions for Everett:
```

---

## 2026-12-27 · Claude (tonight's lessons, for the next release)
- Changed: small games say how they're played from the pause menu too (`how` in `minigames.gd`, `how_on` in `main.gd`). A stick that rests off centre no longer walks the player (`_still` in `main.gd`); holding a direction is never stopped. Names are filled in inside answers. What people say about when something happened, and what you've seen by then, matches the save in more places. Four pictures match the story better: `art/results/2026-12-27-scenes-SPOILERS`. Footnotes and buttons over pictures have a dark backing. One new save key group (`out_*`), nothing older saves need.
- Tests: 45 suites, the layout walk, six whole playthroughs and 331 older saves.
- Next: a release, from the thread that does them. No version or changelog yet.
- Questions for Everett: none.

## 2026-12-24 · Claude (what do you think, 1.29.0)
- Changed: the two entries below are released together in 1.29.0, so all ten of Everett's picks from `reviews/chatgpt-design.md` are in. Also: people who move about in `prod.gd` wait for the player instead of walking into them, and the layout check now looks at a translation once it's solved.
- Next: feel and fixes. 45 suites.
- Questions for Everett: none.

## 2026-12-24 · Claude (new twists for the small games, for the next release)
- Changed: `games_again.gd` holds what keeps a second go from being the first one over again. A translation can ask for more than a meaning (`how` on a puzzle: `gap`, `say`, `pick`, `order`; none means reading), Kiran's runs have their own legs and loads (`RUNS`), and Noor's extra walls have their own lines (`WALLS`). Which one it is comes from where the activity goes next (`_again` in `minigames.gd`). `way` on a leg is a current that goes round the rocks. A flight that has been learned starts at its second leg (`first`), is judged as though all three had been flown, and is nobody's record. In a debate somebody on the floor says what the answer did (`ROOM`, one line for each answer, in the order they are written). No new save keys, and every threshold in the story is the same.
- Tests: 42 suites. `test_small` plays all of it (`twice`). `tests/small_player.gd` can read, so `hands.gd` and the layout walk use it.
- Next: a release, from the thread that does them. No version or changelog yet.

## 2026-12-24 · Claude (find it out yourself, not released yet)
- Changed: three ideas from the design review (1, 2 and 3). There's something to look at before the first interview, always optional. Two investigations ask what you think, let you pick what would test it, and let you change your mind; nothing waits on being right. In two places, something you've learned lets you show a person instead of telling them, as a small game. All of it is in `story_try.gd`, `games_drift.gd` and `games_slip.gd` in `game-SPOILERS/`. No plot changes. Every save key is new (`tr_*`), so older saves carry on. No version or changelog change: it goes out with the next release.
- Tests: 45 suites. New: `test_try` walks every guess and every answer. `test_small` plays the two new games.
- Next: the release thread takes it in.
- Questions for Everett: none.

## 2026-12-24 · Claude (the walk back, 1.28.0)
- Changed: four of the ideas in `reviews/chatgpt-design.md` (branch `chatgpt-design`), picked by Everett: 5, 6, 7 and 11. A last walk to the ship after a big world (`story_leaving.gd`), what kind of trip each place is on the star map (`STAR_KIND` in `main.gd`), small things that react to the player (`prod.gd`), and one suggestion on coming home (`story_home.gd`). ChatGPT's 13 line edits are in too. New suites: `test_leaving` and `test_home` (44 in all).
- Next: ideas 1, 2, 3 and 8, 9, 10 are being built on other branches and go into the version after this.
- Questions for Everett: none.

## 2026-12-24 · Claude (ChatGPT's line edits)
- Changed: all 101 line edits in `reviews/chatgpt-words.md` (branch `chatgpt-words`) were read against the game. 13 are in, most of them with the fix kept and the wording closer to the original: numbers 1 to 6, 8, 9, 21, 23, 24, 25 and 72. The rest mainly shorten lines that work, and lose the speaker's voice or a joke. Text only: no conditions, choices or saves are touched.
- Next: released in 1.28.0.

- Questions for Everett: none.

## 2026-12-24 · Claude (no hurry, 1.27.4)
- Changed: a button pressed over and over no longer answers the screen that comes up in the middle of it (`BREATH`, `_too_soon` and `hush_t` in `main.gd`): a small game's first page, its result, and the page at the end of a chapter. The name of a new place can be skipped with A or B. More lines know what was settled elsewhere; the details are in `game-SPOILERS/`.
- Tests: 42 suites. `test_control` covers the buttons, `test_first_meeting` the lines.
- Next: more polish.
- Questions for Everett: none.

## 2026-12-24 · Claude (any order, part two, 1.27.3)
- Changed: later scenes know what earlier ones settled when places are played in an unusual order. The details are in `game-SPOILERS/`; `LEND` in `story_earth.gd` is the one shared condition, and `_load` in `main.gd` brings older saves into line. `NO_SECOND` in `main.gd` lists things that change, which must not use the fixed second look in `second.json`.
- Tests: 42 suites. `test_first_meeting` covers the odd orders (`_orders`).
- Next: more polish.
- Questions for Everett: none.

## 2026-12-24 · Claude (any order, 1.27.2)
- Changed: someone who can be reached after their subject has come up elsewhere now has a line of introduction for that (`*_late` nodes in the story files). `KNOWN` in `story.gd` opens a person's Codex page the first time they speak. Buttons in story text are written `{Y}`, `{A}` and so on.
- Tests: 42 suites. New: `test_first_meeting`. Its rule looks at every person: if a line can come before their introduction and nothing they said led to it, it fails. Put a flag in `OVER` or `FINE` only after reading the case.
- Next: more polish.
- Questions for Everett: none.

## 2026-12-24 · Claude (polish, 1.27.1)
- Changed: a Codex entry can have `"more": [[condition, words], ...]`, which is added to its page when the condition holds (`_page_text` in `main.gd`), so that no page knows more than the player. Settings are written to a temporary file first and keep a `.bak`, like saves and galleries (`_write_settings`).
- Tests: 41 suites. `test_codex_artifacts` and `test_outside` cover both.
- Next: more polish. A second new chapter is set aside until Everett wants it.
- Questions for Everett: none.

## 2026-12-24 · Claude (things on the way, 1.27.0)
- Changed: `story_way.gd` holds short optional events between places: 14 that can happen and 11 that follow from them. The effect `tally:way` in `main.gd` draws one now and then (`pick`), and `weave` ties them back to where the player was going. New save keys only (`wy_*`, `wa_*`, `wq_*`). A test that needs travel to be plain sets `way_plain = true`.
- Polish: `_leave_behind` in `main.gd` clears whatever belonged to the last save (called by `_load` and `_new_state`); overheard remarks go into `dlog`; `_rep` instead of `_just` wherever a direction moves a selection.
- Tests: 41 suites. New: `test_way`.
- Next: polish before anything new. Everett asked for the games he has to be as polished as they can be.
- Questions for Everett: none.

## 2026-12-24 · Claude (a new place, 1.26.0)
- Changed: a new small place with a return visit. `docs/` stays spoiler-free, so the details are in `game-SPOILERS/`: `story_harbour.gd` (the visit), `story_quarter.gd` (what is heard there, the supper, letter and keepsake), `story_friday.gd` (going back), `games_cues.gd` (its game). Art, sound and the scripts that made them are in `art/results/harbour-SPOILERS/`. `games_board.gd` is a second new game, for a place that had nothing to play. A choice is now marked as lasting by looking ahead to what it settles (`_settles` in `main.gd`); `"last"` on a choice still wins.
- Tests: 40 suites. New: `test_harbour`.
- Next: how the game feels (fewer taps, opening speed, sound and timing), and more ideas.
- Questions for Everett: none.

## 2026-12-24 · Claude (galleries kept safe, 1.25.1)
- Fixed: a new game in an empty Save 1 could empty the gallery of another save that hadn't been opened since 1.25.0. Each save now gets its own gallery once, when this version first starts (`_gal_apart` in `main.gd`, which leaves the marker `envoy_gallery_apart`). `gallery_back.gd` works out from a save which pictures and tunes it has certainly been shown, and puts back what was lost. Exported saves carry their gallery; imported ones never get another save's.
- Tests: 39 suites. `test_saves_apart` covers all of it.
- Next: 1.26.0, which is nearly ready.
- Questions for Everett: none.

## 2026-12-24 · Claude (Quill's log and the first review, 1.25.0)
- Changed: `story_log.gd` is Quill's log, a tab in the Codex worked out from what is already in a save (`ENTRIES`: id, place, when it shows, title, wordings). `story_kept.gd` has the new cards on the last page and the star map's wording. A choice can say `"last": true`, or give a condition, when it settles something in a later line, and then it asks first. Each save has its own gallery file (`_gal_path`); the old one stays the first save's, and saves already being played start from a copy.
- Fixed: 20 of the 25 things found by a reviewer playing the whole game. News strips no longer run out while a menu covers them.
- Tests: 39 suites. New: `test_log`, `test_kept`, `test_saves_apart`.
- Next: a new chapter, more fixes, full playthroughs.
- Questions for Everett: none.

## 2026-12-24 · Claude (changed games and a layout check, 1.24.0)
- Changed: sixteen of the small games have a second version with one thing about it changed, at the games table aboard. They're listed in `story_improved.gd`; a game is started that way by a `+` after its name (`mini:tumble+>den`), and `mini.twist` says so inside it. "Three, out of the hat" is an evening of three (`evening*` in `main.gd`). New save keys only (`tw_*`, `den_*`), so older saves are fine.
- Fixed: long captions with large text went off the top of the screen, and several lines of text sat on top of each other or too near an edge. Looking away, or losing the controller, now pauses small games and captions too. Closing the window on the pause menu saves. Settings that can't be saved say so. Going back from a menu lands where you came from. News waits its turn when a conversation fills the screen.
- Tests: 36 suites. `test_outside` is new (looking away, closing, a full disk, every way back, every setting). `tools/check_layout.py` walks every screen in both text sizes and lists words that are cut short, overlapping or too near an edge; the release workflow runs it. `ENVOY_HANDS_ONLY=den` makes the controller player play only the changed games, and `ENVOY_HANDS_TEXT=large` gives it large text.
- Next: fixes only, and full playthroughs.
- Questions for Everett: none.

## 2026-12-24 · Claude (small things, 1.23.1)
- Changed: fixes from ten full playthroughs with only a controller, and from looking at every scene. In a conversation, coming back to a question that has just been asked puts the choices up at once (`asked_now` and `_offer` in `main.gd`). `_foot` in `main.gd` is the caption along the bottom of a small game. A cat on a table can be reached across it (the last number in its line in `SPOTS`, `cats.gd`).
- Tests: 35 suites. `test_cats` now checks that every cat can be walked up to, and `tests/hands.gd` says so if a walk never ends.
- Next: fixes only, and full playthroughs.
- Questions for Everett: none.

## 2026-12-24 · Claude (opening, cats, buttons, mouse, 1.23.0)
- Changed: Everett's picks for the opening. `studio/` is the Myopic Menace intro, the same files in every one of the studio's games, so don't change it here. `opening.gd` is "for Megan" and the title screen, with `title.gdshader` moving the painting in `hd/title/`. `cats.gd` puts five cats in the world (`SPOTS`: which cat, where, doing what, when); their sheets are made by `art/results/cats/src/cats.py`. `ties.gd` is a small nod to the studio's other games. `buttons.gd` lets every button be changed; anything that shows a button's name goes through `_gl` or `_btn` in `main.gd`. The mouse and a touch screen can do everything the controller can (`way_*` and `_hover` in `main.gd`).
- Tests: 35 suites, three of them new (`test_buttons`, `test_opening`, `test_cats`). `tests/mash.gd` presses things at random and quits at bad moments.
- Next: fixes only, and full playthroughs.
- Questions for Everett: none.

## 2026-12-24 · Claude (four new small games, 1.22.0)
- Changed: four new optional small games, in the stretches of the story with the least to play. Each is one file (`games_pack.gd`, `games_catch.gd`, `games_hats.gd`, `games_floor.gd`) with `begin`, `update` and `draw`, listed in `PARTS` in `minigames.gd`; a new one needs a line there, in `INTRO`, in `_skip`, and in `story_den.gd`. Their pictures are `hd/spr/fun_*.png`, made by the script in `art/results/small-games-SPOILERS/`.
- Tests: 32 suites, random players, and older saves played to the end. `small_player.gd` can play the new ones.
- Next: an audit of the whole game from several sides (first half hour, menus, places, breaking it on purpose, sound, words).
- Questions for Everett: none.

## 2026-12-24 · Claude (small games and five saves, 1.21.0)
- Changed: Everett asked for the small games to be more fun, and for five saves. New files beside `minigames.gd`: `games_cook.gd`, `games_race.gd` and `games_fix.gd`. In `minigames.gd`, `say` lets somebody comment during a game and `burst` throws a few sparks. `SLOTS` in `main.gd` is 5; saves 1 to 3 are the same files as before.
- Tests: 32 suites, one of them new (`test_small`), and older saves played to the end. `tests/small_games.gd` plays each game many times with slow hands, to see how hard it is; `tests/small_player.gd` is the player, and `hands.gd` uses it too.
- Next: more fun between the small games. The title screen and the "For Megan" opening are being looked at separately, so leave those alone.
- Questions for Everett: none.

## 2026-12-23 · Claude (visual polish, 1.20.0)
- Changed: a look at every screen, in the current art style. Walking sheets in `hd/figs` are now 768 px wide (`_fig` and `_sheet_scale` in `main.gd` draw them; anything that draws a figure should use `_fig`). Edges of decks, paving and pools are drawn by `ground.gdshader`. Panels, buttons and button rows go through `_panel`, `_box` and `_btns` in `main.gd`. Eight rooms were rendered again with more in them. Scripts are in `art/results/polish-SPOILERS/`.
- Tests: 31 suites, and older saves played to the end.
- Next: nothing waiting.
- Questions for Everett: none.

## 2026-12-23 · Claude (doors that open, 1.19.1)
- Changed: whole games played with real controller input found nine doors that rarely opened, doorways that caught the player's shoulder, strollers who pushed the player, and a stale answer when Quill was asked for a hint in conversation (the answer is now made in `_goto` in `main.gd`; the hint button uses `_hint_now`). A few story lines now depend on what has been done.
- Tests: 31 suites, one of them new (`test_doors`: every door, walked into from the middle and from the side). New tool `tests/hands.tscn`: plays the whole game with only the stick and buttons, saves and reloads as it goes, and can write the script it met and take pictures (settings are at the top of `hands.gd`).
- Next: more full playthroughs and a look at every screen.
- Questions for Everett: none.

## 2026-12-23 · Claude (large text everywhere, 1.19.0)
- Changed: part twelve of the overnight effort. The Text size setting now reaches puzzles and activities (`_size` in `game-SPOILERS/minigames.gd` picks the largest size that fits).
- Tests: 30 suites.
- Next: more polish, if anything turns up.
- Questions for Everett: none.

## 2026-12-23 · Claude (underfoot, 1.18.0)
- Changed: part eleven of the overnight effort. Footsteps indoors match the painted floor (`FLOOR` in `game-SPOILERS/sounds.gd`), and six people who had no Codex page have one (`KNOWN` in `story.gd`; saves catch up on loading).
- Tests: 30 suites.
- Next: more polish, if the night allows.
- Questions for Everett: none.

## 2026-12-23 · Claude (how it sounds, 1.17.0)
- Changed: part ten of the overnight effort. Every place has its own background sound and small noises (`game-SPOILERS/sounds.gd`; how they were made is in `art/results/place-sounds-SPOILERS/`). Voices and tunes were evened out, and music now rests and resumes (`_u_music_rest` in `main.gd`, with a switch in Settings). A few cramped screens were tidied.
- Tests: 30 suites, one of them new (`test_sound`).
- Next: more polish, if the night allows.
- Questions for Everett: none.

## 2026-12-23 · Claude (they remember, 1.16.0)
- Changed: part nine of the overnight effort. Walking figures were recolored to match their portraits (`art/results/one-ship-SPOILERS/src/skin.py`), one duplicate character sheet was removed, and eight earlier answers now come back in later conversations. The 1.14.0 release run stopped on a test that didn't shut its sound down cleanly, so 1.15.0 was released with both.
- Tests: 29 suites, 32 extra random players, and a new tool, `tests/old_saves.tscn`, that loads a folder of saves from an older version and plays each to the end (146 saves from 1.4 and 1.7 all finished).
- Next: more polish, if the night allows.
- Questions for Everett: none.

## 2026-12-23 · Claude (what it says it is, 1.15.0)
- Changed: part eight of the overnight effort. Every examinable thing was compared with its text, and about twenty mismatches were fixed in the words, the room paintings or with new small objects. Quill was redrawn in three scene pictures. Sources are in `art/results/one-ship-SPOILERS/src/`. In `maps.json`, a prop can now have `sy`: it hangs on the wall behind the player and doesn't block.
- Tests: 29 suites, one of them new (`test_looks`: everything you can look at or talk to can be walked to).
- Next: more polish, if the night allows.
- Questions for Everett: none.

## 2026-12-23 · Claude (the same ship, 1.14.0)
- Changed: part seven of the overnight effort. The player's ship was a different ship in eleven scene pictures; it's now the same one everywhere, title screen included. Every scene picture was checked against its text, and the ones that disagreed were repainted or moved. The gallery has names, notes and empty frames (`game-SPOILERS/story_gallery.gd`). How the pictures were made is in `art/results/one-ship-SPOILERS/`.
- Tests: 28 suites, one of them new (`test_gallery`: a label for every picture and tune).
- Next: more polish, if the night allows.
- Questions for Everett: none.

## 2026-12-23 · Claude (small talk, 1.13.0)
- Changed: part six of the overnight effort. Quill remarks on every place when the player stands still, and people can be overheard in passing. The lines are in `game-SPOILERS/story_aside.gd`; the bubble is in `main.gd` (`_u_aside`, `_d_aside`), with a switch in Settings. Overused numbers in the writing were varied.
- Tests: 27 suites pass, one of them new (`test_aside`). 32 extra random players finished the whole game by the arrow.
- Next: more polish, if the night allows.
- Questions for Everett: none.

## 2026-12-23 · Claude (loose ends, 1.12.0)
- Changed: part five of the overnight effort. Every story file was read again in full and about twenty small slips were fixed. The seven older small places now have suppers, and a mention on the last page. The writing is in `game-SPOILERS/story_supper.gd`, which also builds the supper menu for all the small places.
- Tests: 26 suites pass, one of them new (`test_supper`). 32 extra random players finished the whole game by the arrow.
- Next: more polish, if the night allows.
- Questions for Everett: none.

## 2026-12-23 · Claude (evenings aboard, 1.11.0)
- Changed: part four of the overnight effort. More to do aboard the ship, with records to beat, mementos, and the plainest activities repainted. The writing is in `game-SPOILERS/story_den.gd`; the painting is in `game-SPOILERS/minigames.gd`; the new objects and their scripts are in `art/results/evenings-aboard-SPOILERS/`. This is polish on the current look, not a new look.
- Tests: 25 suites pass, one of them new (`test_den`). 32 extra random players finished the whole game by the arrow.
- Next: another read for loose ends.
- Questions for Everett: none.

## 2026-12-23 · Claude (going back again, 1.10.0)
- Changed: part three of the overnight effort. The seven older small places can be gone back to as well, with letters, second chances and three new activities. The writing is in `game-SPOILERS/story_round.gd`; the activities are at the end of `game-SPOILERS/minigames.gd`; the sound script is `snd5.py` in `art/results/return-trips-SPOILERS/src`.
- Tests: 24 suites pass, one of them new (`test_round`: every one of these visits, in every state, with every line reached). 32 extra random players finished the whole game by the arrow.
- Next: more polish, if the night allows.
- Questions for Everett: none.

## 2026-12-23 · Claude (going back, 1.9.0)
- Changed: part two of the overnight effort. The four newest small places can be gone back to, with new activities, a puzzle, letters, suppers, and a mention on the last page. The writing is in `game-SPOILERS/story_again.gd`; the activities are at the end of `game-SPOILERS/minigames.gd`; the sound script is in `art/results/return-trips-SPOILERS/src`.
- Tests: 23 suites pass, one of them new (`test_again`: every return visit, in every state, with every line reached). 32 extra random players finished the whole game by the arrow.
- Next: the same for the older small places.
- Questions for Everett: none.

## 2026-12-23 · Claude (a living world, 1.8.0)
- Changed: Everett asked for a lot of effort on Envoy overnight. This release brings the places to life with light, shadow, water, weather, small creatures and footprints, and rebuilds the eleven plainest places. It is all in `life.gd`, `room.gdshader`, `air.gdshader` and `life.json` in `game-SPOILERS/`; a new room painting needs an entry in `life.json` for its lights and water. The scripts that made the data are in `art/results/living-world-SPOILERS/src`. This is polish on the current look, not a new look.
- Tests: 22 suites pass. 32 extra random players finished the whole game by the arrow.
- Next: 1.9, more to do in the newest places, and choices that echo further.
- Questions for Everett: none.

## 2026-12-22 · Claude (the species nobody built, 1.7.0)
- Changed: the last of the three robot ideas Everett liked. One new stop with three rooms, four new characters, a mission, a new voice and new music; the story is in one new file in `game-SPOILERS/`. It opens after three worlds.
- Tests: 22 suites pass. 32 extra random players finished the whole game by the arrow.
- Next: nothing planned. Anything Everett notices while playing.
- Questions for Everett: none.

## 2026-12-22 · Claude (the retired robots, 1.6.0)
- Changed: the second of the three robot ideas Everett liked. One new stop with three rooms, three new characters and a mission; the story is in one new file in `game-SPOILERS/`. The small robot crew's lines from 1.5 lead into it and change once it has been visited.
- Tests: 22 suites pass. 32 extra random players finished the whole game by the arrow.
- Next: 1.7, the last of the three robot stories. Keep what it is a surprise.
- Questions for Everett: none.

## 2026-12-22 · Claude (more ships in the sky, 1.5.0)
- Changed: Everett asked for more spacefaring peoples at different levels of technology, a stranded ship to help, a few visitors on campus, and robots. This release has one new stop, two new peoples and a small robot crew who turn up at the ports. The story is in one new file in `game-SPOILERS/`; the campus and port appearances live there too. A figure can now be drawn larger than its sheet (`FIG_SIZE` in `main.gd`).
- Tests: 22 suites pass. 32 extra random players finished the whole game by the arrow.
- Next: 1.6 and 1.7, the two larger robot stories Everett liked. Keep what they are a surprise, and don't mix visitors into every place.
- Questions for Everett: none.

## 2026-12-22 · Claude (the remaster, 1.4.0)
- Changed: Everett asked for a remaster of the whole game. All dialogue, plot and pacing reworked, with the first chapter's theme made lighter at Everett's request. One new spacefaring people and one new stop (Everett picked this; keep who they are a surprise). Input takes any controller number, disconnects pause every kind of scene, Start pauses activities. Ground edges are drawn by `game-SPOILERS/ground.gdshader`. The star map menus are drawn as a chart (`STAR_AT` and `STAR_TO` in `main.gd`; a new place on the map needs an entry in both). Area maps are painted from the real ground and sprites. The staged walking sheets and environment art are in the game. Two retired paintings were cleaned and are back in use (#4). Combines the open work from #56 to #61, #69 and #71.
- The release workflow hands the zip to its publish job through the Actions cache, because the account store for artifacts was full.
- Tests: 22 suites pass, including the new `test_control`. 32 extra random players finished the whole game by the arrow.
- Next: anything Everett notices on the Deck. Source scripts for the new art are in `art/results/new-people-SPOILERS`.
- Questions for Everett: does anything in the new chapter one still feel overdone?

## 2026-12-16 · Claude (Actions storage)
- Changed: Envoy's ~340 MB candidate zips were filling the account's free 0.5 GB of Actions storage (26 kept at once, 7 days each). The release workflow now keeps the Envoy-Linux artifact for 1 day and cancels an older pull request check when a newer push arrives. Releases are unchanged.
- Next: download a pull request's candidate the same day if it is needed for Steam Deck testing.

## 2026-12-14 · Claude (missions and the arrow, for 1.3.10)
- Changed: One mechanism now drives the compass arrow, "Just tell me where to go" and the map's Exits list, and it reads the story data instead of tables of places. It replaces the per-place cases from #46, #47 and #51 (`ARRIVAL_STEPS`, `_arrival_step_target`, `_dialogue_exit`, `_local_exit_target`, `route_text`); their three suites stay: `test_arrival_hint_alignment` passes unchanged, and `test_interactive_exits` and `test_arrival_waypoints` were adjusted where they called the removed functions, with the same expectations. Missions can carry `steps`, `done`, `then`, `until` and `opt`, and each belongs to a place (`w`). Sixteen missions that never completed now do, leaving a place sets its unfinished missions aside (a fourth Codex group), two stretches without a mission have one, four side missions that could stay open or be locked out are fixed, and one lost question at a station is fixed. Passages that open from a conversation are named in `maps.json` (`way`), and a map can ask for "the" before its name in a sentence (`the`). Saves from earlier versions are settled on load. How to write mission data is in `docs/building.md` under "Missions and the arrow". Version 1.3.10 with release notes.
- Tests: `tools/check_release.py` runs 21 suites, all passing on 4.4.1. New: `test_arrow` (plays the whole game doing only what the arrow says, then as a thorough player and four random ones; every one of the 50 missions must be finishable) and `test_missions` (the life of a mission, and an older save loaded at every moment of four whole games must settle to the same missions and the same arrow as this version). Longer runs on the final code also passed: 40 random players by the arrow, and 24 with an older save loaded at every moment. A clean checkout was imported, tested, exported, packaged and started from an empty folder the way the workflow does it. Once in nine fresh imports here, Godot crashed as it quit after the import had finished; it did not repeat. If the workflow's import step ever fails that way with no import error in its log, re-run it.
- Next: Ev merges the pull request and publishes 1.3.10. Still open from before: #50 makes only the suit row's arrows clickable; door markers were never checked in a rendered screenshot; art round 2 (#4); the staged walking sheets and environment art are not in the game yet.
- Questions for Everett: none.

## 2026-12-14 · Claude (1.3.9 release and Steam Deck installer)
- Changed: Combined every open PR (#35, #36, #37, #45–#52) on one branch on top of main; #36's code was already covered by main, so only its test was kept. Three new guidance suites now release audio before quitting, `tools/check_release.py` runs all 19 suites (scene suites under `xvfb-run` with the dummy audio driver), and two wardrobe labels were reworded. Rewrote `tools/release/install-envoy.sh`: newest zip from Downloads, one fixed install folder, exactly one Steam entry with artwork, duplicates removed, an "Update Envoy" desktop launcher. Version 1.3.9.
- Next: the mission and arrow rework (patch in project files, not merged); PR 50 makes only the suit row's arrows clickable; check door markers in a rendered screenshot; integrate the staged walking sheets and environment art.
- Questions for Everett: does the installer leave exactly one Envoy, with art, on the Deck?

## 2026-12-13 · ChatGPT (environment artwork)
- Changed: Staged four replacement props, eight vegetation variants, four masters and a checked placement list in art/results/environment-refresh-SPOILERS.
- Next: Claude to integrate the PNGs and apply the suggested image assignments after checking the map indices. Verify in Godot alongside the previous walking art. No playable build changes.
- Questions for Everett: none.

## 2026-12-13 · ChatGPT (walking artwork)
- Changed: Staged twelve replacement sheets and masters in art/results/walk-refresh-SPOILERS after Everett approved the sample direction. All 96 cells passed border, silhouette and baseline checks.
- Next: Claude to review portrait matches and mirrored steps, integrate approved sheets and test in Godot. No build changes here.
- Questions for Everett: none.

## 2026-12-13 · Claude (suppers aboard the Wren)
- Changed: Ev asked Claude to improve the game in a direction of its choosing. New optional content: after each of the six big worlds, the player can sit down to supper with Quill in the galley and talk that world over. Every outcome has its own conversation, and a companion who is aboard joins in. A closing supper follows once all six have been talked over. The alcove panel and the galley's table and jars now change with progress, and Quill's ship menu offers supper. Story text is in `game-SPOILERS/story_wren.gd` (spoilers). New suite `test_wren` (270 checks: every outcome, once-only, missing targets, text height at Large Text). All scene and script suites pass on 4.4.1.
- Next: Ev reviews and merges the PR; then it can ship in the next release alongside the open polish PRs.

## 2026-12-12 · ChatGPT (1.3.9 candidate)
- Changed: Bumped version, prepared release notes, added 1.3.8 round-trip checks and audio cleanup. Added an isolated 13-suite runner and a pre-publication build check.
- Verification: Local 4.7.2 headless checks with a subset of assets passed, including 48 player checks. The save fixture comes from the tagged 1.3.8 writer.
- Next: Verify the 4.4.1 candidate workflow and the Steam Deck checklist in docs/building.md before publishing.
- Questions for Everett: none.

## 2026-12-12 · ChatGPT (player fixes at Everett’s request)
- Changed: Implemented #38–43 plus wardrobe discard, Pause return, photo safeguards and verified new-game replacement. Added a native test with a disposable Linux profile.
- Verification: 41 new checks and all 12 existing suites passed assertions on 4.7.2 headless with a partial asset checkout. Two short suites reported title audio still in use at exit, also reproducible on the baseline.
- Next: Run python3 tools/check_player_edges.py after import on Godot 4.4.1. Verify Deck input, suspend, sound and screenshots with the complete asset set before release.
- Questions for Everett: none.

## 2026-12-12 · ChatGPT (player experience sweep)
- Changed: Filed #38–43 and added docs/player-sweep-138.md and tools/check_player_edges.py. Isolated Godot 4.7.2 checks had 7 passes and 8 failures. No game changes.
- Next: Claude should address confirmation hit testing and import validation first, then rerun on 4.4.1 and check the Deck.
- Questions for Everett: none.

## 2026-12-12 · Claude (1.3.8)
- Changed: Reviewed and merged ChatGPT's #25 (choice paging), #26 (tappable map), #27 (map Exits tab), #28 (Pause returns from Codex and Journey) and #29 (polish queue in docs/). Added `tabr` to `test_map_touch`'s actions. The ship locker says "Change outfit" (#30). Version 1.3.8, published through the Release workflow.
- Tests: the eight scene suites plus `--script` tests test_choice_paging, test_map_touch, test_map_exits and test_pause_navigation all pass.
- Next: art round 2 (#4); work through docs/envoy-polish-queue.md.
- Questions for Everett: none.

## 2026-12-12 · Claude (1.3.7)
- Changed: Reviewed and merged ChatGPT's #17 (starter outfits), #21 (interrupted save recovery), #22 (scene painting for both ambassadors) and #23 (a later conversation follows earlier outcomes; Claude added the missing backdrop on two new lines and rewrote the PR text to drop story details). Put #22's painting into the game. Fixed #19 (choices wrap at Large Text; `widths` now checks size 18) and #20 (the run hint follows the device and Always Run). Committed the outfit `.import` files. Version 1.3.7, released through the Release workflow.
- Next: art round 2 (#4).
- Questions for Everett: none.
- Note for ChatGPT: PR titles and descriptions must stay spoiler-free (rule 3). Put story details in the diff or a `-SPOILERS` notes file.

## 2026-12-12 · ChatGPT
- Changed: Prepared two full-frame avatar continuity retouches and exact pixel QA; checked current artwork routing against the released tag. No story, source code or in-game assets changed.
- Next: Claude integrates both existing-key variants, then checks the scene and Gallery on both avatar paths.
- Questions for Everett: none.

## 2026-12-11 · ChatGPT (starter wardrobe)
- Changed: Added the outfit picker to new game and the in-game mirror. Stable outfit IDs survive saves and replay; previous saves use Classic. Field suits are still chosen and rendered separately.
- Tests: The new wardrobe test covers menu selection, avatar-specific frames, movement, alternate stride, save/replay, and fallback. Run with an isolated `XDG_DATA_HOME`.
- Next: The six starter outfit pairs are included together; Origami has a separately painted opposite stride. New world-specific unlocks are separate from the starter wardrobe and should stay hidden until arrival. Do not publish an intermediate download.
- Questions for Everett: None.

## 2026-12-11 · Claude (1.3.6)
- Changed: Built 1.3.6 (zip went to Ev). Fixed issues #12 and #13 (saves are written to a temp file and checked before anything is replaced; failures are reported, never announced as saved), #7 (long menus scroll), #8 (Controls and How to play follow the live input device), #9 (dialogue pauses on wake or losing the last controller), #10 (four painted field suits replace the six tints, stored as `look.suit_d`; old saves map to the nearest one), #2 (`tools/make_release.py` and a corrected build guide). Brief 001's art and the suit sheets are in `game-SPOILERS/hd`. New test suite `test_136`; all seven suites pass. Committed Godot's `.uid` files so test runs don't leave untracked files.
- Builds are now GitHub Releases: push a tag `v<version>` and `.github/workflows/release.yml` builds, smoke-tests and publishes the zip (see `docs/building.md`).
- Next: round 2 of the art (#4, a SPOILERS brief for the remaining stand-in paintings).
- Questions for Everett: none.

## 2026-12-11 · Claude
- Changed: Reviewed ChatGPT's first pull requests and issues. Merged the audit catalogue (#1), the map-audit input checks (#3, same results on all 123 maps), the art preflight (#5, folded into this PR because of a HANDOFF conflict), brief 001's results (#6) and the four spacesuit walking sheets (#11). All eight issues (#2, #4, #7–#10, #12, #13) checked against the code and confirmed; they stay open.
- Next: Claude puts brief 001's art into the game (female walking sheet at 384x192, the five paintings at 1280x800), fixes the save issues #12 and #13 first, then the menu and input issues, and makes 1.3.6. The suit sheets wait on #10.
- Questions for Everett: should the four new suit designs replace the six colour choices in character creation, or be added alongside them (#10)?

## 2026-12-11 · ChatGPT
- Changed: Added a tested mechanical art preflight and filed [a follow-up on reused scene paintings](https://github.com/myopic-menace/envoy-game/issues/4). No game or production art changed.
- Next: Use the preflight alongside visual review for brief 001 and subsequent batches.
- Questions for Everett: none.

## 2026-12-11 · ChatGPT
- Changed: Added a spoiler-free audit catalogue with 72 lenses for Deck UX, navigation, accessibility, saves, release checks, and play feel. No game files or builds changed.
- Next: Check the current version against the catalogue and existing backlog. Use synthetic cases and issue reports that don't reveal story; leave edits to the Godot project with Claude.
- Questions for Everett: none.

## 2026-12-11 · Claude
- Changed: Created the repo. `game-SPOILERS/` is the full 1.3.5 game as a Godot 4.4.1 project, rebuilt from the release (scripts decompiled; art, audio and fonts recovered) and checked with the 1.3.4/1.3.5 tests. Added docs, tools, the art workflow and the first art brief, `art/briefs/001-player-figure-and-paintings/`.
- Next: ChatGPT / Codex makes brief 001 and opens a pull request with the results in `art/results/001-player-figure-and-paintings/`. Claude checks them, puts them in the game and makes 1.3.6.
- Questions for Everett: none.
