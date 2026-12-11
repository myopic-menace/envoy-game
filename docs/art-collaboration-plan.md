# Claude + ChatGPT on Envoy: the plan (spoiler-free)

## Who does what

| Who | Does |
|---|---|
| **Claude** | Decides what art is needed, writes each brief in `art/briefs/`, checks results, fits approved art into the game, runs the tests, makes builds, keeps spoilers labeled. |
| **ChatGPT / Codex** | Makes the images for a brief and commits them, with `NOTES.md`, to `art/results/` in a pull request. Checks its own sizes and transparency first. Doesn't change game code. |
| **Gemini** | Backup and second opinion, mainly for painting edits ChatGPT gets wrong. It can't use the repo, so it works from a zip. |
| **Ev** | Says go on a round, does the one-time setup, starts a task when needed, plays the builds. He never opens `SPOILERS` folders and doesn't need to look at production art. |

## How a round moves (least relaying)

1. Claude pushes `art/briefs/NNN-name/` (brief, references, inputs) and notes it in `HANDOFF.md`.
2. Codex picks it up. Best case it's started with no relaying: Claude opens a GitHub issue for the brief that mentions `@codex`. If that doesn't start a task, Ev pastes one fixed sentence into Codex: *"Do the art brief in art/briefs/NNN-name in myopic-menace/envoy-game, following art/README.md."*
3. Codex opens a pull request with the images. A Claude session watching the repo picks it up (otherwise Ev says "art NNN is back" in the Claude project). Claude checks every image, asks for fixes in the pull request or merges it, then puts the art into the game and makes the next build.
4. Fallback for ChatGPT chat or Gemini: Claude also leaves the brief as a zip in the Claude project; the tool returns one zip; Ev drops it in `art/inbox/` or the Claude project. That's the only case where Ev carries files.

## One-time setup for Ev

- Add `myopic-menace/envoy-game` to the repos Codex can use (its GitHub connection), and to ChatGPT's GitHub connector if you also use plain ChatGPT. Both GitHub apps are limited to picked repos, so this repo has to be picked once in each.
- Claude's access to the repo is already set up.

## Round 1 (brief 001, ready now)

Art Ev has already seen, so it can be checked out in the open:

1. Female ambassador walking sheet redrawn at the same chunky proportions as the male one (it's currently tall and slim).
2. Chapter One ceremony painting in a proper male version, and the female version made to look like the female ambassador.
3. Two Sedge paintings with the male ambassador painted in properly, replacing today's patched versions.
4. A clean full-frame Sedge landscape, replacing two cropped versions.

Round 1 also tests the route: whether Codex can make images and commit them, and whether an `@codex` mention starts it without Ev.

## Round 2 and after (production, unseen)

About 20 later paintings have player versions or stand-ins that are cropped or swapped instead of properly painted. Round 2 redoes them as edits, with a brief marked `-SPOILERS`. After that: the remaining placeholder walking figures, then new art as new content is written.
