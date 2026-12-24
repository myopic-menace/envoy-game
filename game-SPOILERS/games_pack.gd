extends RefCounted

# The locker. Nine things that people have given you, thirty spaces, and one door. g is the
# activity (minigames.gd).

const W := 6
const H := 5
const CELL := 46.0
const AT := Vector2(44, 92)
# picture, what it is, which cells it fills, who has something to say when it goes in, and what
const THINGS := [
	["umbrella", "Proctor Hale's umbrella", [[0, 0], [1, 0], [2, 0], [3, 0]], "It has 'PROPERTY OF THE ACADEMY' on the handle. I believe that's his way of saying he expects you back."],
	["kettle", "The kettle", [[0, 0], [1, 0], [0, 1], [1, 1]], "I'd like it noted that I protested. I'd also like it kept level."],
	["marigolds", "Director Okonkwo's marigolds", [[0, 0], [1, 0], [0, 1], [1, 1]], "She has written out how to look after them. It's longer than the treaty handbook."],
	["scarf", "Pim's scarf", [[0, 0], [0, 1], [1, 1], [1, 2]], "Pim knitted it in one night. One can tell where the night got difficult."],
	["wrench", "Bex's valve key", [[0, 0], [1, 0], [2, 0], [1, 1]], "'For when you've tried being nice to her.' Bex means the ship. I asked."],
	["boot_tall", "A boot", [[0, 0], [1, 0], [1, 1]], "There's only the one. The other's in a locker on Luna, and it's a long story, and it isn't mine."],
	["book", "Noor's dictionary", [[0, 0], [1, 0]], "Eleven languages, and none of them are the one that you'll need. She has said so on the first page."],
	["mango", "A mango from the refectory", [[0, 0]], "That goes near the top, I think. I've seen how you look at it."],
	["letter", "A letter from home", [[0, 0]], "I haven't read it. I did notice that it's three pages, and that the last one's mostly kisses."],
]
const FIRST := [2, 0, 6, 3, 1, 5, 4, 7, 8]

# Ways that it all goes in, for when somebody has made a start: [across, down, turns] for each thing.
const WAYS := [
	[[1, 2, 0], [2, 3, 0], [4, 3, 0], [0, 2, 0], [2, 0, 0], [4, 1, 0], [1, 0, 1], [0, 1, 0], [5, 0, 0]],
	[[1, 2, 0], [3, 0, 0], [0, 0, 0], [1, 3, 1], [4, 2, 1], [0, 3, 3], [5, 0, 1], [3, 4, 0], [4, 4, 0]],
	[[1, 0, 0], [4, 3, 0], [0, 3, 0], [0, 0, 0], [2, 2, 0], [2, 3, 2], [5, 1, 1], [5, 0, 0], [2, 1, 0]],
	[[0, 0, 1], [2, 0, 0], [3, 3, 0], [4, 0, 0], [1, 1, 3], [1, 3, 1], [5, 3, 1], [5, 0, 0], [0, 4, 0]],
	[[3, 1, 1], [4, 3, 0], [4, 1, 0], [0, 2, 0], [1, 1, 1], [0, 0, 3], [3, 0, 0], [0, 4, 0], [1, 1, 0]],
	[[3, 0, 1], [4, 2, 0], [0, 0, 0], [0, 2, 1], [1, 3, 2], [4, 0, 3], [4, 4, 0], [0, 4, 0], [0, 2, 0]],
	[[0, 0, 0], [4, 3, 0], [4, 0, 0], [1, 3, 1], [2, 1, 2], [0, 1, 3], [1, 2, 1], [2, 1, 0], [0, 3, 0]],
	[[0, 1, 1], [4, 3, 0], [1, 3, 0], [3, 1, 1], [0, 0, 0], [2, 1, 3], [3, 0, 0], [3, 3, 0], [5, 2, 0]],
	[[2, 1, 1], [3, 0, 0], [4, 3, 0], [0, 2, 0], [0, 0, 1], [4, 1, 1], [3, 3, 1], [2, 0, 0], [3, 2, 0]],
	[[2, 3, 0], [0, 3, 0], [4, 0, 0], [0, 0, 0], [2, 1, 2], [1, 0, 0], [4, 4, 0], [3, 0, 0], [2, 4, 0]],
	[[0, 4, 0], [4, 3, 0], [2, 2, 0], [4, 0, 0], [0, 0, 0], [0, 1, 2], [3, 0, 1], [1, 3, 0], [5, 0, 0]],
	[[2, 0, 1], [0, 0, 0], [3, 1, 0], [2, 3, 1], [0, 2, 1], [4, 3, 1], [3, 0, 0], [5, 2, 0], [0, 4, 0]],
	[[0, 4, 0], [4, 3, 0], [2, 2, 0], [0, 1, 0], [3, 0, 2], [0, 0, 0], [2, 0, 0], [0, 3, 0], [5, 0, 0]],
	[[2, 4, 0], [4, 0, 0], [3, 2, 0], [0, 3, 1], [1, 0, 1], [0, 0, 3], [5, 2, 1], [1, 2, 0], [3, 0, 0]],
	[[2, 4, 0], [2, 2, 0], [0, 3, 0], [4, 0, 0], [1, 0, 3], [4, 2, 2], [0, 1, 1], [5, 0, 0], [0, 0, 0]],
	[[1, 4, 0], [4, 0, 0], [2, 2, 0], [0, 0, 0], [1, 0, 0], [4, 2, 0], [0, 2, 1], [5, 4, 0], [1, 3, 0]],
]
var way := [] # the one of them that this is
var stuck := [] # what's been riveted down

