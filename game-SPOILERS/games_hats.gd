extends RefCounted

# Dab has gone under a hat. So has everybody else. g is the activity (minigames.gd).

# hats, how many swaps, and how long each of them takes
const ROUNDS := [[3, 4, 0.62], [3, 7, 0.48], [4, 8, 0.42], [4, 11, 0.35], [5, 12, 0.31]]
# who else is under there: whose picture, and what's said
const ELSE := [
	["mim", "mim", "Oh! Hello. I'm not Dab. I'm not really playing. It's just quiet under here."],
	["", "quill", "There's nobody in that one, Ambassador. It was walking about by itself. I'd leave it be."],
	["dab_parent", "dabp", "Have you seen Dab? I only stopped to pick up a hat."],
	["crab", "quill", "A crab. It's wearing it very well."],
	["orrel", "orrel", "I'm having my BREAK."],
	["oumi_citizen", "dab", "That's not even my hat! That's not even ANYBODY'S hat!"],
]
const FOUND := ["You got me! You weren't meant to get me! AGAIN!", "HOW? You've only got TWO eyes!", "Were you following the feet? You're not allowed to follow the feet!", "I went SO fast! I went so fast I got lost!", "All right. You can have three eyes. I'll tell everybody."]
const LOST := ["I'm HERE! I've been here the whole time! I was right next to you!", "Ha! Wrong hat! I'm the one that was giggling!", "I nearly sneezed! Did you hear me nearly sneeze?"]

var round := 0
var spots := [] # which hat is standing where
var dab := 0 # which hat Dab is under
var state := "show" # show, mix, pick, open, over
var at := 0.0
var swap := [] # the two places that are changing over
var k := 0.0
var left := 0
var sel := 0
var opened := -1
var right := 0
var wrongs := 0
var was_who := -1

var endless := false # until you lose Dab
const MOST := 12

func begin(g) -> void:
	endless = g.twist
	_new()

func rule() -> Array:
	if endless:
		return [mini(3 + int(round / 4.0), 5), mini(4 + round, 12), maxf(0.60 * pow(0.93, round), 0.27)]
	return ROUNDS[round]

func _new() -> void:
	spots = range(rule()[0])
	dab = randi() % spots.size()
	left = rule()[1]
	state = "show"
	at = 0.0
	swap = []
	opened = -1

func _place(i: int) -> Vector2:
	var n: int = rule()[0]
	return Vector2(320.0 + (i - (n - 1) / 2.0) * (128.0 if n < 5 else 112.0), 292.0)

func _next(last: Array) -> void:
	var n := spots.size()
	var a := randi() % n
	var b := (a + 1 + randi() % (n - 1)) % n
	# mostly next to each other, and hardly ever the same two back again
	if absi(a - b) > 1 and randf() < 0.5:
		b = a + (1 if a == 0 else -1)
	if last.has(a) and last.has(b) and randf() < 0.75:
		_next(last)
		return
	swap = [a, b]
	k = 0.0

func update(g, d: float) -> void:
	var main = g.main
	at += d
	match state:
		"show":
			if at > (2.0 if round == 0 else 1.5):
				state = "mix"
				_next([])
				main._sfx("step_soft", -8)
		"mix":
			var long: float = rule()[2] * (1.45 if g._relaxed() else 1.0)
			k += d / long
			if k >= 1.0:
				var q: int = spots[swap[0]]
				spots[swap[0]] = spots[swap[1]]
				spots[swap[1]] = q
				left -= 1
				if left <= 0:
					state = "pick"
					at = 0.0
					sel = clampi(sel, 0, spots.size() - 1)
					swap = []
					g.say("dab", ["Which one? WHICH one?", "You'll never get it. I don't even know where I am.", "Sshh. I'm being a hat."][round % 3], true)
				else:
					_next(swap)
					main._sfx("step_soft", -12)
		"pick":
			if main._just("right"):
				sel = (sel + 1) % spots.size()
				main._sfx("move", -10)
			if main._just("left"):
				sel = (sel + spots.size() - 1) % spots.size()
				main._sfx("move", -10)
			if main._just("ok") and at > 0.2:
				opened = sel
				state = "open"
				at = 0.0
				if spots[sel] == dab:
					right += 1
					main._sfx("mission", -6)
					g.burst(_place(sel) - Vector2(0, 40), Color("ffd27a"), 16)
					g.say("dab", FOUND[round % FOUND.size()], true)
				else:
					was_who = wrongs % ELSE.size()
					wrongs += 1
					g.struggle += 1
					main._sfx("back", -6)
					g.say(ELSE[was_who][1], ELSE[was_who][2], true)
		"open":
			if spots[opened] != dab and at > 2.4 and at - d <= 2.4:
				g.say("dab", LOST[(wrongs - 1) % LOST.size()], true)
				main._sfx("ok", -8)
			if at > (2.6 if spots[opened] == dab else 4.6):
				var last: bool = round + 1 >= ROUNDS.size() if not endless else (spots[opened] != dab or right >= MOST)
				if not last:
					round += 1
					_new()
				else:
					state = "over"
					at = 0.0
					g.say("dab", "One more. Just one more. Everybody says no but I always ask.", true)
		"over":
			if at > 2.2:
				g.result = maxi(1, right)
				g.summary = "You found Dab %d time%s out of %d." % [right, "" if right == 1 else "s", ROUNDS.size()]
				if endless:
					g.points = right
					g.summary = "You found Dab %d time%s, one after another." % [right, "" if right == 1 else "s"] if right > 0 else "You lost Dab straight away. Dab's delighted."
				g.done = true

