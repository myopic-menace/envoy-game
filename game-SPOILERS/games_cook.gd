extends RefCounted

# The Great Pot. Six steps, and each of them is a different thing to do with your hands:
# chop in time, hold and let go, go round and round, chase, blow, pour. Nothing here can
# stop the stew; a step goes well or it goes "Hm", and the judges count the ones that went well.
# g is the activity (minigames.gd): it keeps the score, the voices and the pictures.

const STEPS := [
	["Chop the canyon-root", "{A} as each pale ring gets to the knife."],
	["Sear. Do not rush it", "Hold {A} to press it to the pan. Let go when it's brown."],
	["Stir", "{steer} round and round. Not too fast."],
	["Skim", "{steer}: catch the foam. Leave the dumplings."],
	["Taste it", "It's far too hot. Tap {A} to blow on it, until it's just warm."],
	["Salt. Last", "Hold {A} to pour. Stop early: some is still falling."],
]
const ODO := ["Odo is chopping with four knives. Do not look at Odo.", "Odo's pan is singing. Yours is thinking about it.", "Odo is weeping into a ladle.", "Odo has apologised to a turnip.", "Odo has not tasted his. He never does.", "Odo salted ten minutes ago. He is looking at you with dread."]
# When a step went well, and when it didn't: who says so, and what.
const WELL := [
	["odo", "Every slice the same! I can't look. I'm looking."],
	["wamba", "Brown. All the way round. Noted."],
	["bix", "That's her stir! That's exactly how she did it!"],
	["odo", "Clear as a bell. Oh, you can see the BOTTOM."],
	["wamba", "The tall one tasted it. Let the record show that somebody tasted it."],
	["odo", "LAST! It was salted LAST! Somebody hold me!"],
]
const HM := [
	["wamba", "Some of these are slices. That one is a wedge. Noted."],
	["odo", "It's all right! It's all RIGHT! There's a good side!"],
	["wamba", "There is stew on the bench. There is stew on Rule 219."],
	["odo", "That was a dumpling. It had its whole LIFE in front of it."],
	["wamba", "The ambassador has burned their tongue. Continue."],
	["odo", "That's... a lot of... I'll get you some water."],
]
const BEATS := [0.0, 1.0, 2.0, 2.5, 3.0, 4.0, 4.5, 5.0]
const BEAT := 0.56
const LANE := 1.5 # how long a ring takes to reach the knife
const BROWN := [0.60, 0.80]
const PACE := [0.45, 1.35] # times round, a second
const WARM := [0.34, 0.60]
const PINCH := [0.66, 0.82]

var step := 0
var at := 0.0 # seconds into this step
var wait := 0.0 # after it: a moment to be told how it went
var good := false
var marks := []
var stray := 0
var chop := 0.0
var amount := 0.0 # brown, stirred, tasted, or salted
var heat := 0.0
var began := false
var falling := [] # salt in the air: [how long till it lands, how much]
var last_dir := 0.0
var pace := 0.0
var turned := 0.0
var skimmer := Vector2.ZERO
var foam := []
var dumplings := []
var lost := 0

func easy(g, hard: float, soft: float) -> float:
	return soft if g._relaxed() else hard

func band(g, b: Array, more: float) -> Array:
	return [b[0] - more, b[1] + more] if g._relaxed() else b

func begin(_g) -> void:
	at = 0.0
	good = false
	stray = 0
	chop = 0.0
	amount = 0.0
	heat = 0.0
	began = false
	falling = []
	pace = 0.0
	turned = 0.0
	marks = []
	lost = 0
	match step:
		0:
			for _i in BEATS:
				marks.append(0)
		3:
			skimmer = Vector2(0, 40)
			foam = []
			for i in 7:
				foam.append([Vector2.from_angle(i * TAU / 7.0 + randf() * 0.5) * randf_range(0.45, 0.95) * Vector2(92, 34), randf() * TAU, true])
			dumplings = []
			for i in 3:
				dumplings.append([Vector2.from_angle(i * TAU / 3.0 + 0.9) * Vector2(46, 17), randf() * TAU, 0.0])
		4:
			heat = 1.0

