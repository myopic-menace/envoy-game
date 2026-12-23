# Evenings aboard (1.11.0)

Eleven new sprites for the observation room: a games table, a sideboard, and nine
keepsakes. `src/keep.py` renders them in Blender (`pip install bpy`), and
`src/post_keep.py` paints over them, trims them and saves them at size in
`game-SPOILERS/hd/spr/`. The writing is in `game-SPOILERS/story_den.gd`.

Also thirteen pictures for the activities: a pot in three states, a pan, a chopping
board, five tools and three planets. `src/kitchen.py` renders them (it borrows
`keep.py`) and `src/post_kitchen.py` paints over them. They are saved untrimmed,
because `_cput` in `minigames.gd` relies on where the tip of each tool is.
