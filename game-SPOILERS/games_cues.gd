extends RefCounted

# Doing the noises with Crackle, in the kitchen of Number Nine. The script goes by a word
# at a time, and wherever there's a ring in it there's a noise missing. Which one it ought
# to be is in the words. Get it wrong, and the actors have to make it make sense.
# g is the activity (minigames.gd).

const WAYS := ["left", "up", "right", "down"]
const SPOT := { "left": Vector2(196, 116), "up": Vector2(320, 64), "right": Vector2(444, 116), "down": Vector2(320, 164) }
const NAMES := { "cup": "TEA", "knock": "DOOR", "horse": "HORSE", "rain": "RAIN", "goose": "GOOSE", "phone": "TELEPHONE", "kettle": "KETTLE", "horn": "FERRY", "steps": "GRAVEL" }
# What's on the table (left, up, right, down), and then the script. Each * is a noise.
const SCENES := [
	["The first evening", ["cup", "knock", "horse", "rain"], [
		["Maud stirred her tea, and set down the cup. * 'It's coming on to rain,' she said. *", ["cup", "rain"]],
		["'Now, who can that be?' There was a knock at the door. *", ["knock"]],
		["It was only the milkman. His horse was stamping at the gate. * It rained a bit harder. *", ["horse", "rain"]],
		["'You'll have a cup of tea?' He had it in one go, and put it down. * And off went the horse. *", ["cup", "horse"]],
	]],
	["Year seven. The one with the goose", ["kettle", "phone", "goose", "horn"], [
		["The kettle was just coming to the boil * when the telephone rang. *", ["kettle", "phone"]],
		["'Maud, it's the Doctor. As you know, I've lost a goose. It isn't with you?' 'No,' said Maud. *", ["goose"]],
		["Down in the harbour, the ferry was leaving. * 'There goes Arthur,' said Maud. The goose agreed. *", ["horn", "goose"]],
		["She saw to the kettle. * The telephone rang again. * It was for the goose. *", ["kettle", "phone", "goose"]],
	]],
	["The last Thursday", ["steps", "rain", "knock", "cup"], [
		["It was a filthy night, and coming down in sheets. * The Doctor finished his tea. *", ["rain", "cup"]],
		["And then there were footsteps, outside on the gravel. * They stopped. The rain didn't. *", ["steps", "rain"]],
		["Maud put her cup down, very quietly. * The footsteps came a little nearer. *", ["cup", "steps"]],
		["And there was a knock at the door. *", ["knock"]],
	]],
]
# When it wasn't that. They never stop; they never have.
const WRONG := {
	"cup": [["asyou", "'Somebody has put down a cup,' said the Doctor. 'Meaningfully.'"], ["tuned", "And everybody stopped, for a moment, and had some tea."]],
	"knock": [["tuned", "There was somebody at the door. ...It was somebody else. They went away."], ["meanwhile", "'That'll be next door's knocker,' said Maud. 'It carries.'"]],
	"horse": [["asyou", "'Good heavens, Maud, there's a HORSE in here!'"], ["tuned", "A horse went by. It had nothing to do with any of this."], ["meanwhile", "'Mind the rug,' said Maud, to the horse."]],
	"rain": [["tuned", "And it came on to rain, in the kitchen, in a small way."], ["asyou", "'As you know, Maud, that's your roof.'"]],
	"goose": [["meanwhile", "'Don't answer it back,' said Maud. 'It only encourages it.'"], ["asyou", "'I didn't catch that,' said the Doctor, to the goose."], ["tuned", "Nobody mentioned the goose."]],
	"phone": [["meanwhile", "'Let it ring,' said Maud. 'It's only the telephone.'"], ["tuned", "The telephone rang. It was a wrong number. It was the wrong telephone."]],
	"kettle": [["asyou", "'You've got a kettle on, Maud. Unless that's me.'"], ["tuned", "Somewhere, for reasons of its own, a kettle boiled."]],
	"horn": [["tuned", "The ferry came by the house, rather close."], ["meanwhile", "'He's early,' said Maud. 'And he's in the garden.'"]],
	"steps": [["tuned", "Somebody walked past the window. We never do find out who."], ["asyou", "'I'm pacing,' said the Doctor. He hadn't got up."]],
}
const MISSED := [["tuned", "...There was a noise. You'd have known it, if you'd heard it."], ["crackle", "That was one! You just missed one! It's all right, they think that it's tension."], ["meanwhile", "'It's very quiet,' said Maud. 'Isn't it quiet?' She waited."]]
const RIGHT := ["Oh, that's LOVELY. I believed that.", "Yes! Did you hear them? They all leaned in!", "Ooh, good hands. Good HANDS.", "That was better than mine! Don't tell anybody!"]

