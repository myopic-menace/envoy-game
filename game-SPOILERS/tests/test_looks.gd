extends "res://main.gd"

# Everything you can look at, and everybody you can talk to: can it be walked to, on its own
# map, and is it the thing you get when you press the button there?
var fails := 0
const STEP := 6.0

func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", what)

# Every place the player can stand, from where the map is entered.
func _flood(from: Vector2) -> Dictionary:
	var seen := {}
	var start := Vector2i((from / STEP).round())
	var todo: Array[Vector2i] = [start]
	seen[start] = true
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = c + d
			if not seen.has(n) and not _blocked(Vector2(n) * STEP):
				seen[n] = true
				todo.append(n)
	return seen

func _ready() -> void:
	super._ready()
	# Where each map is come into from its neighbours.
	var ways := {}
	for m in maps:
		for e in maps[m]["ents"]:
			if e.has("to") and e.has("tx"):
				ways.get_or_add(str(e["to"]), []).append(Vector2(e["tx"], e["ty"]))
	var n := 0
	for m in maps:
		if not ways.has(m):
			continue
		var w: Vector2 = ways[m][0]
		_set_map(m, w.x, w.y, "u")
		_unstick()
		var stand := _flood(ppos)
		for a in actors:
			var e: Dictionary = a["e"]
			if e.get("node", "") == "" or e["kind"] == "door" or e.get("auto", false) or not _vis(e):
				continue
			n += 1
			var z := _zone(a).grow(20)
			var hit := false
			for y in range(int(z.position.y / STEP), int(z.end.y / STEP) + 2):
				for x in range(int(z.position.x / STEP), int(z.end.x / STEP) + 2):
					if not hit and stand.has(Vector2i(x, y)):
						ppos = Vector2(x, y) * STEP
						hit = _nearest() == a
			ok(hit, "%s: %s can be reached" % [m, e["id"]])
	print("spots ", n)
	ok(n > 300, "enough of them looked at")
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
