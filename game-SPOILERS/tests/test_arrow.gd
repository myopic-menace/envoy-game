extends "res://main.gd"
# Plays the whole game the way someone would who only ever does what the
# objective arrow says: go where it points, use what it marks, and in a
# conversation take the choice that leads to what the tracked mission needs.
# Every place must be finishable that way, and must leave no mission "active"
# behind it. Where the arrow has nothing to point at, or points at something
# that changes nothing, this suite fails and says where.
#
# Then it plays again as people really do. A thorough player talks to everyone
# until they have nothing new to say, tries every answer, looks behind every
# door, and tracks each side mission as soon as it is given. Free players
# answer however they like, poke at whatever is in the room, wander through
# doors, do well or badly at the activities, and visit the places in another
# order. The arrow still has to bring every one of them to the end of every
# place, and between them they must be able to finish every mission there is.
#   ENVOY_ARROW_SEEDS=12   how many free players to run (default 4)
#   ENVOY_ARROW_FIRST=17   which free player to start with (default 1), to
#                          play one of them again on its own
#   ENVOY_ARROW_LOG=1      print every move

const NOISE := ["pt", "sn", "ak", "vis", "lg", "here", "sl", "vc", "nw", "name", "snaps", "pin"]
# Places with the star-map line that sets the course for each.
const BIG := [["sedge", "sedge_go"], ["oum", "u_go"], ["kiln", "k_go"], ["halcyon", "h_go"], ["gala", "g_go"], ["verdance", "vd_go"]]
const SMALL := [["tycho", "ty_go"], ["quiet", "qm_go"], ["brink", "bk_go"], ["ember", "em_go"], ["concord", "cs_go"], ["exchange", "mx_go"], ["mags", "mr_go"]]
const LAST := [["reach", "rc_go"], ["weekend", "wd_go"], ["clinker", "ck_go"], ["harbour", "hb_go"], ["went", "wn_go"], ["earth", "ea_go"], ["tessera", "tz_go"]]
const LAST_B := [["earth", "ea_go"], ["tessera", "tz_go"], ["went", "wn_go"], ["reach", "rc_go"], ["clinker", "ck_go"], ["harbour", "hb_go"], ["weekend", "wd_go"]]

var fails := 0
var checks := 0
var verbose := OS.get_environment("ENVOY_ARROW_LOG") != ""
var guesses := 0
var skips := 0
var stood_in := 0      # times the arrow served another mission than the place's first
var moves := 0
var mode := "arrow"     # "arrow", "thorough" or "free"
var free := false       # anyone but the arrow follower: makes choices of their own
var heard := { }        # thorough: conversations with nothing new left in them
var went := { }         # thorough: doors already tried for somewhere new
var chat_key := ""       # thorough: the conversation under way, if it was their idea
var said_new := false   # ...and whether it had anything new in it
var tracking := ""      # thorough: the side mission being followed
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
var completed := { }    # missions some player has completed
var taken_on := { }     # missions some player was given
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
		if free and str(S.get("pin", "")) == p:
			# A mission the player chose to track, with nothing to point at:
			# worth knowing about, but they can always go back to the main one.
			tally("NO TARGET for tracked %s: nothing in reach can do %s" % [p, str(_goal_wants(p).keys())])
			if verbose:
				print("      because: ", why_nothing(p))
			S.erase("pin")
			tracking = ""
			return ""
		return "the arrow has nothing to point at (mission %s needs %s: %s)" % [p, str(_goal_wants(p).keys()), why_nothing(p)]
	if _serving() != p and str(S.get("pin", "")) != p:
		# The place's own first mission had nothing to do, so the arrow went on
		# to another. Fine for a player off the path; a gap in the story data
		# if it happens to the one who only does what the arrow says.
		stood_in += 1
		tally("STOOD IN %s for %s: nothing in reach can do %s" % [_serving(), p, str(_goal_wants(p).keys())])
	if guessing:
		guesses += 1
		tally("GUESS %s: nothing in reach can do %s" % [p, str(_goal_wants(p).keys())])
	if skipped > 0:
		skips += 1
		tally("PASSED OVER %s: nothing in reach can do %s" % [p, str(_goal_wants(p).keys())])
	heading = "" if o["here"] else str(o["to"])
	use(int(o["ent"]))
	return ""

# A free player sometimes opens the Codex and tracks another open mission of
# the place they are in, a side mission as readily as a main one.
func track_another() -> void:
	var open := open_missions(_mission_world())
	if open.size() < 2:
		return
	var id := str(open[rng.randi_range(0, open.size() - 1)])
	if id != _pinned():
		S["pin"] = id
		note("track %s" % id)

