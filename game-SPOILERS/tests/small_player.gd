extends RefCounted

# Plays the small games that take steering or timing, by looking at them the way a person
# does. The controller player (hands.gd) uses it, and so does small_games.gd, which plays
# each of them many times over, with slow hands, to see how hard they are.

var lag := 0.0 # how long the hands take, in seconds
var shake := 0.0 # how far out a well-meant press can be
var err := 0.0
var turn := 0.0
var ready := 0

# Answers [stick, holding A, holding brake, a button to tap or ""].
func want(m) -> Array:
	match m.kind:
		"pilot", "land", "shoals":
			return fly(m)
		"skiff":
			return race(m.race)
		"walk", "dive":
			return float_about(m)
		"translate", "song1", "song2", "lumen", "vault":
			return [Vector2.ZERO, false, false, read(m)]
		"debate", "gdebate", "fdebate":
			return [Vector2.ZERO, false, false, "ok"]
		"cook":
			return cook(m.cook)
		"pack":
			return pack(m.part)
		"catch":
			return basket(m.part)
		"hats":
			return hats(m.part)
		"floor":
			return hop(m.part)
		"cues":
			return noise(m.part)
		"board":
			return slide(m.part, m._relaxed())
		"drift":
			return drift(m.part)
		"slip":
			return gently(m.part)
	return [Vector2.ZERO, false, false, ""]

# Reading, whatever this one wants done with it. "slip" picks something else instead.
func read(m, slip := false) -> String:
	if m.q_state == "right":
		return "ok"
	var pz: Dictionary = m.tp[m.q_i]
	if slip:
		return "down" if m.q_how == "order" and m.q_put.has(m.q_order[m.q_sel]) else "ok"
	if m.q_how == "say":
		var next: int = int(pz["q"][m.q_put.size()])
		return "ok" if m._q_mark() == next else "right"
	var to: int = m.q_put.size() if m.q_how == "order" else int(pz["a"])
	for i in m.q_put.size() if m.q_how == "order" else 0:
		if m.q_put[i] != i: # put down in the wrong place
			return "back"
	return "ok" if m.q_order[m.q_sel] == to else "down"

func _circle(rate: float) -> Vector2:
	turn += TAU * rate / 60.0
	return Vector2.from_angle(turn)

# Towards the ring, round the rocks, slowing down in time.
func fly(m) -> Array:
	var to: Vector2 = m.target - m.pos
	var w: Vector2 = to.normalized() * minf(85.0, to.length() * 0.8)
	for r in m.rocks:
		var ahead: Vector2 = r[0] + r[2] * 0.6 - m.pos
		var room: float = ahead.length() - r[1] - 11.0
		if room < 46.0 and ahead.dot(to) > -10.0:
			var side: Vector2 = ahead.normalized().orthogonal()
			if side.dot(to) < 0.0:
				side = -side
			w = (w.normalized() * 0.5 + side * 1.0 - ahead.normalized() * (46.0 - room) / 30.0).normalized() * 60.0
	if to.length() < 14.0:
		return [Vector2.ZERO, true, false, ""]
	var push: Vector2 = w - m.vel
	if m.cat_way != Vector2.ZERO and m.cat_t < m.CAT_SIT:
		push -= m.cat_way * 14.0
	return [push.normalized() if push.length() > 6.0 else Vector2.ZERO, false, false, ""]

func race(r) -> Array:
	if r.ready > 0.0 or r.over > 0.0:
		return [Vector2.ZERO, false, false, ""]
	var see: float = r.down + 60.0 + r.speed * 0.35
	var goal: float = r.mid(see)
	var gate := 9999.0
	for q in r.GATES:
		if q > r.down:
			gate = q - r.down
			break
	if gate > 260.0:
		for w in r.winds:
			if w[0].y - 90.0 < r.down and w[0].y + w[1] - 30.0 > r.down:
				goal = w[0].x
	for k in r.rocks:
		var dy: float = k[0].y - r.down
		if dy > -14.0 and dy < 120.0 and absf(k[0].x - goal) < k[1] + 24.0:
			var l: float = k[0].x - k[1] - 28.0
			var h: float = k[0].x + k[1] + 28.0
			goal = l if absf(l - r.x) < absf(h - r.x) else h
			if absf(goal - r.mid(k[0].y)) > r.half(k[0].y) - 14.0:
				goal = l + h - goal
	var last: bool = r.down > r.GATES[1]
	var up := -1.0
	var brake := false
	if gate < 130.0 and not last:
		up = 0.0
		brake = r.speed > r.HOT - 12.0
	return [Vector2(clampf((goal - r.x) * 0.045 - r.vx * 0.022, -1.0, 1.0), up), brake, false, ""]

