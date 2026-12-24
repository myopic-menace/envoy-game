extends "res://tests/test_arrow.gd"
# The life of a mission, from the line that hands it out to the day its place
# is left behind: how it is given, completed, handed on, set aside and listed;
# which mission the arrow serves when several are open; and what becomes of a
# save made by an older version of the game, in which missions could stay open
# for good and two of today's missions did not exist yet.
#
# It builds on the arrow suite's test players. One plays the whole game by the
# arrow, one thoroughly and two freely. Every time one of them stands still,
# the suite works out what version 1.3.9 would have had in its save at that
# moment, brings that save up to date, and expects the same missions and the
# same arrow as this version has.
#   ENVOY_MISSION_SEEDS=20   how many free players to run (default 2)
#   ENVOY_MISSION_FIRST=17   which free player to start with (default 1)

# Missions added in 1.3.10: no older save has heard of them.
const ADDED := ["k_m_keeper", "h_m_matron"]
const FIELDS := ["title", "text", "w", "opt", "steps", "done", "then", "until"]

var aging := false      # compare with an older save whenever a player stands still
var old_m := { }        # the mission table the 1.3.9 engine would hold by now
var aged := 0           # how many such comparisons were made
var aged_apart := 0     # ...at how many of them the older save differed before it was settled
var aged_added := 0     # ...and at how many it lacked a mission added since
var forms := { }        # the shapes of "where to go" sentence that were heard
var unnamed := { }      # passages already heard with their name taken away
var flaws := 0

# Keep the books the way 1.3.9 did: a mission is started only by m: and
# finished only by md:, it is never set aside, and neither happens on a
# return visit.
func _apply(effects: Array) -> void:
	if not _revisiting():
		for e in effects:
			var s := str(e)
			if s.begins_with("md:"):
				old_m[s.substr(3)] = 1
			elif s.begins_with("m:") and not old_m.has(s.substr(2)) and not ADDED.has(s.substr(2)):
				old_m[s.substr(2)] = 0
	super(effects)

func _new_state() -> void:
	super()
	old_m = { }

func flaw(m: String) -> void:
	flaws += 1
	if flaws <= 12:
		ok(false, m)

func fresh(loc: String, missions: Dictionary) -> void:
	_new_state()
	toasts.clear()
	st = St.PLAY
	sim_mode = false
	if loc != "":
		S["loc"] = loc
	for id in missions:
		S["m"][id] = missions[id]

func state(id: String) -> int:
	return int(S["m"].get(id, -1))

func title(id: String) -> String:
	return str(mdata[id]["title"])

func same_table(a: Dictionary, b: Dictionary) -> bool:
	if a.size() != b.size():
		return false
	for id in a:
		if not b.has(id) or int(a[id]) != int(b[id]):
			return false
	return true

func said(prefix: String) -> int:
	var n := 0
	for t in toasts:
		if str(t[0]).begins_with(prefix):
			n += 1
	return n

func width(s: String, size: int) -> float:
	return font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x

# Every effect list in the story: [line, effects].
func effect_lists() -> Array:
	var out := []
	for nid in nodes:
		var nd = nodes[nid]
		if not (nd is Dictionary):
			continue
		out.append([nid, nd.get("set", [])])
		for ch in nd.get("ch", []):
			out.append([nid, ch.get("set", [])])
	return out

func codex_missions() -> Array:
	tab_i = TABS.find("Missions")
	return _codex_list()

func codex_index(list: Array, id: String) -> int:
	for i in list.size():
		if str(list[i]["id"]) == id:
			return i
	return -1

# A plain flag that something within reach could set right now (`now`), or
# that something within reach could set one day but not yet (not `now`).
func find_flag(now: bool, avoid: Dictionary) -> String:
	for k in eff_where:
		var key := str(k)
		if key.begins_with("md:") or "=" in key or _flag(key) or avoid.has(key):
			continue
		var both := _goal_ents({ key: true })
		var able := not _target_among(both[0]).is_empty()
		if now and able:
			return key
		if not now and not able and not _target_among(both[1]).is_empty():
			return key
	return ""

