extends "res://main.gd"
# Plays the whole game the way someone would who only ever does what the
# objective arrow says: go where it points, use what it marks, and in a
# conversation take the choice that leads to what the tracked mission needs.
# Every place must be finishable that way, and must leave no mission "active"
# behind it. Where the arrow has nothing to point at, or points at something
# that changes nothing, this suite fails and says where.
#
# Then it plays again as people really do: answering however they like, poking
# at whatever is in the room, wandering through doors, doing well or badly at
# the activities, and visiting the places in another order. The arrow still
# has to bring every one of those players to the end of every place.
#   ENVOY_ARROW_SEEDS=12   how many of those free players to run (default 4)
#   ENVOY_ARROW_LOG=1      print every move

const NOISE := ["pt", "sn", "ak", "vis", "lg", "here", "sl", "vc", "nw", "name", "snaps", "pin"]
# Places with the star-map line that sets the course for each.
const BIG := [["sedge", "sedge_go"], ["oum", "u_go"], ["kiln", "k_go"], ["halcyon", "h_go"], ["gala", "g_go"], ["verdance", "vd_go"]]
const SMALL := [["tycho", "ty_go"], ["quiet", "qm_go"], ["brink", "bk_go"], ["ember", "em_go"], ["concord", "cs_go"], ["exchange", "mx_go"], ["mags", "mr_go"]]
const LAST := [["earth", "ea_go"], ["tessera", "tz_go"]]

var fails := 0
var checks := 0
var verbose := OS.get_environment("ENVOY_ARROW_LOG") != ""
var guesses := 0
var skips := 0
var moves := 0
var free := false       # a free player: own choices, wandering, mixed results
var strayed := false    # the last move was a free player's own idea
var rng := RandomNumberGenerator.new()
var taken := { }        # lines a free player has already said, by conversation
var looks := 0          # arrow look-ups, and how long they took
var look_us := 0
var look_max := 0
var look_where := ""
var heading := ""       # map the arrow is sending us to, when it is not on this one
var tried := { }        # choices already taken in the conversation under way
var trail: Array[String] = []
var odd := { }
var last_line := ""

func ok(c: bool, m: String) -> void:
	checks += 1
	if not c:
		fails += 1
		print("FAIL ", m)

# Times the arrow could not serve the next step, by mission and step.
func tally(m: String) -> void:
	odd[m] = int(odd.get(m, 0)) + 1
	note(m)

func note(m: String) -> void:
	trail.append(m)
	if trail.size() > 16:
		trail.pop_front()
	if verbose:
		print("  ", m)

func _ready() -> void:
	super()
	set_process(false)
	_t.call_deferred()

func stamp() -> int:
	var d := { }
	for k in S:
		if not NOISE.has(k):
			d[k] = S[k]
	return d.hash()

# What the arrow is after at the moment (set by its last look-up).
func wants_now() -> Dictionary:
	return goal_now

# ---- one move -------------------------------------------------------------
func use(i: int) -> void:
	var a: Dictionary = actors[i]
	var e: Dictionary = a["e"]
	ppos = _actor_spot(i) + Vector2(0, 16)
	tried = { }
	if e["kind"] == "door":
		if _vis(e):
			note("door %s -> %s" % [str(e.get("id", "")), str(e["to"])])
			warp(e["to"], float(e["tx"]), float(e["ty"]), e.get("face", "d"))
		else:
			note("shut door %s on %s" % [str(e.get("id", "")), map_id])
			start_dialog(e["node"])
	elif e.get("auto", false):
		note("walk into %s on %s" % [str(e.get("id", "")), map_id])
		start_dialog(e["node"])
	else:
		note("use %s on %s (%s)" % [str(e.get("id", "")), map_id, str(e.get("node", ""))])
		_talk_to(a)

