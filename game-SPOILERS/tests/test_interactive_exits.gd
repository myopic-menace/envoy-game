extends SceneTree
# godot --headless --path game-SPOILERS --script res://tests/test_interactive_exits.gd
# Ways out of a room that are conversations rather than doors (the boarding
# hatch, the ladder-well, a list of places to walk to) are listed with the
# doors, and the arrow and "Just tell me where to go" lead through them.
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

func row(label: String) -> Dictionary:
	for r in g._map_exit_rows():
		if r["label"] == label:
			return r
	return { }

# The mission a place starts you on: its first main mission.
func first_mission(world: String) -> String:
	for id in g.mdata:
		if str(g.mdata[id].get("w", "")) == world and not g.mdata[id].get("opt", false):
			return id
	return ""

func run() -> void:
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	await process_frame
	await process_frame
	g._new_state()
	g.st = g.St.PLAY
	g._set_map("ship", 12.0, 12.2, "d")
	var places := 0
	var returns := 0
	for pair in g.nodes["e_hatch"]["branch"]:
		var cond := str(pair[0])
		if not cond.begins_with("loc=="):
			continue
		var loc := cond.substr(5)
		g.S["loc"] = loc
		var hatch := { }
		var start := first_mission(loc)
		if start == "":
			# A return visit: nothing is tracked, but the hatch is still a way out.
			returns += 1
			g.S["m"] = { }
			hatch = row("Boarding hatch")
			check(not hatch.is_empty(), "Missing usable hatch on " + cond)
			check(g._where_text() == "", "A return visit has nothing to point at, " + cond)
			continue
		places += 1
		g.S["m"] = { start: 0 }
		hatch = row("Boarding hatch")
		check(not hatch.is_empty(), "Missing usable hatch on " + cond)
		var hint: String = g._where_text()
		check(hint.contains("boarding hatch") and not hatch.is_empty() and g.obj.get("pos") == hatch.get("pos"), "Hatch cue and Exits marker disagree on " + cond)
		check(g.obj.get("by", "") == "boarding hatch" and not g.guessing and g.skipped == 0, "The arrow was not sure of the hatch on " + cond)
		g._hint(2)
		check(str(g.nodes["_hint_now"]["t"]) == hint, "Exact hint mixed in unrelated story directions on " + cond)
		g._end_dialog()
	check(places == 19 and returns == 17, "The hatch serves nineteen places and seventeen return visits (%d, %d)" % [places, returns])
	# In flight the hatch is sealed, but the ladder-well still leads below.
	g.S["loc"] = "space"
	g.S["launched"] = true
	g.S["m"] = { }
	check(row("Boarding hatch").is_empty() and g._where_text() == "", "Showed sealed hatch during flight")
	check(not row("Ladder-well").is_empty(), "The ladder-well is a way out of the bridge in flight")
	# Before launch the hatch can be used, but the objective is aboard.
	g.S.erase("loc")
	g.S.erase("launched")
	g.S["m"] = { "launch": 0 }
	check(not row("Boarding hatch").is_empty(), "Preflight hatch is manually usable")
	var pre: Dictionary = g._objective_target()
	check(pre.get("here", false) and not pre.has("by"), "Preflight hatch displaced ship objective")
	# A room whose way on is a list of places to walk to.
	g.S["loc"] = "earth"
	g.S["m"] = { "ea_m": 0 }
	g._set_map("ante", 12.0, 13.6, "d")
	var late_rows: Array = g._map_exit_rows()
	check(late_rows.size() == 1 and late_rows[0]["label"] == "Colonnade", "Missing route chooser or showed the guarded doors")
	var late: String = g._where_text()
	check(late.to_lower().contains("hearing room") and late.contains("colonnade") and not late_rows.is_empty() and g.obj.get("pos") == late_rows[0]["pos"], "Late route aid did not agree with the local exit")
	g.S["ea_heard"] = true
	check(g._map_exit_rows().size() == 4, "Unlocked standard doors should join the passage")
	check(not g._where_text().to_lower().contains("hearing room"), "Initial route aid survived the completed step")
	print("INTERACTIVE EXITS: ", checks, " checks, ", errors, " failed")
	await preload("res://tests/audio_cleanup.gd").finish(g)
	g.queue_free()
	await process_frame
	quit(errors)
