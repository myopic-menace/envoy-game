extends RefCounted
# Small things about the big places that notice you, and do something about it. One each.
# Nothing waits for them, nothing is won, and nothing is written down but how many times
# you've had a go (S["pr_*"], which only chooses the words).

const TS := 24.0
# map: what's there, and where it can be prodded from (tiles: x, y, w, h)
const SPOTS := {
	"lume": ["lamps", 38.0, 36.9, 4.2, 0.9], "lowtide": ["hopper", 0, 0, 0, 0], "anvil": ["pipe", 38.6, 38.6, 0, 0], "halcyon": ["gulls", 35.4, 33.6, 6.2, 1.0],
	"fair": ["queue", 0, 0, 0, 0], "wild": ["stools", 8.6, 21.0, 4.8, 1.3], "tessera": ["vanes", 33.4, 30.0, 3.4, 1.1],
}
const LABEL := { "lamps": "Look", "hopper": "Look", "pipe": "Knock", "gulls": "Look", "queue": "Queue", "stools": "Look", "vanes": "Look" }
const HOLES := [Vector2(40.4, 45.0), Vector2(43.4, 45.6), Vector2(41.6, 47.4)]
const LINE := [Vector2(43.4, 49.6), Vector2(44.5, 49.6), Vector2(45.6, 49.6)]
const FOLK := ["nim_citizen_a", "nim_child", "nim_citizen_b"]
const SIGN := Vector2(42.2, 49.5)

var main
var it := "" # what's here
var t := 0.0
var glow: Array = [] # how lit each lamp or toadstool is
var walked: Array = [] # the lamps, in the order they were last passed
var show: Array = [] # what is still to be played: [when, which]
var still := 0.0
var hole := 0
var up := 0.0
var hide_t := 0.0
var knock := 9.0
var gx: Array = []
var hop := 9.0
var turn: Array = []
var at_quill := 0.0
var order: Array = [0, 1, 2]
var round_t := 9.0

func move_in(maps: Dictionary) -> void:
	for m in SPOTS:
		var s: Array = SPOTS[m]
		var kind: String = s[0]
		var e := { "id": "pr_" + kind, "kind": "zone", "x": s[1], "y": s[2], "w": s[3], "h": s[4], "label": LABEL[kind], "node": "pr_" + kind }
		match kind:
			"hopper":
				for i in HOLES.size():
					var h := e.duplicate()
					h.merge({ "id": "pr_hole_%d" % i, "x": HOLES[i].x - 0.5, "y": HOLES[i].y - 0.4, "w": 1.0, "h": 0.8 }, true)
					maps[m]["ents"].append(h)
			"queue":
				for i in LINE.size():
					maps[m]["ents"].append({ "id": "pr_q_%d" % i, "kind": "npc", "spr": FOLK[i], "x": LINE[i].x, "y": LINE[i].y, "face": "l", "wander": 0, "label": LABEL[kind], "node": "pr_queue" })
			"pipe":
				e.merge({ "kind": "npc", "gfx": "prod", "spr": "", "face": "d", "wander": 0 }, true)
				maps[m]["ents"].append(e)
			_:
				maps[m]["ents"].append(e)

func enter() -> void:
	it = str(SPOTS.get(main.map_id, [""])[0])
	t = 0.0
	show = []
	walked = []
	still = 0.0
	hole = 0
	up = 1.0
	hide_t = 0.0
	knock = 9.0
	hop = 9.0
	at_quill = 0.0
	order = [0, 1, 2]
	round_t = 9.0
	gx = [36.4, 37.6, 38.7, 40.0]
	turn = [0.0, 0.0, 0.0, 0.0]
	glow = []
	for i in 7:
		glow.append(1.0 if it == "stools" else 0.0)

func _lamp(i: int) -> Vector2:
	return Vector2(38.3 + i * 0.9, 38.75 + 0.12 * (i % 2)) * TS

func _stool(i: int) -> Vector2:
	return Vector2(8.9 + i * 0.68, 21.5 + [0.1, -0.15, 0.2, 0.0, -0.2, 0.15, -0.05][i]) * TS

func _vane(i: int) -> Vector2:
	return Vector2(33.7 + i * 0.95, 30.6) * TS