var act := 0
var line := 0
var toks := [] # [words, how wide, when it's said, the noise that's wanted, how it went]
var at := 0.0 # how far through the line they've got
var ends := 0.0
var state := "title"
var wait := 2.0
var right := 0
var of := 0
var table := {} # which way: which noise
var hit := {} # which way: how lately
var row := 0
var spoke := 0
var clock := 0.0

func begin(_g) -> void:
	of = 0
	for s in SCENES:
		for l in s[2]:
			of += l[1].size()
	_lay(SCENES[0][1])

func _lay(what: Array) -> void:
	for i in 4:
		table[WAYS[i]] = what[i]

func _load(g) -> void:
	var l: Array = SCENES[act][2][line]
	toks = []
	var when := 1.1 # time to read a little way ahead
	var n := 0
	for w in l[0].split(" "):
		if w == "*":
			toks.append(["*", 0.0, when, l[1][n], ""])
			n += 1
			when += 0.95
		else:
			toks.append([w, 0.0, when, "", ""])
			when += 0.17 + w.length() * 0.026 + (0.22 if w.rstrip("'").right(1) in [".", "?", "!"] else 0.0)
	ends = when + 0.25
	at = 0.0
	state = "read"
	if g.twist and line > 0:
		var what: Array = SCENES[act][1].duplicate()
		while what == WAYS.map(func(k): return table[k]):
			what.shuffle()
		_lay(what)
		g.main._sfx("clatter", -14)

func _pace(g) -> float:
	return 0.72 if g._relaxed() else 1.0

# The ring that's open now, or -1.
func open() -> int:
	for i in toks.size():
		if toks[i][3] != "" and toks[i][4] == "" and at >= toks[i][2] - 0.38 and at <= toks[i][2] + 0.85:
			return i
	return -1

func _say(g, l: Array) -> void:
	g.say(l[0], l[1], true)

func update(g, d: float) -> void:
	clock += d
	for k in hit:
		hit[k] = maxf(0.0, hit[k] - d * 2.6)
	match state:
		"title":
			wait -= d
			if wait <= 0.0:
				_load(g)
		"read":
			at += d * _pace(g)
			_hands(g)
			for q in toks:
				if q[3] != "" and q[4] == "" and at > q[2] + 0.85:
					q[4] = "miss"
					row = 0
					spoke += 1
					_say(g, MISSED[spoke % MISSED.size()])
			if at >= ends:
				state = "after"
				wait = 0.5
		"after":
			wait -= d
			_hands(g)
			# whatever they've had to make up, they get to finish saying it
			if wait <= 0.0 and g.said_t < 0.5:
				_next(g)
		"over":
			wait -= d
			if wait <= 0.0:
				g.result = right
				g.summary = "%d of %d noises, in the right places.%s" % [right, of, "" if right < of else " Every one."]
				g.done = true

func _next(g) -> void:
	line += 1
	if line < SCENES[act][2].size():
		_load(g)
		return
	line = 0
	act += 1
	if act < SCENES.size():
		_lay(SCENES[act][1])
		toks = []
		state = "title"
		wait = 2.2
		g.main._sfx("clatter", -12)
		return
	act = SCENES.size() - 1
	line = SCENES[act][2].size() - 1
	state = "over"
	wait = 3.4
	g.main._sfx("mission", -8)
	if right >= of * 0.85:
		g.say("crackle", "And that's where it stops. They're all still listening! You can hear them listening!", true)
	elif right >= of * 0.5:
		g.say("crackle", "And that's where it stops. That was good. There was a lot of WEATHER in it.", true)
	else:
		g.say("crackle", "And that's where it stops. I've never heard it like that before. NOBODY has.", true)

func _hands(g) -> void:
	for k in WAYS:
		if not g.main._just(k):
			continue
		var what: String = table[k]
		hit[k] = 1.0
		g.main._sfx("cue_" + what, -5)
		var i := open()
		if i < 0:
			return # a spare noise. There's always room for one.
		if toks[i][3] == what:
			toks[i][4] = "good"
			right += 1
			row += 1
			g.main._rumble(0.0, 0.25, 0.05)
			g.burst(SPOT[k], Color("ffd27a"), 10)
			if row % 5 == 0:
				g.say("crackle", RIGHT[(row / 5) % RIGHT.size()])
		else:
			toks[i][4] = "wrong"
			row = 0
			g.struggle += 1
			spoke += 1
			_say(g, WRONG[what][spoke % WRONG[what].size()])
		return

