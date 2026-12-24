extends "res://main.gd"
# The walk back to the ship after a big world is decided: for every way each of them can go,
# whoever is there can be walked up to and has something to say, and the ship ends it.
const Leaving = preload("res://story_leaving.gd")
const HOW := {
	"sedge": [{ "sedge": "dry" }, { "sedge": "flood" }, { "sedge": "machine", "reg": "left", "gift": 2 }, { "sedge": "shared", "sedge_joint": true }, { "sedge": "shared" }, { "sedge": "meridian", "maren": "home" }],
	"oum": [{ "oum": "hood", "u_mim": "self" }, { "oum": "own", "u_mim": "carried" }, { "oum": "dark" }, { "oum": "gift", "u_told_cores": true }, { "oum": "gift" }, { "oum": "hood_half" }, { "oum": "wrong", "u_wrong": "salt" }, { "oum": "kesh" }],
	"kiln": [{ "kiln": "names" }, { "kiln": "reading" }, { "kiln": "alone" }, { "kiln": "year" }, { "kiln": "assembly" }, { "kiln": "exodus" }, { "kiln": "sealed", "k_hal_read": true }],
	"halcyon": [{ "halcyon": "duet" }, { "halcyon": "bridge" }, { "halcyon": "silence", "h_silence": "asked" }, { "halcyon": "silence", "h_silence": "baffles" }],
	"gala": [{ "gala": "rules" }, { "gala": "own" }, { "gala": "champion" }, { "gala": "lease" }, { "gala": "lost" }],
	"verdance": [{ "verdance": "recognised" }, { "verdance": "recognised", "vd_shaky": true }, { "verdance": "stay" }, { "verdance": "cleared" }],
}
var fails := 0
func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("FAIL " + what)
func _ready() -> void:
	super()
	_t.call_deferred()
func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame

# Every spot that can be walked to from here, four steps to a tile.
func reach() -> Dictionary:
	var seen := { Vector2i(ppos / 8.0): true }
	var todo := [Vector2i(ppos / 8.0)]
	while not todo.is_empty():
		var p: Vector2i = todo.pop_back()
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var q: Vector2i = p + d
			if not seen.has(q) and not _blocked(Vector2(q) * 8.0):
				seen[q] = true
				todo.append(q)
	return seen

func _t() -> void:
	await frames(4)
	var said := { }
	for w in HOW:
		for how in HOW[w]:
			for met in [true, false]:
				pname = "Ev"
				_new_state()
				S["launched"] = true
				S["has_quill"] = true
				S["loc"] = w
				S.merge(how, true)
				if met:
					for p in Leaving.WHO[w]:
						if p[6] != "":
							S[p[6]] = true
				st = St.PLAY
				var name := "%s %s" % [w, str(how)]
				_do("end:" + w)
				ok(S.get("lv", "") == w and not S.has(w + "_done"), name + ": the walk begins, and nothing's over yet")
				while st == St.WARP:
					await frames(1)
				ok(st == St.DIALOG and str(dnode_id).begins_with("lv_start_"), name + ": Quill says where the ship is")
				_end_dialog()
				ok(map_id == Leaving.AT[w][0] and not _blocked(ppos), name + ": you're put down somewhere to stand")
				var can := reach()
				var there := 0
				for i in actors.size():
					var e: Dictionary = actors[i]["e"]
					if e["kind"] == "npc" and _vis(e):
						there += 1
						ok(str(e["id"]).begins_with("lv_"), name + ": only those who've come to see you off (%s)" % e["id"])
						var near_by := can.keys().any(func(p): return _rect_dist(_zone(actors[i]), Vector2(p) * 8.0 + Vector2(0, -4)) < 13.0)
						ok(near_by, "%s: %s can be walked up to" % [name, e["id"]])
						start_dialog(e["node"])
						ok(st == St.DIALOG and dnode_id != e["node"] and dpages.size() > 0, "%s: %s has something to say" % [name, e["id"]])
						said[dnode_id] = true
						_end_dialog()
					elif e["kind"] == "door" and str(e.get("to", "")) == "ship":
						ok(can.keys().any(func(p): return _zone(actors[i]).grow(10.0).has_point(Vector2(p) * 8.0)), name + ": the ship can be got to")
				ok(there == Leaving.WHO[w].size() if met else there >= 1, name + ": %d there" % there)
				var o := _objective_target()
				ok(not o.is_empty() and str(actors[o["ent"]]["e"]["to"]) == "ship", name + ": the arrow points at the ship")
				ok(Story.hint(S) == Leaving.hint(S), name + ": the hint knows")
				# Kept in the save, and picked up again.
				_save()
				S = { }
				ok(_load() and S.get("lv", "") == w and actors.any(func(a): return str(a["e"]["id"]).begins_with("lv_")), name + ": it survives a save")
				# The hatch is what ends it.
				start_dialog("lv_go")
				said[dnode_id] = true
				ok(dmode == "text" or dmode == "choice", name + ": the ship asks if you're ready")
				_goto("!end:" + w)
				ok(S.has(w + "_done") and not S.has("lv") and not S.has("lv_said") and map_id == "ship", name + ": and then it's over")
	for id in nodes:
		if str(id).begins_with("lv_") and nodes[id].has("t") and not str(id).begins_with("lv_start") and id != "lv_shut":
			ok(said.has(id), "somebody gets to hear %s" % id)
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
