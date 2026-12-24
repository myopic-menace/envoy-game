extends RefCounted

# Rill's trough: a board for the weir, mud for the river, eight beads for the eggs and the
# boat that he means to launch. First all at once, the way he'd planned it. Then slowly.
# g is the activity (minigames.gd).

const GATE := 176.0
const BOAT := 478.0
const FULL := 540.0 # how far the water has to come before it can start to lift anything
const TRIES := 3
const LIMIT := 0.5 # about where the beads start to go

var state := "pin" # pin, wave, look, ready, pour, float, done
var at := 0.0
var clock := 0.0
var tries := 0
var kept := 8
var beads := [] # [where, how firmly it sits, how near to going, how fast (gone if it moves), home]
var open := 0.0
var flow := 0.0
var front := GATE
var lift := 0.0
var pours := [] # when he tips the next bucket in
var surge := 0.0
var warned := false
var slid := 0.0 # how far the boat's been knocked
var spin := 0.0
var creak := 0.0

func begin(_g) -> void:
	_lay()

func _lay() -> void:
	beads = []
	for i in 8:
		var a := TAU * i / 8.0 + 0.3
		var p := Vector2(326, 206) + Vector2(cos(a) * 40.0, sin(a) * 34.0) * (1.0 if i % 2 == 0 else 0.52)
		beads.append([p, LIMIT + [0.0, 0.09, 0.03, 0.12, 0.06, 0.15, 0.02, 0.10][i], 0.0, Vector2.ZERO, p])
	open = 0.0
	flow = 0.0
	front = GATE
	lift = 0.0
	surge = 0.0
	slid = 0.0
	spin = 0.0
	clock = 0.0
	warned = false
	pours = [5.0, 10.0, 15.5]

func _go(s: String) -> void:
	state = s
	at = 0.0

func left() -> int:
	return beads.filter(func(b): return b[3] == Vector2.ZERO).size()

# How long until the next bucket goes in.
func soon() -> float:
	return pours[0] - clock if not pours.is_empty() else 99.0

func update(g, d: float) -> void:
	var main = g.main
	at += d
	match state:
		"pin":
			if at - d <= 0.0:
				g.say("rill", "That's the gate. That's the river, before. Beads are the eggs: one for every fifty. Go on. Pull the pin.", true)
			if main._just("ok") and at > 0.4:
				main._sfx("clatter", -4)
				main._rumble(0.6, 0.5, 0.3)
				_go("wave")
		"wave":
			front = minf(616.0, GATE + at * 520.0)
			for i in beads.size():
				var b: Array = beads[i]
				if front > b[0].x and b[3] == Vector2.ZERO:
					b[3] = Vector2(250.0 + i * 23.0, (i * 37 % 90) - 45.0)
					g.burst(b[0], Color("cfeaff"), 4)
			if front > BOAT - 60.0 and slid <= 0.0:
				main._sfx("spill", 0)
				g.burst(Vector2(BOAT, 206), Color("cfeaff"), 18)
			if front > BOAT - 60.0:
				slid = minf(1.0, slid + d * 1.6)
				spin = slid
			_roll(d)
			if at > 1.7:
				_go("look")
				g.say("rill", "...There's none left. There's not ONE.", true)
		"look":
			if at > 3.4:
				main._sfx("ok", -8)
				_lay()
				_go("ready")
				g.say("rill", "Again. Slow. I'll tip the water in, and you hold the gate. When it lifts my boat, we're there.", true)
		"ready":
			if at > 1.0 and Input.is_action_pressed("ok"):
				tries += 1
				_go("pour")
		"pour":
			_pour(g, d)
		"float":
			_roll(d)
			slid = minf(1.0, slid + d * 0.25)
			if at > 3.6:
				kept = left()
				if kept < 4 and tries < TRIES:
					g.say("rill", "That's %s. No. Again. I've got the rest of them back, they were in my sleeve." % ("none" if kept == 0 else "only " + ["", "one", "two", "three"][kept]), true)
					g.struggle += 1
					_lay()
					_go("ready")
				else:
					g.result = kept
					g.summary = "The water came up slowly, and the boat floated off its stand. %s" % (
						"All eight beads stayed where they were." if kept == 8 else ("Not one of the beads stayed where it was." if kept == 0 else "%d of the 8 beads stayed where they were." % kept))
					g.done = true

