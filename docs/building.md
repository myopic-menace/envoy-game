# Building and testing Envoy (spoiler-free)

`game-SPOILERS/` is a plain Godot 4.4.1 project (GL Compatibility renderer). Use exactly 4.4.1.

## Run it

```
godot --headless --path game-SPOILERS --import     # first time, or after adding art: builds the .godot/ cache
godot --path game-SPOILERS                         # play
```

## Release checks

After import on Linux, run `python3 tools/check_release.py` from the repository root with Godot 4.4.1 on PATH or set GODOT to its absolute path. This runs every suite (45) with separate disposable profiles. Without a screen, `tests.gd` sizes the window to the Deck's 1280 x 800 so text-fit checks measure correctly. `python3 tools/check_layout.py` then walks every screen, line and small game in both text sizes and both reading fonts, and lists words that are cut short, on top of each other, or too near an edge. Use the first runner for save tests because some suites erase test slots. Scene tests use a fixed 60 Hz simulation for scripted button timing. The player suite loads a synthetic save made with the v1.3.8 writer, saves again and checks progress and replay history.

Pull requests changing the game, tools or release workflow build a candidate using the complete repository. The workflow checks import logs, runs the suites, exports and launches the packaged game from a fresh folder. Download the Envoy-Linux artifact within a day for hardware testing (it is kept for one day to save Actions storage; if the account's storage is full the check still passes, without a download). Pull requests cannot publish a release.

Before publishing, check the candidate on Steam Deck using a disposable profile.

1. Copy a backed-up 1.3.8 slot and its chapter files into the test profile. Continue, save, restart and verify position, clothing, log and replay.
2. Highlight Yes on a disposable slot, tap No near each edge and verify no replacement. Check both Map tabs and Photo return to Pause.
3. Suspend during Auto dialogue and resume. Verify the same page is paused and no choice was made.
4. Mute Music during a transition, switch tracks twice, then unmute. Check voice and effects remain audible.
5. Take two photos in quick succession and verify both PNGs in Pictures/Envoy.

## Individual tests

Each test is a scene in `game-SPOILERS/tests/` whose script extends `main.gd`. Run headless under a virtual display:

```
ENVOY_TEST=1 xvfb-run -a godot --path game-SPOILERS res://tests/test_135.tscn
```

`tests/old_saves.tscn` is a tool, not a suite: `ENVOY_OLD_SAVES=/folder` loads every save in the folder and plays it to the end.

Suites: `test_135`, `test_135b`, `widths` (every choice fits the 530 px box), `test_134`, `test_rv`, `test_rv2`, `test_again` and `test_round` (return visits to the newest and the older small places), `test_den` (evenings aboard), `test_aside` (what Quill says when you stand still), `test_gallery` (a label for every picture and tune), `test_looks` (everything you can look at or talk to can be walked to), `test_sound` (nothing louder than the rest, and music that rests), `test_136` (saves, menus, suits), `test_wren` and `test_supper` (galley suppers), `test_try` (guesses, tests and being shown), `test_log` (Quill's log: a script test), `test_control` (controllers, pausing and going back), `test_arrow` and `test_missions` (see "Missions and the arrow" below). `test_wardrobe` is a scene too. Script tests run as `godot --headless --path game-SPOILERS --script tests/<name>.gd`: `test_choice_paging`, `test_map_touch`, `test_map_exits`, `test_pause_navigation`, `test_player_edges`, `test_door_cues`, `test_save_generation_validation`, `test_interactive_exits`, `test_arrival_hint_alignment`, `test_arrival_waypoints`. Each ends with `DONE fails=0` (`WIDTH DONE bad=0` for widths). The player suite also runs independently via `python3 tools/check_player_edges.py`.

Testing tips: in dialogue tests set `choice_t = 0` before confirming a choice; a `!warp` takes a few hundred frames; `test_135b` sets `fx_off = false` to test fades.

## Missions and the arrow

The compass arrow, "Just tell me where to go" and the map's Exits list come from one mechanism in `main.gd` (the block headed "guidance"). It reads the story data, so a new place or mission needs data, never a special case in the engine:

- A mission is a dictionary in a story file's `missions()`. Besides `title` and `text` it may carry `opt` (a side mission), `steps` (conditions to meet first, in order), `done` (a condition that completes it by itself), `then` (the mission that starts when `done` is met) and `until` (a condition after which a side mission can no longer be done). A mission with no `done` is completed by an `md:<id>` effect in the story. Each mission belongs to a place (`w`), set from the file it is in.
- The arrow works out what the tracked mission needs next, finds everything in the world whose conversation can bring that about in the state the game is in, and routes there through doors and through any conversation that ends by taking you somewhere. A mission whose next need is not listed as a step can leave the arrow guessing, and `test_arrow` fails when that happens.
- In `maps.json`, an entity that takes you somewhere by conversation (a hatch, a ferry, a lift) has a `way` name, used in Quill's directions and in the Exits list. A map whose name wants "the" in a sentence has `"the": true`.
- A line of Quill's own marked `"urgent": true` is spoken as soon as its branch condition holds, without the player asking.
- Leaving a place completes or sets aside its missions (`_close_world`), and loading a save does the same for saves from earlier versions (`_settle_missions`).

`test_arrow` plays the whole game doing only what the arrow says, then as a thorough player and as random ones (`ENVOY_ARROW_SEEDS=40` for more of them, `ENVOY_ARROW_FIRST=17 ENVOY_ARROW_SEEDS=1` to replay the 17th alone, `ENVOY_ARROW_LOG=1` to print every move). `test_missions` covers the life of a mission and loads an older save at every moment of four whole games (`ENVOY_MISSION_SEEDS` and `ENVOY_MISSION_FIRST` work the same way). Run both after any change to the story's missions, conversations or maps.

## Make a build

The standard way is a GitHub Release, built by `.github/workflows/release.yml`:

1. Bump `VERSION` in `game-SPOILERS/main.gd` and write `docs/changelog/<version>.md` (spoiler-free: it becomes the release notes).
2. Push a tag: `git tag v<version> && git push origin v<version>`. Once the workflow is on `main`, Ev can also start it from the Actions tab with **Run workflow**.
3. The workflow downloads Godot 4.4.1 and its Linux release runner, exports the pack, packages the zip with `tools/make_release.py`, starts it from a clean folder, and publishes `Envoy-<version>-Linux.zip` on the repo's Releases page, where Ev downloads it.

To build by hand (for testing, or if Actions is unavailable):

```
godot --headless --path game-SPOILERS --export-pack Linux /tmp/envoy.pck
python3 tools/make_release.py <runner> /tmp/envoy.pck <version> /tmp/release
```

`export_presets.cfg` leaves out `tests/` and makes a pack only (`embed_pck=false`); no export templates need installing. `tools/make_release.py` embeds that pack into `<runner>`: `templates/linux_release.x86_64` from the Godot 4.4.1 export templates, or the `Envoy.x86_64` of an earlier release (its old pack is cut off first; both are the same engine). It writes `Envoy-<version>-Linux.zip` holding `Envoy/Envoy.x86_64` (self-contained), `install-envoy.sh`, `README.txt` and `steam-art/` from `tools/release/`. Smoke test: unzip it into an empty folder and run `./Envoy/Envoy.x86_64 --headless --quit-after 300`; it should exit cleanly with no "Couldn't load project data" error.

### The installer (`tools/release/install-envoy.sh`)

The desktop's "Update Envoy" asks GitHub for the newest release (no sign-in, the repo is public) and downloads it when it's newer than the installed version; an older zip in `~/Downloads` is never installed over a newer game. Updaters from before 1.29.1 overwrite themselves while they run, so the row of `#` lines ("Room") has to stay at the same byte; the release check looks.

Every run is safe to repeat. Apart from that it installs the highest-numbered `Envoy-<version>-Linux.zip` in `~/Downloads` (or the unzipped folder it runs from, or a zip or folder given as an argument) into one fixed folder, `~/Games/Envoy` (Flatpak Steam: `~/.var/app/com.valvesoftware.Steam/Envoy`), and copies itself there as `update-envoy.sh` with an "Update Envoy" launcher on the desktop and in the app menu. It then closes Steam if it is running, edits `userdata/<account>/config/shortcuts.vdf` so there is exactly one Envoy entry (the most recently played one is kept, so play time and controller settings stay; other Envoy entries and their artwork are removed; the old file is kept as `shortcuts.vdf.before-envoy`), writes the cover, wide cover, background and logo into `config/grid/` under that entry's id and sets its icon, and starts Steam again. Earlier installers called `steamos-add-to-steam`, which adds a new entry on every run; that was the cause of the duplicate games. `--no-steam` skips the Steam step.

Builds never go into the repo's files: they're Release assets (or go to Ev directly).

## Adding or replacing art

- Put the image at its path under `game-SPOILERS/hd/<kind>/`. Replacing a file keeps its `.import` file, so its id stays the same.
- Sizes the game expects:

| Kind | Folder | Size |
|---|---|---|
| Walking sheet | `hd/figs` | 768x384 RGBA: 4 columns (front, left, right, back) x 2 rows (standing, mid-step), 192 px cells. Tall figures 768x512 with 256 px rows. The game takes its scale from the width, so an older 384 px sheet still works |
| Portrait | `hd/face` | 352x352 JPG |
| Scene painting | `hd/scene` | 1280x800 JPG (16:10) |
| Room backdrop | `hd/room` | 1152x768 JPG, top-down, exit bottom centre |
| Ground texture | `hd/ground` | 768x768 JPG, seamless |
| Prop sprite | `hd/spr` | various, RGBA |

- Player variants: a painting `name_m` / `name_f` is picked for the male / female ambassador when it exists.
- Run `--import` again, then the tests.

## How this project was recovered

The original source machine was lost, so on 2026-12-11 the project was rebuilt from the 1.3.5 release with the scripts in `tools/`:
`pck.py` unpacks the pack from the executable, `degdc.py` turns compiled scripts back into GDScript (comments were lost), `recover/extract_art.py` + `recover/to_src.py` pull the lossless images out (PNG stays exact; paintings, portraits, rooms and textures were saved as JPG quality 92), and `recover/dump_audio_fonts.gd` + `recover/qoa2wav.py` + `recover/pk2ogg.py` rebuild the music, sounds and fonts.