var grid := []
var where := {} # which thing is where: thing -> [corner, turns]
var hand := 0
var corner := Vector2i(1, 1)
var turns := 0
var hop := 0.0
var bad := 0.0
var at := 0.0
var shut := -1.0
var worn := false # the scarf, if it's round your neck
var tipped := 0
var rep := 0.0
var said := {}

static func cells(i: int, n: int) -> Array:
	var out := []
	for q in THINGS[i][2]:
		var p := Vector2i(q[0], q[1])
		for _k in n:
			p = Vector2i(-p.y, p.x)
		out.append(p)
	var lo := Vector2i(9, 9)
	for p in out:
		lo = Vector2i(mini(lo.x, p.x), mini(lo.y, p.y))
	return out.map(func(p): return p - lo)

static func size(i: int, n: int) -> Vector2i:
	var hi := Vector2i.ZERO
	for p in cells(i, n):
		hi = Vector2i(maxi(hi.x, p.x), maxi(hi.y, p.y))
	return hi + Vector2i.ONE

func begin(g) -> void:
	grid = []
	for _i in W * H:
		grid.append(-1)
	worn = g._relaxed()
	way = []
	stuck = []
	hand = FIRST[0]
	turns = 0 if worn else 1
	if g.twist:
		way = WAYS.pick_random()
		var big := [0, 1, 2, 4, 5] if worn else [0, 1, 2, 3, 4, 5]
		big.shuffle()
		stuck = big.slice(0, 2)
		for i in stuck:
			put(i, Vector2i(way[i][0], way[i][1]), way[i][2])
		take(left()[0])

func wanted() -> int:
	return THINGS.size() - int(worn)

func left() -> Array:
	return FIRST.filter(func(i): return i != hand and not where.has(i) and not (worn and i == 3))

func under(i: int, p: Vector2i, n: int) -> Array:
	var out := []
	for q in cells(i, n):
		var o: int = grid[(p + q).y * W + (p + q).x]
		if o >= 0 and not out.has(o):
			out.append(o)
	return out

func put(i: int, p: Vector2i, n: int) -> void:
	where[i] = [p, n]
	for q in cells(i, n):
		grid[(p + q).y * W + (p + q).x] = i

func lift(i: int) -> void:
	for k in grid.size():
		if grid[k] == i:
			grid[k] = -1
	corner = where[i][0]
	turns = where[i][1]
	where.erase(i)
	hand = i

func keep_in() -> void:
	if hand >= 0:
		var s := size(hand, turns)
		corner = corner.clamp(Vector2i.ZERO, Vector2i(W, H) - s)

func take(i: int) -> void:
	hand = i
	turns = 0 if worn or i < 0 else [0, 1, 0, 1, 0, 2, 0, 0, 0][i]
	hop = 1.0
	keep_in()