# ---- the story data -------------------------------------------------------
func c_fields() -> void:
	var tok := RegEx.new()
	tok.compile("^!?[A-Za-z0-9_]+((>=|==)[A-Za-z0-9_]+)?$")
	var given := { }
	var ended := { }
	for it in effect_lists():
		for e in it[1]:
			var s := str(e)
			if s.begins_with("md:"):
				ended[s.substr(3)] = true
				ok(mdata.has(s.substr(3)), "line %s completes a mission that exists (%s)" % [str(it[0]), s])
			elif s.begins_with("m:"):
				given[s.substr(2)] = true
				ok(mdata.has(s.substr(2)), "line %s hands out a mission that exists (%s)" % [str(it[0]), s])
	for id in mdata:
		if mdata[id].has("then"):
			given[str(mdata[id]["then"])] = true
	for id in mdata:
		var m: Dictionary = mdata[id]
		for k in m:
			ok(FIELDS.has(str(k)), "mission %s: '%s' is a field the game knows" % [id, str(k)])
		ok(m.get("title") is String and m.get("text") is String and str(m["title"]) != "" and str(m["text"]) != "", "mission %s has a title and a text" % id)
		ok(m.get("w") is String and (str(m["w"]) == "" or WORLD_ORDER.has(str(m["w"]))), "mission %s belongs to the opening or to a real place (%s)" % [id, str(m.get("w"))])
		ok(not m.has("opt") or m["opt"] is bool, "mission %s: opt is true or false" % id)
		ok(not m.has("steps") or m["steps"] is Array, "mission %s: steps is a list" % id)
		var conds: Array = []
		conds.append_array(m.get("steps", []))
		for k in ["done", "until"]:
			if m.has(k):
				conds.append(m[k])
		for c in conds:
			ok(c is String and str(c).strip_edges() != "", "mission %s: a condition is written out (%s)" % [id, str(c)])
			for part in str(c).split("&"):
				for alt in part.split("|"):
					ok(tok.search(alt.strip_edges()) != null, "mission %s: the game can read the condition '%s'" % [id, alt.strip_edges()])
		if m.has("until"):
			ok(bool(m.get("opt", false)), "mission %s: only a side mission can run out of time" % id)
			for part in str(m["until"]).split("&"):
				for alt in part.split("|"):
					var t := alt.strip_edges().trim_prefix("!")
					ok(eff_where.has(t.split(">=")[0] if ">=" in t else t.replace("==", "=")), "mission %s: something in the story brings about '%s'" % [id, t])
		if m.has("then"):
			var nx := str(m["then"])
			ok(mdata.has(nx) and m.has("done") and str(mdata.get(nx, { }).get("w", "?")) == str(m["w"]), "mission %s hands on to a mission of the same place" % id)
		ok(given.has(id), "mission %s is handed out by some line, or follows another" % id)
		ok(ended.has(id) or m.has("done"), "mission %s can be completed" % id)
	# The missions added in this version sit between two older ones, and that
	# is how an older save comes by them.
	ok(follows.get("k_m_cairn", []) == ["k_m_keeper"] and follows.get("h_m_song", []) == ["h_m_matron"], "the two added missions follow the ones before them: %s" % str(follows))
	for id in ADDED:
		ok(mdata.has(id) and not bool(mdata[id].get("opt", false)), "%s is a main mission of this version" % id)
	for a in follows:
		for b in follows[a]:
			ok(str(mdata[a]["w"]) == str(mdata[b]["w"]), "%s and %s, handed out by the same line, belong to the same place" % [str(a), str(b)])

# Every place a mission's title is drawn, and the passage names in the map's
# list of ways out.
func c_fit() -> void:
	for id in mdata:
		var t := title(id)
		ok(width(t, 14) <= 208.0, "'%s' fits its row in the Codex (%d of 208)" % [t, int(width(t, 14))])
		ok(width(t, 18) <= 320.0, "'%s' fits as a heading in the Codex (%d of 320)" % [t, int(width(t, 18))])
		ok(width("Now: " + t, 12) <= 260.0, "'Now: %s' fits the top bar and the pause card (%d of 260)" % [t, int(width("Now: " + t, 12))])
		for pre in ["Mission complete: ", "New mission: ", "Nothing to do for that one yet. Still on: "]:
			ok(width(pre + t, 13) <= 580.0, "the notice '%s%s' fits the screen (%d of 580)" % [pre, t, int(width(pre + t, 13))])
	var ways := 0
	for mid in maps:
		for e in maps[mid]["ents"]:
			if not e.has("way"):
				continue
			ways += 1
			var way := str(e["way"])
			ok(way != "" and way == way.strip_edges() and way == way.to_lower(), "the passage name '%s' on %s is plain lower case, as it is used mid-sentence" % [way, mid])
			ok(str(e.get("node", "")) != "" and talk_warps.get(mid, []).has(maps[mid]["ents"].find(e)), "'%s' on %s names something that can take you somewhere" % [way, mid])
			ok(_fit_lines(font, way.substr(0, 1).to_upper() + way.substr(1), 162.0, 13).size() <= 2, "'%s' fits a row in the list of ways out" % way)
	ok(ways >= 16, "the hatches, ferries and lifts have names (%d)" % ways)
	# Place names as Quill says them in a sentence.
	var articled := 0
	for mid in maps:
		var place := str(maps[mid]["name"])
		var said_as := _in_prose(str(mid))
		ok(said_as == place or said_as == "the " + place.trim_prefix("The "), "'%s' is said as itself, with or without 'the' (%s)" % [place, said_as])
		if maps[mid].has("the"):
			articled += 1
			ok(maps[mid]["the"] == true and not place.begins_with("The ") and said_as == "the " + place, "'%s' is marked to take 'the' and has none of its own" % place)
		ok(not said_as.begins_with("The "), "'%s' does not put a capital 'The' in the middle of a sentence" % said_as)
	ok(_in_prose("measures") == "the Hall of Measures" and _in_prose("hall") == "the Great Hall" and _in_prose("lume") == "Lume, the Delta City" and _in_prose("maren_home") == "Maren's House", "place names read naturally in a sentence (%d marked)" % articled)

