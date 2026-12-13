# Envoy 1.3.8 player experience sweep

December 12, 2026 · main at `0b625b4` · spoiler-free

Fix the first two before the next release. Both can replace progress the player meant to keep.

|Priority|Finding|Acceptance check|
|---|---|---|
|1|[#38](https://github.com/myopic-menace/envoy-game/issues/38) Save confirmations accept taps meant for No|Highlight Yes, tap No near either edge. Keep the slot and its contents unchanged. Outside taps cannot approve.|
|2|[#39](https://github.com/myopic-menace/envoy-game/issues/39) Incomplete import replaces a loadable save|Reject missing coordinates before installation. Recovery skips unusable primaries. Preserve legacy defaults.|
|3|[#41](https://github.com/myopic-menace/envoy-game/issues/41) Copy can silently lose replay history|Block a chapter destination. Preserve the original destination and report failure. Retry a missing first snapshot.|
|4|[#40](https://github.com/myopic-menace/envoy-game/issues/40) Gallery forgets to retry|Restore write access after one failure. A second flush alone persists the unlock.|
|5|[#42](https://github.com/myopic-menace/envoy-game/issues/42) Dialogue stays active after focus loss|With Auto enabled, switch away and return to the same page, paused.|
|6|[#43](https://github.com/myopic-menace/envoy-game/issues/43) Crossfade overrides Music mute|Set Music to zero mid-transition. Both players stay muted through the next track.|

## Reproduce

Run `python3 tools/check_player_edges.py` from the repository root on Linux with Godot on PATH. The temporary project extracts selected methods and uses its own user directory. The blocked chapter destination deliberately triggers a copy error. The script exits nonzero while any checks fail. Keep this separate from release CI until fixed.

Godot 4.7.2 produced 7 passes and 8 failures across 15 checks. Three failures are different taps for #38. Positive controls include center taps, pause during free movement, valid save installation and rollback after forced installation failure. The music test measures player gain without playing sound. The focus test checks the pause request. The tap fixture supplies the same rectangles and registration order as the UI. If drawing, signatures or dependencies change, update the fixture and verify the full scene.

Repeat on Godot 4.4.1 and Steam Deck before closing. The probe cannot establish rendered layout, background frame timing, actual audio or full campaign behavior.

## Next manual checks from source review

1. **Wardrobe recovery.** Make the save location unwritable in a disposable profile. The in-game editor gates Done on a successful save and limits Back to initial creation. Verify there is a way out. Offer Retry and Discard changes with restoration of the previous name and appearance.
2. **Pause navigation.** Open Map from Pause and cancel from each tab. Do the same in Photo mode. Both currently route to live play. Remember the caller on cancel, keep direct map access returning to play, and let confirmed travel resume the world.
3. **Photo capture.** Take two pictures within one clock second. Filenames use second precision. Check that both survive. Also force a write failure and show a visible error instead of playing the success sound.
4. **New game replacement.** Interrupt after confirming a new character but before the first save. The current start path clears the old slot first and ignores deletion failure. Stage the initial save before retiring the original and check for leftover replay files.

These four follow-ups are source observations awaiting full-scene testing.
