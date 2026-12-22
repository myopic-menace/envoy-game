# Narrative audit: first pass (December 14)

Private reviewer notes. Contains late-game details. This is a source-based narrative audit, not an end-to-end playtest or an implementation. Reviewed the current main story sources and cross-checked the cited branch lines against PR #56 head `20c980450bb5f1d9e58b55c9847c246c849cf8ce`. PR #56 tests completion and routing; that does not establish that recaps match the player's choices. PR #23 already covers the Verdance challenge/recollection mismatch and is not a new finding.

## STORY-01 — A mentor's recap contradicts two available choices

**Source-verified branch mismatch.** In `story_earth.gd`, after meeting Sato, Sefa asks explicitly what he should have done. The player can tell him to put down the gift and ask, tell him to diagnose and fix the situation, or say “The book says withdraw and report. So do that.” These write `sefa=listen`, `sefa=fix` and `sefa=book`. Answering his follow-up writes `ea_sefa_done` on every path. Talking to Sato again takes `eea_sato → ea_sa_after` in all three cases; she says “You didn't tell him the answer.” The book path gives Sefa a direct instruction, and the fix path also tells him exactly what to try. Meanwhile, `ending()` gives the three outcomes different first reports. The local reaction undermines a distinction the ending already honors.

**Review recommendation:** branch Sato's reaction on `sefa`. Keep the listen reaction (or make it explicit that Sefa answered *for himself*), acknowledge the cost of fixing before asking, and distinguish a procedurally correct withdrawal from a successful conversation. Keep the line short and in Sato's existing voice. No new flags, rewrite of the exercise, or ending changes needed. Validate all three choices, the unfinished conversation, and a reload before the return visit. Include a neutral fallback for old/incomplete save state instead of assigning an unrecorded choice.

