# Envoy audit catalogue (spoiler-free)

Use these lenses to check the game without rewriting its story or re-filing the historical [polish backlog](polish-backlog.md). A lens is a question, not a confirmed defect.

**First pass:** release/test reliability, map and traversal validation, and Deck-first usability. Next: save and suspend behavior, dialogue accessibility, and visual polish. Prefer small changes. Do not treat a check on desktop or in a VM as evidence of real Deck performance.

## 1. First session and controls
- Cold launch: time to the main menu; distinguish loading from a freeze.
- First controller input: verify the first press is recognized rather than swallowed.
- Control discovery: check that common actions are discoverable without an intrusive tutorial.
- Focus restoration: preserve the last focused control when a menu closes or a child screen returns.
- Modal safety: no input leaks to the map, a dialogue choice, or a pause action behind a modal.
- Controller churn: disconnect and reconnect on the title screen, in a menu, and mid-dialogue.
- Input parity: test D-pad, analog stick, keyboard, and touch independently.
- Glyph and remap parity: displayed prompts match active mappings and the current input device.

## 2. Navigation, maps, and spatial clarity
- Return after a week: can a player recover their location and next objective without guessing?
- Exit readability: distinguish usable doors from decoration without relying only on hue.
- Arrival safety: check door endpoints, repeated transitions, and overlap on entry.
- Route topology: look for blocked spawns, false shortcuts, unreachable usable-looking ground, and one-way traps.
- Map orientation: compare player marker, camera, area boundaries, and actual route.
- Interact targeting: when objects overlap, make the displayed prompt agree with what the button activates.
- Traversal cost: count input and time spent returning to a previously visited spot versus exploring.
- Landmark recall: test whether a player can retrace a route without following arrows.
- Collision feel: compare player feet, visual edges, door margins, and common corner approaches.

## 3. Dialogue, agency, and puzzles
- Choice legibility: resize text and test long options, focus, wrapping, and scrolling.
- Decision pacing: distinguish advancing text from committing a choice; test held buttons.
- Choice semantics: verify that phrasing describes intent without revealing unseen consequences.
- Pause/resume: preserve line, text reveal progress, and option focus through interruption.
- Catch-up tools: check history and recap for usefulness without leaking undiscovered information.
- Knowledge payoff: test whether observation and optional exploration feel useful without requiring completionism.
- Puzzle readability: test whether rules can be inferred and feedback explains why an attempt failed.
- Hint pacing: each level gives one additional clue without forcing a reveal.
- Alternate approaches: verify failure, retries, and optional paths recover without creating dead ends.

## 4. Accessibility, comfort, and presentation
- Deck readability: evaluate at native 1280×800 from a normal playing distance.
- Text settings: test maximum size, long strings, and readable spacing in every menu.
- Contrast: assess prompts and focus states over bright, dark, and textured backgrounds.
- Color-independent cues: use position, shape, icon, or text as a second signal.
- Reduced motion: check camera pans, shakes, fades, and menus across one consistent setting.
- Flash comfort: audit sharp transitions and effects separately from visual quality.
- Hearing accessibility: make meaningful audio cues readable or visible without audio.
- Audio mixing: test quiet dialogue cues, headphones, separate sliders, and mute behavior.
- Visual hierarchy: distinguish player, interactables, collision, foreground, and dressing at a glance.
- Art consistency: compare outline weight, scale, lighting, and UI framing without naming unseen locations.
- Transition polish: no black frames, wrong labels, sound pops, or input windows at scene boundaries.

## 5. Saves, recovery, and session boundaries
- Save trust: show what was saved and when without blocking input unnecessarily.
- Slot isolation: separate playthroughs, settings expectations, and destructive slot operations.
- Interrupt safety: test forced quit during save and resume from sleep when possible.
- Corruption recovery: recover a backup without silently overwriting user data.
- Upgrade compatibility: load representative old-version saves without resetting decisions or preferences.
- Round-trip portability: export and import a non-sensitive test save in a separate profile.
- End-of-session cues: distinguish a good stopping point from irreversible progress.
- Long sessions: track resource growth, input drift, and save reliability across repeated transitions.

## 6. Steam Deck, runtime, and distributions
- Game Mode versus Desktop Mode: controller profile, launch behavior, resolution, and fullscreen.
- Suspend/resume: check input reactivation, audio, focus, and fade state.
- Frame pacing: capture frame-time spikes on transitions, menus, and dense traversal.
- Battery and thermals: compare plausible frame caps only on real Deck hardware.
- Display variation: test 16:10, 16:9, windowed sizes, external displays, and safe edges.
- Startup and import: distinguish first-run work, cache repair, and normal launch time.
- Offline play: launch and play with network disabled; avoid unneeded network dependencies.
- Package integrity: verify clean extraction and launch, executable permissions, and version identity.
- Clean install versus upgrade: test both without copying developer machine state.

## 7. QA tools, release reliability, and collaboration
- Test correctness: a positive signal must fail when its fixture is intentionally broken.
- Test completeness: distinguish skipped, not run, zero checked, passing, and failing.
- Build reproducibility: pin engine, verify clean imports, document export inputs, and record checksums.
- Export boundary: keep test scenes and development-only files out; verify the shipped build boots.
- Map validator resilience: validate input and flag coverage gaps before trusting summary numbers.
- Spoiler-safe reporting: use synthetic fixtures, redacted identifiers, and opt-in private repro details.
- Diagnostics privacy: avoid names, full saves, story strings, or raw crash dumps in issue text.
- Handoff quality: every issue has expected/actual, steps or evidence, scope, and acceptance checks.
- Art ingest: validate dimensions, alpha, naming, fallback variants, and reuse of import metadata.
- Contribution conflicts: check in-flight branches and old approvals before proposing a change.

## 8. Play feel and design direction
- Friction versus challenge: remove wasted inputs without weakening deliberate decisions.
- Reward pacing: measure quiet stretches between new interactions, discoveries, or useful feedback.
- Exploration density: check whether walking time earns atmosphere or information.
- Expressive interaction: test whether non-combat verbs feel meaningfully distinct.
- Choice feedback: signal that action mattered without narrating spoilers.
- Optional depth: lore and completion markers should reward curiosity without making play feel like chores.
- Return visit quality: assess changed state, stale prompts, and repeated animations after revisits.
- Replay usability: keep profile separation clear and avoid exposing outcomes from another playthrough.

## How a finding becomes work

1. Check current main, the issue and PR history, the changelog, and the backlog for overlap.
2. Confirm on a specific commit or build; use an invented fixture when evidence would reveal story, map, or character details. Never claim hardware coverage from source inspection alone.
3. Rank by player impact, reproducibility, and effort. File one issue per distinct verified problem; describe expected and actual behavior and how to accept the fix.
4. Open a small draft PR where the fix and verification fit. Use issues for game-code changes that belong with Claude. Keep main, builds, plot, names, screenshots, raw saves, and unplayed material untouched by the public-facing handoff.
