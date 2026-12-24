# Envoy

A story game about a human ambassador, made in Godot 4.4.1 for the Steam Deck. Claude writes and builds the game; ChatGPT (and sometimes Gemini) paints the art; Everett (Ev) directs and plays.

**This README is spoiler-free.** Ev hasn't played the story yet and wants to be surprised.

## Spoiler rule

Anything with **SPOILERS** in its name is off limits to Ev: don't open it, don't preview it, don't quote it to him.

```
envoy-game/
├── README.md           this file (spoiler-free)
├── AGENTS.md           working rules for ChatGPT / Codex
├── CLAUDE.md           the same rules for Claude
├── HANDOFF.md          running log: every AI adds an entry at the end of a session
├── docs/               spoiler-free: design decisions, game plan, how to build, changelog
├── art/                art workflow: briefs for the image AI, results coming back, style kits
├── tools/              build and recovery scripts (spoiler-free)
├── game-SPOILERS/      the whole Godot project: scripts, story, maps, art, audio
└── notes-SPOILERS/     story bible, world outlines, build logs
```

## Current version

1.25.0. What each version changed is in `docs/changelog/`, and `HANDOFF.md` says what was done last. `game-SPOILERS/` was rebuilt from the released 1.3.5 build on 2026-12-11. It is a normal Godot project now, so changes are made by editing it directly (no more patch scripts). See `docs/building.md` for how to run, test and build it.

## Art

How art briefs and finished images move through this repo is in `art/README.md`. The plan for Claude and ChatGPT working together is `docs/art-collaboration-plan.md`.

## Credits

Placeholder walking figures in `game-SPOILERS/hd/chars` come from the Ninja Adventure asset pack (CC0). Fonts: Caveat, Jost and OpenDyslexic (SIL Open Font License). All other art was generated for this game; music and sounds were synthesized for it.
