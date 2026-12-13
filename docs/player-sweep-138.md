# Envoy 1.3.8 player experience sweep

December 12, 2026 · main at `0b625b4` · spoiler-free

All six fixes are implemented on this branch. The first two protect save data and should be checked first before release.

|Priority|Finding|Acceptance check|
|---|---|---|
|1|[#38](https://github.com/myopic-menace/envoy-game/issues/38) Save confirmations accept taps meant for No|Highlight Yes, tap No near either edge. Keep the slot and its contents unchanged. Outside taps cannot approve.|
|2|[#39](https://github.com/myopic-menace/envoy-game/issues/39) Incomplete import replaces a loadable save|Reject missing coordinates before installation. Recovery skips unusable primaries. Preserve legacy defaults.|
|3|[#41](https://github.com/myopic-menace/envoy-game/issues/41) Copy can silently lose replay history|Block a chapter destination. Preserve the original destination and report failure. Retry a missing first snapshot.|
|4|[#40](https://github.com/myopic-menace/envoy-game/issues/40) Gallery forgets to retry|Restore write access after one failure. A second flush alone persists the unlock.|
|5|[#42](https://github.com/myopic-menace/envoy-game/issues/42) Dialogue stays active after focus loss|With Auto enabled, switch away and return to the same page, paused.|
|6|[#43](https://github.com/myopic-menace/envoy-game/issues/43) Crossfade overrides Music mute|Set Music to zero mid-transition. Both players stay muted through the next track.|

## Four additional changes

1. In the wardrobe, Back offers to discard changes. After a failed save, choose No to keep editing and retry. Discard restores the original name and appearance.
2. Cancel from either Map tab or Photo returns to Pause and retains focus. Opening Map directly still returns to live play. Travel resumes play.
3. Repeated photos in one second get separate names. Capture failure shows a message and suppresses the shutter sound.
4. Beginning a game verifies an initial save before retiring the old slot. Continue restarts the introduction if the player leaves before its first regular save.

## Persistence details

Slot copy stages and verifies all listed snapshots. Missing source history aborts the copy. If interrupted, startup checks the installed primary against the journal and either finishes cleanup or restores the prior chapters. Same-slot replay keeps history. Single-file imports and cross-slot chapter replay carry no separate history files, so they drop unavailable chapter references. Export is still a single save file.

## Verification

On Linux, import the project with Godot 4.4.1 first. Run `python3 tools/check_player_edges.py` from the repository root. This runs the actual game script with a temporary profile, including UI hit tests, simulated focus loss, blocked writes, restart recovery, photo file output and music bus state. It replaces the original extracted-method probe. No personal saves are needed.

On Godot 4.7.2 headless, all 41 new checks and all 12 existing suites passed assertions. Local testing used a subset of assets. The widths and test_134 scenes reported title audio resources still in use on exit. Reproduced the warning on unmodified main with widths. No such error occurred in the new regression suite.

Before release, repeat on the pinned 4.4.1 build and a Steam Deck with full assets. Test a controller-to-touch handoff on both confirmation buttons, switching away during Auto, audible mute during rapid transitions, and two physical photo captures in quick succession.