func _pour(g, d: float) -> void:
	var main = g.main
	clock += d
	var hold := Input.is_action_pressed("ok")
	# the board's swollen: it comes up in little jumps, and it won't stay up by itself
	var was := int(open * 14.0)
	open = clampf(open + (0.42 if hold else -0.40) * d, 0.0, 1.0)
	creak = maxf(0.0, creak - d)
	if hold and int(open * 14.0) != was and creak <= 0.0:
		creak = 0.16
		main._sfx("tick", -14)
	if not pours.is_empty():
		if soon() < 1.5 and not warned:
			warned = true
			main._sfx("step_wet", -8)
			g.say("rill", ["Bucket! Mind!", "Another one! Ready?", "Last bucket! It's a big one!"][3 - pours.size()], true)
		if soon() <= 0.0:
			surge = 0.66 if pours.size() == 1 else 0.54
			pours.pop_front()
			warned = false
			main._sfx("spill", -4)
			main._rumble(0.25, 0.1, 0.15)
			g.burst(Vector2(104, 190), Color("cfeaff"), 12)
	surge = move_toward(surge, 0.0, 0.24 * d)
	flow = lerpf(flow, open * 0.95 + surge, 1.0 - exp(-d * 2.6))
	if front < FULL:
		front = clampf(front + (flow * 92.0 - 5.0) * d, GATE, FULL)
	else:
		lift = clampf(lift + (flow * 0.24 - 0.015) * d, 0.0, 1.0)
	var worst := 0.0
	var firm := 0.13 if g._relaxed() else 0.0
	for b in beads:
		if front < b[0].x or b[3] != Vector2.ZERO:
			continue
		b[2] = clampf(b[2] + (flow - b[1] - firm) * d * (3.4 if flow > b[1] + firm else 2.0), 0.0, 1.0)
		worst = maxf(worst, b[2])
		if b[2] >= 1.0:
			b[3] = Vector2(70.0 + flow * 90.0, randf_range(-26.0, 26.0))
			main._sfx("dart", -10)
			main._rumble(0.0, 0.3, 0.06)
			g.say("rill", "That's fifty. That's fifty of them, gone." if left() == 7 else "Another fifty. EASY!", true)
	if worst > 0.45:
		g.say("rill", "They're moving. Ease it. EASE it.")
	elif front >= FULL and lift > 0.45:
		g.say("rill", "She's lifting. Look at her. Nobody breathe.")
	_roll(d)
	if lift >= 1.0:
		main._sfx("mission", -6)
		g.burst(Vector2(BOAT, 206), Color("ffd27a"), 16)
		g.say("rill", "She's up! She's UP! %s" % ("And they're all still asleep!" if left() == 8 else "And there's %s left." % ("nobody" if left() == 0 else "some of them")), true)
		_go("float")

func _roll(d: float) -> void:
	for b in beads:
		if b[3] != Vector2.ZERO:
			b[0] += b[3] * d
			b[0].y = clampf(b[0].y, 122.0, 290.0)
			b[3] = b[3] * exp(-d * 0.35)
			if b[3].length() < 4.0:
				b[3] = Vector2(4.0, 0)
			if b[0].x > 600.0:
				b[0].x = 600.0 + fposmod(b[4].x * 7.0, 12.0)

func pace() -> String:
	if flow < 0.06:
		return "still"
	if flow < LIMIT - 0.12:
		return "gentle"
	return "quick" if flow < LIMIT + 0.02 else "too quick"

