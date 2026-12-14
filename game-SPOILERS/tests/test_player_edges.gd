extends SceneTree
# Run via python3 tools/check_player_edges.py to keep all files disposable.
const Game = preload("res://main.gd")
var g: Game
var failures := 0
var checks := 0
var accepted := false

func _initialize() -> void:
	var sandbox := OS.get_environment("ENVOY_EDGE_ROOT")
	if sandbox.is_empty() or not OS.get_user_data_dir().begins_with(sandbox + "/") or OS.get_environment("ENVOY_TEST") != "1":
		push_error("Use tools/check_player_edges.py")
		quit(1)
		return
	_run.call_deferred()

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(label)

func write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()

func _run() -> void:
	g = Game.new()
	root.add_child(g)
	g.set_process(false)
	g.st = Game.St.SAVES
	g.saves_mode = "load"
	g.saves_i = 0
	for trial in [[250,255,1],[390,245,0],[100,190,0],[250,255,0],[390,265,0],[390,255,0]]:
		accepted = false
		g._ask("Test", func(): accepted = true)
		g.conf_i = trial[2]
		g.ui.queue_redraw()
		await process_frame
		await process_frame
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = true
		ev.position = Vector2(trial[0], trial[1])
		g._input(ev)
		g._u_confirm()
		check(accepted == (trial[0] == 250) and g.saves_i == 0 and g.confirm.is_empty() == (trial[0] != 100), "Modal tap " + str(trial))
	g.fx_off = false
	g.st = Game.St.DIALOG
	g.auto_t = 10
	g._ask("Test", func(): accepted = true)
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(g.st == Game.St.PAUSE and g.pause_back == Game.St.DIALOG and g.auto_t == 0 and g.confirm.is_empty(), "Focus loss pauses dialogue safely")
	check(not FileAccess.file_exists(g.SAVE_PATH), "No mid-dialogue save")
	g.fx_off = true
	g._open_pause(Game.St.PLAY)
	for tab in [false, true]:
		g.menu_i = g._pause_items().find("Map and travel")
		g.virt.append("ok")
		g._u_pause()
		g.map_exits_tab = tab
		g.virt.append("back")
		g._u_map()
		check(g.st == Game.St.PAUSE and g._pause_items()[g.menu_i] == "Map and travel", "Pause map " + str(tab))
	g.st = Game.St.PLAY
	g._open_map()
	g.virt.append("back")
	g._u_map()
	check(g.st == Game.St.PLAY, "Direct map")
	g._open_pause(Game.St.PLAY)
	g.menu_i = g._pause_items().find("Photo mode")
	g.virt.append("ok")
	g._u_pause()
	g.virt.append("back")
	g._u_photo(0)
	check(g.st == Game.St.PAUSE and g._pause_items()[g.menu_i] == "Photo mode", "Photo return")
	var folder := OS.get_user_data_dir().path_join("photos")
	var img := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	var first := g._write_photo(img, folder, "now")
	var second := g._write_photo(img, folder, "now")
	check(first != second and FileAccess.file_exists(first) and FileAccess.file_exists(second), "Photos are unique")
	check(g._write_photo(null, folder, "bad").is_empty(), "Failed capture")
	_compatibility()
	_gallery()
	_saves()
	_character()
	var bus := AudioServer.get_bus_index("Music")
	g.streams["fixture1"] = g._stream("title", "ogg")
	g.streams["fixture2"] = g.streams["fixture1"]
	g.streams["fixture3"] = g.streams["fixture1"]
	g._music("fixture1")
	await create_timer(0.2).timeout
	g.vol_music = 0
	g._apply_volume()
	check(AudioServer.is_bus_mute(bus) and g.mus[g.mus_i].playing, "Instant mute during playback")
	g._music("fixture2")
	g._music("fixture3")
	await create_timer(2.4).timeout
	check(AudioServer.is_bus_mute(bus) and not g.music_fade.is_running(), "Mute survives overlapping fades")
	g.vol_music = 8
	g._apply_volume()
	check(not AudioServer.is_bus_mute(bus), "Unmute")
	await preload("res://tests/audio_cleanup.gd").finish(g)
	print("Player edges: %d checks DONE failures=%d" % [checks, failures])
	quit(1 if failures else 0)

func _gallery() -> void:
	var p := Game.GALLERY_FILE
	DirAccess.make_dir_absolute(p)
	g.gal = {"scenes":["fixture"], "music":[], "seen":[]}
	g.gal_dirty = true
	g._save_gallery()
	check(g.gal_dirty, "Gallery remains dirty")
	DirAccess.remove_absolute(p)
	g._save_gallery()
	check(not g.gal_dirty and g._gallery_data(p) == g.gal, "Gallery retries")
	g._gal_mark("s:fixture")
	g._save_gallery()
	check(g._gallery_data(p)["seen"] == ["s:fixture"], "Seen persists")
	write(p, "broken")
	g._load_gallery()
	check(g.gal_dirty and g.gal["scenes"] == ["fixture"], "Last good Gallery recovered")
	g._save_gallery()

