extends "res://tests/test_134.gd"
func setw(w: String, v: Dictionary) -> void:
	_new_state()
	S["name"] = "Ev"
	S[w + "_done"] = true
	S["worlds"] = 6
	for k in v:
		S[k] = v[k]
	S["loc"] = "r_" + w
	_set_map("ship", 12.0, 12.2, "u")
	await frames(2)
func choices_of(id: String) -> Array:
	var out := []
	for c in nodes[id]["ch"]:
		if _cond(c.get("if", "")):
			out.append(str(c["t"]))
	return out
func _t() -> void:
	await frames(5)
	pname = "Ev"
	st = St.PLAY
	ingame = true
	await setw("sedge", { "sedge": "shared", "sedge_joint": true, "reg": "left" })
	var p := await dl("e_hatch", ["Walk into Lume"])
	for i in 400:
		await frames(1)
		if map_id == "lume":
			break
	ok(map_id == "lume" and str(S["loc"]) == "r_sedge", "hatch walks into Lume on a return visit (%s, %s)" % [map_id, str(S["loc"])])
	p = await dl("rvx_ferry_up", ["Take me upriver"])
	for i in 400:
		await frames(1)
		if map_id == "hathe":
			break
	ok(map_id == "hathe", "ferry still runs upriver")
	_set_map("measures", 10.0, 10.0, "d")
	await frames(1)
	var found := false
	for a in actors:
		if str(a["e"].get("id", "")) == "thond":
			found = str(a["e"]["node"]) == "rvx_thond" and _vis(a["e"])
	ok(found, "Thond has his return-visit line")
	p = await dl("rvx_thond")
	ok(p.has("rvx_thond_j"), "Thond's line fits the joint ending")
	_set_map("maren_home", 10.0, 10.0, "d")
	var mvis := true
	for a in actors:
		if str(a["e"].get("id", "")) == "maren":
			mvis = _vis(a["e"])
	ok(not mvis, "Maren is not in two places at once")
	_set_map("lume", 34.0, 25.0, "d")
	for a in actors:
		if str(a["e"].get("id", "")) == "d_barge":
			ok(not _vis(a["e"]) and str(a["e"]["node"]) == "rvx_barge", "barge is gone unless the Meridian runs the river")
	await setw("sedge", { "sedge": "shared", "maren": "home" })
	p = await dl("erv_sedge_a")
	ok(p.has("rv_mh_sedge") and p.has("rv_mh_1"), "Maren who came home greets you as a passenger: %s" % str(p))
	ok(not choices_of("rv_hub_sedge").has("Still here. Still wrong about the river?"), "no 'still here' joke when she left")
	# outposts still work
	await setw("sedge", { "sedge": "shared" })
	p = await dl("erv_sedge_a", ["outpost"])
	p = await dl("rv_hub_sedge", ["Build it"])
	ok(bool(S.get("op_sedge", false)), "outpost can still be built")
	# verdance
	await setw("verdance", { "verdance": "cleared" })
	var ch := choices_of("rv_hatch_verdance")
	ok(not ch.has("Walk into Camp Fern.") and not ch.has("Walk out into the forest."), "cleared: no camp to walk into %s" % str(ch))
	await setw("verdance", { "verdance": "recognised", "op_verdance": true })
	ch = choices_of("rv_hatch_verdance")
	ok(ch.has("Walk out into the forest.") and not ch.has("Walk into Camp Fern."), "camp taken down: walk into the forest instead")
	await setw("verdance", { "verdance": "stay" })
	ch = choices_of("rv_hatch_verdance")
	ok(ch.has("Walk into Camp Fern."), "stay: camp is there")
	# kiln gate
	for o in ["sealed", "assembly", "exodus", "alone", "names", "year"]:
		await setw("kiln", { "kiln": o })
		_set_map("anvil", 32.0, 50.0, "d")
		for a in actors:
			if str(a["e"].get("id", "")) == "d_ngate":
				var open := _vis(a["e"])
				ok(open == (o in ["names", "year"]), "kiln %s: north gate open=%s" % [o, str(open)])
	# arrival lines
	await setw("kiln", { "kiln": "assembly" })
	p = await dl("rv_arr_kiln")
	ok(p.has("rv_a_kiln2"), "assembly arrival shows the foundry")
	await setw("oum", { "oum": "hood_half" })
	p = await dl("rv_arr_oum")
	ok(p.has("rv_a_oum6"), "half-hooded Lowtide arrival")
	# oum council explanations
	for v in [[{ "u_ev": 0 }, "u_o_why_e0"], [{ "u_ev": 1 }, "u_o_why_e1"], [{ "u_ev": 2, "u_tt": 1 }, "u_o_why_k"], [{ "u_ev": 2, "u_tk": 1 }, "u_o_why_t"], [{ "u_ev": 2 }, "u_o_why_n"]]:
		_new_state()
		for k in v[0]:
			S[k] = v[0][k]
		S["loc"] = "oum"
		p = await dl("u_o_split")
		ok(p.has(v[1]) and str(S.get("oum", "")) == "kesh", "oum split explains: %s" % v[1])
	# earth relic line
	var s := { "earth": "steady", "relic": "returned", "has_relic": true }
	var e: Dictionary = Story.world_ending("earth", s)
	ok(str(e["cards"]).find("beside the thumb of glass") >= 0, "relic rides beside a fragment still aboard")
	s["frag_gone"] = true
	e = Story.world_ending("earth", s)
	ok(str(e["cards"]).find("where a thumb of glass used to") >= 0, "relic rides where the fragment used to be")
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
