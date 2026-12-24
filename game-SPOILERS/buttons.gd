extends RefCounted

# Which button does what, and what to call it on the screen. Everything that names a button
# asks here, so a changed one is right everywhere: in the hints, the instructions and the prompts.
#
# A few things can't be changed, so that nobody can lock themselves out: the stick and the
# arrow keys always move, and Enter and Esc always confirm and go back.

const TRIGGER := 100 # triggers are axes; here they're buttons 100 (left) and 101 (right)
const PAD := {
	"ok": JOY_BUTTON_A, "back": JOY_BUTTON_B, "run": TRIGGER + 1, "journal": JOY_BUTTON_X, "hint": JOY_BUTTON_Y,
	"tabl": JOY_BUTTON_LEFT_SHOULDER, "tabr": JOY_BUTTON_RIGHT_SHOULDER, "pause": JOY_BUTTON_START,
}
const KEYS := {
	"up": [KEY_W], "down": [KEY_S], "left": [KEY_A], "right": [KEY_D],
	"ok": [KEY_SPACE, KEY_Z], "back": [KEY_X, KEY_BACKSPACE], "run": [KEY_SHIFT], "journal": [KEY_C, KEY_J, KEY_TAB], "hint": [KEY_H],
	"map": [KEY_M], "log": [KEY_L], "tabl": [KEY_Q], "tabr": [KEY_E],
}
const ALWAYS := {
	"up": [KEY_UP], "down": [KEY_DOWN], "left": [KEY_LEFT], "right": [KEY_RIGHT], "ok": [KEY_ENTER, KEY_KP_ENTER], "esc": [KEY_ESCAPE], "pause": [KEY_P],
}
const NAMES := {
	"up": "Up", "down": "Down", "left": "Left", "right": "Right", "ok": "Talk, look, confirm", "back": "Back, next line", "run": "Run (hold)",
	"journal": "Codex and missions", "hint": "Hint", "map": "Map and travel", "log": "Conversation log", "tabl": "Previous page", "tabr": "Next page", "pause": "Pause",
}
const PAD_NAMES := { "tabl": "Map, previous page", "tabr": "Log, next page, fast-forward", "back": "Back (hold to run)", "run": "Run as well (hold)" }
# The names used in the game's own text: {A}, {X}, {Map} and so on.
const SAID := { "A": "ok", "B": "back", "X": "journal", "Y": "hint", "L1": "tabl", "R1": "tabr", "Start": "pause", "Run": "run", "Map": "map", "Log": "log" }

var main
var pad := { } # only what has been changed
var keys := { }

# The page.
var tab := 0
var sel := 0
var asking := "" # waiting for a button for this
var left := 0.0
var rest := 0.0
var told := ""

func button(act: String) -> int:
	if pad.has(act):
		return int(pad[act])
	if main._c("swap") == 1 and act in ["ok", "back"]:
		return PAD["back" if act == "ok" else "ok"]
	return PAD[act]

func key(act: String) -> int:
	return int(keys[act]) if keys.has(act) else int(KEYS[act][0])

func apply() -> void:
	for act in NAMES.keys() + ["esc"]:
		if not InputMap.has_action(act):
			InputMap.add_action(act, 0.45)
		for e in InputMap.action_get_events(act):
			if e is InputEventKey or PAD.has(act):
				InputMap.action_erase_event(act, e)
		for k in ALWAYS.get(act, []) + ([keys[act]] if keys.has(act) else KEYS.get(act, []).filter(func(q): return not keys.values().has(q))):
			var e := InputEventKey.new()
			e.physical_keycode = int(k) as Key
			e.device = -1
			InputMap.action_add_event(act, e)
		if PAD.has(act):
			var b := button(act)
			if b >= TRIGGER:
				var e := InputEventJoypadMotion.new()
				e.axis = (JOY_AXIS_TRIGGER_LEFT if b == TRIGGER else JOY_AXIS_TRIGGER_RIGHT)
				e.axis_value = 1.0
				e.device = -1
				InputMap.action_add_event(act, e)
			elif b >= 0:
				var e := InputEventJoypadButton.new()
				e.button_index = b as JoyButton
				e.device = -1
				InputMap.action_add_event(act, e)

func save() -> Dictionary:
	return { "pad": pad, "keys": keys }