# It has been prodded.
func poke(what: String) -> void:
	var n := int(main.S.get("pr_" + what, 0))
	match what:
		"lamps":
			var seq := walked.duplicate() if walked.size() > 1 else [0, 1, 2, 3, 4]
			show = []
			for i in seq.size():
				show.append([t + 0.35 + 0.34 * i, seq[i]])
		"hopper":
			_duck()
		"pipe":
			show = []
			for i in 2 * n + 1:
				show.append([t + (0.0 if i < n else 0.7) + 0.24 * i, 0 if i < n else 1])
		"gulls":
			hop = 0.0
		"queue":
			if round_t > 1.6:
				order.append(order.pop_front())
				round_t = 0.0
		"stools":
			still = -0.6
			for i in glow.size():
				glow[i] = 0.0
		"vanes":
			at_quill = 6.0 if n >= 3 else 0.0
			for i in turn.size():
				turn[i] += TAU

func _duck() -> void:
	hide_t = 0.7
	var far := 0
	for i in HOLES.size():
		if main.ppos.distance_to(HOLES[i] * TS) > main.ppos.distance_to(HOLES[far] * TS):
			far = i
	hole = far

# Would somebody stepping there step onto the player? (Stepping off is always allowed.)
func _bump(to: Vector2, from: Vector2) -> bool:
	var me := Rect2(main.ppos.x - 6, main.ppos.y - 6, 12, 6)
	var on := func(p: Vector2) -> bool: return Rect2(p.x - 8, p.y - 10, 16, 10).intersects(me)
	return on.call(to) and not on.call(from)

# Is the player looking that way?
func _seen(p: Vector2) -> bool:
	var f: Vector2 = { "l": Vector2.LEFT, "r": Vector2.RIGHT, "u": Vector2.UP }.get(main.facing, Vector2.DOWN)
	return f.dot((p - main.ppos).normalized()) > 0.25

func tick(d: float) -> void:
	if it == "":
		return
	t += d
	var me: Vector2 = main.ppos
	while show.size() > 0 and t >= float(show[0][0]):
		var s: Array = show.pop_front()
		if it == "lamps":
			glow[int(s[1])] = 1.6
			main._sfx("tick", -20.0)
		else:
			knock = 0.0 if int(s[1]) == 1 else knock
			main._sfx("far_clank", -9.0 if int(s[1]) == 0 else -15.0)
	match it:
		"lamps":
			for i in 5:
				var by: bool = show.is_empty() and absf(me.x - _lamp(i).x) < 11.0 and absf(me.y - _lamp(i).y) < 52.0
				if by and (walked.is_empty() or walked[-1] != i):
					walked.append(i)
					if walked.size() > 7:
						walked.pop_front()
				glow[i] = 1.0 if by else maxf(0.0, float(glow[i]) - d * 1.3)
		"hopper":
			hide_t = maxf(0.0, hide_t - d)
			up = move_toward(up, 0.0 if hide_t > 0.0 else 1.0, d * 7.0)
			if hide_t == 0.0 and me.distance_to(HOLES[hole] * TS) < 38.0:
				_duck()
		"pipe":
			knock += d
		"gulls":
			hop += d
			var mid := Vector2((float(gx[0]) + float(gx[3])) * 0.5, 34.2) * TS
			if me.distance_to(mid) < 230.0 and not _seen(mid) and main.st == main.St.PLAY:
				var side := 1.0 if me.x > mid.x else -1.0
				for i in 4:
					# in a line, the keenest nearest, and never quite within reach
					var k := i if side < 0.0 else 3 - i
					var to: float = clampf(me.x / TS - side * (1.5 + 0.8 * k), 35.7 + 0.8 * i, 41.3 - 0.8 * (3 - i))
					gx[i] = move_toward(float(gx[i]), to, d * (0.9 + 0.12 * i))
		"queue":
			round_t += d
			for a in main.actors:
				var id := str(a["e"].get("id", ""))
				if not id.begins_with("pr_q_"):
					continue
				var place := order.find(int(id.substr(5)))
				var to2: Vector2 = LINE[place] * TS
				# whoever has just been served goes round by the outside, to the back
				if place == 2 and round_t < 1.6:
					var q := clampf(round_t / 1.5, 0.0, 1.0)
					var from: Vector2 = LINE[0] * TS
					var next: Vector2 = from.lerp(to2, q) + Vector2(0, sin(q * PI) * 24.0)
					if _bump(next, a["pos"]):
						round_t -= d # after you
						a["walk"] = 0.0
						continue
					a["pos"] = next
					a["walk"] = round_t
					a["face"] = "r" if q < 0.9 else "l"
				else:
					var was: Vector2 = a["pos"]
					var next2 := was.move_toward(to2, 30.0 * d)
					if not _bump(next2, was):
						a["pos"] = next2
					a["walk"] = float(a["walk"]) + d if a["pos"] != was else 0.0
					if a != main.talking:
						a["face"] = "l"
				a["home"] = to2
		"stools":
			still = still + d if main.walk_t <= 0.0 else minf(still, 0.0)
			var near: bool = me.distance_to(Vector2(11.0, 21.5) * TS) < 100.0
			for i in 7:
				# the furthest comes on first
				var on: bool = not near or still > 0.9 + 0.28 * (i if me.x > 11.0 * TS else 6 - i)
				glow[i] = move_toward(float(glow[i]), 1.0 if on else 0.0, d * (1.6 if on else 4.0))
		"vanes":
			at_quill = maxf(0.0, at_quill - d)
			var at: Vector2 = main.qpos if at_quill > 0.0 else me + Vector2(0, -14)
			for i in 4:
				var want: float = (at - (_vane(i) + Vector2(0, -20))).angle()
				turn[i] = lerp_angle(float(turn[i]), want, 1.0 - exp(-d * (5.0 - i))) if absf(float(turn[i])) < TAU else float(turn[i]) - signf(float(turn[i])) * minf(d * 9.0, absf(float(turn[i])))

