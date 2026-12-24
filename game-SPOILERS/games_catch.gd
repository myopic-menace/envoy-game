extends RefCounted

# Holding the basket for a minute, on the pier at Lume. She throws, you run. g is the
# activity (minigames.gd).

const FLOOR := 334.0
const THROWS := 26
const KINDS := {
	"silver": 1, "gold": 1, "long": 1, "antique": 1, "lunch": 3, "boot_wet": 0, "crab": 0,
}
const LINES := {
	"crab": ["ilu", ["That's not a fish! Don't hold it like a fish!", "Oh, she's called Pinch. She's fine. Are YOU fine?"]],
	"boot_wet": ["ilu", ["That's my husband's boot! He's been hopping since spring!", "Left foot? KEEP it. No, throw it. No, keep it!"]],
	"lunch": ["ilu", ["My LUNCH! You caught my LUNCH! I love you! Keep running!"]],
	"antique": ["ilu", ["That one's yesterday's. Put it at the back. It's an antique."]],
	"drop": ["sisi", ["It's getting AWAY! It's got no LEGS and it's getting AWAY!", "You have to be where it's GOING, not where it IS! You're so OLD!", "That one looked at you! It looked right at you!"]],
	"nolunch": ["ilu", ["...That was my lunch. No, no. The river can have it. It looked hungry."]],
	"good": ["sisi", ["You're RUNNING! I didn't know you could RUN!", "You're faster than Orrin! ORRIN is faster than NOTHING!", "Again! Again! Do a big one!"]],
	"kin": ["ilu", ["That's her uncle! Mind his back!", "That's a cousin. They've all got the same laugh.", "That's the one who sings. Don't let him start!", "I don't know who that is. I think he's come for the food."]],
	"two": ["ilu", ["Two at once! It's not cheating, it's a short day!"]],
}

var x := 320.0
var vx := 0.0
var at := 0.0
var next := 1.2
var order := []
var sent := 0
var air := [] # [kind, from, to, how far along, how long, how it turns]
var deck := [] # the ones that got away: [kind, where, how long ago]
var got := 0.0
var fish := 0
var out_of := 0.0
var pinch := 0.0
var pile := []
var heave := 0.0
var row := 0 # caught in a row
var told := 0
var over := 0.0
var last_x := 320.0
var walk := 0.0

var party := false # Pinch has asked everybody

func begin(g) -> void:
	party = g.twist
	order = []
	for i in THROWS:
		order.append(["silver", "gold", "long", "silver"][randi() % 4])
	# the odd things turn up where they always do: never first, never two together
	for q in [[4, "boot_wet"], [8, "crab"], [11, "antique"], [14, "lunch"], [18, "crab"], [21, "boot_wet"], [23, "crab"]]:
		order[clampi(q[0] + randi() % 2, 0, THROWS - 1)] = q[1]
	if party:
		for i in range(2, THROWS):
			if order[i] != "lunch" and randf() < 0.42:
				order[i] = "crab"
	out_of = 0.0
	for k in order:
		out_of += KINDS[k]

func _line(g, k: String, now := false) -> void:
	var l: Array = LINES[k][1]
	told += 1
	g.say(LINES[k][0], l[told % l.size()], now)

func _throw(g, k: String, wide: float) -> void:
	var to := clampf(last_x + wide, 70.0, 570.0)
	if absf(to - last_x) < 60.0:
		to = last_x + (90.0 if last_x < 320.0 else -90.0)
	last_x = to
	var long: float = lerpf(2.0, 1.55, float(sent) / THROWS) * (1.2 if g._relaxed() else 1.0)
	air.append([k, Vector2(320 + randf_range(-14, 14), 178), Vector2(to, FLOOR - 40.0), 0.0, long, randf_range(-5.0, 5.0)])
	heave = 1.0
	g.main._sfx("step_wet", -14)

