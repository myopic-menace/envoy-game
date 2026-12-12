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
