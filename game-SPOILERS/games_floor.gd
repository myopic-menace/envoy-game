extends RefCounted

# Every child everywhere has played it. In Anvil they mean it. Hop out of the warm squares
# before they're hot ones, and pick up the chalk. g is the activity (minigames.gd).

const W := 6
const H := 4
const TILE := Vector2(66, 56)
const AT := Vector2(122, 92)
const WANT := 12
var long := 48.0

var me := Vector2i(1, 2)
var from := Vector2(1, 2)
var hop := 1.0
var pell := Vector2i(4, 1)
var pell_from := Vector2(4, 1)
var pell_hop := 1.0
var warm := [] # about to be hot
var hot := []
var beat := 0.0
var at := 0.0
var n := 0
var chalk := Vector2i(3, 0)
var got := 0
var ouch := 0.0
var burns := 0
var over := 0.0
var clean := 0
var rep := 0.0

const SAYS := {
	"start": ["The floor's LAVA! It's not really. It's about two hundred metres down. But it's THERE."],
	"burn": ["You're OUT! You're not out, we haven't got enough people. Keep going!", "Hot hot hot! Your boots are smoking! That's so GOOD!", "The Tutor says that you should never do that. You did it REALLY well."],
	"good": ["You hop funny. It's because your knees go the wrong way.", "Nobody's ever stayed on this long! Well. I have.", "It's going to do the corners! It always does the corners!"],
	"fast": ["It's getting QUICKER! It isn't, it's me, I'm doing it!"],
}

# When it's a race, she wants it as well.
const FIRST_TO := 8
var race := false
var hers := 0
var pell_t := 1.5

func want() -> int:
	return FIRST_TO if race else WANT

func begin(g) -> void:
	race = g.twist
	long = 64.0 if g._relaxed() else 48.0
	if race:
		long += 30.0
	g.say("pell", SAYS["start"][0], true)

func pace(g) -> float:
	return lerpf(1.45, 0.92, clampf(at / long, 0.0, 1.0)) * (1.3 if g._relaxed() else 1.0)

func _all() -> Array:
	var out := []
	for x in W:
		for y in H:
			out.append(Vector2i(x, y))
	return out

# What gets warm next. There is always somewhere to go, and it's always one hop away.
func _pattern() -> Array:
	var out := []
	match [0, 3, 1, 3, 2, 4, 3, 5][n % 8]:
		0:
			var c := randi() % 2
			out = _all().filter(func(p): return p.x % 2 == c)
		1:
			var c := randi() % 2
			out = _all().filter(func(p): return p.y % 2 == c)
		2:
			var c := randi() % 2
			out = _all().filter(func(p): return (p.x + p.y) % 2 == c)
		3:
			out = _all()
			out.shuffle()
			out = out.slice(0, 9 + mini(n / 2, 5))
		4:
			out = _all().filter(func(p): return p.x == 0 or p.y == 0 or p.x == W - 1 or p.y == H - 1)
		5:
			out = _all().filter(func(p): return not (p.x == 0 or p.y == 0 or p.x == W - 1 or p.y == H - 1))
	if not out.has(me) and randf() < 0.6:
		out.append(me)
	var ways := [me + Vector2i(1, 0), me - Vector2i(1, 0), me + Vector2i(0, 1), me - Vector2i(0, 1)].filter(func(p): return p.x >= 0 and p.y >= 0 and p.x < W and p.y < H)
	if out.has(me) and ways.all(func(p): return out.has(p)):
		out.erase(ways[randi() % ways.size()])
	return out

func _new_chalk() -> void:
	var free := _all().filter(func(p): return p != me and p != pell and absi(p.x - me.x) + absi(p.y - me.y) >= 2 and (not race or absi(p.x - pell.x) + absi(p.y - pell.y) >= 2))
	chalk = free[randi() % free.size()]