Implementation: [draft #59](https://github.com/myopic-menace/envoy-game/pull/59). Source-checked the three choices, unknown outcome, and before/after completion gates.

## STORY-02 — A later recap compresses a meaningful negotiated outcome

**Source-verified collapse; narrative judgment, not a state bug.** In `story_gala.gd`, the Speaker and factor distinguish signing the 99-year lease from losing the match. The lease reserves doors and wages; the outright loss ends under different terms. In `story_stations.gd`, `cs_th_r2` sends both `gala==lost` and `gala==lease` to `cs_th_g_lost` (“Factor Vesh took a canyon”). That description is not necessarily factually false: the lease gives the Meridian title and the spring. The issue is that the line drops what the player negotiated to keep. Thessaly can still view the deal as extraction while acknowledging the distinction.

**Review recommendation:** give the lease its own brief take in Thessaly's voice, preserve the lost and won recaps, and keep the existing unvisited fallback silent. Check won, lost, lease, and visit order with Gala not yet resolved. Do not introduce a new state or imply that the lease is a win.

Implementation: [draft #60](https://github.com/myopic-menace/envoy-game/pull/60). Source-checked lease, loss, win and unresolved branches plus the return to the same downstream recap.

## STORY-03 — A second proposal remembers a promise not made

**Source-verified for explicit decline versus deferral.** `story_stations.gd` `cs_th_3` records `protocol=yes/no/later`. Only `cs_th_later` explicitly promises to ask again; `cs_th_no` accepts the refusal and says the two envoys will continue as they are. In `story_earth.gd`, `eea_thessaly` sends every non-yes state to `ea_th_ask`, which opens “I said that I would ask again.” This works after deferral but rewrites the earlier exchange after a firm refusal. The second proposal itself can stay: the possibility of making the agreement law is a credible reason to reconsider. Keep the deferred callback, give a refusal a fresh approach, and use wording that does not imply a prior exchange if the save has no recorded protocol choice. Missing-state behavior is a compatibility check, not a claim the player can reach the finale without meeting Thessaly.

**Payoff verified in source:** an accepted protocol enables the floor recommendation (`ea_fl_rec`), the vote has a distinct result (`ea_r_prot`), and the ending pays it off in the joint landing card. Preserve that gate and all recorded choice values. Test accepted, declined, deferred and absent state, with a second visit after making the follow-up choice. For a declined or deferred player who leaves again without accepting, the floor option must remain unavailable.

Implementation: [draft #61](https://github.com/myopic-menace/envoy-game/pull/61). Godot 4.4.1: 72 assertions passed through actual choice and interaction handlers; unchanged dialogue failed 10 of those assertions. Coverage includes explicit accept, refuse, defer, absent state, revisits, and the ending vote gate. No rendered or device playthrough.

## Combined verification

All three draft patches passed 83 assertions together in Godot 4.4.1 using the exact main asset pack with the patched story definitions. This includes seven real dialogue routing checks for #59, four for #60, and 72 interaction, choice, and flag checks for #61. This was a headless regression run, not a full playthrough, rendered check, or device test.

## Keep

The ceremony's sealed history sets up the same question Sefa faces in the exercise: what does a refusal ask of the person offering help? The exercise gives the player a choice about how to respond, and the first-report ending echoes that choice in three different ways. Preserve that setup and payoff; repair the out-of-step readback rather than making the theme more explicit.

## Matched source paths in the second pass

- Opening oath → private companion advice: all three actual oath choices have a matching reaction. The “free” line is a catch-all in the advice selector; verify missing legacy state separately before claiming a defect.
- Prior stop unvisited → Concord: the Verdance-specific recollection is skipped on the unmatched path and the accusation choices include a general alternative. This is already gated and should not be rewritten.
- Optional family visit skipped → ending: the family sequence requires `ea_dinner`; separate outcomes shape its ending text. Skipping it produces no family card. Skipping the mentoring sequence likewise produces no mentor payoff. A partial mentoring encounter may not be the same as never meeting the character, but reachability was not established; do not file it as a confirmed issue.
- Fellowship declined/deferred/accepted → later conversation, Assembly, and ending: the acceptance gate and ending pay off correctly in source; the recalled promise before that gate is STORY-03.

## Next coverage

Build a matrix of earlier choice, what each participant could know, recap, and ending for each major arrival and departure. Start with one unresolved or skipped optional stop, one negotiated middle outcome, and one opposite pair of choices. Then trace relationship vows and the end-to-postgame handoff. Log source evidence separately from rendered playthrough results and do not file fixes for compression that reads as intentional characterization. No game files governing behavior were changed in this pass; no physical playthrough verified.

## December 15: integrated candidate and older-save smoke

Tested #56 at `20c980450bb5f1d9e58b55c9847c246c849cf8ce` with #59–#61 applied in order on a disposable local source overlay. Verified the exact [Linux workflow artifact](https://github.com/myopic-menace/envoy-game/actions/runs/49349353140/artifacts/16789436041) against GitHub’s SHA-256, extracted its imported assets, and verified `maps.json` against the pinned Git blob. The scripts and project files came from the pinned candidate; this tests the integrated source and matching assets, not a newly exported executable. Used Godot 4.4.1, headless, in an isolated XDG profile.

| Test | Passed |
| --- | ---: |
| Callback branches from #61, including repeat visits | 72 |
| Candidate #56 interaction-driven exit checks | 81 |
| Mentoring and agreement recap branches | 11 |
| Older-save route, return, save and reopen | 19 |
| **Total** | **183** |

The route uses a fabricated record with the 1.3.9 serializer’s v2 shape, not a real player save. It starts aboard ship, uses movement and Interact to reach the actual hatch choice, verifies the saved deferral’s recap, then uses the actual walking-triggered return chooser. It reopens a freshly instantiated game after writing the slot and verifies the returned location, name, outfit, past outcomes, journal, and new choice progress. The NPC dialogue is invoked directly in this route; the separate callback suite exercises Interact at the NPC. No controller, rendered full playthrough, real historical save, or rebuilt signed/released executable was tested.

To repeat on the same combined candidate: copy [the saved fixture](fixtures/narrative-candidate-roundtrip.gd.txt) to `game-SPOILERS/tests/test_combined_handoff.gd` locally. Set `ENVOY_TEST=1` and `ENVOY_CALLBACK_ROOT` to a fresh temporary directory; place `XDG_DATA_HOME`, `XDG_CONFIG_HOME`, and `XDG_CACHE_HOME` under that directory. Run `godot --headless --path game-SPOILERS --script res://tests/test_combined_handoff.gd`, plus the candidate’s `test_interactive_exits.gd` and #61’s `test_story_callback.gd` the same way. These docs and fixture are review evidence; no code merge or release is implied.
