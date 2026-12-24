extends SceneTree

# Somebody who isn't being careful. Loads saves from a folder and leans on everything at once:
# every button in any order, the mouse all over the screen, controllers unplugged, the window
# losing its place, and the game shut down in the middle of whatever it was doing. Whatever
# happens, it mustn't make an error, get stuck, or lose the save. It isn't one of the suites.
#   ENVOY_MASH_SAVES=/folder ENVOY_MASH_SEED=1 ENVOY_MASH_TIMES=10 ENVOY_MASH_SECONDS=60
#   godot --headless --fixed-fps 60 --path . --script tests/mash.gd
# (without ENVOY_TEST; look for FAIL and SCRIPT ERROR in what it prints)

const PADS := [JOY_BUTTON_A, JOY_BUTTON_A, JOY_BUTTON_A, JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_START, JOY_BUTTON_LEFT_SHOULDER,
	JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN]
const KEYS := [KEY_ENTER, KEY_ENTER, KEY_ESCAPE, KEY_C, KEY_H, KEY_M, KEY_L, KEY_Q, KEY_E, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_SHIFT, KEY_P, KEY_X, KEY_B, KEY_BACKSPACE]
var g
var rng := RandomNumberGenerator.new()
var fails := 0
var seen := { }
var down := []

func _initialize() -> void:
	_run.call_deferred()

func env(k: String, other: String) -> String:
	return OS.get_environment(k) if OS.has_environment(k) else other

func no(what: String) -> void:
	fails += 1
	print("FAIL ", what)

func send(e: InputEvent) -> void:
	Input.parse_input_event(e)

func pad(b: int, on: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = b as JoyButton
	e.pressed = on
	send(e)

func key(k: int, on: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k as Key
	e.physical_keycode = k as Key
	e.unicode = k if k >= 65 and k <= 90 else 0
	e.pressed = on
	send(e)

func stick(v: Vector2) -> void:
	for i in 2:
		var e := InputEventJoypadMotion.new()
		e.axis = (JOY_AXIS_LEFT_X if i == 0 else JOY_AXIS_LEFT_Y)
		e.axis_value = v[i]
		send(e)

func mouse(p: Vector2, b: int, on: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = p
	e.global_position = p
	e.button_index = b as MouseButton
	e.pressed = on
	send(e)

func frames(n: int) -> void:
	for i in n:
		await process_frame

func start() -> void:
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await frames(3)
	g.st = g.St.TITLE
	g.fx_phase = 0
	g._latest_slot()
	if not g.has_save:
		no("there's no save to go on with")
		return
	g._continue_game()
	await frames(40)

func stop() -> void:
	for b in PADS:
		pad(b, false)
	for k in KEYS:
		key(k, false)
	stick(Vector2.ZERO)
	g.queue_free()
	await frames(4)

func lean() -> void:
	var r := rng.randf()
	if r < 0.45:
		var b: int = PADS[rng.randi() % PADS.size()]
		pad(b, true)
		await frames(rng.randi_range(1, 5))
		pad(b, false)
	elif r < 0.62:
		stick(Vector2.from_angle(rng.randf() * TAU))
		await frames(rng.randi_range(5, 50))
		if rng.randf() < 0.7:
			stick(Vector2.ZERO)
	elif r < 0.78:
		var k: int = KEYS[rng.randi() % KEYS.size()]
		key(k, true)
		await frames(rng.randi_range(1, 4))
		key(k, false)
	elif r < 0.95:
		var p := Vector2(rng.randf() * 640.0, rng.randf() * 400.0)
		if not g.hits.is_empty() and rng.randf() < 0.6:
			p = g.hits[rng.randi() % g.hits.size()][0].get_center()
		var m := InputEventMouseMotion.new()
		m.position = p
		m.relative = Vector2(5, 0)
		send(m)
		var b: int = [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_LEFT, MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_WHEEL_DOWN][rng.randi() % 5]
		mouse(p, b, true)
		await frames(rng.randi_range(1, 30))
		mouse(p, b, false)
	elif r < 0.97:
		g._on_joy(0, false)
		await frames(3)
		g._on_joy(0, true)
	elif r < 0.99:
		g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	else:
		# several at once
		for b in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_START]:
			pad(b, true)
		await frames(1)
		for b in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_START]:
			pad(b, false)
	await frames(rng.randi_range(0, 3))

func _run() -> void:
	rng.seed = int(env("ENVOY_MASH_SEED", "1"))
	seed(rng.seed)
	var dir := env("ENVOY_MASH_SAVES", "")
	var files := Array(DirAccess.get_files_at(dir))
	files.sort()
	for n in int(env("ENVOY_MASH_TIMES", "10")):
		var name: String = files[rng.randi() % files.size()]
		print("--- ", name)
		for f in DirAccess.get_files_at("user://"):
			DirAccess.remove_absolute("user://" + f)
		var w := FileAccess.open("user://envoy_save.json", FileAccess.WRITE)
		w.store_string(FileAccess.get_file_as_string(dir + "/" + name))
		w.close()
		await start()
		var t := 0
		var same := 0
		var was := ""
		while t < int(env("ENVOY_MASH_SECONDS", "60")) * 60:
			var at := Engine.get_process_frames()
			# the only things it isn't allowed to do: leave, and throw a save away
			if g.st == g.St.TITLE and not g.confirm.is_empty() or g.st == g.St.SAVES:
				await frames(12)
				pad(JOY_BUTTON_B, true)
				await frames(2)
				pad(JOY_BUTTON_B, false)
				await frames(2)
			elif g.st == g.St.TITLE:
				g.menu_i = 0
				await lean()
			else:
				await lean()
			var where: String = g.St.keys()[g.st]
			seen[where] = int(seen.get(where, 0)) + 1
			t += Engine.get_process_frames() - at
			var now := "%s %s %s %s %d %s %d %s" % [where, g.map_id, g.dnode_id, g.ppos, g.menu_i, g.dpage, g.create_row, g.look]
			same = same + 1 if now == was else 0
			was = now
			if same > 120:
				no("nothing has happened for a long time: " + now)
				same = 0
			if g.st == g.St.PLAY and g._blocked(g.ppos) and g.fx_phase == 0:
				await frames(3)
				if g.st == g.St.PLAY and g._blocked(g.ppos):
					no("inside a wall on %s at %s" % [g.map_id, g.ppos / 16.0])
			# places that luck alone would hardly ever get to
			if g.st == g.St.PLAY and g.fx_phase == 0 and rng.randf() < 0.03:
				match rng.randi() % 5:
					0:
						g._open_gallery()
					1:
						g.binds.open()
						g.st = g.St.BINDS
					_:
						var kinds: Array = g.mini.INTRO.keys().filter(func(k): return g.mini.has_method("_u_" + k) or g.mini.PARTS.has(k))
						g._do("mini:%s>" % kinds[rng.randi() % kinds.size()])
			if rng.randf() < 0.006:
				var held: String = g.map_id
				await stop()
				await start()
				if g.map_id == "":
					no("came back to nowhere (from %s)" % held)
		await stop()
	print("been in: ", seen)
	print("DONE fails=%d" % fails)
	quit()
