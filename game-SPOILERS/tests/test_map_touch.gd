extends SceneTree

const Game = preload("res://main.gd")

class TestGame extends "res://main.gd":
	var selected_route: Array = []
	func _map_texture() -> Texture2D:
		return ImageTexture.create_from_image(Image.create(8, 8, false, Image.FORMAT_RGBA8))
	func warp(id: String, tx: float, ty: float, face: String) -> void:
		selected_route = [id, tx, ty, face]

class TestCanvas extends Node2D:
	var game: Node2D
	func _draw() -> void:
		game.hits.clear()
		game._d_map(self)

var failures := 0
var count := 0
func _expected(ok: bool, message: String) -> void:
	count += 1
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	_run.call_deferred()

func _tap(g: Node2D, at: Vector2) -> void:
	var mb := InputEventMouseButton.new()
	mb.pressed = true
	mb.button_index = MOUSE_BUTTON_LEFT
	mb.position = at
	g._input(mb)

func _run() -> void:
	for action in ["up", "down", "ok", "tabl", "tabr", "pause", "esc", "back", "right", "left", "log", "hint"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	var g := TestGame.new()
	g.st = Game.St.MAP
	g.font = ThemeDB.fallback_font
	g.fx_off = true
	g.M = {"name": "Test area", "w": 8, "h": 8}
	for i in 16:
		g.travel.append(["fixture-%d" % i, float(i), 5.0, "d", "Test place %d" % i])
	var c := TestCanvas.new()
	c.game = g
	root.add_child(c)
	await process_frame
	await process_frame
	var rows := []
	var close := Rect2()
	for h in g.hits:
		if h[1] == "travel":
			rows.append(h)
		elif h[1] == "map-close":
			close = h[0]
	_expected(rows.size() >= 3 and rows.size() < g.travel.size(), "Only visible destinations are actionable")
	if rows.size() >= 3:
		var row: Rect2 = rows[2][0]
		_tap(g, row.get_center())
		g._u_map()
		_expected(g.selected_route == g.travel[2].slice(0, 4), "Tap uses the same route as Confirm")
		_expected(g.st == Game.St.PLAY, "Travel closes the map")
	else:
		_expected(false, "No travel button to test")
	g.st = Game.St.MAP
	g.travel.clear()
	g.travel_i = 0
	g.selected_route.clear()
	c.queue_redraw()
	await process_frame
	await process_frame
	close = Rect2()
	for h in g.hits:
		if h[1] == "travel":
			_expected(false, "Empty map has a travel click target")
		if h[1] == "map-close":
			close = h[0]
	_expected(close.has_area(), "Close is tappable with no destinations")
	if close.has_area():
		_tap(g, close.get_center())
		g._u_map()
		_expected(g.st == Game.St.PLAY and g.selected_route.is_empty(), "Close does not travel")
	g.free()
	c.queue_free()
	print("Map touch: %d checks; failures=%d" % [count, failures])
	quit(0 if failures == 0 else 1)
