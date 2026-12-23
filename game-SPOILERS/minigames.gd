extends RefCounted



var main
var kind := ""
var t := 0.0
var play_t := 0.0
var done := false
var cancelled := false
var result := 0
var summary := ""
var phase := "intro"
var struggle := 0

const C_AQUA := Color("a8e4f2")
const C_LAV := Color("c4bbe8")
const C_TEXT := Color("f0f4fa")
const C_DIM := Color("97a5bc")
const C_INK := Color("17263e")
const C_GOOD := Color("86dccb")
const C_BAD := Color("efa8c8")
const C_AMB := Color("ffd27a")

const INTRO := {
	"pilot": ["Flight: docking", "Bring the ship to rest inside each docking ring.\n\n{steer}: thrust. There is no air, so you keep drifting.\nHold {A}: brake.\n\nArrive slowly. Hitting rock costs time."],
	"walk": ["Spacewalk: hull repair", "Three hull panels are damaged. Repair each, then return to the airlock.\n\n{steer}: thruster puffs (uses propellant).\nHold {brake}: brake (uses more).\n{A} at a panel: start the repair, then press {A} when the needle is in the green.\n\nSmall puffs. Let yourself drift."],
	"debate": ["Debate practice", "The motion: 'A guest must always finish what is on their plate.'\nInstructor Odile argues for. You argue against.\n\nEach turn, pick the reply that answers what she actually said. Dodging loses ground.\nConceding a fair point costs nothing and earns credibility."],
	"land": ["Mountain approach", "Kiran's courier, your hands. Bring her to rest inside each marker ring on the way up the valley.\n\n{steer}: thrust. The air is thin: you keep drifting.\nHold {A}: brake.\n\nArrive slowly. Clipping rock costs time."],
	"song1": ["The dusk song", "Noor has cut the song into phrases and marked the ones she is sure of.\n\nWork out what the new phrase says from the pattern. Three phrases."],
	"song2": ["The Choir", "It is speaking slowly, for you. Noor writes each phrase as it comes.\n\nWork out what the new phrase says. Three phrases."],
	"dive": ["The descent", "Three of Quillon's recorders hang on lines in the kelp. Read each one, then return to the bell.\n\n{steer}: suit jets (uses air).\nHold {brake}: brake (uses more).\n{A} at a recorder: take the reading, and press {A} again as the needle crosses the band."],
	"cook": ["The Great Pot", "Six steps to a stew. For each one, press {A} as the spoon crosses the bright band.\n\nThe band gets narrower. Odo gets louder. Do not look at Odo."],
	"skiff": ["The Canyon Run", "Bring the skiff to rest inside each gate, three in all. Fastest time wins.\n\n{steer}: lean on the wind. You keep drifting.\nHold {A}: brake.\n\nRocks cost three seconds each. They do not move for anyone."],
	"tumble": ["Tumble", "Twenty-one stones. On your turn, take one, two or three.\nWhoever takes the last stone wins. You go first.\n\nLeft and right: how many. {A}: take them."],
	"tumblep": ["Tumble", "Twenty-one stones. On your turn, take one, two or three.\nWhoever takes the last stone wins. You go first.\n\nLeft and right: how many. {A}: take them."],
	"gdebate": ["The Speaking", "The motion: 'The canyon wall is unregistered ground, and may be claimed.'\nFactor Vesh speaks for. You speak against.\n\nAnswer what he actually said. Dodging loses ground.\nConceding a fair point costs nothing and earns credibility."],
	"lumen": ["The recordings", "Each clip shows a light pattern, and what was happening when it was made. Nobody from Camp Fern is in any of them.\n\nWork out what the new pattern says. Three clips."],
	"vault": ["The spiral wall", "A few marks, cut deep, repeated in different orders. Beside each group there is a small carved picture. Whoever made this wanted it read.\n\nWork out what each new line says. Three lines."],
	"push": ["A Push", "The tug is stronger than she looks, and slow to stop. Three legs: out through the ice, in close beside the ship to take the line, and away with her behind you.\n\n{steer}: thrust. You keep drifting.\nHold {A}: brake.\n\nCome to rest inside each ring. Collisions cost three seconds."],
	"shoals": ["The Shoals", "Ice and rock, all of it drifting. Three legs: out, in close beside the tug, and home with her on the line.\n\n{steer}: thrust. You keep drifting.\nHold {A}: brake.\n\nCome to rest inside each ring. Collisions cost three seconds."],
	"fdebate": ["The Floor", "The question: what becomes of the Outreach Service.\nDelegate Voss and Delegate Tanaka will each put two questions.\n\nAnswer what they actually said. Dodging loses ground.\nConceding a fair point costs nothing and earns credibility."],
	"waltz": ["The Weekend Waltz", "You're on the triangle. It's only the one note.\n\nPress {A} as each triangle reaches the ring. They land on the beat, so you can go by ear or by eye.\n\nIf you miss one, somebody will cover for you. Nobody will mention it."],
	"march": ["The Weekend March", "You're on the triangle. It's only the one note.\n\nPress {A} as each triangle reaches the ring. They land on the beat, so you can go by ear or by eye.\n\nMostly you're on the first and third. In the middle you're on the second and fourth. It's a march; people will be walking on it."],
	"slowair": ["Slow Air for Lift and Loader", "You're on the triangle. It's only the one note.\n\nPress {A} as each triangle reaches the ring. There aren't many, and they're a long way apart.\n\nIt goes up, and it waits, and it comes down again."],
	"hum": ["The humming game", "Four big crystals. Only Just hums a tune on them, and then you hum it back.\n\n{steer}: touch the crystal on that side.\nHold off until the tune is finished.\n\nIf you go wrong you'll hear it again. Three tunes. The last one is from the Field."],
	"carry": ["The carrying game", "Forty ships, and a jar full to the brim. It's somebody else's.\n\n{steer} left and right: lean against the sway, and keep the water level.\nHold {A}: stand still until it settles.\n\nThere's no hurry. Everyone is looking at the ceiling."],
	"translate": ["Translation", "You'll see a few sentences in an unknown script with their meanings, then a new sentence.\n\nWork out what it says from the pattern. Four puzzles, getting harder."],
}

func start(k: String, m) -> void:
	main = m
	kind = k
	t = 0.0
	play_t = 0.0
	done = false
	cancelled = false
	result = 0
	summary = ""
	phase = "intro"
	struggle = 0
	call("_s_" + k)

func update(d: float) -> bool:
	t += d
	if phase == "intro":
		if main._just("ok"):
			main._sfx("ok", -8)
			phase = "play"
		elif main._just("back"):
			cancelled = true
			done = true
		return done
	if done:
		return true
	play_t += d
	if play_t > 150.0:
		struggle = maxi(struggle, 3)
	if _can_skip() and main._just("hint"):
		_skip()
		return true
	call("_u_" + kind, d)
	return done

func _relaxed() -> bool:
	return main._c("diff") == 1

# Walking away from it, from the pause menu. A game with a table or a pot in it
# has something to say about that; the rest are simply put down, to try again.
func leave() -> void:
	done = true
	match kind:
		"cook":
			result = c_hits
			summary = "You left the pot. Wamba has written that down."
		"tumble", "tumblep":
			result = 0
			summary = "You left the table. That is a forfeit."
		_:
			if main.sim_mode:
				summary = "You ended the session early."
			else:
				cancelled = true

func _can_skip() -> bool:
	return struggle >= 3 and main._c("skipok") == 1 and not main.sim_mode

func _skip() -> void:

	match kind:
		"pilot", "land":
			result = 79
		"skiff":
			result = 12
		"shoals":
			result = 30
		"walk", "dive":
			result = 30
		"cook":
			result = 3
		"tumble", "tumblep":
			result = 1
		"gdebate":
			result = 3
		"debate", "fdebate":
			result = maxi(result, 3)
		"waltz", "march", "slowair", "carry":
			result = 60
		_:
			result = maxi(result, 2)
	summary = "You let this one go. It has been counted as done."
	main._sfx("ok", -8)
	done = true

func _steer_word() -> String:
	return "Arrows" if main.kb_mode else "Stick"

# The same flying, told differently where it is somebody else's ship on the line.
func _intro_id() -> String:
	return "push" if kind == "shoals" and str(main.S.get("loc", "")) == "reach" else kind

func _intro_text() -> String:
	var steer := "Arrow keys" if main.kb_mode else "Left stick"
	# Esc cancels menus via _just(), but held braking reads the back action.
	var brake: String = "X" if main.kb_mode else main._gl("B")
	return main._gtxt(str(INTRO[_intro_id()][1]).replace("{steer}", steer).replace("{brake}", brake))

func draw(c: CanvasItem) -> void:
	call("_d_" + kind, c)
	if phase == "intro":
		c.draw_rect(Rect2(0, 0, 640, 400), Color(0.05, 0.08, 0.16, 0.72))
		var words := _intro_text()
		var tall: float = main.font.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, 372, 14).y
		var ph := maxf(250.0, tall + 116.0)
		var top := 195.0 - ph / 2.0
		main._panel(c, Rect2(110, top, 420, ph))
		main._ctxt(c, top + 34, INTRO[_intro_id()][0], 20, C_AQUA)
		main._wrap(c, Vector2(134, top + 66), 372, words, 14, C_TEXT)
		var x := 240.0
		x += main._btn(c, Vector2(x, top + ph - 22), "A", "Start")
		main._btn(c, Vector2(x, top + ph - 22), "B", "Cancel")
	elif _can_skip():
		c.draw_rect(Rect2(452, 30, 180, 26), Color(0.07, 0.06, 0.14, 0.85))
		main._btn(c, Vector2(468, 43), "Y", "Skip this one")

func _hud(c: CanvasItem, left: String, right: String) -> void:
	c.draw_rect(Rect2(0, 0, 640, 24), Color(0.09, 0.13, 0.21, 0.75))
	main._txt(c, Vector2(10, 17), left, 13, C_TEXT)
	c.draw_string(main.font, Vector2(330, 17), right, HORIZONTAL_ALIGNMENT_RIGHT, 300, 13, C_AQUA)


const P_STAGES := [
	{ "start": Vector2(80, 320), "target": Vector2(540, 100), "rocks": [] },
	{ "start": Vector2(70, 210), "target": Vector2(565, 210), "rocks": [[250, 150, 26, 0, 20], [335, 290, 32, 0, -24], [440, 190, 22, 0, 28]] },
	{ "start": Vector2(80, 80), "target": Vector2(555, 320), "rocks": [[200, 200, 30, 14, 10], [320, 120, 24, -10, 20], [385, 300, 34, 8, -16], [470, 215, 20, -18, -8], [265, 330, 22, 12, -12]] },
]
var stage := 0
var pos := Vector2.ZERO
var vel := Vector2.ZERO
var rocks := []
var target := Vector2.ZERO
var hold := 0.0
var clock := 0.0
var penalty := 0.0
var flash := 0.0
var thrust := Vector2.ZERO