# What there is to draw, with how far down the picture it stands.
func items() -> Array:
	var out := []
	match it:
		"lamps":
			for i in 5:
				out.append([_lamp(i).y, "prod", i])
		"hopper":
			for i in 3:
				out.append([HOLES[i].y * TS - 6.0, "prod", i])
		"pipe":
			out.append([float(SPOTS["anvil"][2]) * TS, "prod", 0])
		"gulls":
			for i in 4:
				out.append([34.2 * TS + i * 0.01, "prod", i])
		"queue":
			out.append([SIGN.y * TS, "prod", 0])
		"stools":
			for i in 7:
				out.append([_stool(i).y, "prod", i])
		"vanes":
			for i in 4:
				out.append([_vane(i).y, "prod", i])
	return out

func _shade(c: CanvasItem, p: Vector2, r: float) -> void:
	c.draw_set_transform(p, 0.0, Vector2(1.0, 0.36))
	for i in 3:
		c.draw_circle(Vector2.ZERO, r * (1.0 - 0.22 * i), Color(0.04, 0.05, 0.14, 0.13), true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO)

func _halo(c: CanvasItem, p: Vector2, r: float, col: Color, a: float) -> void:
	for i in 5:
		c.draw_circle(p, r * (1.0 - 0.17 * i), Color(col, a * 0.09), true, -1.0, true)

func draw(c: CanvasItem, i: int) -> void:
	match it:
		"lamps": _draw_lamp(c, _lamp(i) + Vector2(0, sin(t * 1.4 + i * 1.7) * 1.1), minf(1.0, float(glow[i])))
		"hopper": _draw_hole(c, HOLES[i] * TS, up if i == hole else 0.0)
		"pipe": _draw_pipe(c, Vector2(float(SPOTS["anvil"][1]), float(SPOTS["anvil"][2])) * TS)
		"gulls": _draw_gull(c, i)
		"queue": _draw_sign(c, SIGN * TS)
		"stools": _draw_stool(c, _stool(i), float(glow[i]), 0.85 + 0.3 * fposmod(i * 0.37, 1.0))
		"vanes": _draw_vane(c, _vane(i), float(turn[i]))

