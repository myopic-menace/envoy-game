# Envoy spacesuit walking sheets

## Visual approval

Ev reviewed the **refined A–D concept board** and the **game-size comparison** in ChatGPT before production and directly approved all four visual directions: “I like all of those. That looks perfect.” He then requested all four walking sheets. This is approval of the visual designs; the production frames have not been approved through an in-game playtest.

| ID | Design | Asset stem |
| --- | --- | --- |
| A | Moonstone, ivory and plum | `suit_moonstone` |
| B | Blue Hour, slate blue and pearl | `suit_blue_hour` |
| C | Juniper, green and limestone | `suit_juniper` |
| D | Garnet Dust, mauve and garnet | `suit_garnet_dust` |

The master PNGs are 1024×512 RGBA with eight 256×256 cells; `runtime/` contains their corresponding 384×192, 96×96-cell derivatives. Both rows use front, left, right, then back; the top row stands and the bottom row is mid-stride. `originals/` contains the selected unregistered image-generation output. `approved-concepts.jpg` is a reference copy of the signed-off board, not an in-game asset.

## Integration

Track suit-selection behavior in #10. The released code tints a shared sheet for the creator but draws the default sheet in gameplay. Wire each design to the same underlying selection for both preview and play; these four designs are **not** a drop-in replacement for six legacy palette indices. Use stable IDs and an explicit fallback or migration, or a separate style selector. Do not retint art with baked-in approved colors. Verify front/left/right/back and the stand-to-step change, plus alternating front/back strides: Garnet Dust's collar and clasp are intentionally asymmetric, so check that mirroring does not visibly move them between shoulders. No gameplay implementation or builds are changed in this art handoff.

## Verification

The sheets were checked for true transparency, eight nonempty and unclipped cells, aligned foot baselines, distinct profile directions, and consistency between standing and stride at actual sprite size. Source frames were generated with the built-in image tool from the approved individual concept and the existing game sheet as a pose guide, then uniformly scaled and registered by cell. No Godot playtest or real-device validation was performed.