# Why the arrow has nothing for a mission: everything that could ever meet
# its next need, and what is wrong with each right now.
func why_nothing(p: String) -> String:
	var out := []
	for k in _goal_wants(p):
		for it in eff_where.get(k, []):
			var mid: String = it[0]
			var i: int = it[1]
			if i >= _ent_count(mid):
				out.append("%s[%d] is not there now" % [mid, i])
				continue
			var e := _ent_at(mid, i)
			var what := "ok"
			if not _usable(e):
				what = "cannot be used (if: %s)" % str(e.get("if", ""))
			elif not _walk_talk(str(e["node"]), { k: true })["hit"]:
				what = "its conversation cannot get there now"
			elif mid != map_id and _route_to({ mid: [i] }).is_empty():
				what = "no way there from %s" % map_id
			out.append("%s %s on %s: %s" % [k, str(e.get("id", i)), mid, what])
	return "; ".join(PackedStringArray(out)) if not out.is_empty() else "nothing in the world sets it"

# A thorough player: first anyone here who may have something new to say,
# then any door to somewhere they have not been. Whoever would move the main
# mission on is left for the arrow, so that everything else is seen first.
func explore() -> bool:
	var own := _own_mission()
	var main_wants: Dictionary = _goal_wants(own) if own != "" else { }
	for i in actors.size():
		var e: Dictionary = actors[i]["e"]
		var node := str(e.get("node", ""))
		if node == "" or (_vis(e) if e["kind"] == "door" else not _vis(e)):
			continue
		var key := "%s:%d:%s" % [map_id, i, _leaf(node)]
		if heard.has(key):
			continue
		if not main_wants.is_empty() and _walk_talk(node, main_wants)["hit"]:
			continue
		chat_key = key
		said_new = false
		heading = ""
		use(i)
		return true
	var vis: Dictionary = S.get("vis", { })
	for i in actors.size():
		var e: Dictionary = actors[i]["e"]
		if e["kind"] != "door" or not _vis(e) or vis.has(str(e["to"])) or went.has(map_id + ">" + str(e["to"])):
			continue
		went[map_id + ">" + str(e["to"])] = true
		heading = ""
		use(i)
		return true
	return false

# A thorough player keeps a side mission tracked whenever there is one that can
# be moved on right now, and lets the arrow serve the main one otherwise.
func side_quest() -> void:
	var w := _mission_world()
	for id in S["m"]:
		if int(S["m"][id]) != 0 or not bool(mdata[id].get("opt", false)) or str(mdata[id].get("w", "")) != w:
			continue
		S["pin"] = id
		_objective_target()
		if not pin_idle and not guessing and not obj_empty():
			if tracking != id:
				note("track side mission %s" % id)
			tracking = id
			return
	if tracking != "":
		note("no side mission can be moved on now")
	tracking = ""
	S.erase("pin")

func obj_empty() -> bool:
	return goal_now.is_empty() or _objective_target().is_empty()

# A free player pokes at something else in the room instead.
func wander() -> bool:
	way_plain = true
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
		if free and not taken.has(dnode_id + "/" + _ckey(dchoices[k])) and (not leaves(dchoices[k]) or (mode == "free" and rng.randf() < 0.08)):
			untaken.append(k)
	# Anyone but the arrow follower says whatever they have not said before,
	# and only when that runs out falls back on what the arrow needs.
	if not untaken.is_empty():
		said_new = true
		return untaken[rng.randi_range(0, untaken.size() - 1) if mode == "free" else 0]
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
		St.CODEX:
			st = St.PLAY # Quill has handed over the log to read
		St.PLAY:
			var urgent := _quill_urgent()
			if urgent != "":
				note("Quill speaks up (%s)" % urgent)
				start_dialog(urgent)
				return ""
			moves += 1
			if chat_key != "":
				if not said_new:
					heard[chat_key] = true
				chat_key = ""
			if mode == "thorough":
				if explore():
					strayed = true
					return ""
				side_quest()
			elif mode == "free":
				if rng.randf() < 0.1:
					track_another()
				if rng.randf() < 0.3 and wander():
					strayed = true
					return ""
			return act()
		_:
			return "an unexpected screen came up (%d)" % st
	return ""

# Called each time a player stands still, between one move and the next.
# Suites that build on this one look at the state of the game here.
func standing() -> void:
	pass

# Follow the arrow until `done` says stop. Fails if it runs dry or goes round
# in circles: many moves in a row, at the arrow's bidding, that change nothing
# but the room. A free player gets more patience, because its own answers
# come before the ones the arrow needs.
func follow(what: String, done: Callable) -> bool:
	var last := stamp()
	var idle := 0
	var patience := 40 if free else 10
	for guard in 4000:
		if st == St.PLAY:
			standing()
			if done.call():
				return true
		var was_play := st == St.PLAY
		var why := step()
		if why == "" and was_play and not strayed:
			var now := stamp()
			idle = idle + 1 if now == last else 0
			last = now
			if idle >= 20 and free and str(S.get("pin", "")) != "":
				# Tracking that mission got them nowhere; they go back to the main one.
				tally("STUCK while tracking %s: after %s" % [str(S["pin"]), str(goal_now.keys())])
				S.erase("pin")
				idle = 0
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