func draw(g, c: CanvasItem) -> void:
	var main = g.main
	var still: bool = main.fx_off
	g.j_at = at
	c.draw_texture_rect_region(main._img("ground/boardwalk.jpg"), Rect2(0, 0, 640, 400), Rect2(0, 0, 768, 480), Color(0.66, 0.60, 0.62))
	c.draw_rect(Rect2(0, 0, 640, 400), Color(0.12, 0.08, 0.16, 0.25))
	# the trough: planks round it, mud in the bottom
	var box := Rect2(28, 106, 592, 200)
	c.draw_rect(Rect2(box.position + Vector2(4, 9), box.size), Color(0.05, 0.03, 0.08, 0.45))
	c.draw_texture_rect_region(main._img("ground/deck_planks.jpg"), box, Rect2(0, 0, 768, 260), Color(0.80, 0.62, 0.46))
	c.draw_rect(box, Color(0.20, 0.12, 0.10, 0.8), false, 2.0)
	var pit := Rect2(42, 120, 564, 172)
	c.draw_texture_rect_region(main._img("ground/mud_bank.jpg"), pit, Rect2(0, 100, 768, 234), Color(0.84, 0.74, 0.70))
	c.draw_rect(Rect2(pit.position, Vector2(pit.size.x, 7)), Color(0.06, 0.03, 0.06, 0.40))
	# the nursery: a ring of pebbles pressed into the mud
	c.draw_set_transform(Vector2(326, 206), 0.0, Vector2(1, 0.86))
	c.draw_circle(Vector2.ZERO, 58.0, Color(0.16, 0.10, 0.14, 0.30), true, -1.0, true)
	for i in 22:
		var p := Vector2.from_angle(TAU * i / 22.0) * 58.0
		c.draw_circle(p, 4.2 + i % 3, Color(0.42, 0.38, 0.42), true, -1.0, true)
		c.draw_circle(p + Vector2(-1, -1), 2.6, Color(0.64, 0.60, 0.62), true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the stand she's on
	for sx in [-34.0, 26.0]:
		c.draw_rect(Rect2(BOAT + sx, 166, 8, 80), Color("5d3d2c"))
		c.draw_rect(Rect2(BOAT + sx, 166, 3, 80), Color("8a6046"))
	_water(g, c, pit)
	# the eight of them
	for b in beads:
		var p: Vector2 = b[0]
		if not still and b[3] == Vector2.ZERO:
			p.x += sin(at * 40.0 + b[4].y) * 1.8 * b[2]
		c.draw_circle(p + Vector2(1, 3), 8.0, Color(0.05, 0.03, 0.1, 0.4), true, -1.0, true)
		c.draw_circle(p, 8.0, Color("d98c9c"), true, -1.0, true)
		c.draw_circle(p + Vector2(-1.5, -2), 5.4, Color("ffd9cf"), true, -1.0, true)
		c.draw_circle(p + Vector2(-2.5, -3), 2.0, Color.WHITE, true, -1.0, true)
		if b[2] > 0.3 and b[3] == Vector2.ZERO:
			c.draw_arc(p, 12.0, 0, TAU, 24, Color(1.0, 0.72, 0.30, b[2]), 2.4, true)
	# her
	var up := lift if state != "wave" and state != "look" else 0.0
	var bob := 0.0 if still or up < 0.4 else sin(at * 2.4) * 1.5 * up
	var bp := Vector2(BOAT, 206 + bob)
	if state in ["wave", "look"]:
		bp += Vector2(88, 40) * slid
	elif state == "float":
		bp.x += 48.0 * smoothstep(0.0, 1.0, slid)
	var turn := PI / 2.0 + spin * 0.9 + (0.0 if still else sin(at * 1.7) * 0.03 * up)
	c.draw_set_transform(bp + Vector2(3, 6 + up * 5.0), turn, Vector2.ONE)
	c.draw_texture_rect(main._img("spr/boat_small.png"), Rect2(-24, -64, 48, 128), false, Color(0.02, 0.02, 0.08, 0.38))
	c.draw_set_transform(bp, turn, Vector2.ONE * (1.0 + up * 0.07))
	c.draw_texture_rect(main._img("spr/boat_small.png"), Rect2(-24, -64, 48, 128), false)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_gate(c)
	# him, and the bucket
	var pour := state == "pour" and soon() < 1.5
	g._j_fig(c, "rill", Vector2(104, 112), 0, pour or state == "wave", 92.0)
	var tip := 1.0 if surge > 0.2 else 0.0
	c.draw_set_transform(Vector2(146, 92 - (12.0 if pour else 0.0)), -1.9 * tip, Vector2.ONE)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-13, -11), Vector2(13, -11), Vector2(9, 12), Vector2(-9, 12)]), Color("7a5238"))
	c.draw_rect(Rect2(-13, -13, 26, 5), Color("a97a54"))
	c.draw_rect(Rect2(-11, -2, 22, 2.5), Color("4c3226"))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	g._j_fig(c, main._outfit_sheet(), Vector2(226, 112), 0, false, 92.0)
	var lost := 8 - left()
	g._hud(c, "Beads: %d of 8" % (8 - lost), "" if state in ["pin", "wave", "look"] else "The water: %s" % pace())
	var foot: String = { "pin": "{A}: pull the pin", "ready": "Hold {A}: lift the gate   Let go: it sinks back", "pour": "Hold {A}: lift the gate   Let go: it sinks back" }.get(state, "")
	if foot != "":
		main._foot(c, main._gtxt(foot))
	g._d_bits(c)
	g._d_said(c)

