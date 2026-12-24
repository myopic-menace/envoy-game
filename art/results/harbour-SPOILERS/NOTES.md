# Harbour Street: art, sounds and music for 1.26.0 (SPOILERS)

All made by Claude in Blender (pip `bpy`) and numpy, no image generator.

- `src/listeners.py`: the people. `p <who> out.png <samples> <size>` for a portrait, `s <who> out.png 90` for a walking sheet (`tuned`, `asyou`, `meanwhile`, `crackle`).
- `src/harbour.py <name> <samples> out.png`: rooms `room_harbour_street`, `room_harbour_set`, `room_harbour_nine`; scenes `scene_harbour_moon`, `scene_harbour_quarter`, `scene_harbour_door`. The game's copies have 44 samples.
- `src/props.py <samples> <folder>`: the nine things on the noise table (`hd/spr/cue_*.png`).
- `src/post.py`: the paint finish and the sizes the game expects.
- `src/snd4.py <folder>`: the nine noises (`cue_*.wav`), the voice (`voice_d.wav`) and the tune (`harbour.ogg`). It's heard through an old wireless first, and then as it must have been in the room, and it stops a bar early.