func _saves() -> void:
	g._set_slot(0)
	g._new_state()
	g.S["loc"] = "one"
	var path := g._chapter_path(0, "one")
	DirAccess.make_dir_absolute(path)
	check(g._save() and not g.S["snaps"].has("one"), "Failed snapshot isn't advertised")
	DirAccess.remove_absolute(path)
	check(g._save() and g._read_json(path) != null, "Snapshot retries")
	var first := FileAccess.get_file_as_string(path)
	g.ppos.x += 1
	g._save()
	check(FileAccess.get_file_as_string(path) == first, "First visit retained")
	g.S["loc"] = "two"
	g._save()
	var valid := g._slot_text(0)
	for key in ["px", "py", "snaps", "lg", "track"]:
		var data = JSON.parse_string(valid)
		if key in ["px", "py"]:
			data.erase(key)
		elif key == "track":
			data["look"][key] = 999
		else:
			data["S"][key] = [1]
		check(not g._replace_slot(0, JSON.stringify(data)) and g._slot_text(0) == valid, "Reject " + key)
	write(g.SAVE_PATH + ".old", valid)
	write(g.SAVE_PATH, JSON.stringify({"S":{}, "map":g.map_id}))
	check(g._read_slot(g.SAVE_PATH)["path"].ends_with(".old"), "Invalid primary falls back")
	write(g.SAVE_PATH, valid)
	g._set_slot(1)
	g._new_state()
	g.S["loc"] = "one"
	g.pname = "Destination"
	g._save()
	var old := g._slot_text(1)
	var dst := g._chapter_path(1, "one")
	var blocked := g._chapter_path(1, "two")
	DirAccess.make_dir_absolute(blocked)
	check(not g._copy_slot(0, 1) and g._slot_text(1) == old and FileAccess.get_file_as_string(dst) == old, "Second chapter blocked")
	DirAccess.remove_absolute(blocked)
	g.fail_install = true
	check(not g._copy_slot(0, 1) and g._slot_text(1) == old and FileAccess.get_file_as_string(dst) == old and not FileAccess.file_exists(blocked), "Full copy rollback")
	g.fail_install = false
	var stage := g.SAVE_PATH + ".chapters"
	DirAccess.make_dir_absolute(stage)
	DirAccess.rename_absolute(dst, stage.path_join(dst.get_file()))
	write(stage.path_join("journal"), JSON.stringify({"hash":valid.sha256_text(), "added":[blocked.get_file()]}))
	write(dst, first)
	write(blocked, valid)
	g._recover_chapters(1)
	check(FileAccess.get_file_as_string(dst) == old and not FileAccess.file_exists(blocked), "Restart rolls back interrupted chapter copy")
	check(g._copy_slot(0, 1) and g._slot_text(1) == valid and FileAccess.get_file_as_string(dst) == first and FileAccess.file_exists(blocked), "Retry copies both chapters")
	check(g._slot_text(0) == valid, "Source intact")

func _character() -> void:
	var before := g._slot_text(1)
	g.pname = "New"
	g.fail_install = true
	g._begin_character()
	check(g.st == Game.St.NOTE and g._slot_text(1) == before and FileAccess.file_exists(g._chapter_path(1, "two")), "Failed new game preserves progress")
	g.fail_install = false
	g._begin_character()
	check(g.st == Game.St.CARDS and g._slot_info(1)["name"] == "New" and not FileAccess.file_exists(g._chapter_path(1, "two")), "Verified initial save")
	g.st = Game.St.TITLE
	g.S.clear()
	g._continue_game()
	check(g.st == Game.St.CARDS and g.S.get("intro_pending", false), "Continue resumes intro")
	g.card_done.call()
	check(g.st == Game.St.DIALOG and not g.S.has("intro_pending"), "Intro reaches first dialogue")
	g._do("creator")
	var look := g.look.duplicate()
	g.look["outfit"] = "origami"
	g.pname = "Edited"
	g.S["name"] = g.pname
	g.fail_saves = true
	g.create_row = g._create_rows().find("done")
	g.virt.append("ok")
	g._u_create()
	check(not g.confirm.is_empty(), "Failed wardrobe save offers exit")
	g.conf_i = 0
	g.virt.append("ok")
	g._u_create()
	check(g.st == Game.St.PLAY and g.look == look and g.S["name"] == "New" and g.pname == "New", "Discard restores name and clothing")

# Synthetic save created by the unmodified v1.3.8 writer.
func _compatibility() -> void:
	var raw := FileAccess.get_file_as_string("res://tests/save_138.json")
	g._set_slot(2)
	write(g.SAVE_PATH, raw)
	write(g._chapter_path(2, "fixture"), raw)
	check(g._load(), "Load 1.3.8")
	check(g.pname == "Fixture" and g.ppos == Vector2(120, 216) and g.facing == "u", "1.3.8 location and player")
	check(g.look["avatar"] == 1 and g.look["outfit"] == "origami" and g.look["suit_d"] == "suit_juniper", "1.3.8 appearance")
	check(g._save() and g._load(), "Resave and reload 1.3.8")
	check(g.S["pt"] == 321.5 and g.S["m"]["fixture_mission"] == 1 and g.S["j"].has("fixture_record"), "Progress preserved")
	check(g.dlog == [["Fixture", "Sample line"]] and g.S["snaps"] == ["fixture"], "Log and replay index preserved")
	check(FileAccess.get_file_as_string(g._chapter_path(2, "fixture")) == raw, "Original replay retained")
	g._set_slot(0)
	g._new_state()
