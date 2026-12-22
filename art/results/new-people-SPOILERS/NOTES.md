# New people and their stop (1.4.0)

Made by Claude for 1.4.0, straight into the game. The finished pictures are in `game-SPOILERS/hd/` (`scene/`, `room/`, `face/`, `figs/`, `spr/`), so they are not copied here.

`src/` holds the Blender scripts (Cycles, using the `bpy` Python package from pip) that made them:

- `kit.py`: materials, lights, camera and render settings. Lamp spheres are hidden from the camera, or they show as flat discs on the floors.
- `head.py`, `body.py`, `fig.py`: portraits and the standing figures.
- `ship.py`, `rooms.py`: the ships and the three rooms.
- `post.py`: colour, glow and resizing to the game's sizes.
- `clean_scenes.py` (OpenCV, not Blender): took the out-of-place human figures out of `oum_arrival` and `lowtide_night`, so both are distinct scenes again instead of standing in as `far_pool` (issue #4). It reads the paintings as they were before commit "polish: star chart, painted area maps..."; take those from git to run it again.

The scripts write to `/tmp/work`; change the paths at the top of each before running.