const K_STAGES := [
	{ "start": Vector2(70, 330), "target": Vector2(300, 110), "rocks": [[170, 230, 26, 0, 0], [250, 300, 20, 0, 0]] },
	{ "start": Vector2(300, 110), "target": Vector2(560, 300), "rocks": [[400, 150, 30, 0, 0], [450, 270, 22, 0, 0], [520, 180, 18, 0, 16]] },
	{ "start": Vector2(560, 300), "target": Vector2(110, 90), "rocks": [[430, 200, 28, 0, 0], [300, 250, 24, 0, 0], [220, 130, 26, 0, 0], [340, 110, 16, 14, 0]] },
]
const H_STAGES := [
	{ "start": Vector2(60, 340), "target": Vector2(560, 90), "rocks": [[180, 300, 26, 6, -8], [300, 200, 34, -5, 4], [420, 150, 22, 0, 10], [240, 100, 18, 9, 3], [470, 290, 28, -7, -4]] },
	{ "start": Vector2(560, 90), "target": Vector2(320, 220), "rocks": [[440, 130, 20, -9, 6], [380, 260, 24, 6, -6], [250, 160, 28, 4, 8], [330, 110, 16, -6, 9]] },
	{ "start": Vector2(320, 220), "target": Vector2(70, 330), "rocks": [[230, 250, 26, 5, 7], [150, 200, 30, -4, 9], [250, 340, 20, 8, -5], [120, 280, 16, 10, 2], [60, 220, 22, 6, 6]] },
]
func _pst() -> Array:
	return K_STAGES if kind == "skiff" else (H_STAGES if kind == "shoals" else P_STAGES)
func _s_shoals() -> void:
	_s_pilot()
func _u_shoals(d: float) -> void:
	_u_pilot(d)
func _d_shoals(c: CanvasItem) -> void:
	_d_pilot(c)
func _s_skiff() -> void:
	_s_pilot()
func _u_skiff(d: float) -> void:
	_u_pilot(d)
func _d_skiff(c: CanvasItem) -> void:
	_d_pilot(c)

func _s_land() -> void:
	_s_pilot()

func _u_land(d: float) -> void:
	_u_pilot(d)

func _d_land(c: CanvasItem) -> void:
	_d_pilot(c)

func _s_pilot() -> void:
	stage = 0
	clock = 0.0
	penalty = 0.0
	_p_load()

func _p_load() -> void:
	var s: Dictionary = _pst()[stage]
	pos = s["start"]
	vel = Vector2.ZERO
	target = s["target"]
	rocks = []
	for r in s["rocks"]:
		rocks.append([Vector2(r[0], r[1]), float(r[2]) * (0.85 if _relaxed() else 1.0), Vector2(r[3], r[4]) * (0.6 if _relaxed() else 1.0)])
	hold = 0.0

func _u_pilot(d: float) -> void:
	thrust = Input.get_vector("left", "right", "up", "down")
	vel += thrust * 95.0 * d
	if Input.is_action_pressed("ok"):
		vel = vel.move_toward(Vector2.ZERO, 150.0 * d)
	vel *= (1.0 - 0.1 * d)
	pos += vel * d
	if pos.x < 14 or pos.x > 626:
		vel.x *= -0.4
		pos.x = clampf(pos.x, 14, 626)
	if pos.y < 38 or pos.y > 386:
		vel.y *= -0.4
		pos.y = clampf(pos.y, 38, 386)
	clock += d
	flash = maxf(0.0, flash - d)
	for r in rocks:
		r[0] += r[2] * d
		if r[0].y < 50 or r[0].y > 370:
			r[2].y *= -1
		if r[0].x < 120 or r[0].x > 520:
			r[2].x *= -1
		if pos.distance_to(r[0]) < r[1] + 11.0:
			vel = (pos - r[0]).normalized() * 75.0
			pos = r[0] + (pos - r[0]).normalized() * (r[1] + 12.0)
			penalty += 1.5 if _relaxed() else 3.0
			struggle += 1
			flash = 0.4 if main._c("flash") == 1 else 0.0
			main._sfx("back", -6)
	if pos.distance_to(target) < 16.0 and vel.length() < 20.0:
		hold += d
		if hold > 0.8:
			main._sfx("mission", -8)
			stage += 1
			if stage >= _pst().size():
				var total := clock + penalty
				result = int(total)
				if kind == "skiff" or kind == "shoals":
					result = maxi(1, 100 - int(total))
				var grade := "Excellent" if total < 50 else ("Good" if total < 80 else "Completed")
				summary = "Flight: %s. %d seconds, including %d seconds of penalties for collisions." % [grade, int(total), int(penalty)]
				if kind == "shoals":
					summary = "The Shoals: %d seconds, including %d seconds of ice and rock." % [int(total), int(penalty)]
				if kind == "skiff":
					summary = "The Canyon Run: %d seconds, including %d for arguing with rocks." % [int(total), int(penalty)]
				done = true
			else:
				_p_load()
	else:
		hold = 0.0

func _d_pilot(c: CanvasItem) -> void:
	var sk: bool = kind == "skiff"
	if sk:
		for gx in 3:
			for gy in 2:
				c.draw_texture_rect(main._img("ground/canyon_sand.jpg"), Rect2(gx * 256, gy * 256, 256, 256), false, Color(1.0, 0.93, 0.86))
		# blown sand, and the gate with its bunting
		for i in 10:
			var sx := fposmod(i * 97.0 + (0.0 if main.fx_off else t * (30.0 + i * 5.0)), 760.0) - 60.0
			var sy := 40.0 + fposmod(i * 61.0, 340.0)
			c.draw_line(Vector2(sx, sy), Vector2(sx + 34.0 + i * 3.0, sy + 3.0), Color(1.0, 0.86, 0.62, 0.22), 1.5)
		for side in [-24.0, 24.0]:
			c.draw_line(target + Vector2(side, 22), target + Vector2(side, -18), Color("7a3a22"), 5.0)
			c.draw_line(target + Vector2(side - 1, 22), target + Vector2(side - 1, -18), Color("e8b26a"), 1.5)
			c.draw_circle(target + Vector2(side, -20), 3.5, Color("f2c14e"))
		for k in 6:
			var fx := -20.0 + k * 8.0
			var fy := -18.0 + 5.0 * sin((k + 0.5) / 6.0 * PI)
			c.draw_colored_polygon(PackedVector2Array([target + Vector2(fx - 4, fy), target + Vector2(fx + 4, fy), target + Vector2(fx + sin(t * 4.0 + k) * 1.5, fy + 9)]), [Color("e2563b"), Color("f2c14e"), Color("3fb5a8")][k % 3])
	else:
		c.draw_texture_rect(main._img("ground/starfield.jpg"), Rect2(0, 0, 640, 400), true)
		if kind == "shoals":
			if stage != 1:
				c.draw_texture_rect(main._img("spr/buoy.png"), Rect2(target.x - 12, target.y - 12, 24, 24), false)
			else:
				c.draw_texture_rect(main._img("spr/fly_drifter.png"), Rect2(target.x - 30, target.y - 62, 60, 45), false)
		else:
			c.draw_texture_rect(main._img("spr/dock_ring_c.png"), Rect2(target.x - 30, target.y - 30, 60, 60), false)
	var near := pos.distance_to(target) < 16.0
	c.draw_arc(target, 22.0, 0, TAU, 40, C_GOOD if near else C_AQUA, 2.0)
	c.draw_arc(target, 16.0 + sin(t * 3.0) * 2.0, 0, TAU, 40, Color(C_AQUA, 0.4), 1.0)
	if hold > 0.0:
		c.draw_arc(target, 26.0, -PI / 2, -PI / 2 + TAU * hold / 0.8, 40, C_GOOD, 3.0)
	var ri := 0
	for r in rocks:
		ri += 1
		if not sk:
			var names := ["asteroid_a", "ice_chunk_a", "asteroid_b", "asteroid_c", "ice_chunk_b", "asteroid_d"] if kind == "shoals" else ["asteroid_a", "asteroid_b", "asteroid_c", "asteroid_d"]
			var rr: float = r[1] * 1.18
			c.draw_texture_rect(main._img("spr/%s.png" % names[ri % names.size()]), Rect2(r[0].x - rr, r[0].y - rr, rr * 2.0, rr * 2.0), false)
			continue
		# round shadow the size of what you would actually hit
		c.draw_circle(r[0] + Vector2(3, 4), r[1], Color(0.32, 0.14, 0.08, 0.32))
		var rw: float = r[1] * 2.35
		c.draw_texture_rect_region(main._img("spr/canyon_rock_a.png"), Rect2(r[0].x - rw / 2.0, r[0].y - rw * 0.36, rw, rw * 0.72), Rect2(0, 93, 240, 127))
	if thrust.length() > 0.2:
		for i in 3:
			c.draw_circle(pos - thrust.normalized() * (14.0 + i * 5.0) + Vector2(randf() - 0.5, randf() - 0.5) * 3.0, 3.0 - i * 0.8, Color(1.0, 0.86, 0.62, 0.7 - i * 0.2) if sk else Color(0.6, 0.95, 1.0, 0.7 - i * 0.2))
	var tex: Texture2D = main._img("spr/sand_skiff.png" if sk else "spr/fly_wren.png")
	c.draw_texture_rect(tex, Rect2(pos.x - 13, pos.y - 20, 26, 35) if sk else Rect2(pos.x - 15, pos.y - 17, 30, 33), false, Color(1, 0.6, 0.6) if flash > 0 else Color.WHITE)
	var sp := vel.length()
	_hud(c, ("Gate %d of %d      Speed %d" if sk else "Dock %d of %d      Speed %d") % [stage + 1, _pst().size(), int(sp)], "Time %d  (+%d)" % [int(clock), int(penalty)])
	c.draw_rect(Rect2(250, 8, 60, 8), Color(1, 1, 1, 0.15))
	c.draw_rect(Rect2(250, 8, clampf(sp / 120.0, 0, 1) * 60, 8), C_GOOD if sp < 20 else (C_AQUA if sp < 60 else C_BAD))
	if main._c("cb") == 1:
		main._txt(c, Vector2(316, 17), "slow enough" if sp < 20 else ("fast" if sp >= 60 else ""), 11, C_TEXT)
	var x := 380.0
	x += main._btn(c, Vector2(x, 386), "A", "Brake")
	main._txt(c, Vector2(x, 391), _steer_word() + (": lean" if sk else ": thrust"), 13, C_INK if sk else C_DIM)


const W_PANELS := [Vector2(140, 130), Vector2(490, 160), Vector2(310, 92)]
const W_LOCK := Vector2(320, 318)
var prop := 100.0
var fixed := [false, false, false]
var rep_i := -1
var rep_hits := 0
var rep_zone := 0.5
var tows := 0
var rep_msg := 0.0

func _s_walk() -> void:
	pos = W_LOCK + Vector2(0, -20)
	vel = Vector2.ZERO
	prop = 100.0
	fixed = [false, false, false]
	rep_i = -1
	tows = 0
	clock = 0.0

func _needle() -> float:
	return pingpong(t * (0.9 + 0.25 * rep_hits) * (0.75 if _relaxed() else 1.0), 1.0)

