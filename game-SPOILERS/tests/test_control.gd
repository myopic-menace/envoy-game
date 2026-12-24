extends "res://main.gd"
# Controllers that come back under another number, losing one mid-scene, the
# back button on the character screen, pausing inside an activity, and the
# talk box's motion.
var fails := 0
func ok(c: bool, what: String) -> void:
	print(("PASS " if c else "FAIL ") + what)
	if not c:
		fails += 1
func _ready() -> void:
	super()
	_t.call_deferred()
func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame
# A real button press from controller number `dev`, held for a frame.
func pad(b: int, dev: int) -> void:
	for down in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = b
		e.device = dev
		e.pressed = down
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await frames(2)
func fresh() -> void:
	pname = "Ev"
	_new_state()
	S["launched"] = true
	st = St.PLAY
	confirm = { }
	toasts.clear()

func _t() -> void:
	await frames(4)
	# Every controller button works whatever number the controller has.
	for dev in [0, 1, 5]:
		fresh()
		await frames(2)
		await pad(JOY_BUTTON_START, dev)
		ok(st == St.PAUSE, "controller %d: Start pauses" % dev)
		await pad(JOY_BUTTON_B, dev)
		ok(st == St.PLAY, "controller %d: B resumes" % dev)
		start_dialog("helm_1")
		dchars = 9999
		await pad(JOY_BUTTON_A, dev)
		ok(dmode == "choice", "controller %d: A moves a conversation on" % dev)
		await pad(JOY_BUTTON_DPAD_DOWN, dev)
		ok(dsel == 1, "controller %d: the D-pad moves through the choices" % dev)
	cfg["swap"] = 1
	binds.apply()
	fresh()
	_open_pause(St.PLAY)
	await pad(JOY_BUTTON_A, 3)
	ok(st == St.PLAY, "swapped confirm and back also answer any controller")
	cfg["swap"] = 0
	binds.apply()
	# Losing the last controller says so where it can be seen, and can be undone.
	for s in [St.PLAY, St.DIALOG, St.CARDS]:
		fresh()
		if s == St.DIALOG:
			start_dialog("helm_1")
		elif s == St.CARDS:
			_show_cards([["sys", "One.", "title"], ["sys", "Two.", "title"]], func (): st = St.PLAY)
		_on_joy(0, false)
		ok(st == St.PAUSE and pause_back == s and joy_lost, "losing the controller pauses state %d and says why" % s)
		await frames(3)
		_on_joy(1, true)
		ok(not joy_lost, "and the notice goes when one comes back")
		await pad(JOY_BUTTON_A, 1)
		ok(st == s, "and play carries on from where it was (%d)" % st)
	# Pausing inside an activity keeps it, and leaving puts it down untouched.
	fresh()
	_do("mini:walk>wn_done")
	await frames(2)
	mini.phase = "play"
	await pad(JOY_BUTTON_START, 0)
	ok(st == St.PAUSE and pause_back == St.MINI and not mini.done, "Start pauses an activity instead of ending it")
	await frames(3)
	await pad(JOY_BUTTON_B, 0)
	ok(st == St.MINI and not mini.done and mini.phase == "play", "and it carries on")
	await pad(JOY_BUTTON_START, 0)
	menu_i = _pause_items().find("Leave this activity")
	await pad(JOY_BUTTON_A, 0)
	await frames(2)
	ok(st == St.PLAY and not S.has("mg_walk"), "leaving it goes back to the room without counting it (%d)" % st)
	# The name and the character screen step back one at a time.
	_to_create()
	_start_name()
	name_buf = "Al"
	await pad(JOY_BUTTON_B, 0)
	ok(name_buf == "A" and name_edit, "back rubs out a letter")
	await pad(JOY_BUTTON_B, 0)
	await pad(JOY_BUTTON_B, 0)
	ok(st == St.CREATE and not name_edit, "with no letters left it steps back to the character screen")
	await pad(JOY_BUTTON_B, 0)
	ok(st == St.TITLE, "and from there to the title")
	_to_create()
	pname = "Al"
	_start_name()
	name_buf = ""
	await pad(JOY_BUTTON_B, 0)
	ok(st == St.CREATE and not name_edit and pname == "Al", "an emptied name keeps the one you had")
	await pad(JOY_BUTTON_B, 0)
	ok(st == St.CREATE and not confirm.is_empty(), "leaving a named ambassador asks first")
	await pad(JOY_BUTTON_B, 0)
	ok(st == St.CREATE and confirm.is_empty(), "and can be called off")
	# Motion: starts low, settles, and never holds up the text.
	fresh()
	fx_off = false
	await frames(2)
	start_dialog("helm_1")
	await frames(1)
	ok(talk_in < 1.0, "the talk box rises when a conversation opens")
	await frames(40)
	ok(talk_in == 1.0 and face_in == 1.0, "and settles")
	# Pressing on and on doesn't answer the screen that turns up in the middle of it.
	for b in [JOY_BUTTON_A, JOY_BUTTON_B]:
		fresh()
		_do("mini:walk>wn_done")
		await frames(2)
		await pad(b, 0)
		ok(st == St.MINI and mini.phase == "intro", "an activity's first page can't be hurried past by accident")
		for i in 6: # five presses a second, for a little over a second
			await frames(8)
			await pad(b, 0)
			ok(st == St.MINI and mini.phase == "intro", "nor by keeping on")
		await frames(40)
		await pad(b, 0)
		ok((st == St.PLAY) if b == JOY_BUTTON_B else (mini.phase == "play"), "and answers when it's been there a moment")
	fresh()
	_do("mini:walk>wn_done")
	mini.phase = "play"
	mini.done = true
	mini.summary = "Done."
	await frames(3)
	ok(st == St.DIALOG and dnode_id == "_mg", "how it went is told")
	await pad(JOY_BUTTON_A, 0)
	await pad(JOY_BUTTON_A, 0)
	ok(st == St.DIALOG and dnode_id == "_mg", "and stays up long enough to be read")
	await frames(40)
	await pad(JOY_BUTTON_A, 0)
	await pad(JOY_BUTTON_A, 0)
	ok(dnode_id != "_mg" or st != St.DIALOG, "but no longer than that")
	fresh()
	end_info = { "head": "", "title": "", "rows": [] }
	st = St.SUMMARY
	await frames(2)
	await pad(JOY_BUTTON_B, 0)
	ok(st == St.SUMMARY and fx_phase == 0, "the page at the end of a chapter doesn't quit at once")
	# Coming to a new place can be hurried along, and still arrives.
	fresh()
	shown_loc = "space"
	S["loc"] = "sedge"
	warp("lume", 51, 47.3, "d")
	ok(warp_travel, "a new place is announced")
	while warp_t < 1.0:
		await frames(1)
	await pad(JOY_BUTTON_A, 0)
	ok(st == St.WARP and warp_t >= 2.3, "A moves it along")
	while st == St.WARP:
		await frames(1)
	ok(st == St.PLAY and map_id == "lume", "and there you are")
	fx_off = true
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