# ---- which mission comes first ---------------------------------------------
func c_order() -> void:
	fresh("", { })
	ok(_pinned() == "" and _own_mission() == "" and _objective_line() == "" and _objective_target().is_empty(), "no missions, no objective")
	fresh("", { "tomas": 0, "hall": 0, "rankings": 0 })
	ok(_own_mission() == "hall" and _pinned() == "hall", "the oldest open main mission comes first, even behind an older side mission: %s" % _own_mission())
	ok(_mission_queue() == ["hall", "rankings"], "main missions are tried oldest first, and side ones wait while a main one is open: %s" % str(_mission_queue()))
	S["m"]["hall"] = 1
	ok(_own_mission() == "rankings", "a finished mission is passed by")
	S["m"]["rankings"] = 2
	ok(_own_mission() == "tomas" and _mission_queue() == ["tomas"], "a side mission stands in when no main one is open: %s" % str(_mission_queue()))
	S["m"]["rankings"] = 0
	S["pin"] = "tomas"
	ok(_pinned() == "tomas" and _mission_queue() == ["tomas", "rankings"], "the mission the player chose to track comes first: %s" % str(_mission_queue()))
	ok(_own_mission() == "rankings", "…and the place still knows which one is its own")
	S["m"]["tomas"] = 1
	ok(_pinned() == "rankings", "a tracked mission that is finished gives way")
	S["m"]["tomas"] = 2
	ok(_pinned() == "rankings", "…and so does one that was set aside")
	S["pin"] = "no_such_mission"
	S["m"]["no_such_mission"] = 0
	ok(_pinned() == "rankings" and _mission_queue() == ["rankings"], "a mission this version does not know is ignored: %s" % str(_mission_queue()))
	fresh("sedge", { "wren": 0, "s_rill": 0, "s_speaker": 0, "u_m_water": 0 })
	ok(_mission_queue() == ["s_speaker"], "only the missions of the place you are in are offered: %s" % str(_mission_queue()))
	S["loc"] = "oum"
	ok(_mission_queue() == ["u_m_water"], "…wherever that is: %s" % str(_mission_queue()))
	S["loc"] = "r_sedge"
	ok(_mission_queue().is_empty() and _objective_line() == "", "nothing is tracked on a return visit: %s" % str(_mission_queue()))

# ---- being completed, and handing on ---------------------------------------
func c_completion() -> void:
	fresh("oum", { "u_m_look": 0 })
	_apply(["u_obsA"])
	_apply(["u_obsB"])
	_apply(["u_obsC"])
	ok(state("u_m_look") == 0 and not S["m"].has("u_m_test") and toasts.is_empty(), "a mission with a condition stays open until all of it is met")
	_apply(["u_obs_lamps"])
	ok(state("u_m_look") == 1 and state("u_m_test") == 0, "once it is met the mission completes and hands on to the next (%d, %d)" % [state("u_m_look"), state("u_m_test")])
	ok(said("Mission complete: " + title("u_m_look")) == 1 and said("New mission: " + title("u_m_test")) == 1 and toasts.size() == 2, "…and says so, once: %s" % str(toasts))
	ok(S.get("nw", { }).has("u_m_test"), "the mission handed on is marked as new in the Codex")
	_apply(["u_cloth"])
	ok(toasts.size() == 2 and state("u_m_test") == 0, "nothing is said twice")
	fresh("oum", { "u_m_test": 1, "u_m_look": 0 })
	_apply(["u_obsA", "u_obsB", "u_obsC", "u_obs_lamps"])
	ok(state("u_m_look") == 1 and state("u_m_test") == 1 and said("New mission") == 0, "a mission already held is not handed out again")
	# A mission that waits on a single answer is completed by any answer.
	var one := 0
	for id in mdata:
		var d := str(mdata[id].get("done", ""))
		if d == "" or "&" in d or "|" in d or "=" in d or ">" in d or d.begins_with("!"):
			continue
		for it in effect_lists():
			for e in it[1]:
				var s := str(e)
				if s != d and not s.begins_with(d + "="):
					continue
				one += 1
				fresh(str(mdata[id]["w"]), { id: 0 })
				_apply([s])
				ok(state(id) == 1 and said("Mission complete: " + title(id)) == 1, "'%s' (line %s) completes %s" % [s, str(it[0]), id])
	ok(one >= 10, "missions that wait on one answer were tried with every answer there is (%d)" % one)
	# Completing by name still works for every mission, given or not.
	fresh("sedge", { "s_rill": 0 })
	_apply(["md:s_rill", "md:s_maren"])
	ok(state("s_rill") == 1 and state("s_maren") == 1 and said("Mission complete") == 2, "a line can complete a mission outright")
	_apply(["md:s_rill"])
	ok(said("Mission complete") == 2, "…once")

# ---- running out of time ---------------------------------------------------
func c_set_aside() -> void:
	fresh("", { "ines": 0 })
	_apply(["interviewed"])
	ok(state("ines") == 2 and toasts.is_empty(), "a side mission whose time has passed is set aside, without a fuss (%d, %s)" % [state("ines"), str(toasts)])
	ok(_mission_queue().is_empty(), "…and is no longer a thing to do")
	_apply(["md:ines"])
	ok(state("ines") == 1, "a line that completes it outright still does")
	fresh("", { })
	S["interviewed"] = true
	_apply(["m:ines"])
	ok(not S["m"].has("ines") and toasts.is_empty(), "it is not handed out once it can no longer be done")
	fresh("", { })
	_apply(["m:ines"])
	ok(state("ines") == 0 and said("New mission: " + title("ines")) == 1, "…and is, before that")
	for answer in ["vault_told", "ines=report", "ines=self", "ines=silent"]:
		fresh("", { "ines": 0 })
		_apply([answer])
		ok(state("ines") == 1 and said("Mission complete: " + title("ines")) == 1, "'%s' completes it" % answer)
	fresh("", { "ines": 0 })
	_apply(["vault_told", "interviewed"])
	ok(state("ines") == 1, "done in the same breath as its time runs out counts as done")
	var timed := 0
	for id in mdata:
		if not mdata[id].has("until"):
			continue
		timed += 1
		fresh(str(mdata[id]["w"]), { id: 0 })
		for part in str(mdata[id]["until"]).split("&"):
			S[part.strip_edges()] = true
		_mission_sweep()
		ok(state(id) == 2, "%s is set aside when its time has passed" % id)
	ok(timed >= 1, "there is a mission that can run out of time")