func _u_walk(d: float) -> void:
	clock += d
	rep_msg = maxf(0.0, rep_msg - d)
	if rep_i >= 0:
		vel = Vector2.ZERO
		if main._just("ok"):
			var w := (0.24 - 0.05 * fixed.count(true)) * (1.5 if _relaxed() else 1.0)
			if absf(_needle() - rep_zone) < w / 2.0:
				rep_hits += 1
				main._sfx("ok", -6)
				rep_zone = randf_range(0.2, 0.8)
				if rep_hits >= 2:
					fixed[rep_i] = true
					rep_i = -1
					main._sfx("mission", -8)
			else:
				main._sfx("back", -6)
				struggle += 1
				rep_msg = 0.6
				rep_zone = randf_range(0.2, 0.8)
		return
	thrust = Input.get_vector("left", "right", "up", "down")
	if prop > 0.0:
		vel += thrust * 62.0 * d
		prop -= thrust.length() * (5.5 if _relaxed() else 9.0) * d
		if Input.is_action_pressed("back"):
			vel = vel.move_toward(Vector2.ZERO, 90.0 * d)
			prop -= (8.0 if _relaxed() else 13.0) * d
	pos += vel * d
	if pos.x < 20 or pos.x > 620:
		vel.x *= -0.5
		pos.x = clampf(pos.x, 20, 620)
	if pos.y < 44 or pos.y > 380:
		vel.y *= -0.5
		pos.y = clampf(pos.y, 44, 380)
	var off := pos - W_LOCK
	if off.length() > 330.0:
		vel -= off.normalized() * 140.0 * d
	if prop <= 0.0 and vel.length() < 6.0 or prop <= -1.0:
		pos = W_LOCK + Vector2(0, -20)
		vel = Vector2.ZERO
		prop = 50.0
		tows += 1
		struggle += 2
		main._sfx("door", -8)
	for i in 3:
		if not fixed[i] and pos.distance_to(W_PANELS[i]) < 24.0 and vel.length() < 38.0 and main._just("ok"):
			rep_i = i
			rep_hits = 0
			rep_zone = randf_range(0.25, 0.75)
			main._sfx("scan", -8)
	if fixed.count(true) == 3 and pos.distance_to(W_LOCK) < 26.0 and vel.length() < 45.0:
		result = int(prop)
		var grade := "Excellent" if (tows == 0 and prop > 40) else ("Good" if tows == 0 else "Completed")
		summary = "Spacewalk: %s. %d%% propellant left, %d seconds, towed back %d time%s." % [grade, int(prop), int(clock), tows, "" if tows == 1 else "s"]
		if kind == "dive":
			summary = "Descent: %s. %d%% air left, %d seconds, hauled back to the bell %d time%s." % [grade, int(prop), int(clock), tows, "" if tows == 1 else "s"]
		done = true

func _d_walk(c: CanvasItem) -> void:
	var dv: bool = kind == "dive"
	if dv:
		main._scene(c, "first_descent", 0.45)
	else:
		c.draw_texture_rect(main._img("ground/starfield.jpg"), Rect2(0, 0, 640, 400), true)
		var hull := Rect2(50, 56, 540, 300)
		for ix in 5:
			for iy in 3:
				c.draw_texture_rect(main._img("ground/hull_cream.jpg"), Rect2(50 + ix * 108, 56 + iy * 100, 108, 100), false, Color(0.86, 0.85, 0.9))
		c.draw_rect(hull, Color("d8b877"), false, 2.0)
		c.draw_texture_rect(main._img("spr/hull_antenna.png"), Rect2(520, 250, 44, 66), false, Color(0.8, 0.82, 0.88))
	if dv:
		c.draw_rect(Rect2(W_LOCK.x - 22, W_LOCK.y - 14, 44, 30), Color("172136"))
	else:
		c.draw_texture_rect(main._img("spr/hull_hatch.png"), Rect2(W_LOCK.x - 24, W_LOCK.y - 22, 48, 48), false)
	c.draw_rect(Rect2(W_LOCK.x - 22, W_LOCK.y - 14, 44, 30), C_AQUA if fixed.count(true) == 3 else Color("4b5984"), false, 2.0)
	main._ctxt(c, W_LOCK.y + 30, "BELL" if dv else "AIRLOCK", 10, C_DIM, W_LOCK.x - 40, 80)
	for i in 3:
		var p: Vector2 = W_PANELS[i]
		if dv:
			# a brass recorder on its weighted foot, with a lamp and two reels
			c.draw_rect(Rect2(p.x - 18, p.y - 14, 36, 28), Color("6d5230"))
			c.draw_rect(Rect2(p.x - 16, p.y - 12, 32, 22), Color("c39a55"))
			c.draw_rect(Rect2(p.x - 13, p.y - 9, 26, 12), Color("16323c"))
			for e in [-6.0, 6.0]:
				c.draw_circle(p + Vector2(e, -3), 4.5, Color("e8d3a0"))
				c.draw_line(p + Vector2(e, -3) + Vector2.from_angle(t * 2.0) * 4.0, p + Vector2(e, -3) - Vector2.from_angle(t * 2.0) * 4.0, Color("6d5230"), 1.0)
			c.draw_circle(p + Vector2(0, 7), 2.2, C_GOOD if fixed[i] else Color(C_BAD, 0.5 + 0.5 * sin(t * 5.0)))
		else:
			c.draw_texture_rect(main._img("spr/hull_panel_ok.png" if fixed[i] else "spr/hull_panel_damaged.png"), Rect2(p.x - 20, p.y - 20, 40, 40), false)
		c.draw_rect(Rect2(p.x - 18, p.y - 14, 36, 28), C_GOOD if fixed[i] else C_BAD, false, 2.0)
		if main._c("cb") == 1:
			main._ctxt(c, p.y - 20, "sealed" if fixed[i] else "open", 11, C_TEXT, p.x - 40, 80)
		if not fixed[i]:
			for k in 3:
				var a := t * 7.0 + k * 2.1 + i
				c.draw_circle(p + Vector2(cos(a) * 9.0, sin(a * 1.3) * 7.0), 1.5, Color(1, 0.8, 0.4, 0.5 + 0.5 * sin(a * 3.0)))
			if rep_i < 0 and pos.distance_to(p) < 24.0:
				main._btn(c, p + Vector2(-20, -26), "A", ("Read" if dv else "Repair") if vel.length() < 38.0 else "Too fast")
	c.draw_line(W_LOCK, pos, Color(0.9, 0.85, 0.6, 0.5), 1.0)
	if rep_i < 0 and thrust.length() > 0.2 and prop > 0:
		c.draw_circle(pos - thrust.normalized() * 14.0, 3.0, Color(0.8, 0.95, 1.0, 0.7))
	c.draw_texture_rect_region(main._char(main._suit_sheet()), Rect2(pos.x - 20, pos.y - 28, 40, 40), Rect2(0, 0, 96, 96))
	_hud(c, ("Recorders read %d of 3      Speed %d" if dv else "Panels repaired %d of 3      Speed %d") % [fixed.count(true), int(vel.length())], ("Air %d%%" if dv else "Propellant %d%%") % int(maxf(prop, 0)))
	c.draw_rect(Rect2(250, 8, 80, 8), Color(1, 1, 1, 0.15))
	c.draw_rect(Rect2(250, 8, clampf(prop / 100.0, 0, 1) * 80, 8), C_GOOD if prop > 30 else C_BAD)
	if main._c("cb") == 1 and prop <= 30:
		main._txt(c, Vector2(336, 17), "LOW", 11, C_TEXT)
	if rep_i >= 0:
		var bar := Rect2(170, 330, 300, 22)
		main._panel(c, bar.grow(8))
		c.draw_rect(bar, Color(1, 1, 1, 0.1))
		var w := (0.24 - 0.05 * fixed.count(true)) * 300.0 * (1.5 if _relaxed() else 1.0)
		c.draw_rect(Rect2(bar.position.x + rep_zone * 300.0 - w / 2, bar.position.y, w, 22), Color(C_GOOD, 0.75))
		c.draw_rect(Rect2(bar.position.x + _needle() * 300.0 - 1.5, bar.position.y - 4, 3, 30), C_TEXT)
		main._ctxt(c, 322, ("Reading %d of 2%s" if dv else "Seal %d of 2%s") % [rep_hits + 1, "   (missed)" if rep_msg > 0 else ""], 12, C_AQUA)
	else:
		var x := 300.0
		if main.kb_mode:
			main._txt(c, Vector2(x, 391), "Hold X: brake", 13, C_TEXT)
			x += 110.0
		else:
			x += main._btn(c, Vector2(x, 386), "B", "Brake")
		main._txt(c, Vector2(x, 391), _steer_word() + ": puff thrusters", 13, C_DIM)
		if fixed.count(true) == 3:
			main._ctxt(c, 48, "All panels sealed. Return to the airlock.", 13, C_GOOD)