func finish(g, ok: bool) -> void:
	good = ok
	wait = 1.9
	if ok:
		g.c_hits += 1
		g.burst(Vector2(320, 250), Color("ffd27a"), 14)
	else:
		g.struggle += 1
	g.main._sfx("mission" if ok else "back", -8)
	g.main._rumble(0.0, 0.25, 0.08)
	var l: Array = (WELL if ok else HM)[step]
	g.say(l[0], l[1], true)

# Where each ring is, in seconds from the knife: more than nothing is still to come.
func ring_in(i: int) -> float:
	return LANE + BEATS[i] * BEAT - at

func blob(b: Array, t: float) -> Vector2:
	return b[0] + Vector2(sin(t * 0.9 + b[1]) * 11.0, cos(t * 1.2 + b[1]) * 5.0)

func update(g, d: float) -> void:
	if g.twist:
		d *= 1.4 # there's a train
	if wait > 0.0:
		wait -= d
		if wait <= 0.0:
			step += 1
			if step >= STEPS.size():
				step = STEPS.size() - 1
				g.cook_done()
			else:
				begin(g)
		return
	var main = g.main
	at += d
	chop = maxf(0.0, chop - d * 6.0)
	var held: bool = Input.is_action_pressed("ok") and at > 0.35
	var stick := Input.get_vector("left", "right", "up", "down")
	match step:
		0:
			var win := easy(g, 0.13, 0.19)
			if main._just("ok"):
				chop = 1.0
				var best := -1
				for i in marks.size():
					if marks[i] == 0 and absf(ring_in(i)) <= win and (best < 0 or absf(ring_in(i)) < absf(ring_in(best))):
						best = i
				if best >= 0:
					marks[best] = 1
					main._sfx("step_wood", -4)
					g.burst(Vector2(316, 246), Color("f3b8b0"), 4)
				else:
					stray += 1
					main._sfx("clatter", -16)
			for i in marks.size():
				if marks[i] == 0 and ring_in(i) < -win:
					marks[i] = -1
			if ring_in(marks.size() - 1) < -0.45:
				finish(g, marks.count(1) - maxi(0, stray - 2) >= (5 if g._relaxed() else 6))
		1:
			# It goes slowly, and then it doesn't.
			if held:
				if not began:
					began = true
					main._sfx("spill", -16)
				heat = minf(1.0, heat + d * 0.7)
			else:
				heat = maxf(0.0, heat - d * 2.4)
			amount += d * heat * (0.20 + 0.16 * amount) * easy(g, 1.0, 0.8)
			var b := band(g, BROWN, 0.05)
			if amount >= 1.0 or at > 12.0 and not held:
				finish(g, false)
			elif began and not held and heat <= 0.0 and amount > 0.12:
				if amount >= b[0]:
					finish(g, amount <= b[1])
				else:
					began = false
					g.say("bix", "Still pink! Put it back! Nobody saw!", true)
		2:
			if stick.length() > 0.4:
				var a := stick.angle()
				if began:
					var da := angle_difference(last_dir, a)
					turned += absf(da)
					pace = lerpf(pace, absf(da) / TAU / d, 1.0 - exp(-d * 3.0))
				began = true
				last_dir = a
			else:
				pace = lerpf(pace, 0.0, 1.0 - exp(-d * 3.0))
			var b := band(g, PACE, 0.15)
			if pace >= b[0] and pace <= b[1]:
				amount += d / 3.2
			elif pace > b[1]:
				lost += 1
				if lost % 12 == 0:
					g.burst(Vector2(320 + randf_range(-90, 90), 240), Color("c7743a"), 3)
				g.say("odo", "It's on my APRON! It's lovely! Slow down!")
			if amount >= 1.0:
				finish(g, true)
			elif at > easy(g, 11.0, 15.0):
				finish(g, false)
		3:
			skimmer += stick * 150.0 * d
			skimmer = skimmer.clamp(Vector2(-112, -44), Vector2(112, 50))
			for f in foam:
				if f[2] and (blob(f, at) - skimmer).length() < 15.0:
					f[2] = false
					main._sfx("step_wet", -6)
					g.burst(Vector2(320, 262) + blob(f, at), Color("fff3dc"), 5)
			for q in dumplings:
				q[2] = maxf(0.0, q[2] - d)
				if q[2] <= 0.0 and (blob(q, at) - skimmer).length() < 11.0:
					q[2] = 1.6
					lost += 1
					main._sfx("spill", -10)
					g.say("bix", ["Not the dumpling! ...Put it back. Good.", "It's a DUMPLING. It isn't doing anything wrong!"][lost % 2], true)
			if not foam.any(func(f): return f[2]):
				finish(g, lost <= (2 if g._relaxed() else 1))
			elif at > easy(g, 12.0, 17.0):
				finish(g, false)
		4:
			# The bowl of the ladle is full of stew that was boiling a moment ago.
			heat = minf(1.0, heat + d * easy(g, 0.17, 0.13))
			if main._just("ok") and at > 0.35:
				heat = maxf(0.0, heat - 0.13)
				chop = 1.0
				main._sfx("far_steam", -20)
			var b := band(g, WARM, 0.05)
			if heat >= b[0] and heat <= b[1]:
				amount += d / 1.8
			elif heat < b[0]:
				amount = maxf(0.0, amount - d * 0.5)
				g.say("wamba", "It has gone cold. It will warm up. We have all day. We do not.")
			if amount >= 1.0:
				finish(g, true)
			elif at > easy(g, 10.0, 14.0):
				finish(g, false)
		5:
			if held:
				began = true
				falling.append([0.5, d * easy(g, 0.36, 0.28)])
				if int(at * 12.0) != int((at - d) * 12.0):
					main._sfx("tick", -22)
			for f in falling:
				f[0] -= d
				if f[0] <= 0.0:
					amount += f[1]
			falling = falling.filter(func(f): return f[0] > 0.0)
			var b := band(g, PINCH, 0.06)
			if amount >= 1.0:
				finish(g, false)
			elif began and not held and falling.is_empty():
				if amount >= b[0]:
					finish(g, amount <= b[1])
				else:
					began = false
					g.say("bix", "A bit more. A BIT. Her hands were smaller than yours.", true)
			elif at > 16.0:
				finish(g, false)

