extends RefCounted

# Three hats down the salt runoff, and everybody walks along beside them to see where the
# water goes. Splash, and whatever's near is pushed away from you. g is the activity
# (minigames.gd). Everything is measured down the ditch, from the pans to the sea.

const LONG := 2500.0
const HALF := 112.0 # from the middle of the ditch to either side
const HAT := 17.0
const APART := 52.0 # no two hats get nearer than this
const REACH := 78.0 # how far a splash gets
const TURN := 1500.0 # where it's supposed to turn off for the pools
const GREY := Color(0.36, 0.47, 0.54, 0.62)
const NAMES := ["You", "Tavi", "Orrel"]
const TINT := [Color("ffe0a0"), Color("a4e6f0"), Color("f2b6cc")]

var hats := [] # [where, how fast, when it got to the sea (or -1), wobble]
var rocks := [] # [where, how big, which way round, leaning]
var rings := [] # [where, how long ago, whose]
var hand := Vector2(320, 150) # on the screen
var cam := -170.0
var wet := 0.0 # until you can splash again
var own := [0.0, 6.0, 9.5] # when the other two next lean over
var at := 0.0
var ready := 2.4
var jam := [0.0, 0.0, 0.0] # how long each has been going nowhere
var over := 0.0
var home := [] # who got there, in order
var bumped := 0
var turned := false
var hinted := false

func begin(_g) -> void:
	for i in 3:
		hats.append([Vector2(mid(0.0) + [0.0, -APART, APART][i], 0.0), Vector2.ZERO, -1.0, randf() * TAU])
	var y := 330.0
	var side := 1.0 if randf() < 0.5 else -1.0
	while y < LONG - 130.0:
		if absf(y - TURN) > 110.0:
			# out in the middle, or up against the side: a hat has to be able to get by
			var lies := randf_range(6.0, 46.0) if randf() < 0.65 else HALF - 4.0
			rocks.append([Vector2(mid(y) + side * lies, y), randf_range(17.0, 24.0), 1.0 if randf() < 0.5 else -1.0, randf_range(-0.4, 0.4)])
		side = -side if randf() < 0.75 else side
		y += randf_range(125.0, 185.0)

func mid(y: float) -> float:
	return 320.0 + (sin(y / 260.0) * 52.0 + sin(y / 101.0) * 16.0) * smoothstep(-60.0, 240.0, y)

func _lean(y: float) -> float:
	return (mid(y + 4.0) - mid(y - 4.0)) / 8.0

# The quick water: a pale line that wanders from side to side of the ditch.
func quick(y: float) -> float:
	return mid(y) + sin(y / 173.0 + 1.1) * 62.0

func _pace(p: Vector2) -> float:
	var off := clampf(absf(p.x - mid(p.y)) / HALF, 0.0, 1.0)
	return 80.0 * (1.0 - 0.5 * off * off) + 34.0 * (1.0 - smoothstep(14.0, 40.0, absf(p.x - quick(p.y))))

func splash(g, where: Vector2, who: int, hard := 1.0) -> bool:
	rings.append([where, 0.0, who])
	g.main._sfx("step_wet" if who == 0 else "spill", -7 if who == 0 else -15)
	var hit := false
	for i in 3:
		var away: Vector2 = hats[i][0] - where
		var far := away.length()
		if far < REACH and hats[i][2] < 0.0:
			if far < 1.0:
				away = Vector2(0, 1)
			hats[i][1] += away.normalized() * lerpf(150.0, 50.0, far / REACH) * hard
			hit = true
	return hit

func place() -> int:
	var before := 0
	for i in [1, 2]:
		if home.has(0):
			before += 1 if home.has(i) and home.find(i) < home.find(0) else 0
		elif home.has(i) or hats[i][0].y > hats[0][0].y:
			before += 1
	return before + 1