const D_ROUNDS := [
	["An empty plate is the oldest thank-you there is. To leave food is to tell your host their work was not worth finishing.", [
		["Oldest where? On how many worlds have you checked?", 2, 0, "...Fewer than I implied. Go on."],
		["On Tessaly Station an empty bowl is an insult. It says the host was stingy.", 1, 0, "One station. Noted. One example is a start, not a case."],
		["Gratitude lives in the intention, not the crockery.", 1, 0, "Pretty. Hosts cannot see intentions. They can see plates."],
		["That's just your opinion.", -1, 0, "It is. That is how debates begin. Try answering it."]]],
	["Then learn each host's custom and follow it. Finish where finishing is polite. The principle stands: do as the host expects.", [
		["That's a different claim. You've stopped defending 'always'.", 2, 0, "Caught. Yes. I moved, and hoped you wouldn't notice."],
		["And if what the host expects would make me ill?", 1, 0, "Then we have a harder question, which I notice you have not answered either."],
		["That's fair. Where I know the custom, I should follow it.", 0, 1, "Good. You gave up nothing true and the room trusts you more."],
		["Rules are made to be broken.", -1, 0, "By people who have understood them first. You have not shown that yet."]]],
	["A guest who refuses food puts their own comfort above their host's dignity. Is your stomach worth more than their honour?", [
		["That's a false choice. I can honour them by saying why, and asking what would.", 2, 0, "Yes. There were never only two doors. Well seen."],
		["Half the Service's medical evacuations begin with a polite ambassador and an unfamiliar plate.", 1, 0, "The room laughed. Laughter is not a refutation, but I'll allow it."],
		["Sometimes, yes. A little discomfort is a fair price for their dignity.", 0, 1, "An honest answer. It will make your next point land harder."],
		["My stomach is none of your business.", -1, 0, "It is the entire subject of the motion."]]],
	["And when you cannot explain? No shared language. Forty people watching. The dish is in front of you.", [
		["Then I eat what I safely can, get some of it wrong, and apologise afterwards. There's no clean answer.", 2, 1, "Good. Most candidates invent a clean answer. There isn't one."],
		["Then 'always finish' still fails. It has only become harder to avoid.", 1, 0, "True, and a little too comfortable. You answered the motion, not the moment."],
		["That's what a survey unit is for. Scan first, eat second.", 1, 0, "Practical. Until the day the unit is in orbit and you are not."],
		["That would never happen.", -1, 0, "It happens on roughly one posting in three."]]],
	["So your position is that there is no rule at all. How convenient.", [
		["No. My rule is: ask first; when you can't, do the least harm and own it. That's harder than 'always'.", 2, 0, "It is. And that is why it is the better rule."],
		["Is 'always' a rule, or a way to stop thinking?", 1, 0, "A sharp question. I'd have liked your answer to it as well."],
		["It's less tidy than yours. I'd rather be untidy and right.", 1, 1, "Hm. I can't argue with the untidiness."],
		["At least I'm not wrong.", -1, 0, "That remains to be shown, and that sentence did not show it."]]],
]
const G_ROUNDS := [
	["The ground was never registered. Nine hundred years, and not one signature. I registered it. Where is the wrong?", [
		["The Ledger stands on a lectern two paces high and must be signed 'unassisted'. They couldn't reach the pen.", 2, 0, "A fact, and I can't deny it. I have seen the lectern."],
		["Living somewhere for nine hundred years is a kind of signature.", 1, 0, "Poetic. The Rulebook has no entry under 'kind of'."],
		["It was unregistered. That part is true.", 0, 1, "Thank you. It's rare to be granted the true part."],
		["You're a thief.", -1, 0, "I am a claimant. Thieves don't file in triplicate."]]],
	["The rules are the same for everyone. One counter, one skiff, one table. What could be fairer than that?", [
		["The same step isn't the same climb. A rule can treat everyone alike and still only let some through.", 2, 0, "...Yes. I have known that for some time. It is how I chose this canyon."],
		["Then you won't object if the next counter is forty centimetres high. For everyone.", 1, 0, "The stands enjoyed that rather more than I did."],
		["Equal rules matter. I wouldn't want a Fair without them.", 0, 1, "Nor would I. We agree on more than this crowd would like."],
		["Rules are only words.", -1, 0, "On this world, Ambassador, words are all that stands between a quarrel and a war."]]],
	["I have offered them wages and their doors. Nobody is harmed. Who here is worse off if I win?", [
		["They'd keep the doors and lose the right to say whose doors they are. That is the harm.", 2, 0, "That is... precisely what a title is. Well put."],
		["Ask them. They are at your knee. You haven't once looked down.", 1, 1, "...I have now. I take the point."],
		["The wages are fair. I'll say that for the offer.", 0, 1, "They are. I do not cheat on wages. It is bad for the valves."],
		["Everyone. Somehow.", -1, 0, "'Somehow' is not an argument. It is a weather report."]]],
	["Then change the rule, if you can. Until somebody does, the law is the law, and I am inside it.", [
		["You are. So the question isn't whether you broke the law. It's what kind of Fair this law makes.", 2, 0, "That is a question for them, not for me. And I notice they are listening."],
		["Who lit this tent, Factor? Who strung it? Whose water is everybody here drinking?", 2, 0, "The stands are answering for me. I had hoped they wouldn't."],
		["That's true. You have been inside the law the whole time.", 0, 1, "I have. Thank you for saying so in front of sixty thousand."],
		["The law is wrong, so it doesn't count.", -1, 0, "Then nothing counts, and I'll have the canyon by lunchtime."]]],
]
const F_ROUNDS := [
	["The Meridian reaches every world before us, and leaves a bill. One ship cannot be everywhere. Fifty can. Where is the flaw?", [
		["Fifty ships arrive fifty times as fast. Nothing in your motion makes them listen fifty times as well.", 2, 0, "...No. It doesn't. That would need a second motion."],
		["Being first is not the same as being wanted.", 1, 0, "A slogan. Though I notice I can't put a number against it."],
		["You're right that one ship is too few. I have felt it.", 0, 1, "Thank you. Then we differ only on the cure."],
		["The Meridian isn't our concern.", -1, 0, "It is the concern of every world it reaches. You, of all people, know that."]], "Delegate Voss", "delegate_voss"],
	["We went to Asterion to help, and Asterion fell. Two hundred years of atonement, and still we go out. When does a people learn?", [
		["Asterion asked us to leave, and we stayed. The lesson is to leave when asked. Not never to come.", 2, 0, "...That is a narrower lesson than mine. It may be the truer one."],
		["Some of the worlds that wrote to us would have had nobody.", 1, 0, "Yes. And some would have been better with nobody. You cannot tell me which in advance."],
		["I can't promise that we've learned. I can only tell you what I did.", 0, 1, "That is the first honest sentence spoken in this chamber today."],
		["That was two hundred years ago.", -1, 0, "It was. I had hoped that would make us wiser, and not merely later."]], "Delegate Tanaka", "delegate_tanaka"],
	["Then train them well, and send them. If the fault is in the listening, teach listening. You learned it. So can fifty more.", [
		["I learned it by being alone with it. Fifty with a fleet behind them never will be.", 2, 0, "You are saying the weakness is the method. That is... inconvenient."],
		["I had a year, a robot, and a great deal of luck.", 1, 0, "Modest. Not an argument. But I'll grant you the luck."],
		["They could learn. I would want to teach them myself.", 0, 1, "Then I shall hold you to that, whichever way this goes."],
		["Nobody can be taught this.", -1, 0, "Then what, precisely, is the Academy on that hill for?"]], "Delegate Voss", "delegate_voss"],
	["And if we stay home, and the worlds still call? I have thought about it. We let the call go unanswered. It is terrible. It is also the only help that has never once done harm.", [
		["It is the only help we never have to look at. That isn't the same as doing no harm.", 2, 0, "...No. It is not. I have been careful, all these years, not to look at that."],
		["The Meridian will answer instead, and send the bill.", 1, 0, "Yes. And the bill, at least, is honest about what it is."],
		["You may be right. I haven't an answer that would satisfy you.", 0, 1, "I did not ask to be satisfied. Thank you for not pretending."],
		["Staying home is cowardice.", -1, 0, "At my age one learns that some of it is. Not all."]], "Delegate Tanaka", "delegate_tanaka"],
]
func _s_fdebate() -> void:
	_s_debate()
func _u_fdebate(d: float) -> void:
	_u_debate(d)
func _d_fdebate(c: CanvasItem) -> void:
	_d_debate(c)
var dr: Array = D_ROUNDS
func _s_gdebate() -> void:
	_s_debate()
func _u_gdebate(d: float) -> void:
	_u_debate(d)
func _d_gdebate(c: CanvasItem) -> void:
	_d_debate(c)
var d_round := 0
var d_sel := 0
var d_ground := 0
var d_cred := 0
var d_reply := ""
var d_last := 0

var d_opts := []

func _s_debate() -> void:
	d_opts = []
	dr = G_ROUNDS if kind == "gdebate" else (F_ROUNDS if kind == "fdebate" else D_ROUNDS)
	for r in dr:
		var o: Array = r[1].duplicate()
		o.shuffle()
		d_opts.append(o)
	d_round = 0
	d_sel = 0
	d_ground = 0
	d_cred = 0
	d_reply = ""

func _u_debate(_d: float) -> void:
	if d_reply != "":
		if main._just("ok"):
			d_reply = ""
			d_round += 1
			d_sel = 0
			if d_round >= dr.size():
				var total := d_ground + mini(d_cred, 2)
				result = total
				var grade := "You carried the room" if total >= 7 else ("You held your ground" if total >= 4 else "You lost the room")
				summary = "Debate: %s. Ground %d, credibility %d." % [grade, d_ground, d_cred]
				done = true
		return
	var n: int = d_opts[d_round].size()
	if main._just("down"):
		d_sel = (d_sel + 1) % n
		main._sfx("move", -12)
	if main._just("up"):
		d_sel = (d_sel + n - 1) % n
		main._sfx("move", -12)
	if main._just("ok"):
		var o: Array = d_opts[d_round][d_sel]
		d_ground += o[1]
		d_cred += o[2]
		d_last = o[1]
		d_reply = o[3]
		main._sfx("ok" if o[1] > 0 or o[2] > 0 else "back", -6)
		if not (o[1] > 0 or o[2] > 0):
			struggle += 1

func _d_debate(c: CanvasItem) -> void:
	var gd: bool = kind == "gdebate"
	var fd: bool = kind == "fdebate"
	var rd: Array = dr[mini(d_round, dr.size() - 1)]
	main._scene(c, "assembly_in_session" if fd else ("opening_parade" if gd else "space_transit"), 0.72 if gd or fd else 0.6)
	main._ctxt(c, 30, "Question: what becomes of the Outreach Service" if fd else ("Motion: the canyon wall is unregistered ground, and may be claimed" if gd else "Motion: a guest must always finish what is on their plate"), 14, C_TEXT if gd or fd else C_DIM)

	var bar := Rect2(140, 44, 360, 10)
	c.draw_rect(bar, Color(1, 1, 1, 0.12))
	c.draw_rect(Rect2(bar.position.x + 180 - 1, bar.position.y - 3, 2, 16), C_DIM)
	var gx := clampf(180.0 + d_ground * 18.0, 0, 360)
	c.draw_rect(Rect2(bar.position.x + minf(180, gx), bar.position.y, absf(gx - 180), 10), C_GOOD if d_ground >= 0 else C_BAD)
	c.draw_circle(Vector2(bar.position.x + gx, bar.position.y + 5), 6.0, C_TEXT)
	main._txt(c, Vector2(86, 54), str(rd[2]).split(" ")[1] if fd else ("Vesh" if gd else "Odile"), 12, C_DIM)
	main._txt(c, Vector2(508, 54), "You", 12, C_DIM)
	main._txt(c, Vector2(508, 72), "Credibility " + "+".repeat(d_cred), 12, C_LAV)
	c.draw_texture_rect(main._face(str(rd[3]) if fd else ("rival" if gd else "odile")), Rect2(40, 84, 110, 110), false)
	c.draw_rect(Rect2(40, 84, 110, 110), Color("4b5984"), false, 1.5)
	main._panel(c, Rect2(164, 84, 436, 110))
	main._txt(c, Vector2(178, 104), str(rd[2]) if fd else ("Factor Vesh" if gd else "Instructor Odile"), 13, C_AQUA)
	var line: String = d_reply if d_reply != "" else dr[d_round][0]
	main._wrap(c, Vector2(178, 124), 410, line, 14, C_TEXT)
	if d_reply != "":
		var verdict := "Strong point" if d_last >= 2 else ("Fair point" if d_last == 1 else ("Conceded honestly" if d_last == 0 else "Dodged"))
		main._ctxt(c, 226, verdict, 15, C_GOOD if d_last > 0 else (C_LAV if d_last == 0 else C_BAD))
		main._btn(c, Vector2(290, 260), "A", "Continue")
	else:
		var opts: Array = d_opts[d_round]
		main._panel(c, Rect2(40, 206, 560, opts.size() * 40 + 12))
		for i in opts.size():
			var y := 212.0 + i * 40
			if i == d_sel:
				c.draw_rect(Rect2(44, y, 552, 38), Color(C_AQUA, 0.16))
			main._wrap(c, Vector2(58, y + 16), 530, opts[i][0], 13, C_TEXT if i == d_sel else C_DIM)
		main._ctxt(c, 392, "Round %d of %d" % [d_round + 1, dr.size()], 12, C_DIM)



