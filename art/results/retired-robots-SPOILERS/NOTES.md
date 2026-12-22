# Weekend: art and music for 1.6.0 (SPOILERS)

All made by Claude in Blender (pip `bpy`), no image generator.

- `src/town.py`: rooms `room_green`, `room_parlour`, `room_works`; scenes `scene_town`, `scene_dusk`, `scene_band`; characters `doris`, `monday`, `nineteen`. It builds on the other modules in `src`.
- `src/post.py`: the paint finish and the sizes the game expects.
- `src/snd2.py`: the town's waltz, `audio/weekend.ogg`.

Use: `python town.py p <who> out.png <samples> <size>` for a portrait, `s <who> out.png <cell>` for a walking sheet, `<room or scene> <samples> out.png` for the rest.
