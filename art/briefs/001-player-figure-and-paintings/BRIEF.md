# Brief 001: player figure and paintings (six images)

This is real game art. Gemini made a style trial from the same references and matched the game's look, so the bar is clear. Please read this whole file and look at every image in `references/` and `inputs/` before you start. General rules for all Envoy art are in `art/README.md`.

## Who the player is

The player is a human ambassador, and the player chooses male or female:

- **Male ambassador** (R1 portrait, R3 walking sheet): a man of about 30, slim, with pale skin, brown hair worn long on top and swept up, round wire glasses, clean-shaven, a warm friendly smile. Everyday clothes: an open charcoal coat over a slate-blue wrap tunic.
- **Female ambassador** (R2 portrait): a woman of about 30, with long, dark brown wavy hair, a warm smile, and the same charcoal coat and slate-blue tunic.

Several paintings in the game show a female ambassador, so players of the male ambassador get a version with that figure removed. Those versions are cropped or patched and look poor. In this batch you will **edit the existing paintings** in `inputs/` so that each player sees their own ambassador.

## Rules for every painting edit (images 2 to 6)

- **Change only what is asked.** Keep everything else in the painting the same: composition, framing, light, colours, architecture and every other character. Don't restyle it, redraw it or crop it.
- The new or changed figure must be painted in the same style, light and scale as the rest of the painting, so nobody could tell it was edited.
- Return each painting in **16:10 landscape, the same framing as the input**, at least 1280 x 800 (1536 x 960 is ideal). If your output comes in another shape, extend the edges a little with matching scenery rather than cropping into the picture, and say so in NOTES.md.

## The six images

### 1. `ev_f_walking_sheet_1024x512.png`: female ambassador walking sheet
Redraw the female ambassador's walking sheet. Ref R4 is the current sheet, and it's wrong: she is tall and slim with a small head, while everyone else in the game is a chunky painted figurine like R3 and R5. Draw her at **exactly R3's proportions** (head size, body length, leg length, shoulder width), like your own trial woman in R6, which had the proportions right.
- She must clearly be the woman in R2: long dark brown wavy hair, the same face, charcoal coat over the slate-blue tunic, dark trousers and boots.
- Layout as in R3: 1024 x 512, 4 columns x 2 rows of 256 x 256 cells. Columns from left: facing the viewer, facing left, facing right, facing away. Top row standing, bottom row mid-step.
- Feet on the same line in every cell, the figure about 230 px tall, centred in its cell.
- Real alpha transparency, with nothing faint left around the figure (as you did in trial 2).

### 2. `ceremony_m.png`: from `ceremony.png`, for the male ambassador
A woman candidate in a long cream robe stands alone on the marble floor, facing the panel, a little left of centre. Replace her with the **male ambassador** (R1) standing in the same spot, at the same size, in the same kind of long cream ceremonial robe, seen from the same angle (mostly from behind, three-quarter). Nothing else changes.

### 3. `ceremony.png`: from `ceremony.png`, for the female ambassador
The same woman candidate, but make her clearly the **female ambassador** (R2): long, dark brown wavy hair loose down her back, the same cream robe, pose, spot and size. Nothing else changes.

### 4. `sedge_arrival_m.png`: from `sedge_arrival.png`, for the male ambassador
A woman with dark hair and a teal scarf rides in the flying boat with the teal canopy, upper right. Replace her with the **male ambassador** (R1) in the same seat and pose, with his scarf blowing in the wind the same way. Keep the boat, the sky and everything else exactly as it is.

### 5. `sedge_council_m.png`: from `sedge_council.png`, for the male ambassador
A small human figure (brown hair, rust-coloured scarf, cream shirt, khaki trousers, a satchel) stands in the shallows between the two groups of aliens. Replace that person with the **male ambassador** (R1) in the same spot, at the same height and in the same clothes, looking up at them the same way. Every alien stays exactly as it is.

### 6. `sedge_source_clear.png`: from `sedge_source.png`, the place with nobody in it
Remove the two walkers on the stone path at the lower left, and the small round flying robot near them. Paint in the path, the steps, the grass and the misty hillside behind where they were, so it looks as if nobody was ever there. Keep the full frame: the ruins, the falls and the stream stay exactly as they are.

## How to return it

**If you can commit to this repo (Codex):** put the files below in `art/results/001-player-figure-and-paintings/` on a branch named `art/001-player-figure-and-paintings`, and open a pull request titled `art: 001-player-figure-and-paintings`. Don't touch any other folder.

**If you can't commit (ChatGPT chat):** return everything as one zip named `envoy_001_results.zip` with the same files at its top level.

Files:

- `ev_f_walking_sheet_1024x512.png`
- `ceremony_m.png`
- `ceremony.png`
- `sedge_arrival_m.png`
- `sedge_council_m.png`
- `sedge_source_clear.png`
- `NOTES.md`: for each image, its final size, anything you couldn't do exactly as asked, and how you made the transparency.
- An `originals/` folder with your raw output for any image you resized, cropped or cleaned up afterwards.

Claude resizes them for the game (the sheet to 384x192, paintings to 1280x800), so give the sizes asked for here.
