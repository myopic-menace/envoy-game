# Rules for ChatGPT / Codex

This repo is shared with Claude. Read `README.md` for the layout.

## Working rules

These rules are the same in `AGENTS.md` (ChatGPT / Codex) and `CLAUDE.md` (Claude). If you change one file, change the other the same way.

1. **Read `HANDOFF.md` first.** It says what the other AI did last and what is next.
2. **Pull before you edit**, and work on a branch with a pull request. Don't push straight to `main` unless Everett asks.
3. **Spoilers stay labeled.** Everett (Ev) hasn't played the story. Story text, maps, plot notes and art he hasn't seen live only in files or folders whose name contains `SPOILERS`. Never put spoilers in `README.md`, `HANDOFF.md`, `docs/`, commit messages, PR titles or PR descriptions. Name places and characters only if Ev has already seen them.
4. **Stay in your lane.**
   - ChatGPT / Codex: makes images for a brief in `art/briefs/`, and puts them in the matching folder in `art/results/` with a `NOTES.md`. It doesn't edit `game-SPOILERS/`.
   - Claude: writes the briefs, checks the results, puts approved art into the game, edits code and story, runs the tests and makes builds.
5. **Small commits, clear messages,** for example `art: batch 001 female walking sheet`.
6. **No big files.** Keep every file under 50 MB. No game builds (`.x86_64`, `.pck`, release zips) in the repo; they are published as GitHub Releases (see `docs/building.md`).
7. **Update `HANDOFF.md` before you finish.** Add an entry at the top: date, which AI, what changed, what is next, questions for Everett. Keep it spoiler-free.
8. **Never commit secrets or personal data.** No passwords, API keys, tokens or private contact details.
9. **If you are unsure, ask Everett** rather than guessing or overwriting the other AI's work.