# ------------------------------------------------------------------ the picture
func bar(c: CanvasItem, r: Rect2, zone: Array, v: float, col: Color) -> void:
	c.draw_rect(r, Color(1, 1, 1, 0.10))
	c.draw_rect(Rect2(r.position.x + zone[0] * r.size.x, r.position.y, (zone[1] - zone[0]) * r.size.x, r.size.y), Color(col, 0.75))
	var x := r.position.x + clampf(v, 0.0, 1.0) * r.size.x
	c.draw_rect(Rect2(x - 1.5, r.position.y - 4, 3, r.size.y + 8), Color("f0f4fa"))

func draw(g, c: CanvasItem) -> void:
	var main = g.main
	main._scene(c, "the_cook_off", 0.45)
	c.draw_texture_rect_region(main._img("ground/deck_planks.jpg"), Rect2(0, 236, 640, 164), Rect2(0, 0, 768, 197), Color(0.72, 0.60, 0.56))
	c.draw_rect(Rect2(0, 236, 640, 3), Color("e8b26a"))
	for k in 6:
		c.draw_rect(Rect2(0, 239 + k * 3, 640, 3), Color(0.10, 0.05, 0.08, 0.30 - k * 0.05))
	var mid := Vector2(320, 262)
	for k in 4:
		c.draw_set_transform(Vector2(320, 318 if step > 1 else 290), 0.0, Vector2(1.0, 0.42))
		c.draw_circle(Vector2.ZERO, 126.0 - k * 9.0, Color(0.06, 0.03, 0.06, 0.13), true, -1.0, true)
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var still: bool = wait > 0.0
	var moving: bool = not still and not main.fx_off
	var pot: String = ["cook_board", "cook_pan", "cook_stir", "cook_skim", "cook_taste", "cook_taste"][step]
	if step == 3 and good and still:
		pot = "cook_taste"
	var rattle := Vector2(sin(at * 34.0) * 1.4 * heat, 0) if step == 1 and moving else Vector2.ZERO
	g._cput(c, pot, mid + rattle, 3.5, 2.9, -0.077)
	match step:
		0:
			g._cput(c, "cook_knife", mid + Vector2(-4, -34.0 + (1.0 - pow(1.0 - chop, 3.0)) * 28.0), 2.4, 1.6, -0.354)
		1:
			# what it looks like is how it's doing: pink, brown, and then a smell
			c.draw_set_transform(mid + Vector2(0, -8), 0.0, Vector2(1.0, 0.45))
			c.draw_circle(Vector2.ZERO, 84.0, Color(0.42, 0.20, 0.06, clampf(amount * 0.75, 0.0, 0.62)), true, -1.0, true)
			if amount > 0.8:
				c.draw_circle(Vector2.ZERO, 84.0, Color(0.05, 0.03, 0.03, (amount - 0.8) * 3.0), true, -1.0, true)
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			g._steam(c, mid + Vector2(0, -10), 6 + int(heat * 8.0), Color("fff0dc") if amount < 0.8 else Color("4a4048"))
			for i in int(9 * heat):
				var u := fposmod((0.0 if main.fx_off else at) * 1.7 + i * 0.37, 1.0)
				c.draw_circle(mid + Vector2((i - 4) * 17.0 + u * (i - 4) * 5.0, -4.0 - sin(u * PI) * (16.0 + i % 3 * 9.0)), 1.5, Color(1.0, 0.86, 0.5, 1.0 - u), true, -1.0, true)
		2:
			g._steam(c, mid + Vector2(0, -20), 10, Color.WHITE)
			c.draw_set_transform(mid + Vector2(0, 8), 0.0, Vector2(1.0, 0.42))
			for k in 3:
				c.draw_arc(Vector2.ZERO, 34.0 + k * 24.0, last_dir - 2.2 - k * 0.5, last_dir - k * 0.5, 24, Color(1.0, 0.93, 0.8, clampf(pace, 0.0, 1.0) * 0.35), 5.0, true)
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			g._cput(c, "cook_spoon", mid + Vector2(cos(last_dir) * 46.0, sin(last_dir) * 24.0 + 10.0), 1.7, 2.6, -0.354, cos(last_dir) * 0.10)
		3:
			g._steam(c, mid + Vector2(0, -20), 6, Color.WHITE)
			for q in dumplings:
				var p: Vector2 = mid + blob(q, at) + Vector2(0, -10.0 * sin(clampf(q[2] / 1.6, 0.0, 1.0) * PI))
				c.draw_circle(p + Vector2(1, 3), 11.0, Color(0.2, 0.08, 0.04, 0.35), true, -1.0, true)
				c.draw_circle(p, 10.5, Color("c98f4e"), true, -1.0, true)
				c.draw_circle(p + Vector2(-1.5, -2.0), 8.0, Color("e9bd78"), true, -1.0, true)
				c.draw_circle(p + Vector2(-3.5, -4.0), 2.6, Color(1, 0.96, 0.84, 0.8), true, -1.0, true)
			for f in foam:
				if f[2]:
					var p: Vector2 = mid + blob(f, at)
					for k in 6:
						c.draw_circle(p + Vector2.from_angle(k * 1.05 + f[1]) * 6.5, 5.2, Color(1.0, 0.97, 0.90, 0.92), true, -1.0, true)
					c.draw_circle(p, 6.5, Color(1.0, 0.99, 0.95), true, -1.0, true)
					c.draw_arc(p, 12.5, 0, TAU, 20, Color(0.75, 0.52, 0.32, 0.5), 1.0, true)
			g._cput(c, "cook_skimmer", mid + skimmer, 1.7, 2.6, -0.354)
		4:
			g._steam(c, mid + Vector2(0, -20), 6, Color.WHITE)
			g._steam(c, mid + Vector2(6, -44), int(heat * 12.0), Color("fff0dc"))
			g._cput(c, "cook_ladle", mid + Vector2(6, -28.0), 1.7, 2.6, -0.354)
			if chop > 0.0:
				for k in 5:
					c.draw_line(mid + Vector2(-86.0 + (1.0 - chop) * 40.0, -58.0 + k * 7.0), mid + Vector2(-52.0 + (1.0 - chop) * 40.0, -55.0 + k * 5.0), Color(1, 1, 1, chop * 0.6), 1.5, true)
		5:
			g._steam(c, mid + Vector2(0, -20), 8, Color.WHITE)
			for i in mini(falling.size(), 40):
				var f: Array = falling[i]
				c.draw_circle(mid + Vector2(-4.0 + (i * 7) % 26 - 10.0 * (1.0 - f[0] / 0.5), -66.0 + (1.0 - f[0] / 0.5) * 64.0), 1.1, Color(1, 1, 1, 0.95), true, -1.0, true)
			g._cput(c, "cook_salt", mid + Vector2(32, -84), 1.2, 1.0, -0.354, -0.75 + (sin(at * 26.0) * 0.1 if moving and Input.is_action_pressed("ok") else 0.0))
	g._hud(c, "Step %d of %d" % [step + 1, STEPS.size()], "Done well: %d" % g.c_hits)
	main._panel(c, Rect2(130, 32, 380, 92))
	main._ctxt(c, 54, STEPS[step][0], 19, Color("a8e4f2"))
	if still:
		main._ctxt(c, 92, "Good." if good else "Hm.", 20, Color("86dccb") if good else Color("efa8c8"))
	else:
		main._ctxt(c, 73, g._keys(STEPS[step][1]), 13, Color("f0f4fa"))
		_gauge(g, c, Rect2(160, 88, 320, 18))
	if g.said_t <= 0.0:
		c.draw_rect(Rect2(0, 374, 640, 26), Color(0.07, 0.06, 0.14, 0.82))
		main._ctxt(c, 391, ODO[step], 13, Color("f0f4fa"))

