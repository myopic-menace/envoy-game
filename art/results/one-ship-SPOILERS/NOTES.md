# One ship in every picture

The Wren was a different ship in eleven of the scene pictures. Now it is the one from the maps, the
flight activity and the hull pictures: cream hull, gold ribs, teal glass.

- `src/cut.py` cuts the flying ship out of `asteroid_run`; the landed one is `hd/spr/ship_wren.png`.
- `src/paint.py` takes the old ship out of a picture (from the pre-1.14 originals, in git history) and puts the Wren in,
  lit to match. It writes to `src/out/`. Needs numpy, scipy and OpenCV. Run it from the top of the repo.
- `src/snow.py` puts the snow into the three `sedge_source` pictures that the text describes.

Also changed: `far_pool` (the lamps are out, as the text says), `silence` (twelve buoys, not seventeen), and
`silence_asked` (new: the same view with no buoys, for the outcome where there are none).

- `src/quill.py` puts Quill in its alcove as its portrait has it (it was another robot). Quill is also redrawn in `sedge_source` and `old_shore`.