func update(g, d: float) -> void:
	var main = g.main
	at += d
	hop = minf(1.0, hop + d * 6.5)
	pell_hop = minf(1.0, pell_hop + d * 5.0)
	ouch = maxf(0.0, ouch - d)
	if over > 0.0:
		over -= d
		if over <= 0.0:
			g.result = clampi(got, 1, WANT)
			g.summary = "%d pieces of chalk, and %s." % [got, "not one burn" if burns == 0 else ("one warm boot" if burns == 1 else "%d warm boots" % burns)]
			if race:
				g.points = 1 if got > hers else 0
				g.summary = "Chalk: you %d, Pell %d. %s" % [got, hers, "She's looking at her feet as though they've let her down." if got > hers else "She has put hers behind both ears."]
			g.done = true
		return
	rep = maxf(0.0, rep - d)
	if hop >= 0.75 and ouch < 0.75:
		for k in [["left", Vector2i(-1, 0)], ["right", Vector2i(1, 0)], ["up", Vector2i(0, -1)], ["down", Vector2i(0, 1)]]:
			if main._just(k[0]) or (Input.is_action_pressed(k[0]) and rep <= 0.0):
				var to: Vector2i = me + k[1]
				if to.x < 0 or to.y < 0 or to.x >= W or to.y >= H:
					continue
				from = Vector2(me)
				me = to
				hop = 0.0
				rep = 0.24
				main._sfx("step_hard", -8)
				break
	if race:
		pell_t -= d
		if pell_t <= 0.0:
			pell_t = 0.62 if g._relaxed() else 0.46
			_pell_runs()
		if pell == chalk and pell_hop > 0.5 and me != chalk:
			hers += 1
			main._sfx("tick", -10)
			if hers >= FIRST_TO:
				_end(g)
				return
			if hers % 2 == 0:
				g.say("pell", ["MINE! That's mine!", "You were LOOKING at it! You've got to hop!", "I've got it! I've got it in my SOCK!"][hers / 2 % 3])
			_new_chalk()
	if me == chalk and hop > 0.5:
		got += 1
		main._sfx("tick", 0)
		main._sfx("journal", -14)
		g.burst(_mid(Vector2(me)) - Vector2(0, 14), Color("fff6e0"), 8)
		if got >= want():
			_end(g)
			return
		if got % 4 == 0:
			g.say("pell", SAYS["good"][(got / 4) % 3])
		_new_chalk()
	beat += d / pace(g)
	if beat >= 1.0:
		beat = 0.0
		n += 1
		hot = warm
		warm = _pattern()
		if not hot.is_empty():
			main._sfx("far_steam", -12)
		if n == 14:
			g.say("pell", SAYS["fast"][0])
		if not race:
			_pell_hops()
	# they're only hot for the first part of the beat; then they're only black
	if beat > 0.42:
		hot = []
	if hot.has(me) and hop > 0.5 and ouch <= 0.0:
		ouch = 1.3
		burns += 1
		g.struggle += 1
		main._sfx("dart", -2)
		main._rumble(0.4, 0.3, 0.15)
		g.burst(_mid(Vector2(me)), Color("ff9a4a"), 14)
		g.say("pell", SAYS["burn"][burns % 3], true)
	if at >= long:
		_end(g)

func _end(g) -> void:
	over = 2.2
	if race:
		warm = []
		hot = []
		g.main._sfx("mission", -6)
		g.say("pell", "You WON! How did you WIN? You've got such big FEET!" if got > hers else "I WIN! I always win! You were really close! You weren't, but you hop NICELY!", true)
		return
	warm = []
	hot = []
	g.main._sfx("mission", -6)
	g.say("pell", "That's the bell. You were GOOD. You were good for somebody who's only been on a planet for a day." if got >= WANT / 2 else "That's the bell! Never mind. You're better than the Tutor. She just stands there and sighs.", true)

# Pell has lived here all her life, and knows which way it will go.
func _pell_hops() -> void:
	var ways := [pell, pell + Vector2i(1, 0), pell - Vector2i(1, 0), pell + Vector2i(0, 1), pell - Vector2i(0, 1)].filter(func(p): return p.x >= 0 and p.y >= 0 and p.x < W and p.y < H and not warm.has(p) and p != me)
	if ways.is_empty():
		ways = _all().filter(func(p): return not warm.has(p) and p != me)
	if ways.is_empty():
		return
	pell_from = Vector2(pell)
	pell = ways[randi() % ways.size()]
	pell_hop = 0.0 if Vector2(pell) != pell_from else 1.0

# Straight for the chalk, by way of anywhere that isn't about to be hot.
func _pell_runs() -> void:
	var best := pell
	var how := 99
	for w in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var p: Vector2i = pell + w
		if p.x < 0 or p.y < 0 or p.x >= W or p.y >= H or p == me or hot.has(p) or (warm.has(p) and beat > 0.45):
			continue
		var far: int = absi(p.x - chalk.x) + absi(p.y - chalk.y) + (2 if warm.has(p) else 0)
		if far < how:
			how = far
			best = p
	pell_from = Vector2(pell)
	pell_hop = 0.0 if best != pell else 1.0
	pell = best

func _mid(p: Vector2) -> Vector2:
	return AT + (p + Vector2(0.5, 0.5)) * TILE

