extends "res://tests/test_arrow.gd"
# Not one of the suites: plays the whole game with a controller in its hands. The other suites
# call the game's functions; this one only ever presses buttons and pushes the stick, one frame
# at a time, with every fade, card, walk and activity left in. So it finds what they can't:
# somebody standing in a doorway, a walk that doesn't end, a button that does nothing, a save
# that comes back different.
#   ENVOY_HANDS_SEED=3        0 follows the arrow, 1 is thorough, anything else wanders
#   ENVOY_HANDS_SCRIPT=/file  write down every line as it is met
#   ENVOY_HANDS_SHOTS=/dir    take a picture of every new place, scene and activity
#   ENVOY_HANDS_ONLY=kiln     stop after this place
#   ENVOY_HANDS_ONLY=den      only the games table: a third of the changed games, by the seed, and an evening
# Run it with --fixed-fps 60 and without ENVOY_TEST.

const PADS := { "ok": JOY_BUTTON_A, "back": JOY_BUTTON_B, "journal": JOY_BUTTON_X, "hint": JOY_BUTTON_Y, "pause": JOY_BUTTON_START,
	"left": JOY_BUTTON_DPAD_LEFT, "right": JOY_BUTTON_DPAD_RIGHT, "up": JOY_BUTTON_DPAD_UP, "down": JOY_BUTTON_DPAD_DOWN,
	"tabl": JOY_BUTTON_LEFT_SHOULDER, "tabr": JOY_BUTTON_RIGHT_SHOULDER }

var todo := -1
var frames := 0
var turn_at := 0
var book: FileAccess
var shots := OS.get_environment("ENVOY_HANDS_SHOTS")
var shot_n := 0
var shot_seen := { }
var last_node := ""
var walked := 0.0
var walk_fails := 0
var held_ok := false
var held_back := false
var reloads := 0
var seen_page := ""
var skill := 1.0
var mini_log := []
var last_loc := ""
var bad_walks := { }

# ---- hands -----------------------------------------------------------------
func f(n := 1) -> void:
	for i in n:
		await get_tree().process_frame
		frames += 1
		if frames - turn_at > 18000: # five minutes over one thing
			turn_at = frames
			ok(false, "nothing has got anywhere for five minutes: state %d, fade %d, on %s at %s, stick %s, last %s" % [st, fx_phase, map_id, str(ppos), str(Input.get_vector("left", "right", "up", "down")), str(trail.slice(-3))])