func float_about(m) -> Array:
	if m.rep_i >= 0:
		return mend(m.fix)
	var goal: Vector2 = m.W_LOCK
	var which := -1
	for i in 3:
		if not m.fixed[i]:
			goal = m.panels[i]
			which = i
			break
	var to: Vector2 = goal - m.pos
	if which >= 0 and to.length() < 18.0 and m.vel.length() < 34.0:
		return [Vector2.ZERO, false, false, "ok"]
	var w: Vector2 = to.normalized() * clampf(to.length() * 0.6, 16.0, 46.0)
	var push: Vector2 = w - m.vel
	return [push.normalized() if push.length() > 9.0 else Vector2.ZERO, false, false, ""]

func mend(x) -> Array:
	match x.job:
		"bolts", "weed":
			return [Vector2.ZERO, false, false, x.lit if x.at > 0.3 + lag else ""]
		"weld":
			for i in x.crack.size():
				if not x.burnt[i]:
					var to: Vector2 = x.crack[i] - x.torch
					return [to.limit_length(1.0) if to.length() < 6.0 else to.normalized(), false, false, ""]
		"fit":
			var w: Vector2 = -x.piece * 0.6
			var push: Vector2 = w - x.piecev
			return [(push / 20.0).limit_length(1.0) if push.length() > 3.0 else Vector2.ZERO, false, false, ""]
		"wind":
			return [_circle(0.9), false, false, ""]
		"hold":
			return [Vector2.ZERO, x.level + x.drift * (0.35 + lag) < x.green().x, false, ""]
	return [Vector2.ZERO, false, false, ""]

func cook(k) -> Array:
	var still := [Vector2.ZERO, false, false, ""]
	if k.wait > 0.0 or k.at < 0.4:
		err = randf_range(-shake, shake)
		return still
	match k.step:
		0:
			for i in k.marks.size():
				if k.marks[i] == 0:
					if k.ring_in(i) <= lag + 0.02 + err:
						err = randf_range(-shake, shake)
						return [Vector2.ZERO, false, false, "ok"]
					break
		1:
			return [Vector2.ZERO, k.amount < 0.66 + err * 0.4 - lag * 0.3, false, ""]
		2:
			return [_circle(0.85), false, false, ""]
		3:
			var best := 999.0
			var to := Vector2.ZERO
			for f in k.foam:
				var off: Vector2 = k.blob(f, k.at) - k.skimmer
				if f[2] and off.length() < best:
					best = off.length()
					to = off
			var go: Vector2 = to.normalized()
			for q in k.dumplings:
				var off: Vector2 = k.blob(q, k.at) - k.skimmer
				if off.length() < 28.0 and off.dot(go) > 0.0:
					var side: Vector2 = off.normalized().orthogonal()
					go = (go * 0.4 + side * (1.0 if side.dot(go) > 0.0 else -1.0) - off.normalized() * 0.4).normalized()
			return [go, false, false, ""]
		4:
			return [Vector2.ZERO, false, false, "ok" if k.heat > 0.52 else ""]
		5:
			var air := 0.0
			for f in k.falling:
				air += f[1]
			return [Vector2.ZERO, k.amount + air < 0.72 - lag * 0.3 + err * 0.3, false, ""]
	return still

# One way of getting everything into the locker: thing -> [corner, turns].
const PACK := { 0: [Vector2i(0, 0), 0], 5: [Vector2i(4, 0), 0], 1: [Vector2i(0, 1), 0], 4: [Vector2i(2, 1), 0], 3: [Vector2i(2, 2), 0], 2: [Vector2i(0, 3), 0], 6: [Vector2i(4, 2), 0], 7: [Vector2i(4, 3), 0], 8: [Vector2i(5, 4), 0] }

func pack(p) -> Array:
	if p.hand < 0:
		return [Vector2.ZERO, false, false, ""]
	var to: Array = PACK[p.hand]
	if not p.way.is_empty():
		to = [Vector2i(p.way[p.hand][0], p.way[p.hand][1]), p.way[p.hand][2]]
	if p.turns != to[1]:
		return [Vector2.ZERO, false, false, "journal"]
	var off: Vector2i = to[0] - p.corner
	if off.x != 0:
		return [Vector2.ZERO, false, false, "right" if off.x > 0 else "left"]
	if off.y != 0:
		return [Vector2.ZERO, false, false, "down" if off.y > 0 else "up"]
	return [Vector2.ZERO, false, false, "ok"]

func basket(p) -> Array:
	var first = null
	var claws = null
	for q in p.air:
		var due: float = (1.0 - q[3]) * q[4]
		if q[0] == "crab":
			if due < 0.7:
				claws = q[2].x
		elif first == null or due < first[1]:
			first = [q[2].x, due]
	var to: float = first[0] if first != null else p.x
	if claws != null and absf(claws - to) < 50.0:
		to = claws + (60.0 if to >= claws else -60.0)
	var off: float = to - p.x - p.vx * (lag + 0.08)
	return [Vector2(clampf(off / 30.0, -1.0, 1.0), 0.0) if absf(off) > 8.0 else Vector2.ZERO, false, false, ""]

var blink := 0.0 # how often the eyes lose what they're following

