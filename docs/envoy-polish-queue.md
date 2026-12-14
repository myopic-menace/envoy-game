# Envoy polish: execution queue

Initial baseline: main `bb05d536`, checked December 11, 2026 Mountain time. This ranks work, not bugs already proven. **Verified** means the current code or a fixture demonstrated the failure; **Check** is a playtest or source audit, not a promise that anything is broken. Before implementing a row, recheck main, the linked work, and Claude’s current changes. This queue complements [the broader audit catalogue](https://github.com/myopic-menace/envoy-game/pull/1).

Keep player-facing updates spoiler-free. Use exact scenes, screenshots, and private fixture details only in this repository. Merge or release decisions stay with the project owner. No new build for each intermediate fix.

## P0: finish and protect progress

- [ ] **SAVE-01 [Review pending, Dec 12]** Interrupted-overwrite recovery code in [#21](https://github.com/myopic-menace/envoy-game/pull/21) is on main. A parseable but incomplete primary could still hide a usable backup or replace a good slot during import. [Draft #36](https://github.com/myopic-menace/envoy-game/pull/36) adds position validation; all 14 Godot checks pass (main fails 11). A full repeated-interruption playthrough is still pending.
- [ ] **SAVE-02 [Check]** Save-slot separation: alternate slots and return to title; names, playtime, position, settings, and outfit IDs should not cross slots.
- [ ] **SAVE-03 [Check]** Autosave boundary: interrupt during a door transition and during a dialogue action; a reload must not split applied consequences from location or repeat earned progress.
- [ ] **SAVE-04 [Check]** Honest UI on disk errors: simulate unavailable save path; no success toast, and Save and Quit asks before leaving without a save.
- [ ] **SAVE-05 [Check]** Older-save migration: load a pinned older fixture with missing or now-retired identifiers; keep gameplay progress and original slot, with an intentional fallback. *1.3.10: mission progress from older saves is settled on load and identifiers this version does not know are ignored; `test_missions` loads an older save at every moment of four whole games. Other kinds of retired identifier are still to check.*
- [ ] **SAVE-06 [Check]** Stuck location recovery: load a fixture in blocked geometry or beside a closed exit; offer a safe recovery without inventing progress or writing other slots.

## P1: first session and navigation

- [x] **NAV-01 [On main]** Close Codex or Journey from Pause back into Pause, with direct and glossary return targets preserved. [#28](https://github.com/myopic-menace/envoy-game/pull/28) merged; eight Godot checks passed.
- [ ] **NAV-02 [Check]** Review how Map and Photo return from Pause after [#26](https://github.com/myopic-menace/envoy-game/pull/26) and [#27](https://github.com/myopic-menace/envoy-game/pull/27); explicit travel may resume, mere Close should preserve context.
- [ ] **NAV-03 [On main; route check pending]** [Exits tab #27](https://github.com/myopic-menace/envoy-game/pull/27) is on main. Try a route cold, comparing the numbered map marker to the actual usable door and return route. *1.3.10: `test_arrow` walks every route the arrow gives in every place, and `test_interactive_exits` checks the Exits rows against the passages. A cold human route check is still open.*
- [ ] **NAV-04 [Check]** Wrong-way recovery: intentionally take the plausible wrong exit. From the new room, identify the way back without consulting a walkthrough or assuming the map knows undiscovered names.
- [ ] **NAV-05 [Check]** First objective in a fresh profile: at each step ask “what do I know?” and “what can I do?” Verify signposting explains a verb, not a destination the player has not learned. *1.3.10: a test player who does only what the arrow says finishes the opening and every place with no guesses (`test_arrow`). Whether the wording explains a verb is still a human check.*
- [ ] **NAV-06 [Check]** Return to an unfinished task after a long detour: re-open Codex/Map and identify one useful first step without rereading the full mission log. *1.3.10: "Now:" names a mission of the place you are in, and the arrow serves the first mission that can be moved on.*
- [ ] **NAV-07 [Check]** In-world interact cues: approach from both sides and at diagonals; verify that the prompt names the thing that will actually activate. [Draft #35](https://github.com/myopic-menace/envoy-game/pull/35) covers the in-world exit cue visibility and reduced motion: 12 rendered checks and 14 map checks passed. Prompt targeting for other interactables still needs testing.
- [ ] **NAV-08 [Check]** Closed or one-way exits: test the route before and after the state change; no misleading movement hint or stale fast-travel entry. *1.3.10: the arrow routes only through exits usable in the current state, and passes over a step that is closed off (`test_arrival_waypoints`, `test_arrow`). Fast-travel entries are still to check.*
- [ ] **NAV-09 [Check]** Map orientation under different room art crops: player marker, door zones and art landmarks agree at common aspect ratios.
- [ ] **NAV-10 [Check]** Transitions: time room-to-room movement and returning after a mistake; remove dead waiting only if audio, autosave and player orientation remain intact.
- [ ] **NAV-11 [Check]** First-run controls: compare contextual hints with actual bindings for keyboard, controller and Always Run. Main already builds the hint from the current input and Always Run setting. Smoke-test that shipped text and do not reopen #20 without a regression.

## P1: reasoning, pacing and input

- [ ] **PLAY-01 [Check]** Each puzzle’s first attempt should make inputs, goal and feedback inferable. Capture a real failure before changing instructions.
- [ ] **PLAY-02 [Check]** Hint ladder: first hint suggests what to inspect, second gives direction, final gives actionable help. Check for repeats and early solution spoilers.
- [ ] **PLAY-03 [Check]** Puzzle retries: intentionally make the same error twice, back out and return; preserve the right work and explain the next useful move.
- [ ] **PLAY-04 [Check]** Relaxed/skip paths: finish the same objective through each, then verify later dialogue, state and journal agree.
- [ ] **PLAY-05 [Check]** Input buffering: hold confirm through a scene change; never accidentally accept the first consequential choice or skip a readable prompt.
- [ ] **PLAY-06 [Check]** Input switching: swap controller and keyboard on a paused screen and a live choice; button glyphs, focus and repeat remain consistent.
- [ ] **PLAY-07 [Review]** Crowded choices in [#25](https://github.com/myopic-menace/envoy-game/pull/25): run an actual conversation at Deck size with both fonts and sizes; no overlap, missed focus, or off-page touch.
- [ ] **PLAY-08 [Review]** Travel and Close in [#26](https://github.com/myopic-menace/envoy-game/pull/26): check visible rows, scroll, empty list, tap selection and controller parity.
- [ ] **PLAY-09 [Check]** Consequence confirmation: long choice text fits; cancel leaves flags unchanged; confirm applies exactly once even with fast-forward or key repeat.
- [ ] **PLAY-10 [Check]** Gap between meaningful actions in first and midgame sessions: note forced backtracking, repeated dialogue and dead ends; prioritize shortening only low-value walking or waiting.
- [ ] **PLAY-11 [Check]** Fullscreen/handheld focus: open and dismiss every top-level modal, dismiss with input already held, and verify no movement or unintended action leaks through.

## P1: story, continuity and character

- [ ] **STORY-01 [Review]** Recheck current status of [#23](https://github.com/myopic-menace/envoy-game/pull/23); follow opposite paths through the next relevant exchange and make sure later wording matches each path.
- [ ] **STORY-02 [Check]** Reorder optional stops. Dialogue, objective counts and next-stop hints should agree with what the player actually did and know what remains. *1.3.10: random test players visit the places in shuffled orders and finish each one; missions settle per place. Dialogue agreement is still a human check.*
- [ ] **STORY-03 [Check]** Never met, met, returned: compare which facts characters assume in all three states; flag only differences reachable through ordinary play.
- [ ] **STORY-04 [Check]** Main-thread promise and payoff: map the first mention, player action and later confirmation for each major objective; check missing explanations and premature conclusions.
- [ ] **STORY-05 [Check]** Both protagonists: catch inconsistent names, portrait assignments or player framing across representative quests and outcomes.
- [ ] **STORY-06 [Check]** Ending-to-postgame transition: verify unlocked journal items, credits return and revisits reflect the player's outcome instead of a nearest default.
- [ ] **STORY-07 [Check]** Conversation log fidelity: compare displayed text and read markers across save/reload, optional branches and text auto-advance; do not expose unread variants.

## P2: visual, audio and accessibility polish

- [ ] **ART-01 [Review]** Walk the actual scene behind [#22](https://github.com/myopic-menace/envoy-game/pull/22) as both protagonists; verify identity and crop in-game, not only in a standalone painting.
- [ ] **ART-02 [Check]** Match local backdrop geography to what a player can see and do. Replace only verified mismatches; keep style, perspective and collision boundaries coherent.
- [ ] **ART-03 [Check]** Inspect entrances at play scale: separate decoration from walkable doors with sign, silhouette, or lighting; verify reduced effects and color-blind cue options.
- [ ] **ART-04 [Check]** Animate both protagonists at every facing in six wardrobe looks: silhouette, hand/foot jitter, stride flips and seated/talk transitions; surface only repeatable problems.
- [ ] **ART-05 [Check]** Select one level art gap that genuinely improves the player experience; attach source crop, art direction, target slot and a game-scale composite to Claude’s handoff.
- [ ] **ART-06 [Check]** Portrait/sprite audit across visual modes; compare palette, body proportions, pose, edge halos and scale in actual dialogue framing.
- [ ] **A11Y-01 [Check]** Legibility at 1280×800 and smaller: compare Normal/Large, both reading fonts, and dim backgrounds on menu, journal, map and confirm overlays.
- [ ] **A11Y-02 [Check]** Contrast with reduced effects and color-blind cues: actions and state must remain distinguishable by shape/text, not only color or flash.
- [ ] **A11Y-03 [Check]** Motion and shake toggles: exercise warp, selection, puzzle fail and dialogue transitions; ensure turning effects off does not hide essential feedback.
- [ ] **A11Y-04 [Check]** Passive play: 40fps profile, text speed/auto advance, and long-read accessibility interact cleanly; no countdown forces action before the player can read.
- [ ] **AUDIO-01 [Check]** Compare dialogue, music, ambient and effect mixes during a quiet scene and noisy transition; no clipped peaks, missing feedback, or setting category that changes the wrong gain.
- [ ] **AUDIO-02 [Check]** Pause/resume, save/reload and room exit cannot leave the previous loop playing indefinitely or double the next cue.

## Release gates, after sizable changes

- [ ] **REL-01 [Check]** New player route smoke test on the exact export, from unpacking to first meaningful objective and closing/reopening one save.
- [ ] **REL-02 [Check]** Older save plus both protagonists on the exact build; verify missing assets, case-sensitive paths and runtime artwork selection.
- [ ] **REL-03 [Check]** Steam Deck input and suspend/resume whenever an authorized Deck is available. Keep emulator and hardware results distinct.
- [ ] **REL-04 [Check]** Record download footprint and the biggest asset changes. Only compress or remove an asset if an at-scale A/B and package check show no regression.
- [ ] **REL-05 [Check]** Prepare one spoiler-free build note with precise verified changes, known gaps, migration/rollback guidance and checksum. Do not promote an intermediate build just because one draft passed.

## Execution loop

Start with the most likely actual player harm, not a round-robin. Reproduce it, capture the smallest useful fixture, implement narrowly, and run the actual engine or platform path. Before a new draft, check open and merged work so only one person fixes a seam. Link evidence and tests, keep hardware limits explicit, and leave Claude a focused review. Review candidate counts each day, batch updates, and keep test saves and spoilers out of chat.
