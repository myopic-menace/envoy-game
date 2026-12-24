extends "res://main.gd"
# 1.3.6: safe saving, slot replace/copy/replay, scrolling menus, live Controls text, dialogue pause, field suits.
var fails := 0
func ok(c: bool, what: String) -> void:
	print(("PASS " if c else "FAIL ") + what)
	if not c:
		fails += 1
func _ready() -> void:
	super()
	_t.call_deferred()
func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame
func wipe() -> void:
	var dir := DirAccess.open("user://")
	for fn in dir.get_files():
		if fn.begins_with("envoy_save") or fn.begins_with("envoy_ch_"):
			dir.remove(fn)
func write_fixture(path: String, txt: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(txt)
	f.close()
func px_in(i: int) -> float:
	var d: Variant = _read_json(_slot_path(i))
	return -1.0 if d == null else float(d["px"])
func play_at(i: int, x: float, loc: String) -> void:
	_set_slot(i)
	pname = "Ev"
	_new_state()
	S["name"] = "Ev"
	S["loc"] = loc
	_set_map("lume", 30.0, 25.0, "d")
	ppos.x = x
	st = St.PLAY
	ingame = true
func _t() -> void:
	await frames(5)
	wipe()
	# --- #13: a failed save never claims success and never touches the last good save ---
	play_at(0, 30.0, "sedge")
	ok(_save(), "normal save succeeds")
	var good := px_in(0)
	ppos.x = 999.0
	fail_saves = true
	toasts = []
	ok(not _save(), "failed save returns false")
	ok(px_in(0) == good, "failed save leaves the old save as it was")
	var warned := false
	for t in toasts:
		warned = warned or str(t[0]).begins_with("Couldn't save")
	ok(warned, "failed save warns the player")
	# Pause -> Save game must not say Game saved
	_open_pause(St.PLAY)
	toasts = []
	menu_i = _pause_items().find("Save game")
	virt.append("ok")
	await frames(3)
	var said := false
	for t in toasts:
		said = said or str(t[0]) == "Game saved"
	ok(not said and st == St.PAUSE, "pause Save game stays in pause and says nothing false (st %d)" % st)
	# Save and quit: stays out of the title until the player chooses
	menu_i = _pause_items().find("Save and quit to title")
	virt.append("ok")
	await frames(2)
	conf_i = 0
	virt.append("ok")
	await frames(3)
	ok(st != St.TITLE and not confirm.is_empty(), "save and quit asks before leaving without a save")
	confirm = { }
	fail_saves = false
	ok(_save() and px_in(0) == 999.0, "save works again once the disk is fine")
	ok(_read_json(_slot_path(0) + ".bak") != null, "backup kept beside the save")
	# --- #12: replay a chapter into the slot it came from ---
	wipe()
	play_at(1, 40.0, "sedge")
	_save()
	S["earth_done"] = true
	S["loc"] = "kiln"
	ppos.x = 41.0
	_save()
	var chf := "user://envoy_ch_2_sedge.json"
	ok(FileAccess.file_exists(chf), "chapter snapshot written")
	_refresh_saves()
	chapter_file = chf
	ok(_replace_slot(1, FileAccess.get_file_as_string(chf), true), "same-slot replay replaces the slot")
	ok(px_in(1) == 40.0, "slot now holds the chapter")
	ok(FileAccess.file_exists(chf), "same-slot replay keeps the chapter it came from")
	# a missing source never empties the destination
	ok(not _replace_slot(1, ""), "empty source refused")
	ok(px_in(1) == 40.0, "refused replace leaves the slot")
	ok(not _replace_slot(1, "{not json"), "broken source refused")
	ok(px_in(1) == 40.0, "broken source leaves the slot")
	# failure at the very last step, after the new save was written and validated
	S["loc"] = "kiln"
	ppos.x = 77.0
	var other := JSON.stringify({ "v": 2, "S": S, "map": map_id, "px": 77.0, "py": ppos.y, "face": "d", "look": look, "name": "Ev", "when": 1 })
	var dir0 := DirAccess.open("user://")
	dir0.copy(_slot_path(1), _slot_path(1) + ".bak")
	fail_install = true
	ok(not _replace_slot(1, other), "replace that fails at install reports failure")
	fail_install = false
	ok(px_in(1) == 40.0, "failed install puts the old save back")
	ok(_read_json(_slot_path(1) + ".bak") != null, "failed install keeps the old backup")
	ok(FileAccess.file_exists(chf), "failed install keeps the slot's chapters")
	ok(not FileAccess.file_exists(_slot_path(1) + ".new") and not FileAccess.file_exists(_slot_path(1) + ".old"), "failed install leaves no stray files")
	_set_slot(1)
	ok(_load() and ppos.x == 40.0, "old slot still loads after a failed install")
	ok(_replace_slot(1, other) and px_in(1) == 77.0, "replace succeeds once install works")
	ok(not FileAccess.file_exists(chf), "chapters cleared only after a successful replace")
	ok(not FileAccess.file_exists(_slot_path(1) + ".bak"), "old backup cleared after a successful replace")
	# Recovery from process stop after moving the primary, before installing .new.
	wipe()
	play_at(0, 100.0, "sedge")
	pname = "Latest committed save"
	ok(_save(), "restart fixture has a committed primary")
	var interrupted := _slot_path(0)
	var gap_dir := DirAccess.open("user://")
	var old_data: Dictionary = _read_json(interrupted)
	var older := old_data.duplicate(true)
	older["name"] = "Older backup"
	older["px"] = 90.0
	var staged := old_data.duplicate(true)
	staged["name"] = "Uncommitted replacement"
	staged["px"] = 200.0
	ok(gap_dir.rename(interrupted, interrupted + ".old") == OK, "primary moved aside before interruption")
	write_fixture(interrupted + ".bak", JSON.stringify(older))
	write_fixture(interrupted + ".new", JSON.stringify(staged))
	ok(_slot_info(0).get("name") == "Latest committed save", "listing prefers the former primary to the backup or staging file")
	ok(_read_slot(interrupted).get("path") == interrupted + ".old", "load, copy and export resolve the former primary")
	ok(_load() and ppos.x == 100.0, "an interrupted replacement can still Continue")
	ok(_copy_slot(0, 1) and px_in(1) == 100.0, "copy uses the recovered primary, never the staging file")
	write_fixture(interrupted, JSON.stringify(staged))
	ok(_load() and ppos.x == 200.0, "valid installed primary still takes precedence over rollback")
	write_fixture(interrupted, "{not a save")
	fail_install = true
	ok(not _replace_slot(0, JSON.stringify(staged)), "retry after interruption still reports an install failure")
	fail_install = false
	ok(FileAccess.file_exists(interrupted + ".old") and _load() and ppos.x == 100.0, "failed retry never overwrites the sole current recovery copy")
	ok(FileAccess.file_exists(interrupted + ".bak"), "failed retry does not erase the older backup")
	ok(_replace_slot(0, JSON.stringify(staged)) and _load() and ppos.x == 200.0, "successful import-style replacement installs the new save")
	ok(not FileAccess.file_exists(interrupted + ".old") and not FileAccess.file_exists(interrupted + ".new"), "successful install retires transaction files")
	gap_dir.remove(interrupted)
	write_fixture(interrupted + ".old", "invalid")
	write_fixture(interrupted + ".bak", JSON.stringify(older))
	ok(_load() and ppos.x == 90.0, "unreadable recovery falls back to the verified backup")
	gap_dir.remove(interrupted + ".bak")
	write_fixture(interrupted + ".new", JSON.stringify(staged))
	ok(not _load() and not _slot_info(0)["ok"], "a staging file alone is never loaded")
	write_fixture(interrupted + ".old", JSON.stringify(old_data))
	ok(_load() and ppos.x == 100.0, "former primary alone remains usable")
	ok(_save() and FileAccess.file_exists(interrupted + ".old"), "saving a recovered slot protects the last good fallback")
	ppos.x = 110.0
	ok(_save() and not FileAccess.file_exists(interrupted + ".old"), "a later verified normal backup retires the stale recovery file")
	gap_dir.rename(interrupted, interrupted + ".old")
	write_fixture(interrupted + ".new", JSON.stringify(staged))
	ok(_delete_slot(0), "explicit Delete succeeds on a recovered slot")
	ok(not FileAccess.file_exists(interrupted + ".old") and not FileAccess.file_exists(interrupted + ".new") and not FileAccess.file_exists(interrupted + ".bak"), "Delete clears rollback, staging and backup")
	ok(not _load() and not _slot_info(0)["ok"], "deleted recovery files cannot resurrect the save")
	# --- copy from a backup-only source ---
	wipe()
	play_at(0, 50.0, "sedge")
	_save()
	play_at(2, 60.0, "sedge")
	_save()
	var dir := DirAccess.open("user://")
	dir.copy(_slot_path(0), _slot_path(0) + ".bak")
	dir.remove(_slot_path(0).get_file())
	_refresh_saves()
	ok(saves_info[0]["ok"], "backup-only slot still listed")
	ok(_copy_slot(0, 2) and px_in(2) == 50.0, "copy uses the backup when the primary is gone")
	fail_saves = true
	ok(not _copy_slot(2, 1) and px_in(1) == -1.0, "failed copy reports failure")
	fail_saves = false
	ok(not _copy_slot(2, 2), "copy onto itself refused")
	ok(px_in(2) == 50.0, "self-copy leaves the save")
	wipe()
	# --- #7: long menus scroll ---
	var items := []
	for i in 14:
		items.append(["Row %d" % i, Callable()])
	_open_menu("Long", items, St.TITLE)
	await frames(2)
	for i in 13:
		virt.append("down")
		await frames(2)
	ok(menu_sel == 13, "reached the last row (%d)" % menu_sel)
	ok(menu_top == 13 - MENU_ROWS + 1, "window follows the selection (top %d)" % menu_top)
	var seen := false
	for h in hits:
		if h[1] == "list" and int(h[2]) == 13:
			seen = h[0].position.y + h[0].size.y < 384.0
	ok(seen, "selected row is drawn above the footer")
	virt.append("down")
	await frames(2)
	ok(menu_sel == 0 and menu_top == 0, "wraps to the top")
	st = St.TITLE
	# --- #8: Controls text follows the live device ---
	kb_mode = false
	_open_info("Controls", _controls(), St.OPTIONS, _controls)
	await frames(2)
	kb_mode = true
	await frames(2)
	ok(str(info_lines[0]).begins_with("Arrow keys"), "Controls switches to keyboard text")
	kb_mode = false
	await frames(2)
	ok(str(info_lines[0]).begins_with("Either stick"), "Controls switches back to controller text")
	st = St.TITLE
	# --- #9: dialogue pauses on wake and on losing the last controller ---
	fx_off = false
	play_at(0, 30.0, "sedge")
	st = St.DIALOG
	last_wall = Time.get_unix_time_from_system() - 30.0
	_wake_check()
	ok(st == St.PAUSE and pause_back == St.DIALOG, "dialogue pauses after sleep")
	st = St.DIALOG
	_on_joy(0, false)
	var none := Input.get_connected_joypads().is_empty()
	ok(st == (St.PAUSE if none else St.DIALOG), "dialogue pauses when no controller is left")
	st = St.PLAY
	_on_joy(0, false)
	ok(st == St.PAUSE, "free movement still pauses on disconnect")
	fx_off = true
	# --- #10: field suits ---
	for i in 6:
		look["suit_d"] = ""
		look["suit"] = i
		ok(_suit_sheet() == SUIT_LEGACY[i], "old colour %d maps to %s" % [i, _suit_sheet()])
	look["suit"] = 42
	ok(_suit_sheet() == "suit_moonstone", "out-of-range old colour falls back")
	look["suit"] = -3
	ok(_suit_sheet() == "suit_moonstone", "negative old colour falls back")
	for sd in SUIT_DESIGNS:
		look["suit_d"] = sd[1]
		ok(_suit_sheet() == sd[1] and _char(sd[1]).get_width() == 768, "design %s has its sheet" % sd[0])
	look["suit_d"] = "suit_juniper"
	play_at(0, 30.0, "sedge")
	_save()
	look["suit_d"] = ""
	ok(_load() and _suit_sheet() == "suit_juniper", "chosen suit survives save and load")
	# old save with no suit_d
	var d: Dictionary = _read_json(_slot_path(0))
	d["look"].erase("suit_d")
	d["look"]["suit"] = 2
	var f := FileAccess.open(_slot_path(0), FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	ok(_load() and _suit_sheet() == "suit_garnet_dust", "old save keeps a matching suit")
	# A later meeting must remember the actual ruling, including an interim outcome.
	var recall_cases := [
		["", false, "cs_th_accuse_general"],
		["cleared", false, "cs_th_accuse_cleared"],
		["stay", false, "cs_th_accuse"],
		["recognised", true, "cs_th_accuse"],
		["recognised", false, "cs_th_accuse"],
	]
	var intro_nodes := ["cs_th_2", "cs_th_v_cl", "cs_th_v_stay", "cs_th_v_appeal", "cs_th_v_ok"]
	for i in recall_cases.size():
		var fixture: Array = recall_cases[i]
		_new_state()
		S["verdance"] = fixture[0]
		S["verdance_done"] = fixture[0] != ""
		S["vd_shaky"] = fixture[1]
		start_dialog("cs_th_r3")
		ok(dnode_id == intro_nodes[i], "recall takes the matching introduction")
		var available := _choices(nodes["cs_th_2"])
		ok(available.size() == 3 and available[2]["to"] == fixture[2], "one matching accusation is available")
		st = St.TITLE
	# #19: long choices wrap at Large Text; #20: the run hint follows the setting
	var ls := _fit_lines(rfont, "Synthetic choice label that is deliberately long enough to need wrapping at the large text size, really", CHOICE_W, 18)
	ok(ls.size() == 2, "long choice wraps to two lines at Large Text (%d)" % ls.size())
	ok(_fit_lines(rfont, "Short.", CHOICE_W, 18).size() == 1, "short choice stays on one line")
	kb_mode = true
	cfg["run"] = 0
	ok(_run_hint() == "Hold Shift to run", "keyboard run hint: " + _run_hint())
	cfg["run"] = 1
	ok(_run_hint() == "Hold Shift to walk", "always-run hint: " + _run_hint())
	cfg["run"] = 0
	kb_mode = false
	ok(_run_hint() == "Hold " + _gl("Run") + " to run" and not _run_hint().contains("Shift"), "controller run hint: " + _run_hint())
	wipe()
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