func act() -> String:
	var p := _pinned()
	var t0 := Time.get_ticks_usec()
	var o := _objective_target()
	var took := Time.get_ticks_usec() - t0
	looks += 1
	look_us += took
	if took > look_max:
		look_max = took
		look_where = "%s on %s after %s" % [p, map_id, str(goal_now.keys())]
	if took > 4000 and verbose:
		print("SLOW %.2f ms: %s on %s after %s" % [took / 1000.0, p, map_id, str(goal_now.keys())])
	if o.is_empty():
		return "the arrow has nothing to point at (mission %s needs %s)" % [p, str(wants_now().keys())]
	if guessing:
		guesses += 1
		tally("GUESS %s: nothing in reach can do %s" % [p, str(_goal_wants(p).keys())])
	if skipped > 0:
		skips += 1
		tally("PASSED OVER %s: nothing in reach can do %s" % [p, str(_goal_wants(p).keys())])
	heading = "" if o["here"] else str(o["to"])
	use(int(o["ent"]))
	return ""

# A free player pokes at something else in the room instead.
func wander() -> bool:
	var can := []
	for i in actors.size():
		var e: Dictionary = actors[i]["e"]
		if e["kind"] == "door":
			if _vis(e) or str(e.get("node", "")) != "":
				can.append(i)
		elif str(e.get("node", "")) != "" and _vis(e):
			can.append(i)
	if can.is_empty():
		return false
	heading = ""
	use(can[rng.randi_range(0, can.size() - 1)])
	return true

# Would taking this choice end the visit to this place? A free player seldom
# walks out on a place by chance; mostly it leaves when the arrow says so.
func leaves(c: Dictionary) -> bool:
	var w := _mission_world()
	return w != "" and _walk_talk(str(c.get("to", "")), { w + "_done": true })["hit"]

func brings(effects: Array, wants: Dictionary) -> bool:
	for s in effects:
		for k in _eff_keys(str(s)):
			if wants.has(k):
				return true
	return false

func pick() -> int:
	_objective_target()
	var wants := wants_now()
	var n := dchoices.size()
	var fresh := []
	var untaken := []
	for k in n:
		var to := str(dchoices[k].get("to", ""))
		if to in ["!creator", "!title"]:
			continue
		if not tried.has(_ckey(dchoices[k])):
			fresh.append(k)
		if free and not taken.has(dnode_id + "/" + _ckey(dchoices[k])) and (not leaves(dchoices[k]) or rng.randf() < 0.08):
			untaken.append(k)
	# A free player says whatever they have not said before, and only when that
	# runs out falls back on what the arrow needs.
	if not untaken.is_empty():
		return untaken[rng.randi_range(0, untaken.size() - 1)]
	if heading != "":
		for k in fresh:
			if _walk_talk(str(dchoices[k].get("to", "")), { })["warps"].has(heading):
				return k
	for k in fresh:
		var c: Dictionary = dchoices[k]
		var nd: Dictionary = nodes.get(str(c.get("to", "")), { })
		if brings(c.get("set", []), wants) or (not nd.has("branch") and brings(nd.get("set", []), wants)):
			return k
	for k in fresh:
		if _walk_talk(str(dchoices[k].get("to", "")), wants)["hit"]:
			return k
	for k in n:
		if str(dchoices[k].get("to", "")) == "":
			return k
	return fresh[-1] if not fresh.is_empty() else n - 1

func talk() -> String:
	for guard in 600:
		if st != St.DIALOG:
			return ""
		if dmode == "text":
			_dialog_ok()
			continue
		var k := pick()
		tried[_ckey(dchoices[k])] = true
		taken[dnode_id + "/" + _ckey(dchoices[k])] = true
		note("    choose \"%s\"" % str(dchoices[k]["t"]).substr(0, 48))
		dsel = k
		choice_t = 0.0
		_dialog_ok()
	return "a conversation never ended (at %s)" % dnode_id

func step() -> String:
	strayed = false
	match st:
		St.DIALOG:
			return talk()
		St.WARP:
			_u_warp(5.0)
		St.CARDS:
			card_done.call()
		St.SUMMARY:
			virt.append("ok")
			_u_summary()
		St.MINI:
			mini._skip()
			if free:
				# done badly, let go, or done very well
				mini.result = [0, mini.result, 100][rng.randi_range(0, 2)]
			note("    (activity %s: %d)" % [mini.kind, mini.result])
			S["mg_" + mini.kind] = mini.result
			nodes["_mg"] = { "who": "sys", "t": mini.summary, "to": mini_next }
			start_dialog("_mg")
		St.PLAY:
			var urgent := _quill_urgent()
			if urgent != "":
				note("Quill speaks up (%s)" % urgent)
				start_dialog(urgent)
				return ""
			moves += 1
			if free and rng.randf() < 0.3 and wander():
				strayed = true
				return ""
			return act()
		_:
			return "an unexpected screen came up (%d)" % st
	return ""