func _who(g, c: CanvasItem, who: String, p: Vector2) -> void:
	if who == "crab":
		var tex: Texture2D = g.main._img("spr/fun_crab.png")
		c.draw_texture_rect(tex, Rect2(p.x - 32, p.y - 52, 64, 52), false)
	elif who != "":
		g._j_fig(c, who, p + Vector2(0, 2), 0, false, 150.0 if who == "dab" else 122.0)

func _hat(g, c: CanvasItem, p: Vector2, lift: float, run: bool, n: int) -> void:
	c.draw_set_transform(Vector2(p.x, p.y + 2), 0.0, Vector2(1, 0.26))
	c.draw_circle(Vector2.ZERO, 50.0, Color(0.06, 0.03, 0.14, 0.42), true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var still: bool = g.main.fx_off
	# everybody has feet
	if lift < 4.0:
		for s in 2:
			var step := 0.0 if not run or still else maxf(0.0, sin(at * 26.0 + s * PI + n)) * 6.0
			c.draw_set_transform(p + Vector2(-13.0 + s * 26.0, 0.0 - step), 0.0, Vector2(1, 0.6))
			c.draw_circle(Vector2.ZERO, 8.5, Color("8f8a4e"), true, -1.0, true)
			c.draw_circle(Vector2(-1, -2), 6.5, Color("c9c27a"), true, -1.0, true)
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var hop := 0.0 if still else (absf(sin(at * 13.0 + n)) * 3.0 if run else sin(at * 2.0 + n * 1.7) * 0.8)
	var tex: Texture2D = g.main._img("spr/fun_hat.png")
	var w := 104.0
	var h := w * tex.get_height() / tex.get_width()
	c.draw_texture_rect(tex, Rect2(p.x - w / 2.0, p.y - h - 4.0 - hop - lift, w, h), false)

func draw(g, c: CanvasItem) -> void:
	var main = g.main
	main._scene(c, "lowtide_night", 0.48)
	c.draw_set_transform(Vector2(320, 300), 0.0, Vector2(1, 0.20))
	c.draw_circle(Vector2.ZERO, 330.0, Color(0.80, 0.70, 0.86, 0.26), true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var row := []
	for i in spots.size():
		var p := _place(i)
		if state == "mix" and swap.has(i):
			var o := _place(swap[0] if swap[1] == i else swap[1])
			var e := smoothstep(0.0, 1.0, k)
			p = p.lerp(o, e) + Vector2(0, sin(e * PI) * (26.0 if swap[0] == i else -22.0))
		row.append([p, i])
	row.sort_custom(func(a, b): return a[0].y < b[0].y)
	for q in row:
		var i: int = q[1]
		var up := 0.0
		var who := "-"
		if state == "show" and spots[i] == dab:
			up = 84.0 * smoothstep(0.1, 0.4, at) * (1.0 - smoothstep(1.1, 1.4, at))
			who = "dab"
		elif state in ["open", "over"]:
			if i == opened:
				up = 84.0 * smoothstep(0.0, 0.25, at if state == "open" else 1.0)
				who = "dab" if spots[i] == dab else str(ELSE[was_who][0])
			elif spots[i] == dab and (at > 2.4 or state == "over"):
				up = 84.0 * smoothstep(2.4, 2.65, at if state == "open" else 9.0)
				who = "dab"
		if up > 2.0:
			_who(g, c, who, q[0])
		_hat(g, c, q[0], up, state == "mix" and swap.has(i), i)
	if state == "pick":
		var p := _place(sel)
		var dip := 0.0 if main.fx_off else sin(at * 6.0) * 3.0
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(-12, -112 + dip), p + Vector2(12, -112 + dip), p + Vector2(0, -98 + dip)]), Color("ffd27a"))
		main._btns(c, 380, [["A", "That one"]])
	main._ctxt(c, 380, { "show": "Watch Dab.", "mix": "Keep watching." }.get(state, ""), 15, Color("f0f4fa"))
	g._hud(c, "Round %d" % (round + 1) if endless else "Round %d of %d" % [round + 1, ROUNDS.size()], "Found: %d" % right)
	g._d_bits(c)
	g._d_said(c, true)