func _draw_lamp(c: CanvasItem, p: Vector2, g: float) -> void:
	c.draw_set_transform(p + Vector2(0, 2), 0.0, Vector2(1.0, 0.4))
	c.draw_arc(Vector2.ZERO, 9.0, 0, TAU, 24, Color(0.75, 0.95, 0.9, 0.28), 1.2, true)
	c.draw_set_transform(Vector2.ZERO)
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-7, 0), p + Vector2(7, 0), p + Vector2(4.5, 3.6), p + Vector2(-4.5, 3.6)]), Color("7d5a34"))
	c.draw_line(p + Vector2(-7, 0), p + Vector2(7, 0), Color("c79a5c"), 1.4, true)
	if g > 0.0:
		_halo(c, p + Vector2(0, -5), 22.0, Color("ffd98a"), g)
	var body := Color("b89a68").lerp(Color("ffe7a8"), g)
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-3.6, -1), p + Vector2(-4.4, -6), p + Vector2(-2.6, -10), p + Vector2(2.6, -10), p + Vector2(4.4, -6), p + Vector2(3.6, -1)]), body)
	for k in [-1.6, 1.6]:
		c.draw_line(p + Vector2(k * 1.1, -1), p + Vector2(k * 0.8, -10), Color("7d5a34", 0.7), 0.7, true)
	c.draw_line(p + Vector2(-3, -10.4), p + Vector2(3, -10.4), Color("6a4a2a"), 1.6, true)

func _draw_hole(c: CanvasItem, p: Vector2, out: float) -> void:
	c.draw_set_transform(p, 0.0, Vector2(1.0, 0.5))
	c.draw_circle(Vector2.ZERO, 9.0, Color("e6cdf2"), true, -1.0, true)
	c.draw_circle(Vector2(0, 1), 7.0, Color("4a2f5e"), true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO)
	if out <= 0.02:
		return
	var h := 6.0 * out
	var look: float = signf(main.ppos.x - p.x)
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-5, 2.4), p + Vector2(-5.4, 2 - h * 0.6), p + Vector2(-3, 1 - h), p + Vector2(3, 1 - h), p + Vector2(5.4, 2 - h * 0.6), p + Vector2(5, 2.4)]), Color("e58a6a"))
	c.draw_line(p + Vector2(-3, 1.6 - h), p + Vector2(3, 1.6 - h), Color("f7b795"), 1.2, true)
	for k in [-2.4, 2.4]:
		var e := p + Vector2(k, -1.6 - h * 1.25)
		c.draw_line(p + Vector2(k, 1 - h), e, Color("e58a6a"), 1.0, true)
		c.draw_circle(e, 1.9, Color.WHITE, true, -1.0, true)
		c.draw_circle(e + Vector2(look * 0.7, 0.2), 0.95, Color("241a30"), true, -1.0, true)

func _draw_pipe(c: CanvasItem, p: Vector2) -> void:
	_shade(c, p + Vector2(0, 1), 11.0)
	c.draw_rect(Rect2(p.x - 5, p.y - 20, 10, 20), Color("4b4f58"))
	c.draw_rect(Rect2(p.x - 5, p.y - 20, 3, 20), Color("6c717c"))
	c.draw_rect(Rect2(p.x + 3, p.y - 20, 2, 20), Color("33363d"))
	for y in [-3.0, -14.0]:
		c.draw_rect(Rect2(p.x - 6.5, p.y + y, 13, 3), Color("3a3d45"))
		c.draw_line(p + Vector2(-6.5, y), p + Vector2(6.5, y), Color("868b96"), 0.8, true)
	var lift := 4.0 * maxf(0.0, 1.0 - knock / 0.18)
	if lift > 0.0:
		_halo(c, p + Vector2(0, -21), 13.0, Color("ff9a50"), 1.2)
	c.draw_line(p + Vector2(-5, -20.6), p + Vector2(5, -20.6), Color("ff9a50"), 1.0, true)
	c.draw_set_transform(p + Vector2(0, -22.0 - lift), 0.0, Vector2(1.0, 0.45))
	c.draw_circle(Vector2(0, 2), 8.5, Color("33363d"), true, -1.0, true)
	c.draw_circle(Vector2.ZERO, 8.5, Color("b08a4e"), true, -1.0, true)
	c.draw_circle(Vector2.ZERO, 5.0, Color("8a6836"), true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO)
	c.draw_circle(p + Vector2(0, -24.5 - lift), 1.8, Color("e0bd7c"), true, -1.0, true)

