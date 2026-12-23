extends "res://main.gd"
var fails := 0
func ok(c: bool, what: String) -> void:
	print(("PASS " if c else "FAIL ") + what)
	if not c:
		fails += 1
func _ready() -> void:
	super()
	_t.call_deferred()
func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame
# play a dialogue, picking choices by matching text fragments in order (else last choice)
func dl(id: String, picks: Array = []) -> Array:
	var seen := []
	start_dialog(id)
	var g := 0
	var pi := 0
	while st == St.DIALOG and g < 300:
		g += 1
		seen.append(dnode_id)
		if dmode == "choice":
			var pick := dchoices.size() - 1
			if pi < picks.size():
				for i in dchoices.size():
					if str(dchoices[i]["t"]).find(picks[pi]) >= 0:
						pick = i
				pi += 1
			dsel = pick
			choice_t = 0.0
		dchars = 99999
		_dialog_ok()
		await frames(1)
	return seen
func fresh(extra: Dictionary) -> void:
	_new_state()
	S["name"] = "Ev"
	S["loc"] = "space"
	S["launched"] = true
	S["on_ship"] = true
	for k in extra:
		S[k] = extra[k]
	_set_map("wgalley", 12.0, 13.0, "u")
	await frames(2)
func supper(w: String, st0: Dictionary, expect: String, right: String) -> void:
	var x := { w + "_done": true }
	x.merge(st0, true)
	await fresh(x)
	var p := await dl("ewr_table", ["Sit down", "Let's talk about", "Did I get it right", "What would the others", "Maren", "just eat"])
	ok(p.has(expect) and p.has(right) and p.has("sup_" + w + "_o") and p.has("sup_" + w + "_eat") and bool(S.get("sup_" + w, false)), "%s %s -> %s / %s %s" % [w, str(st0), expect, right, "" if p.has(expect) and p.has(right) else str(p)])
	if str(S.get("maren", "")) == "home":
		ok(p.has("sup_" + w + "_mar") or p.has("sup_" + w + "_mar_g") or p.has("sup_" + w + "_mar_h"), "%s Maren speaks" % w)
	p = await dl("ewr_table")
	ok(not p.has("sup_set"), "%s supper only once" % w)
