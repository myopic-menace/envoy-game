extends RefCounted

# Shuffleboard, as they play it on the green. Everybody has exactly the same number of
# points, and the whole art of it is to finish with that many yourself. g is the activity
# (minigames.gd).

const LANE := Rect2(66, 119, 498, 172)
const ZONES := [[330.0, 378.0, 2], [378.0, 424.0, 4], [424.0, 466.0, 6], [466.0, 504.0, 8], [504.0, 540.0, 10]]
const EVEN := 30 # what everybody else has got
const DISCS := 6
const R := 13.0
const DRAG := 150.0
const START := 104.0
const NEAR := 110.0 # how far the gentlest push goes, and the hardest
const FAR := 478.0

var hand := 205.0
var discs := [] # [where, how fast, is it a pie, where it was put]
var left := DISCS
var power := 0.0
var filling := false
var up := true
var sliding := false
var slide_t := 0.0
var over := 0.0
var at := 0.0
var was := 0
var spoilt := 0
var hit_t := 0.0

const SAYS := {
	"start": ["gerald", "We've all got thirty, Ambassador. We've always got thirty. Do take as long as you like."],
	"pies": ["lunch", "I've only put them there to COOL! They're not in the way! You can go round! You can go BETWEEN!"],
	"pie": ["lunch", "The PLUM! ...It's all right! It's still a pie! It's only a more surprised one!"],
	"off": ["magn", "...That one's gone in the flower bed. I'll get it. I like getting it."],
	"ten": ["gerald", "Oh, very fine. A little TOO fine, if I may say so. Somebody will have to go down."],
	"over": ["gerald", "Thirty-odd! Oh dear. You're winning. Don't worry, it happens to everyone. You can always knock one off."],
	"near": ["magn", "...You're close. I'm holding my breath. I don't have one. I'm holding somebody's."],
	"short": ["lunch", "That's a shy one! I like the shy ones! It doesn't count, but it can WATCH!"],
	"even": ["gerald", "THIRTY! Ladies and gentlemen, it's a DRAW! It's a forty-two-way DRAW! Oh, do stand up, everybody! Oh, well PLAYED!"],
	"close": ["gerald", "So close. We'll all just move over a bit. There. You'd never know."],
	"far": ["lunch", "You're only a BIT different! Everyone's a bit different! Have a pasty!"],
}

func say(g, k: String, now := false) -> void:
	g.say(SAYS[k][0], SAYS[k][1], now)

func begin(g) -> void:
	if g.twist:
		for p in [Vector2(402, 165), Vector2(446, 235), Vector2(486, 185)]:
			discs.append([p, Vector2.ZERO, true, p])
	say(g, "pies" if g.twist else "start", true)

static func worth(x: float) -> int:
	for z in ZONES:
		if x >= z[0] and x < z[1]:
			return z[2]
	return 0

func total() -> int:
	var n := 0
	for q in discs:
		if not q[2]:
			n += worth(q[0].x)
	return n

func _still() -> bool:
	return discs.all(func(q): return q[1] == Vector2.ZERO)

func _pies_moved() -> int:
	return spoilt + discs.filter(func(q): return q[2] and q[0].distance_to(q[3]) > 6.0).size()

func _roll(g, d: float) -> void:
	for q in discs:
		var v: Vector2 = q[1]
		q[0] += v * d
		var s := v.length() - DRAG * (1.6 if q[2] else 1.0) * d
		q[1] = v.normalized() * s if s > 2.0 else Vector2.ZERO
		if q[0].y < LANE.position.y + R and q[1].y < 0.0 or q[0].y > LANE.end.y - R and q[1].y > 0.0:
			q[1].y = -q[1].y * 0.6
			q[0].y = clampf(q[0].y, LANE.position.y + R, LANE.end.y - R)
	for i in discs.size():
		for j in range(i + 1, discs.size()):
			var a: Array = discs[i]
			var b: Array = discs[j]
			var gap: Vector2 = b[0] - a[0]
			var reach := (R + 3.0 if a[2] else R) + (R + 3.0 if b[2] else R)
			if gap.length() >= reach or gap == Vector2.ZERO:
				continue
			var n := gap.normalized()
			var ma := 2.5 if a[2] else 1.0
			var mb := 2.5 if b[2] else 1.0
			var inn: float = (a[1] - b[1]).dot(n)
			a[0] -= n * (reach - gap.length()) * mb / (ma + mb)
			b[0] += n * (reach - gap.length()) * ma / (ma + mb)
			if inn <= 0.0:
				continue
			var push := 1.85 * inn / (1.0 / ma + 1.0 / mb)
			a[1] -= n * push / ma
			b[1] += n * push / mb
			if hit_t <= 0.0:
				hit_t = 0.08
				g.main._sfx("step_hard", -4)
				g.main._sfx("tick", -10)
				g.burst(a[0] + n * R, Color("fff0d0"), 5)
			if (a[2] or b[2]) and _pies_moved() == 0:
				say(g, "pie", true)
	for q in discs.duplicate():
		if q[0].x > LANE.end.x + 4.0:
			discs.erase(q)
			spoilt += int(q[2])
			g.main._sfx("step_soft", -4)
			say(g, "pie" if q[2] else "off", true)

