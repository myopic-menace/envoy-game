extends RefCounted

# The Canyon Run: down the canyon with the wind behind you, and Tully beside you. Three
# gates, and the third is the line. The canyon is the same every time, so it can be learned.
# Distances are in canvas points down the canyon; g is the activity (minigames.gd).

const LONG := 5400.0
const GATES := [1750.0, 3600.0, 5400.0]
const AT := 292.0 # where on the screen you are
const SLIP := 30.0 # half a gate
const HOT := 128.0 # faster than this and a gate catches you
const CHEER := ["jubb_citizen_a", "nim_citizen_a", "jubb_citizen_b", "nim_child", "nim_citizen_b"]

var down := 0.0
var x := 320.0
var vx := 0.0
var speed := 0.0
var clock := 0.0
var ready := 2.4 # the flag
var bump := 0.0 # nothing else can hit you for a moment
var bumps := 0
var hot := 0
var flags := 0.0
var her := 0.0
var her_x := 372.0
var her_v := 0.0
var her_stop := 0.0
var her_done := 0.0
var through := 0
var over := 0.0
var won := false
var rocks := []
var winds := []
var told := {}
var dust := []

var bend := [0.0, 1.0] # which canyon it is

func mid(y: float) -> float:
	return 320.0 + 66.0 * (sin(y / 330.0 + bend[0]) - sin(bend[0])) + 34.0 * (sin(y / 171.0 + bend[1]) - sin(bend[1]))

func half(y: float) -> float:
	var h := 158.0 + 16.0 * sin(y / 230.0)
	for q in GATES:
		h = lerpf(minf(h, 58.0), h, smoothstep(40.0, 230.0, absf(y - q)))
	return h

func _init(another := false) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 3340 # Rule 3,340: there's no minimum
	if another:
		r.randomize()
		bend = [r.randf_range(-0.6, 0.6), r.randf() * TAU]
	var y := 420.0
	while y < LONG - 230.0:
		if GATES.all(func(q): return absf(y - q) > 215.0):
			var size := r.randf_range(17.0, 30.0)
			var side := r.randf_range(-0.72, 0.72)
			rocks.append([Vector2(mid(y) + side * (half(y) - size), y), size, r.randi() % 2])
			if r.randf() < 0.42:
				winds.append([Vector2(mid(y) - signf(side) * r.randf_range(48.0, 92.0), y - 40.0), r.randf_range(150.0, 210.0)])
		y += r.randf_range(118.0, 172.0)