func update(g, d: float) -> void:
	var main = g.main
	at += d
	hop = maxf(0.0, hop - d * 5.0)
	bad = maxf(0.0, bad - d)
	if shut >= 0.0:
		var was := shut
		shut += d
		if was < 0.5 and shut >= 0.5:
			main._sfx("door_close", -2)
			main._rumble(0.4, 0.2, 0.15)
		if shut > 3.2:
			g.result = where.size() + int(worn)
			g.points = maxi(1, 300 - int(at)) if where.size() == wanted() else 0
			g.summary = "Everything's in, and the door has shut. Please don't open it quickly." if where.size() == wanted() else "%d things in the locker. The rest will ride in the cargo hold, and know it." % where.size()
			g.done = true
		return
	if way.is_empty() and at > 45.0 and tipped == 0 and not where.has(0):
		tipped = 1
		g.say("quill", "If it helps, Ambassador: the umbrella has always gone along the back.")
	elif at > 80.0 and tipped < 2:
		tipped = 2
		g.say("quill", "Anything square wants a corner. I've found that to be true of people as well.")
	if at > 110.0:
		g.struggle = maxi(g.struggle, 3)
	rep = maxf(0.0, rep - d)
	var go := Vector2i.ZERO
	for k in [["left", Vector2i(-1, 0)], ["right", Vector2i(1, 0)], ["up", Vector2i(0, -1)], ["down", Vector2i(0, 1)]]:
		if main._just(k[0]):
			go += k[1]
			rep = 0.30
		elif Input.is_action_pressed(k[0]) and rep <= 0.0:
			go += k[1]
	if go != Vector2i.ZERO:
		if rep <= 0.0:
			rep = 0.12
		corner += go
		main._sfx("move", -14)
		if hand < 0:
			corner = corner.clamp(Vector2i.ZERO, Vector2i(W - 1, H - 1))
		keep_in()
	if main._just("journal") and hand >= 0:
		turns = (turns + 1) % 4
		hop = 1.0
		main._sfx("step_soft", -4)
		keep_in()
	var step := (1 if main._just("tabr") else 0) - (1 if main._just("tabl") else 0)
	if step != 0 and not left().is_empty():
		var rest := left()
		var all := FIRST.filter(func(i): return i == hand or rest.has(i))
		take(all[(all.find(hand) + step + all.size()) % all.size()])
		main._sfx("move", -10)
	if main._just("ok"):
		_put(g)
	elif main._just("hint") and where.size() >= 6:
		give_up(g)

func _wont(g) -> void:
	bad = 0.35
	g.main._sfx("clatter", -14)
	g.say("quill", ["That's riveted, Ambassador. I was thorough.", "I used the long ones. I'm sorry. I was enjoying the noise.", "It won't come up. I've tried. I tried straight away."][int(at) % 3])

func _put(g) -> void:
	var main = g.main
	if hand < 0:
		var o: int = grid[corner.y * W + corner.x]
		if o >= 0 and stuck.has(o):
			_wont(g)
		elif o >= 0:
			lift(o)
			main._sfx("step_soft", -4)
		return
	var in_way := under(hand, corner, turns)
	if in_way.any(func(i): return stuck.has(i)):
		_wont(g)
		return
	if in_way.size() > 1:
		bad = 0.35
		main._sfx("clatter", -14)
		g.say("quill", ["It won't go, Ambassador. They've formed a sort of alliance.", "Two things want to be there already. I sympathise with all three.", "One can't push. I've seen the last ambassador push."][int(at) % 3])
		return
	var now := hand
	var from := corner
	var n := turns
	if in_way.size() == 1:
		lift(in_way[0])
		put(now, from, n)
		keep_in()
		main._sfx("step_wood", -4)
		return
	put(now, from, n)
	main._sfx("step_wood", -2)
	main._rumble(0.0, 0.2, 0.05)
	g.burst(AT + (Vector2(from) + Vector2(size(now, n)) * 0.5) * CELL, Color("e8c890"), 5)
	if not said.has(now):
		said[now] = true
		g.say("quill", THINGS[now][3], g.said_t < 0.8)
	var rest := left()
	if where.size() >= wanted():
		hand = -1
		shut = 0.0
		g.burst(AT + Vector2(W, H) * CELL * 0.5, Color("ffd27a"), 18)
		g.say("quill", "All of it. In THERE. I have carried four ambassadors, and not one of them has ever shut that door.", true)
	else:
		take(rest[0])

func give_up(g) -> void:
	hand = -1
	shut = 0.0
	g.say("quill", "Quite right. One should always leave a little behind. It gives the cargo hold something to do.", true)

func pic(g, c: CanvasItem, i: int, mid: Vector2, n: int, cell: float, tint := Color.WHITE) -> void:
	var tex: Texture2D = g.main._img("spr/fun_%s.png" % THINGS[i][0])
	var s := Vector2(size(i, 0)) * cell * 0.97
	c.draw_set_transform(mid, n * PI / 2.0, Vector2.ONE)
	c.draw_texture_rect(tex, Rect2(-s / 2.0, s), false, tint)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func middle(i: int, p: Vector2i, n: int) -> Vector2:
	return AT + (Vector2(p) + Vector2(size(i, n)) * 0.5) * CELL

