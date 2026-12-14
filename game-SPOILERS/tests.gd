extends Node
var main

# Without a screen the window is 64 x 64, so the 640 x 400 picture is drawn at a
# tenth of its size and every font measurement comes out wrong (line heights
# double). Measure text the way a Steam Deck shows it: 1280 x 800, twice the size.
static func deck_screen(w: Window) -> void:
	if DisplayServer.get_name() == "headless":
		w.size = Vector2i(1280, 800)

func _enter_tree() -> void:
	deck_screen(get_window())
