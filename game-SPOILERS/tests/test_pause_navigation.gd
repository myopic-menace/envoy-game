extends SceneTree

const Game = preload("res://main.gd")
class TestGame extends "res://main.gd":
	func _codex_list() -> Array:
		return []
	func _journey_lines() -> Array:
		return []

var failures := 0
var checks := 0
func _check(ok: bool, reason: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(reason)

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for action in ["up", "down", "ok", "tabl", "tabr", "pause", "esc", "back", "right", "left", "log", "hint", "map", "journal"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	var g := TestGame.new()
	g.fx_off = true
	var titles: Array[String] = ["Codex and missions", "Journey so far"]
	for title in titles:
		g._open_pause(Game.St.PLAY)
		var selected := g._pause_items().find(title)
		g.menu_i = selected
		g.virt.append("ok")
		g._u_pause()
		_check(g.st == (Game.St.CODEX if title == titles[0] else Game.St.JOURNEY), "Open " + title)
		g.virt.append("back")
		if title == titles[0]:
			g._u_codex()
		else:
			g._u_journey()
		_check(g.st == Game.St.PAUSE and g.menu_i == selected, "Close returns to Pause with existing focus: " + title)
		g.virt.append("back")
		g._u_pause()
		_check(g.st == Game.St.PLAY, "Only closing Pause resumes play")
	# how a small game is played, asked for in the middle of one
	g._open_pause(Game.St.MINI)
	g.menu_i = g._pause_items().find("How to play")
	_check(g.menu_i > 0, "A small game's pause menu says how it's played")
	g.virt.append("ok")
	g._u_pause()
	_check(g.how_on and g.st == Game.St.PAUSE, "It opens over the pause menu")
	g.virt.clear()
	g.virt.append("back")
	g._u_pause()
	_check(not g.how_on and g.st == Game.St.PAUSE, "Back goes to the pause menu, not into the game")
	g._open_pause(Game.St.PLAY)
	_check(not "How to play" in g._pause_items(), "And only a small game has one")
	# a stick resting off centre lets go; anything held on purpose doesn't
	g.joys = [0]
	for lean in [[0.5, true], [0.95, false]]:
		var e := InputEventJoypadMotion.new()
		e.axis = JOY_AXIS_LEFT_X
		e.axis_value = lean[0]
		if InputMap.action_get_events("right").is_empty():
			var m := InputEventJoypadMotion.new()
			m.axis = JOY_AXIS_LEFT_X
			m.axis_value = 1.0
			InputMap.action_add_event("right", m)
			InputMap.action_set_deadzone("right", 0.45)
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		_check(Input.is_action_pressed("right"), "A stick at %s walks" % lean[0])
		for i in 70:
			g._still(0.1)
			if i == 60:
				_check(Input.is_action_pressed("right"), "And goes on walking for a while")
		for i in 6000:
			g._still(0.1)
		_check(Input.is_action_pressed("right") != lean[1], "Ten minutes at %s" % lean[0])
	var back_to := InputEventJoypadMotion.new()
	back_to.axis = JOY_AXIS_LEFT_X
	back_to.axis_value = 0.3
	Input.parse_input_event(back_to)
	Input.flush_buffered_events()
	g._still(0.1)
	back_to = back_to.duplicate()
	back_to.axis_value = 0.55
	Input.parse_input_event(back_to)
	Input.flush_buffered_events()
	g._still(0.1)
	_check(Input.is_action_pressed("right"), "And it walks again the moment it's moved")
	g.joys = []
	g.st = Game.St.CODEX
	g.codex_back = Game.St.PLAY
	g.virt.append("back")
	g._u_codex()
	_check(g.st == Game.St.PLAY, "Codex opened directly can still close to play")
	g.jdata = {"fixture": {"cat": "Records"}}
	g.dterm_id = "fixture"
	g._open_term()
	g.virt.append("back")
	g._u_codex()
	_check(g.st == Game.St.DIALOG, "Closing a glossary term returns to conversation")
	g.free()
	print("Pause navigation: %d checks; failures=%d" % [checks, failures])
	quit(0 if failures == 0 else 1)