const T_PUZZLES := [
	{ "ex": [[[1, 2], "Water flows."], [[1, 3], "Water sleeps."], [[4, 2], "Time flows."]],
	 "q": [4, 3], "opts": ["Time sleeps.", "Water flows.", "Time flows.", "Sleep flows."], "a": 0,
	 "why": "The first mark is the thing, the second is what it does." },
	{ "ex": [[[1, 2], "Water flows."], [[5, 1, 2], "Water does not flow."], [[6, 3], "The child sleeps."]],
	 "q": [5, 6, 3], "opts": ["The child sleeps.", "The child does not sleep.", "Water does not sleep.", "The child does not flow."], "a": 1,
	 "why": "One mark at the front turns the whole sentence into 'not'." },
	{ "ex": [[[6, 7, 1], "The child drinks water."], [[6, 6, 3], "The children sleep."], [[5, 6, 3], "The child does not sleep."]],
	 "q": [5, 6, 6, 7, 1], "opts": ["The child does not drink water.", "The children drink water.", "The children do not drink water.", "The children do not sleep."], "a": 2,
	 "why": "A doubled mark means more than one, and 'not' still leads." },
	{ "ex": [[[8, 7, 1], "The guest drinks water."], [[8, 3], "The stranger sleeps."], [[6, 2], "The child leaves."], [[1, 2], "Water flows."]],
	 "q": [5, 8, 8, 2], "opts": ["The strangers do not flow.", "The guest does not leave.", "The guests do not leave.", "The children do not leave."], "a": 2,
	 "why": "One mark means both 'guest' and 'stranger', and one means both 'flow' and 'leave'. The same word can carry two meanings; the sentence around it tells you which. Here, people can't flow." },
]
var q_i := 0
var q_sel := 0
var q_tries := 0
var q_first := 0
var q_state := ""

var q_order := [0, 1, 2, 3]
var tp: Array = T_PUZZLES
const S1_PUZZLES := [
	{ "ex": [[[11, 12], "We hear."], [[13, 14], "The small one sings."]],
	 "q": [11, 14], "opts": ["We sing.", "We hear.", "The small one hears.", "The small one sings."], "a": 0,
	 "why": "First who, then what they do. It is a very plain grammar. It wants to be understood." },
	{ "ex": [[[13, 14], "The small one sings."], [[13, 13, 14], "The small ones sing."], [[11, 12, 13], "We hear the small one."]],
	 "q": [11, 12, 13, 13], "opts": ["We hear the small one.", "The small ones hear us.", "We hear the small ones.", "The small ones sing."], "a": 2,
	 "why": "A doubled mark is more than one. It has noticed there are several of them." },
	{ "ex": [[[13, 13, 14], "The small ones sing."], [[13, 13, 14, 16], "Do the small ones sing?"], [[11, 17], "We are afraid."]],
	 "q": [13, 13, 17, 16], "opts": ["The small ones are afraid.", "Are the small ones afraid?", "Are we afraid?", "Do the small ones sing?"], "a": 1,
	 "why": "The last mark rises. It turns the whole phrase into a question." },
]
const S2_PUZZLES := [
	{ "ex": [[[11, 23], "We are quiet."], [[21, 14], "The gardeners sing."], [[11, 14], "We sing."]],
	 "q": [21, 23], "opts": ["The gardeners sing.", "We are quiet.", "The gardeners are quiet.", "We are the gardeners."], "a": 2,
	 "why": "A new word, for someone who is neither 'we' nor 'the small ones'." },
	{ "ex": [[[21, 25], "The gardeners come."], [[24, 11, 14], "We do not sing."], [[21, 23], "The gardeners are quiet."]],
	 "q": [24, 21, 25], "opts": ["The gardeners do not sing.", "We do not come.", "The gardeners come.", "The gardeners do not come."], "a": 3,
	 "why": "The mark at the front is 'not'. It sang that phrase more slowly than the others." },
	{ "ex": [[[26, 14], "You sing."], [[13, 13, 17, 16], "Are the small ones afraid?"], [[21, 23], "The gardeners are quiet."]],
	 "q": [26, 21, 16], "opts": ["You are the gardeners.", "Are the gardeners quiet?", "Are you the gardeners?", "Do you sing?"], "a": 2,
	 "why": "No doing-word at all: 'you', 'gardeners', and the rising mark. It is asking who you are." },
]
const L_PUZZLES := [
	{ "ex": [[[41], "Bao, crossing the camp with the bowl."], [[41, 42], "Bao, walking past the ringed garden."], [[43], "The old silver one, arriving."]],
	 "q": [43, 42], "opts": ["The old one, at the garden.", "Bao, at the garden.", "The old one and Bao.", "The garden is old."], "a": 0,
	 "why": "A sign for a who and a sign for a where. They can be put together in ways nobody showed them." },
	{ "ex": [[[41, 42], "Bao, at the garden."], [[41, 44], "Flashed at the mess window. Bao is across camp."], [[43, 42], "The old one, at the garden."]],
	 "q": [43, 44], "opts": ["The old one, at the window.", "The old one: not here.", "Bao: not here.", "The old one wants fruit."], "a": 1,
	 "why": "The window was a coincidence. The sign goes wherever somebody is missing." },
	{ "ex": [[[45, 42], "Two years ago: another silver one, alive, at the garden."], [[43, 44], "The old one: not here."]],
	 "q": [45, 44], "opts": ["That one is at the stones.", "The stones are not here.", "That one: not here.", "Come to the garden."], "a": 2,
	 "why": "This is seen only at the heap of stones, at dusk. They are saying it of someone who died." },
]
const V_PUZZLES := [
	{ "ex": [[[51, 52], "We tend. (Beside it: a hand over a seedling.)"], [[51, 54], "We listen. (A figure, sitting, head tilted.)"], [[52, 53], "Tending, too much. (A seedling bent under a hand.)"]],
	 "q": [51, 52, 53], "opts": ["We tended too much.", "We listen too much.", "We tend.", "Too much listening."], "a": 0,
	 "why": "They carved the bent seedling very carefully. They wanted that picture understood." },
	{ "ex": [[[51, 54], "We listen."], [[55, 52], "Now: tending. (A sun, directly overhead.)"], [[56, 52], "No tending. (An open, empty hand.)"]],
	 "q": [55, 51, 54], "opts": ["We tend now.", "Now we listen.", "We do not listen.", "Listen to us now."], "a": 1,
	 "why": "'Now' comes first. Something changed, and this is the line that says what it changed to." },
	{ "ex": [[[56, 52], "No tending."], [[51, 57], "We come. (A small ship above a world.)"], [[55, 51, 54], "Now we listen."]],
	 "q": [51, 56, 57], "opts": ["We come now.", "Do not come.", "We do not come.", "We do not listen."], "a": 2,
	 "why": "Not 'we cannot'. 'We do not'. It was a decision, and they wrote it where it would be found." },
]
func _s_vault() -> void:
	_s_translate()
func _u_vault(d: float) -> void:
	_u_translate(d)
func _d_vault(c: CanvasItem) -> void:
	_d_translate(c)
func _s_lumen() -> void:
	_s_translate()
func _u_lumen(d: float) -> void:
	_u_translate(d)
func _d_lumen(c: CanvasItem) -> void:
	_d_translate(c)
func _s_song1() -> void:
	_s_translate()
func _u_song1(d: float) -> void:
	_u_translate(d)
func _d_song1(c: CanvasItem) -> void:
	_d_translate(c)
func _s_song2() -> void:
	_s_translate()
func _u_song2(d: float) -> void:
	_u_translate(d)
func _d_song2(c: CanvasItem) -> void:
	_d_translate(c)
func _s_dive() -> void:
	_s_walk()
func _u_dive(d: float) -> void:
	_u_walk(d)
func _d_dive(c: CanvasItem) -> void:
	_d_walk(c)

func _s_translate() -> void:
	tp = S1_PUZZLES if kind == "song1" else (S2_PUZZLES if kind == "song2" else (L_PUZZLES if kind == "lumen" else (V_PUZZLES if kind == "vault" else T_PUZZLES)))
	q_order.shuffle()
	q_i = 0
	q_sel = 0
	q_tries = 0
	q_first = 0
	q_state = ""

func _u_translate(_d: float) -> void:
	if q_state == "right":
		if main._just("ok"):
			q_i += 1
			q_sel = 0
			q_tries = 0
			q_state = ""
			q_order.shuffle()
			if q_i >= tp.size():
				result = q_first
				summary = "Translation: %d of %d solved on the first try." % [q_first, tp.size()]
				done = true
		return
	if main._just("down"):
		q_sel = (q_sel + 1) % 4
		main._sfx("move", -12)
	if main._just("up"):
		q_sel = (q_sel + 3) % 4
		main._sfx("move", -12)
	if main._just("ok"):
		if q_order[q_sel] == int(tp[q_i]["a"]):
			if q_tries == 0:
				q_first += 1
			q_state = "right"
			main._sfx("mission", -8)
		else:
			q_tries += 1
			struggle += 1
			q_state = "wrong"
			main._sfx("back", -6)

func _glyph(c: CanvasItem, id: int, p: Vector2, s: float, col: Color) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = id * 7919 + 13
	var n := 3 + rng.randi() % 2
	for i in n:
		var kind_i := rng.randi() % 3
		var a := Vector2(rng.randf(), rng.randf()) * s
		var b := Vector2(rng.randf(), rng.randf()) * s
		if kind_i == 0:
			c.draw_line(p + a, p + b, col, 2.0)
		elif kind_i == 1:
			c.draw_arc(p + Vector2(s, s) * 0.5, s * (0.25 + 0.2 * rng.randf()), rng.randf() * TAU, rng.randf() * TAU + PI, 12, col, 2.0)
		else:
			c.draw_circle(p + a, 2.2, col)
			c.draw_line(p + a, p + Vector2(a.x, b.y), col, 2.0)

func _sentence(c: CanvasItem, ids: Array, p: Vector2, s: float, col: Color) -> float:
	var x := p.x
	for id in ids:
		_glyph(c, int(id), Vector2(x, p.y), s, col)
		x += s + 8.0
	return x

func _d_translate(c: CanvasItem) -> void:
	main._scene(c, "singing_dock" if kind == "song1" else ("the_choir" if kind == "song2" else ("the_garden" if kind == "lumen" else ("vault_opens" if kind == "vault" else "space_transit"))), 0.65)
	var pz: Dictionary = tp[q_i]
	main._ctxt(c, 30, ("Translation %d of %d" if kind == "translate" else "Phrase %d of %d") % [q_i + 1, tp.size()], 14, C_DIM)
	main._panel(c, Rect2(40, 42, 560, 34 * pz["ex"].size() + 16))
	var y := 52.0
	for ex in pz["ex"]:
		_sentence(c, ex[0], Vector2(58, y), 22.0, C_AQUA)
		main._txt(c, Vector2(250, y + 17), ex[1], 14, C_TEXT)
		y += 34.0
	y += 22.0
	main._txt(c, Vector2(58, y + 20), "What does this say?", 13, C_DIM)
	_sentence(c, pz["q"], Vector2(250, y), 28.0, C_LAV)
	y += 44.0
	main._panel(c, Rect2(40, y, 560, 4 * 26 + 12))
	for i in 4:
		var oy := y + 6 + i * 26
		if i == q_sel:
			c.draw_rect(Rect2(44, oy, 552, 26), Color(C_AQUA, 0.16))
		main._txt(c, Vector2(60, oy + 18), pz["opts"][q_order[i]], 14, C_TEXT if i == q_sel else C_DIM)
	y += 4 * 26 + 22
	if q_state == "wrong":
		main._ctxt(c, y + 8, "Not that one. Look at the examples again.", 13, C_BAD)
	elif q_state == "right":
		main._wrap(c, Vector2(60, y + 6), 520, "Correct. " + pz["why"], 13, C_GOOD)
		main._btn(c, Vector2(290, 388), "A", "Next")