func update(g, d: float) -> void:
	var main = g.main
	at += d
	hit_t = maxf(0.0, hit_t - d)
	if over > 0.0:
		over -= d
		if over <= 0.0:
			var n := total()
			var out := absi(n - EVEN)
			var pies := _pies_moved()
			g.result = clampi(100 - out * 5 - pies * 10, 1, 100)
			g.summary = "You: %d. Everybody else: %d. %s" % [n, EVEN, "It's a draw, and it's the best one there has ever been." if out == 0 else "They've each given you a point, or had one off you, so it's a draw." ]
			if g.twist:
				g.summary += " " + ("Not a crumb out of place." if pies == 0 else ("One pie looks surprised." if pies == 1 else "%d pies look surprised." % pies))
			g.done = true
		return
	if sliding:
		slide_t += d
		for i in 2:
			_roll(g, d / 2.0)
		if _still() or slide_t > 8.0:
			sliding = false
			_after(g)
		return
	if not filling:
		var way := Input.get_axis("up", "down")
		if absf(way) > 0.05: # the stick has had its dead middle taken off already
			hand = clampf(hand + way * 95.0 * d, LANE.position.y + R + 2.0, LANE.end.y - R - 2.0)
		if main._just("ok"):
			filling = true
			power = 0.0
			up = true
			main._sfx("tick", -12)
		return
	var fast := 0.42 if g._relaxed() else 0.62
	power += (fast if up else -fast) * d
	if power >= 1.0:
		up = false
	power = clampf(power, 0.0, 1.0)
	if not Input.is_action_pressed("ok") or (not up and power <= 0.0):
		_let_go(g)

func _let_go(g) -> void:
	filling = false
	if power < 0.09:
		power = 0.0 # only a tap, or a change of mind
		return
	was = total()
	left -= 1
	var far := lerpf(NEAR, FAR, power)
	discs.append([Vector2(START, hand), Vector2(sqrt(2.0 * DRAG * far), 0.0), false, Vector2.ZERO])
	sliding = true
	slide_t = 0.0
	g.main._sfx("door", -14)

func _after(g) -> void:
	for q in discs:
		q[1] = Vector2.ZERO
	var n := total()
	if left == 0 or n == EVEN:
		over = 3.2
		say(g, "even" if n == EVEN else ("close" if absi(n - EVEN) <= 4 else "far"), true)
		g.main._sfx("mission" if absi(n - EVEN) <= 4 else "ok", -6)
		if n == EVEN:
			g.burst(Vector2(320, 110), Color("ffe08a"), 30)
		return
	if n > EVEN:
		say(g, "over")
	elif n - was >= 10:
		say(g, "ten")
	elif n != was and EVEN - n <= 8:
		say(g, "near")
	elif n == was and not discs.is_empty() and discs[-1][0].x < ZONES[0][0]:
		say(g, "short")

