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
