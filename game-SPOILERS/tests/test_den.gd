extends "res://tests/test_again.gd"
# The games table and the sideboard aboard: everything played can be played again,
# records fall once each, and nothing that happens there changes the journey.
const Den = preload("res://story_den.gd")

func _t() -> void:
	await frames(5)
	pname = "Ev"
	st = St.PLAY
	ingame = true
	_new_state()
	S["name"] = "Ev"
	S["loc"] = "space"
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var mine := Den.nodes()
	for id in mine:
		var nd: Dictionary = mine[id]
		var to := [str(nd.get("to", ""))]
		for c in nd.get("ch", []):
			to.append(str(c["to"]))
		for b in nd.get("branch", []):
			to.append(str(b[1]))
		for x in to:
			if x.begins_with("!mini:"):
				ok(mini.INTRO.has(x.substr(6).get_slice(">", 0)), "%s is a game" % x)
				x = x.get_slice(">", 1)
			ok(x == "" or nodes.has(x), "%s leads to %s" % [id, x])
		if nd.has("who") and str(nd["who"]) != "sys":
			ok(Story.WHO.has(str(nd["who"])), "%s has a speaker" % id)

	# an old save knows what it has played, and nothing else
	var old := { "mg_cook": 3, "mg_tumblep": 0 }
	Den.remember(old)
	ok(old.get("pl_cook", false) and old.get("pl_tumble", false) and not old.has("pl_darts"), "an old save remembers its games")

	wander("den_table", rng)
	ok(been.has("den_0") and not S.has("den_met"), "nothing to play yet")

	# every game: too low, then a record, then the record held
	for k in Den.GAMES:
		S["mg_" + k] = 7
		var goal: int = Den.GAMES[k][2]
		mini_next = "den"
		mini.start(k, self)
		mini.phase = "play"
		mini.result = 1
		mini.points = goal - 1 if k != "tumble" else 0
		mini.done = true
		st = St.MINI
		await frames(2)
		ok(int(S["mg_" + k]) == 7 and S.get("pl_" + k, false), "%s: the journey's own result is left alone" % k)
		ok(not S.get("rec_" + k, false), "%s: not a record yet" % k)
		ok(mini_next == "den_%s_b" % k, "%s: a word from Quill" % k)
		Den.keep(S, k, goal)
		ok(Den.after(S, k, goal) == "den_%s_w" % k and S["rec_" + k], "%s: the record falls" % k)
		ok(Den.after(S, k, goal) == "den_%s_a" % k, "%s: and only falls once" % k)
		var had := int(S["best_" + k])
		Den.keep(S, k, 0)
		ok(int(S["best_" + k]) == had, "%s: a bad go takes nothing away" % k)
		for x in ["w", "a", "b"]:
			wander("den_%s_%s" % [k, x], rng)
	for m in [true, false]:
		S["mags_done"] = m
		wander("den_shoals_w", rng)
	S["den_all"] = false
	S["den_met"] = false
	wander("den_table", rng)
	ok(S.get("den_all", false), "the whole slate")
	for i in 40:
		wander("den_hub", rng)
	for which in Den.SLATES:
		var t := Story.fmt("{slate:%s}" % which, S)
		ok(t.count("\n") == Den.SLATES[which][1].size() and "{" not in t and "EV" in t, "slate %s" % which)
	S.erase("rec_cook")
	S["den_all"] = false
	wander("den_hub", rng)

	# the sideboard, however each place was left
	for a in [{ "went": "secret", "reach": "coil", "clinker": "made", "wd_quill": "freed", "ro_unless": true, "ro_mitten": true }, { "went": "swap", "reach": "tow", "clinker": "left", "wd_quill": "kept" }, { "clinker": "waited" }, { "clinker": "waited", "rw_drop": true }, { "none": true }]:
		_new_state()
		if not a.has("none"):
			for w in ["quiet", "mags", "exchange", "weekend", "clinker", "went", "reach", "tycho"]:
				S[w + "_done"] = true
		for k in a:
			S[k] = a[k]
		_set_map("wobs", 12.0, 10.0, "d")
		var seen := 0
		for e in M["ents"]:
			if _vis(e) and e["kind"] == "zone" and str(e["node"]).begins_with("den_"):
				wander(str(e["node"]), rng)
				seen += 1 if e["id"] != "games" else 0
		ok(seen == (1 if a.has("none") else 7), "%d things to look at" % seen)
		wander("ewr_k_knitting", rng)
		# it can all be walked up to
		for e in M["ents"]:
			if _vis(e) and e["kind"] == "zone":
				ok(not _blocked(Vector2((float(e["x"]) + float(e["w"]) / 2.0) * TS, (float(e["y"]) + 0.5) * TS)), "%s can be reached" % e["id"])
	for x in wrong:
		ok(false, "%s is missing (from %s)" % [x, wrong[x]])
	var unseen := []
	for id in mine:
		if not been.has(id) and not mine[id].has("branch"):
			unseen.append(id)
	ok(unseen.is_empty(), "every line can be reached; not reached: %s" % str(unseen))
	cfg["tsize"] = 1
	S["name"] = "Maximiliana Q"
	for k in Den.GAMES:
		S["pl_" + k] = true
		S["best_" + k] = 1
	for id in mine:
		var nd: Dictionary = mine[id]
		if not nd.has("t"):
			continue
		var who := str(nd.get("who", "sys"))
		for pg in (nd["t"] if nd["t"] is Array else [nd["t"]]):
			var tall := _rich(null, Vector2.ZERO, 478.0 if who != "sys" else 572.0, Story.fmt(str(pg), S), 0, _rsize(15), C_TEXT)
			tall = maxf(108.0, (30.0 if who != "sys" else 14.0) + tall + 12.0)
			if nd.has("ch"):
				tall += nd["ch"].size() * float(_rsize(15) + 9) + 16.0
			ok(tall < 360.0, "%s fits at large text (%d)" % [id, int(tall)])
	cfg["tsize"] = 0
	st = St.PLAY
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