func _draw_gull(c: CanvasItem, i: int) -> void:
	var j := maxf(0.0, sin(clampf((hop - i * 0.07) / 0.4, 0.0, 1.0) * PI)) * 7.0
	var g := Vector2(float(gx[i]), 34.2) * TS
	_shade(c, g + Vector2(0, 0.5), 7.0)
	var p := g + Vector2(0, -7.0 - j)
	# whatever it is that they're looking at, it isn't you
	var f := -1.0 if main.ppos.x > g.x else 1.0
	for k in [-1.3, 1.5]:
		c.draw_line(p + Vector2(k, 3), p + Vector2(k, 7), Color("e89a4a"), 1.0, true)
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-f * 3, -1.5), p + Vector2(-f * 10, 0.4), p + Vector2(-f * 3, 2.6)]), Color("3d434e"))
	c.draw_set_transform(p, 0.0, Vector2(1.0, 0.72))
	c.draw_circle(Vector2.ZERO, 5.4, Color("f4f6f8"), true, -1.0, true)
	c.draw_circle(Vector2(-f * 1.4, -1.0), 4.0, Color("9aa6b6"), true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO)
	if j > 0.5:
		for k in [-1.0, 1.0]:
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(k * 2, -2), p + Vector2(k * 11, -8), p + Vector2(k * 6, 1)]), Color("c3ccd8"))
	c.draw_line(p + Vector2(f * 3.4, -1), p + Vector2(f * 4.4, -6), Color("f4f6f8"), 3.2, true)
	var h := p + Vector2(f * 4.8, -7.0)
	c.draw_circle(h, 3.0, Color("f8fafb"), true, -1.0, true)
	c.draw_line(h + Vector2(f * 2.4, 0.3), h + Vector2(f * 6.0, 1.0), Color("f0a840"), 1.6, true)
	c.draw_circle(h + Vector2(f * 0.9, -0.6), 0.75, Color("1d2230"), true, -1.0, true)

func _draw_sign(c: CanvasItem, p: Vector2) -> void:
	_shade(c, p, 7.0)
	c.draw_rect(Rect2(p.x - 1.2, p.y - 22, 2.4, 22), Color("7a4f2c"))
	c.draw_rect(Rect2(p.x - 9, p.y - 31, 18, 12), Color("7a4f2c"))
	c.draw_rect(Rect2(p.x - 8, p.y - 30, 16, 10), Color("f6e3b4"))
	# an arrow, to where the front is
	c.draw_line(p + Vector2(5, -25), p + Vector2(-4, -25), Color("b8432f"), 1.6, true)
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-6.4, -25), p + Vector2(-2.6, -28), p + Vector2(-2.6, -22)]), Color("b8432f"))

func _draw_stool(c: CanvasItem, p: Vector2, g: float, s: float) -> void:
	if g > 0.0:
		_halo(c, p + Vector2(0, -7) * s, 18.0 * s, Color("8ff5e0"), g)
	c.draw_line(p, p + Vector2(0.6, -6) * s, Color("b9b4a0").lerp(Color("e6fff6"), g), 2.6 * s, true)
	var cap := Color("6f7a74").lerp(Color("a8fbe6"), g)
	var pts := PackedVector2Array()
	for k in 11:
		var a := PI + PI * k / 10.0
		pts.append(p + Vector2(0.6 + cos(a) * 6.0, -6.0 + sin(a) * 5.4) * s)
	c.draw_colored_polygon(pts, cap)
	c.draw_line(p + Vector2(-5.2, -6) * s, p + Vector2(6.4, -6) * s, cap.darkened(0.3), 1.0, true)
	for k in [Vector2(-2, -8.4), Vector2(2.4, -9.4)]:
		c.draw_circle(p + k * s, 0.9 * s, cap.lightened(0.45), true, -1.0, true)

func _draw_vane(c: CanvasItem, p: Vector2, a: float) -> void:
	_shade(c, p, 6.5)
	c.draw_rect(Rect2(p.x - 1.6, p.y - 15, 3.2, 15), Color("9aa79a"))
	c.draw_rect(Rect2(p.x - 1.6, p.y - 15, 1.2, 15), Color("c6d2c4"))
	c.draw_rect(Rect2(p.x - 4, p.y - 2.4, 8, 2.6), Color("8b988b"))
	# a flat stone bird, seen turning: wide from the side, narrow from the front
	var f := Vector2(cos(a), sin(a) * 0.5)
	var b := p + Vector2(0, -19)
	var w := Vector2(-f.y, f.x * 0.5).normalized() * 3.6
	c.draw_colored_polygon(PackedVector2Array([b + f * 8.0, b + w, b - f * 5.0, b - w]), Color("dfe8da"))
	c.draw_colored_polygon(PackedVector2Array([b - f * 3.0, b - f * 9.0 + w * 0.9, b - f * 7.0, b - f * 9.0 - w * 0.9]), Color("a9b6a6"))
	c.draw_circle(b + f * 5.2 + Vector2(0, -1.4), 2.3, Color("eef4ea"), true, -1.0, true)
	c.draw_line(b + f * 7.0 + Vector2(0, -1.2), b + f * 10.4 + Vector2(0, -0.6), Color("c9a561"), 1.5, true)

