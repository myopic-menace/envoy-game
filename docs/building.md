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

Suites: `test_135`, `test_135b`, `widths` (every choice fits the 530 px box), `test_134`, `test_rv`, `test_rv2`. Each ends with `DONE fails=0` (`WIDTH DONE bad=0` for widths). All passed on 2026-12-11.

Testing tips: in dialogue tests set `choice_t = 0` before confirming a choice; a `!warp` takes a few hundred frames; `test_135b` sets `fx_off = false` to test fades.

## Make a build

```
godot --headless --path game-SPOILERS --export-pack Linux out.pck
```

`export_presets.cfg` leaves out `tests/`. To ship, swap the changed files into the last release's `Envoy.x86_64` with `tools/repack2.py <old exe> <new exe> main.gdc=<path> ...`, or install Godot 4.4.1 export templates and export the Linux preset with the pack embedded. Releases go to Ev as `Envoy-<version>-Linux.zip`, never into this repo.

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
