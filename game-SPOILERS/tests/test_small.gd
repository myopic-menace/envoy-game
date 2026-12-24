extends "res://main.gd"
# The small games can all be won by somebody with slow hands, every step of them says
# something, walking away in the middle is safe, and there are five separate saves.

const Player = preload("res://tests/small_player.gd")
var fails := 0

func ok(b: bool, what: String) -> void:
	print("ok   " if b else "FAIL ", what)
	if not b:
		fails += 1

func _ready() -> void:
	super._ready()
	set_process(false)
	_t.call_deferred()

func let_go() -> void:
	for a in ["left", "right", "up", "down", "ok", "back", "journal"]:
		Input.action_release(a)

# Plays one through. Hands that take a fifth of a second to do as they're told.
func play(k: String, relaxed := false) -> Dictionary:
	_new_state()
	S["has_quill"] = true
	cfg["diff"] = 1 if relaxed else 0
	var m = mini
	m.start(k, self)
	m.phase = "play"
	var p := Player.new()
	p.lag = 0.2
	p.shake = 0.05
	var line := []
	var rest := 0
	var said := {}
	var t := 0
	while not m.done and t < 60 * 200:
		t += 1
		line.append(p.want(m))
		var w: Array = line.pop_front() if line.size() > 12 else [Vector2.ZERO, false, false, ""]
		let_go()
		for a in [["left", -w[0].x], ["right", w[0].x], ["up", -w[0].y], ["down", w[0].y]]:
			if a[1] > 0.05:
				Input.action_press(a[0], a[1])
		if w[1]:
			Input.action_press("ok")
		rest = maxi(0, rest - 1)
		if w[3] != "" and rest == 0:
			Input.action_press(w[3])
			rest = 21
		m.update(1.0 / 60.0)
		if m.said != "":
			said[m.said_by] = true
		await get_tree().process_frame
	let_go()
	print("     %s: %d in %d s. %s" % [k, m.result, t / 60, m.summary])
	return { "done": m.done, "result": m.result, "said": said.keys(), "points": m.points }

