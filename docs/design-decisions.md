# Envoy: design decisions (spoiler-free)

Working title: **Envoy**. Ev plays to be surprised: keep story content out of chat and out of this doc. Story lives in `Envoy/source/story.gd` and the per-world story files.

## Agreed with Ev (Nov 23, 2026)
- Space-themed, Pokemon-style 2D top-down exploration. Not the Star Trek universe, but with its moral and philosophical weight.
- Player is an ambassador of the United Human Coalition (far-future Earth), visiting worlds to explore, meet locals, help with problems. Outreach, not conquest.
- **No combat, no catching.** Conflict runs through dialogue, negotiation, puzzles and the player's decisions.
- **Knowledge is the "team":** species knowledge, observations and artifacts gathered by exploring unlock options in conversations.
- **Failure is real:** situations can go badly and the game carries on with that outcome.
- **Companions:** one at a time, starting with a robot. Later companions are recruited from worlds visited. Former companions get stationed on planets and keep helping there; who is stationed where should shape that world. Companions disagree with the player sometimes.
- **Branching:** real story forks plus per-planet outcomes; planets remember choices. High replayability wanted (his wife may play too). Not every choice is a heavy dilemma; some planets are linear, some are funny.
- **Tone:** optimistic like TNG, with some grey. Earth is sincerely utopian and tries to hold the moral high ground. Grey comes from good values colliding, chiefly tolerance vs. justice (self-government vs. standing up for the oppressed) and generosity having side effects. Also acceptable: honest disagreement at home, a little past atonement, the cost of principles, adversarial powers (Romulan/Klingon/Borg equivalents), the player being the weak point. "A utopia that needs to be needed" only as a minor theme.
- **Why the ambassador acts alone:** messages to Earth take 19 days each way, so ambassadors carry full authority. They are trusted to decide.
- **Science and discovery as mechanics:** observe, hypothesise, test.
- **Blank-slate protagonist** chosen on merit; a few background choices that open and close options; customisable look.
- **Open world:** after an opening, planets in any order; each a compact area.
- **Variety is essential:** very different planets (desert, jungle, continental, underwater, volcanic...) and very different species. The amber/purple/teal look of his concept image is one mood, not the house style.
- **Content:** few limits. Heavy topics (genocide, ethnic cleansing, social problems) are wanted. No gore.
- **Text:** short, punchy conversations; deeper lore optional (journal).
- **Sessions:** planets roughly 30-60 minutes, may vary; autosave.
- **Puzzles:** a mix throughout; harder on average later, never unfair, never trivial. Companion gives hints on request.
- **Platform:** Steam Deck with a controller first. Android export possible later.

## Added Nov 24, 2026
- **The game asks for the player's name** and uses it in dialogue and context. Built: a Name row at the top of the Candidate File screen opens a controller-friendly letter grid (A pick, B delete, Start or "Done" to finish; up to 12 characters; default "Ev"; changeable later at the dormitory mirror). Stored as `pname` in the save and `S["name"]`.
- **Writing rule for all future story text:** use the token `{name}` (replaced by `Story.fmt`, which also handles cards). Friends, family and people who know the player use the name; formal speakers say "Ambassador {name}" or just "Ambassador"; the robot companion stays formal. Use it sparingly so it lands. `validate` checks text length with a 13-character name.
- Ev wants to wait and play only when the whole game is finished; Claude makes all content decisions. See `Envoy/Game plan and approved extras.md`.

## Build notes
- Godot 4.4.1, GDScript, GL Compatibility renderer. 640x400 base (exact 2x on the Deck's 1280x800), `canvas_items` stretch, fullscreen.
- Painted art from ChatGPT briefs (see `Envoy/Art pipeline and build notes.md`); synthesized original music, sound effects and per-species voice blips.
- `main.gd`: engine. `story.gd`: Chapter One. `story_sedge.gd`: first world. `minigames.gd`: mini-games. `tests.gd`: scripted harness (`ENVOY_TEST=validate|paths|move|tour|sim|sedge|move2|tour2`).

## Status
- Chapter One and the first world are built and tested (Nov 24, 2026). Further worlds follow as art batches arrive.