func draw(g, c: CanvasItem) -> void:
	var main = g.main
	c.draw_texture_rect(main._img("room/quarters_room.jpg"), Rect2(-60, -40, 760, 475), false, Color(0.34, 0.36, 0.46))
	var box := Rect2(AT, Vector2(W, H) * CELL)
	main._box(c, box.grow(16), Color("20283f"), 10)
	main._box(c, box.grow(13), Color("5a6588"), 9)
	main._box(c, box.grow(5), Color("161c30"), 5)
	c.draw_rect(box, Color("2a3350"))
	for x in W:
		for y in H:
			c.draw_rect(Rect2(AT + Vector2(x, y) * CELL, Vector2(CELL, CELL)).grow(-1.0), Color(1, 1, 1, 0.045 if (x + y) % 2 else 0.075))
	c.draw_rect(Rect2(box.position, Vector2(box.size.x, 7)), Color(0, 0, 0, 0.35))
	c.draw_rect(Rect2(box.position, Vector2(7, box.size.y)), Color(0, 0, 0, 0.25))
	for i in where:
		var m := middle(i, where[i][0], where[i][1])
		pic(g, c, i, m + Vector2(2, 4), where[i][1], CELL, Color(0, 0, 0, 0.3))
		pic(g, c, i, m, where[i][1], CELL)
	for i in stuck:
		for q in cells(i, where[i][1]):
			var p := AT + (Vector2(where[i][0] + q) + Vector2(0.5, 0.5)) * CELL
			c.draw_circle(p + Vector2(0.8, 1.2), 4.4, Color(0, 0, 0, 0.45), true, -1.0, true)
			c.draw_circle(p, 3.8, Color("aeb9c9"), true, -1.0, true)
			c.draw_circle(p - Vector2(1, 1.2), 1.5, Color("f0f4fa"), true, -1.0, true)
	if hand >= 0 and shut < 0.0:
		var in_way := under(hand, corner, turns).size()
		var col := Color("86dccb") if in_way == 0 else (Color("ffd27a") if in_way == 1 else Color("efa8c8"))
		for q in cells(hand, turns):
			c.draw_rect(Rect2(AT + Vector2(corner + q) * CELL, Vector2(CELL, CELL)).grow(-1.5), Color(col, 0.34))
			c.draw_rect(Rect2(AT + Vector2(corner + q) * CELL, Vector2(CELL, CELL)).grow(-1.5), col, false, 1.6)
		var m := middle(hand, corner, turns) + Vector2(sin(at * 60.0) * 3.0 if bad > 0.0 and not main.fx_off else 0.0, -7.0 - hop * 5.0)
		pic(g, c, hand, m + Vector2(6, 15), turns, CELL, Color(0, 0, 0, 0.35))
		pic(g, c, hand, m, turns, CELL * (1.0 + hop * 0.05))
	elif shut < 0.0:
		c.draw_rect(Rect2(AT + Vector2(corner) * CELL, Vector2(CELL, CELL)), Color("ffd27a"), false, 2.0)
	if shut >= 0.0:
		var k := minf(1.0, shut / 0.5)
		var door := Rect2(box.position - Vector2(6, 6), Vector2((box.size.x + 12) * k * k, box.size.y + 12))
		main._box(c, door, Color("6d7a9e"), 6)
		if k >= 1.0:
			main._box(c, door.grow(-9), Color("7f8cb0"), 5)
			for v in 5:
				c.draw_line(Vector2(box.get_center().x - 46, box.position.y + 26 + v * 8), Vector2(box.get_center().x + 46, box.position.y + 26 + v * 8), Color(0.1, 0.13, 0.24, 0.6), 2.5, true)
			c.draw_circle(Vector2(box.end.x - 24, box.get_center().y), 9.0, Color("d8b877"), true, -1.0, true)
			c.draw_circle(Vector2(box.end.x - 25, box.get_center().y - 1.5), 5.0, Color("f4dcae"), true, -1.0, true)
			# there is always one bit of scarf
			if not worn and where.has(3):
				for f in 4:
					c.draw_rect(Rect2(box.end.x + 6 + f * 5, box.end.y - 44, 5, 15), [Color("c9423f"), Color("f0c65a"), Color("2f7f8a"), Color("efe4cc")][f])
	# what's still on the bunk
	main._panel(c, Rect2(356, 76, 252, 262))
	main._ctxt(c, 98, "Still on the bunk", 14, Color("a8e4f2"), 356, 252)
	var rest := left()
	for k in rest.size():
		var p := Vector2(396 + (k % 3) * 84, 142 + (k / 3) * 74)
		pic(g, c, rest[k], p, 0, 21.0)
	if rest.is_empty():
		main._ctxt(c, 200, "Nothing. Goodness.", 13, Color("97a5bc"), 356, 252)
	if hand >= 0:
		main._ctxt(c, 326, THINGS[hand][1], 14, Color("ffd27a"), 356, 252)
	g._hud(c, "The locker", "%d of %d" % [where.size(), wanted()])
	if shut < 0.0:
		var b := [["A", "Put it there" if hand >= 0 else "Pick it up"], ["X", "Turn"]]
		if where.size() >= 6:
			b.append(["Y", "Shut it anyway"])
		main._btns(c, 386, b, "%s / %s: something else" % [main._gl("L1"), main._gl("R1")] if left().size() > 0 else "")
	g._d_bits(c)
	g._d_said(c, true)