func update(g, d: float) -> void:
	var main = g.main
	at += d
	wet = maxf(0.0, wet - d)
	for r in rings:
		r[1] += d
	rings = rings.filter(func(r): return r[1] < 0.9)
	var stick := Input.get_vector("left", "right", "up", "down")
	hand = (hand + stick.limit_length(1.0) * 330.0 * d).clamp(Vector2(70, 50), Vector2(570, 345))
	if over > 0.0:
		over -= d
		if over <= 0.0:
			var p := place()
			g.result = 4 - p
			g.summary = "Three hats, one ditch, and all of them went out to sea. Yours was %s." % ["first", "second", "last"][p - 1]
			g.done = true
		return
	if ready > 0.0:
		if ready > 2.3:
			g.say("orrel", "Hats in the water. Nobody touches a hat. Splashing's allowed.", true)
		ready -= d
		if ready <= 0.0:
			main._sfx("dart", -8)
		return
	if main._just("ok") and wet <= 0.0:
		wet = 0.55 if not g._relaxed() else 0.4
		main._rumble(0.0, 0.25, 0.05)
		var where := hand + Vector2(0, cam)
		if splash(g, where, 0) and hats[1][0].distance_to(where) < REACH * 0.6 and hats[1][2] < 0.0:
			g.say("tavi", "That was MINE! ...No. Go on. It's evidence.")
	for i in [1, 2]:
		own[i] -= d
		if own[i] <= 0.0 and hats[i][2] < 0.0:
			own[i] = randf_range(5.0, 8.0) if not g._relaxed() else randf_range(8.0, 12.0)
			var h: Vector2 = hats[i][0]
			splash(g, h + Vector2(clampf(h.x - quick(h.y + 40.0), -30.0, 30.0), -44.0), i, 0.75)
	for i in 3:
		var y: float = hats[i][0].y
		_float(g, i, d)
		jam[i] = clampf(jam[i] + (d if hats[i][0].y - y < 16.0 * d and hats[i][2] < 0.0 else -d), 0.0, 1.5)
	for q in [[0, 1], [0, 2], [1, 2]]:
		var a: Array = hats[q[0]]
		var b: Array = hats[q[1]]
		var gap: Vector2 = b[0] - a[0]
		# two of them wedged in beside a rock: one goes over the other
		if gap.length() < APART and maxf(jam[q[0]], jam[q[1]]) < 0.8:
			var out := gap.normalized() if gap.length() > 1.0 else Vector2(1, 0)
			var more := (APART - gap.length()) / 2.0
			a[0] -= out * more
			b[0] += out * more
			a[1] -= out * 12.0 * d
			b[1] += out * 12.0 * d
	_talk(g)
	var to: float = clampf(hats[0][0].y - 170.0, -170.0, LONG - 205.0)
	cam = lerpf(cam, to, 1.0 - exp(-d * 3.0))
	if hats[0][2] >= 0.0 and (home.size() == 3 or at - hats[0][2] > 3.5):
		over = 3.2
		main._sfx("mission", -6)
		g.say("tavi", "It's the sea. They've all gone out to SEA.", true)

func _float(g, i: int, d: float) -> void:
	var h: Array = hats[i]
	var p: Vector2 = h[0]
	var v: Vector2 = h[1]
	var want := Vector2(0, _pace(p))
	if h[2] >= 0.0:
		want = Vector2((i - 1) * 9.0, 26.0) # out there it all slows down
	else:
		want.x = _lean(p.y) * v.y + sin(at * 0.9 + h[3]) * 9.0
	# nobody gets so far ahead that there's nothing to watch
	if i > 0:
		want.y *= 1.0 - clampf((p.y - hats[0][0].y) / 900.0, -0.1, 0.22) - (0.14 if g._relaxed() else 0.0)
	v = v.lerp(want, 1.0 - exp(-d * 1.9))
	p += v * d
	if h[2] < 0.0:
		for r in rocks:
			var away: Vector2 = p - r[0]
			var room: float = r[1] + HAT * 0.8
			if away.length() < room:
				var out := away.normalized()
				if absf(out.x) < 0.35:
					# never dead on the middle of it
					var way := (1.0 if p.x >= r[0].x else -1.0) if absf(r[0].x - mid(r[0].y)) < HALF / 2.0 else -signf(r[0].x - mid(r[0].y))
					out = Vector2(0.35 * way, out.y).normalized()
				p = r[0] + out * room
				if v.dot(out) < -25.0:
					g.main._sfx("tick", -10)
					if i == 0:
						bumped += 1
						g.main._rumble(0.2, 0.0, 0.06)
				v = v.slide(out) * 0.9 + out * 14.0
		var wide := HALF - HAT
		var off := p.x - mid(p.y)
		if absf(off) > wide:
			p.x = mid(p.y) + signf(off) * wide
			v.x = -signf(off) * 22.0
			v.y *= exp(-d * 1.2)
		if p.y >= LONG:
			h[2] = at
			home.append(i)
			g.main._sfx("journal" if i == 0 else "step_wet", -6)
			if i == 0:
				g.burst(Vector2(p.x, p.y - cam), Color("bfe6ff"), 16)
	h[0] = p
	h[1] = v

