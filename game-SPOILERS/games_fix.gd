extends RefCounted

# What there is to do at a panel outside the ship, or at a recorder under the sea. Each
# of the three is a different job. A slip costs a moment, and somebody mentions it.
# g is the activity (minigames.gd).

const JOBS := {
	"walk": ["bolts", "weld", "hold"],
	"dive": ["weed", "wind", "hold"],
	"plate": ["fit", "weld", "bolts"], # new plates, on somebody else's ship
}
const WORDS := {
	"bolts": ["The bolts", "{steer}: turn whichever bolt is lit."],
	"weed": ["The kelp", "{steer}: pull whichever strand is lit."],
	"weld": ["The crack", "{steer}: run the torch along it, from end to end."],
	"wind": ["The reel", "{steer}: wind it on, round and round. Gently."],
	"hold": ["The pressure", "Hold {A}: more. Let go: less. Stay in the green."],
	"fit": ["The plate", "{steer}: nudge it over the hole. Gently; it drifts."],
	"tape": ["The level", "Hold {A}: up. Let go: down. Stay in the green."],
}
const WAYS := ["up", "right", "down", "left"]
const WAY := { "up": Vector2(0, -1), "right": Vector2(1, 0), "down": Vector2(0, 1), "left": Vector2(-1, 0) }
const MID := Vector2(320, 214)

var job := "bolts"
var under := false
var at := 0.0
var lit := "up"
var left := 6
var spin := { "up": 0.0, "right": 0.0, "down": 0.0, "left": 0.0 }
var slip := 0.0
var amount := 0.0
var level := 0.2
var drift := 0.0
var torch := Vector2.ZERO
var crack := []
var burnt := []
var last_dir := 0.0
var pace := 0.0
var finished := false
var piece := Vector2(-84, 38)
var piecev := Vector2(14, -10)

func _init(kind: String, which: int) -> void:
	under = kind == "dive"
	job = JOBS[kind][which]
	lit = WAYS[randi() % 4]
	left = 5 if under else 6
	for i in 23:
		var u := i / 22.0
		crack.append(Vector2(-92.0 + u * 184.0, 26.0 * sin(u * 5.4 + 0.6) + 11.0 * sin(u * 17.0)))
		burnt.append(false)
	torch = Vector2(-112, 0)

func green() -> Vector2:
	return Vector2(0.50 + 0.24 * sin(at * 0.9) + 0.06 * sin(at * 2.3), 0.13)

func _oops(g, words: String, strict := "") -> void:
	slip = 0.5
	g.struggle += 1
	g.main._sfx("back", -8)
	if under:
		g.say("quillon", words, true)
	else:
		g.ear(words, strict, true)

func _next() -> void:
	var was := lit
	while lit == was:
		lit = WAYS[randi() % 4]