func update(g, d: float) -> void:
	var main = g.main
	at += d
	heave = maxf(0.0, heave - d * 2.5)
	pinch = maxf(0.0, pinch - d)
	if over > 0.0:
		over -= d
		if over <= 0.0:
			g.result = clampi(int(round(100.0 * got / out_of)), 1, 100)
			g.summary = "%d fish in the basket%s" % [fish, ", and one lunch." if lunch else "."]
			g.done = true
		return
	var stick := Input.get_axis("left", "right")
	var top := 285.0 if g._relaxed() else 265.0
	vx = move_toward(vx, 0.0 if pinch > 0.0 else stick * top, 1500.0 * d)
	x = clampf(x + vx * d, 50.0, 590.0)
	walk += absf(vx) * d
	next -= d
	if next <= 0.0 and sent < THROWS:
		_throw(g, order[sent], randf_range(-230.0, 230.0))
		sent += 1
		next = lerpf(1.75, 1.05, float(sent) / THROWS) * (1.25 if g._relaxed() else 1.0)
		# and now and then she gets carried away
		if sent in [10, 17, 22] and sent < THROWS:
			_line(g, "two")
			_throw(g, order[sent], 100.0 if last_x < 320.0 else -100.0)
			sent += 1
			next += 0.8
	for q in air:
		q[3] += d / q[4]
		if q[3] >= 1.0:
			_land(g, q)
	air = air.filter(func(q): return q[3] < 1.0)
	for q in deck:
		q[2] += d
	deck = deck.filter(func(q): return q[2] < 2.2)
	if sent >= THROWS and air.is_empty():
		over = 2.0
		g.main._sfx("mission", -8)
		if row >= 0 and got >= out_of * 0.8:
			g.say("ilu", "Look at that! LOOK at it! I'll have to buy a second stall!", true)
		elif got >= out_of * 0.45:
			g.say("ilu", "That's a good basket. That's a very good basket, for somebody with only two hands and no practice.", true)
		else:
			g.say("ilu", "Well! The river's had a lovely morning. Thank you. No, I mean it. I haven't laughed like that since Tuesday.", true)

var lunch := false

func _land(g, q: Array) -> void:
	var k: String = q[0]
	var main = g.main
	if absf(x - q[2].x) < 42.0 and pinch <= 0.0:
		if k == "crab":
			pinch = 1.1
			row = 0
			g.struggle += 1
			main._sfx("dart", -4)
			main._rumble(0.4, 0.3, 0.15)
			g.burst(Vector2(x, FLOOR - 44), Color("f08a60"), 10)
			_line(g, "kin" if party else "crab", true)
			if party:
				# out they go again, two at a time
				got = maxf(0.0, got - 2.0)
				for i in mini(2, pile.size()):
					if pile[-1] == "lunch":
						break
					deck.append([pile.pop_back(), Vector2(x - 30.0 + i * 60.0, FLOOR), 0.0])
					fish = maxi(0, fish - 1)
			deck.append([k, Vector2(x + 26, FLOOR), 0.0])
			return
		got += KINDS[k]
		pile.append(k)
		main._rumble(0.0, 0.2, 0.04)
		if k == "lunch":
			lunch = true
			main._sfx("journal", -4)
			g.burst(Vector2(x, FLOOR - 44), Color("ffd27a"), 16)
			_line(g, "lunch", true)
		elif k in LINES:
			main._sfx("step_soft", 0)
			_line(g, k, true)
		else:
			main._sfx("step_wet", -4)
			g.burst(Vector2(x, FLOOR - 44), Color("bfe6ff"), 5)
		if KINDS[k] > 0 and k != "lunch":
			fish += 1
			row += 1
			if row % 5 == 0:
				_line(g, "good")
		return
	if k == "crab":
		# she lands on her feet and goes home
		deck.append([k, Vector2(q[2].x, FLOOR), 0.0])
		return
	row = 0
	deck.append([k, Vector2(q[2].x, FLOOR), 0.0])
	main._sfx("spill", -10)
	g.burst(Vector2(q[2].x, FLOOR - 4), Color("bfe6ff"), 6)
	if k == "lunch":
		_line(g, "nolunch", true)
	elif KINDS[k] > 0:
		_line(g, "drop")