func _t() -> void:
	await frames(5)
	pname = "Ev"
	st = St.PLAY
	ingame = true
	# every target exists
	var bad := []
	for id in nodes:
		if not (str(id).begins_with("sup_") or str(id).begins_with("alc_") or id in ["ewr_table", "ewr_jars", "e_alcove"]):
			continue
		var n: Dictionary = nodes[id]
		var ts := []
		if n.has("to"): ts.append(n["to"])
		for b in n.get("branch", []): ts.append(b[1])
		for c in n.get("ch", []): ts.append(c.get("to", ""))
		for t in ts:
			var s := str(t)
			if s != "" and not s.begins_with("!") and not nodes.has(s):
				bad.append(id + "->" + s)
	ok(bad.is_empty(), "all supper targets exist %s" % str(bad))
	# Sedge
	await supper("sedge", { "sedge": "shared", "sedge_joint": true, "reg": "left", "maren": "home" }, "sup_sedge_jl", "sup_sedge_r_j")
	await supper("sedge", { "sedge": "shared", "sedge_joint": true, "reg": "primed" }, "sup_sedge_jp", "sup_sedge_r_j")
	await supper("sedge", { "sedge": "shared", "reg": "none" }, "sup_sedge_sh", "sup_sedge_r_s")
	await supper("sedge", { "sedge": "machine", "reg": "left", "sedge_asked": true }, "sup_sedge_ma", "sup_sedge_r_a")
	await supper("sedge", { "sedge": "machine", "reg": "left" }, "sup_sedge_ml", "sup_sedge_r_l")
	await supper("sedge", { "sedge": "machine", "reg": "primed" }, "sup_sedge_mp", "sup_sedge_r_p")
	await supper("sedge", { "sedge": "dry", "maren": "home", "rill": "left" }, "sup_sedge_rill", "sup_sedge_r_d")
	await supper("sedge", { "sedge": "flood", "rill": "left" }, "sup_sedge_fl", "sup_sedge_r_f")
	await supper("sedge", { "sedge": "meridian", "collapse": true }, "sup_sedge_co", "sup_sedge_r_c")
	await supper("sedge", { "sedge": "meridian" }, "sup_sedge_me", "sup_sedge_r_m")
	# Oum
	var oi := 1
	for o in ["hood", "own", "dark", "gift", "hood_half", "wrong", "kesh"]:
		var ex: String = { "hood": "sup_oum_hood", "own": "sup_oum_own", "dark": "sup_oum_dark", "gift": "sup_oum_gift", "hood_half": "sup_oum_half", "wrong": "sup_oum_wrong", "kesh": "sup_oum_kesh" }[o]
		await supper("oum", { "oum": o, "maren": "home" if o == "own" else "" }, ex, "sup_oum_r%d" % oi)
		oi += 1
	# Kiln
	var ki := 1
	for o in ["names", "reading", "alone", "year", "assembly", "exodus", "sealed"]:
		var ex2: String = { "names": "sup_kiln_names", "reading": "sup_kiln_read", "alone": "sup_kiln_alone", "year": "sup_kiln_year", "assembly": "sup_kiln_asm", "exodus": "sup_kiln_exo", "sealed": "sup_kiln_seal" }[o]
		await supper("kiln", { "kiln": o }, ex2, "sup_kiln_r%d" % ki)
		ki += 1
	# Halcyon
	await supper("halcyon", { "halcyon": "duet", "maren": "home" }, "sup_hal_duet", "sup_hal_r1")
	await supper("halcyon", { "halcyon": "bridge" }, "sup_hal_bridge", "sup_hal_r2")
	await supper("halcyon", { "halcyon": "silence", "h_silence": "asked" }, "sup_hal_asked", "sup_hal_r3")
	await supper("halcyon", { "halcyon": "silence", "h_silence": "baffles", "h_fail": true }, "sup_hal_fail", "sup_hal_r4")
	await supper("halcyon", { "halcyon": "silence", "h_silence": "baffles" }, "sup_hal_buoys", "sup_hal_r4")
	# Gala
	var gi := 1
	for o in ["rules", "own", "champion", "lease", "lost"]:
		await supper("gala", { "gala": o }, { "rules": "sup_gala_rules", "own": "sup_gala_own", "champion": "sup_gala_champ", "lease": "sup_gala_lease", "lost": "sup_gala_lost" }[o], "sup_gala_r%d" % gi)
		gi += 1
	# Verdance
	await supper("verdance", { "verdance": "recognised" }, "sup_vd_rec", "sup_vd_r1")
	await supper("verdance", { "verdance": "recognised", "vd_shaky": true, "maren": "home" }, "sup_vd_shaky", "sup_vd_r2")
	await supper("verdance", { "verdance": "stay" }, "sup_vd_stay", "sup_vd_r3")
	await supper("verdance", { "verdance": "cleared" }, "sup_vd_clear", "sup_vd_r4")
	# not offered before a world is done; table text
	await fresh({})
	var p := await dl("ewr_table")
	ok(p.has("sup_table") and not p.has("sup_set"), "plain table before any world")
	await fresh({ "maren": "home" })
	p = await dl("ewr_table")
	ok(p.has("sup_table_m"), "table notes Maren aboard")
	# hub from Quill
	await fresh({ "kiln_done": true, "kiln": "names" })
	p = await dl("e_quill_ship", ["Supper, Quill", "Not tonight"])
	ok(p.has("sup_hub_on"), "Quill offers supper from the hub %s" % str(p))
	await fresh({ "kiln_done": true, "sup_kiln": true })
	p = await dl("e_quill_ship", ["Supper, Quill"])
	ok(p.has("sup_hub_off"), "nothing pending")
	# closing supper and the alcove
	var all := { "maren": "home" }
	for w in ["sedge", "oum", "kiln", "halcyon", "gala", "verdance"]:
		all[w + "_done"] = true
		all["sup_" + w] = true
	await fresh(all)
	p = await dl("e_alcove")
	ok(p.has("alc_4"), "alcove before")
	p = await dl("ewr_table", ["Sit down", "Six worlds", "Not tonight"])
	ok(p.has("sup_last_4") and not bool(S.get("sup_last", false)), "closing supper can be put off")
	p = await dl("ewr_table", ["Sit down", "Six worlds", "Came back"])
	ok(p.has("sup_last_b") and p.has("sup_last_m") and str(S.get("sup_line")) == "back" and bool(S.get("sup_last", false)), "closing supper, line chosen %s" % str(p))
	start_dialog("e_alcove")
	await frames(1)
	ok(dnode_id == "alc_4l" and str(dpages[0]).find("'Came back.'") >= 0, "alcove shows pencilled line: " + str(dpages))
	_end_dialog()
	await frames(2)
	p = await dl("e_alcove")
	ok(p.has("alc_maren"), "Maren comments on the panel")
	S["earth_done"] = true
	start_dialog("e_alcove")
	await frames(1)
	ok(dnode_id == "alc_5l" and str(dpages[0]).find("Under it, very small: 'Came back.'") >= 0, "alcove after Earth: " + str(dpages))
	_end_dialog()
	await frames(2)
	S["sup_line"] = "name"
	p = await dl("e_alcove")
	ok(p.has("alc_5"), "just the name")
	p = await dl("ewr_jars")
	ok(p.has("sup_jars2"), "jars changed")
	# heights at large text, and choice widths
	cfg["tsize"] = 1
	for id in nodes:
		if not (str(id).begins_with("sup_") or str(id).begins_with("alc_")):
			continue
		var n: Dictionary = nodes[id]
		if not n.has("t"):
			continue
		var pages: Array = n["t"] if n["t"] is Array else [n["t"]]
		var who := str(n.get("who", "sys"))
		var has_face: bool = who != "sys" and Story.WHO.has(who) and str(Story.WHO[who][1]) != ""
		var tw := 478.0 if has_face else 572.0
		for pg in pages:
			var th := _rich(null, Vector2.ZERO, tw, Story.fmt(str(pg), { "name": "Maximiliana Q", "sup_line": "asked" }), 0, _rsize(15), C_TEXT)
			var chh := 0.0
			if n.has("ch"):
				# "Six worlds" is offered only once those six have gone from the list
				chh = (n["ch"].size() - (1 if str(id).begins_with("sup_menu") else 0)) * float(_rsize(15) + 9) + 16.0
			var tot := maxf(108.0, (30.0 if who != "sys" else 14.0) + th + 12.0) + chh
			# eleven small places never all fit at once: that list turns its pages
			ok(tot < 360.0 or id == "sup_small", "fits at large text: %s (%d)" % [id, int(tot)])
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
