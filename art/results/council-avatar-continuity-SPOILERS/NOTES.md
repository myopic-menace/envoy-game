# Scene art continuity handoff (SPOILERS)

## Verified behavior

- Source frame on main `d98b864`: `game-SPOILERS/hd/scene/oum_council.jpg` (blob `90f4b90748ca022ca47b4de3469fe3ea2a8a7dd9`). The unrecognized male figure is the player's representative: `story_oum.gd` asks the player to present observations and advise the same council. The current `oum_council_f.jpg` crops that figure out as well as part of the seated local council. This is not a scene with multiple human dignitaries.
- Separate report: the legacy human-to-human parcel-exchange painting is `oum_arrival.jpg`. It is still packaged, but both current main and the official `v1.3.6` tag resolve that key to `far_pool` before rendering or unlocking it. `_load_gallery()` strips the literal legacy ID. The current direct story reference is a return illustration in `story_after.gd`. Do not remove the legacy file or rewire this alias in this PR; #4 is still the separate dedicated-background follow-up.

## Output and QA

| Output | Purpose | Changed RGB pixels |
| --- | --- | ---: |
| `oum_council.png` | Male/default; swept auburn hair and round wire glasses, same pose and attire | 5,293 |
| `oum_council_f.png` | Female; approved portrait identity and long dark wavy hair, full original composition with all local councillors restored relative to the old crop | 11,189 |

Both files are opaque RGB PNG, 1280×800. Native image edits were generated from the same character-region crop of the original scene (two approved avatar portraits as identity references). Clean retouches were resampled and feather-composited on the unchanged original decoded frame; per-pixel checks found zero out-of-stencil changes. No face/species, architecture, terrain or props outside each localized edit were intentionally changed. Both outputs were visually checked together at local edit resolution. Raw 1024×1536 generated crops are provided for provenance, not intended as runtime textures.

### Integration

1. Export at the existing runtime JPEG quality to `game-SPOILERS/hd/scene/oum_council.jpg` and `oum_council_f.jpg`. Keep names and Godot imports so saved Gallery records and the default/`_f` scene resolver continue working; there is no need to introduce a new `_m` key.
2. Reimport and verify both selections in the same dialogue scene and when unlocked in Gallery. This PR does not move art into the game or claim a gameplay test. The existing formal coat remains a scene costume, not a dynamic outfit render.