func update(g, d: float) -> void:
	var main = g.main
	if ready > 0.0:
		if ready > 2.3:
			g.say("bolo", "Riders! The canyon doesn't move! TRY to remember that!", true)
		ready -= d
		if ready <= 0.0:
			main._sfx("launch", -8)
			main._rumble(0.2, 0.3, 0.2)
			g.say("tully", "See you at the bottom!", true)
		return
	if over > 0.0:
		over -= d
		down += speed * d
		speed = move_toward(speed, 40.0, 60.0 * d)
		if over <= 0.0:
			g.race_done(won, clock, bumps, hot)
		return
	clock += d
	bump = maxf(0.0, bump - d)
	flags = maxf(0.0, flags - d)
	var stick := Input.get_vector("left", "right", "up", "down")
	g.thrust = stick
	var soft: bool = g._relaxed()
	var want := 112.0 + 40.0 * maxf(0.0, -stick.y) - 62.0 * maxf(0.0, stick.y)
	if Input.is_action_pressed("ok"):
		want = 48.0
	var windy := false
	for w in winds:
		if absf(x - w[0].x) < 24.0 and down > w[0].y and down < w[0].y + w[1]:
			windy = true
	if windy:
		want += 58.0
		if not told.has("wind"):
			told["wind"] = true
			g.say("quill", "That's the wind, Ambassador. I'd stay in it, if I were you.")
	speed = move_toward(speed, want, (190.0 if want < speed else (120.0 if windy else 62.0)) * d)
	vx += stick.x * 330.0 * d
	vx *= exp(-1.9 * d)
	x += vx * d
	down += speed * d
	_walls(g, soft)
	for r in rocks:
		var off: Vector2 = Vector2(x, down) - r[0]
		var gap: float = off.length() - r[1] * (0.86 if soft else 1.0) - 9.0
		if gap < 0.0 and bump <= 0.0:
			_hit(g, 150.0 * signf(off.x if absf(off.x) > 1.0 else mid(down) - x), 26.0)
		elif gap < 9.0 and bump <= 0.0 and speed > 120.0 and not told.has(r):
			told[r] = true
			g.say(["tully", "bolo", "tully", "quill"][told.size() % 4], ["Close! CLOSE! I love it!", "They BREATHED on it! They breathed on the ROCK!", "It didn't move! I TOLD you!", "I should like to have a little more paint left, Ambassador."][told.size() % 4])
	# the other skiff is somebody's as well
	if bump <= 0.0 and Vector2(x - her_x, down - her).length() < 20.0:
		var push := signf(x - her_x) if absf(x - her_x) > 0.5 else 1.0
		vx += push * 70.0
		bump = 0.35
		main._sfx("clatter", -14)
		g.say("tully", ["HA! That's allowed!", "Mind the paint! It's MY paint now!"][bumps % 2])
	_tully(g, d, soft)
	if through < GATES.size() and down >= GATES[through]:
		_gate(g, soft)
	for q in dust:
		q[1] -= d
	dust = dust.filter(func(q): return q[1] > 0.0)
	if not main.fx_off and dust.size() < 40 and int(clock * 24.0) != int((clock - d) * 24.0):
		dust.append([Vector2(x + randf_range(-6, 6), down - 12.0), 0.9])

func _hit(g, away: float, left: float) -> void:
	vx = away
	speed = minf(speed, left)
	bump = 0.9
	bumps += 1
	g.struggle += 1
	g.flash = 0.4 if g.main._c("flash") == 1 else 0.0
	g.main._sfx("dart", -2)
	g.main._rumble(0.3, 0.4, 0.15)
	g.burst(Vector2(x, AT), Color("d98a55"), 12)
	g.say(["bolo", "tully", "bolo", "quill"][bumps % 4], ["The ROCK is unhurt!", "They don't move! I've ASKED them!", "Ooh! That one's been there nine hundred YEARS!", "That was a rock, Ambassador. There are others."][bumps % 4], true)

func _walls(g, soft: bool) -> void:
	var room := half(down) - 11.0
	var off := x - mid(down)
	if absf(off) <= room:
		return
	x = mid(down) + signf(off) * room
	if bump <= 0.0 and (absf(vx) > 55.0 or room < 70.0):
		_hit(g, -signf(off) * 95.0, 52.0 if soft else 40.0)
	else:
		vx = -signf(off) * 30.0

func _gate(g, soft: bool) -> void:
	through += 1
	var last := through == GATES.size()
	if speed > HOT + (18.0 if soft else 0.0) and not last:
		hot += 1
		speed = 46.0
		flags = 1.4
		g.main._sfx("back", -4)
		g.say("tully", ["That's not a gate any more! That's a HAT!", "Brake BEFORE it! Before! It's in the NAME!"][hot % 2], true)
	else:
		g.main._sfx("mission", -8)
		g.burst(Vector2(x, AT), Color("ffd27a"), 14)
		if not last:
			g.say("bolo", "Gate %s! And %s!" % [["", "one", "two"][through], "the BURROW'S in front" if down > her else "TULLY'S in front"], true)
	if last:
		won = her < LONG
		over = 2.2
		g.main._sfx("sting_done" if won else "back", -6)
		g.main._rumble(0.3, 0.3, 0.3)
		g.say("bolo", "The BURROW! The burrow, by... by SOME! Somebody MEASURE it!" if won else "TULLY! But what a RUN! What a run, from somebody with only TWO ARMS!", true)