func pad(a: String, down: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = PADS[a]
	e.pressed = down
	e.pressure = 1.0 if down else 0.0
	e.device = 0
	Input.parse_input_event(e)

func press(a: String) -> void:
	pad(a, true)
	await f(2)
	pad(a, false)
	await f(2)

func stick(v: Vector2) -> void:
	for k in 2:
		var e := InputEventJoypadMotion.new()
		e.axis = JOY_AXIS_LEFT_X if k == 0 else JOY_AXIS_LEFT_Y
		e.axis_value = v.x if k == 0 else v.y
		e.device = 0
		Input.parse_input_event(e)

func hold_ok(on: bool) -> void:
	if on != held_ok:
		held_ok = on
		pad("ok", on)

func hold_back(on: bool) -> void:
	if on != held_back:
		held_back = on
		pad("back", on)

func let_go() -> void:
	stick(Vector2.ZERO)
	hold_ok(false)
	hold_back(false)

func say(s: String) -> void:
	if book != null:
		book.store_line(s)
		book.flush()

func shoot(what: String, once := true) -> void:
	if shots == "" or (once and shot_seen.has(what)):
		return
	shot_seen[what] = true
	RenderingServer.render_loop_enabled = true
	await f(2)
	await RenderingServer.frame_post_draw
	shot_n += 1
	get_viewport().get_texture().get_image().save_jpg("%s/%04d-%s.jpg" % [shots, shot_n, what.validate_filename().replace(" ", "_")], 0.86)
	RenderingServer.render_loop_enabled = false # only the frames that are kept get drawn

# The game notes odd things about itself as it goes; none of them ought to happen.
func _tr(s: String) -> void:
	super(s)
	if ("unstuck" in s and not home_there(ppos)) or "recovered" in s or "failed" in s:
		ok(false, "%s (at %s %s, after %s)" % [s, map_id, str(ppos), str(trail.slice(-3))])

# ---- walking ---------------------------------------------------------------
func use(i: int) -> void:
	todo = i
	tried = { }

func at_goal(p: Vector2, i: int) -> bool:
	var a: Dictionary = actors[i]
	var e: Dictionary = a["e"]
	if e["kind"] == "door" or e.get("auto", false):
		var to: Vector2 = { "u": Vector2.UP, "d": Vector2.DOWN, "l": Vector2.LEFT, "r": Vector2.RIGHT }[str(e.get("dir", "u"))]
		return _zone(a).intersects(Rect2(p.x - 6, p.y - 7, 12, 8).merge(Rect2(p.x - 6 + to.x * 7.0, p.y - 7 + to.y * 7.0, 12, 8)))
	var was := ppos
	ppos = p
	var n = _nearest()
	ppos = was
	return n != null and is_same(n, a)

func way_to(i: int, g: float, most := 40000) -> Array:
	var goal: Vector2 = _zone(actors[i]).get_center()
	var near_by := _zone(actors[i]).grow(70.0) # nothing further off can be the goal
	var came := { }
	var cost := { }
	var free_at := { }
	var shut := { } # whether each spot is blocked
	var start := Vector2i.ZERO
	came[start] = start
	cost[start] = 0.0
	var buckets := { 0: [start] }
	var lo := 0
	var origin := ppos
	var n := 0
	while not buckets.is_empty():
		while not buckets.has(lo):
			lo += 1
			if lo > 4000:
				return []
		var c: Vector2i = buckets[lo].pop_back()
		if buckets[lo].is_empty():
			buckets.erase(lo)
		if free_at.get(c, 0) == 2:
			continue
		free_at[c] = 2
		n += 1
		var p := origin + Vector2(c) * g
		if near_by.has_point(p) and at_goal(p, i):
			var out := []
			while c != start:
				out.push_front(origin + Vector2(c) * g)
				c = came[c]
			return out if not out.is_empty() else [origin]
		if n > most:
			return []
		if n % 2500 == 0:
			await f()
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				if dx == 0 and dy == 0:
					continue
				var m: Vector2i = c + Vector2i(dx, dy)
				if free_at.get(m, 0) >= 1 and free_at[m] != 3:
					continue
				if not free_at.has(m):
					if not shut.has(m):
						shut[m] = _blocked(origin + Vector2(m) * g)
					free_at[m] = 1 if shut[m] else 3
				if free_at[m] != 3:
					continue
				if dx != 0 and dy != 0:
					var cut := false
					for o in [c + Vector2i(dx, 0), c + Vector2i(0, dy)]:
						if not shut.has(o):
							shut[o] = _blocked(origin + Vector2(o) * g)
						cut = cut or shut[o]
					if cut:
						continue
				var k: float = cost[c] + (1.414 if dx != 0 and dy != 0 else 1.0)
				if k < float(cost.get(m, INF)):
					cost[m] = k
					came[m] = c
					var est := int(k + (origin + Vector2(m) * g).distance_to(goal) / g * 0.98)
					est = maxi(est, lo)
					if not buckets.has(est):
						buckets[est] = []
					buckets[est].append(m)
	return []

# Walk to something and use it. True if something came of it.
func go(i: int) -> bool:
	var here := map_id
	var a: Dictionary = actors[i]
	var e: Dictionary = a["e"]
	var what := "%s on %s" % [str(e.get("id", i)), map_id]
	note("go to " + what)
	for attempt in 6:
		if st != St.PLAY or map_id != here:
			return true
		var way: Array = await way_to(i, 8.0)
		if way.is_empty():
			way = await way_to(i, 4.0, 15000)
		if way.is_empty():
			if attempt < 2:
				await f(60)
				continue
			break
		if e.get("wander", 0) == 0:
			hold_back(true)
		var k := 0
		var on := 0 # frames spent on this step of the way
		var still := 0
		var from := ppos
		while k < way.size() and st == St.PLAY and map_id == here:
			var to: Vector2 = way[k] - ppos
			if to.length() < 3.2:
				k += 1
				on = 0
				continue
			var was := ppos
			stick(to.normalized())
			await f()
			walked += was.distance_to(ppos)
			still = still + 1 if was.distance_to(ppos) < 0.2 else 0
			on += 1
			if still > 40 or on > 240:
				break
			# somebody may have walked off
			if e["kind"] == "npc" and k > way.size() - 4 and at_goal(ppos, i):
				break
		let_go()
		if st != St.PLAY or map_id != here:
			return true
		await f(2)
		if e["kind"] == "door" or e.get("auto", false):
			var v: Vector2 = { "u": Vector2.UP, "d": Vector2.DOWN, "l": Vector2.LEFT, "r": Vector2.RIGHT }[str(e.get("dir", "u"))]
			for t0 in 90:
				if st != St.PLAY:
					break
				stick(v)
				await f()
			let_go()
			if st != St.PLAY:
				return true
		elif near != null and is_same(near, a):
			await shoot("near-%s-%s" % [map_id, str(e.get("id", i))]) if false else null
			await press("ok")
			if st != St.PLAY:
				return true
	if actors.any(func (g): return g["e"]["kind"] == "gate" and _vis(g["e"])):
		note("the gate is shut")
		return false
	ok(false, "could not walk to %s from %s (tile %.1f, %.1f)" % [what, str(ppos), ppos.x / TS, ppos.y / TS])
	walk_fails += 1
	bad_walks[what] = int(bad_walks.get(what, 0)) + 1
	return false

# ---- talking ---------------------------------------------------------------
func star_dir(goal: int) -> String:
	# which way to push first, to get from here to there on the chart
	var spots := _star_spots()
	var from := dsel
	var seen := { from: "" }
	var q := [from]
	while not q.is_empty():
		var c: int = q.pop_front()
		if c == goal:
			return seen[c]
		for d in [["down", Vector2.DOWN], ["up", Vector2.UP], ["left", Vector2.LEFT], ["right", Vector2.RIGHT]]:
			dsel = c
			var was := vol_sound
			var best := -1
			var score := INF
			for i in spots.size():
				var to: Vector2 = spots[i] - spots[c]
				var along: float = to.dot(d[1])
				if i == c or along < 6.0:
					continue
				var s: float = along + 2.2 * absf(to.dot((d[1] as Vector2).orthogonal()))
				if s < score:
					score = s
					best = i
			dsel = from
			if best >= 0 and not seen.has(best):
				seen[best] = d[0] if c == from else seen[c]
				q.append(best)
	return "none"

func write_page() -> void:
	var key := "%s/%d/%s" % [dnode_id, dpage, str(dpages[dpage]).substr(0, 20)]
	if key == seen_page:
		return
	seen_page = key
	var who := str(dnode.get("who", ""))
	say("[%s] %s: %s" % [dnode_id, who, dpages[dpage]])
	var sc := str(dnode.get("scene", dnode.get("bg", "")))
	if shots != "" and sc != "" and not shot_seen.has("scene-" + sc):
		await f(50)
		await shoot("scene-" + sc)

func converse(want := -1) -> void:
	if not confirm.is_empty():
		if conf_i != 0:
			await press("left")
		await press("ok")
		return
	if fx_phase != 0:
		await f()
		return
	if dmode == "text":
		if dpage < dpages.size():
			await write_page()
			ok(str(dpages[dpage]).strip_edges() != "", "nothing is said at %s" % dnode_id)
		var was := [dnode_id, dpage, dmode, int(dchars)]
		await press("ok")
		if st == St.DIALOG and [dnode_id, dpage, dmode, int(dchars)] == was and confirm.is_empty() and fx_phase == 0:
			ok(false, "A did nothing at %s" % dnode_id)
			await f(10)
		return
	var k: int = pick() if want < 0 else want
	tried[_ckey(dchoices[k])] = true
	taken[dnode_id + "/" + _ckey(dchoices[k])] = true
	var words := str(dchoices[k]["t"])
	if shots != "" and (_star_mode() or dchoices.size() >= 5 or not shot_seen.has("choice-" + map_id)):
		await f(30)
		await shoot("choice-" + (dnode_id if dchoices.size() >= 5 or _star_mode() else map_id))
	var guard := 0
	while dsel != k and st == St.DIALOG and guard < 40:
		guard += 1
		if _star_mode():
			var d := star_dir(k)
			if d == "none" or d == "":
				ok(false, "the chart has no way with the stick from %s to %s" % [str(dchoices[dsel]["t"]), words])
				dsel = k
				break
			await press(d)
		else:
			await press("down" if posmod(k - dsel, dchoices.size()) <= dchoices.size() / 2 else "up")
	ok(dsel == k, "could reach the choice '%s'" % words)
	while choice_t > 0.0:
		await f()
	say("        > " + words + ("     (of: " + " | ".join(PackedStringArray(dchoices.map(func (c): return str(c["t"])))) + ")" if dchoices.size() > 1 else ""))
	note("    choose \"%s\"" % words.substr(0, 48))
	await press("ok")

# ---- activities ------------------------------------------------------------
# Steering and timing: small_player.gd looks, and these are the hands.
var player = preload("res://tests/small_player.gd").new()

func hands_steer() -> void:
	var w: Array = player.want(mini)
	stick(w[0])
	if w[3] != "":
		await press(w[3])
	else:
		hold_ok(w[1])
		hold_back(w[2])

var mini_t := 0

func activity() -> void:
	var m = mini
	if m.phase == "intro":
		await shoot("intro-" + m.kind + ("+" if m.twist else ""))
		mini_t = frames
		say("        [activity: %s]" % m._intro_text().replace("\n", " "))
		await press("ok")
		return
	if frames - mini_t == 0:
		pass
	if shots != "" and frames - mini_t > 150:
		await shoot("play-" + m.kind + ("+" if m.twist else ""))
	match m.kind:
		"pilot", "land", "skiff", "shoals", "walk", "dive", "cook", "pack", "catch", "hats", "floor", "cues", "board", "drift", "slip":
			await hands_steer()
			await f()
		"debate", "gdebate", "fdebate":
			if m.d_reply != "":
				say("        [%s]" % m.d_reply)
				await press("ok")
				return
			var best := 0
			var o: Array = m.d_opts[m.d_round]
			for i in o.size():
				if int(o[i][1]) + int(o[i][2]) > int(o[best][1]) + int(o[best][2]):
					best = i
			if mode == "free" and rng.randf() < 0.5:
				best = rng.randi_range(0, o.size() - 1)
			while m.d_sel != best:
				await press("down")
			await press("ok")
		"translate", "song1", "song2", "lumen", "vault":
			if m.q_state == "right":
				await press("ok")
				return
			var at: int = m.q_order.find(int(m.tp[m.q_i]["a"]))
			if mode == "free" and m.q_state == "" and rng.randf() < 0.4:
				at = rng.randi_range(0, 3)
			while m.q_sel != at:
				await press("down")
			await press("ok")
		"tumble", "tumblep":
			if m.n_turn != 0:
				await f(5)
				return
			var n: int = m._n_over()
			n = n if n != 0 else 1
			var guard := 0
			while m.n_take != n and guard < 6:
				guard += 1
				await press("right")
			await press("ok")
		"waltz", "march", "slowair":
			var spb: float = 60.0 / float(m.BAND[m.kind][0])
			var at: Array = m.BAND[m.kind][2]
			for i in at.size():
				if m.b_hit[i] == 0 and m.clock > float(at[i]) * spb - 0.03 * m._b_rate():
					pad("ok", true)
					await f(2)
					pad("ok", false)
					break
			await f()
		"hum":
			if m.h_state == "try":
				await press(m._h_next())
			await f(3)
		"carry":
			var lean: float = clampf(-(m.j_tilt * 9.0 + m.j_spin * 3.0), -1.0, 1.0)
			stick(Vector2(lean, 0))
			await f()
		"darts":
			if not m._q_yours() or m.q_fly >= 0.0 or m.q_wait > 0.0 or m.q_turn >= 18:
				await f()
				return
			var want: Vector2 = Vector2(0, -m.Q_R * 0.6) + m._q_swing()
			var off: Vector2 = want - m._q_hand()
			if off.length() < 6.0:
				stick(Vector2.ZERO)
				await press("ok")
			else:
				stick((off / 30.0).limit_length(1.0))
			await f()
		"radio":
			var i := 0
			while m.w_got.has(i) and i < 2:
				i += 1
			var g: Dictionary = m.w_find[i]
			var dx: float = float(g["f"]) - m.w_f
			var dy: float = float(g["a"]) - m.w_a
			stick(Vector2(signf(dx) * clampf(absf(dx) * 14.0, 0.65, 1.0) if absf(dx) > 0.006 else 0.0, -signf(dy) * clampf(absf(dy) * 4.0, 0.65, 1.0) if absf(dy) > 0.04 else 0.0))
			await f()
		"tray":
			if m.y_state == "shown":
				await f(60)
				await press("ok")
				return
			# try every way of dividing it, for the evenest
			var bestm := 0
			var bests := 999
			for mask in 64:
				var a := 0
				var b := 0
				for i in 6:
					var s := 1 if mask & (1 << i) else -1
					a += s * int(m.Y_TRAY[m.y_round][i][2])
					b += s * int(m.Y_TRAY[m.y_round][i][3])
				if absi(a) + absi(b) < bests:
					bests = absi(a) + absi(b)
					bestm = mask
			for i in 6:
				while m.y_at != i:
					await press("right")
				await press("up" if bestm & (1 << i) else "down")
			await press("ok")
		_:
			ok(false, "nobody knows how to play " + m.kind)
			m._skip()
	if st != St.MINI:
		let_go()
		mini_log.append("%s%s %d (%ds)" % [m.kind, "+" if m.twist else "", m.result, (frames - mini_t) / 60])
		say("        [%s]" % m.summary)

# ---- stopping for the night --------------------------------------------------
func memory() -> Dictionary:
	var d: Dictionary = S.duplicate(true)
	for k in ["pt", "lg", "snaps", "nw", "qa"]: # "qa" is remarks made in passing: one can come at any moment
		d.erase(k)
	if int(d["m"].get(str(d.get("pin", "")), 0)) != 0: # tracking something finished: opening a save tidies it away
		d.erase("pin")
	return d

func leave_and_come_back() -> void:
	reloads += 1
	note("save, quit and continue")
	var was := JSON.stringify(JSON.parse_string(JSON.stringify(memory())), "", true)
	var where := [map_id, ppos.round(), pname, look.duplicate()]
	await press("pause")
	ok(st == St.PAUSE, "Start pauses on %s" % where[0])
	await shoot("pause")
	var guard := 0
	while str(_pause_items()[menu_i]) != "Save and quit to title" and guard < 20:
		guard += 1
		await press("up")
	await press("ok")
	if not confirm.is_empty():
		if conf_i != 0:
			await press("left")
		await press("ok")
	guard = 0
	while (st != St.TITLE or fx_phase != 0) and guard < 600:
		guard += 1
		await f()
	ok(st == St.TITLE, "back at the title from %s (state %d)" % [where[0], st])
	await f(30)
	await shoot("title-again")
	guard = 0
	while str(_title_items()[menu_i]) != "Continue" and guard < 12:
		guard += 1
		await press("up")
	await press("ok")
	guard = 0
	while (st != St.PLAY or fx_phase != 0) and st != St.DIALOG and guard < 900:
		guard += 1
		await f()
	var now := JSON.stringify(JSON.parse_string(JSON.stringify(memory())), "", true)
	if now != was:
		var a: Dictionary = JSON.parse_string(was)
		var b: Dictionary = JSON.parse_string(now)
		for k in b:
			# Quill writes up the log on the way aboard, so coming back there can add a page to it.
			if k == "qlog" and b.has(k) and b[k].size() > a.get(k, []).size() and b[k].slice(0, a.get(k, []).size()) == a.get(k, []):
				continue
			if not a.has(k) or JSON.stringify(a[k], "", true) != JSON.stringify(b[k], "", true):
				ok(false, "coming back on %s changed %s: %s -> %s" % [where[0], k, JSON.stringify(a.get(k)).substr(0, 200), JSON.stringify(b[k]).substr(0, 200)])
		for k in a:
			if not b.has(k):
				ok(false, "coming back on %s lost %s" % [where[0], k])
	ok(map_id == where[0] and (ppos.distance_to(where[1]) < 3.0 or home_there(where[1])) and pname == where[2] and look == where[3], "came back to the same spot: %s, now %s %s" % [str(where), map_id, str(ppos)])

# Everything a player opens from the pause menu and the buttons, once in a while.
func look_through_menus() -> void:
	note("look through the menus")
	await press("journal")
	ok(st == St.CODEX, "X opens the Codex")
	await f(20)
	await shoot("codex-%s" % str(S.get("loc", "")))
	for t0 in TABS.size():
		await press("down")
		await press("down")
		await f(4)
		await shoot("codex-tab-%d-%s" % [t0, str(S.get("loc", ""))])
		await press("tabr")
	await press("back")
	if st != St.PLAY:
		await press("back")
	ok(st == St.PLAY, "B leaves the Codex")
	await press("tabl")
	ok(st == St.MAP, "L1 opens the map")
	await f(20)
	await shoot("map-" + map_id)
	await press("tabr")
	await f(4)
	await shoot("exits-" + map_id)
	await press("back")
	ok(st == St.PLAY, "B leaves the map")
	await press("tabr")
	ok(st == St.LOG, "R1 opens the log")
	await f(10)
	await press("back")
	ok(st == St.PLAY, "B leaves the log")

# Somebody who had wandered off is back at home when a save is opened. Standing just there, you make room.
func home_there(p: Vector2) -> bool:
	return actors.any(func(a): return int(a["e"].get("wander", 0)) > 0 and p.distance_to(Vector2(a["e"]["x"], a["e"]["y"]) * TS) < 24.0)

func ask_quill() -> void:
	note("ask for a hint")
	await press("hint")
	var level := rng.randi_range(0, 2)
	var guard := 0
	while st == St.DIALOG and guard < 60:
		guard += 1
		await converse(level if dnode_id == "_hm" and dmode == "choice" else -1)

# ---- the whole thing -------------------------------------------------------
func turn() -> String:
	turn_at = frames
	strayed = false
	if fx_phase != 0:
		await f()
		return ""
	match st:
		St.DIALOG:
			await converse()
		St.CARDS:
			if card_i < cards.size() and seen_page != str(cards[card_i][1]):
				seen_page = str(cards[card_i][1])
				say("[card] " + seen_page)
				if shots != "" and cards[card_i].size() > 2:
					await f(60)
					await shoot("card-" + str(cards[card_i][2]))
			await press("ok")
		St.SUMMARY:
			await f(20)
			await shoot("summary-" + end_world)
			for r in _summary_rows():
				say("[summary] " + str(r))
			await press("ok")
		St.ROLL, St.NOTE, St.INFO:
			await f(120)
			await shoot("roll")
			await press("back")
		St.MINI:
			await activity()
		St.CODEX:
			# "Read it." opens Quill's log, and B is the way back.
			await f(20)
			await press("back")
			ok(st != St.CODEX, "B leaves the Codex")
		St.WARP:
			await f()
		St.PLAY:
			if map_id != last_loc:
				last_loc = map_id
				say("\n== %s (%s) ==" % [str(M["name"]), map_id])
				if shots != "" and not shot_seen.has("map-in-" + map_id):
					await f(40)
					if st == St.PLAY:
						await shoot("map-in-" + map_id)
					return ""
			ok(not _blocked(ppos), "not standing inside something on %s at %s" % [map_id, str(ppos)])
			moves += 1
			if chat_key != "":
				if not said_new:
					heard[chat_key] = true
				chat_key = ""
			var r := rng.randf()
			if r < 0.012:
				await leave_and_come_back()
				return ""
			elif r < 0.02:
				await look_through_menus()
				return ""
			elif r < 0.03 and mode != "arrow":
				await ask_quill()
				return ""
			todo = -1
			var why := ""
			if mode == "thorough" and explore():
				strayed = true
			elif mode == "free" and rng.randf() < 0.3 and wander():
				strayed = true
			else:
				if mode == "thorough":
					side_quest()
				elif mode == "free" and rng.randf() < 0.1:
					track_another()
				why = act()
			if why != "":
				# somebody may only have to speak first, or a door to shut
				await f(40)
				return why if st == St.PLAY else ""
			if todo >= 0 and todo < actors.size():
				await go(todo)
			let_go()
		_:
			ok(false, "an unexpected screen came up (%d)" % st)
			await press("back")
	return ""

func hfollow(what: String, done: Callable) -> bool:
	var last := stamp()
	var idle := 0
	var began := frames
	for guard in 200000:
		if st == St.PLAY and fx_phase == 0:
			if done.call():
				return true
		var was := st == St.PLAY and fx_phase == 0
		var why: String = await turn()
		if was and not strayed and st == St.PLAY:
			var now := stamp()
			idle = idle + 1 if now == last else 0
			last = now
			if idle > (60 if free else 25):
				why = "the arrow goes in circles (mission %s needs %s)" % [_pinned(), str(wants_now().keys())]
		elif stamp() != last:
			last = stamp()
			idle = 0
		if why != "":
			ok(false, "%s: %s; on %s. Last moves:\n      %s" % [what, why, map_id, "\n      ".join(PackedStringArray(trail))])
			return false
		if frames - began > 60 * 60 * 150:
			ok(false, "%s took more than two and a half hours; on %s" % [what, map_id])
			return false
	return false

# To the star map, on foot, and through it to a course.
func set_course(w: String, goal: String) -> bool:
	for guard in 40:
		if st == St.PLAY and fx_phase == 0:
			if map_id != "ship":
				return false
			var at := -1
			for i in actors.size():
				if str(actors[i]["e"].get("node", "")) == "e_starmap" and _vis(actors[i]["e"]):
					at = i
			if at < 0:
				ok(false, "there is a star map aboard")
				return false
			if not await go(at):
				return false
		elif st != St.DIALOG:
			await turn()
			continue
		# through the conversation
		var steps := 0
		while st == St.DIALOG and steps < 80:
			steps += 1
			if dmode == "text" or not confirm.is_empty() or fx_phase != 0:
				await converse()
				continue
			var k := -1
			if dnode_id == goal:
				k = 0
			else:
				for i in dchoices.size():
					if reaches(str(dchoices[i].get("to", "")), goal):
						k = i
						break
			if k < 0:
				# not offered: put the chart away again
				for i in dchoices.size():
					if str(dchoices[i].get("to", "")) == "":
						k = i
				await converse(k if k >= 0 else dchoices.size() - 1)
				if st == St.PLAY:
					return false
				continue
			var set_it := dnode_id == goal
			await converse(k)
			if set_it:
				return true
		if st == St.PLAY:
			return false
	return false

func hvisit(who: String, leg: Array) -> bool:
	var w := str(leg[0])
	trail.clear()
	if not await set_course(w, str(leg[1])):
		while st == St.DIALOG:
			await press("back")
		return false
	moves = 0
	guesses = 0
	skips = 0
	stood_in = 0
	var began := frames
	var foot := walked
	say("\n\n################ %s ################" % w)
	var done: bool = await hfollow("%s, %s" % [who, w], func (): return _flag(w + "_done"))
	if done:
		ok(open_missions(w).is_empty(), "%s, %s: nothing is still active after leaving: %s" % [who, w, str(open_missions(w))])
		ok(map_id == "ship", "%s, %s: back aboard" % [who, w])
	print("%s: %s %s %d moves, %d min, %d m on foot; %s" % [who, w, "done" if done else "NOT FINISHED", moves, (frames - began) / 3600, (walked - foot) / TS, ", ".join(PackedStringArray(mini_log))])
	mini_log = []
	return true if done else false

func new_game() -> void:
	# from the opening titles to waking up
	await f(80)
	await shoot("opening")
	while st == St.OPEN:
		await press("ok")
	await f(60)
	await shoot("title")
	while str(_title_items()[menu_i]) != "New Game":
		await press("down")
	await press("ok")
	await f(10)
	await shoot("slots")
	var guard := 0
	while st != St.CREATE and guard < 20:
		guard += 1
		await press("ok")
	await f(10)
	await shoot("create")
	# name: the first letters on the pad
	await press("ok")
	await press("ok")
	await press("right")
	await press("ok")
	await shoot("name")
	await press("pause")
	ok(pname == "Ab", "a name can be put in with the pad (%s)" % pname)
	for i in int(OS.get_environment("ENVOY_HANDS_SEED")) % 3:
		create_row = _create_rows().find("track")
		await press("right")
	while str(_create_rows()[create_row]) != "done":
		await press("down")
	await press("ok")

# The games table, with everything on it.
func at_the_table(who: String) -> void:
	await f(200) # the lights go down on the wardrobe
	while fx_phase != 0:
		await f()
	_new_state()
	pname = "Ev"
	S["name"] = "Ev"
	S["loc"] = "space"
	S["has_quill"] = true
	for k in Story.Den.GAMES:
		S["pl_" + k] = true
	ingame = true
	_set_map("wobs", 12.0, 10.0, "d")
	st = St.PLAY
	var ks: Array = Story.Improved.GAMES.keys()
	for i in ks.size():
		if i % 3 == int(OS.get_environment("ENVOY_HANDS_SEED")) % 3:
			var k: String = ks[i]
			_do("mini:%s+>den" % k)
			while st == St.MINI:
				await turn()
			while st == St.DIALOG and dmode == "text" and not dnode_id.begins_with("den_hub"):
				await turn()
			_end_dialog()
			print("%s: %s %d (%d points), %s" % [who, k, mini.result, mini.points, "won" if S.has("tw_" + k) else "lost"])
	for night in 1:
		mini_log = []
		_do("evening")
		st = St.DIALOG
		var n := 0
		while not (dnode_id.begins_with("den_hub") and st == St.DIALOG) and n < 90000:
			n += 1
			if st == St.DIALOG and dnode_id == "den_ev" and dmode == "choice":
				await converse(0)
			else:
				await turn()
		ok(int(S.get("den_eve", 0)) == night + 1, "an evening is three games: %s" % str(mini_log))
		print("%s, an evening: %s; prizes %d" % [who, ", ".join(PackedStringArray(mini_log)), int(S.get("den_pr", 0))])
		_end_dialog()

func _t() -> void:
	set_process(true)
	var game_seed := int(OS.get_environment("ENVOY_HANDS_SEED"))
	seed(game_seed + 7)
	rng.seed = game_seed + 1000
	mode = "arrow" if game_seed == 0 else ("thorough" if game_seed == 1 else "free")
	free = mode != "arrow"
	if OS.get_environment("ENVOY_HANDS_SCRIPT") != "":
		book = FileAccess.open(OS.get_environment("ENVOY_HANDS_SCRIPT"), FileAccess.WRITE)
	var who := "%s %d" % [mode, game_seed]
	preload("res://tests/ink.gd").main = self # it has something to say only in the copy that check_layout.py makes
	if OS.get_environment("ENVOY_HANDS_TEXT") == "large":
		cfg["tsize"] = 1
		cfg["font"] = game_seed % 2
		_apply_cfg()
	await new_game()
	var only := OS.get_environment("ENVOY_HANDS_ONLY")
	if only == "den":
		await at_the_table(who)
		print("DONE fails=%d" % fails)
		await preload("res://tests/audio_cleanup.gd").finish(self)
		get_tree().quit()
		return
	var fine: bool = await hfollow(who + ", the opening", func (): return _flag("launched"))
	print("%s: opening %d min" % [who, frames / 3600])
	if fine and only != "opening":
		var early: Array = BIG + SMALL if not free else shuffled(999 + game_seed)
		var waiting := early.duplicate()
		var refused := 0
		while not waiting.is_empty() and refused < waiting.size():
			var leg: Array = waiting.pop_front()
			if await hvisit(who, leg):
				refused = 0
				if only == str(leg[0]):
					waiting.clear()
			elif str(S.get("loc", "")) != "space":
				waiting.clear()
				break
			else:
				waiting.append(leg)
				refused += 1
		ok(waiting.is_empty(), "never offered: %s" % str(waiting))
		if only == "" and str(S.get("loc", "")) == "space":
			for leg in (LAST if game_seed % 2 == 0 else LAST_B):
				ok(await hvisit(who, leg), "%s: %s" % [who, leg[0]])
	print("%s: %d min at 60 frames a second, %d m walked, %d times saved and come back, pt %.0f min" % [who, frames / 3600, walked / TS, reloads, float(S.get("pt", 0)) / 60.0])
	if not bad_walks.is_empty():
		print("walks that failed: ", bad_walks)
	for m in odd:
		print("%4d x %s" % [odd[m], m])
	print("Hands: %d checks" % checks)
	print("DONE fails=%d" % fails)
	if book != null:
		book.close()
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
