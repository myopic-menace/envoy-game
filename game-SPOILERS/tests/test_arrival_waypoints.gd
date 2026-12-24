extends SceneTree
# godot --headless --path game-SPOILERS --script res://tests/test_arrival_waypoints.gd
# On arriving at each of the smaller places, the arrow marks the first thing to
# do in every room on the way to it, and moves on once that is done.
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
		["ck_m", "clinker", "ck_met_luck", {"clinker_plain":"luckily"}],
		["hb_m", "harbour", "hb_met_tuned", {"harbour_street":"tuned"}],
		["wd_m", "weekend", "wd_met_19", {"weekend_green":"nineteen"}],
		["rc_m", "reach", "rc_met_muro", {"reach_lock":"x", "reach_round":"muro"}],
		["wn_m", "went", "wn_met_swept", {"went_lead":"x", "went_table":"swept"}],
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
			check(not g.guessing and g.skipped == 0, "The arrow was unsure of the first stop: " + mid)
			check(g._where_text().contains("marked"), "Exact hint did not mention marker: " + mid)
			g.S[completed] = true
			check(not g._goal_wants(pid).has(completed), "Completed step still active: " + mid)
			g.S.erase(completed)
	# A door that cannot be opened in this state is not what the arrow marks:
	# it passes over that step and leads to what can still be done.
	g.S["loc"] = "quiet"
	g.S["m"] = {"qm_m": 0}
	g.S["frag_gone"] = true
	g._set_map("quiet", 12.0, 12.0, "d")
	var door := Vector2.ZERO
	for a in g.actors:
		if a["e"].get("id") == "d_vault":
			door = g._zone(a).get_center()
	var shut: Dictionary = g._objective_target()
	check(door != Vector2.ZERO and not shut.is_empty() and shut.get("pos") != door and not g.guessing, "Marked a cliff door with no available opening route")
	check(g.skipped > 0 and str(shut.get("to", "")) == "ship", "With the door shut for good, the arrow leads back to the ship")
	print("ARRIVAL WAYPOINTS: ", checks, " checks, ", errors, " failed")
	await preload("res://tests/audio_cleanup.gd").finish(g)
	g.queue_free()
	await process_frame
	quit(errors)