# Follow the arrow until `done` says stop. Fails if it runs dry or goes round
# in circles: many moves in a row, at the arrow's bidding, that change nothing
# but the room. A free player gets more patience, because its own answers
# come before the ones the arrow needs.
func follow(what: String, done: Callable) -> bool:
	var last := stamp()
	var idle := 0
	var patience := 40 if free else 10
	for guard in 4000:
		if st == St.PLAY and done.call():
			return true
		var was_play := st == St.PLAY
		var why := step()
		if why == "" and was_play and not strayed:
			var now := stamp()
			idle = idle + 1 if now == last else 0
			last = now
			if idle >= patience:
				why = "the arrow goes in circles (mission %s needs %s)" % [_pinned(), str(wants_now().keys())]
		if why != "":
			ok(false, "%s: %s; on %s. Last moves:\n      %s" % [what, why, map_id, "\n      ".join(PackedStringArray(trail))])
			return false
	ok(false, "%s: not finished after 4000 steps; on %s. Last moves:\n      %s" % [what, map_id, "\n      ".join(PackedStringArray(trail))])
	return false

# Take the conversation `start` to node `goal` and say yes there (the star
# map, to a course: "Set the course.").
func steer(start: String, goal: String) -> bool:
	start_dialog(start)
	for guard in 60:
		if st != St.DIALOG:
			return false
		if dmode == "text":
			_dialog_ok()
			continue
		var best := -1
		if dnode_id == goal:
			dsel = 0
			choice_t = 0.0
			_dialog_ok()
			return true
		for k in dchoices.size():
			if reaches(str(dchoices[k].get("to", "")), goal):
				best = k
				break
		if best < 0:
			return false
		dsel = best
		choice_t = 0.0
		_dialog_ok()
	return false

func reaches(from: String, goal: String) -> bool:
	var seen := { }
	var queue := [[from, 0]]
	while not queue.is_empty():
		var it: Array = queue.pop_front()
		var id := str(it[0])
		if id == goal:
			return true
		if id == "" or id.begins_with("!") or seen.has(id) or int(it[1]) > 4:
			continue
		seen[id] = true
		var nd: Dictionary = nodes.get(id, { })
		for b in nd.get("branch", []):
			queue.append([str(b[1]), int(it[1]) + 1])
		for c in nd.get("ch", []):
			queue.append([str(c.get("to", "")), int(it[1]) + 1])
		queue.append([str(nd.get("to", "")), int(it[1]) + 1])
	return false

func open_missions(world: String) -> Array:
	var out := []
	for id in S["m"]:
		if int(S["m"][id]) == 0 and str(mdata[id].get("w", "")) == world:
			out.append(id)
	return out

# Every mission can be found by the arrow in principle: something in the world
# can meet each of its steps, and something can finish it.
func data_checks() -> void:
	for id in mdata:
		var m: Dictionary = mdata[id]
		ok(m.has("w"), "mission %s has a world" % id)
		var conds: Array = m.get("steps", []).duplicate()
		if m.has("done"):
			conds.append(m["done"])
		else:
			ok(eff_where.has("md:" + id), "mission %s can be completed by something in the world" % id)
		if m.has("then"):
			ok(mdata.has(str(m["then"])) and m.has("done"), "mission %s hands on to a real mission when its own condition is met" % id)
		for c in conds:
			for part in str(c).split("&"):
				var found := false
				for alt in part.split("|"):
					var t := alt.strip_edges()
					var key := t.split(">=")[0] if ">=" in t else (t.replace("==", "=") if "==" in t else t)
					found = found or eff_where.has(key) or t.begins_with("!")
				ok(found, "mission %s: something in the world can bring about '%s'" % [id, part])

