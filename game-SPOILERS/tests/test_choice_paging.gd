extends SceneTree

const Game = preload("res://main.gd")
const Story = preload("res://story.gd")
const LABEL := "A deliberately long, spoiler-free sample lets us verify that the entire selection row stays readable while we move through the options."
var bad := 0
var checked := 0
var game := Game.new()

class DrawFixture extends Node2D:
	var game: Node2D
	func _draw() -> void:
		game.hits.clear()
		game._d_dialog(self)

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, key: String) -> void:
	checked += 1
	if not ok:
		bad += 1
		push_error(key)

func _click(at: Vector2) -> void:
	var tap := InputEventMouseButton.new()
	tap.pressed = true
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.position = at
	game._input(tap)

func _run() -> void:
	preload("res://tests.gd").deck_screen(root)
	await process_frame
	for action in ["up", "down", "ok", "tabl", "pause", "esc", "back", "hint", "log"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	var heights: Array[float] = [27.0, 49.0, 27.0, 27.0, 71.0]
	for i in heights.size():
		var span := game._choice_page(heights, 80.0, i)
		var used := 0.0
		for j in range(span.x, span.y):
			used += heights[j]
		_check(span.x <= i and i < span.y and used <= 80.0, "Whole rows and focused index")
	_check(game._choice_page(heights, 1.0, 4) == Vector2i(4, 5), "Oversized row gets its own page")

	game.font = ThemeDB.fallback_font
	var dys := FontFile.new()
	var dys_result := dys.load_dynamic_font("res://font/opendyslexic.woff")
	_check(dys_result == OK, "Exact bundled alternate font loaded")
	var options_checked := 0
	var story := Story.nodes()
	for rt: Font in [game.font, dys] if dys_result == OK else [game.font]:
		for size in [15, 18]:
			for n: Dictionary in story.values():
				for opt: Dictionary in n.get("ch", []):
					var lines := game._fit_lines(rt, str(opt.get("t", "")), Game.CHOICE_W, size)
					for line in lines:
						_check(rt.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= Game.CHOICE_W + 0.5, "Choice text exceeds marker-safe width")
					options_checked += 1

	game.st = Game.St.DIALOG
	game.fx_off = true
	game.S = {}
	game.dnode = {"who": "sys"}
	game.dnode_id = "_synthetic"
	game.dpages = [("This mock conversation has no game content. " + "The body is long enough to put intentional pressure on the option panel. ").repeat(4)]
	game.dchars = game.dpages[0].length()
	game.dmode = "choice"
	for i in 10:
		game.dchoices.append({"t": "%d. %s" % [i+1, LABEL], "to": ""})
	var canvas := DrawFixture.new()
	canvas.game = game
	root.add_child(canvas)
	for rt: Font in [game.font, dys] if dys_result == OK else [game.font]:
		game.rfont = rt
		for setting in [0, 1]:
			game.cfg["tsize"] = setting
			for sel in [0, 2, 5, 9]:
				game.dsel = sel
				canvas.queue_redraw()
				await process_frame
				await process_frame
				var shown := []
				var pager := []
				for hit in game.hits:
					if hit[1] == "choice":
						shown.append(hit[2])
						var rect: Rect2 = hit[0]
						_check(rect.position.y >= 4.0 and rect.end.y < 388.0, "Choice touch target within safe screen")
					elif hit[1] == "choice-page":
						pager.append(hit)
				_check(shown.has(sel) and shown.size() < game.dchoices.size(), "Focus visible; off-page rows not tappable")
				_check(not pager.is_empty(), "Page arrow is tappable")
				if not pager.is_empty():
					game.virt.clear()
					var nav: Rect2 = pager[-1][0]
					_click(nav.get_center())
					_check(game.dsel == pager[-1][2] and game.virt.is_empty(), "Paging by touch changes focus without confirming")
	game.dsel = 9
	game.virt.append("down")
	game._u_dialog(0.0)
	_check(game.dsel == 0, "Controller sequence wraps to first choice")
	canvas.queue_free()
	game.free()
	print("Choice paging: %d checks, %d source options/font combinations; failures=%d" % [checked, options_checked, bad])
	quit(0 if bad == 0 else 1)
