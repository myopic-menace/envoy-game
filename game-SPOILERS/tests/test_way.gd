extends "res://main.gd"

# Things that happen on the way: each can turn up, every answer in each runs on to where the
# ship was going, and what comes back remembers what was said.

var checks := 0
var fails := 0

func ok(c: bool, m: String) -> void:
	checks += 1
	if not c:
		fails += 1
		print("FAIL " + m)

func _ready() -> void:
	super._ready()
	sim_mode = true
	await _t()
	print("Way: %d checks" % checks)
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit(1 if fails else 0)

# Every road through the talk from a line, by every answer. Gives back where they come out.
func _roads(id: String, state: Dictionary, out: Array, lines: Array, depth := 0) -> void:
	if depth > 40:
		ok(false, "goes round and round at " + id)
		return
	S = state
	if not nodes.has(id):
		ok(false, "no such line: " + id)
		return
	var n: Dictionary = nodes[id]
	if not id.begins_with("wy_"):
		out.append(id)
		return
	for e in n.get("set", []):
		if e != "tally:way":
			_apply([e])
	if n.has("branch"):
		for b in n["branch"]:
			if _cond(b[0]):
				if b[1] == "":
					ok(false, "comes to nothing at " + id)
				else:
					_roads(b[1], S, out, lines, depth + 1)
				return
		ok(false, "nowhere to go from " + id)
		return
	lines.append(id)
	if n.has("ch"):
		var here := S
		for c in n["ch"]:
			var s2 := here.duplicate(true)
			S = s2
			if not _cond(str(c.get("if", ""))):
				continue
			_apply(c.get("set", []))
			_roads(c["to"], s2, out, lines, depth + 1)
	else:
		_roads(n["to"], S, out, lines, depth + 1)

func _t() -> void:
	await get_tree().process_frame
	var Way := Story.Way
	var said := {}
	# each of them, from the course being set
	for id in Way.FIRST + Way.NEXT.keys():
		var before: Array = [""]
		if Way.NEXT.has(id):
			before = []
			var was: String = Way.NEXT[id][0]
			for l in nodes:
				if l.begins_with("wy_%s_" % was):
					for c in nodes[l].get("ch", []):
						for e in c.get("set", []):
							if e.begins_with("wq_%s=" % was):
								before.append(e)
					for e in nodes[l].get("set", []):
						if str(e).begins_with("wq_%s=" % was):
							before.append(e)
			if id == "nan2": # it's where the story went that matters, not who was in it
				before.append_array(["wq_nan2=sea", "wq_nan2=ladder", "wq_nan2=toast"])
			ok(before.size() >= 2, "%s has something to remember" % id)
		for b in before:
			_new_state()
			S["has_quill"] = true
			if b != "":
				_apply([b])
				if Way.NEXT[id][1] != "" and not _cond(Way.NEXT[id][1]):
					continue
			S["wy_now"] = id
			var out := []
			var lines := []
			_roads("wy_go_tycho", S, out, lines)
			ok(not out.is_empty() and out.all(func(x): return x == "ty_go2"), "%s %s goes on to where it was going: %s" % [id, b, out])
			ok(lines.size() >= 1, "%s %s says something" % [id, b])
			for l in lines:
				said[l] = true
	for l in nodes:
		if l.begins_with("wy_") and nodes[l].has("t"):
			ok(said.has(l), "never said: " + l)
			ok(Story.WHO.has(nodes[l]["who"]), "nobody says " + l)
	# every way there and back
	for w in Way.GO:
		for on in [w]:
			ok(nodes[Way.GO[w][0]]["ch"].any(func(c): return c["to"] == "wy_go_" + on), "%s goes by the way" % w)
	for w in Story.Again.WORLDS + Story.Round.WORLDS + Story.After.WORLDS:
		if not w in Way.QUIET:
			ok(nodes["rv_go_" + w]["ch"].any(func(c): return c["to"] == "wy_go_r_" + w), "going back to %s goes by the way" % w)
			_new_state()
			var out := []
			_roads("wy_go_r_" + w, S, out, [])
			ok(out == ["rv_arr_" + w], "nothing happens, and they get to %s" % w)
	# a whole journey, many times over
	var seen := {}
	var order := {}
	var most := 0
	for j in 200:
		_new_state()
		if j % 2:
			S["rv_r_cats"] = true
		S["wq_bottle"] = "find"
		S["wq_toll"] = "two"
		var had := []
		for trip in 26:
			S["worlds"] = mini(5, trip / 3)
			Way.pick(S, _cond)
			var now: String = S["wy_now"]
			if now == "":
				continue
			ok(not had.has(now), "%s only happens once" % now)
			if Way.NEXT.has(now):
				var first: int = had.find(Way.NEXT[now][0])
				ok(first >= 0 and S["wa_" + now] - S["wa_" + Way.NEXT[now][0]] >= Way.GAP, "%s comes after what it follows" % now)
			ok(now != "corner" or S.has("rv_r_cats"), "no cats before the cats")
			had.append(now)
			seen[now] = true
		most = maxi(most, had.size())
		order[str(had.slice(0, 4))] = true
		ok(had.size() >= 9, "enough happens (%d)" % had.size())
	ok(seen.size() == Way.FIRST.size() + Way.NEXT.size(), "all of them turn up: %d" % seen.size())
	ok(order.size() > 120, "no two journeys are alike (%d of 200)" % order.size())
	ok(most <= 24, "and there's still some peace and quiet (%d)" % most)
	# somebody in the middle of a journey meets something on the very next trip
	_new_state()
	S["worlds"] = 2
	Way.pick(S, _cond)
	ok(S["wy_now"] != "", "it starts straight away for somebody part of the way through")
	# and saves carry all of it
	var txt := JSON.stringify(S)
	S = JSON.parse_string(txt)
	Way.pick(S, _cond, 0.0)
	ok(S["wy_now"] != "", "it goes on after a save")