func _water(g, c: CanvasItem, pit: Rect2) -> void:
	var main = g.main
	var still: bool = main.fx_off
	var tex: Texture2D = main._img("ground/river_water.jpg")
	var deep := 1.0 if state != "wave" and state != "look" else 0.55
	c.draw_texture_rect_region(tex, Rect2(pit.position, Vector2(GATE - pit.position.x, pit.size.y)), Rect2(0, 0, 180, 230), Color(0.80, 0.95, 1.0, deep))
	if front <= GATE + 1.0:
		return
	# a ragged edge, so it looks as if it's feeling its way
	var pts := PackedVector2Array([Vector2(GATE, pit.position.y), Vector2(GATE, pit.end.y)])
	var uvs := PackedVector2Array([Vector2(GATE / 768.0, 0.1), Vector2(GATE / 768.0, 0.4)])
	var rim := PackedVector2Array()
	for i in 49:
		var y := pit.end.y - pit.size.y * i / 48.0
		var x := front + sin(i * 0.52 + front * 0.03) * 5.0 + sin(i * 0.19 + 1.0) * 9.0 - 26.0 * pow(absf(i / 24.0 - 1.0), 2.0)
		x = clampf(x, GATE, pit.end.x)
		rim.append(Vector2(x, y))
		pts.append(Vector2(x, y))
		uvs.append(Vector2(x / 768.0, 0.1 + 0.3 * (y - pit.position.y) / pit.size.y))
	var a := 0.62 + 0.22 * lift
	c.draw_polygon(pts, PackedColorArray([Color(0.78, 0.94, 1.0, a)]), uvs, tex)
	c.draw_polyline(rim, Color(1, 1, 1, 0.75), 2.6, true)
	# which way it's going, and how fast
	var n := 26
	for i in n:
		var y := pit.position.y + 10.0 + fposmod(i * 47.0, pit.size.y - 20.0)
		var run := 0.0 if still else clock * 60.0 + at * 90.0 * flow
		var x := GATE + fposmod(i * 83.0 + run, 430.0)
		var tall := 8.0 + 60.0 * clampf(flow, 0.0, 1.0)
		if x + tall < front - 26.0:
			c.draw_line(Vector2(x, y), Vector2(x + tall, y), Color(1, 1, 1, 0.16 + 0.4 * clampf(flow, 0.0, 1.0)), 1.8, true)

func _gate(c: CanvasItem) -> void:
	# a board across, that lifts towards you
	var gone := state in ["wave", "look"]
	c.draw_rect(Rect2(GATE - 9, 108, 18, 16), Color("4c3226"))
	c.draw_rect(Rect2(GATE - 9, 288, 18, 16), Color("4c3226"))
	if gone:
		c.draw_set_transform(Vector2(GATE + 26, 276), 0.5, Vector2.ONE)
		c.draw_rect(Rect2(-70, -6, 140, 12), Color("8a6046"))
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var up := open * 26.0
	c.draw_rect(Rect2(GATE - 6, 122, 13, 168), Color(0.04, 0.03, 0.08, 0.35 + 0.2 * open))
	c.draw_rect(Rect2(GATE - 7 - up * 0.35, 120 - up * 0.5, 14, 168), Color("8a6046"))
	c.draw_rect(Rect2(GATE - 7 - up * 0.35, 120 - up * 0.5, 4, 168), Color("b98a62"))
	for y in [150.0, 206.0, 262.0]:
		c.draw_rect(Rect2(GATE - 7 - up * 0.35, y - up * 0.5, 14, 3), Color("4c3226"))
	if state == "pin":
		c.draw_circle(Vector2(GATE, 206), 9.0, Color("3a2620"), true, -1.0, true)
		c.draw_circle(Vector2(GATE, 206), 6.0, Color("ffd27a"), true, -1.0, true)