# One whole game: the opening, then each place as the star map offers it.
func play(who: String, early: Array, late: Array) -> void:
	_new_state()
	toasts.clear()
	st = St.PLAY
	taken = { }
	moves = 0
	guesses = 0
	skips = 0
	trail.clear()
	start_dialog("wake")
	if not follow(who + ", the opening", func (): return _flag("launched")):
		return
	ok(open_missions("").is_empty(), "%s: nothing from the opening is still active after launch: %s" % [who, str(open_missions(""))])
	ok(_pinned() == "" and _objective_target().is_empty(), "%s: no objective in flight" % who)
	if not free:
		ok(guesses == 0 and skips == 0, "%s, the opening: the arrow never had to guess (%d) or pass over a step (%d)" % [who, guesses, skips])
	var line := "opening %d" % moves
	# A place the star map does not offer yet goes to the back of the queue;
	# the last two (which close the year) wait until the others are done.
	var waiting := early.duplicate()
	var refused := 0
	while not waiting.is_empty() and refused < waiting.size():
		var leg: Array = waiting.pop_front()
		if visit(who, leg):
			refused = 0
			line += last_line
		else:
			waiting.append(leg)
			refused += 1
	for leg in late:
		if visit(who, leg):
			line += last_line
		else:
			ok(false, "%s: the star map did not offer %s" % [who, str(leg[0])])
	for leg in waiting:
		ok(false, "%s: the star map never offered %s" % [who, str(leg[0])])
	print("%s: %s" % [who, line])

# One place, from setting the course to being back in flight. False if the
# star map does not offer it.
func visit(who: String, leg: Array) -> bool:
	var w := str(leg[0])
	if not steer("e_starmap", str(leg[1])):
		if st == St.DIALOG:
			_end_dialog()
		return false
	moves = 0
	guesses = 0
	skips = 0
	trail.clear()
	var done := follow("%s, %s" % [who, w], func (): return _flag(w + "_done"))
	if done:
		ok(open_missions(w).is_empty(), "%s, %s: nothing is still active after leaving: %s" % [who, w, str(open_missions(w))])
		ok(_pinned() == "", "%s, %s: no objective line once back in flight (%s)" % [who, w, _pinned()])
		ok(str(S.get("loc", "")) == "space" and map_id == "ship", "%s, %s: back aboard and in flight (%s, %s)" % [who, w, str(S.get("loc", "")), map_id])
		if not free:
			ok(guesses == 0, "%s, %s: the arrow never had to guess (%d times)" % [who, w, guesses])
			ok(skips == 0, "%s, %s: the arrow never had to pass over a step (%d times)" % [who, w, skips])
	else:
		# Leave the place so the rest of the game can still be checked.
		if st == St.DIALOG:
			_end_dialog()
		st = St.PLAY
		S[w + "_done"] = true
		S["loc"] = "space"
		_close_world(w, true)
		_set_map("ship", 12, 12.2, "u")
	last_line = ", %s %d%s%s" % [w, moves, "" if done else " NOT FINISHED", (" (%d guesses, %d passed over)" % [guesses, skips]) if guesses + skips > 0 else ""]
	return true

func _t() -> void:
	await get_tree().process_frame
	data_checks()
	play("arrow follower", BIG + SMALL, LAST)
	free = true
	var seeds := int(OS.get_environment("ENVOY_ARROW_SEEDS")) if OS.get_environment("ENVOY_ARROW_SEEDS") != "" else 4
	for n in seeds:
		rng.seed = 1000 + n
		var legs := BIG + SMALL
		# Fisher-Yates with our own generator, so a seed always means the same game.
		for i in range(legs.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var tmp = legs[i]
			legs[i] = legs[j]
			legs[j] = tmp
		play("free player %d" % (n + 1), legs, LAST)
	for m in odd:
		print("%4d x %s" % [odd[m], m])
	if looks > 0:
		print("arrow look-ups: %d, mean %.2f ms, slowest %.2f ms (%s)" % [looks, look_us / 1000.0 / looks, look_max / 1000.0, look_where])
	print("Arrow: %d checks" % checks)
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