func _figure(g, c: CanvasItem, sheet: String, a: Vector2, b: Vector2, k: float, tall: float, tint := Color.WHITE) -> void:
	var p := _mid(a.lerp(b, smoothstep(0.0, 1.0, k)))
	var face := 0
	if k < 1.0:
		face = 2 if b.x > a.x else (1 if b.x < a.x else (3 if b.y < a.y else 0))
	c.draw_set_transform(p + Vector2(0, 8), 0.0, Vector2(1, 0.36))
	c.draw_circle(Vector2.ZERO, 15.0, Color(0, 0, 0, 0.35), true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var tex: Texture2D = g.main._char(sheet)
	var cell: float = g.main._walk_sheet_cell(tex)
	var hh := tall * cell / 96.0
	g.main._fig(c, tex, Rect2(p.x - tall / 2.0, p.y + 12.0 - hh - sin(k * PI) * 20.0, tall, hh), Rect2(face * 96, cell if k < 1.0 else 0.0, 96, cell), tint)

func draw(g, c: CanvasItem) -> void:
	var main = g.main
	var still: bool = main.fx_off
	c.draw_texture_rect(main._img("scene/kiln_arrival.jpg"), Rect2(-20, -50, 720, 450), false, Color(0.42, 0.38, 0.42))
	var all := Rect2(AT, Vector2(W, H) * TILE)
	main._box(c, all.grow(12), Color("120d12"), 8)
	main._box(c, all.grow(9), Color("4a3a38"), 7)
	for p in _all():
		var r := Rect2(AT + Vector2(p) * TILE, TILE).grow(-2.0)
		var s := fposmod(p.x * 37.0 + p.y * 61.0, 7.0) / 7.0
		c.draw_rect(Rect2(AT + Vector2(p) * TILE, TILE), Color("1a1216"))
		var base := Color("4b4048").lerp(Color("5a4c50"), s)
		var w: bool = warm.has(p) and beat > 0.12
		var is_hot: bool = hot.has(p)
		var glow := smoothstep(0.12, 1.0, beat) if w else 0.0
		if is_hot:
			main._box(c, r, Color("ffb24a"), 5)
			main._box(c, r.grow(-6), Color("ffdf8a"), 5)
			for i in (0 if still else 3):
				var u := fposmod(at * 2.0 + i * 0.33 + s, 1.0)
				c.draw_circle(r.position + Vector2(14.0 + i * 18.0, 30.0 - u * 30.0), 4.0 * (1.0 - u), Color(1, 0.6, 0.2, 1.0 - u), true, -1.0, true)
		else:
			main._box(c, r, base.lerp(Color("b8431c"), glow * 0.85), 5)
			main._box(c, Rect2(r.position, Vector2(r.size.x, 3)), Color(1, 1, 1, 0.10), 3)
			# the seams light up first: that's the warning
			var a := r.position + Vector2(r.size.x * (0.2 + s * 0.3), 4)
			var b := r.get_center() + Vector2(-6 + s * 10, 3)
			var e := r.end - Vector2(r.size.x * (0.15 + s * 0.3), 4)
			var seam := Color("2c2026") if not w else Color("ff9a3c").lerp(Color("ffe08a"), glow)
			c.draw_polyline(PackedVector2Array([a, b, e]), seam, 1.6 + glow * 2.0, true)
			c.draw_line(b, Vector2(r.end.x - 4, r.position.y + 12), seam, 1.2 + glow * 1.5, true)
			if w and main._c("cb") == 1:
				main._ctxt(c, r.get_center().y + 6, "!", 20, Color("fff0d0"), r.position.x, r.size.x)
	if over <= 0.0:
		var q := _mid(Vector2(chalk)) + Vector2(0, 0.0 if still else sin(at * 4.0) * 2.0)
		c.draw_circle(q, 14.0, Color(1, 0.96, 0.85, 0.16), true, -1.0, true)
		c.draw_line(q + Vector2(-8, 5), q + Vector2(8, -5), Color(0, 0, 0, 0.4), 8.0, true)
		c.draw_line(q + Vector2(-8, 3), q + Vector2(8, -7), Color("fff8e8"), 6.0, true)
		c.draw_line(q + Vector2(-7, 1), q + Vector2(6, -7), Color.WHITE, 1.5, true)
	var mine := [me, from, hop, main._outfit_sheet(), 92.0, Color.WHITE if ouch <= 0.0 or fposmod(ouch * 8.0, 1.0) > 0.5 else Color(1, 0.7, 0.5)]
	var girl := [pell, pell_from, pell_hop, "pell", 82.0, Color.WHITE]
	for f in ([mine, girl] if me.y <= pell.y else [girl, mine]):
		_figure(g, c, f[3], f[1], Vector2(f[0]), f[2], f[4], f[5])
	g._hud(c, "You %d, Pell %d. First to %d" % [got, hers, FIRST_TO] if race else "Chalk: %d of %d" % [got, WANT], "The bell: %d" % maxi(0, int(ceil(long - at))))
	main._foot(c, g._steer_word() + ": hop. Off the glowing ones!")
	g._d_bits(c)
	g._d_said(c, me.y >= 2)