# Kiran's runs, Noor's walls, the ice you've been through before, and what the floor says.
func twice() -> void:
	var Again = mini.Again
	for to in Again.RUNS:
		for relaxed in [false, true]:
			mini_next = to
			var r := await play("pilot", relaxed)
			ok(r["done"] and not mini.run.is_empty() and mini._pst().size() == 2, "the run to %s can be flown" % to)
	mini_next = ""
	mini_next = "wn_done"
	var plates := await play("walk")
	ok(plates["done"] and mini.fix.JOBS["plate"].has(mini.fix.job), "plating somebody else's ship is a job of its own")
	mini_next = ""
	# a current carries you, all the way along, and lets you go at the end
	for way in [Again.WAY_PILOT, Again.RUNS["kc_1b"]["legs"][1]["way"]]:
		ok(Again.current(way, way[0] + Vector2(4, 0)).length() > 0.5 and Again.current(way, Vector2(320, 210)) == Vector2.ZERO, "a current is where it's drawn, and nowhere else")
	for f in [[Again.WAY_PILOT, mini.P_STAGES[2], 118.0, 370.0], [Again.WAY_LAND, mini.L_STAGES[2], 50.0, 370.0], [Again.RUNS["kc_1b"]["legs"][1]["way"], Again.RUNS["kc_1b"]["legs"][1], 50.0, 270.0], [Again.RUNS["kc_3b"]["legs"][1]["way"], Again.RUNS["kc_3b"]["legs"][1], 130.0, 370.0]]:
		var clear := true
		var sides: Vector2 = f[1].get("sides", Vector2(120, 520))
		for q in f[1]["rocks"]:
			for u in 60:
				var p: Vector2 = Again.along(f[0], Again.shape(f[0]) * u / 59.0)
				var still: bool = q[3] == 0 and q[4] == 0
				var x := clampf(p.x, sides.x if not still else q[0], sides.y if not still else q[0])
				var y := clampf(p.y, f[2] if not still else q[1], f[3] if not still else q[1])
				if p.distance_to(Vector2(x, y)) < q[2] + 12.0:
					clear = false
		ok(clear, "no rock can get into the current")
	# the cello goes off if you lean on the brake, and not if you dab it
	mini_next = "kc_2b"
	mini.start("pilot", self)
	mini.phase = "play"
	mini.vel = Vector2(80, 0)
	mini.rocks = []
	for i in 120: # a dab, and then a rest
		mini.vel = Vector2(80, 0)
		if i % 40 < 12:
			Input.action_press("ok")
		else:
			Input.action_release("ok")
		mini._cello(1.0 / 60.0)
	ok(mini.twangs == 0, "dabs don't set the cello off")
	Input.action_press("ok")
	for i in 60:
		mini.vel = Vector2(80, 0)
		mini._cello(1.0 / 60.0)
	Input.action_release("ok")
	ok(mini.twangs == 1 and mini.penalty == 2.0, "a long brake sets it off, once")
	mini_next = ""
	for i in 3: # nothing's still being pressed
		await get_tree().process_frame
	# the ice, the second time: two legs of it, judged as if there'd been three, and no record
	_new_state()
	S["loc"] = "reach"
	mini.start("shoals", self)
	ok(mini.first == 0 and "Three legs" in mini._intro_text(), "the first time through the ice is all three legs")
	S["pl_shoals"] = true
	for loc in ["reach", "r_mags", "mags"]:
		S["loc"] = loc
		mini.start("shoals", self)
		ok(mini.first == 1 and mini.stage == 1 and "Two legs" in mini._intro_text() and not "Three legs" in mini._intro_text(), "after that it's two, and the card says so (%s)" % loc)
	mini_next = "den"
	mini.start("shoals", self)
	ok(mini.first == 0, "the games table has the whole of it")
	mini_next = ""
	# every line there is to read can be read, and got wrong, and still got right
	for k in [["translate", ""], ["song1", ""], ["song2", ""], ["lumen", ""], ["vault", ""], ["translate", "ns_1b"], ["song2", "ns_2b"], ["vault", "ns_3b"]]:
		for wrong in [false, true]:
			mini_next = k[1]
			mini.start(k[0], self)
			mini.phase = "play"
			var hands := Player.new()
			var how := {}
			var t := 0
			while not mini.done and t < 2000:
				t += 1
				how[mini.q_how] = true
				virt.append(hands.read(mini, wrong and mini.q_tries == 0 and mini.q_state == ""))
				mini.update(1.0 / 60.0)
				virt.clear()
			var all: int = mini.tp.size()
			ok(mini.done and (mini.result == all or wrong), "%s %s: every line, %d of %d first go" % [k[0], "got wrong as well" if wrong else "read", mini.result, all])
			ok(k == ["translate", ""] or how.size() >= 2, "%s isn't the same thing three times (%s)" % [k[0], how.keys()])
	for set_ in [mini.S1_PUZZLES, mini.S2_PUZZLES, mini.L_PUZZLES, mini.V_PUZZLES, Again.PRIMER, Again.VERSE, Again.RUBBING]:
		for pz in set_:
			var seen := {}
			for ex in pz["ex"]:
				for m in ex[0]:
					seen[m] = true
			var asks: Array = pz["q"].filter(func(m): return m != 0) if pz.has("q") else []
			if pz.has("opts") and pz["opts"][0] is int:
				asks.append(pz["opts"][pz["a"]])
			ok(asks.all(func(m): return seen.has(m)), "nothing is asked for that hasn't been shown (%s)" % str(pz.get("means", pz.get("ask", pz["why"]))))
			if pz.get("how", "") == "say":
				ok(pz["q"].all(func(m): return pz["tray"].has(m)), "and it's all on the tray")
	mini_next = ""
	# whatever you say in a debate, somebody on the floor says what it did
	for k in ["debate", "gdebate", "fdebate"]:
		mini.start(k, self)
		for n in mini.dr.size():
			var lines := {}
			for o in mini.dr[n][1]:
				lines[Again.room_line(k, mini.dr, n, o)] = true
			ok(lines.size() == 4 and not lines.has(""), "%s, round %d: a line for each answer" % [k, n + 1])
		S["creed"] = "bridge"
		mini.phase = "play"
		while not mini.done:
			if mini.d_reply == "":
				for i in 4:
					if int(mini.d_opts[mini.d_round][i][1]) == 2:
						mini.d_sel = i
			else:
				var p: Array = mini.room[mini.room_who]
				ok(p[2] > 320.0, "whoever says it is on the side that they say they are")
			virt.append("ok")
			mini.update(1.0 / 60.0)
		ok(("falls on" in mini.summary) == (k != "debate"), "what you once said comes back to you (%s)" % k)

