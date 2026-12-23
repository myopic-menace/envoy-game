extends "res://main.gd"

# Every way out, walked into: hold the stick towards it from a little way off, walking and
# running, at 60 frames a second and at 40, starting from any fraction of a pixel. It has to
# open every time, not only when the last step happens to land close enough to the wall.
const PUSH := { "u": ["up", Vector2.UP], "d": ["down", Vector2.DOWN], "l": ["left", Vector2.LEFT], "r": ["right", Vector2.RIGHT] }
var fails := 0

func _ready() -> void:
	super._ready()
	set_process(false)
	_t.call_deferred()

func opens(i: int, from: Vector2, d: float) -> bool:
	st = St.PLAY
	ppos = from
	door_cd = 0.0
	for k in 60:
		_u_play(d)
		if st != St.PLAY:
			return st == St.WARP and warp_to[0] == actors[i]["e"]["to"] or st == St.DIALOG
	return false

func _t() -> void:
	await get_tree().process_frame
	_new_state()
	var doors := 0
	var tries := 0
	for m in maps:
		_set_map(m, 0.0, 0.0, "u")
		for i in actors.size():
			var e: Dictionary = actors[i]["e"]
			if e["kind"] != "door" or (not _vis(e) and str(e.get("node", "")) == ""):
				continue
			doors += 1
			var z := _zone(actors[i])
			var p: Array = PUSH[str(e.get("dir", "u"))]
			var missed := []
			# the nearest free spot a step or two back from the middle of it
			var back := Vector2.INF
			for n in range(0, 90):
				var at: Vector2 = z.get_center() + Vector2(0, 3) - p[1] * float(n)
				if not _blocked(at):
					back = at
					break
			if back == Vector2.INF:
				fails += 1
				print("FAIL %s: nowhere to stand in front of %s" % [m, e["id"]])
				continue
			for far in [9.0, 17.3, 24.6]:
				var from: Vector2 = back - p[1] * far
				if _blocked(from):
					continue
				for run in [0, 1]:
					cfg["run"] = run
					for d in [1.0 / 60.0, 1.0 / 40.0]:
						tries += 1
						Input.action_press(p[0])
						if not opens(i, from, d):
							missed.append([far, run, snappedf(1.0 / d, 1.0)])
						Input.action_release(p[0])
						if map_id != m:
							_set_map(m, 0.0, 0.0, "u")
			# and from a little to one side, where the frame is in the way of a shoulder
			var side: Vector2 = Vector2.RIGHT if p[1].x == 0.0 else Vector2.DOWN
			var half: float = (z.size.x * 0.5 + 5.0) if p[1].x == 0.0 else (z.size.y * 0.5 + 2.0)
			for sg in [-1.0, 1.0]:
				var at: Vector2 = back + side * half * sg
				for n in 12:
					if not _blocked(at):
						break
					at -= p[1] * 2.0
				if _blocked(at):
					continue
				tries += 1
				cfg["run"] = 0
				Input.action_press(p[0])
				if not opens(i, at, 1.0 / 60.0):
					missed.append(["beside", sg, at / TS])
				Input.action_release(p[0])
				if map_id != m:
					_set_map(m, 0.0, 0.0, "u")
			if not missed.is_empty():
				fails += 1
				print("FAIL %s: %s does not open from %s" % [m, e["id"], str(missed)])
	print("doors ", doors, ", tries ", tries)
	if doors < 200 or tries < 1500:
		fails += 1
		print("FAIL enough of them tried")
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