func _talk(g) -> void:
	var t: float = hats[1][0].y
	if not hinted and hats[0][0].y > 260.0:
		hinted = true
		g.say("orrel", "The pale bit's the quick bit. I dug that by accident. I'm quite proud of it.")
	elif t > TURN - 190.0 and t < TURN - 60.0:
		g.say("tavi", "Now watch. The pool's just over there. This is where it turns.", true)
	elif not turned and t > TURN + 90.0:
		turned = true
		g.say("tavi", "...It didn't turn.", true)
	elif turned and t > TURN + 420.0:
		g.say("tavi", "Come on. Come ON! What? I can be wrong and still want to win.")
	elif bumped == 2 and t < TURN - 260.0:
		bumped += 1
		g.say("orrel", "That's salt, that lump. It's not for sale. I leave it there for company.")

func _bank(g, c: CanvasItem, side: int) -> void:
	# cut where the picture begins again, so it can be laid end to end
	var tex: Texture2D = g.main._img("ground/wet_salt.jpg")
	var y := cam - 8.0
	var end := minf(cam + 408.0, LONG - 40.0)
	while y < end:
		var stop := minf(end, (floorf(y / 640.0) + 1.0) * 640.0)
		var base := floorf(y / 640.0) * 640.0
		var pts := PackedVector2Array()
		var uvs := PackedVector2Array()
		var q := y
		while true:
			var x := _edge(q, side)
			pts.append(Vector2(x, q - cam))
			uvs.append(Vector2(clampf(x / 640.0, 0.0, 1.0), (q - base) / 640.0))
			if q >= stop:
				break
			q = minf(stop, q + 14.0)
		var out := -20.0 if side < 0 else 660.0
		for e in [stop, y]:
			pts.append(Vector2(out, e - cam))
			uvs.append(Vector2(0.0 if side < 0 else 1.0, (e - base) / 640.0))
		c.draw_polygon(pts, PackedColorArray([Color(0.86, 0.80, 0.98)]), uvs, tex)
		y = stop
		if stop >= end:
			break
	var line := PackedVector2Array()
	var z := cam - 8.0
	while z < end + 1.0:
		line.append(Vector2(_edge(z, side), z - cam))
		z += 14.0
	if line.size() > 1:
		c.draw_polyline(line, Color(0.10, 0.10, 0.22, 0.45), 9.0, true)
		c.draw_polyline(line, Color(0.93, 0.94, 1.0, 0.85), 3.0, true)

func _edge(y: float, side: int) -> float:
	# it opens out as it reaches the sea
	return clampf(mid(y) + side * (HALF + 260.0 * pow(clampf((y - LONG + 170.0) / 130.0, 0.0, 1.0), 2.0)), -10.0, 650.0)