func _t() -> void:
	var need := { "pilot": 1, "land": 1, "shoals": 30, "skiff": 25, "walk": 1, "dive": 1, "cook": 3, "pack": 8, "catch": 60, "hats": 5, "floor": 6, "cues": 18, "board": 70, "drift": 2, "slip": 7 }
	for k in need:
		for relaxed in [false, true]:
			var r := await play(k, relaxed)
			ok(r["done"] and int(r["result"]) >= int(need[k]), "%s can be done well%s" % [k, ", relaxed" if relaxed else ""])
			ok(not r["said"].is_empty(), "somebody has something to say about %s" % k)
	# losing the race is possible, and it isn't the end of anything
	cfg["diff"] = 0
	mini.start("skiff", self)
	mini.phase = "play"
	mini.race.ready = 0.01
	var t := 0
	while not mini.done and t < 60 * 200:
		t += 1
		mini.update(1.0 / 60.0)
	ok(mini.done and mini.result < 25 and mini.result > 0, "standing on the sled isn't enough to win (%d)" % mini.result)
	# whoever plays Tumble by the trick can win it, and the count always adds up
	for k in ["tumble", "tumblep"]:
		mini.start(k, self)
		mini.phase = "play"
		t = 0
		while not mini.done and t < 4000:
			t += 1
			if mini.n_turn == 0 and mini.n_left > 0:
				mini.n_take = maxi(1, mini.n_left % 4)
				virt.append("ok")
			mini.update(1.0 / 60.0)
			if mini.n_left + mini.n_piles[0] + mini.n_piles[1] != 21:
				ok(false, "a stone has gone missing")
				break
		ok(mini.done and mini.result == 1, "%s can be won" % k)
	# the room in a debate goes to whoever is winning it
	for k in ["debate", "gdebate", "fdebate"]:
		mini.start(k, self)
		mini.phase = "play"
		ok(mini._room_count() == 6 and mini.room.size() == 12, "%s starts even" % k)
		while not mini.done:
			if mini.d_reply == "":
				var o: Array = mini.d_opts[mini.d_round]
				for i in o.size():
					if int(o[i][1]) == 2:
						mini.d_sel = i
			virt.append("ok")
			mini.update(1.0 / 60.0)
		ok(mini._room_count() >= 10, "%s: they come over (%d)" % [k, mini._room_count()])
	await twice()
	# five saves, each its own
	for i in SLOTS:
		_delete_slot(i)
	ok(SLOTS == 5, "five saves")
	for i in SLOTS:
		_open_saves("new")
		ok(saves_i == i, "a new game is offered the first empty save (%d)" % (saves_i + 1))
		_set_slot(i)
		_new_state()
		pname = "Test%d" % i
		_set_map("ship", 12.0, 9.0, "d")
		st = St.PLAY
		ok(_save(), "save %d can be written" % (i + 1))
	_refresh_saves()
	for i in SLOTS:
		ok(str(saves_info[i]["name"]) == "Test%d" % i, "save %d is its own" % (i + 1))
	ok(_delete_slot(3) and saves_info[2]["ok"] and saves_info[4]["ok"], "deleting one leaves the others")
	for i in SLOTS:
		_delete_slot(i)
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