const C_STEPS := ["Chop the canyon-root", "Sear. Do not rush it", "Stir", "Skim", "Taste it", "Salt. Last"]
const C_ODO := ["Odo is chopping with four knives. Do not look at Odo.", "Odo's pan is singing. Yours is thinking about it.", "Odo is weeping into a ladle.", "Odo has apologised to a turnip.", "Odo has not tasted his. He never does.", "Odo salted ten minutes ago. He is looking at you with dread."]
var c_step := 0
var c_hits := 0
var c_zone := 0.5
var c_wait := 0.0
var c_last := false

func _c_needle() -> float:
	return pingpong(t * (0.85 + 0.16 * c_step) * (0.8 if _relaxed() else 1.0), 1.0)

func _c_width() -> float:
	return (0.27 - 0.026 * c_step) * (1.4 if _relaxed() else 1.0)

func _s_cook() -> void:
	c_step = 0
	c_hits = 0
	c_zone = randf_range(0.25, 0.75)
	c_wait = 0.0

func _u_cook(d: float) -> void:
	if c_wait > 0.0:
		c_wait -= d
		if c_wait <= 0.0:
			c_step += 1
			c_zone = randf_range(0.2, 0.8)
			if c_step >= C_STEPS.size():
				result = c_hits
				var grade := "A stew to be proud of" if c_hits >= 5 else ("A respectable stew" if c_hits >= 3 else "Technically a stew")
				summary = "The Great Pot: %s. %d of %d steps done well." % [grade, c_hits, C_STEPS.size()]
				done = true
		return
	if main._just("ok"):
		c_last = absf(_c_needle() - c_zone) < _c_width() / 2.0
		if c_last:
			c_hits += 1
		else:
			struggle += 1
		main._sfx("mission" if c_last else "back", -8)
		c_wait = 0.8

func _d_cook(c: CanvasItem) -> void:
	main._scene(c, "the_cook_off", 0.55)
	var st: int = mini(c_step, C_STEPS.size() - 1)
	_hud(c, "Step %d of %d" % [st + 1, C_STEPS.size()], "Done well: %d" % c_hits)
	main._panel(c, Rect2(110, 150, 420, 150))
	main._ctxt(c, 182, C_STEPS[st], 20, C_AQUA)
	var bar := Rect2(170, 204, 300, 22)
	c.draw_rect(bar, Color(1, 1, 1, 0.1))
	var w := _c_width() * 300.0
	c.draw_rect(Rect2(bar.position.x + c_zone * 300.0 - w / 2, bar.position.y, w, 22), Color(C_GOOD, 0.75))
	if c_wait > 0.0:
		main._ctxt(c, 252, "Good." if c_last else "Hm.", 16, C_GOOD if c_last else C_BAD)
	else:
		c.draw_rect(Rect2(bar.position.x + _c_needle() * 300.0 - 1.5, bar.position.y - 4, 3, 30), C_TEXT)
		main._btn(c, Vector2(300, 250), "A", "Now")
	main._ctxt(c, 284, C_ODO[st], 12, C_DIM)


var n_left := 21
var n_take := 1
var n_turn := 0
var n_wait := 0.0
var n_log := ""

func _s_tumble() -> void:
	n_left = 21
	n_take = 1
	n_turn = 0
	n_wait = 0.0
	n_log = "Your move."

func _s_tumblep() -> void:
	_s_tumble()

func _u_tumblep(d: float) -> void:
	_u_tumble(d)

func _d_tumblep(c: CanvasItem) -> void:
	_d_tumble(c)

func _n_name() -> String:
	return "Vesh" if kind == "tumble" else "Tik"

func _n_end(won: bool) -> void:
	result = 1 if won else 0
	summary = "Tumble: you took the last stone." if won else "Tumble: %s took the last stone." % _n_name()
	n_turn = 2
	n_wait = 1.4

func _u_tumble(d: float) -> void:
	if n_turn == 2:
		n_wait -= d
		if n_wait <= 0.0:
			done = true
		return
	if n_turn == 1:
		n_wait -= d
		if n_wait <= 0.0:
			var k: int = n_left % 4
			if _relaxed() and randf() < 0.4:
				k = 0
			if k == 0:
				k = 1 + randi() % mini(3, n_left)
			n_left -= k
			n_log = "%s takes %d." % [_n_name(), k]
			main._sfx("move", -8)
			if n_left <= 0:
				_n_end(false)
			else:
				n_turn = 0
				n_take = mini(n_take, n_left)
		return
	var top: int = mini(3, n_left)
	if main._just("right") or main._just("up"):
		n_take = n_take % top + 1
		main._sfx("move", -12)
	if main._just("left") or main._just("down"):
		n_take = (n_take + top - 2) % top + 1
		main._sfx("move", -12)
	if main._just("ok"):
		n_left -= n_take
		n_log = "You take %d." % n_take
		main._sfx("ok", -8)
		if n_left <= 0:
			_n_end(true)
		else:
			n_turn = 1
			n_wait = 1.0

func _d_tumble(c: CanvasItem) -> void:
	main._scene(c, "the_board", 0.7)
	_hud(c, "Stones left: %d" % n_left, "Last stone wins")
	main._panel(c, Rect2(150, 60, 340, 230))
	var i := 0
	for row in 6:
		var cnt: int = 6 - row
		for k in cnt:
			var p := Vector2(320.0 + (k - (cnt - 1) / 2.0) * 34.0, 92.0 + row * 31.0)
			var here: bool = i < n_left
			var sel: bool = n_turn == 0 and here and i >= n_left - n_take
			if here:
				# a river-smoothed stone: shadow, body, and the light on its shoulder
				var body := Color("d8b877") if sel else Color("b5452f")
				if sel:
					p.y -= 2.0
				c.draw_circle(p + Vector2(1.5, 4.0 if sel else 2.5), 12.5, Color(0, 0, 0, 0.35))
				c.draw_circle(p, 12.0, body.darkened(0.35))
				c.draw_circle(p + Vector2(-0.8, -1.0), 10.6, body)
				c.draw_circle(p + Vector2(-2.4, -3.0), 6.8, body.lightened(0.14))
				c.draw_circle(p + Vector2(-4.0, -5.0), 2.4, Color(1, 0.95, 0.85, 0.55))
			else:
				c.draw_circle(p, 12.0, Color(0, 0, 0, 0.22))
				c.draw_arc(p, 12.0, 0.3, 2.8, 16, Color(1, 1, 1, 0.10), 1.0)
			i += 1
	main._ctxt(c, 320, n_log, 16, C_TEXT)
	if n_turn == 0:
		main._ctxt(c, 346, "Take:   <  %d  >" % n_take, 16, C_AQUA)
		main._btn(c, Vector2(292, 366), "A", "Take")
	elif n_turn == 1:
		main._ctxt(c, 346, "%s is thinking." % _n_name(), 14, C_DIM)


# ---------------------------------------------------------------- The Weekend Band
# One triangle against a recorded band. Each tune: beats a minute, beats a bar,
# the beats the triangle falls on, and the beat it ends on.
const BAND := {
	"waltz": [126.0, 3, [3, 6, 9, 12, 14, 15, 18, 21, 22, 23, 24, 27, 29, 30, 32, 33, 35, 36, 37, 38, 39, 42, 43, 44, 45, 48], 51],
	"march": [108.0, 4, [4, 6, 8, 10, 12, 14, 16, 17, 18, 20, 22, 24, 26, 28, 29, 30, 31, 32, 37, 39, 41, 43, 45, 47, 48, 49, 50, 51, 52, 53, 54], 56],
	"slowair": [63.0, 3, [3, 6, 8, 9, 12, 15, 18, 20, 21, 24, 27, 30, 32, 33, 36, 38], 39],
}
const BAND_LANE := Vector2(150, 334)
var b_hit := [] # for each note: 0 to come, 1 near enough, 2 right on it, -1 missed
var b_stray := 0
var b_word := ""
var b_word_t := 0.0
var b_ring := 0.0

func musical() -> bool:
	return kind in ["waltz", "march", "slowair", "hum"] and phase == "play"

func _s_waltz() -> void:
	clock = 0.0
	b_hit = []
	for _i in BAND[kind][2]:
		b_hit.append(0)
	b_stray = 0
	b_word = ""
	b_word_t = 0.0
	b_ring = 0.0
func _s_march() -> void:
	_s_waltz()
func _s_slowair() -> void:
	_s_waltz()
func _u_march(d: float) -> void:
	_u_waltz(d)
func _u_slowair(d: float) -> void:
	_u_waltz(d)
func _d_march(c: CanvasItem) -> void:
	_d_waltz(c)
func _d_slowair(c: CanvasItem) -> void:
	_d_waltz(c)

func _u_waltz(d: float) -> void:
	# The recording is the truth when there is one; without sound, the clock is.
	clock = main.tune_sync("band_" + kind, clock + d, d)
	b_word_t = maxf(0.0, b_word_t - d)
	b_ring = maxf(0.0, b_ring - d * 2.5)
	var spb: float = 60.0 / float(BAND[kind][0])
	var at: Array = BAND[kind][2]
	var win := 0.21 if _relaxed() else 0.15
	if main._just("ok"):
		main._sfx("tri", -7)
		var best := -1
		var gap := 9.0
		for i in at.size():
			var g := absf(float(at[i]) * spb - clock)
			if b_hit[i] == 0 and g < gap:
				gap = g
				best = i
		if best >= 0 and gap <= win:
			b_hit[best] = 2 if gap <= win * 0.45 else 1
			b_ring = 1.0
			_b_say("Right on it" if b_hit[best] == 2 else ("A shade early" if float(at[best]) * spb > clock else "A shade late"))
			main._rumble(0.0, 0.25, 0.05)
		else:
			b_stray += 1
	for i in at.size():
		if b_hit[i] == 0 and clock > float(at[i]) * spb + win:
			b_hit[i] = -1
			struggle = maxi(struggle, int(b_hit.count(-1) / 4))
			_b_say(["Lunch covers for you", "Doris hums that one", "Derek stirs, and settles", "Gerald nods encouragingly"][i % 4])
	if clock >= float(BAND[kind][3]) * spb + 1.2:
		var n := at.size()
		var got := n - b_hit.count(-1) - b_hit.count(0)
		result = clampi(int(round(100.0 * got / n)) - maxi(0, b_stray - 2) * 3, 1, 100)
		summary = "%s: %d of %d, and %d of those right on the beat." % [str(INTRO[kind][0]), got, n, b_hit.count(2)]
		done = true

func _b_say(s: String) -> void:
	b_word = s
	b_word_t = 1.1

