extends "res://main.gd"

# Test with an isolated XDG_DATA_HOME. The test uses slot 3.
var fails := 0

func _ready() -> void:
	super()
	_test_wardrobe.call_deferred()

func expect(condition: bool, description: String) -> void:
	print(("PASS " if condition else "FAIL ") + description)
	if not condition:
		fails += 1

func _click_suit_controls(from_mirror: bool) -> void:
	var rows := _create_rows()
	var row := rows.find("suit")
	expect(row >= 0, "field suit row is present")
	if row < 0:
		return
	var old_hits := hits.duplicate()
	hits.clear()
	var y := 92.0 + row * 36.0
	_register_create_suit_steps(y)
	_hit(Rect2(36, y - 23, 370, 32), "create", row)
	var arrows := _create_suit_arrows(y)
	var previous := _suit_id()
	var where := "mirror" if from_mirror else "creator"
	for i in range(arrows.size()):
		create_row = rows.find("name")
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		click.position = arrows[i].get_center()
		_input(click)
		_u_create()
		expect(create_row == row and not name_edit, "suit chevron focuses the suit instead of advancing in " + where)
		expect((_suit_id() != previous) if i == 0 else (_suit_id() == previous), "suit chevrons change the design in both directions in " + where)
	hits = old_hits

func _test_wardrobe() -> void:
	# Exercise the actual creator entry point and navigation in both directions.
	for i in range(5):
		await get_tree().process_frame
	set_process(false)
	_to_create()
	_click_suit_controls(false)
	var rows := _create_rows()
	var row := rows.find("outfit")
	expect(row >= 0, "creation shows an outfit row")
	if row < 0:
		get_tree().quit(1)
		return
	expect(_outfit_name() == "Classic", "new creation starts in classic clothes")
	if OS.get_environment("ENVOY_WARDROBE_ALL") != "":
		expect(_outfit_choices().size() == STARTER_OUTFITS.size(), "all six starter designs can be selected")
	create_row = row
	# Traverse the same _u_create() path used by keyboard, controller and mouse.
	for i in _outfit_choices().size():
		virt.append("right")
		_u_create()
		if look["outfit"] == "origami":
			break
	expect(_outfit_name() == "Origami", "cycling surfaces Origami")
	var last_choice := _outfit_name()
	virt.append("left")
	_u_create()
	expect(_outfit_name() != last_choice, "left input cycles backward")
	virt.append("ok")
	_u_create()
	expect(_outfit_name() == last_choice, "confirm (including mouse click) cycles forward")
	if DisplayServer.get_name() != "headless":
		hits = []
		ui.queue_redraw()
		await get_tree().process_frame
		await get_tree().process_frame
		var outfit_hit := Rect2()
		for hit in hits:
			if hit[1] == "create" and hit[2] == row:
				outfit_hit = hit[0]
		expect(outfit_hit.has_area() and Rect2(0, 0, 640, 400).encloses(outfit_hit), "rendered outfit row is inside the visible canvas")
		if outfit_hit.has_area():
			var click := InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT
			click.pressed = true
			click.position = outfit_hit.get_center()
			create_row = rows.find("name")
			_input(click)
			_u_create()
			expect(create_row == row and _outfit_name() != last_choice, "real creator hit target changes the outfit")
			look["outfit"] = "origami"
	for action in ["left", "right"]:
		var bound := false
		for event in InputMap.action_get_events(action):
			bound = bound or event is InputEventJoypadButton
		expect(bound, "controller can cycle outfits with " + action)
	for design in STARTER_OUTFITS:
		if design[1] == "":
			continue
		var prefix := "res://hd/figs/outfit_%s_" % design[1]
		var have_a := ResourceLoader.exists(prefix + "m.png")
		var have_b := ResourceLoader.exists(prefix + "f.png")
		expect(have_a == have_b, "available outfit faces come in pairs: " + design[0])
		if have_a and have_b:
			look["outfit"] = design[1]
			for avatar in [0, 1]:
				look["avatar"] = avatar
				var variant := "f" if avatar == 1 else "m"
				var expected_sheet := "outfit_%s_%s" % [design[1], variant]
				expect(_player_sheet(false) == expected_sheet, "selected in play: %s %s" % [design[0], variant])
				var sheet := _char(expected_sheet)
				expect(sheet.get_width() == 768 and sheet.get_height() in [384, 576], "valid sprite grid: %s %s" % [design[0], variant])
				expect(not _walk_sheet_mirrored(sheet, "d", 3), "front stride keeps the original design: %s %s" % [design[0], variant])
	look["outfit"] = "origami"
	look["avatar"] = 0
	expect(_player_sheet(false) == "outfit_origami_m", "first protagonist uses the selected outfit")
	var t := _char(_player_sheet(false))
	expect(_walk_sheet_cell(t) == 96.0, "outfit frame uses the 96 px grid")
	expect(_walk_sheet_row(t, 0) == 0 and _walk_sheet_row(t, 1) == 1, "idle and stride select distinct rows")
	expect(_walk_sheet_row(t, 3) == (2 if t.get_height() == 576 else 1), "alternate stride uses the authored row when available")
	for direction in ["d", "l", "r", "u"]:
		expect(not _walk_sheet_mirrored(t, direction, 3), "outfit keeps seam handedness: " + direction)
	expect(_walk_sheet_mirrored(_char("ev"), "d", 3), "classic sprite still alternates by mirroring")
	expect(_has_her(), "second protagonist base assets are available")
	if _has_her():
		_switch_hero()
		expect(_player_sheet(false) == "outfit_origami_f", "second protagonist uses her own outfit art")
	expect(_player_sheet(true) == _suit_sheet(), "suit-required area uses field suit, not clothes")
	expect(look["outfit"] == "origami", "entering a suit-required area preserves clothes selection")

	pname = "Wardrobe Test"
	_set_slot(2)
	_delete_slot(2)
	_new_state()
	S["loc"] = "wardrobe_test"
	st = St.PLAY
	sim_mode = false
	# Drive the real movement handler on the existing map, with triggers kept out.
	actors = []
	for step in [["right", "r"], ["left", "l"], ["up", "u"], ["down", "d"]]:
		Input.action_press(step[0])
		_u_play(0.14)
		Input.action_release(step[0])
		expect(facing == step[1] and walk_t > 0.0 and _player_sheet(false).begins_with("outfit_origami_"), "movement and outfit stay in sync facing " + step[1])
	expect(_save(), "writing outfit selection succeeds")
	var snap_path := "user://envoy_ch_3_wardrobe_test.json"
	var snapshot: Variant = _read_json(snap_path)
	expect(snapshot != null and snapshot["look"]["outfit"] == "origami", "chapter snapshot preserves outfit")
	look["outfit"] = ""
	expect(_load() and _outfit_name() == "Origami", "selected outfit survives save and load")
	if snapshot != null:
		snapshot["look"].erase("outfit")
		expect(_replace_slot(2, JSON.stringify(snapshot), true) and _load() and _outfit_name() == "Classic", "old replay snapshot without an outfit loads classic clothes")
		snapshot["look"]["outfit"] = "removed_design"
		expect(_replace_slot(2, JSON.stringify(snapshot), true) and _load() and _outfit_name() == "Classic", "unknown outfit ID falls back safely")
	# Clear the prior movement actions before testing state.
	await get_tree().process_frame
	await get_tree().process_frame
	_do("creator")
	_click_suit_controls(true)
	expect(_create_rows().has("outfit"), "the in-world mirror can change clothes without restarting")
	look["outfit"] = "origami"
	create_row = _create_rows().find("done")
	virt.append("ok")
	_u_create()
	expect(st == St.PLAY and _load() and _outfit_name() == "Origami", "the mirror writes the change when Done is confirmed")
	_delete_slot(2)
	print("WARDROBE DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit(0 if fails == 0 else 1)