func _pic(g, c: CanvasItem, k: String, p: Vector2, wide: float, turn: float, tint := Color.WHITE) -> void:
	var tex: Texture2D = g.main._img("spr/fun_%s.png" % k)
	var s := Vector2(wide, wide * tex.get_height() / tex.get_width())
	c.draw_set_transform(p, turn, Vector2.ONE)
	c.draw_texture_rect(tex, Rect2(-s / 2.0, s), false, tint)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func draw(g, c: CanvasItem) -> void:
	var main = g.main
	var still: bool = main.fx_off
	c.draw_texture_rect(main._img("scene/sedge_arrival.jpg"), Rect2(-40, -100, 720, 450), false, Color(0.80, 0.80, 0.86))
	# the water between, and her boat on it
	c.draw_rect(Rect2(0, 196, 640, 90), Color(0.20, 0.40, 0.46))
	for i in 22:
		var wx := fposmod(i * 83.0 + (0.0 if still else at * (9.0 + i % 4 * 5.0)), 700.0) - 30.0
		var wy := 202.0 + fposmod(i * 37.0, 78.0)
		c.draw_line(Vector2(wx, wy), Vector2(wx + 26.0 + i % 5 * 8.0, wy), Color(1.0, 0.86, 0.74, 0.32), 1.6, true)
	var bob := 0.0 if still else sin(at * 1.6) * 2.0
	c.draw_set_transform(Vector2(320, 236 + bob), PI / 2.0 + (0.0 if still else sin(at * 1.3) * 0.015), Vector2(0.62, 1.0))
	c.draw_texture_rect(main._img("spr/boat_long.png"), Rect2(-36, -135, 72, 270), false)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	g.j_at = at
	g._j_fig(c, "ilu_citizen", Vector2(320, 232 + bob - heave * 5.0), 0, heave > 0.4, 100.0)
	# the boards
	c.draw_texture_rect_region(main._img("ground/deck_planks.jpg"), Rect2(0, 284, 640, 116), Rect2(0, 0, 768, 139), Color(0.92, 0.80, 0.68))
	c.draw_rect(Rect2(0, 284, 640, 5), Color("e8c890"))
	c.draw_rect(Rect2(0, 289, 640, 5), Color(0.15, 0.08, 0.06, 0.45))
	g._j_fig(c, "sisi", Vector2(608, 322 - (0.0 if still else absf(sin(at * 6.0)) * (7.0 if row >= 3 else 0.0))), 1, false, 96.0)
	for q in air:
		# where it'll come down
		var k: float = q[3]
		c.draw_set_transform(Vector2(q[2].x, FLOOR), 0.0, Vector2(1, 0.32))
		c.draw_circle(Vector2.ZERO, 26.0 - 10.0 * k, Color(0.05, 0.04, 0.1, 0.12 + 0.30 * k), true, -1.0, true)
		c.draw_arc(Vector2.ZERO, 30.0 - 12.0 * k, 0, TAU, 32, Color(1, 0.9, 0.7, 0.25 + 0.5 * k), 2.0, true)
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for q in deck:
		var a := clampf((2.2 - q[2]) * 2.0, 0.0, 1.0)
		if q[0] == "crab":
			_pic(g, c, "crab", q[1] + Vector2(q[2] * 90.0 * (1.0 if q[1].x > 320 else -1.0), -12.0 - (0.0 if still else absf(sin(q[2] * 16.0)) * 4.0)), 44.0, 0.0, Color(1, 1, 1, a))
		elif KINDS[q[0]] > 0 and q[0] != "lunch":
			var hop2 := 0.0 if still else absf(sin(q[2] * 7.0)) * 16.0
			_pic(g, c, q[0], q[1] + Vector2(0, -6.0 - hop2 - maxf(0.0, q[2] - 1.5) * 60.0), 50.0, 0.0 if still else sin(q[2] * 14.0) * 0.5, Color(1, 1, 1, a))
		else:
			_pic(g, c, q[0], q[1] + Vector2(0, -10), 40.0, 1.2, Color(1, 1, 1, a))
	var moving := absf(vx) > 30.0 and pinch <= 0.0
	var jig := sin(at * 50.0) * 3.0 if pinch > 0.0 and not still else 0.0
	g._j_fig(c, main._outfit_sheet(), Vector2(x + jig, FLOOR + 10), (2 if vx > 0.0 else 1) if moving else 0, moving, 100.0)
	var by := FLOOR - 34.0 + (0.0 if still or not moving else sin(walk * 0.14) * 1.5)
	var n := mini(pile.size(), 14)
	for i in n:
		var k: String = pile[pile.size() - n + i]
		_pic(g, c, k, Vector2(x + jig - 17.0 + (i * 17 % 35), by - 10.0 - i * 1.0), 27.0, -0.9 + (i * 7 % 5) * 0.45)
	_pic(g, c, "basket", Vector2(x + jig, by), 66.0, 0.0)
	for q in air:
		var k: float = q[3]
		var p: Vector2 = q[1].lerp(q[2], k) - Vector2(0, sin(k * PI) * 130.0)
		_pic(g, c, q[0], p, lerpf(30.0, 54.0, k), 0.0 if still else q[5] * k)
	g._hud(c, "Fish: %d" % fish, "Still to throw: %d" % (THROWS - sent))
	main._foot(c, g._steer_word() + " left and right: run")
	g._d_bits(c)
	g._d_said(c, true)