# She's quick, and she's never once braked for the last gate.
func _tully(g, d: float, soft: bool) -> void:
	if her >= LONG:
		her += her_v * d
		her_v = move_toward(her_v, 30.0, 60.0 * d)
		return
	var next: float = GATES[-1]
	for q in GATES:
		if her < q:
			next = q
			break
	var pace := 104.0 if soft else 126.0
	# a race that's still a race: she can't resist waiting, or catching up
	pace *= 1.0 + clampf((down - her) / 2600.0, -0.07, 0.10)
	if next - her < 120.0 and next < LONG:
		pace = minf(pace, 92.0)
	if her_stop > 0.0:
		her_stop -= d
		pace = 0.0
	her_v = move_toward(her_v, pace, (260.0 if pace < her_v else 80.0) * d)
	her += her_v * d
	if her > LONG - 190.0 and not told.has("kiss"):
		told["kiss"] = true
		her_stop = 2.6 if g.main.S.get("g_tip_race", false) or soft else 1.7
		her_v = 14.0
		if absf(her - down) < 330.0:
			g.main._sfx("dart", -6)
			g.say("tully", "Too hot! Too HOT! Hello, rock!", true)
	var line := mid(her + 60.0) + 40.0 * sin(her / 210.0) * clampf((half(her + 60.0) - 60.0) / 60.0, 0.0, 1.0)
	for r in rocks:
		var ahead: float = r[0].y - her
		if ahead > -30.0 and ahead < 130.0 and absf(line - r[0].x) < r[1] + 22.0:
			line = r[0].x + (r[1] + 26.0) * (1.0 if r[0].x < mid(r[0].y) else -1.0)
	her_x = lerpf(her_x, line, 1.0 - exp(-d * 3.2))
	if her >= LONG:
		g.say("bolo", "TULLY'S HOME! Is anybody ELSE coming?", true)

# ------------------------------------------------------------------ the picture
func sy(y: float) -> float:
	return AT - (y - down)

func _skiff(g, c: CanvasItem, p: Vector2, lean: float, v: float, col: Color) -> void:
	var tex: Texture2D = g.main._img("spr/sand_skiff.png")
	c.draw_texture_rect(tex, Rect2(p.x - 10, p.y - 13, 30, 40), false, Color(0.30, 0.10, 0.06, 0.4))
	c.draw_set_transform(p, 0.0 if g.main.fx_off else lean, Vector2.ONE)
	c.draw_texture_rect(tex, Rect2(-15, -22, 30, 40), false, col)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if v > 150.0:
		for k in [-1.0, 1.0]:
			c.draw_line(p + Vector2(k * 15.0, 4), p + Vector2(k * 19.0, 4.0 + (v - 130.0) * 0.6), Color(1, 0.95, 0.85, 0.45), 1.5, true)

