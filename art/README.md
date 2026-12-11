# Art workflow (spoiler-free)

Claude writes briefs. ChatGPT (Codex, or ChatGPT with this repo connected) makes the images. Results come back through this repo, so Ev doesn't have to carry files between them.

## Folders

```
art/
├── briefs/NNN-short-name/          written by Claude
│   ├── BRIEF.md                    what to make, sizes, layout, how to return it
│   ├── references/                 images that set the look (match the finish, not the palette)
│   └── inputs/                     images to edit, when the brief is an edit
├── results/NNN-short-name/         written by the image AI
│   ├── <the files BRIEF.md asks for>
│   ├── NOTES.md                    per image: final size, anything not done exactly, how alpha was made
│   └── originals/                  raw output for anything resized, cropped or cleaned afterwards
├── inbox/                          zips from tools that can't commit (Gemini, ChatGPT chat): drop them here
├── kits/gemini/                    the Gemini trial and batch kits from December 2026
└── color-palette.png               Noctilucent Zen palette (Earth, the ship and all menus)
```

A brief whose folder name ends in `-SPOILERS` is for art Ev hasn't seen. The image AI makes it as normal, but nobody shows it to Ev or describes it to him.

## One round, step by step

1. **Claude** adds `art/briefs/NNN-name/` on `main` and logs it in `HANDOFF.md`.
2. **Image AI** reads `BRIEF.md` and every reference, makes the images, checks sizes and transparency itself, commits them to `art/results/NNN-name/` on a branch named `art/NNN-name`, and opens a pull request titled `art: NNN-name`.
   - If it can't commit: return one zip named in the brief. Ev drops it into `art/inbox/` (GitHub: Add file > Upload files) or into the Claude project.
3. **Claude** checks every file (size, layout, alpha, feet on one line, style match, nothing extra changed in an edit), asks for fixes in the pull request if needed, then puts the art into `game-SPOILERS/hd/`, runs the tests and makes a build.
4. Ev plays the build.

## Rules for every image

- Match the game's look: rich, rendered gouache-style painting, not light watercolour with ink outlines. Match the references' **finish, not their palette**; each world has its own colours.
- Exact sizes from the brief. Transparent images need real alpha with no faint stray pixels around the figure.
- Walking sheets: 4 columns (facing viewer, facing left, facing right, facing away) x 2 rows (standing, mid-step), feet on one line in every cell, chunky figurine proportions like the cast reference.
- Edits of existing paintings change only what's asked: same framing, light, colours and everything else.


## Mechanical preflight

With Pillow installed, run these checks beside each brief before returning images:

```sh
python3 tools/check_art_layout.py sheet path/to/walking-sheet.png
python3 tools/check_art_layout.py scene path/to/painting.png
```

The sheet check defaults to 4×2 cells at 256×256, as in brief 001. Use `--cell-width 96 --cell-height 96` when checking the standard in-game export, and adjust cell height for explicitly tall sheets. Source and in-game sheets are distinct, so use the brief's actual cell size. The scene check requires an exact 16:10 frame and at least 1280×800.

A pass only confirms basic geometry and opacity. Compare the silhouette and head/body proportions against the approved cast, verify facing order and the pose with a two-frame flip, and compare each edited painting with its input at the same framing. Check that no background changed outside the intended edit and that the art reads at actual game size. Match the finish, not each world's colors.
