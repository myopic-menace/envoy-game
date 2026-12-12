extends SceneTree

const Game = preload("res://main.gd")

class TestGame extends "res://main.gd":
	var moved := false
	func _map_texture() -> Texture2D:
		return ImageTexture.create_from_image(Image.create(8, 8, false, Image.FORMAT_RGBA8))
	func warp(_id: String, _tx: float, _ty: float, _face: String) -> void:
		moved = true

class TestCanvas extends Node2D:
	var game: Node2D
	func _draw() -> void:
		game.hits.clear()
		game._d_map(self)

var failures := 0
var checked := 0
func _check(ok: bool, message: String) -> void:
	checked += 1
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	_run.call_deferred()

func _door(to: String, x: int, gate := "") -> Dictionary:
	return {"kind": "door", "x": x, "y": 2, "to": to, "tx": 1, "ty": 1, "if": gate}

func _tap(g: Node2D, kind: String, index: int = 0) -> bool:
	for hit in g.hits:
		if hit[1] != kind or hit[2] != index:
			continue
		var r: Rect2 = hit[0]
		var mb := InputEventMouseButton.new()
		mb.pressed = true
		mb.button_index = MOUSE_BUTTON_LEFT
		mb.position = r.get_center()
		g._input(mb)
		return true
	return false

func _run() -> void:
	for action in ["up", "down", "ok", "tabl", "tabr", "pause", "esc", "back", "right", "left", "log", "hint", "map"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	var g := TestGame.new()
	g.font = ThemeDB.fallback_font
	g.fx_off = true
	g.map_id = "here"
	var doors := [_door("known", 1), _door("unvisited", 3), _door("hidden", 6, "fixture_permission")]
	g.maps = {
		"here": {"name": "Starting area", "w": 8, "h": 8, "ents": doors},
		"known": {"name": "Remembered place", "ents": []},
		"unvisited": {"name": "Not visible to the player", "ents": []},
		"hidden": {"name": "Hidden destination", "ents": []},
	}
	g.M = g.maps["here"]
	g.S = {"vis": {"here": 1, "known": 1}}
	for e in doors:
		g.actors.append({"e": e})
	g._open_map()
	_check(g.travel.size() == 1 and g.travel[0][0] == "known", "Fast travel still requires discovery")
	_check(g.map_exits.size() == 2, "Hidden door does not get a marker")
	_check(g.map_exits.size() > 1 and g.map_exits[0]["label"] == "Remembered place" and g.map_exits[1]["label"] == "Unexplored exit", "Display name only after visit")
	_check(not JSON.stringify(g.map_exits).contains("Not visible to the player"), "Unexplored name never enters the view model")
	_check(not g.map_exits_tab, "Opening the map preserves fast-travel default")
	var can := TestCanvas.new()
	can.game = g
	root.add_child(can)
	await process_frame
	await process_frame
	_check(_tap(g, "map-tab", 1) and g.map_exits_tab, "Exits tab opens from touch")
	can.queue_redraw()
	await process_frame
	await process_frame
	_check(_tap(g, "map-exit", 1) and g.map_exit_i == 1 and g.virt.is_empty(), "Tap exit focuses only")
	g.virt.append("down")
	g._u_map()
	_check(g.map_exit_i == 0, "Controller focus wraps")
	g.virt.append("ok")
	g._u_map()
	g.virt.clear()
	_check(g.st == Game.St.MAP and not g.moved, "Confirm cannot fast-travel on Exits")
	_check(_tap(g, "map-exits-close"), "Close is tappable from Exits")
	g._u_map()
	_check(g.st == Game.St.PLAY and not g.moved, "Close never travels")
	g.S["fixture_permission"] = true
	g._open_map()
	_check(g.map_exits.size() == 3 and g.map_exits[2]["label"] == "Unexplored exit", "Unlocking reveals an anonymous exit")
	g.S["vis"]["unvisited"] = 1
	g._open_map()
	_check(g.map_exits[1]["label"] == "Not visible to the player", "Visiting adds the destination name")
	_check(g.S["vis"].size() == 3, "Opening and focusing exits do not mark places visited")
	can.queue_free()
	g.free()
	print("Map wayfinding: %d checks; failures=%d" % [checked, failures])
	quit(0 if failures == 0 else 1)