func _gauge(g, c: CanvasItem, r: Rect2) -> void:
	var main = g.main
	var ok := Color("86dccb")
	match step:
		0:
			c.draw_rect(r, Color(1, 1, 1, 0.08))
			var kx := r.position.x + 44.0
			c.draw_rect(Rect2(kx - 13, r.position.y, 26, r.size.y), Color(ok, 0.35 + 0.5 * chop))
			for i in marks.size():
				var x := kx + ring_in(i) * 150.0
				if x < r.position.x or x > r.end.x or marks[i] == 1:
					continue
				var p := Vector2(x, r.get_center().y)
				c.draw_circle(p, 8.0, Color("b5524f"), true, -1.0, true)
				c.draw_circle(p, 5.5, Color("ffe3da") if marks[i] == 0 else Color("7a4a4c"), true, -1.0, true)
			c.draw_rect(Rect2(kx - 1.5, r.position.y - 4, 3, r.size.y + 8), Color("f0f4fa"))
		1:
			var b := band(g, BROWN, 0.05)
			for k in 32:
				var u := k / 31.0
				var col := Color("e89a94").lerp(Color("8a4a1e"), clampf(u / 0.65, 0.0, 1.0)).lerp(Color("17110f"), clampf((u - 0.78) / 0.22, 0.0, 1.0))
				c.draw_rect(Rect2(r.position.x + k * r.size.x / 32.0, r.position.y, r.size.x / 32.0 + 0.5, r.size.y), col)
			c.draw_rect(Rect2(r.position.x + b[0] * r.size.x, r.position.y - 2, (b[1] - b[0]) * r.size.x, r.size.y + 4), Color("ffd27a"), false, 2.0)
			bar(c, r, [0.0, 0.0], amount, ok)
		2:
			var b := band(g, PACE, 0.15)
			bar(c, r, [b[0] / 2.2, b[1] / 2.2], pace / 2.2, ok)
			_done(c, r)
			if main._c("cb") == 1:
				main._ctxt(c, r.position.y + 14, "slow" if pace < b[0] else ("too fast" if pace > b[1] else "just so"), 11, Color("f0f4fa"))
		3:
			var left := foam.filter(func(f): return f[2]).size()
			main._ctxt(c, r.position.y + 14, "Foam left: %d      Dumplings disturbed: %d" % [left, lost], 14, Color("ffd27a"))
		4:
			var b := band(g, WARM, 0.05)
			bar(c, r, b, heat, ok)
			main._txt(c, Vector2(r.position.x - 24, r.position.y + 14), "Cold", 10, Color("a8e4f2"))
			main._txt(c, Vector2(r.end.x + 4, r.position.y + 14), "Hot", 10, Color("efa8c8"))
			_done(c, r)
		5:
			bar(c, r, band(g, PINCH, 0.06), amount, ok)

func _done(c: CanvasItem, r: Rect2) -> void:
	c.draw_rect(Rect2(r.position.x, r.end.y + 5, r.size.x, 4), Color(1, 1, 1, 0.12))
	c.draw_rect(Rect2(r.position.x, r.end.y + 5, r.size.x * clampf(amount, 0.0, 1.0), 4), Color("ffd27a"))