func _b_tri(c: CanvasItem, p: Vector2, r: float, col: Color, w: float) -> void:
	var a := p + Vector2(0, -r)
	var b := p + Vector2(r * 0.92, r * 0.62)
	var e := p + Vector2(-r * 0.92, r * 0.62)
	# open at one corner, as a triangle is
	c.draw_polyline(PackedVector2Array([b.lerp(e, 0.18), b, a, e, e.lerp(b, 0.62)]), col, w, true)

func _d_waltz(c: CanvasItem) -> void:
	main._scene(c, "weekend_dusk" if kind == "slowair" else "weekend_band", 0.12)
	var spb: float = 60.0 / float(BAND[kind][0])
	var beat := clock / spb
	var bar: int = BAND[kind][1]
	var pulse := 0.0 if main.fx_off else pow(1.0 - fposmod(beat, 1.0), 3.0)
	# lamps along the front of the bandstand, one lit for each beat of the bar
	for i in bar:
		var lp := Vector2(320.0 + (i - (bar - 1) / 2.0) * 26.0, 282)
		var lit := int(floor(beat)) % bar == i and phase == "play"
		c.draw_circle(lp, 7.0, Color(0.05, 0.04, 0.10, 0.6))
		c.draw_circle(lp, 5.0, Color("ffd27a") if lit else Color(1, 0.85, 0.6, 0.22))
		if lit:
			c.draw_circle(lp, 9.0 + 3.0 * pulse, Color(1.0, 0.8, 0.45, 0.22))
	c.draw_rect(Rect2(0, 300, 640, 68), Color(0.06, 0.05, 0.13, 0.82))
	c.draw_line(Vector2(0, 300), Vector2(640, 300), Color("d8b877"), 1.5)
	c.draw_line(Vector2(0, 368), Vector2(640, 368), Color("d8b877"), 1.5)
	c.draw_line(Vector2(0, BAND_LANE.y), Vector2(640, BAND_LANE.y), Color(1, 1, 1, 0.12), 1.0)
	var speed := 86.0 / spb if kind != "slowair" else 74.0 / spb
	for k in range(int(floor(beat)) - 4, int(floor(beat)) + 9):
		var x: float = BAND_LANE.x + (k * spb - clock) * speed
		if k >= 0 and k <= int(BAND[kind][3]):
			c.draw_line(Vector2(x, 304 if k % bar == 0 else 324), Vector2(x, 364 if k % bar == 0 else 344), Color(1, 1, 1, 0.22 if k % bar == 0 else 0.10), 1.0)
	c.draw_circle(BAND_LANE, 19.0, Color(C_AQUA, 0.10 + 0.10 * pulse + 0.35 * b_ring))
	c.draw_arc(BAND_LANE, 19.0 + 2.0 * pulse, 0, TAU, 40, C_AQUA, 2.0, true)
	if b_ring > 0.0 and not main.fx_off:
		c.draw_arc(BAND_LANE, 19.0 + 26.0 * (1.0 - b_ring), 0, TAU, 40, Color(C_AMB, b_ring), 2.0, true)
	var at: Array = BAND[kind][2]
	for i in at.size():
		var nx: float = BAND_LANE.x + (float(at[i]) * spb - clock) * speed
		if nx < -20 or nx > 660 or b_hit.size() <= i:
			continue
		if b_hit[i] > 0:
			continue
		var col := C_AMB if b_hit[i] == 0 else Color(C_DIM, 0.45)
		_b_tri(c, Vector2(nx, BAND_LANE.y + 1.0), 12.0, Color(0.05, 0.04, 0.1, 0.8), 6.0)
		_b_tri(c, Vector2(nx, BAND_LANE.y + 1.0), 12.0, col, 3.0)
	if b_word_t > 0.0:
		main._ctxt(c, 391, b_word, 13, Color(C_TEXT, minf(1.0, b_word_t * 2.0)), 400, 230)
	var got := b_hit.count(1) + b_hit.count(2)
	_hud(c, str(INTRO[kind][0]), "%d of %d" % [got, at.size()])
	main._btn(c, Vector2(BAND_LANE.x - 24, 386), "A", "Ting")


# ---------------------------------------------------------------- The humming game
# Four crystals, one to each side. Colour, shape and note all say which is which.
const H_NOTE := { "left": 0, "up": 5, "right": 9, "down": 2 } # half-steps above the lowest
const H_AT := { "left": Vector2(196, 196), "up": Vector2(320, 118), "right": Vector2(444, 196), "down": Vector2(320, 268) }
const H_COL := { "left": Color("7fd8e8"), "up": Color("b9a2ff"), "right": Color("ffc46b"), "down": Color("f59ac0") }
const H_FIELD := ["left", "up", "right", "left", "up", "right"]
var h_tune := []
var h_round := 0
var h_first := 0
var h_slips := 0
var h_i := 0
var h_t := 0.0
var h_state := "" # listen, try, good, slip
var h_lit := ""
var h_glow := 0.0

func _s_hum() -> void:
	h_round = 0
	h_first = 0
	h_slips = 0
	_h_new()

func _h_new() -> void:
	if h_round == 2:
		h_tune = H_FIELD.duplicate()
	else:
		var keys := H_NOTE.keys()
		h_tune = []
		for i in ((3 if _relaxed() else 4) if h_round == 0 else (4 if _relaxed() else 5)):
			var k: String = keys[randi() % 4]
			while i > 0 and k == h_tune[i - 1]:
				k = keys[randi() % 4]
			h_tune.append(k)
	h_slips = 0
	_h_listen()

func _h_listen() -> void:
	h_state = "listen"
	h_i = 0
	h_t = 0.9
	h_lit = ""

func _h_ring(k: String) -> void:
	h_lit = k
	h_glow = 1.0
	main._pitched("crystal", int(H_NOTE[k]), -5.0)

func _u_hum(d: float) -> void:
	h_glow = maxf(0.0, h_glow - d * 1.7)
	h_t -= d
	match h_state:
		"listen":
			if h_t <= 0.0:
				if h_i < h_tune.size():
					_h_ring(h_tune[h_i])
					h_i += 1
					h_t = 0.78 if _relaxed() else 0.62
					# the tune from the Field has a breath in the middle
					if h_round == 2 and h_i == 3:
						h_t += 0.45
				else:
					h_state = "try"
					h_i = 0
		"try":
			for k in H_NOTE:
				if main._just(k):
					_h_ring(k)
					if k == h_tune[h_i]:
						h_i += 1
						if h_i >= h_tune.size():
							h_state = "good"
							h_t = 1.3
							if h_slips == 0:
								h_first += 1
							main._sfx("mission", -12)
					else:
						h_slips += 1
						struggle += 1
						h_state = "slip"
						h_t = 1.1
					break
		"good":
			if h_t <= 0.0:
				h_round += 1
				if h_round >= 3:
					result = h_first
					summary = "The humming game: three tunes, and %s." % ["every one of them took a second go", "one of them right first time", "two of them right first time", "all of them right first time"][h_first]
					h_round = 2
					done = true
				else:
					_h_new()
		"slip":
			if h_t <= 0.0:
				_h_listen()

func _h_shape(k: String, p: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	match k:
		"left": # six-sided
			for i in 6:
				pts.append(p + Vector2.from_angle(TAU * i / 6.0 + PI / 6.0) * r * Vector2(0.88, 1.12))
		"up": # a tall splinter
			pts = PackedVector2Array([p + Vector2(0, -r * 1.5), p + Vector2(r * 0.62, -r * 0.35), p + Vector2(r * 0.42, r * 0.95), p + Vector2(-r * 0.42, r * 0.95), p + Vector2(-r * 0.62, -r * 0.35)])
		"right": # three-sided
			pts = PackedVector2Array([p + Vector2(0, -r * 1.2), p + Vector2(r * 1.1, r * 0.85), p + Vector2(-r * 1.1, r * 0.85)])
		_: # a square block, standing in steps
			pts = PackedVector2Array([p + Vector2(-r * 0.95, -r * 0.3), p + Vector2(-r * 0.3, -r * 0.3), p + Vector2(-r * 0.3, -r * 0.95), p + Vector2(r * 0.95, -r * 0.95), p + Vector2(r * 0.95, r * 0.9), p + Vector2(-r * 0.95, r * 0.9)])
	return pts

func _d_hum(c: CanvasItem) -> void:
	c.draw_texture_rect(main._img("room/clinker_hollow.jpg"), Rect2(0, -14, 640, 427), false)
	c.draw_rect(Rect2(0, 0, 640, 400), Color(0.05, 0.05, 0.14, 0.55))
	for k in H_NOTE:
		var p: Vector2 = H_AT[k]
		var col: Color = H_COL[k]
		var on: float = h_glow if h_lit == k else 0.0
		var bob := 0.0 if main.fx_off else sin(t * 1.3 + p.x) * 2.0
		p.y += bob
		if on > 0.0:
			for g in 4:
				c.draw_circle(p, 44.0 + g * 11.0 * (1.4 - on), Color(col, 0.10 * on))
		c.draw_set_transform(p + Vector2(0, 38 - bob), 0.0, Vector2(1, 0.3))
		c.draw_circle(Vector2.ZERO, 30.0, Color(0, 0, 0.05, 0.35))
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var pts := _h_shape(k, p, 30.0)
		c.draw_colored_polygon(pts, col.darkened(0.45).lerp(col.lightened(0.35), on))
		# facets: light from the upper left on every one
		for i in pts.size():
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[(i + 1) % pts.size()]
			var mid := (a + b) * 0.5 - p
			var lum := clampf(0.5 - (mid.x + mid.y) / 70.0, 0.0, 1.0)
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-4, -6), a, b]), Color(col.lightened(0.5 * lum), 0.18 + 0.5 * lum * (0.6 + 0.4 * on)))
		var edge := pts.duplicate()
		edge.append(pts[0])
		c.draw_polyline(edge, Color(col.lightened(0.6), 0.55 + 0.45 * on), 1.6, true)
	var mid_s := Vector2(320, 196)
	var dirs := { "left": Vector2(-1, 0), "right": Vector2(1, 0), "up": Vector2(0, -1), "down": Vector2(0, 1) }
	for k in dirs:
		var dv: Vector2 = dirs[k]
		var tip := mid_s + dv * 26.0
		var sd := Vector2(-dv.y, dv.x) * 7.0
		c.draw_colored_polygon(PackedVector2Array([tip, tip - dv * 12.0 + sd, tip - dv * 12.0 - sd]), Color(H_COL[k], 0.95 if h_state == "try" else 0.3))
	# how much of the tune there is, and how far along
	for i in h_tune.size():
		var dp := Vector2(320.0 + (i - (h_tune.size() - 1) / 2.0) * 20.0, 338)
		c.draw_circle(dp, 6.0, Color(0, 0, 0.05, 0.5))
		var lit: bool = i < h_i or h_state == "good"
		c.draw_circle(dp, 4.0, (C_GOOD if h_state in ["try", "good"] else C_LAV) if lit else Color(1, 1, 1, 0.25))
	var say: String = str({ "listen": "Listen.", "try": "Now you.", "good": "YES! That's it!", "slip": "Ooh, nearly. I'll do it again." }.get(h_state, ""))
	if h_round == 2 and h_state == "listen" and h_slips == 0:
		say = "This one's from the Field."
	c.draw_rect(Rect2(170, 352, 300, 24), Color(0.05, 0.05, 0.13, 0.7))
	main._ctxt(c, 369, say, 14, C_BAD if h_state == "slip" else (C_GOOD if h_state == "good" else C_TEXT))
	_hud(c, "The humming game", "Tune %d of 3" % (h_round + 1))
	if h_state == "try":
		main._ctxt(c, 392, _steer_word() + ": touch a crystal", 12, C_DIM)


