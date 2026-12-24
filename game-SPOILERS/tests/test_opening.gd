extends "res://main.gd"
# The studio's intro, "for Megan" and the title come in that order, every start; any button
# hurries them along, and none of those presses lands on the menu.

var fails := 0

func ok(b: bool, what: String) -> void:
	print("ok   " if b else "FAIL ", what)
	if not b:
		fails += 1

func _ready() -> void:
	fx_off = false
	super._ready()
	_t.call_deferred()

func wait(s: float) -> void:
	var till := time + s
	while time < till:
		await get_tree().process_frame

func press() -> void:
	for down in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = JOY_BUTTON_A
		e.pressed = down
		Input.parse_input_event(e)
		for i in 2:
			await get_tree().process_frame

func _t() -> void:
	ok(intro != null and st == St.OPEN, "the studio's intro comes first")
	ok(cur_music == "", "and Envoy's own tune waits for it")
	await wait(2.0)
	ok(open_t == 0.0, "the dedication waits its turn")
	await wait(4.0)
	ok(intro == null and st == St.OPEN and open_t > 1.0, "then the dedication")
	ok(cur_music == "title", "with the title's tune")
	await wait(3.0)
	ok(st == St.TITLE and not opening.ready() or opening.t > 2.0, "then the title")
	await wait(3.0)
	ok(opening.paint.visible and opening.ready(), "with its painting and its menu")
	for i in 31:
		opening.t = float(i)
		await get_tree().process_frame
		ok(opening.night(fposmod(i, 30.0) / 30.0) == (1.0 if i > 12 and i <= 21 else 0.0) or i in [7, 8, 9, 10, 11, 12, 22, 23, 24, 25, 26], "dusk, night and morning, second %d" % i)
	# again, by somebody in a hurry
	intro_on = false
	_studio()
	await wait(0.6)
	await press()
	ok(intro != null and intro_on and st == St.OPEN, "a button skips the studio's part")
	await press()
	ok(st == St.OPEN, "and can't skip two things at once")
	await wait(1.2)
	await press()
	ok(st == St.TITLE and opening.t < 1.0, "the next one skips the dedication")
	await press()
	ok(st == St.TITLE and opening.ready(), "the next brings the menu in, and chooses nothing")
	menu_i = _title_items().find("Settings")
	await press()
	ok(st == St.OPTIONS and not opening.shown(), "and after that they choose")
	await get_tree().process_frame
	ok(not opening.paint.visible, "the painting goes away with the title")
	_to_title()
	await get_tree().process_frame
	ok(st == St.TITLE and intro == null and opening.ready(), "coming back later, the title is just there")
	wd_run = false
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit(1 if fails > 0 else 0)