func draw(g, c: CanvasItem) -> void:
	var main = g.main
	var sand: Texture2D = main._img("ground/race_track.jpg")
	var off := fposmod(down, 256.0)
	for gx in 3:
		for gy in 3:
			c.draw_texture_rect(sand, Rect2(gx * 256, gy * 256 - 256.0 + off, 256, 256), false)
	# the wind, where you can see it
	for w in winds:
		if sy(w[0].y) < 0.0 or sy(w[0].y + w[1]) > 400.0:
			continue
		for k in 9:
			var u := fposmod((0.0 if main.fx_off else clock * 1.5) + k * 0.231, 1.0)
			var p := Vector2(w[0].x + (k % 5 - 2) * 9.0, sy(w[0].y + u * w[1]))
			c.draw_line(p, p + Vector2(0, 26), Color(1, 1, 0.94, 0.55 * sin(u * PI)), 2.0, true)
		for k in 3:
			var q := Vector2(w[0].x, sy(w[0].y + w[1] * (0.25 + k * 0.25)))
			c.draw_polyline(PackedVector2Array([q + Vector2(-9, 6), q + Vector2(0, -3), q + Vector2(9, 6)]), Color(1, 1, 1, 0.5), 2.0, true)
	for q in dust:
		var u: float = 1.0 - q[1] / 0.9
		c.draw_circle(Vector2(q[0].x, sy(q[0].y)), 3.0 + u * 9.0, Color(1.0, 0.82, 0.58, 0.28 * (1.0 - u)), true, -1.0, true)
	for r in rocks:
		var y := sy(r[0].y)
		if y < -50.0 or y > 450.0:
			continue
		c.draw_circle(Vector2(r[0].x + 4, y + 5), r[1], Color(0.32, 0.14, 0.08, 0.34), true, -1.0, true)
		var rw: float = r[1] * 2.35
		c.draw_texture_rect_region(main._img("spr/canyon_rock_a.png"), Rect2(r[0].x - rw / 2.0, y - rw * 0.36, rw, rw * 0.72), Rect2(0, 93, 240, 127))
	_canyon(g, c)
	for i in GATES.size():
		_flags(g, c, GATES[i], i)
	if absf(sy(her) - 200.0) < 260.0:
		_skiff(g, c, Vector2(her_x, sy(her)), clampf((mid(her + 60.0) - her_x) / 90.0, -0.3, 0.3), her_v, Color(0.72, 0.92, 1.0))
	_skiff(g, c, Vector2(x, AT), clampf(vx / 130.0, -0.45, 0.45), speed, Color(1, 0.6, 0.6) if g.flash > 0.0 else Color.WHITE)
	# how far, and who's in front
	c.draw_rect(Rect2(612, 70, 4, 250), Color(0.08, 0.05, 0.10, 0.6))
	for q in GATES:
		c.draw_rect(Rect2(606, 320.0 - 250.0 * q / LONG, 16, 2), Color("ffd27a"))
	c.draw_circle(Vector2(614, 320.0 - 250.0 * minf(her, LONG) / LONG), 5.0, Color("8fd0ee"), true, -1.0, true)
	c.draw_circle(Vector2(614, 320.0 - 250.0 * minf(down, LONG) / LONG), 5.0, Color("fff0d8"), true, -1.0, true)
	g._hud(c, "Gate %d of 3      %s" % [mini(through + 1, 3), "In front" if down >= her else "Tully's in front"], "Time %d" % int(clock))
	c.draw_rect(Rect2(270, 8, 90, 8), Color(1, 1, 1, 0.15))
	c.draw_rect(Rect2(270, 8, clampf(speed / 210.0, 0, 1) * 90, 8), Color("efa8c8") if speed > HOT else Color("86dccb"))
	c.draw_rect(Rect2(270.0 + 90.0 * HOT / 210.0, 5, 1.5, 14), Color("f0f4fa"))
	if main._c("cb") == 1 and speed > HOT:
		main._txt(c, Vector2(366, 17), "too fast for a gate", 11, Color("f0f4fa"))
	c.draw_rect(Rect2(0, 372, 640, 28), Color(0.07, 0.10, 0.18, 0.78))
	main._txt(c, Vector2(150, 391), g._keys("{steer} up: lean into it. Down: ease off."), 13, Color("f0f4fa"))
	main._btn(c, Vector2(462, 386), "A", "Brake hard")
	if ready > 0.0:
		main._ctxt(c, 190, "Ready..." if ready > 0.8 else "Steady...", 26, Color("fff0d8"))

