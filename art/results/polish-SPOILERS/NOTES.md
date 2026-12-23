# Polish pass for 1.20.0 (SPOILERS)

Made by Claude, straight into the game. No image generator.

- `src/figures.py`: doubles a walking sheet with the open Real-ESRGAN model (through pip `ncnn`; the model files come from the project's v0.2.5.0 release on GitHub). It works cell by cell, keeps the sheet's own colours, and sharpens the outline separately. `python figures.py <outdir> <sheets>`.
- `src/dress.py`: the eight plainest rooms again, furnished and lit: `lead`, `table`, `tail`, `lock`, `round`, `heart`, `parlour`, `works`. It builds on the scripts in `nobody-built-SPOILERS/src`; put them in one folder. `python dress.py <room> 40 out.png`, then `post.py out.png room.jpg room`. The beads in the first three are not lamps, on purpose: that ship shows no lights. It prints a RECT line for each plant; those are in the room's `rects` in `maps.json`.
- `src/glass.py`: the black glass ground texture, made with numpy.

The scripts write to `/tmp/work`; change the paths first.
