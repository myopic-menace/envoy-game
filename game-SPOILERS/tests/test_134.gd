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
	S["loc"] = "sedge"
	S["src_back"] = true
	S["reg"] = "none"
	S["src_done"] = true
	S["has_relic"] = true
	S["relic_set"] = true
	S["kiran_here"] = true
	for k in extra:
		S[k] = extra[k]
	_set_map("lume", 34.0, 25.0, "d")
	await frames(2)
func _t() -> void:
	await frames(5)
	pname = "Ev"
	st = St.PLAY
	ingame = true
	var hi := { "ti": 3, "tk": 3, "maren_speaks": true }
	# 1 gift, fly
	await fresh(hi)
	var p := await dl("council_2", ["machine", "carry it up and leave it", "Kiran", ""])
	ok(p.has("c_heard") and p.has("c_fly") and p.has("c_placed_gift"), "gift+fly path %s" % str(p))
	ok(str(S.get("sedge")) == "shared" and bool(S.get("sedge_joint", false)) and str(S.get("reg")) == "left" and bool(S.get("frag_gone", false)), "gift: shared, joint, left, frag gone")
	var e: Dictionary = Story.world_ending("sedge", S)
	ok(str(e["lines"][0]).find("carried the key up") >= 0, "summary river line: " + str(e["lines"][0]))
	ok(str(e["lines"]).find("The regulator: running; the fragment stays in it") >= 0, "regulator line (gift)")
	ok(str(e["cards"][1][1]).find("glows in its socket") >= 0, "gift card")
	# 2 loan, walk
	await fresh(hi)
	p = await dl("council_2", ["machine", "Borrow it", "Walk it up", ""])
	ok(p.has("c_walk") and p.has("c_up_walk") and p.has("c_placed_loan"), "loan+walk path")
	ok(str(S.get("reg")) == "primed" and not bool(S.get("frag_gone", false)) and bool(S.get("sedge_joint", false)), "loan: primed, fragment aboard")
	e = Story.world_ending("sedge", S)
	ok(str(e["lines"]).find("running on a charge") >= 0, "regulator line (loan)")
	# 3 keep: original shared ending
	await fresh(hi)
	p = await dl("council_2", ["machine", "Learn the machine", ""])
	ok(p.has("c_shared") and p.has("c_shared2") and not bool(S.get("sedge_joint", false)) and str(S.get("sedge")) == "shared", "keep: shared ending")
	e = Story.world_ending("sedge", S)
	ok(str(e["lines"]).find("still failing") >= 0, "regulator line (keep)")
	# 4 low trust, ask: consented machine
	await fresh({ "ti": 3, "tk": 1 })
	p = await dl("council_2", ["machine", "ask you plainly", "Leave the fragment"])
	ok(p.has("c_split") and p.has("c_asked") and p.has("c_asked_why"), "low trust ask path")
	ok(str(S.get("sedge")) == "machine" and bool(S.get("sedge_asked", false)) and bool(S.get("frag_gone", false)), "asked: machine, consented, left")
	e = Story.world_ending("sedge", S)
	ok(str(e["cards"][1][1]).find("watched") >= 0, "asked card mentions witnesses")
	ok(str(e["lines"][0]).find("both cities watched") >= 0, "asked river line: " + str(e["lines"][0]))
	# 5 low trust, silent: collapse unchanged
	await fresh({ "ti": 1, "tk": 3 })
	p = await dl("council_2", ["machine", "Say nothing"])
	ok(p.has("c_collapse") and p.has("c_why_i"), "silent: collapse with explanation")
	ok(str(S.get("sedge")) == "meridian" and bool(S.get("collapse", false)), "collapse outcome")
	# 6 trust but no Maren: split
	await fresh({ "ti": 3, "tk": 3 })
	p = await dl("council_2", ["machine", "Say nothing"])
	ok(p.has("c_why_m"), "no Maren: explanation names her")
	# 7 mended before council still works
	await fresh({ "reg": "left", "frag_gone": true })
	p = await dl("council_2", ["mended it"])
	ok(str(S.get("sedge")) == "machine" and not bool(S.get("sedge_asked", false)), "mended at the summit path")
	# 8 never went to the source
	_new_state()
	S["sedge"] = "dry"
	e = Story.world_ending("sedge", S)
	ok(str(e["lines"]).find("never found") >= 0, "regulator never found line")
	# summary sizes for all variants
	for v in [{ "sedge": "shared", "sedge_joint": true, "reg": "left", "frag_gone": true }, { "sedge": "shared", "sedge_joint": true, "reg": "primed" }, { "sedge": "machine", "sedge_asked": true, "reg": "primed" }, { "sedge": "meridian", "collapse": true, "reg": "none", "src_back": true }]:
		var s := { "j": [], "m": {}, "name": "Ev" }
		s.merge(v, true)
		end_info = Story.world_ending("sedge", s)
		end_world = "sedge"
		var rows := _summary_rows()
		for r in rows:
			ok(font.get_string_size(str(r[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x <= 196, "label fits: %s" % str(r[0]))
		ok(rows.size() <= 9, "summary rows %d" % rows.size())
	# dialogue box height for every new node, at large text
	cfg["tsize"] = 1
	var worst := 0.0
	var worst_id := ""
	for id in nodes:
		var n: Dictionary = nodes[id]
		if not n.has("t"):
			continue
		var pages: Array = n["t"] if n["t"] is Array else [n["t"]]
		var who := str(n.get("who", "sys"))
		var has_face: bool = who != "sys" and Story.WHO.has(who) and str(Story.WHO[who][1]) != ""
		var tw := 478.0 if has_face else 572.0
		for pg in pages:
			var th := _rich(null, Vector2.ZERO, tw, Story.fmt(str(pg), { "name": "Maximiliana Q" }), 0, _rsize(15), C_TEXT)
			var ch := 0.0
			if n.has("ch"):
				ch = n["ch"].size() * float(_rsize(15) + 9) + 16.0
			var tot := maxf(108.0, (30.0 if who != "sys" else 14.0) + th + 12.0) + ch
			if tot > worst:
				worst = tot
				worst_id = id
			if id in STAR_NODES:
				continue # drawn as a chart, not as a list
			if id.begins_with("c_") or id.begins_with("rv_") or id.begins_with("erv_"):
				ok(tot < 360.0, "fits on screen at large text: %s (%d)" % [id, int(tot)])
	print("tallest dialogue in game: %s %d" % [worst_id, int(worst)])
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
