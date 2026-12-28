extends "res://main.gd"
# Coming home: one suggestion after every place, with a way to say no; a card for every
# record. And the small things about the big places that notice you (prod.gd): each can be
# walked up to, says something new three times over, and does what it says it does.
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

func fresh(loc: String) -> void:
	_new_state()
	S["name"] = "Ev"
	S["launched"] = true
	S["has_quill"] = true
	S["loc"] = loc
	ingame = true
	st = St.PLAY

func _t() -> void:
	await frames(4)
	# --- coming home ---
	var places := ["sedge", "oum", "kiln", "halcyon", "gala", "verdance", "tycho", "quiet", "brink", "ember", "concord", "exchange", "mags", "went", "reach", "weekend", "clinker", "harbour"]
	for w in places:
		for know in [true, false]:
			fresh("space")
			S["hm"] = w
			if Story.Home.DARE.has(w) and know:
				var d: Array = Story.Home.DARE[w]
				S["pl_" + d[0]] = true
				if d[1] != "":
					S[d[1]] = true
			start_dialog("hm_home")
			var id := dnode_id
			ok(st == St.DIALOG and id == ("hm_d_" + w if Story.Home.DARE.has(w) and know else "hm_n_0"), "%s: %s" % [w, id])
			var ways: Array = dnode["ch"].filter(func(c): return _cond(c.get("if", "")))
			ok(ways[-1]["to"] == "hm_quiet" and ways[-2]["to"] == "hm_snack", w + ": quiet, or something to eat")
			if id.begins_with("hm_d_"):
				S["rec_" + Story.Home.DARE[w][0]] = true
				start_dialog("hm_home")
				ok(dnode_id.begins_with("hm_n_"), w + ": not asked again for a record that's yours")
	fresh("space")
	for turn in [["hm_n", Story.Home.HOME.size()], ["hm_snack", Story.Home.SNACK.size()], ["hm_quiet", Story.Home.QUIET.size()]]:
		var seen := { }
		for i in turn[1]:
			start_dialog(turn[0])
			seen[dnode_id] = true
		ok(seen.size() == turn[1], "%s: %d different" % [turn[0], seen.size()])
		start_dialog(turn[0])
		ok(dnode_id == turn[0] + "_0", turn[0] + ": and round again")
	# --- it's said once, when the pictures are over, and never on top of the credits ---
	for w in ["tycho", "earth"]:
		fresh("space")
		S["rolled"] = true
		_set_map("ship", 12, 12.2, "u")
		end_world = w
		st = St.SUMMARY
		st_t = -10000.0
		Input.action_press("ok")
		await frames(2)
		Input.action_release("ok")
		await frames(60)
		ok((st == St.DIALOG and dnode_id.begins_with("hm_")) == (w == "tycho"), w + ": home")
		if st == St.DIALOG:
			_end_dialog()
	# --- the cards ---
	fresh("space")
	_set_map("wobs", 12, 13, "u")
	ok(not _vis(actors.filter(func(a): return a["e"].get("id", "") == "hm_cards")[0]["e"]), "no string before there's a card")
	for k in Story.Den.GAMES:
		Story.Den.keep(S, k, Story.Den.GAMES[k][2])
		Story.Den.after(S, k, Story.Den.GAMES[k][2])
		start_dialog("hm_cards")
		ok(dnode_id == "hm_c_" + k, k + ": a card")
	S.erase("rec_last")
	Story.Den.remember(S)
	ok(S.has("rec_last"), "an older save has its cards")
	_end_dialog()
	await frames(3)
	# --- things that notice you ---
	for m in prod.SPOTS:
		var what: String = prod.SPOTS[m][0]
		fresh("space")
		var door: Array = Story.Leaving.AT.values().filter(func(a): return a[0] == m)
		var from: Array = door[0] if not door.is_empty() else ({ "wild": ["wild", 5.0, 23.0, "d"], "tessera": ["tessera", 32.0, 31.6, "d"] }[m])
		_set_map(m, from[1], from[2], "d")
		st = St.PLAY
		var can := reach()
		var mine: Array = actors.filter(func(a): return str(a["e"].get("node", "")) == "pr_" + what)
		ok(mine.size() > 0, m + ": it's there")
		for a in mine:
			var z: Rect2 = _zone(a).grow(14)
			ok(can.keys().any(func(q): return z.has_point(Vector2(q) * 8.0)), "%s: %s can be walked up to" % [m, a["e"]["id"]])
			for b in actors:
				if b != a and str(b["e"].get("node", "")) != "pr_" + what and b["e"]["kind"] != "prop":
					ok(not _zone(a).intersects(_zone(b)), "%s: in the way of %s" % [m, b["e"]["id"]])
		var said := { }
		for i in 4:
			_talk_to(mine[0])
			said[dnode_id] = true
			await frames(3)
			_end_dialog()
			for j in 40:
				prod.tick(0.05)
		ok(said.size() == 4, "%s: four things to say (%d)" % [m, said.size()])
	# gulls come up behind, and stop when they're looked at
	_set_map("halcyon", 41.5, 34.2, "r")
	st = St.PLAY
	var was: Array = prod.gx.duplicate()
	for i in 20:
		prod.tick(0.05)
	ok(prod.gx != was, "the gulls come when your back's turned")
	facing = "l"
	was = prod.gx.duplicate()
	for i in 20:
		prod.tick(0.05)
	ok(prod.gx == was, "and have never moved in their lives")
	# toadstools go out for somebody walking, and come on for somebody who waits
	_set_map("wild", 11, 22.6, "d")
	st = St.PLAY
	walk_t = 0.2
	for i in 20:
		prod.tick(0.05)
	ok(prod.glow.max() == 0.0, "out, for somebody walking")
	walk_t = 0.0
	for i in 90:
		prod.tick(0.05)
	ok(prod.glow.min() == 1.0, "on, for somebody who waits")
	# the lamps do your walk back to you
	_set_map("lume", 38.3, 37.3, "d")
	st = St.PLAY
	for i in [0, 1, 2, 1]:
		ppos.x = prod._lamp(i).x
		prod.tick(0.05)
	prod.poke("lamps")
	ok(prod.show.map(func(q): return q[1]) == [0, 1, 2, 1], "the same way, hop and all")
	# the queue goes round, and nobody's lost
	_set_map("fair", 46.8, 49.6, "l")
	st = St.PLAY
	prod.poke("queue")
	for i in 80:
		prod.tick(0.05)
	ok(prod.order == [1, 2, 0], "the front goes to the back")
	for a in actors:
		if str(a["e"].get("id", "")).begins_with("pr_q_"):
			ok(prod.LINE.any(func(p): return (p * TS).distance_to(a["pos"]) < 1.0), "in line")
	# nobody in it ever walks into the player, wherever they stand
	for x in range(1030, 1120, 6):
		for y in range(1180, 1230, 6):
			_set_map("fair", x / TS, y / TS, "l")
			if _blocked(ppos):
				continue
			st = St.PLAY
			for turn2 in 3:
				prod.poke("queue")
				for i in 45:
					prod.tick(0.05)
					if _blocked(ppos):
						ok(false, "stepped on, at %d, %d" % [x, y])
						break
	# and once the player's gone, it sorts itself out
	ppos = Vector2(900, 1300)
	for i in 160:
		prod.tick(0.05)
	for a in actors:
		if str(a["e"].get("id", "")).begins_with("pr_q_"):
			ok(prod.LINE.any(func(p): return (p * TS).distance_to(a["pos"]) < 1.0), "in line again")
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit(1 if fails else 0)
