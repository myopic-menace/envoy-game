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
