extends "res://main.gd"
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
func _t() -> void:
	await frames(5)
	pname = "Ev"
	_new_state()
	S["name"] = "Ev"
	S["loc"] = "sedge"
	S["m"] = { "s_rill": 0 }
	_set_map("lume", 34.0, 25.0, "d")
	st = St.PLAY
	ingame = true
	await frames(2)
	_save()
	st = St.TITLE
	ingame = false
	await frames(2)
	fx_off = false
	var t0 := Time.get_ticks_msec()
	_continue_game()
	ok(fx_quick, "quick continue armed")
	await frames(45)
	Input.action_press("ok")
	await frames(1)
	Input.action_release("ok")
	var g := 0
	while fx_phase != 0 and g < 600:
		await frames(1)
		g += 1
	var dt := Time.get_ticks_msec() - t0
	ok(st == St.PLAY or st == St.DIALOG, "in play after continue, state %d" % st)
	ok(dt < 2600, "continue skipped in %d ms" % dt)
	ok(banner_t > 0.0, "place banner shown after skip")
	# summary save and quit
	if st == St.DIALOG:
		_end_dialog()
		await frames(2)
	end_world = "sedge"
	st = St.SUMMARY
	await frames(2)
	virt.append("back")
	g = 0
	while st != St.TITLE and g < 200:
		await frames(1)
		g += 1
	ok(st == St.TITLE and end_world == "", "summary B saves and returns to title (st %d)" % st)
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