# Follows the hat, and loses it now and then.
var eye := -1
var swaps := -1
func hats(p) -> Array:
	if p.state == "show":
		eye = p.dab
	elif p.state == "mix" and p.left != swaps:
		swaps = p.left
		if randf() < blink * p.round:
			eye = p.spots[p.swap[randi() % 2]]
	elif p.state == "pick" and p.at > 0.25 + lag:
		var at: int = p.spots.find(eye)
		return [Vector2.ZERO, false, false, "ok" if p.sel == at else ("right" if at > p.sel else "left")]
	return [Vector2.ZERO, false, false, ""]

# Reads the word before the ring, finds that noise on the table, and makes it.
func noise(p) -> Array:
	var i: int = p.open()
	if i >= 0 and p.state == "read" and p.at >= p.toks[i][2] - 0.1 + err:
		for k in p.table:
			if p.table[k] == p.toks[i][3]:
				err = randf_range(-shake, shake)
				return [Vector2.ZERO, false, false, k]
	return [Vector2.ZERO, false, false, ""]

const WAYS := { "left": Vector2i(-1, 0), "right": Vector2i(1, 0), "up": Vector2i(0, -1), "down": Vector2i(0, 1) }
func hop(p) -> Array:
	var still := [Vector2.ZERO, false, false, ""]
	if p.hop < 1.0 or p.over > 0.0:
		return still
	var best := ""
	var how := 99.0
	var bad: Array = p.warm if p.beat > 0.12 else []
	if not p.warm.has(p.me) or p.beat < 0.12:
		how = absf(p.chalk.x - p.me.x) + absf(p.chalk.y - p.me.y)
	for w in WAYS:
		var q: Vector2i = p.me + WAYS[w]
		if q.x < 0 or q.y < 0 or q.x >= p.W or q.y >= p.H or bad.has(q) or p.hot.has(q):
			continue
		var far := absf(p.chalk.x - q.x) + absf(p.chalk.y - q.y)
		if far < how:
			how = far
			best = w
	return [Vector2.ZERO, false, false, best]

# Shuffleboard: what's still wanted, shared out over the discs that are left, down a clear line.
func slide(b, relaxed: bool) -> Array:
	if b.sliding or b.over > 0.0:
		ready = 0
		return [Vector2.ZERO, false, false, ""]
	var need: int = b.EVEN - b.total()
	var each := clampi(int(round(float(need) / b.left / 2.0)) * 2, 0, 10)
	if b.left == 1:
		each = clampi(need, 0, 10)
	var to := 285.0 # short of the numbers, and well clear of a push too small to count
	for z in b.ZONES:
		if z[2] == each:
			to = (z[0] + z[1]) / 2.0
	if b.filling:
		var aim: float = (to - b.START - b.NEAR) / (b.FAR - b.NEAR)
		return [Vector2.ZERO, b.power + lag * (0.42 if relaxed else 0.62) < aim and b.up, false, ""]
	var best: float = b.hand
	var room := -1.0
	for i in 15:
		var y: float = b.LANE.position.y + 16.0 + i * 10.0
		var gap := 60.0
		for q in b.discs:
			if q[0].x < to + 28.0:
				gap = minf(gap, absf(q[0].y - y))
		gap = minf(gap, 34.0) - absf(y - b.hand) * 0.01
		if gap > room:
			room = gap
			best = y
	if absf(best - b.hand) > 5.0:
		ready = 0
		return [Vector2(0, signf(best - b.hand) * 0.8), false, false, ""]
	ready += 1
	return [Vector2.ZERO, ready > 24, false, ""]

# Behind your own hat, a little to the side that sends it into the quick water.
func drift(p) -> Array:
	if p.ready > 0.0 or p.over > 0.0:
		return [Vector2.ZERO, false, false, ""]
	var h: Vector2 = p.hats[0][0]
	var ahead: float = h.y + 60.0
	var side: float = clampf(h.x - p.quick(ahead), -34.0, 34.0)
	for r in p.rocks:
		var gap: Vector2 = r[0] - h
		if gap.y > -10.0 and gap.y < 90.0 and absf(gap.x) < r[1] + 26.0:
			side = 40.0 * (1.0 if gap.x > 0.0 else -1.0)
	var to := h + Vector2(side, -34.0) - Vector2(0, p.cam)
	var way: Vector2 = to - p.hand
	var near := way.length() < 16.0 + shake * 60.0
	return [way / 40.0 if way.length() < 40.0 else way.normalized(), false, false, "ok" if near and p.wet <= 0.0 else ""]

# Wide open until the water's nearly at the beads, then only as much as they'll put up with.
func gently(p) -> Array:
	match p.state:
		"pin":
			return [Vector2.ZERO, false, false, "ok" if p.at > 1.0 else ""]
		"ready":
			return [Vector2.ZERO, true, false, ""]
		"pour":
			var most := 0.42 - err * 0.3
			if p.soon() < 1.3 - lag:
				return [Vector2.ZERO, false, false, ""]
			for b in p.beads:
				if b[2] > 0.25:
					return [Vector2.ZERO, false, false, ""]
			return [Vector2.ZERO, p.open * 0.95 + p.surge < most, false, ""]
	return [Vector2.ZERO, false, false, ""]
