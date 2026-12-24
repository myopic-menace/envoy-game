extends SceneTree
# godot --headless --path game-SPOILERS --script res://tests/test_first_meeting.gd
# People can be come to in any order. Whoever it is says who they are the first time,
# whatever has been read, looked at or finished beforehand, and the hint knows about it.
var g
var checks := 0
var errors := 0

# Lines that somebody may say before they have been introduced: each was read, and either
# their world is finished or the way to it goes through that person anyway.
const OVER := ["sedge", "oum", "kiln", "halcyon", "gala", "verdance", "exchange", "mags", "rc_told", "reach", "loc", "wy_now", "wy_to"]
const FINE := ["met_quill", "rill", "named_rill", "maren", "ea_truth", "ea_sefa_done", "h_stone", "mr_rescued", "rc_why", "rc_c1", "wn_met_mended"]

func _initialize() -> void:
	call_deferred("run")

func ok(c: bool, what: String) -> void:
	checks += 1
	if not c:
		errors += 1
		push_error(what)
		print("FAIL " + what)

func _key(s: String) -> String:
	if s.begins_with("j:"):
		return s.substr(2)
	if ":" in s:
		return ""
	return s.split("+")[0].split("=")[0]

func _next(n: Dictionary) -> Array:
	var out := [str(n.get("to", ""))]
	for b in n.get("branch", []):
		out.append(str(b[1]))
	for c in n.get("ch", []):
		out.append(str(c.get("to", "")))
	for i in out.size():
		if out[i].begins_with("!mini:") and ">" in out[i]:
			out[i] = out[i].split(">")[1]
	return out

func _sets(n: Dictionary) -> Array:
	var out: Array = n.get("set", []).duplicate()
	for c in n.get("ch", []):
		out.append_array(c.get("set", []))
	return out

func _reach(from: Array) -> Dictionary:
	var seen := { }
	var todo := from.duplicate()
	while not todo.is_empty():
		var id := str(todo.pop_back())
		if seen.has(id) or not g.nodes.has(id):
			continue
		seen[id] = true
		todo.append_array(_next(g.nodes[id]))
	return seen

# Whatever is said before the introduction must be something that only they could have led to.
func _rule() -> void:
	var where := { }
	for id in g.nodes:
		if g.nodes[id] is Dictionary:
			for s in _sets(g.nodes[id]):
				var k := _key(str(s))
				if k != "":
					where[k] = where.get(k, []) + [id]
	var people := 0
	for id in g.nodes:
		if not g.nodes[id] is Dictionary or not g.nodes[id].has("branch"):
			continue
		var bs: Array = g.nodes[id]["branch"]
		var intro: Dictionary = g.nodes.get(str(bs[-1][1]), { })
		var met := []
		var page := false
		for s in intro.get("set", []):
			if str(s).begins_with("j:"):
				page = true
			elif not ":" in str(s) and not "=" in str(s) and not "+" in str(s):
				met.append(str(s))
		if not page or met.is_empty():
			continue
		people += 1
		var own := [str(bs[-1][1])]
		var early := []
		for b in bs.slice(0, -1):
			var knows := false
			for part in str(b[0]).split("&"):
				knows = knows or part.strip_edges() in met
			if knows:
				own.append(str(b[1]))
			else:
				early.append(b)
		var mine := _reach(own)
		for b in early:
			var says: Dictionary = g.nodes.get(str(b[1]), { })
			var greets := false
			for s in says.get("set", []):
				greets = greets or str(s) in met
			if greets:
				continue
			var elsewhere := true
			var any := false
			for part in str(b[0]).split("&"):
				for x in part.split("|"):
					var f := x.strip_edges().split("==")[0].split(">=")[0]
					if f == "" or f.begins_with("!"):
						continue
					any = true
					var out := false
					for w in where.get(f, []):
						out = out or not mine.has(w)
					elsewhere = elsewhere and out and not f in OVER and not f in FINE
			ok(not any or not elsewhere, "%s can say %s (%s) to somebody they haven't met" % [id, b[1], b[0]])
	ok(people > 40, "looked at everybody: %d" % people)

func _at(s: Dictionary) -> void:
	g._new_state()
	g.S.merge(s, true)

# The line that a conversation opens on.
func _opens(id: String) -> String:
	while g.nodes[id].has("branch"):
		var to := ""
		for b in g.nodes[id]["branch"]:
			if g._cond(b[0]):
				to = str(b[1])
				break
		if to == "":
			return ""
		id = to
	return id

# Say the line, and go on to the next, up to the first choice.
func _through(id: String) -> Array:
	var out := []
	id = _opens(id)
	while id != "" and g.nodes.has(id) and out.size() < 12:
		out.append(id)
		g._apply(g.nodes[id].get("set", []))
		if g.nodes[id].has("ch"):
			break
		id = str(g.nodes[id].get("to", ""))
		if g.nodes.has(id):
			id = _opens(id)
	return out

