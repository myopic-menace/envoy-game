# Starting wardrobe: art and implementation handoff

Everett personally reviewed and approved both concept boards, showing **Daybreak, Fieldnote, Blue Hour, Origami, Black Iris, and Ivory Mantle** on both protagonists. He also reviewed the Origami scale proof and asked to carry the work into GitHub. Approval covers the visual direction, not unreviewed final walking animations, code, or a release.

## Assets
- [Board I](concepts/starting-wardrobe.png) and [Board II](concepts/starting-wardrobe-ii.png): the exact approved visual references. Do not pack these into the game.
- [Origami scale check](origami/scale-check.png): static comparison with the current sprites. The broad diagonal cream wrap still reads at the nominal 56 px draw size on light and dark backgrounds.
- [Protagonist A](origami/origami_m.png) and [Protagonist B](origami/origami_f.png): working PNG prototypes, 384×192 RGBA. Columns front/left/right/back; rows idle/stride; 96×96 cells. Together they are 147,359 bytes before export. The other five currently have concept art only.

## Integrate in this order
1. Start with Origami as a reversible, development-only option. Keep the default protagonist art untouched and do not route outfits through the separate spacesuit selection. Register all four direction frames to the character foot anchor before enabling the option.
2. Check the wrap seam during play, not just on the stills. The current draw path mirrors alternate front/back strides; that can make the seam jump to the opposite shoulder. Preserve the same side with a separately authored stride (preferred), or a tested animation treatment. Verify front/back as well as both profiles and idle-to-walk transitions.
3. Store a stable outfit ID, with a safe original-clothes fallback for old saves or unknown IDs; guard the wardrobe when a spacesuit is required. Keep cosmetics separate from gameplay progression and avoid swapping custom outfits into authored scenes until those scenes are reviewed.
4. Start with a small selection at character creation; add a new local look for both protagonists on first arrival at each new world. Do not expose the locked destination or its artwork ahead of time. A wardrobe menu should use the same selection state and remain usable by controller.
5. Before making all six playable, check one pilot on both protagonists through save/load, chapter replay, returning from suit-required gameplay, four-direction movement and controller navigation. Then build and compare the real export size with and without the outfit assets. Use isolated test saves.

No runtime code, existing artwork, or save files changed in this handoff. Static readability and atlas layout were reviewed; the actual game walk loop still needs testing.
