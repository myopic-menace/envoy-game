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
	# --- gatehouse ---
	await fresh({ "src_back": false, "reg": "", "src_done": false })
	_set_map("weir", 7.0, 10.0, "u")
	await frames(2)
	var p := await dl("e_dagh", ["Let me look"])
	ok(p.has("dagh_1") and bool(S.get("met_dagh", false)), "met Dagh")
	ok(Story.hint(S).find("log is on the bench") >= 0, "hint on weir before log: " + Story.hint(S))
	await dl("e_wheel3"); await dl("e_wlog")
	ok(Story.hint(S).find("piped into wheel three") >= 0, "hint after log")
	p = await dl("e_dagh")
	ok(p.has("dagh_feed"), "Dagh waits until wheels 2/4 examined")
	await dl("e_wheel2")
	ok(bool(S.get("w24", false)), "w24 set")
	# Quill help
	p = await dl("q_gate", ["Plainer"])
	ok(p.has("q_gate1") and p.has("q_gate2"), "Quill two-step gate hint")
	# first wrong: caught
	start_dialog("e_dagh")
	var g := 0
	while dmode != "choice" and g < 20:
		dchars = 99999; _dialog_ok(); await frames(1); g += 1
	var marks := []
	for c in dchoices: marks.append(_major(c))
	ok(not marks.has(true), "no lasting marks on first try %s" % str(marks))
	_end_dialog(); await frames(2)
	p = await dl("e_dagh", ["Pull the wedge"])
	ok(p.has("dagh_catch_a") and str(S.get("sluice", "")) == "" and bool(S.get("gate_miss", false)), "first miss caught, no lock")
	var tk0 := int(S.get("tk", 0))
	start_dialog("e_dagh")
	g = 0
	while dmode != "choice" and g < 20:
		dchars = 99999; _dialog_ok(); await frames(1); g += 1
	marks = []
	for c in dchoices: marks.append(_major(c))
	ok(dnode_id == "dagh_puzzle2" and marks == [true, true, true, false], "second try marked %s %s" % [dnode_id, str(marks)])
	_end_dialog(); await frames(2)
	p = await dl("e_dagh", ["Ease two and four", "can't tell"])
	ok(p.has("dagh_right") and str(S.get("sluice")) == "fixed" and int(S.get("tk", 0)) == tk0 + 1, "second try right")
	# second miss is final
	await fresh({ "src_back": false, "reg": "", "src_done": false, "met_dagh": true, "w3": true, "wlog": true, "w24": true, "gate_miss": true })
	p = await dl("e_dagh", ["one and five"])
	ok(p.has("dagh_wrong_b") and str(S.get("sluice")) == "wrong", "second miss final")
	# --- trust reading ---
	await fresh({ "ti": 3, "tk": 1 })
	p = await dl("council_gate", ["How do they see me", "Not yet"])
	ok(p.has("council_gate2"), "gate trust reading %s" % str(p))
	var txt := ""
	for k in p:
		if str(k).begins_with("q_gread_"):
			txt = str(nodes[k]["t"])
	ok(txt.find("bounce off Hathe") >= 0 and txt.find("asked her properly") >= 0, "reading matches ti3 tk1 no maren")
	await fresh({ "ti": 3, "tk": 3, "maren_speaks": true })
	p = await dl("q_s_think")
	ok(p.has("q_t_back") and p.has("q_read_0"), "Quill think after summit reads trust %s" % str(p))
	# --- courier warning ---
	await fresh({ "src_back": false })
	_set_map("source", 10.0, 10.0, "u")
	p = await dl("e_courier", ["Not yet"])
	ok(p.has("courier_go_n") and p.has("courier_go"), "warning before leaving summit")
	await fresh({ "src_back": false, "reg": "left" })
	p = await dl("e_courier", ["Not yet"])
	ok(not p.has("courier_go_n"), "no warning when placed")
	# --- lasting marks elsewhere ---
	ok(_major({ "t": "x", "set": ["rill=calm"] }) and _major({ "t": "x", "set": ["maren=home"] }) and not _major({ "t": "x", "set": ["reg=none"], "last": false }), "lock keys")
	# --- minigame skip timer ---
	var mg = load("res://minigames.gd").new()
	mg.start("cook", self)
	for i in 200:
		mg.update(1.0)
	ok(mg.phase == "intro" and mg.play_t == 0.0 and mg.struggle == 0, "intro time not counted")
	# --- gallery ---
	gal = { "scenes": ["a1"], "music": ["title"], "seen": ["s:a1"] }
	ok(not _gal_new("s:a1") and _gal_new("m:title") and _gal_any_new(), "gallery new detection")
	_gal_mark("m:title")
	ok(not _gal_any_new(), "gallery mark")
	# --- journey Now line ---
	S["m"] = { "s_rill": 0 }
	var jl := _journey_lines()
	ok(str(jl[0][0]) == "Now: Gate three", "journey Now line: " + str(jl.slice(0, 2)))
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
