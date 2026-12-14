extends SceneTree
# godot --headless --path game-SPOILERS --script res://tests/test_arrival_hint_alignment.gd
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
	g.S["loc"] = "sedge"
	g.S["m"] = {"s_speaker": 0, "s_maren": 0}
	check(g._pinned() == "s_speaker", "Default objective disagrees with first Sedge advice")
	g.S["pin"] = "s_maren"
	check(g._pinned() == "s_maren", "Condition overrode a player-selected pin")
	g.S.erase("pin")
	g.S["met_tii"] = true
	g.S["m"]["s_speaker"] = 1
	check(g._pinned() == "s_maren", "Completed first step remained pinned")
	g.S["loc"] = "gala"
	g.S["m"] = {"g_m_arrive": 0}
	g._set_map("fair", 12.0, 14.0, "d")
	var marshal: Vector2
	for a in g.actors:
		if a["e"].get("node") == "eg_bolo":
			marshal = a["pos"] + Vector2(0, -14)
			break
	check(marshal != Vector2.ZERO, "Expected an actual Marshal NPC in the map")
	var before: Dictionary = g._objective_target()
	check(before.get("here", false) and before.get("pos") == marshal, "Opening objective didn't target the NPC from the narrative hint")
	g.S["g_met_bolo"] = true
	var after: Dictionary = g._objective_target()
	check(not after.is_empty() and after.get("pos") != marshal, "Marker didn't move on after meeting the NPC")
	print("ARRIVAL ALIGNMENT: ", checks, " checks, ", errors, " failed")
	await preload("res://tests/audio_cleanup.gd").finish(g)
	g.queue_free()
	await process_frame
	quit(errors)