# Answers whether the job is done.
func update(g, d: float) -> bool:
	at += d
	slip = maxf(0.0, slip - d)
	for k in spin:
		spin[k] = move_toward(spin[k], 0.0, d * 3.0)
	var stick := Input.get_vector("left", "right", "up", "down")
	var soft: bool = g._relaxed()
	match job:
		"bolts", "weed":
			if at < 0.25:
				return false
			for k in WAYS:
				if g.main._just(k):
					if k == lit:
						left -= 1
						spin[k] = 1.0
						g.main._sfx("far_clank" if not under else "step_wet", -10)
						g.main._rumble(0.0, 0.3, 0.05)
						if left <= 0:
							finished = true
						_next()
					elif slip <= 0.0:
						_oops(g, "That strand was holding on to something. It was a crab." if under else "The other left, Ambassador.", "The lit one, cadet. There's only ever one.")
					break
		"weld":
			var arm := Vector2(sin(at * 2.1), cos(at * 1.7)) * (4.0 if soft else 8.0)
			torch = (torch + (stick * 78.0 + arm) * d).clamp(Vector2(-118, -56), Vector2(118, 56))
			var near := 99.0
			for i in crack.size():
				var gap: float = torch.distance_to(crack[i])
				near = minf(near, gap)
				if gap < (13.0 if soft else 10.0) and not burnt[i]:
					burnt[i] = true
					if i % 3 == 0:
						g.main._sfx("tick", -14)
			if near > 30.0 and burnt.has(true) and slip <= 0.0 and stick.length() > 0.2:
				_oops(g, "That was the paint, Ambassador. It was quite good paint.", "The crack. Not the paint. The crack.")
			finished = not burnt.has(false)
		"wind":
			if stick.length() > 0.4:
				var a := stick.angle()
				if at > 0.2 and pace >= 0.0:
					pace = lerpf(pace, absf(angle_difference(last_dir, a)) / TAU / d, 1.0 - exp(-d * 3.0))
				last_dir = a
			else:
				pace = lerpf(pace, 0.0, 1.0 - exp(-d * 3.0))
			if pace > (1.9 if soft else 1.5) and slip <= 0.0:
				pace = 0.0
				_oops(g, "Gently! That's eleven years of listening, on one reel!")
			elif pace > 0.25:
				amount += d * 0.42
				if int(at * 5.0) != int((at - d) * 5.0):
					g.main._sfx("tick", -18)
			finished = amount >= 1.0
		"fit":
			piecev += stick * 46.0 * d
			piecev = piecev.limit_length(70.0) * (1.0 - 0.25 * d)
			piece += piecev * d
			for k in 2: # the edges of what your arms can reach
				var reach := 96.0 if k == 0 else 50.0
				if absf(piece[k]) > reach:
					piece[k] = clampf(piece[k], -reach, reach)
					piecev[k] *= -0.4
			if piece.length() < (11.0 if soft else 8.0):
				piecev *= 1.0 - 2.4 * d # the lip of it catches
				amount += d / 0.6
			else:
				amount = maxf(0.0, amount - d)
			finished = amount >= 1.0
		"hold":
			drift += ((0.95 if Input.is_action_pressed("ok") and at > 0.35 else -0.75) - drift * 1.6) * d * 2.2
			level += drift * d
			if level < 0.0 or level > 1.0:
				level = clampf(level, 0.0, 1.0)
				drift = 0.0
			var z := green()
			if absf(level - z.x) < z.y * (1.5 if soft else 1.0):
				amount += d / 2.6
			else:
				amount = maxf(0.0, amount - d * 0.10)
			finished = amount >= 1.0
	return finished

