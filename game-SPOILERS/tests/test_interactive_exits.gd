extends SceneTree
# godot --headless --path game-SPOILERS --script res://tests/test_interactive_exits.gd
var g
var errors := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		errors += 1
		push_error(what)

func run() -> void:
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	await process_frame
	await process_frame
	g._new_state()
	g.st = g.St.PLAY
	g._set_map("ship", 12.0, 12.2, "d")
	for pair in g.nodes["e_hatch"]["branch"]:
		var cond := str(pair[0])
		if not cond.begins_with("loc=="):
			continue
		g.S["loc"] = cond.substr(5)
		g.S["m"] = {"wayfinding_test": 0}
		var rows: Array = g._map_exit_rows()
		check(rows.size() == 1 and rows[0]["label"] == "Boarding hatch", "Missing usable hatch on " + cond)
		var hint: String = g._where_text()
		check(hint.contains("boarding hatch") and not rows.is_empty() and g.obj.get("pos") == rows[0]["pos"], "Hatch cue and Exits marker disagree on " + cond)
		g._hint(2)
		check(str(g.nodes["_hint"]["t"]) == hint, "Exact hint mixed in unrelated story directions on " + cond)
	g.S["loc"] = "space"
	g.S["launched"] = true
	check(g._map_exit_rows().is_empty() and g._where_text() == "", "Showed sealed hatch during flight")
	g.S.erase("loc")
	g.S.erase("launched")
	g.S["m"] = {"launch": 0}
	check(g._map_exit_rows().size() == 1, "Preflight hatch is manually usable")
	check(not g._objective_target().has("route_text"), "Preflight hatch displaced ship objective")
	g.S["loc"] = "earth"
	g.S["m"] = {"ea_m": 0}
	g._set_map("ante", 12.0, 13.6, "d")
	var late_rows: Array = g._map_exit_rows()
	check(late_rows.size() == 1 and late_rows[0]["label"] == "Colonnade exit", "Missing route chooser or showed the guarded doors")
	check(g._where_text().contains("hearing room") and not late_rows.is_empty() and g.obj.get("pos") == late_rows[0]["pos"], "Late route aid did not agree with the local exit")
	g.S["ea_heard"] = true
	check(g._map_exit_rows().size() == 4, "Unlocked standard doors should join the passage")
	check(not g._objective_target().has("route_text"), "Initial route aid survived the completed step")
	print("INTERACTIVE EXITS: ", checks, " checks, ", errors, " failed")
	await preload("res://tests/audio_cleanup.gd").finish(g)
	g.queue_free()
	await process_frame
	quit(errors)