func draw(g, c: CanvasItem) -> void:
	var main = g.main
	var big: bool = main._c("tsize") != 0
	c.draw_texture_rect_region(main._img("room/harbour_nine.jpg"), Rect2(0, 0, 640, 400), Rect2(100, 90, 960, 600), Color(0.46, 0.44, 0.52))
	g.j_at = clock
	g._j_fig(c, "hb_crackle", Vector2(62, 212), 0, false, 100.0)
	g._j_fig(c, main._outfit_sheet(), Vector2(118, 218), 0, false, 100.0)
	g._j_fig(c, "hb_tuned", Vector2(566, 216), 0, false, 104.0)
	# the table
	for k in WAYS:
		var p: Vector2 = SPOT[k]
		var h: float = hit.get(k, 0.0)
		main._hud_pill(c, Rect2(p - Vector2(52, 36), Vector2(104, 72)))
		if h > 0.0:
			c.draw_rect(Rect2(p - Vector2(50, 34), Vector2(100, 68)), Color(1, 0.82, 0.48, 0.30 * h))
		var jog := Vector2.ZERO if main.fx_off else Vector2(sin(clock * 60.0) * 3.0 * h, 0)
		c.draw_texture_rect(main._img("spr/cue_%s.png" % table[k]), Rect2(p + jog - Vector2(24, 34), Vector2(48, 48)), false)
		var nm: String = NAMES[table[k]]
		c.draw_string(main.font, p + Vector2(-50, 29), nm, HORIZONTAL_ALIGNMENT_CENTER, 100, 13 if big else 12, g.C_TEXT)
	_arrows(c)
	# the script
	main._panel(c, Rect2(34, 224, 572, 96))
	if state == "title":
		main._ctxt(c, 268, SCENES[act][0], 20, g.C_AQUA)
		main._ctxt(c, 294, "Read along, and do the noises at the rings.", 14, g.C_DIM)
	else:
		_script(g, c, 19 if big else 17)
	g._hud(c, "Noises: %d" % right, "Part %d of %d" % [act + 1, SCENES.size()])
	main._foot(c, g._steer_word() + ": make the noise on that side")
	g._d_bits(c)
	g._d_said(c)

# Four small arrowheads in the middle, so that it's plain which way is which.
func _arrows(c: CanvasItem) -> void:
	for k in WAYS:
		var v: Vector2 = { "left": Vector2.LEFT, "up": Vector2.UP, "right": Vector2.RIGHT, "down": Vector2.DOWN }[k]
		var m: Vector2 = Vector2(320, 114) + v * Vector2(26, 9)
		var o: Vector2 = v.orthogonal()
		c.draw_colored_polygon(PackedVector2Array([m + v * 6.0, m + o * 5.0, m - o * 5.0]), Color(1, 1, 1, 0.45 + 0.55 * hit.get(k, 0.0)))

func _script(g, c: CanvasItem, sz: int) -> void:
	var f: Font = g.main.font
	var space := f.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	var lines := [[]]
	var x := 0.0
	for q in toks:
		var w: float = 24.0 if q[0] == "*" else f.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
		if x + w > 536.0:
			lines.append([])
			x = 0.0
		lines[-1].append([q, x, w])
		x += w + space
	var tall := sz + 9.0
	var y := 272.0 - tall * lines.size() / 2.0 + sz * 0.95
	for l in lines:
		var from: float = 320.0 - (l[-1][1] + l[-1][2]) / 2.0
		for e in l:
			var q: Array = e[0]
			var px: float = from + e[1]
			if q[0] != "*":
				# what's been said is lit; what's coming is there to be read
				c.draw_string(f, Vector2(px, y), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, sz, g.C_TEXT if at >= q[2] else Color("a9b4c8"))
				continue
			var p := Vector2(px + 12.0, y - sz * 0.33)
			match q[4]:
				"good":
					c.draw_circle(p, 9.0, g.C_AMB, true, -1.0, true)
					c.draw_polyline(PackedVector2Array([p + Vector2(-4, 0), p + Vector2(-1, 3.5), p + Vector2(4.5, -3.5)]), g.C_INK, 2.0, true)
				"wrong", "miss":
					c.draw_arc(p, 8.0, 0, TAU, 28, g.C_BAD, 2.0, true)
					c.draw_line(p + Vector2(-3, 0), p + Vector2(3, 0), g.C_BAD, 2.0, true)
				_:
					var near := clampf(1.0 - absf(at - q[2]) / 0.9, 0.0, 1.0)
					var now: bool = at >= q[2] - 0.38
					c.draw_arc(p, 8.0, 0, TAU, 28, g.C_AMB if now else g.C_AQUA, 2.4, true)
					if now:
						c.draw_arc(p, 8.0 + 9.0 * clampf((q[2] + 0.1 - at) / 0.48, 0.0, 1.0), 0, TAU, 28, Color(g.C_AMB, 0.8 * near), 1.6, true)
		y += tall