func draw(g, c: CanvasItem) -> void:
	var main = g.main
	var steel := Color("c39a55") if under else Color("dcd6dc")
	var dark := Color("16323c") if under else Color("3a4058")
	c.draw_rect(Rect2(0, 24, 640, 376), Color(0.03, 0.05, 0.10, 0.45))
	main._panel(c, Rect2(MID.x - 160, MID.y - 118, 320, 236))
	main._ctxt(c, MID.y - 94, WORDS["tape" if job == "hold" and under else job][0], 17, Color("a8e4f2"))
	main._ctxt(c, MID.y + 106, g._keys(WORDS["tape" if job == "hold" and under else job][1]), 12, Color("f0f4fa"), MID.x - 160, 320)
	var plate := Rect2(MID.x - 130, MID.y - 78, 260, 156)
	main._box(c, plate, steel.darkened(0.45), 8)
	main._box(c, plate.grow(-3), steel, 7)
	main._box(c, plate.grow(-12), steel.darkened(0.14), 5)
	match job:
		"bolts", "weed":
			main._ctxt(c, MID.y + 5, str(left), 24, dark, MID.x - 40, 80)
			for k in WAYS:
				var p: Vector2 = MID + WAY[k] * Vector2(92, 48)
				var on: bool = k == lit and not finished
				if on:
					c.draw_circle(p, 25.0 + (0.0 if main.fx_off else sin(at * 8.0) * 2.0), Color(1.0, 0.78, 0.35, 0.45), true, -1.0, true)
				if under:
					for s in 3:
						var pts := PackedVector2Array()
						for q in 9:
							pts.append(p + Vector2(-30.0 + q * 7.5, (s - 1) * 8.0 + sin(q * 0.8 + s + at * 2.0) * 4.0) + WAY[k] * spin[k] * 46.0)
						c.draw_polyline(pts, Color("4f9a62") if on else Color("2f6a50"), 6.0, true)
				else:
					var pts := PackedVector2Array()
					for q in 6:
						pts.append(p + Vector2.from_angle(q * TAU / 6.0 + spin[k] * 5.0) * 17.0)
					c.draw_circle(p + Vector2(2, 3), 18.0, Color(0, 0, 0, 0.25), true, -1.0, true)
					c.draw_colored_polygon(pts, Color("ffd27a") if on else Color("8b8898"))
					c.draw_circle(p, 9.0, Color("b98d4a") if on else Color("6c6a7c"), true, -1.0, true)
					c.draw_line(p - Vector2.from_angle(spin[k] * 5.0) * 7.0, p + Vector2.from_angle(spin[k] * 5.0) * 7.0, dark, 2.5, true)
				var tip: Vector2 = p + WAY[k] * 4.0
				if under or main._c("cb") == 1:
					c.draw_colored_polygon(PackedVector2Array([tip + WAY[k] * 9.0, tip + WAY[k].orthogonal() * 6.0, tip - WAY[k].orthogonal() * 6.0]), Color("fff3dc") if on else Color(1, 1, 1, 0.35))
		"weld":
			c.draw_polyline(PackedVector2Array(crack.map(func(q): return q + MID)), Color("241a24"), 8.0, true)
			for i in crack.size() - 1:
				if burnt[i] and burnt[i + 1]:
					c.draw_line(crack[i] + MID, crack[i + 1] + MID, Color("e08a3a"), 7.0, true)
					c.draw_line(crack[i] + MID, crack[i + 1] + MID, Color("ffe0a0"), 3.0, true)
			var p := torch + MID
			c.draw_circle(p, 13.0, Color(0.6, 0.85, 1.0, 0.30), true, -1.0, true)
			c.draw_circle(p, 5.0, Color("e8fbff"), true, -1.0, true)
			for k in (0 if main.fx_off else 7):
				var u := fposmod(at * 3.0 + k * 0.143, 1.0)
				c.draw_line(p + Vector2.from_angle(k * 2.4 + floorf(at * 3.0)) * u * 22.0, p + Vector2.from_angle(k * 2.4 + floorf(at * 3.0)) * (u * 22.0 + 4.0), Color(1.0, 0.85, 0.5, 1.0 - u), 1.5, true)
			c.draw_line(p + Vector2(8, 8), p + Vector2(34, 40), Color("5a5f78"), 7.0, true)
		"fit":
			var hole := Rect2(MID.x - 37, MID.y - 27, 74, 54)
			main._box(c, hole, Color("161a2c"), 5)
			for q in 4:
				c.draw_circle(hole.position + Vector2(8 + (q % 2) * 58, 8 + (q / 2) * 38), 2.0, Color("d8b877"), true, -1.0, true)
			var r := Rect2(MID + piece - Vector2(35, 25), Vector2(70, 50))
			main._box(c, Rect2(r.position + Vector2(4, 6), r.size), Color(0, 0, 0, 0.28), 5)
			main._box(c, r, Color("a9b4c8"), 5)
			main._box(c, r.grow(-4), Color("c4cedd"), 4)
			for q in 4:
				c.draw_circle(r.position + Vector2(7 + (q % 2) * 56, 7 + (q / 2) * 36), 2.6, Color("5a5f78"), true, -1.0, true)
			c.draw_rect(hole, Color("86dccb") if amount > 0.0 else Color("ffd27a"), false, 2.0)
			_done(c, 66.0)
		"wind":
			for k in [-1.0, 1.0]:
				var p := MID + Vector2(k * 62.0, -6)
				var full: float = amount if k > 0.0 else 1.0 - amount
				c.draw_circle(p, 46.0, dark, true, -1.0, true)
				c.draw_circle(p, 18.0 + 24.0 * full, Color("5d3f28"), true, -1.0, true)
				for q in 3:
					c.draw_arc(p, 20.0 + (q + 1) * 7.0 * full, 0, TAU, 30, Color("7d5a3a"), 1.0, true)
				c.draw_circle(p, 15.0, Color("e8d3a0"), true, -1.0, true)
				for q in 3:
					c.draw_circle(p + Vector2.from_angle(last_dir + q * TAU / 3.0) * 9.0, 3.0, dark, true, -1.0, true)
			c.draw_line(MID + Vector2(-20, 40), MID + Vector2(20, 40), Color("5d3f28"), 2.0, true)
			_done(c)
		"hold":
			var r := Rect2(MID.x - 104, MID.y - 22, 208, 34)
			main._box(c, r.grow(5), dark, 6)
			var z := green()
			var w := z.y * (1.5 if g._relaxed() else 1.0)
			c.draw_rect(Rect2(r.position.x + clampf(z.x - w, 0.0, 1.0) * r.size.x, r.position.y, w * 2.0 * r.size.x, r.size.y), Color("86dccb"))
			c.draw_rect(Rect2(r.position.x + level * r.size.x - 2.0, r.position.y - 6, 4, r.size.y + 12), Color("fff3dc"))
			_done(c)

func _done(c: CanvasItem, low := 50.0) -> void:
	c.draw_rect(Rect2(MID.x - 104, MID.y + low, 208, 7), Color(0, 0, 0, 0.35))
	c.draw_rect(Rect2(MID.x - 104, MID.y + low, 208.0 * clampf(amount, 0.0, 1.0), 7), Color("ffd27a"))
