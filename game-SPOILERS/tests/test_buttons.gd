extends "res://main.gd"
# Any button can be given any job, the screen always says the right name for it, nobody can be
# locked out, and the settings file remembers. And the mouse can do what a controller can.

var fails := 0

func ok(b: bool, what: String) -> void:
	print("ok   " if b else "FAIL ", what)
	if not b:
		fails += 1

func _ready() -> void:
	super._ready()
	_t.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func pad(b: int, down: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = b as JoyButton
	e.pressed = down
	Input.parse_input_event(e)

func tap(b: int) -> void:
	pad(b, true)
	await frames(2)
	pad(b, false)
	await frames(2)

func trigger(v: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = JOY_AXIS_TRIGGER_LEFT
	e.axis_value = v
	Input.parse_input_event(e)
	await frames(2)

func type(k: int) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = k as Key
		e.keycode = k as Key
		e.pressed = down
		Input.parse_input_event(e)
		await frames(2)

func click(p: Vector2, down := true) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = p
	e.global_position = p
	e.pressed = down
	_input(e)
	await frames(1)

func does(act: String, b: int) -> bool:
	for e in InputMap.action_get_events(act):
		if e is InputEventJoypadButton and e.button_index == b:
			return true
	return false

# A question that's come back to is still standing there: the choices are up at once.
func t_asked() -> void:
	_new_state()
	S["has_quill"] = true
	start_dialog("rc_li_hub")
	ok(dmode == "text", "a question is read out the first time")
	while dmode == "text":
		dchars = 9999
		_dialog_ok()
	var other: Dictionary = dchoices[0]
	_dialog_ok()
	var guard := 0
	while dnode_id != "rc_li_hub" and st == St.DIALOG and guard < 20:
		dchars = 9999
		_dialog_ok()
		guard += 1
	ok(dnode_id == "rc_li_hub" and dmode == "choice", "and not the second (after '%s')" % other["t"])
	_end_dialog()
	start_dialog("rc_li_hub")
	ok(dmode == "text", "but it is another day")
	_end_dialog()

func _t() -> void:
	t_asked()
	await frames(5)
	# as they come
	kb_mode = false
	ok(_gl("A") == "A" and _gl("Map") == "L1" and _gl("Run") == "B" and _gl("Start") == "Start", "the usual names")
	kb_mode = true
	ok(_gl("A") == "Enter" and _gl("B") == "Esc" and _gl("X") == "C" and _gl("Map") == "M" and _gl("Run") == "Shift" and _gl("L1") == "Q", "the usual keys")
	ok(does("ok", JOY_BUTTON_A) and does("back", JOY_BUTTON_B), "the usual buttons")
	cfg["swap"] = 1
	_apply_cfg()
	kb_mode = false
	ok(does("ok", JOY_BUTTON_B) and does("back", JOY_BUTTON_A) and _gl("A") == "B", "swapped")
	cfg["swap"] = 0
	_apply_cfg()

	# a new job for a button, asked for with the controller
	st = St.OPTIONS
	set_page = SET_PAGES.find("Controls")
	opt_i = 0
	while _set_rows()[opt_i][0] != "@binds":
		opt_i += 1
	await tap(JOY_BUTTON_A)
	ok(st == St.BINDS and binds.tab == 0, "the page opens on the controller")
	binds.sel = binds.rows().find("hint")
	await tap(JOY_BUTTON_A)
	ok(binds.asking == "hint", "it asks")
	await tap(JOY_BUTTON_DPAD_UP)
	ok(binds.asking == "hint", "the d-pad can't be given away")
	await tap(JOY_BUTTON_A)
	ok(binds.asking == "" and does("hint", JOY_BUTTON_A) and does("ok", JOY_BUTTON_Y) and not does("ok", JOY_BUTTON_A), "the two change places")
	ok(_gl("Y") == "A" and _gl("A") == "Y", "and so do their names")
	await frames(30)
	ok(st == St.BINDS and binds.asking == "", "the press that answered does nothing else")
	binds.sel = binds.rows().find("run")
	await tap(JOY_BUTTON_Y)
	await trigger(1.0)
	await trigger(0.0)
	ok(binds.button("run") == binds.TRIGGER and _gl("Run") == "L2", "a trigger will do")
	await frames(30)
	await trigger(1.0)
	ok(Input.is_action_pressed("run"), "and it runs")
	await trigger(0.0)
	# nobody is left with nothing
	var used := { }
	for a in binds.PAD:
		used[binds.button(a)] = true
	ok(used.size() == binds.PAD.size(), "every job has a button of its own")
	# it's remembered
	_load_settings()
	ok(does("hint", JOY_BUTTON_A) and binds.button("run") == binds.TRIGGER, "it's in the settings file")
	cfg["swap"] = 0
	binds.reset()
	ok(does("ok", JOY_BUTTON_A) and _gl("Run") == "B", "put back")

	# the keyboard
	await frames(30)
	kb_mode = true
	binds.open()
	st = St.BINDS
	ok(binds.tab == 1, "the page opens on the keyboard")
	binds.sel = binds.rows().find("journal")
	await type(KEY_ENTER)
	ok(binds.asking == "journal", "it asks for a key")
	await type(KEY_UP)
	ok(binds.asking == "journal", "the arrows can't be given away")
	await type(KEY_M)
	ok(_gl("X") == "M" and _gl("Map") == "C", "keys change places too")
	await frames(30)
	binds.sel = binds.rows().find("hint")
	await type(KEY_ENTER)
	await type(KEY_ESCAPE)
	ok(binds.asking == "" and _gl("Y") == "H" and st == St.BINDS, "Esc leaves it as it was")
	await frames(30)
	binds.sel = binds.rows().find("hint")
	await type(KEY_ENTER)
	binds.left = 0.01
	await frames(3)
	ok(binds.asking == "" and _gl("Y") == "H", "so does waiting")
	await frames(30)
	await type(KEY_ESCAPE)
	ok(st == St.OPTIONS, "and Esc goes back")
	for bad in [null, 7, { "pad": 3 }, { "pad": { "ok": "x", "hop": 3 } }, { "pad": { "ok": 2.0, "back": 2.0 } }]:
		binds.restore(bad)
		binds.apply()
	ok(does("ok", 2) and not does("back", 2), "a broken settings file does no harm")
	binds.restore(null)
	binds.apply()
	for p in SET_PAGES:
		for q in SET_ROWS[p]:
			ok(SET_ABOUT.has(q[0]), "%s is explained" % q[1])

	# walking with the mouse
	_new_state()
	S["seen_campus"] = true
	_set_map("dorm", 12.0, 9.0, "d")
	st = St.PLAY
	fx_phase = 0
	await frames(3)
	var m: Transform2D = world.get_global_transform()
	var way := ppos
	for a in [Vector2(40, 0), Vector2(-40, 0), Vector2(0, 40), Vector2(0, -40)]:
		var clear := true
		for i in 9:
			clear = clear and not _blocked(ppos + a * i / 8.0)
		if clear:
			way = ppos + a
			break
	ok(way != ppos, "there's room to walk")
	await click(m * way)
	await click(m * way, false)
	await frames(180)
	ok(ppos.distance_to(way) < 7.0 or st != St.PLAY, "a click on the floor walks there (%.0f off)" % ppos.distance_to(way))
	# and up to something, and talks
	var who = null
	for a in actors:
		if a["e"]["kind"] != "door" and str(a["e"].get("node", "")) != "" and _vis(a["e"]) and not a["e"].get("auto", false):
			who = a
			var c: Vector2 = _zone(a).get_center()
			for off in [Vector2(0, 34), Vector2(34, 0), Vector2(-34, 0), Vector2(0, -34)]:
				if not _blocked(c + off) and not _blocked(c + off * 0.8):
					ppos = c + off
					break
	await frames(40)
	st = St.PLAY
	await click(world.get_global_transform() * _zone(who).get_center())
	await click(Vector2.ZERO, false)
	var t := 0
	while st == St.PLAY and t < 240:
		t += 1
		await frames(1)
	ok(st == St.DIALOG, "a click on something goes and looks at it")
	ok(not way_on, "and then the walk's over")
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
