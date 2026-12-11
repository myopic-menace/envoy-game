# Building and testing Envoy (spoiler-free)

`game-SPOILERS/` is a plain Godot 4.4.1 project (GL Compatibility renderer). Use exactly 4.4.1.

## Run it

```
godot --headless --path game-SPOILERS --import     # first time, or after adding art: builds the .godot/ cache
godot --path game-SPOILERS                         # play
```

## Tests

Each test is a scene in `game-SPOILERS/tests/` whose script extends `main.gd`. Run headless under a virtual display:

```
ENVOY_TEST=1 xvfb-run -a godot --path game-SPOILERS res://tests/test_135.tscn
```

Suites: `test_135`, `test_135b`, `widths` (every choice fits the 530 px box), `test_134`, `test_rv`, `test_rv2`, `test_136` (saves, menus, suits). Each ends with `DONE fails=0` (`WIDTH DONE bad=0` for widths). All passed on 2026-12-11 (1.3.6).

Testing tips: in dialogue tests set `choice_t = 0` before confirming a choice; a `!warp` takes a few hundred frames; `test_135b` sets `fx_off = false` to test fades.

## Make a build

```
godot --headless --path game-SPOILERS --export-pack Linux /tmp/envoy.pck
python3 tools/make_release.py <runner> /tmp/envoy.pck <version> /tmp/release
```

`export_presets.cfg` leaves out `tests/` and makes a pack only (`embed_pck=false`); no export templates are needed. `tools/make_release.py` embeds that pack into `<runner>`, which is the `Envoy.x86_64` from the last release zip (its old pack is cut off first) or any Godot 4.4.1 Linux release template. It writes `/tmp/release/Envoy-<version>-Linux.zip` holding `Envoy/Envoy.x86_64` (self-contained), `install-envoy.sh`, `README.txt` and `steam-art/` from `tools/release/`.

Before handing it over, unzip it into an empty folder and start it there, away from the source tree: `xvfb-run -a ./Envoy/Envoy.x86_64 --quit-after 600` should exit cleanly with no "Couldn't load project data" error. Bump `VERSION` in `main.gd` first. Releases go to Ev as `Envoy-<version>-Linux.zip`, never into this repo.

## Adding or replacing art

- Put the image at its path under `game-SPOILERS/hd/<kind>/`. Replacing a file keeps its `.import` file, so its id stays the same.
- Sizes the game expects:

| Kind | Folder | Size |
|---|---|---|
| Walking sheet | `hd/figs` | 384x192 RGBA: 4 columns (front, left, right, back) x 2 rows (standing, mid-step), 96 px cells. Tall figures 384x256 with 128 px rows |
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