# ---- leaving a place ---------------------------------------------------------
func c_leaving() -> void:
	fresh("sedge", { "rankings": 1, "wren": 0, "s_speaker": 0, "s_rill": 0, "s_maren": 1, "u_m_water": 0 })
	S["pin"] = "s_rill"
	_close_world("sedge")
	ok(state("s_speaker") == 2 and state("s_rill") == 2, "what was still open when you leave is set aside")
	ok(state("s_maren") == 1 and state("rankings") == 1, "what was done stays done")
	ok(state("u_m_water") == 0 and state("wren") == 0, "other places are left alone")
	ok(not S.has("pin"), "a tracked mission that was set aside is no longer tracked")
	ok(toasts.is_empty(), "nothing is announced for a mission set aside")
	fresh("oum", { "u_m_council": 0, "u_m_mim": 0 })
	S["oum"] = "open"
	S["pin"] = "u_m_water"
	S["m"]["u_m_water"] = 0
	S["m"]["u_m_council"] = 0
	_close_world("sedge")
	ok(str(S.get("pin", "")) == "u_m_water" and state("u_m_council") == 1, "leaving one place does not touch what is tracked in another")
	fresh("oum", { "u_m_council": 0, "u_m_mim": 0 })
	S["oum"] = "open"
	_close_world("oum")
	ok(state("u_m_council") == 1 and state("u_m_mim") == 2, "a mission whose condition is met by leaving is completed, not set aside")
	ok(said("Mission complete: " + title("u_m_council")) == 1 and toasts.size() == 1, "…and says so")
	fresh("oum", { "u_m_council": 0 })
	S["oum"] = "open"
	_close_world("oum", true)
	ok(state("u_m_council") == 1 and toasts.is_empty(), "…unless asked to be quiet about it")
	fresh("", { "tomas": 0, "launch": 1, "s_speaker": 0 })
	_close_world("")
	ok(state("tomas") == 2 and state("launch") == 1 and state("s_speaker") == 0, "the opening is settled the same way")
	# The real thing: the line that ends a visit.
	fresh("tycho", { "ty_m": 0 })
	S["launched"] = true
	S["ty_met"] = true
	S["pin"] = "ty_m"
	_set_map("tycho", 20.0, 20.0, "d")
	_do("end:tycho")
	ok(state("ty_m") == 1 and _flag("tycho_done"), "ending a visit completes the mission that was the visit")
	ok(said("Mission complete: " + title("ty_m")) == 1, "…and says so")
	ok(str(S.get("loc", "")) == "space" and map_id == "ship" and not S.has("pin"), "back aboard, in flight, with nothing tracked")
	ok(st == St.CARDS, "the end card comes up (%d)" % st)
	if st == St.CARDS:
		card_done.call()
		virt.append("ok")
		_u_summary()
	ok(st == St.DIALOG and dnode_id.begins_with("hm_"), "Quill has a suggestion for the evening")
	_end_dialog()
	ok(st == St.PLAY and _pinned() == "" and _objective_line() == "" and _objective_target().is_empty(), "and afterwards there is no objective in flight")
	fresh("", { "launch": 1, "tomas": 0, "wren": 1 })
	_set_map("ship", 12.0, 12.2, "u")
	_do("end")
	ok(_flag("launched") and state("tomas") == 2 and st == St.CARDS, "launching settles the opening")
	if st == St.CARDS:
		card_done.call()
		virt.append("ok")
		_u_summary()
	st = St.PLAY

# ---- the Codex list ----------------------------------------------------------
func c_codex() -> void:
	fresh("sedge", { "rankings": 1, "tomas": 2, "s_speaker": 1, "s_hathe": 0, "s_listen": 0, "s_rill": 0, "s_maren": 0 })
	var list := codex_missions()
	var ids := []
	var groups := []
	for it in list:
		ids.append(str(it["id"]))
		if not groups.has(str(it["grp"])):
			groups.append(str(it["grp"]))
		var s := state(str(it["id"]))
		ok(bool(it["m"]) == (s == 0) and bool(it["done"]) == (s == 1) and bool(it["aside"]) == (s == 2), "%s is listed for what it is" % str(it["id"]))
	ok(groups == ["Active", "Optional", "Complete", "Set aside"], "the groups come in order: %s" % str(groups))
	ok(ids == ["s_hathe", "s_listen", "s_rill", "s_maren", "rankings", "s_speaker", "tomas"], "missions are listed by group, oldest first: %s" % str(ids))
	ok(str(list[0]["sub"]) == "Active  ·  tracked" and bool(list[0]["pin"]), "the mission being followed is marked: %s" % str(list[0]["sub"]))
	var marked := 0
	for it in list:
		if bool(it["pin"]):
			marked += 1
	ok(marked == 1, "one mission is marked as tracked (%d)" % marked)
	var rows := _codex_rows(list)
	var heads := []
	for r in rows:
		if r.has("hdr"):
			heads.append("%s %d" % [str(r["hdr"]), int(r["n"])])
	ok(heads == ["Active 2", "Optional 2", "Complete 2", "Set aside 1"], "each group has a heading and a count: %s" % str(heads))
	ok(str(list[6]["sub"]) == "Set aside  ·  its moment has passed", "a mission set aside says so, and that it cannot be taken up again: %s" % str(list[6]["sub"]))
	ok(width(str(list[6]["sub"]).to_upper(), 11) <= 320.0, "…in a line that fits under the heading")
	S["pin"] = "s_maren"
	list = codex_missions()
	ok(str(list[2]["id"]) == "s_maren" and str(list[2]["sub"]) == "Optional  ·  tracked" and not bool(list[0]["pin"]), "a side mission the player tracks leads its group and is the one marked")
	st = St.CODEX
	j_sel = codex_index(list, "tomas")
	virt.append("ok")
	_u_codex()
	virt.clear()
	ok(str(S.get("pin", "")) == "s_maren", "a mission set aside cannot be tracked")
	j_sel = codex_index(list, "rankings")
	virt.append("ok")
	_u_codex()
	virt.clear()
	ok(str(S.get("pin", "")) == "s_maren", "nor can a finished one")
	j_sel = codex_index(list, "s_listen")
	virt.append("ok")
	_u_codex()
	virt.clear()
	ok(str(S.get("pin", "")) == "s_listen" and j_sel == 0, "an open one can, and the list goes back to the top")
	st = St.PLAY