func draw(g, c: CanvasItem) -> void:
	var main = g.main
	var still: bool = main.fx_off
	g.j_at = at
	c.draw_rect(Rect2(0, 0, 640, 400), Color("26304f"))
	var tex: Texture2D = main._img("ground/shallow_sea.jpg")
	var top := floorf((cam - 4.0) / 640.0) * 640.0
	for k in 2:
		c.draw_texture_rect(tex, Rect2(0, top + k * 640.0 - cam, 640, 640), false, Color(0.50, 0.58, 0.74))
	# the ditch is greyer than the sea it runs into
	var sea := LONG - 60.0 - cam
	if sea > 0.0:
		c.draw_rect(Rect2(0, 0, 640, minf(400.0, sea)), GREY)
	for i in 12:
		c.draw_rect(Rect2(0, sea + i * 10.0, 640, 10), Color(GREY, GREY.a * (1.0 - (i + 0.5) / 12.0)))
	# which way the water's going, and where it's quick
	for i in 34:
		var y := cam - 20.0 + fposmod(i * 61.0 + (0.0 if still else at * 95.0) - cam, 440.0)
		if y > LONG - 60.0:
			continue
		var fast := i % 2 == 0
		var x := quick(y) + (i * 29 % 40) - 20.0 if fast else mid(y) + (i * 71 % 190) - 95.0
		var tall := 34.0 if fast else 14.0
		c.draw_line(Vector2(x, y - cam), Vector2(x + _lean(y) * tall, y + tall - cam), Color(0.88, 0.96, 1.0, 0.55 if fast else 0.20), 2.6 if fast else 1.5, true)
	_bank(g, c, -1)
	_bank(g, c, 1)
	_turning(g, c)
	for r in rocks:
		var p: Vector2 = r[0] - Vector2(0, cam)
		if p.y > -40.0 and p.y < 440.0:
			c.draw_circle(p + Vector2(0, 5), r[1] * 1.12, Color(0.06, 0.08, 0.2, 0.40), true, -1.0, true)
			c.draw_arc(p + Vector2(0, 3), r[1] * 1.2, PI * 1.1, PI * 1.9, 16, Color(1, 1, 1, 0.5), 2.0, true)
			# a lump of salt: the same rock as anywhere, gone white
			c.draw_set_transform(p, r[3], Vector2(r[2], 1))
			c.draw_texture_rect(main._img("spr/moon_rock_a.png"), Rect2(-r[1] * 1.4, -r[1] * 1.25, r[1] * 2.8, r[1] * 2.25), false, Color(1.55, 1.48, 1.62))
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for r in rings:
		var k: float = r[1] / 0.9
		var p: Vector2 = r[0] - Vector2(0, cam)
		for q in 2:
			c.draw_arc(p, 8.0 + (REACH - 8.0) * k * (1.0 - q * 0.35), 0, TAU, 40, Color(TINT[r[2]].lerp(Color.WHITE, 0.5), (1.0 - k) * 0.8), 2.4, true)
	# the three of you, walking along beside it
	var walk := ready <= 0.0 and over <= 0.0
	g._j_fig(c, main._outfit_sheet(), Vector2(48, _beside(0)), 0, walk, 78.0)
	g._j_fig(c, "tavi", Vector2(592, _beside(1)), 0, walk, 74.0)
	g._j_fig(c, "orrel", Vector2(548 if absf(_beside(1) - _beside(2)) < 60.0 else 592, _beside(2)), 0, walk, 82.0)
	var row := [0, 1, 2]
	row.sort_custom(func(a, b): return hats[a][0].y < hats[b][0].y)
	for i in row:
		_hat(g, c, i)
	for i in row:
		_name(g, c, i)
	if over <= 0.0:
		var full := 1.0 - wet / 0.55
		c.draw_arc(hand, 15.0, 0, TAU, 32, Color(0.05, 0.08, 0.2, 0.7), 5.0, true)
		c.draw_arc(hand, 15.0, -PI / 2.0, -PI / 2.0 + TAU * full, 32, Color("ffd27a") if wet <= 0.0 else Color(1, 1, 1, 0.8), 2.6, true)
		c.draw_circle(hand, 2.6, Color("ffd27a"), true, -1.0, true)
	var far := ceili(maxf(0.0, LONG - hats[0][0].y) / 25.0)
	g._hud(c, "To the sea: %d pace%s" % [far, "" if far == 1 else "s"] if far > 0 else "Out to sea", "Your hat: %s" % ["first", "second", "last"][place() - 1])
	main._foot(c, main._gtxt("%s: reach   {A}: splash, and push the hats away from you" % g._steer_word()))
	g._d_bits(c)
	g._d_said(c, true)

