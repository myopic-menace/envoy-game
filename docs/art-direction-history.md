# Envoy: art pipeline and build notes (spoiler-free)

## Art direction (decided Nov 23, 2026)
- **Painted world, made by ChatGPT image generation** to Ev's direction; Claude writes the brief, Ev runs it, ChatGPT returns a zip plus STYLE_NOTES.md.
- **Earth = "futuristic and timeless":** cream/white stone, gold inlay, deep blue and teal glass, hanging gardens, flowering trees, cypress, water. Ev's five reference images (city views, assembly, library, school) set this.
- **Noctilucent Zen** (project file `Color Palette.png`): slate-teal #24354A, navy #172136, plum #302D4E; accents ice, aqua #A8E4F2, periwinkle, lavender #C4BBE8, teal, rose. Used for glass, water, holograms, twilight, the ship interior, and all game menus.
- **This look is Earth's only.** Every other world gets its own architecture, palette and species; variety is a core requirement.
- Ev reviews **trial images of things not in the game** per asset type, then production art is made unseen so he stays surprised. His own portrait is the exception.

## What ChatGPT did well / badly (batch 1)
- Excellent: portraits (1024 sq, consistent set), top-down building/prop sprites with true alpha, seamless ground textures, whole-room top-down backdrops (1536x1024, exit bottom-centre), scene paintings (1536x960).
- Unreliable: walk-cycle sheets (directions right, strides wrong). Brief 2 asks instead for 4 directions x 2 poses (standing, mid-step) per character, 1024x512, 256 px cells.
- Ev's portrait approved after revisions: happy/content, clean-shaven, roundish glasses, a bit more muscular, broader jaw, undercut, slate-blue wrap tunic under an open charcoal coat.

## Engine (Godot 4.4.1, GL Compatibility)
- Logical canvas 640x400, `canvas_items` stretch (2x on Steam Deck's 1280x800). Art is pre-sized at 2x logical so it draws 1:1.
- 1 tile = 24 logical units. Characters draw 40 units tall.
- Exteriors: ground grid of textures (lawn, marble, plaza, water, garden bed) with curbs drawn in code, plus painted sprites placed by footprint and y-sorted. Collision = tile grid + rectangles.
- Interiors: one painted backdrop (shown at 576x384), a 24x16 cell coordinate system, floor rectangles + obstacle rectangles authored by eye from a grid overlay.
- Doors trigger only when the player pushes in the door's direction while in its zone.
- Scene paintings show full-screen behind intro/ending cards and key dialogue (`"bg"` on a story node).
- Voices: a short synthesized blip per speaker, pitch per character, separate timbre for Quill; alien species will get their own timbres.
- Music: original synthesized ambient loops (title, earth, hall, ship). More per world, plus tension themes, to come.
- Tools: `tools/prep_hd.py` (converts a returned art zip), `tools/maps_hd.py` (builds maps.json + preview), tests via `ENVOY_TEST=validate|paths|move|tour`.

## Status
- Chapter One ("The Choosing") rebuilt with painted art; walking figures are still pixel placeholders from the Ninja Adventure pack.
- Brief 2 (walking figures for the whole cast, four missing portraits, Quill, field suit, optional second player) handed to Ev.
- Next: integrate figures; then the first full world (Ev to choose from the star map: Oum, Sedge, Kiln, Halcyon Deep), which needs its own art brief.
