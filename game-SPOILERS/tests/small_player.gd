extends RefCounted

# Plays the small games that take steering or timing, by looking at them the way a person
# does. The controller player (hands.gd) uses it, and so does small_games.gd, which plays
# each of them many times over, with slow hands, to see how hard they are.

var lag := 0.0 # how long the hands take, in seconds
var shake := 0.0 # how far out a well-meant press can be
var err := 0.0
var turn := 0.0

# Answers [stick, holding A, holding brake, a button to tap or ""].
func want(m) -> Array:
	match m.kind:
		"pilot", "land", "shoals":
			return fly(m)
		"skiff":
			return race(m.race)
		"walk", "dive":
			return float_about(m)
		"cook":
			return cook(m.cook)
	return [Vector2.ZERO, false, false, ""]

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
			goal = m.W_PANELS[i]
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