# ---- a tracked mission with nothing to do yet --------------------------------
func c_idle() -> void:
	fresh("", { "rankings": 0 })
	var plain := _objective_target()
	ok(not plain.is_empty() and not guessing and _serving() == "rankings" and not pin_idle, "the first mission of the game has somewhere to go")
	var ent0 := int(plain.get("ent", -1))
	mdata["zz_side"] = { "w": "", "opt": true, "steps": ["zz_never"], "title": "A thing for later", "text": "Nothing can be done about this yet." }
	S["m"]["zz_side"] = 0
	_objective_target()
	ok(_serving() == "rankings" and not pin_idle and _pinned() == "rankings", "a side mission nobody tracks changes nothing")
	var list := codex_missions()
	st = St.CODEX
	j_sel = codex_index(list, "zz_side")
	toasts.clear()
	virt.append("ok")
	_u_codex()
	virt.clear()
	st = St.PLAY
	ok(str(S.get("pin", "")) == "zz_side" and _pinned() == "zz_side", "the player tracks it in the Codex")
	ok(pin_idle and _serving() == "rankings", "with nothing to do for it yet, the arrow goes on serving the main mission (%s)" % _serving())
	ok(_objective_line() == title("rankings"), "the top bar names the mission being served: %s" % _objective_line())
	ok(said("Nothing to do for that one yet. Still on: " + title("rankings")) == 1 and toasts.size() == 1, "and the player is told so, once: %s" % str(toasts))
	var o := _objective_target()
	ok(int(o.get("ent", -2)) == ent0 and not guessing, "the arrow points where it did")
	list = codex_missions()
	var side_row: Dictionary = list[codex_index(list, "zz_side")]
	var main_row: Dictionary = list[codex_index(list, "rankings")]
	ok(bool(side_row["pin"]) and not bool(main_row["pin"]), "the Codex still shows the player's choice as the tracked one")
	_hint(0)
	ok(str(nodes["_hint_now"]["t"]).contains(title("rankings")), "a nudge is about the mission being served: %s" % str(nodes["_hint_now"]["t"]).substr(0, 60))
	_end_dialog()
	st = St.PLAY
	_hint(2)
	ok(not str(nodes["_hint_now"]["t"]).contains("not sure"), "the way is told plainly")
	_end_dialog()
	st = St.PLAY
	# Asked in passing, Quill gives the advice of the moment, wherever that is.
	var loc_was = S.get("loc", "")
	for l in QUILL_TALK:
		S["loc"] = l
		start_dialog("_hint")
		ok(dpages.size() == 1 and dpages[0] == Story.fmt(Story.hint(S), S) and str(dpages[0]).length() > 20, "Quill has something to say on %s: %s" % [l, str(dpages)])
		_end_dialog()
		st = St.PLAY
	S["loc"] = loc_was
	# Now something can be done for it.
	var k := find_flag(true, _goal_wants("rankings"))
	ok(k != "", "something within reach can be done right now (%s)" % k)
	mdata["zz_side"] = { "w": "", "opt": true, "done": k, "title": "A thing for later", "text": "Now it can be done." }
	o = _objective_target()
	ok(not pin_idle and _serving() == "zz_side" and not o.is_empty() and not guessing, "as soon as there is something to do for it, the arrow serves the tracked mission")
	ok(_objective_line() == "A thing for later", "and the top bar names it")
	_apply([k])
	ok(state("zz_side") == 1 and _pinned() == "rankings" and _serving() == "rankings", "when it is done, the main mission is back in front")
	ok(_objective_line() == title("rankings"), "…at once, before the arrow has looked again")
	mdata.erase("zz_side")

# ---- when nothing is certain ---------------------------------------------------
func c_guess() -> void:
	fresh("", { })
	var k := find_flag(false, { })
	ok(k != "", "the story holds something that cannot be done from the start (%s)" % k)
	if k == "":
		return
	mdata["zz_guess"] = { "w": "", "steps": [k], "title": "A guess", "text": "Nothing within reach can do this yet." }
	S["m"] = { "zz_guess": 0 }
	var o := _objective_target()
	ok(not o.is_empty() and guessing and _serving() == "zz_guess", "with nothing sure to do, the arrow offers its best guess")
	var wt := _where_text()
	ok(wt.begins_with("I am not sure of this one, but it is my best guess. ") and wt.length() > 60, "and Quill says that it is one: %s" % wt)
	S["m"] = { "zz_guess": 0, "rankings": 0 }
	o = _objective_target()
	ok(not o.is_empty() and not guessing and _serving() == "rankings" and _pinned() == "zz_guess" and not pin_idle, "a later main mission that can be got on with stands in for one that cannot (%s)" % _serving())
	ok(_objective_line() == title("rankings") and not _where_text().begins_with("I am not sure"), "and it is named, and the way to it told plainly")
	var list := codex_missions()
	ok(bool(list[codex_index(list, "rankings")]["pin"]) and not bool(list[codex_index(list, "zz_guess")]["pin"]), "the Codex marks the mission the top bar names")
	S["pin"] = "zz_guess"
	_objective_target()
	ok(pin_idle and _serving() == "rankings", "tracked by choice, it gives way just the same")
	S.erase("pin")
	var k2 := find_flag(true, { })
	mdata["zz_side"] = { "w": "", "opt": true, "done": k2, "title": "An errand", "text": "This could be done now." }
	S["m"] = { "zz_guess": 0, "zz_side": 0 }
	o = _objective_target()
	ok(guessing and _serving() == "zz_guess", "but the arrow does not turn to a side mission nobody asked to follow (%s)" % _serving())
	S["pin"] = "zz_side"
	o = _objective_target()
	ok(not guessing and not pin_idle and _serving() == "zz_side", "unless the player tracks it")
	mdata.erase("zz_guess")
	mdata.erase("zz_side")