func draw(g, c: CanvasItem) -> void:
	var main = g.main
	c.draw_texture_rect(main._img("scene/weekend_town.jpg"), Rect2(-20, -30, 720, 450), false, Color(0.62, 0.66, 0.62))
	# the slate
	var s := Rect2(166, 30, 308, 72)
	main._box(c, s.grow(4), Color("6b4a30"), 5)
	main._box(c, s, Color("23302e"), 3)
	var n := total()
	var rows := [["GERALD", EVEN], ["LUNCH", EVEN], ["MAGNIFICENT", EVEN], ["SUSAN", EVEN], ["THE OTHER SUSAN", EVEN], [str(main.pname).to_upper().left(14), n]]
	for i in rows.size():
		var p := s.position + Vector2(12 + (i / 3) * 150, 21 + (i % 3) * 21)
		var mine := i == 5
		var col := Color("ffe9a8") if mine else Color("d5e2da")
		main._txt(c, p, rows[i][0], 12, col)
		c.draw_string(main.font, p, str(rows[i][1]), HORIZONTAL_ALIGNMENT_RIGHT, 134, 13, col)
	# the board
	main._box(c, LANE.grow(9), Color("4a2f1e"), 8)
	main._box(c, LANE.grow(4), Color("8a5a36"), 5)
	c.draw_rect(LANE, Color("c08a55"))
	for i in 8:
		var y := LANE.position.y + i * LANE.size.y / 8.0
		c.draw_rect(Rect2(LANE.position.x, y, LANE.size.x, LANE.size.y / 8.0), Color(0.35, 0.18, 0.06, 0.05 + 0.07 * (i * 5 % 3)))
		c.draw_line(Vector2(LANE.position.x, y), Vector2(LANE.end.x, y), Color(0.25, 0.12, 0.04, 0.28), 1.0)
	for i in ZONES.size():
		var z: Array = ZONES[i]
		c.draw_rect(Rect2(z[0], LANE.position.y, z[1] - z[0], LANE.size.y), Color(1.0, 0.95, 0.82, 0.10 + 0.07 * i))
		c.draw_line(Vector2(z[0], LANE.position.y), Vector2(z[0], LANE.end.y), Color("fff3da", 0.85), 2.0)
		c.draw_string(main.font, Vector2(z[0], LANE.end.y - 8), str(z[2]), HORIZONTAL_ALIGNMENT_CENTER, z[1] - z[0], 16, Color("3a2212"))
	c.draw_line(Vector2(540, LANE.position.y), Vector2(540, LANE.end.y), Color("fff3da", 0.85), 2.0)
	c.draw_line(Vector2(START + 26, LANE.position.y), Vector2(START + 26, LANE.end.y), Color(1, 0.95, 0.85, 0.4), 1.5)
	for q in discs:
		_piece(c, q[0], q[2], 1.0)
	if not sliding and over <= 0.0:
		_piece(c, Vector2(START - (power * 14.0 if filling else 0.0), hand), false, 1.0)
		if not filling:
			c.draw_dashed_line(Vector2(START + 18, hand), Vector2(320, hand), Color(1, 1, 1, 0.35), 1.5, 7.0)
	# how hard
	var bar := Rect2(140, 306, 360, 10)
	main._box(c, bar.grow(3), Color(0.06, 0.08, 0.12, 0.85), 6)
	main._box(c, Rect2(bar.position, Vector2(maxf(6.0, bar.size.x * power), bar.size.y)), Color("ffcf6a"), 5)
	for z in ZONES:
		var k: float = ((z[0] + z[1]) / 2.0 - START - NEAR) / (FAR - NEAR)
		c.draw_rect(Rect2(bar.position.x + bar.size.x * k - 0.75, bar.position.y, 1.5, bar.size.y), Color(1, 1, 1, 0.55))
	g._hud(c, "You: %d. Everybody else: %d" % [n, EVEN], "Discs: %d" % left)
	main._foot(c, "Hold %s, and let go." % main._gl("A"))
	g._d_bits(c)
	g._d_said(c)

func _piece(c: CanvasItem, p: Vector2, pie: bool, a: float) -> void:
	var r := R + 3.0 if pie else R
	c.draw_circle(p + Vector2(1.5, 3), r, Color(0.1, 0.04, 0, 0.35 * a), true, -1.0, true)
	if pie:
		c.draw_circle(p, r, Color("b8c0c4"), true, -1.0, true)
		c.draw_circle(p, r - 2.0, Color("d99a4e"), true, -1.0, true)
		for i in 10:
			c.draw_circle(p + Vector2.from_angle(TAU * i / 10.0) * (r - 3.5), 2.4, Color("eab66c"), true, -1.0, true)
		for k in [-4.0, 0.0, 4.0]:
			c.draw_line(p + Vector2(k, -5), p + Vector2(k, 5), Color("7a3a4a"), 1.8, true)
		return
	c.draw_circle(p, r, Color("16423c"), true, -1.0, true)
	c.draw_circle(p, r - 2.0, Color("2f8f7d"), true, -1.0, true)
	c.draw_circle(p - Vector2(0, 1), r - 6.0, Color("7fd0bd"), true, -1.0, true)
