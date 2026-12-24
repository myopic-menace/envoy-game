extends SceneTree
# Quill's other log: every page can be reached, fits, and is worked out from what is in a save.
# godot --headless --path game-SPOILERS --script res://tests/test_log.gd
const Game = preload("res://main.gd")
const Log = preload("res://story_log.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL: " + label)

# The flags that make a condition true, set on a save.
func _grant(s: Dictionary, cond: String) -> void:
	for part in cond.split("&", false):
		var t := part.split("|")[0].strip_edges()
		if t.begins_with("!"):
			s.erase(t.substr(1).split("==")[0])
		elif "==" in t:
			s[t.split("==")[0]] = t.split("==")[1]
		else:
			s[t] = true

func run() -> void:
	var g := Game.new()
	root.add_child(g)
	g.set_process(false)
	g.sim_mode = false
	g._new_state()
	g.tab_i = Game.TABS.find(Log.TAB)
	check(g.tab_i >= 0, "The Codex has a tab for it")
	check(g._codex_list().is_empty(), "Nothing's in it before the ship")
	check(Log.fresh(g.S, g._cond).is_empty(), "Nothing's pointed out before the ship")

	# Everything that a choice in the story can set.
	var can := { }
	for id in g.nodes:
		var n: Dictionary = g.nodes[id]
		var sets: Array = n.get("set", []).duplicate()
		for ch in n.get("ch", []):
			sets.append_array(ch.get("set", []))
		for e in sets:
			can[str(e)] = true
			can[str(e).split("=")[0]] = true
	var ids := { }
	var fits := func (page: Dictionary) -> void:
		var tz := 9
		check(g.font.get_string_size(page["title"], HORIZONTAL_ALIGNMENT_LEFT, -1, tz).x <= 207.0, "Title fits the list: " + page["title"])
		check(g.font.get_string_size(page["title"], HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x <= 322.0, "Title fits the page: " + page["title"])
		check(str(page["text"]).length() > 40, "Has something to say: " + page["id"])
	for e in Log.ENTRIES:
		check(not ids.has(e[0]), "One of each id: " + e[0])
		ids[e[0]] = true
		for i in e[4].size():
			g._new_state()
			g.S["launched"] = true
			var v: Array = e[4][i]
			for t in (str(v[0]) + "&" + str(e[2])).split("&", false):
				t = t.strip_edges().trim_prefix("!").split("|")[0].strip_edges()
				if t == "" or t.ends_with("_done") or t == "launched" or t in ["msg_pref", "k_order"]:
					continue
				check(can.has(t.replace("==", "=")), "The story can set it: " + t)
			_grant(g.S, e[2])
			_grant(g.S, v[0])
			var got := ""
			for p in Log.pages(g._cond):
				if p["id"] == "ql_" + e[0]:
					got = p["text"]
					fits.call(p)
			check(got == v[1], "Page %s, wording %d can be read" % [e[0], i])
	for h in Log.HABITS:
		for f in Log.HABITS[h]:
			for t in str(f).split("&"):
				check(can.has(t.strip_edges().trim_prefix("!").replace("==", "=")), "The story can set it: " + t)

	# A whole journey, by each sort of ambassador, and the page that sums them up.
	for h in Log.HABITS:
		g._new_state()
		g.S["launched"] = true
		for e in Log.ENTRIES:
			_grant(g.S, e[2])
		for e in Log.ENTRIES:
			_grant(g.S, e[4][0][0])
		for k in Log.HABITS:
			for f in Log.HABITS[k]:
				if k != h:
					g.S.erase(str(f).split("&")[0].strip_edges().split("==")[0])
		for f in Log.HABITS[h]:
			_grant(g.S, f)
		check(Log.habit(g._cond) == h, "Reads as one who " + h)
		var last: Dictionary = Log.pages(g._cond)[-1]
		check(last["id"].begins_with("ql_sum"), "Summed up at the end: " + h)
	# Pointed out once each, and kept in the save.
	var first := Log.fresh(g.S, g._cond)
	check(first.size() == Log.pages(g._cond).size(), "All of it is new the first time")
	g.S = JSON.parse_string(JSON.stringify(g.S))
	check(Log.fresh(g.S, g._cond).is_empty(), "None of it is new the second time")
	g.S["nw"] = { }
	g.S["qlog"] = []
	g._quills_log()
	check(g._has_new(Log.TAB) and g._flag("ql_some"), "Marked as new in the Codex")
	for i in g._codex_list().size():
		g.j_sel = i
		g._nw(g._codex_list()[i]["id"])
	print("QUILL'S LOG: %d checks, failures=%d" % [checks, failures])
	await preload("res://tests/audio_cleanup.gd").finish(g)
	quit(1 if failures else 0)
