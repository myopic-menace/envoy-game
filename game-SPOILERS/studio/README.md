# The Myopic Menace studio intro
Everett's picks (Dec 24 2026): Eye test, its own tune, the game comes into focus, played in full on every start. It's the same in every game, so please don't change it in one of them.

**Add it:** copy this folder to `game/studio/` (`intro.gd`, `intro.gdshader`, `chart.png`, `intro.ogg`). Where the game now opens its title screen on launch:

```gdscript
var intro: CanvasLayer = load("res://studio/intro.gd").new()
intro.bus = &"Sound"          # the game's own effects bus; or set volume_db from the sound setting
intro.opening.connect(title)  # at 4.1 s: put the title up now and start its music. It shows blurred, then sharpens
add_child(intro)
await intro.done              # at 5.0 s: the title may take buttons
```

- `opening` must put the title on the screen at once, with no fade from black of its own, or the focus effect shows nothing. Load the title's pictures before, while the chart is up, so nothing stutters.
- Only on launch, not when somebody goes back to the title.
- Any button, key or click skips to the focus part. The intro swallows events, but a game that polls `Input` has to ignore presses until `done`.
- Tests, robots and picture tools should skip it: don't add it when the game runs headless or with a test argument, and keep one test that does play it.
- It sits on layer 120, and works from Godot 4.4 on, in Forward+ and Compatibility. `done` comes at 5.0 s; the node frees itself when the chime has rung out (7 s).
- For a picture at one moment: `intro.playing = false; intro.t = 3.2`.
- If the title used to say who made the game, the intro takes that over.