# ---- Quill speaking up ---------------------------------------------------------
func urgent_state(world: String, cond: String) -> void:
	fresh(world, { })
	S["has_quill"] = true
	for part in cond.split("&"):
		var t := part.strip_edges()
		if t.begins_with("!"):
			continue
		if ">=" in t:
			S[t.split(">=")[0]] = int(t.split(">=")[1])
		elif "==" in t:
			S[t.split("==")[0]] = t.split("==")[1]
		else:
			S[t] = true

func c_urgent() -> void:
	var found := { }
	for w in QUILL_TALK:
		var q: Dictionary = nodes.get(str(QUILL_TALK[w]), { })
		for b in q.get("branch", []):
			var line := str(b[1])
			if not bool(nodes.get(line, { }).get("urgent", false)):
				continue
			found[line] = [str(w), str(b[0])]
			ok(not "|" in str(b[0]), "the urgent line %s has a plain condition" % line)
			urgent_state(str(w), str(b[0]))
			ok(_cond(b[0]) and _quill_urgent() == line, "Quill speaks up when the story turns on it (%s)" % line)
			sim_mode = true
			ok(_quill_urgent() == "", "…but not inside a simulation")
			sim_mode = false
			_apply(nodes[line].get("set", []))
			ok(_quill_urgent() == "", "having said it, Quill does not say it again")
	ok(found.has("q_third"), "the line the first big place turns on is one of them: %s" % str(found.keys()))
	for nid in nodes:
		var nd = nodes[nid]
		if nd is Dictionary and bool(nd.get("urgent", false)):
			ok(found.has(str(nid)), "the urgent line %s is one Quill can reach by itself" % str(nid))
	fresh("r_sedge", { })
	S["has_quill"] = true
	ok(_quill_urgent() == "", "nothing is urgent on a return visit")

# The same through the game's own clock: standing in the place, not asking.
func c_urgent_tick() -> void:
	var line: Array = [str(nodes["e_quill_sedge"]["branch"][1][0]), str(nodes["e_quill_sedge"]["branch"][1][1])]
	urgent_state("sedge", line[0])
	S["launched"] = true
	S["m"]["s_listen"] = 0
	_set_map("lume", 51.0, 47.3, "d")
	st = St.PLAY
	fx_phase = 0
	mark_t = 0.0
	set_process(true)
	for i in 4:
		await get_tree().process_frame
	set_process(false)
	ok(st == St.DIALOG and dnode_id == line[1], "left alone, Quill starts the conversation itself (%d, %s)" % [st, dnode_id])
	ok(state("s_listen") == 1 and state("s_source") == 0, "and the story moves on with it")
	for guard in 40:
		if st != St.DIALOG:
			break
		if dmode != "text":
			dsel = 0
			choice_t = 0.0
		_dialog_ok()
	st = St.PLAY
	mark_t = 0.0
	set_process(true)
	for i in 4:
		await get_tree().process_frame
	set_process(false)
	ok(st == St.PLAY, "once said, it is not said again (%d, %s)" % [st, dnode_id])

