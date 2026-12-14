extends SceneTree
# godot --headless --path game-SPOILERS --script res://tests/test_arrival_waypoints.gd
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
	var specs := [
		["ty_m", "tycho", "ty_met", {"tycho":"d_relay", "relay":"halima"}],
		["qm_m", "quiet", "qm_open", {"quiet":"d_vault"}],
		["bk_m", "brink", "bk_met_tobias", {"brink":"d_hall", "bcommon":"tobias"}],
		["em_m", "ember", "em_met_dolores", {"ember":"d_office", "eoffice":"dolores"}],
		["cs_m", "concord", "cs_met_osei", {"cdock":"x", "ccorr":"r0", "coffice":"osei"}],
		["mx_m", "exchange", "mx_met_maris", {"vdock":"x", "vcorr":"r0", "voffice":"maris"}],
		["mr_m", "mags", "mr_met_mags", {"ddock":"x", "dcorr":"r0", "doffice":"mags"}],
		["tz_m", "tessera", "tz_table", {"tessera":"table"}],
	]
	for spec in specs:
		var pid := str(spec[0])
		var loc := str(spec[1])
		var completed := str(spec[2])
		g.S["loc"] = loc
		g.S["m"] = {pid: 0}
		for mid in spec[3]:
			g._set_map(mid, 12.0, 12.0, "d")
			var expected := Vector2.ZERO
			for a in g.actors:
				var e: Dictionary = a["e"]
				if e.get("id") == spec[3][mid]:
					expected = a["pos"] + Vector2(0, -14) if e.get("kind") == "npc" else g._zone(a).get_center()
					break
			check(expected != Vector2.ZERO and g._objective_target().get("pos") == expected, "Missing or wrong arrival marker: " + mid)
			check(g._where_text().contains("marked"), "Exact hint did not mention marker: " + mid)
			g.S[completed] = true
			check(g._arrival_step_target(pid).is_empty(), "Completed step still active: " + mid)
			g.S.erase(completed)
	g.S["loc"] = "quiet"
	g.S["m"] = {"qm_m": 0}
	g.S["frag_gone"] = true
	g._set_map("quiet", 12.0, 12.0, "d")
	check(g._arrival_step_target("qm_m").is_empty(), "Marked a cliff door with no available opening route")
	print("ARRIVAL WAYPOINTS: ", checks, " checks, ", errors, " failed")
	await preload("res://tests/audio_cleanup.gd").finish(g)
	g.queue_free()
	await process_frame
	quit(errors)