# ---------------------------------------------------------------- The carrying game
# A full jar, forty ships, and a floor that will not keep still.
const J_SHIPS := 40.0
const J_LIP := 0.30
var j_at := 0.0
var j_tilt := 0.0
var j_spin := 0.0
var j_water := 100.0
var j_lean := 0.0
var j_walk := 0.0
var j_over := 0.0
var j_drops := []

func _s_carry() -> void:
	j_at = 0.0
	j_tilt = 0.0
	j_spin = 0.0
	j_water = 100.0
	j_lean = 0.0
	j_walk = 0.0
	j_over = 0.0
	j_drops = []

func _j_sway(x: float) -> float:
	return sin(x * 1.7) * 0.55 + sin(x * 2.9 + 1.3) * 0.35 + sin(x * 0.63 + 0.4) * 0.5

func _u_carry(d: float) -> void:
	var stand: bool = Input.is_action_pressed("ok")
	j_lean = Input.get_axis("left", "right")
	var easy := 0.65 if _relaxed() else 1.0
	j_walk = move_toward(j_walk, 0.0 if stand else 1.0, d * 3.0)
	j_at += j_walk * 0.95 * d
	# the further back along the line, the more it swings
	var far := j_at / J_SHIPS
	j_spin += (_j_sway(j_at * 1.15) * (0.9 + 1.0 * far) * j_walk * easy + j_tilt * 1.2 + j_lean * 2.6) * d
	j_spin *= exp(-d * (5.0 if stand else 1.5))
	if stand:
		j_tilt = lerpf(j_tilt, 0.0, 1.0 - exp(-d * 3.0))
	j_tilt = clampf(j_tilt + j_spin * d, -0.8, 0.8)
	if absf(j_tilt) >= 0.8:
		j_spin = 0.0
	# a fuller jar spills sooner
	var lip := J_LIP + (100.0 - j_water) / 100.0 * 0.34
	if absf(j_tilt) > lip:
		if j_over <= 0.0:
			struggle += 1 if randi() % 3 == 0 else 0
			main._sfx("spill", -10)
		j_over = 0.5
		j_water = maxf(9.0, j_water - (absf(j_tilt) - lip) * 46.0 * easy * d)
		if j_drops.size() < 26:
			j_drops.append([Vector2(signf(j_tilt) * 34.0, -34.0), Vector2(signf(j_tilt) * randf_range(20, 60), randf_range(-40, 0)), 0.8])
	j_over = maxf(0.0, j_over - d)
	for q in j_drops:
		q[1].y += 260.0 * d
		q[0] += q[1] * d
		q[2] -= d
	j_drops = j_drops.filter(func(q): return q[2] > 0.0)
	if j_at >= J_SHIPS:
		result = clampi(int(round(j_water)), 1, 100)
		summary = "The carrying game: forty ships, and %d%% of the water. %s" % [result, "Showing off." if result >= 85 else ("Perfectly respectable." if result >= 50 else "The floor is grateful.")]
		done = true

func _j_fig(c: CanvasItem, sheet: String, p: Vector2, face: int, step: bool, h: float, tint := Color.WHITE) -> void:
	var tex: Texture2D = main._char(sheet)
	var cell: float = main._walk_sheet_cell(tex)
	var row := (int(j_at * 6.0) % 2) if step else 0
	c.draw_set_transform(p, 0.0, Vector2(1, 0.32))
	c.draw_circle(Vector2.ZERO, h * 0.24, Color(0.05, 0.04, 0.1, 0.35))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var hh := h * cell / 96.0
	c.draw_texture_rect_region(tex, Rect2(p.x - h / 2.0, p.y - hh + h * 0.05, h, hh), Rect2(face * 96, row * cell, 96, cell), tint)

func _d_carry(c: CanvasItem) -> void:
	const FLOOR := 232.0
	const STEP := 210.0
	c.draw_rect(Rect2(0, 0, 640, 400), Color("120d1c"))
	var x0 := j_at * STEP
	var first := int(floor((x0 - 320.0) / STEP)) - 1
	var woods := [Color("6b4a3a"), Color("5a5140"), Color("4d4a5e"), Color("6a5134"), Color("4a5650"), Color("654050")]
	for i in range(first, first + 6):
		var x := i * STEP - x0 + 200.0
		var wood: Color = woods[posmod(i * 5 + 2, woods.size())]
		var sway := 0.0 if main.fx_off else _j_sway(j_at * 1.15 + i) * 3.0
		# one ship's length of passage: wall, dado, lamp-shelf, doorway
		c.draw_texture_rect_region(main._img("ground/deck_planks.jpg"), Rect2(x, 44 + sway, STEP, FLOOR - 74), Rect2(0, 0, 420, 300), wood.lightened(0.35))
		c.draw_rect(Rect2(x, 44 + sway, STEP, 26), Color(0, 0, 0, 0.34))
		c.draw_rect(Rect2(x, FLOOR - 62 + sway, STEP, 4), wood.lightened(0.25))
		c.draw_texture_rect_region(main._img("ground/ship_deck.jpg"), Rect2(x, FLOOR - 32, STEP, 60), Rect2(0, 0, 420, 120), wood.lightened(0.15))
		c.draw_rect(Rect2(x, FLOOR - 32, STEP, 8), Color(0, 0, 0, 0.30))
		var dx := x + 118.0
		c.draw_rect(Rect2(dx - 31, 76 + sway, 62, FLOOR - 108), wood.darkened(0.5))
		c.draw_rect(Rect2(dx - 26, 81 + sway, 52, FLOOR - 113), Color("2a1d22"))
		for g in 5:
			c.draw_circle(Vector2(dx, 128 + sway), 40.0 - g * 7.0, Color(1.0, 0.72, 0.4, 0.05))
		if i >= 0 and i < int(J_SHIPS):
			var who: String = ["went_knocked", "went_swept", "went_mended", "went_notyet"][posmod(i * 7 + 1, 4)]
			_j_fig(c, who, Vector2(dx, FLOOR - 34 + sway), 0 if i % 3 != 1 else 3, false, 84.0 if who != "went_notyet" else 70.0, Color(0.78, 0.72, 0.8))
		# where one ship is roped to the next
		c.draw_rect(Rect2(x - 9, 44, 18, FLOOR - 16), Color("1a1422"))
		c.draw_rect(Rect2(x - 5, 44, 10, FLOOR - 16), wood.darkened(0.35))
		c.draw_line(Vector2(x, 44), Vector2(x, FLOOR + 28), Color(1, 0.9, 0.7, 0.16), 1.0)
	c.draw_rect(Rect2(0, 24, 640, 20), Color("0d0915"))
	c.draw_rect(Rect2(0, FLOOR + 28, 640, 400), Color("0d0915"))
	var moving := j_walk > 0.2
	_j_fig(c, "went_notyet", Vector2(402, FLOOR + 14), 2, moving, 88.0)
	c.draw_rect(Rect2(404, FLOOR - 42, 15, 24), Color("aeb9c9"))
	c.draw_rect(Rect2(406, FLOOR - 42, 4, 24), Color("e8eef6"))
	c.draw_rect(Rect2(406, FLOOR - 46, 11, 5), Color("7c8798"))
	_j_fig(c, main._outfit_sheet(), Vector2(292, FLOOR + 16), 2, moving, 104.0)
	c.draw_circle(Vector2(312, FLOOR - 33), 9.0, Color("8a5238"))
	c.draw_circle(Vector2(310, FLOOR - 35), 5.5, Color("bb7a54"))
	# the jar, close to
	var o := Vector2(320, 322)
	main._panel(c, Rect2(214, 266, 212, 108))
	c.draw_set_transform(o, j_tilt * 0.75, Vector2.ONE)
	var body := PackedVector2Array([Vector2(-26, -36), Vector2(-24, -28), Vector2(-40, -8), Vector2(-38, 14), Vector2(-24, 28), Vector2(24, 28), Vector2(38, 14), Vector2(40, -8), Vector2(24, -28), Vector2(26, -36)])
	c.draw_colored_polygon(body, Color("8a5238"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(-22, -28), Vector2(-34, -8), Vector2(-32, 12), Vector2(-20, 24), Vector2(-8, 24), Vector2(-14, -8), Vector2(-10, -28)]), Color("b57350"))
	c.draw_line(Vector2(-39, -4), Vector2(39, -4), Color("5c3323"), 2.0)
	c.draw_line(Vector2(-38, 2), Vector2(38, 2), Color("d59a6d"), 1.0)
	c.draw_circle(Vector2(14, -30), 2.5, Color("5c3323")) # the maker's thumb
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the water keeps its own level, whatever the jar is doing
	var a1 := o + Vector2(-25, -35).rotated(j_tilt * 0.75)
	var a2 := o + Vector2(25, -35).rotated(j_tilt * 0.75)
	c.draw_line(a1, a2, Color("3a2019"), 6.0)
	var hot := absf(j_tilt) > J_LIP * 0.8
	c.draw_line(a1.lerp(a2, 0.08), a1.lerp(a2, 0.92), C_AQUA if not hot else C_BAD, 3.0)
	for q in j_drops:
		c.draw_circle(o + q[0], 2.2, Color(0.7, 0.9, 1.0, minf(1.0, q[2] * 2.0)))
	# a level: keep the bubble between the lines
	var lv := Rect2(232, 358, 176, 10)
	c.draw_rect(lv, Color(1, 1, 1, 0.10))
	var lip := (J_LIP + (100.0 - j_water) / 100.0 * 0.34) / 0.8 * 88.0
	c.draw_rect(Rect2(320 - lip, 358, lip * 2.0, 10), Color(C_GOOD, 0.35))
	c.draw_circle(Vector2(320 + j_tilt / 0.8 * 84.0, 363), 6.0, C_BAD if j_over > 0.0 else C_TEXT)
	c.draw_line(Vector2(320, 356), Vector2(320, 370), C_DIM, 1.0)
	if j_over > 0.0 and main._c("cb") == 1:
		main._txt(c, Vector2(434, 362), "spilling", 12, C_TEXT)
	_hud(c, "Ship %d of 40" % mini(40, int(j_at) + 1), "Water %d%%" % int(round(j_water)))
	c.draw_rect(Rect2(250, 8, 80, 8), Color(1, 1, 1, 0.15))
	c.draw_rect(Rect2(250, 8, j_water / 100.0 * 80, 8), C_AQUA)
	var bx := 214.0
	bx += main._btn(c, Vector2(bx, 386), "A", "Stand still")
	main._txt(c, Vector2(bx, 391), _steer_word() + ": lean", 13, C_DIM)
