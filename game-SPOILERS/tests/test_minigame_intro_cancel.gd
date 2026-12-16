extends SceneTree
# Run with Godot 4.4.1 --headless and a disposable user data directory.
const Game = preload("res://main.gd")
const Mini = preload("res://minigames.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func run() -> void:
	var g := Game.new()
	root.add_child(g)
	g.set_process(false)
	g.sim_mode = true
	g._new_state()
	g.fx_phase = 0
	g.nodes["_cancel_probe"] = {"who": "sys", "t": "Finished", "to": "", "set": ["cancel_probe_progress"]}
	for kind in Mini.INTRO:
		var key := "mg_" + str(kind)
		g.S.erase(key)
		g.S.erase("cancel_probe_progress")
		g._goto("!mini:" + str(kind) + ">_cancel_probe")
		check(g.st == Game.St.MINI and g.mini.phase == "intro", "Opened activity intro: " + str(kind))
		g.virt.append("back")
		g._process(0.016)
		check(g.st == Game.St.PLAY, "Cancel returns to play: " + str(kind))
		check(not g.S.has(key), "Cancel records no result: " + str(kind))
		if g.st == Game.St.DIALOG and g.dnode_id == "_mg":
			g._goto(g.dnode.get("to", ""))
		check(not g.S.has("cancel_probe_progress"), "Cancel does not run follow-up: " + str(kind))
		g.S[key] = 123
		g._goto("!mini:" + str(kind) + ">_cancel_probe")
		g.virt.append("back")
		g._process(0.016)
		check(g.S.get(key) == 123, "Cancel preserves an earlier result: " + str(kind))
	# An intentional skip after starting is still a scored path and reaches the follow-up.
	g.sim_mode = false
	g.cfg["skipok"] = 1
	g._goto("!mini:pilot>_cancel_probe")
	g.virt.append("ok")
	g._process(0.016)
	check(g.mini.phase == "play" and g.st == Game.St.MINI, "Reopening and starting works")
	g.mini.struggle = 3
	g.virt.append("hint")
	g._process(0.016)
	check(g.st == Game.St.DIALOG and g.S.get("mg_pilot") == 79, "Intentional skip still records result")
	if g.st == Game.St.DIALOG and g.dnode_id == "_mg":
		g._goto(g.dnode.get("to", ""))
	check(g.S.has("cancel_probe_progress"), "Intentional skip still runs follow-up")
	print("MINIGAME INTRO CANCEL: %d checks, %d failed" % [checks, failures])
	await preload("res://tests/audio_cleanup.gd").finish(g)
	quit(0 if failures == 0 else 1)
