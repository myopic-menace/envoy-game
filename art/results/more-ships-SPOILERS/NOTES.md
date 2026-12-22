# The second set of new people and their stop (1.5.0)

Made by Claude for 1.5.0, straight into the game. The finished pictures are in `game-SPOILERS/hd/` (`scene/reach_*`, `room/reach_*`, `face/` and `figs/` as `hadal_*`, `tug_*` and `wick`), and the sounds in `game-SPOILERS/audio/` (`reach.ogg`, `voice_b`, `voice_m`, `voice_l`).

- `src/crew.py`: the eight characters. `p <who> <out> <samples> <px>` renders a portrait, `s <who> <out> <height>` a walking sheet.
- `src/reach.py`: the three rooms and four scenes. `<room or scene name> <samples> <out>`.
- `src/sound.py`: the music and the three voices, made with numpy.

They use `kit.py`, `rooms.py`, `head.py` and `post.py` from `art/results/new-people-SPOILERS/src`; put them all in one folder. The scripts write to `/tmp/work`; change the paths first. The glow round `figs/wick.png` was added to its sheet afterwards with Pillow.