# ---- an older save, through a real file ------------------------------------------
func c_older_save() -> void:
	# In flight after the opening and three places, as 1.3.9 left things: side
	# missions still open everywhere, and missions that it never closed at all.
	fresh("space", { "rankings": 1, "hall": 1, "tomas": 0, "ines": 0, "wren": 1, "launch": 1,
		"s_speaker": 1, "s_hathe": 1, "s_listen": 1, "s_source": 1, "s_council": 1, "s_rill": 0, "s_maren": 0, "s_gift": 1,
		"u_m_water": 1, "u_m_look": 0, "u_m_test": 1, "u_m_council": 0, "u_m_mim": 0, "ty_m": 0 })
	for k in ["launched", "interviewed", "sedge_done", "oum_done", "tycho_done", "u_obsA", "u_obsB", "u_obsC", "u_obs_lamps", "ty_met", "has_quill"]:
		S[k] = true
	S["sedge"] = "open"
	S["oum"] = "open"
	S["pin"] = "u_m_council"
	_set_map("ship", 12.0, 12.2, "u")
	ok(_save(), "an older save is written")
	_new_state()
	toasts.clear()
	ok(_load(), "…and loaded")
	ok(state("u_m_look") == 1 and state("u_m_council") == 1 and state("ty_m") == 1, "missions the older version never closed are complete, because what they asked was done")
	ok(state("tomas") == 2 and state("ines") == 2 and state("s_rill") == 2 and state("s_maren") == 2 and state("u_m_mim") == 2, "side missions left open in places long gone are set aside")
	ok(state("s_gift") == 1 and state("rankings") == 1 and state("u_m_test") == 1, "what was complete stays complete")
	ok(not S.has("pin") and _pinned() == "" and _objective_line() == "" and _objective_target().is_empty(), "nothing is tracked in flight")
	ok(toasts.is_empty(), "nothing is announced when a save is brought up to date: %s" % str(toasts))
	var list := codex_missions()
	var open := 0
	for it in list:
		if bool(it["m"]):
			open += 1
	ok(open == 0 and list.size() == 20, "the Codex lists them all, none as a thing still to do (%d open of %d)" % [open, list.size()])
	var settled: Dictionary = S["m"].duplicate()
	ok(_save() and _load() and same_table(S["m"], settled), "saved again, it loads the same")
	# The same save while still in the second of those places, part-way.
	fresh("oum", { "rankings": 1, "tomas": 0, "launch": 1, "s_speaker": 1, "s_rill": 0, "u_m_water": 1, "u_m_look": 0, "u_m_mim": 0 })
	for k in ["launched", "interviewed", "sedge_done", "u_obsA", "has_quill"]:
		S[k] = true
	S["sedge"] = "open"
	_set_map("lowtide", 30.0, 30.0, "d")
	ok(_save(), "an older save from the middle of a place is written")
	_new_state()
	toasts.clear()
	ok(_load(), "…and loaded")
	ok(state("u_m_look") == 0 and state("u_m_mim") == 0, "what is still to do in the place you are in stays open")
	ok(state("tomas") == 2 and state("s_rill") == 2, "what was left behind elsewhere is set aside")
	ok(_pinned() == "u_m_look" and _objective_line() == title("u_m_look"), "and the place's own mission is the one in front")

# Play up to the point where one of the added missions belongs, turn the save
# into an older one that never had it, load that, and finish the place from it.
func c_resume(world: String, go: String, before: String, added: String) -> void:
	var who := "an older save on " + world
	_new_state()
	toasts.clear()
	st = St.PLAY
	mode = "arrow"
	free = false
	taken = { }
	heard = { }
	went = { }
	chat_key = ""
	tracking = ""
	trail.clear()
	start_dialog("wake")
	if not follow(who + ", the opening", func (): return _flag("launched")):
		return
	if not steer("e_starmap", go):
		ok(false, who + ": the star map offers the place")
		return
	if not follow(who + ", up to the added mission", func (): return state(before) == 1):
		return
	ok(state(added) == 0 and _serving() == added, "%s: this version hands out the mission in between (%d)" % [who, state(added)])
	var here := map_id
	var ent := int(_objective_target().get("ent", -1))
	S["m"] = old_m.duplicate()
	ok(not S["m"].has(added) and state(before) == 1, "%s: the older save has never heard of it" % who)
	ok(_save(), who + ": written")
	_new_state()
	toasts.clear()
	ok(_load(), who + ": loaded")
	ok(state(added) == 0 and _serving() == added and _objective_line() == title(added), "%s: the save is given the mission it lacks, and it is the one in front (%s)" % [who, _serving()])
	ok(toasts.is_empty(), "%s: quietly" % who)
	var o := _objective_target()
	ok(map_id == here and not o.is_empty() and not guessing and int(o.get("ent", -2)) == ent, "%s: the arrow points where this version's own save would" % who)
	guesses = 0
	skips = 0
	stood_in = 0
	if follow(who + ", the rest of the visit", func (): return _flag(world + "_done")):
		ok(open_missions(world).is_empty(), "%s: nothing is left open: %s" % [who, str(open_missions(world))])
		ok(guesses == 0 and skips == 0 and stood_in == 0, "%s: the arrow never had to guess (%d), pass over a step (%d) or turn to another mission (%d)" % [who, guesses, skips, stood_in])
		for id in S["m"]:
			if str(mdata[id].get("w", "")) == world and not bool(mdata[id].get("opt", false)):
				ok(state(id) == 1, "%s: main mission %s is complete (%d)" % [who, id, state(id)])