# The places in a free player's own order. A seed always means the same game,
# whatever was played before it: the list is copied before it is shuffled
# (BIG + SMALL is one shared constant), with our own generator.
func shuffled(game_seed: int) -> Array:
	rng.seed = game_seed
	var legs: Array = (BIG + SMALL).duplicate()
	for i in range(legs.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = legs[i]
		legs[i] = legs[j]
		legs[j] = tmp
	return legs

# One whole game: the opening, then each place as the star map offers it.
func play(who: String, early: Array, late: Array) -> void:
	_new_state()
	toasts.clear()
	st = St.PLAY
	free = mode != "arrow"
	taken = { }
	heard = { }
	went = { }
	chat_key = ""
	tracking = ""
	moves = 0
	guesses = 0
	skips = 0
	stood_in = 0
	trail.clear()
	start_dialog("wake")
	if not follow(who + ", the opening", func (): return _flag("launched")):
		return
	ok(open_missions("").is_empty(), "%s: nothing from the opening is still active after launch: %s" % [who, str(open_missions(""))])
	ok(_pinned() == "" and _objective_target().is_empty(), "%s: no objective in flight" % who)
	if not free:
		ok(guesses == 0 and skips == 0 and stood_in == 0, "%s, the opening: the arrow never had to guess (%d), pass over a step (%d) or turn to another mission (%d)" % [who, guesses, skips, stood_in])
	record(who, "")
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
	stood_in = 0
	trail.clear()
	var done := follow("%s, %s" % [who, w], func (): return _flag(w + "_done"))
	if done:
		ok(open_missions(w).is_empty(), "%s, %s: nothing is still active after leaving: %s" % [who, w, str(open_missions(w))])
		ok(_pinned() == "", "%s, %s: no objective line once back in flight (%s)" % [who, w, _pinned()])
		ok(str(S.get("loc", "")) == "space" and map_id == "ship", "%s, %s: back aboard and in flight (%s, %s)" % [who, w, str(S.get("loc", "")), map_id])
		if not free:
			ok(guesses == 0, "%s, %s: the arrow never had to guess (%d times)" % [who, w, guesses])
			ok(skips == 0, "%s, %s: the arrow never had to pass over a step (%d times)" % [who, w, skips])
			ok(stood_in == 0, "%s, %s: the arrow never had to turn to another mission (%d times)" % [who, w, stood_in])
	else:
		# Leave the place so the rest of the game can still be checked.
		if st == St.DIALOG:
			_end_dialog()
		st = St.PLAY
		S[w + "_done"] = true
		S["loc"] = "space"
		_close_world(w, true)
		_set_map("ship", 12, 12.2, "u")
	record(who, w)
	last_line = ", %s %d%s%s" % [w, moves, "" if done else " NOT FINISHED", (" (%d guesses, %d passed over)" % [guesses, skips]) if guesses + skips > 0 else ""]
	return true

# Note how each mission of a place ended. The arrow follower, who does
# everything the main missions ask, must have completed every main mission it
# was given: one left "set aside" would be a mission that cannot be finished.
func record(who: String, world: String) -> void:
	for id in S["m"]:
		if str(mdata[id].get("w", "")) != world:
			continue
		taken_on[id] = true
		if int(S["m"][id]) == 1:
			completed[id] = true
		elif not free and not bool(mdata[id].get("opt", false)):
			ok(false, "%s, %s: main mission %s was left unfinished (state %d)" % [who, world, id, int(S["m"][id])])

func _t() -> void:
	await get_tree().process_frame
	data_checks()
	play("arrow follower", BIG + SMALL, LAST)
	mode = "thorough"
	play("thorough player", BIG + SMALL, LAST)
	# Between them, those two must have been given every mission there is and
	# have finished it: a mission neither can finish is one nobody can.
	var never := []
	var unseen := []
	for id in mdata:
		if not taken_on.has(id):
			unseen.append(id)
		elif not completed.has(id):
			never.append(id)
	ok(unseen.is_empty(), "every mission is given to the arrow follower or the thorough player; never given: %s" % str(unseen))
	ok(never.is_empty(), "every mission can be finished by one of them; never finished: %s" % str(never))
	print("missions finished by the arrow follower or the thorough player: %d of %d" % [completed.size(), mdata.size()])
	mode = "free"
	var seeds := int(OS.get_environment("ENVOY_ARROW_SEEDS")) if OS.get_environment("ENVOY_ARROW_SEEDS") != "" else 4
	var first := int(OS.get_environment("ENVOY_ARROW_FIRST")) if OS.get_environment("ENVOY_ARROW_FIRST") != "" else 1
	for n in range(first, first + seeds):
		play("free player %d" % n, shuffled(999 + n), LAST if n % 2 else LAST_B)
	for m in odd:
		print("%4d x %s" % [odd[m], m])
	if looks > 0:
		print("arrow look-ups: %d, mean %.2f ms, slowest %.2f ms (%s)" % [looks, look_us / 1000.0 / looks, look_max / 1000.0, look_where])
	print("Arrow: %d checks" % checks)
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
