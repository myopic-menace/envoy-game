# Clinker: art and music for 1.7.0 (SPOILERS)

All made by Claude in Blender (pip `bpy`), no image generator.

- `src/clinker.py`: rooms `room_plain`, `room_hollow`, `room_field`; scenes `scene_storm`, `scene_field`, `scene_oh`; characters `luckily`, `onlyjust`, `wellk`, `newone`. The stepped crystals are modelled on bismuth. It builds on the other modules in `src`.
- `src/post.py`: the paint finish and the sizes the game expects.
- `src/snd3.py`: the voice `voice_e.wav` and the music `audio/clinker.ogg`. The tune has two notes and a gap; the third note arrives in the last part.

Use: `python clinker.py p <who> out.png <samples> <size>` for a portrait, `s <who> out.png <cell>` for a walking sheet, `<room or scene> <samples> out.png` for the rest.
