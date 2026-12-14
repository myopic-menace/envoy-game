# Environment artwork

Everett requested four replacements and two alternates for each of four repeated vegetation sprites. Files are staged for integration against 5e4ea88de2efe2571a8225feb8a3dc2ea2534902. No runtime changes.

| PNG stem | Pixels | Source sheet | Use |
|---|---|---|---|
| moss_pine_a | 137 × 240 | pines | Replace same name |
| moss_pine_b | 128 × 240 | pines | Replace same name |
| alpine_shrub_b | 144 × 141 | props | Replace same name |
| stone_bench | 154 × 70 | props | Replace same name |
| tree_cypress_b | 33 × 163 | garden | Add variant |
| tree_cypress_c | 33 × 163 | garden | Add variant |
| hedge_b | 96 × 33 | garden | Add variant |
| hedge_c | 96 × 33 | garden | Add variant |
| tree_flowering_b | 136 × 173 | grove | Add variant |
| tree_flowering_c | 136 × 173 | grove | Add variant |
| tree_olive_b | 161 × 154 | grove | Add variant |
| tree_olive_c | 161 × 154 | grove | Add variant |

Masters in originals have generated transparency. Each sprite was cropped separately using the 33% alpha bounds after a 15–95% alpha adjustment, fitted to the existing canvas with Lanczos and lightly sharpened. The shrub is deliberately taller than the first shrub to fit the existing second slot. All 12 RGBA sprites have one connected silhouette at alpha above 127. Reviewed at native and half scale. No Godot run.

## Integration

1. Copy only the 12 top-level PNGs to game-SPOILERS/hd/spr. Register the eight new paths alongside the base sprites in manifest.json and reimport.
2. Use placements.csv with game-SPOILERS/maps.json at maps.campus.sprites. Each sprite_index is zero-based. Check original img, x and y before applying proposed to img alone. Reconcile any drift before changing a row. Preserve the other fields, including sy, dimensions and layer. The four direct replacements use their existing keys and need no remapping.
3. The 937 rows keep 316 originals and change 621. Each nearest same-species neighbor by horizontal center and sy gets a different image, with ties resolved by array order. Check dense rows, hedge joins, root positions and walkable edges in Godot before release.

| Base | Original | B | C |
|---|---:|---:|---:|
| tree_cypress | 113 | 115 | 111 |
| tree_flowering | 105 | 105 | 104 |
| tree_olive | 51 | 48 | 49 |
| hedge | 47 | 44 | 45 |