func _seq(n: Dictionary, what: String, rows: Array) -> void:
	var id := "pr_" + what
	var to := []
	for i in range(rows.size() - 1, -1, -1):
		n["%s_%d" % [id, i + 1]] = { "who": rows[i][0], "t": rows[i][1], "to": "", "prod": what }
		to.append(["%s>=%d" % [id, i + 1], "%s_%d" % [id, i + 1]])
	n[id] = { "set": [id + "+1"], "branch": to }

func nodes() -> Dictionary:
	var n := { }
	_seq(n, "lamps", [["sys", "Five reed lamps, floating by the quay. The nearest one lights as you come up to it, and goes out when you've gone by. It's a very small parade, for one."],
		["quill", "They've just done that back to you, in the order that you did it. I believe that it's 'hello.'"],
		["sys", "You go along them, and hop back one, to be difficult. There's a pause. They do that too, hop and all."],
		["sys", "The lamps do your walk back to you. You hadn't known that you walked like that."]])
	_seq(n, "hopper", [["sys", "A round hole in the salt, about as wide as a cup. Somebody was looking out of it. Now somebody's looking out of that one."],
		["quill", "It's behind you, Ambassador. No. It isn't, now."],
		["sys", "You leave a crumb of ship's biscuit by the hole, and look at the sky for a bit. When you look down there's no crumb, and there's a very small shell where it was. It seems to be your change."],
		["sys", "This hole is empty. It's looking at you out of another one, in case you'd like to try there."]])
	_seq(n, "pipe", [["sys", "An iron speaking-pipe with a cap on, that goes down to the foundry. You knock on it, once. After a moment, something knocks twice."],
		["sys", "You knock twice. It knocks three times. It's a busy foundry. Somebody has put something heavy down to do this."],
		["sys", "You knock three times, and it knocks four. Then the cap lifts a little, and a voice a long way down says, very politely, 'Is this about the ladder?'"],
		["quill", "That's one more than you did, again. I don't think that you can win this, Ambassador. They've got a whole shift."]])
	_seq(n, "gulls", [["sys", "Four gulls, on the boards. They're all looking at something else. You'd have said that they were further off a moment ago."],
		["quill", "They only move when you aren't looking. I was looking the whole time. They don't seem to count me."],
		["sys", "You turn your back, and count to five, and turn round. They're four gulls who have never moved in their lives."],
		["sys", "You show them your hands. No sandwich. They'd like it known that they never mentioned a sandwich."]])
	_seq(n, "queue", [["sys", "You join the queue. 'What's it for?' you ask. 'We'll know when we get there,' says the one in front. The one at the front has a look, says 'Oh, that's GOOD,' and goes round to the back."],
		["sys", "The queue moves up. 'What was it?' you ask the one who's just been. 'I wouldn't want to spoil it,' they say. 'I'm going again.'"],
		["sys", "It's your turn. At the front there's a small card, on a string. It says THANK YOU FOR QUEUEING. On the back it says NO, THANK YOU."],
		["quill", "I've been round twice, Ambassador. It was better the second time. I knew what I was waiting for."]])
	_seq(n, "stools", [["sys", "Pale toadstools, in a row along a root. They were lit, until you came. Now they aren't. You have the feeling of having walked in on something."],
		["sys", "You stand quite still. The one at the far end comes on, and then the one beside it. It's like being discussed."],
		["quill", "I've turned my own light down, Ambassador. It seemed only polite. That one's just turned up."],
		["sys", "You stand still, and they come on along the row. They've stopped pretending that they weren't going to."]])
	_seq(n, "vanes", [["sys", "Four small stone birds on posts, the kind that turn with the wind. There isn't any wind. They're all pointing at you."],
		["sys", "You take a step to the left. So do they, in a manner of speaking. The last one's a bit behind the others, and hurries."],
		["quill", "They're pointing at me, now. I don't know what one does. I've pointed back."],
		["sys", "You bow to the birds. They're stone, so they can't. All four of them look as if they'd like you to know that they would."]])
	return n