# From the settings file; anything that makes no sense is left out.
func restore(d) -> void:
	pad = { }
	keys = { }
	if not (d is Dictionary):
		return
	for q in [["pad", pad, PAD], ["keys", keys, KEYS]]:
		var from = d.get(q[0], { })
		if from is Dictionary:
			for act in from:
				if q[2].has(act) and (from[act] is float or from[act] is int) and not q[1].values().has(int(from[act])):
					q[1][act] = int(from[act])

func rows() -> Array:
	return (PAD if tab == 0 else KEYS).keys() + ["@reset", "@back"]

# Gives an action a button. Whatever had it gets the old one, so nothing is ever without.
func give(act: String, what: int, on_pad: bool) -> void:
	var d: Dictionary = pad if on_pad else keys
	var now := { }
	for a in (PAD if on_pad else KEYS):
		now[a] = button(a) if on_pad else key(a)
	var old: int = now[act]
	for a in now:
		if a != act and now[a] == what:
			d[a] = old
	d[act] = what
	apply()

func reset() -> void:
	if tab == 0:
		pad.clear()
		main.cfg["swap"] = 0
	else:
		keys.clear()
	apply()

# ---------------------------------------------------------------- names
func pad_name(b: int) -> String:
	var g: int = main._c("glyph")
	if b >= 0 and b < 4:
		return [["A", "B", "X", "Y"], ["Cross", "Circle", "Square", "Triangle"], ["B", "A", "Y", "X"]][g][b]
	var n: Array = {
		JOY_BUTTON_BACK: ["View", "Create", "Minus"], JOY_BUTTON_START: ["Start", "Options", "Plus"], JOY_BUTTON_LEFT_STICK: ["L3", "L3", "L3"], JOY_BUTTON_RIGHT_STICK: ["R3", "R3", "R3"],
		JOY_BUTTON_LEFT_SHOULDER: ["L1", "L1", "L"], JOY_BUTTON_RIGHT_SHOULDER: ["R1", "R1", "R"], TRIGGER: ["L2", "L2", "ZL"], TRIGGER + 1: ["R2", "R2", "ZR"],
		JOY_BUTTON_TOUCHPAD: ["Pad", "Pad", "Pad"], JOY_BUTTON_MISC1: ["Share", "Mic", "Capture"],
	}.get(b, [])
	return "Btn %d" % b if n.is_empty() else str(n[g])

func key_name(k: int) -> String:
	return str({ KEY_ESCAPE: "Esc", KEY_ENTER: "Enter", KEY_BACKSPACE: "Bksp", KEY_CTRL: "Ctrl", KEY_CAPSLOCK: "Caps", KEY_DELETE: "Del", KEY_PAGEUP: "PgUp", KEY_PAGEDOWN: "PgDn" }.get(k, OS.get_keycode_string(k as Key)))

# What a button is called just now, on whatever is being played with.
func label(letter: String) -> String:
	if not SAID.has(letter):
		return letter
	var act: String = SAID[letter]
	if main.kb_mode:
		if act == "pause" or act == "back" and not keys.has("back"):
			return "Esc"
		if act == "ok" and not keys.has("ok"):
			return "Enter"
		return key_name(key(act))
	return pad_name(face(letter))

# Which button on the controller, or -1 for something that isn't one.
func face(letter: String) -> int:
	if not SAID.has(letter):
		return -1
	var act: String = { "Map": "tabl", "Log": "tabr" }.get(letter, SAID[letter])
	if act == "run" and not pad.has("run"):
		act = "back"
	return button(act)

# ---------------------------------------------------------------- the page
func open() -> void:
	tab = 1 if main.kb_mode else 0
	sel = 0
	asking = ""
	told = ""

func update(d: float) -> void:
	rest = maxf(0.0, rest - d)
	if asking != "":
		left -= d
		if left <= 0.0:
			asking = ""
			rest = 0.2
			told = "Left as it was."
		return
	if rest > 0.0:
		return
	var n := rows().size()
	if main._just("tabl") or main._just("tabr"):
		tab = 1 - tab
		sel = 0
		told = ""
		main._sfx("move", -12)
		return
	if main._rep("down"):
		sel = (sel + 1) % n
		main._sfx("move", -12)
	if main._rep("up"):
		sel = (sel + n - 1) % n
		main._sfx("move", -12)
	if main._just("back") or main._just("pause"):
		_leave()
	elif main._just("ok"):
		main._sfx("ok", -10)
		match rows()[sel]:
			"@back":
				_leave()
			"@reset":
				reset()
				main._save_settings()
				told = "Everything's back where it started."
			var act:
				asking = act
				left = 6.0
				told = ""

func _leave() -> void:
	main._sfx("back", -10)
	main.st = main.St.OPTIONS