func _beside(i: int) -> float:
	# as far as there's anything to stand on
	return minf(clampf(hats[i][0].y - cam + 24.0, 118.0, 338.0), LONG - 112.0 - cam)

func _hat(g, c: CanvasItem, i: int) -> void:
	var p: Vector2 = hats[i][0] - Vector2(0, cam)
	if p.y < -30.0 or p.y > 430.0:
		# somebody's out of sight: say which way
		var up := p.y < 0.0
		p = Vector2(clampf(p.x, 130.0, 510.0), 72.0 if up else 340.0)
		var e := -1.0 if up else 1.0
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(-9, 0), p + Vector2(9, 0), p + Vector2(0, 11 * e)]), TINT[i])
		return
	var still: bool = g.main.fx_off
	var bob := 0.0 if still else sin(at * 3.1 + hats[i][3]) * 1.6
	c.draw_set_transform(p + Vector2(0, 9), 0.0, Vector2(1, 0.45))
	c.draw_circle(Vector2.ZERO, 27.0, Color(0.05, 0.08, 0.22, 0.45), true, -1.0, true)
	c.draw_arc(Vector2.ZERO, 30.0, 0, TAU, 32, Color(1, 1, 1, 0.45), 2.0, true)
	c.draw_set_transform(p + Vector2(0, bob), clampf(hats[i][1].x * 0.004, -0.35, 0.35) + (0.0 if still else sin(at * 2.2 + hats[i][3]) * 0.06), Vector2.ONE)
	c.draw_texture_rect(g.main._img("spr/fun_hat.png"), Rect2(-27, -22, 54, 36), false, TINT[i])
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _name(g, c: CanvasItem, i: int) -> void:
	var p: Vector2 = hats[i][0] - Vector2(0, cam)
	# not under whoever's talking, and not over the buttons
	if p.y + 18.0 < (34.0 + g.said_tall if g.said_t > 0.0 else 27.0) or p.y > 325.0:
		return
	for q in i:
		var gap: Vector2 = hats[q][0] - hats[i][0]
		if absf(gap.x) < 48.0 and absf(gap.y) < 19.0:
			return
	var w: float = g.main.font.get_string_size(NAMES[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
	c.draw_rect(Rect2(p.x - w / 2.0 - 5.0, p.y + 18.0, w + 10.0, 17.0), Color(0.06, 0.08, 0.18, 0.72))
	g.main._txt(c, Vector2(p.x - w / 2.0, p.y + 31.0), NAMES[i], 13, TINT[i])

# Where the water would have to go, if it went to the pools. It's dry.
func _turning(g, c: CanvasItem) -> void:
	var y := TURN - cam
	if y < -140.0 or y > 540.0:
		return
	var x := _edge(TURN, 1)
	c.draw_colored_polygon(PackedVector2Array([Vector2(x + 3, y - 26), Vector2(x + 60, y - 34), Vector2(642, y - 62), Vector2(642, y + 8), Vector2(x + 60, y + 18), Vector2(x + 3, y + 26)]), Color(0.72, 0.72, 0.84, 0.55))
	for i in 9:
		var q := Vector2(x + 18.0 + i * 17.0, y - 4.0 - i * 3.0 + (i * 13 % 23) - 11.0)
		c.draw_line(q, q + Vector2(9 - i % 3 * 7, 7), Color(0.30, 0.30, 0.46, 0.55), 1.4, true)
	c.draw_texture_rect(g.main._img("spr/pool_dim.png"), Rect2(566, y - 118, 110, 82), false)