func _canyon(g, c: CanvasItem) -> void:
	var main = g.main
	for side in [-1.0, 1.0]:
		var edge := PackedVector2Array()
		var inner := PackedVector2Array()
		for k in 24:
			var y := -20.0 + k * 20.0
			var wy := down + AT - y
			edge.append(Vector2(mid(wy) + side * half(wy), y))
		inner = edge.duplicate()
		var far := 700.0 if side > 0.0 else -60.0
		edge.append(Vector2(far, edge[-1].y))
		edge.append(Vector2(far, edge[0].y))
		c.draw_colored_polygon(edge, Color("6e2f1d"))
		for k in 3:
			var ln := PackedVector2Array()
			for p in inner:
				ln.append(p + Vector2(side * (3.0 + k * 11.0), 0))
			c.draw_polyline(ln, [Color("e39a5c"), Color("a5502f"), Color("8a3f26")][k], [4.0, 9.0, 8.0][k], true)
		c.draw_polyline(inner, Color(0.25, 0.08, 0.05, 0.5), 3.0, true)
		# rocks along the rim, and everybody who's come to watch
		var first := int(floor((down + AT - 420.0) / 58.0))
		for k in range(first, first + 10):
			var wy := k * 58.0
			var px: float = mid(wy) + side * (half(wy) + 34.0)
			var y := sy(wy)
			var n := absi(k * 7 + int(side)) % 5
			if n < 2:
				var w := 46.0 + n * 14.0
				var tx: Texture2D = main._img("spr/canyon_rock_%s.png" % ["a", "b"][n])
				var h := w * tx.get_height() / tx.get_width()
				c.draw_texture_rect(tx, Rect2(px - w / 2.0, y - h * 0.7, w, h), false, Color(0.92, 0.84, 0.86))
			else:
				var hop := 0.0 if main.fx_off else absf(sin(clock * 5.0 + k * 1.9)) * (7.0 if absf(y - AT) < 110.0 else 2.0)
				var q: Texture2D = main._char(CHEER[(k + n) % 5])
				var tall: float = 96.0
				c.draw_circle(Vector2(px, y + 1.0), 9.0, Color(0.15, 0.05, 0.05, 0.35), true, -1.0, true)
				main._fig(c, q, Rect2(px - 21, y - 40.0 - hop, 42, 42), Rect2(192.0 if side < 0.0 else 96.0, 0, 96, tall))

func _flags(g, c: CanvasItem, y: float, i: int) -> void:
	var p := Vector2(mid(y), sy(y))
	if p.y < -60.0 or p.y > 460.0:
		return
	if i == 2:
		for k in 16:
			c.draw_rect(Rect2(p.x - 58.0 + k * 7.25, p.y + 6.0 + (k % 2) * 6.0, 7.25, 6.0), Color("fff0d8"))
			c.draw_rect(Rect2(p.x - 58.0 + k * 7.25, p.y + 12.0 - (k % 2) * 6.0, 7.25, 6.0), Color("3a1a18"))
	var torn: bool = flags > 0.0 and through == i + 1
	for side in [-46.0, 46.0]:
		c.draw_line(p + Vector2(side, 22), p + Vector2(side, -26), Color("7a3a22"), 7.0, true)
		c.draw_line(p + Vector2(side - 1, 22), p + Vector2(side - 1, -26), Color("e8b26a"), 2.0, true)
		c.draw_circle(p + Vector2(side, -29), 5.0, Color("f2c14e"), true, -1.0, true)
	for k in 9:
		var fx := -40.0 + k * 10.0
		var fy := -26.0 + 9.0 * sin((k + 0.5) / 9.0 * PI)
		var at := p + Vector2(fx, fy)
		if torn:
			at = Vector2(x - 18.0 + k * 4.5, AT - 14.0 + sin(k * 2.1 + clock * 9.0) * 6.0)
		c.draw_colored_polygon(PackedVector2Array([at + Vector2(-5, 0), at + Vector2(5, 0), at + Vector2(sin(clock * 4.0 + k) * 2.0, 12)]), [Color("e2563b"), Color("f2c14e"), Color("3fb5a8"), Color("fff0d8")][k % 4])