func _cases() -> void:
	# The Marshal, after the burrows.
	_at({ "loc": "gala", "g_met_tik": true })
	ok(g.Story.hint(g.S).find("red one") < 0, "the hint doesn't send you back to the Marshal")
	ok(_through("eg_bolo") == ["g_bo_late", "g_bo_hub"], "the Marshal says who he is")
	ok(g.S["j"].has("g_p_bolo") and g.S["j"].has("g_sp_jubb"), "and his pages open")
	ok(_opens("eg_bolo") == "g_bo_hub", "once")
	# The Matron, after the song, with and without the bell.
	_at({ "loc": "halcyon", "h_noor": true, "h_tr1": true })
	ok(g.Story.hint(g.S).find("bell is locked") >= 0, "the hint has got as far as the bell")
	ok(_through("eh_ovessa") == ["h_ov_late", "h_ov_bell"], "the Matron says who she is, then asks")
	ok(g.S["j"].has("h_p_ovessa"), "and her page opens")
	_at({ "loc": "halcyon", "h_noor": true, "h_tr1": true, "h_bell_ok": true, "h_tr2": true })
	ok(_through("eh_ovessa") == ["h_ov_late", "h_ov_ready"], "a save where she never did")
	# The gatehouse and the archive, everything read first.
	for w in [false, true]:
		_at({ "loc": "sedge", "w3": true, "wlog": true })
		if w:
			g.S["w24"] = true
		ok(_through("e_dagh") == ["dagh_late", "dagh_puzzle1" if w else "dagh_feed"], "the gatekeeper says who he is")
		ok(g._flag("know_surge") and g.S["m"].has("s_rill") and g.S["j"].has("p_dagh"), "and what is below the gate")
	_at({ "loc": "sedge", "tal1": true, "tal2": true, "tal3": true })
	ok(_through("e_baru") == ["baru_late", "baru_ask"], "the archivist says who he is")
	# The scholar on the bank, after the mountain.
	_at({ "loc": "sedge", "src_back": true, "reg": "none" })
	ok(_through("e_maren") == ["maren_1", "maren_1b", "maren_1c", "maren_back_n"], "the fourth ambassador says hello, then asks about the mountain")
	_at({ "loc": "went", "wn_met_mended": true })
	ok(_through("ewn_knocked") == ["wn_kl_late", "wn_kl_late2", "wn_kl_c"], "the one at the door gives a name")
	# The first morning: nothing gives the board away before it's been read.
	_at({ "knows_ines": true, "page": true })
	ok(_through("e_ines") == ["ines_0p"], "she sends you to the board first")
	ok(g._page_text(g.jdata["p_ines"]).find("first") < 0, "and her page doesn't tell either")
	g.S["seen_board"] = true
	ok(_through("e_ines") == ["ines_confront", "ines_tell", "ines_choice"], "then she tells it")
	ok(_opens("e_ines") == "ines_choice", "and only asks, the next time")
	ok(g._page_text(g.jdata["p_ines"]).find("first") >= 0, "her page knows now")
	_at({ "seen_board": true, "knows_ines": true, "met_ines": true })
	ok(_through("e_ines") == ["ines_tell", "ines_choice_n"], "without her page, she doesn't say that you have it")
	# Aboard for the first time.
	_at({ "seen_board": true, "interviewed": true, "sworn": true, "here": "ship" })
	ok(g.Story.hint(g.S).find("campus") < 0, "the hint knows that you're aboard")
	ok(_opens("e_decks") == "e_decks0", "the other rooms are shut for take-off")
	g.S["launched"] = true
	ok(_opens("e_decks") == "e_decks1", "and open after it")
	# Friends that were walked past.
	_at({ "third": true })
	ok(_opens("q_third_k") == "q_third2n", "a courier nobody has met is introduced")
	g._apply(["j:p_kiran"])
	ok(_opens("q_third_k") == "q_third2", "and one you know isn't")
	ok(_opens("helm_up") == "helm_2n", "so is the technician")
	_at({ "loc": "exchange" })
	ok(_opens("mx_sale_0") == "mx_sale_1n", "so is the bidder in the third row")
	ok(g._gtxt(str(g.nodes["u_go5"]["t"])).find("{") < 0, "the button in the story is the player's own")