# Something was pressed while the page was waiting for it. Answers whether it was wanted.
func heard(ev: InputEvent) -> bool:
	if asking == "":
		return false
	if tab == 1 and ev is InputEventKey:
		if not ev.pressed or ev.echo:
			return true
		var k: int = ev.physical_keycode if ev.physical_keycode != 0 else ev.keycode
		if k == KEY_ESCAPE:
			told = "Left as it was."
		elif k in [KEY_P, KEY_ENTER, KEY_KP_ENTER, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT] or k >= KEY_F1 and k <= KEY_F12:
			told = "%s always does the same thing. Try another." % key_name(k)
			main._sfx("back", -8)
			left = 6.0
			return true
		else:
			_got(k, false)
			return true
	elif tab == 0 and ev is InputEventKey and ev.pressed and ev.physical_keycode == KEY_ESCAPE:
		told = "Left as it was."
	elif tab == 0 and ev is InputEventJoypadButton:
		if not ev.pressed:
			return true
		var b: int = ev.button_index
		if b in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_GUIDE]:
			told = "That one always does the same thing. Try another."
			main._sfx("back", -8)
			left = 6.0
			return true
		_got(b, true)
		return true
	elif tab == 0 and ev is InputEventJoypadMotion and ev.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]:
		if ev.axis_value > 0.6:
			_got(TRIGGER + (0 if ev.axis == JOY_AXIS_TRIGGER_LEFT else 1), true)
		return true
	else:
		return ev is InputEventKey or ev is InputEventJoypadButton
	asking = ""
	rest = 0.25
	return true

func _got(what: int, on_pad: bool) -> void:
	give(asking, what, on_pad)
	told = "%s: %s." % [_name(asking), pad_name(what) if on_pad else key_name(what)]
	asking = ""
	rest = 0.25
	main._sfx("mission", -12)
	main._save_settings()

func _name(act: String) -> String:
	return str(PAD_NAMES.get(act, NAMES[act])) if tab == 0 else str(NAMES[act])

func draw(c: CanvasItem) -> void:
	main._scene(c, "space_transit", 0.5)
	main._ctxt(c, 42, "Change the buttons", 22, main.C_TEXT)
	for i in 2:
		var r := Rect2(202 + i * 122, 54, 114, 22)
		main._box(c, r, main.C_AMBER if i == tab else Color(1, 1, 1, 0.07))
		main._ctxt(c, 70, ["Controller", "Keyboard"][i], 14, main.C_INK if i == tab else main.C_DIM, r.position.x, r.size.x)
		main._hit(r, "bind-tab", i)
	main._txt(c, Vector2(192 - main.font.get_string_size(main._gl("L1"), HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x, 70), main._gl("L1"), 12, main.C_DIM)
	main._txt(c, Vector2(448, 70), main._gl("R1"), 12, main.C_DIM)
	var all := rows()
	var step := minf(25.0, 270.0 / all.size())
	main._panel(c, Rect2(130, 84, 380, 12 + all.size() * step))
	for i in all.size():
		var act: String = all[i]
		var y := 90.0 + step * (i + 0.5) + 5.0
		var on := i == sel
		var r := Rect2(136, y - step / 2.0 - 4.0, 368, step - 1.0)
		main._hit(r, "bind", i)
		if on:
			main._ebar(c, "bind", r, Color(1, 1, 1, 0.08))
		if act.begins_with("@"):
			main._txt(c, Vector2(152, y), { "@reset": "Put them all back", "@back": "Back" }[act], 14, main.C_AMBER if on else main.C_DIM)
			continue
		main._txt(c, Vector2(152, y), _name(act), 14, main.C_AMBER if on else main.C_TEXT)
		var changed: bool = (pad if tab == 0 else keys).has(act)
		var what: String = "press one..." if asking == act else (pad_name(button(act)) if tab == 0 else key_name(key(act)))
		main._ctxt(c, y, what, 14, main.C_AMBER if on or changed else main.C_DIM, 390, 110)
	if asking != "":
		main._ctxt(c, 380, "Press the %s for: %s. (%d)" % ["button" if tab == 0 else "key", _name(asking), int(ceil(left))], 13, main.C_AMBER)
		main._ctxt(c, 394, told, 11, main.C_TEAL)
		return
	if told != "":
		main._ctxt(c, 372 if tab == 0 else 377, told, 12, main.C_TEAL)
	main._btns(c, 388, [["A", "Change"], ["B", "Back"]])
