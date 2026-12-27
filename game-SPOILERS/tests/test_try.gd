extends "res://main.gd"

# Finding things out for yourself: every guess, every way of looking and every answer comes
# out where the story was going anyway, with the same things settled; and a journey that's
# already past a place never hears about it.

const Try = preload("res://story_try.gd")
var checks := 0
var fails := 0

func ok(c: bool, m: String) -> void:
	checks += 1
	if not c:
		fails += 1
		print("FAIL " + m)

func _ready() -> void:
	super._ready()
	await _t()
	print("Try: %d checks" % checks)
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit(1 if fails else 0)

func _at(flags: Dictionary) -> void:
	_new_state()
	for k in flags:
		S[k] = flags[k]

func _opens(id: String) -> String:
	for i in 20:
		if id == "" or not nodes.has(id) or not nodes[id].has("branch"):
			return id
		var on := "?"
		for b in nodes[id]["branch"]:
			if _cond(b[0]):
				on = b[1]
				break
		if on == "?":
			return "?" + id
		id = on
	return "round and round"

func _says(id: String) -> Array:
	var out := []
	for c in nodes[id].get("ch", []):
		if _cond(str(c.get("if", ""))):
			out.append(str(c["t"]))
	return out

# Every way through, by every answer, keeping what was settled. A line that comes round again
# with nothing new settled has been seen. Small games come out at each of three results.
func _all(id: String, stop: Array, ends: Array, seen: Dictionary, lines: Dictionary) -> void:
	if not id in stop:
		id = _opens(id)
	if id == "" or id in stop or id.begins_with("!warp") or id.begins_with("!end"):
		ends.append([id, S.duplicate(true)])
		return
	if id.begins_with("!mini:"):
		var k := id.substr(6).split(">")
		ok(mini.INTRO.has(k[0]) and mini.PARTS.has(k[0]), "a small game called " + k[0])
		for r in [0, 1, 2, 3, 5, 8]:
			var was := S.duplicate(true)
			S["mg_" + k[0]] = r
			_all(k[1], stop, ends, seen, lines)
			S = was
		return
	ok(nodes.has(id), "a line called " + id)
	if not nodes.has(id):
		return
	var key := id + str(S.hash())
	if seen.has(key):
		return
	seen[key] = true
	lines[id] = true
	var n: Dictionary = nodes[id]
	_apply(n.get("set", []))
	if not n.has("ch"):
		_all(str(n.get("to", "")), stop, ends, seen, lines)
		return
	var here := S.duplicate(true)
	var any := false
	for c in n["ch"]:
		S = here.duplicate(true)
		if _cond(str(c.get("if", ""))):
			any = true
			_apply(c.get("set", []))
			_all(str(c["to"]), stop, ends, seen, lines)
	ok(any, "something to say at " + id)

func _from(id: String, flags: Dictionary, stop := []) -> Array:
	_at(flags)
	var ends := []
	_all(id, stop, ends, { }, met)
	return ends

var met := { }