# Places come to in an unusual order: a later one knows what an earlier one settled.
func _orders() -> void:
	var done := ["sedge_done", "oum_done", "halcyon_done", "quiet_done", "exchange_done", "concord_done"]
	# What goes into the rim is lent back for as long as there's a door that opens for it.
	for all in [false, true]:
		_at({ "loc": "earth", "has_relic": true, "relic_set": true, "ea_set": true, "ea_frags": 1 })
		for f in done:
			g.S[f] = all or f != "sedge_done"
		if all:
			ok(_opens("ea_rel_lend") == "ea_rel_end", "nothing left to lend it for")
			ok(_opens("tz_h_2") == "tz_h_none" and _opens("e_cradle") == "cradle_rim", "and it stays in the rim")
		else:
			ok(_through("ea_rel_b2") == ["ea_rel_lend1", "ea_rel_end"], "the piece is lent back")
			ok(_opens("tz_h_2") == "tz_h_has" and _opens("e_cradle") == "cradle_done", "and it's in your pocket after that")
	# And again at the heart of the garden.
	_at({ "tz_out": "wait", "has_relic": true, "relic_set": true })
	ok(_opens("tz_o_wait3") == "tz_o_wait4", "a cutting for the doors still to come")
	for f in done:
		g.S[f] = true
	ok(_opens("tz_o_wait3") == "tz_end" and _opens("e_cradle") == "cradle_gone", "none when there aren't any")
	# A closed Service, and calls still to make.
	_at({ "loc": "space", "earth": "withdraw" })
	ok(_through("e_starmap") == ["lawn_later_1", "starmap_fly"], "she says why you're still flying")
	ok(_opens("e_starmap") == "starmap_fly", "once")
	_at({ "loc": "space" })
	ok(_opens("e_starmap") == "starmap_fly", "and not at all otherwise")
	# A piece from the sale opens the door on the moon.
	_at({ "frag_gone": true, "frag_lot": true })
	ok(_opens("eqm_door") == "qm_door_open" and _opens("h_stone_3") == "h_stone_ch", "any piece will do")
	ok(_opens("u_dais_tq") == "u_dais_took3", "and it's counted")
	g.S.erase("frag_lot")
	ok(_opens("eqm_door") == "qm_door_no" and _opens("u_dais_tq") == "u_dais_took1", "none is none")
	# Two jobs that would give places away.
	var job := ""
	for c in g.nodes["ms_hub"]["ch"]:
		if c["to"] == "ns_go":
			job = c["if"]
	for t in [[{ }, true], [{ "ns1": true }, false], [{ "ns1": true, "halcyon_done": true }, true], [{ "ns1": true, "ns2": true, "halcyon_done": true }, false], [{ "ns1": true, "ns2": true, "quiet_done": true, "halcyon_done": true }, true]]:
		_at({ "loc": "space" })
		g.S.merge(t[0], true)
		ok(g._cond(job) == t[1], "the wall job with %s" % str(t[0]))
	# The gardens, for people who have only heard of them, and people who have been.
	_at({ "loc": "exchange", "tessera_done": true })
	var said := []
	for c in g.nodes["mx_ma_hub"]["ch"]:
		if g._cond(str(c.get("if", ""))):
			said.append(c["to"])
	ok("mx_ma_been" in said and not "mx_ma_tess" in said, "the auctioneer hears that you've been")
	ok(_opens("eqm_ring") == "qm_ring_been", "you know the sixth picture")
	ok(_opens("mx_starmap") == "mx_starmap_t" and _opens("mx_sale_l") == "mx_sale_2", "and so does the map")
	g.S["mx_ma_been"] = true
	ok(_opens("mx_sale_l") == "mx_sale_2b", "it's read out as it now stands")
	for id in ["mx_sale_2", "mx_sale_2b"]:
		ok(g.nodes[id]["ch"].size() == 4, "with the same four answers")
	ok(_opens("mr_wy_l") == "mr_wy_been", "the pilot is told")
	ok(_opens("ro_wy") == "ro_wy_t", "or asks later")
	g.S["mr_wy_told"] = true
	ok(_opens("ro_wy") == "ro_wy_tb", "and remembers that they put it off")
	# What's left where the river turns, and whose it was.
	for t in [["ea_lent", "dais_left_l"], ["tz_cutting", "dais_left_c"], ["", "dais_left_1"]]:
		_at({ })
		if t[0] != "":
			g.S[t[0]] = true
		ok(_opens("dais_left2") == t[1], "left behind: " + str(t[0]))
	# With the Service closed, nobody speaks as if it were open.
	for closed in [false, true]:
		_at({ "earth": "withdraw" if closed else "guest" })
		ok(_opens("cs_comms") == ("cs_comms_w" if closed else "cs_comms_1"), "a letter")
		ok(_opens("k_comms") == ("k_comms_w" if closed else "k_comms_1"), "a draft")
		for t in [["ty_ha_decide", "ty_d_told"], ["mr_ma_hold", "mr_d_report"]]:
			var open_to := []
			for c in g.nodes[t[0]]["ch"]:
				if g._cond(str(c.get("if", ""))) and str(c["to"]).begins_with(t[1]):
					open_to.append(str(c["to"]))
			ok(open_to.size() == 1, "one of each answer: " + str(t[0]))
	_at({ })
	ok(_opens("qm_wall_q") == "qm_wall_done2", "nor whose words those are")
	ok(_opens("eqm_ring") == "qm_ring_new" and _opens("qm_ring_q") == "qm_ring_q3", "or you don't")

func run() -> void:
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	await process_frame
	await process_frame
	_rule()
	_cases()
	_orders()
	print("First meetings: %d checks, failures=%d" % [checks, errors])
	print("DONE fails=%d" % errors)
	await preload("res://tests/audio_cleanup.gd").finish(g)
	quit(1 if errors else 0)
