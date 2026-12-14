extends SceneTree

const Game = preload("res://main.gd")

class CueCanvas extends Node2D:
	var game: Node2D
	func _draw() -> void:
		draw_rect(Rect2(0, 0, 192, 144), Color("#f1ebe0"))
		draw_rect(Rect2(96, 0, 96, 144), Color("#253047"))
		game._draw_world_fx(self, Vector2.ZERO)

var failures := 0
var checked := 0

func _check(ok: bool, msg: String) -> void:
	checked += 1
	if not ok:
		failures += 1
		push_error(msg)

func _initialize() -> void:
	_run.call_deferred()

func _actor(x: int, dir: String, gate := "", kind := "door") -> Dictionary:
	return {"e": {"kind": kind, "x": x, "y": 2, "dir": dir, "if": gate}}

func _rgb_near(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) < 0.04 and absf(a.g - b.g) < 0.04 and absf(a.b - b.b) < 0.04

func _run() -> void:
	var g := Game.new()
	g.M = {}
	g.S = {}
	g.st = Game.St.PLAY
	g.fx_off = false
	g.cfg["flash"] = 0
	var west := _actor(1, "l")
	var east := _actor(5, "r")
	var hidden := _actor(3, "d", "fixture_unlock")
	var prop := _actor(2, "u", "", "zone")
	for actor in [west, east, hidden, prop]:
		g.actors.append(actor)

	g.time = 0.0
	var resting: PackedVector2Array = g._door_cue_points(east)
	_check(resting[0].is_equal_approx(Vector2(139, 60)), "Arrow points toward the exit and belongs to the real trigger zone")
	g.time = PI / 6.0
	_check(g._door_cue_points(east) == resting, "Effects off keeps the cue stationary")
	g.cfg["flash"] = 1
	_check(g._door_cue_points(east)[0].is_equal_approx(resting[0] + Vector2(3, 0)), "Effects on preserves a small directional movement")
	g.fx_off = true
	_check(g._door_cue_points(east) == resting, "Static render mode is also stationary")
	_check(g._door_cue_points(hidden).is_empty(), "A locked exit has no cue")
	_check(g._door_cue_points(prop).is_empty(), "A decorative interactable is not marked as an exit")
	g.S["fixture_unlock"] = true
	_check(not g._door_cue_points(hidden).is_empty(), "Unlocking reveals its cue without changing controls")
	g.S.erase("fixture_unlock")

	if DisplayServer.get_name() != "headless":
		var view := SubViewport.new()
		view.size = Vector2i(192, 144)
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		var canvas := CueCanvas.new()
		canvas.game = g
		view.add_child(canvas)
		await process_frame
		await RenderingServer.frame_post_draw
		var pixels := view.get_texture().get_image()
		_check(not pixels.is_empty(), "Rendered frame is available")
		if not pixels.is_empty():
			_check(_rgb_near(pixels.get_pixel(36, 60), Game.C_AMBER), "Opaque marker fill remains visible on pale art")
			_check(_rgb_near(pixels.get_pixel(132, 60), Game.C_AMBER), "Opaque marker fill remains visible on dark art")
			var outlined := false
			for y in range(51, 70):
				for x in range(24, 48):
					outlined = outlined or _rgb_near(pixels.get_pixel(x, y), Game.C_INK)
			_check(outlined, "Dark outline actually renders around the pale fill")
			_check(_rgb_near(pixels.get_pixel(84, 60), Color("#f1ebe0")), "Locked exit leaves the background untouched")
		view.queue_free()
	g.free()
	print("Door cues: %d checks; failures=%d" % [checked, failures])
	quit(0 if failures == 0 else 1)
