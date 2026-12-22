extends SceneTree
const Main = preload("res://main.gd")
const Mini = preload("res://minigames.gd")
var count := 0
var failed := 0
func ck(v: bool, label: String) -> void:
	count += 1
	if not v:
		failed += 1
		print("FAIL ", label)
func _initialize() -> void:
	var m = Main.new()
	var mini = Mini.new()
	mini.main = m
	m._setup_input()
	for setup in [[true, 0, 0, "Arrow keys", "Enter", "X"], [false, 0, 0, "Left stick", "A", "B"], [false, 1, 0, "Left stick", "B", "A"], [false, 0, 1, "Left stick", "Cross", "Circle"], [false, 1, 2, "Left stick", "A", "B"]]:
		m.kb_mode = setup[0]
		m.cfg["swap"] = setup[1]
		m.cfg["glyph"] = setup[2]
		m._bind_ab()
		for k in Mini.INTRO:
			mini.kind = k
			var s: String = mini.call("_intro_text") if mini.has_method("_intro_text") else Mini.INTRO[k][1]
			ck(not s.contains("{"), str(k) + " tokens")
			if k in ["pilot","land","skiff","shoals","walk","dive"]:
				ck(s.contains(setup[3] + ":"), str(k) + " steering")
			if k in ["pilot","land","skiff","shoals","walk","dive"]:
				var b: String = setup[5] if k in ["walk","dive"] else setup[4]
				ck(s.contains("Hold " + b + ": brake"), str(k) + " brake")
			if k in ["walk","dive","cook"]:
				ck(s.contains("press " + setup[4]), str(k) + " action")
			if k in ["tumble","tumblep"]:
				ck(s.contains(setup[4] + ": take them"), str(k) + " action")
		var x := InputEventKey.new()
		x.physical_keycode = KEY_X
		var esc := InputEventKey.new()
		esc.physical_keycode = KEY_ESCAPE
		ck(InputMap.event_is_action(x, "back") and not InputMap.event_is_action(esc, "back"), "held brake keyboard action")
		var joy := InputEventJoypadButton.new()
		joy.button_index = JOY_BUTTON_A if setup[1] else JOY_BUTTON_B
		ck(InputMap.event_is_action(joy, "back"), "held brake controller action")
	m.free()
	print(count, " Godot assertions, ", failed, " failures")
	quit(1 if failed else 0)