func _t() -> void:
	await get_tree().process_frame
	# ---------------------------------------------------------------- the greenhouse
	ok(str(nodes["wake"]["t"]).contains("greenhouse"), "there's something to look at from the first line")
	for id in ["board_1", "kiran_2", "noor_2"]:
		_at({ "met_friends": true })
		ok(_opens(nodes[id]["to"]) == "tr_look", id + ": they offer to show you")
		for no in ["met_tomas", "sawB", "tr_look"]:
			_at({ "met_friends": true, no: true })
			ok(_opens(nodes[id]["to"]) == "", id + ": not if " + no)
		_at({ })
		ok(_opens(nodes[id]["to"]) == "", id + ": not from strangers")
	var out := _from("tr_look", { "met_friends": true })
	ok(out.size() == 2 and out.any(func(e): return e[0].begins_with("!warp:greenhouse")) and out.any(func(e): return e[0] == ""), "you can go, or not")
	for e in out:
		ok(not e[1].has("tomas") and not e[1].has("met_tomas"), "and nothing's settled by it")
	for bg in ["xeno", "eng"]:
		for first in ["e_log", "e_bedB"]:
			var both := _from(first, { "bg": bg })
			ok(both.size() == 1 and not both[0][1].has("tr_pair"), "one thing by itself isn't a pair")
			S = both[0][1]
			var ends := []
			_all("e_bedB" if first == "e_log" else "e_log", [], ends, { }, met)
			ok(ends[0][1].get("tr_pair", false), "both of them are, %s first" % first)
	ok(nodes["tomas_guess"]["ch"].size() >= 3, "what's wrong with it is still yours to say")

	# ---------------------------------------------------------------- the pool
	S["loc"] = "oum"
	var asks := { "loc": "oum", "u_obsA": true, "u_obsB": true }
	for q in [["u_obsA", "u_obsB"], ["u_obsA", "u_obsC"]]:
		_at({ q[0]: true, q[1]: true })
		ok(_opens("eu_quill") == "tr_u_ask", "two pools, one of them dim: a guess")
	for no in ["tr_ask", "u_placed", "u_test", "oum"]:
		_at(asks.merged({ no: true }))
		ok(_opens("eu_quill") == "tr_hub_eu_quill", "Quill doesn't ask if " + no)
	_at({ "u_obsB": true, "u_obsC": true })
	ok(_opens("eu_quill") == "tr_hub_eu_quill", "two bright pools aren't a question")
	ok(bool(nodes["tr_u_ask"].get("urgent", false)) and bool(nodes["tr_s_ask"].get("urgent", false)), "Quill brings them up without being asked")
	for g in Try.GUESS:
		for w in ["ditch", "far", "cloth"]:
			_at({ "tr_hyp": g[1], "tr_try": w })
			ok(_opens("tr_u_w_q") == "tr_u_%s_%s" % [g[1], w], "an answer for %s by %s" % [g[1], w])
	for more in [{ }, { "u_obsC": true }, { "u_obs_salt": true }, { "u_obsC": true, "u_obs_salt": true, "u_cloth": true }]:
		out = _from("tr_u_ask", asks.merged(more))
		ok(out.size() >= 6 - int(more.has("u_obsC")) - int(more.has("u_obs_salt")), "every guess comes to an end")
		ok(more.has("u_obs_salt") != ("It's the salt. The works are right there." in _says("tr_u_ask2")) and more.has("u_obsC") != ("Nobody sings to it any more." in _says("tr_u_ask2")), "and nobody guesses what they've already seen isn't so")
		for e in out:
			ok(e[0] == "" and e[1].has("tr_hyp") and not e[1].has("u_test") and not e[1].has("u_placed"), "a guess is only a guess")
	_at({ "tr_hyp": "salt" })
	ok(_opens(nodes["u_salt_2"]["to"]) == "tr_u_salt_no", "the ditch answers whoever blamed the salt")
	_at({ "tr_hyp": "song" })
	ok(_opens(nodes["u_poolC_scan2"]["to"]) == "tr_u_song_no", "the far pool answers whoever blamed the song")
	met["tr_u_salt_no"] = true
	met["tr_u_song_no"] = true
	_at({ "tr_hyp": "light" })
	ok(_opens(nodes["u_poolC_scan3"]["to"]) == "tr_u_far_l", "and is one for whoever blamed the lamps")
	_at({ })
	ok(_opens(nodes["u_salt_2"]["to"]) == "" and _opens(nodes["u_poolC_scan1"]["to"]) == "", "nobody who hasn't guessed hears about it")
	# laying the cloth, and lifting it
	out = _from("eu_poolA", { "u_obsA": true, "u_cloth": true })
	ok(out.any(func(e): return e[1].get("u_placed", false)) and met.has("tr_u_all"), "a corner, or all of it and then a corner")
	for hyp in ["", "light", "salt"]:
		var before := { "u_obsA": true, "u_cloth": true, "u_placed": true, "u_rested": true }
		if hyp != "":
			before["tr_hyp"] = hyp
		out = _from("eu_poolA", before)
		ok(out.size() >= 3, "three ways to expect it")
		for e in out:
			ok(e[1].get("u_test", false) and e[1].get("u_obs_test", false) and int(e[1]["m"].get("u_m_test", 0)) == 1 and e[1]["m"].has("u_m_council"), "whatever you expected, it's found out")
			ok(bool(e[1].get("tr_had", false)) == (hyp == "light"), "a right guess is remembered, and only a right one")

	# ---------------------------------------------------------------- hats
	const OFFER := "I've seen your ditch. Let's show Tavi."
	for have in [{ }, { "u_obs_salt": true }, { "u_heard_theory": true }]:
		_at({ "u_met_orrel": true }.merged(have))
		ok(not OFFER in _says(_opens("eu_orrel")), "nothing to show yet")
	var know := { "u_met_orrel": true, "u_obs_salt": true, "u_heard_theory": true }
	_at(know)
	ok(OFFER in _says(_opens("eu_orrel")), "two things learned, and one more thing to do")
	out = _from("tr_o_1", know)
	ok(out.filter(func(e): return e[1].get("tr_hat", false)).size() == 6, "however the race comes out")
	for e in out:
		ok(int(e[1].get("u_tt", 0)) == (1 if e[1].has("tr_hat") else 0) and not e[1].has("oum"), "Tavi thinks a little better of you, and that's all")
	_at(know.merged({ "tr_hat": true }))
	ok(_opens("eu_orrel") == "tr_o_soon1", "and it's happened once it's happened, and the rest is tonight")
	for ran in [[{ }, "tr_o_soon1"], [{ "tr_o_soon": true }, "u_orrel_2c"], [{ "u_rested": true, "tr_late": true }, "tr_o_soon1"], [{ "u_rested": true, "tr_o_soon": true }, "tr_o_did"], [{ "u_rested": true }, "tr_o_did"],
			[{ "u_rested": true, "tr_o_soon": true, "tr_late": true }, "u_orrel_2c"], [{ "u_rested": true, "tr_o_said": true }, "u_orrel_2b"]]:
		out = _from("eu_orrel", know.merged({ "tr_hat": true }).merged(ran[0]))
		_at(know.merged({ "tr_hat": true }).merged(ran[0]))
		ok(_opens("eu_orrel") == ran[1], "said when it's been said, and not before: " + str(ran[0]))
	out = _from("eu_orrel", know.merged({ "tr_hat": true }))
	ok(out.all(func(e): return int(e[1].get("u_tt", 0)) == 0), "only the once")
	_at(know)
	ok("Come and see Orrel's ditch with me." in _says("u_tavi_hub") and nodes["tr_o_t"]["to"] == "tr_o_2", "or you can ask Tavi")
	ok(_opens(nodes["u_salt_2"]["to"]) == "tr_o_hint" and _opens(nodes["u_tavi_fair"]["to"]) == "tr_o_hint", "Quill has noticed, whichever you learn last")
	_at({ "u_obs_salt": true })
	ok(_opens(nodes["u_salt_2"]["to"]) == "" and not "Come and see Orrel's ditch with me." in _says("u_tavi_hub"), "but not before there's anything to notice")
	for hat in [false, true]:
		var s := { "u_obs_salt": true, "u_obs_lamps": true, "u_heard_theory": true }
		if hat:
			s["tr_hat"] = true
		_at(s)
		ok(_opens("u_c_lamps") == ("tr_o_lamps" if hat else "tr_as_u_c_lamps"), "what Tavi says about the lamps")
		ok(_opens("u_c_salt") == ("tr_o_salt_q" if hat else "tr_as_u_c_salt_q"), "what Quill says about the salt")
		ok(_opens("u_c_salt_wrong") == ("tr_o_wrong" if hat else "tr_as_u_c_salt_wrong"), "what Tavi says about the salt")
		ok(nodes[_opens("u_c_lamps")]["to"] == "u_c_lamps2", "and on to the same place")
		out = _from("u_c_salt_wrong", s, ["u_end"])
		ok(out.size() == 1 and out[0][0] == "u_end" and out[0][1]["oum"] == "wrong" and out[0][1]["u_wrong"] == "salt", "the same wrong answer")
	for end in ["own", "wrong"]:
		_at({ "oum": end, "tr_hat": true, "u_met_orrel": true })
		ok(_opens("eu_orrel") == ("u_orrel_done" if end == "wrong" else "tr_o_done"), "Orrel, afterwards: " + end)
	_at({ "oum": "own", "u_met_orrel": true })
	ok(_opens("eu_orrel") == "u_orrel_done", "Orrel, afterwards, with no hats")

	# ---------------------------------------------------------------- the river
	_at({ "sedge_q1": true, "ev": 2 })
	ok(_opens("e_quill_sedge") == "tr_s_ask", "two records: a guess")
	for no in ["tr_s_ask", "third", "sedge"]:
		_at({ "sedge_q1": true, "ev": 2, no: true })
		ok(_opens("e_quill_sedge") == "q_s_hub", "Quill doesn't ask if " + no)
	_at({ "sedge_q1": true, "ev": 3, "met_tii": true, "met_thond": true })
	ok(_opens("e_quill_sedge") == "q_third", "the answer comes before the question")
	for more in [{ }, { "ev_tally": true }, { "ev_tally": true, "ev_cores": true }]:
		out = _from("tr_s_ask", { "ev": 2 }.merged(more))
		ok(out.size() >= 4 and out.all(func(e): return e[0] == "" and e[1].has("tr_s_hyp") and not e[1].has("third")), "every guess about the river comes to an end")
	out = _from("q_s_hub", { "ev": 2, "tr_s_hyp": "weir", "tr_s_ask": true }, ["_hint"])
	ok(met.has("tr_s_ask2"), "and you can change it")
	for hyp in ["tidy", "weir", ""]:
		out = _from("q_third", { "ev": 3, "tr_s_hyp": hyp } if hyp != "" else { "ev": 3 }, ["q_third2", "q_third2n"])
		ok(not out.is_empty() and _says("q_third").size() == 3, "three things to see in it")
		for e in out:
			ok(e[0].begins_with("q_third2") and e[1].get("third", false) and e[1]["m"].has("s_source") and int(e[1]["m"].get("s_listen", 0)) == 1, "and the same thing found out")

	# ---------------------------------------------------------------- the trough
	const TRY := "Show me first. Have you got a trough, and some water?"
	_at({ "rill_plan": true, "met_rill": true })
	ok(not TRY in _says("rill_decide"), "nobody's told you about the surge")
	_at({ "rill_plan": true, "met_rill": true, "know_surge": true })
	ok(TRY in _says("rill_decide"), "somebody has")
	ok(_says("rill_decide").size() == 5, "and everything you could say before, you still can")
	out = _from("tr_r_1", { "rill_plan": true, "know_surge": true }, ["rill_decide"])
	for e in out:
		if e[0] == "":
			ok(e[1]["rill"] == "calm" and int(e[1]["ti"]) == 1 and int(e[1]["m"].get("s_rill", 0)) == 1 and e[1]["tr_slip"], "Rill's talked round, just as he can be in words")
		else:
			ok(not e[1].has("rill") and not e[1].has("tr_slip"), "or you think first")
	ok(out.filter(func(e): return e[0] == "").size() == 6, "however many beads are left")
	var waiting := { "rill_plan": true, "met_rill": true, "rill": "calm", "tr_wait": true, "know_surge": true }
	_at(waiting)
	ok(_opens("e_rill") == "tr_r_more", "nor is it too late if you'd only asked for time")
	out = _from("tr_r_more", waiting)
	ok(out.any(func(e): return e[1].has("tr_slip")) and out.all(func(e): return e[1]["rill"] == "calm" and int(e[1].get("ti", 0)) == 0), "and it's settled no differently")
	waiting.erase("tr_wait")
	_at(waiting)
	ok(_opens("e_rill") == "tr_r_more", "or talked him round without it")
	out = _from("tr_r_more", waiting)
	ok(out.all(func(e): return e[1]["rill"] == "calm" and int(e[1].get("ti", 0)) == 0), "and that settles nothing twice")
	for slip in [false, true]:
		var s := { "seen_nursery": true, "rill": "calm", "met_rill": true, "ev": 3 }
		if slip:
			s["tr_slip"] = true
		_at(s)
		ok(_opens("e_rill") == ("tr_r_wait" if slip else "tr_as_rill_calm2"), "Rill, waiting")
		ok(_opens("e_nolo") == ("tr_r_nolo" if slip else "tr_as_nolo_after"), "Nolo")
		out = _from("c_flood", s, ["c_flood2"])
		ok(out.size() == 1 and out[0][0] == "c_flood2" and out[0][1]["sedge"] == "flood" and met.has("tr_r_flood") == slip, "the gates, slowly or not")
		_at(s)
		ok(_opens(nodes["c_shared2"]["to"]) == ("tr_r_half" if slip else _opens("c_shared3")), "half of them, slowly or not")

	# everything that was written gets heard
	for id in ["tr_o_t", "tr_o_hint", "tr_o_done", "tr_o_lamps", "tr_u_far_l", "tr_r_wait", "tr_r_nolo", "tr_r_half", "tr_o_salt_q"]:
		met[id] = true # opened above
	for id in Try.nodes():
		if not nodes[id].has("branch"):
			ok(met.has(id), "somebody says " + id)
			ok(Story.WHO.has(nodes[id]["who"]), "and somebody's there to: " + id)
	# asking comes up while walking about, and once
	_at({ "loc": "oum", "u_obsA": true, "u_obsB": true, "u_greeted": true })
	st = St.PLAY
	ok(_quill_urgent() == "tr_u_ask", "Quill speaks up on the shore")
	_apply(nodes["tr_u_ask"]["set"])
	ok(_quill_urgent() == "", "once")
	_at({ "loc": "sedge", "sedge_q1": true, "ev": 2 })
	ok(_quill_urgent() == "tr_s_ask", "and by the river")