# ---- an older save at every moment of a whole game ----------------------------------
# Called by the test players each time they stand still.
func standing() -> void:
	if not aging or sim_mode:
		return
	aged += 1
	var now: Dictionary = S["m"]
	var had_pin := S.has("pin")
	var pin_was := str(S.get("pin", ""))
	var o1 := _objective_target()
	var serve1 := _serving()
	var ent1 := int(o1.get("ent", -1))
	var guess1 := guessing
	var where := "%s on %s" % [serve1, map_id]
	# What the Codex and the top bar say agrees with the arrow.
	var marked := []
	for it in codex_missions():
		if bool(it["pin"]):
			marked.append(str(it["id"]))
			if not bool(it["m"]):
				flaw("the Codex marks a mission that is not open as tracked (%s)" % where)
	var queue := _mission_queue()
	if marked.size() != (0 if queue.is_empty() else 1):
		flaw("the Codex marks %s as tracked while the missions to do are %s (%s)" % [str(marked), str(queue), where])
	elif not marked.is_empty() and marked[0] != (pin_was if queue[0] == pin_was else serve1):
		flaw("the Codex marks %s, the arrow serves %s, the player tracks '%s'" % [marked[0], serve1, pin_was])
	if (_objective_line() == "") != (queue.is_empty() and not S.has("lv")):
		flaw("the top bar names a mission exactly when there is one (%s)" % where)
	# What Quill says about the way.
	var wt := _where_text()
	if o1.is_empty():
		if wt != "":
			flaw("Quill tells the way with nothing to point at (%s): %s" % [where, wt])
	else:
		var form := "here" if bool(obj["here"]) else ("by a named passage" if obj.has("by") else ("next door" if str(obj["goal"]) == str(obj["to"]) else "by way of"))
		forms[form] = int(forms.get(form, 0)) + 1
		var must := [_in_prose(map_id)] if bool(obj["here"]) else [_in_prose(str(obj["goal"]))]
		if obj.has("by"):
			# A hatch, a ferry or a lift is told by name; a person who takes
			# you somewhere is simply marked.
			var who_takes: bool = actors[int(obj["ent"])]["e"]["kind"] == "npc"
			if str(obj["by"]) != "":
				must.append("by the " + str(obj["by"]))
			elif who_takes:
				must.append("I have marked who can take you there.")
				forms["someone who takes you"] = int(forms.get("someone who takes you", 0)) + 1
			else:
				flaw("a passage with no name (%s on %s)" % [str(actors[int(obj["ent"])]["e"].get("id", "")), map_id])
		for part in must:
			if not wt.contains(part):
				flaw("Quill's directions leave out '%s' (%s): %s" % [part, where, wt])
		if not wt.ends_with(".") or wt.contains("  ") or wt.contains("%") or wt.contains(" the The ") or wt.contains(" the the "):
			flaw("Quill's directions read badly (%s): %s" % [where, wt])
		if guess1 != wt.begins_with("I am not sure"):
			flaw("Quill hedges exactly when the arrow guesses (%s): %s" % [where, wt])
		# The same passage with its name taken away still gets a sentence.
		if obj.has("by") and str(obj["by"]) != "" and not unnamed.has(map_id + ":" + str(obj["ent"])):
			unnamed[map_id + ":" + str(obj["ent"])] = true
			var e: Dictionary = actors[int(obj["ent"])]["e"]
			var way := str(e["way"])
			e.erase("way")
			var bare := _where_text()
			e["way"] = way
			var tail := "I have marked who can take you there." if e["kind"] == "npc" else "I have marked the way out of here."
			forms["a passage without its name"] = int(forms.get("a passage without its name", 0)) + 1
			if not bare.ends_with(tail) or not bare.contains(_in_prose(str(obj["goal"]))):
				flaw("an unnamed passage is still told (%s): %s" % [where, bare])
	# Now the same moment as an older save.
	S["m"] = old_m.duplicate()
	if not same_table(old_m, now):
		aged_apart += 1
	for id in ADDED:
		if now.has(id):
			aged_added += 1
			break
	_settle_missions()
	var diffs := []
	for id in mdata:
		var a := int(now.get(id, -1))
		var b := state(id)
		# A mission this version no longer hands out too late was, by the older
		# one, and is set aside.
		if a != b and not (mdata[id].has("until") and ((a == -1 and b == 2) or (a == 2 and b == -1))):
			diffs.append("%s is %d here and %d from the older save" % [id, a, b])
	if not diffs.is_empty():
		flaw("an older save taken at this moment (%s) settles differently: %s" % [where, "; ".join(PackedStringArray(diffs))])
	var o2 := _objective_target()
	if _serving() != serve1 or int(o2.get("ent", -1)) != ent1 or guessing != guess1:
		flaw("an older save taken at this moment (%s) sends the arrow elsewhere: %s, thing %d, not %s, thing %d" % [where, _serving(), int(o2.get("ent", -1)), serve1, ent1])
	S["m"] = now
	if had_pin:
		S["pin"] = pin_was
	else:
		S.erase("pin")
	_objective_target()

func _t() -> void:
	await get_tree().process_frame
	c_fields()
	c_fit()
	c_order()
	c_completion()
	c_set_aside()
	c_leaving()
	c_codex()
	c_idle()
	c_guess()
	c_urgent()
	await c_urgent_tick()
	c_older_save()
	c_resume("kiln", "k_go", "k_m_cairn", "k_m_keeper")
	c_resume("halcyon", "h_go", "h_m_song", "h_m_matron")
	aging = true
	mode = "arrow"
	play("arrow follower", BIG + SMALL, LAST)
	mode = "thorough"
	play("thorough player", BIG + SMALL, LAST)
	mode = "free"
	var seeds := int(OS.get_environment("ENVOY_MISSION_SEEDS")) if OS.get_environment("ENVOY_MISSION_SEEDS") != "" else 2
	var first := int(OS.get_environment("ENVOY_MISSION_FIRST")) if OS.get_environment("ENVOY_MISSION_FIRST") != "" else 1
	for n in range(first, first + seeds):
		play("free player %d" % n, shuffled(1999 + n), LAST if n % 2 else LAST_B)
	aging = false
	ok(aged >= 1000 and flaws == 0, "an older save taken at any of %d moments of %d whole games settles to the same missions and the same arrow (%d differences)" % [aged, seeds + 2, flaws])
	ok(aged_apart >= aged / 2 and aged_added >= aged / 4, "and that was no empty comparison: at %d of those moments the older save differed before it was settled, at %d it lacked a mission added since" % [aged_apart, aged_added])
	print("older saves compared: %d moments, %d differing before being settled, %d lacking an added mission" % [aged, aged_apart, aged_added])
	for form in ["here", "by a named passage", "next door", "by way of", "someone who takes you", "a passage without its name"]:
		ok(int(forms.get(form, 0)) > 0, "Quill's directions were heard in the shape '%s' (%d times)" % [form, int(forms.get(form, 0))])
	print("directions heard: ", forms)
	for m in odd:
		print("%4d x %s" % [odd[m], m])
	print("Missions: %d checks" % checks)
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
