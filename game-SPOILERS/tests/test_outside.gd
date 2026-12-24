extends "res://tests/test_control.gd"
# What happens around the game rather than in it: looking away to something else, the
# window being closed, a full disk, the controller going in the middle of a small game.
# And never being stuck: everything that opens from the title or the pause menu, or in
# Settings, goes back to where it came from.

func away() -> void:
	_notification(NOTIFICATION_APPLICATION_FOCUS_OUT)

func _t() -> void:
	await frames(4)
	fx_off = false
	fx_phase = 0
	# Looking away pauses whatever was going on, and it carries on from there.
	for s in [St.PLAY, St.DIALOG, St.CARDS, St.MINI]:
		for lost in [false, true]:
			fresh()
			_set_map("ship", 12.0, 10.0, "d")
			if s == St.DIALOG:
				start_dialog("helm_1")
			elif s == St.CARDS:
				_show_cards([["sys", "One.", "title"], ["sys", "Two.", "title"]], func (): st = St.PLAY)
			elif s == St.MINI:
				_do("mini:dive+>den")
				mini.phase = "play"
			fx_phase = 0
			await frames(2)
			if lost:
				_on_joy(0, false)
			else:
				away()
			var how := "the controller going" if lost else "looking away"
			ok(st == St.PAUSE and pause_back == s, "%s pauses state %d" % [how, s])
			var was: float = mini.t
			await frames(30)
			ok(st == St.PAUSE and (s != St.MINI or mini.t == was), "and nothing goes on without you")
			await pad(JOY_BUTTON_B, 0)
			ok(st == s, "and B carries on with it (%d)" % st)
	# Closing the window while it's paused keeps where you had got to.
	fresh()
	_set_map("ship", 12.0, 10.0, "d")
	st = St.PLAY
	ingame = true
	_save()
	ppos += Vector2(24, 0)
	var there := ppos
	_open_pause(St.PLAY)
	_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	ppos = Vector2.ZERO
	ok(_load() and ppos.distance_to(there) < 1.0, "closing the window on the pause menu saves first")
	# There's a way back to the title in the middle of anything, and it carries on from just before.
	for s in [St.DIALOG, St.CARDS, St.MINI]:
		ingame = true
		st = St.PLAY
		S.erase("half_said")
		_save()
		if s == St.DIALOG:
			start_dialog("helm_1")
		elif s == St.CARDS:
			_show_cards([["sys", "One.", "title"]], func (): st = St.PLAY)
		else:
			_do("mini:dive+>den")
			mini.phase = "play"
		S["half_said"] = true
		_open_pause(st)
		menu_i = _pause_items().find("Quit to title")
		await pad(JOY_BUTTON_A, 0)
		ok(st == St.PAUSE and not confirm.is_empty(), "it asks first")
		conf_i = 0
		await pad(JOY_BUTTON_A, 0)
		ok(st == St.TITLE, "and then it's the title screen (%d)" % st)
		ok(_load() and not S.has("half_said"), "with the save as it was before")
	fresh()
	# One save's news, remarks and open pages don't come along into another.
	toasts = [["From the other save", 5.0]]
	aside = "Hm?"
	banner_t = 2.0
	log_scroll = 7
	jr_tab = 1
	cx_page = 3
	gal_i = 5
	evening = ["dive+"]
	asked_now = { "x": 1 }
	ok(_load() and toasts.is_empty() and aside == "" and banner_t <= 0.0, "no news from the save you left")
	ok(log_scroll + jr_tab + cx_page + gal_i == 0 and evening.is_empty() and asked_now.is_empty(), "and every page is back at its start")
	# Nothing that can't be written fails without a word.
	toasts.clear()
	var set_file := ProjectSettings.globalize_path("user://envoy_settings.json")
	DirAccess.remove_absolute(set_file)
	DirAccess.make_dir_absolute(set_file)
	_save_settings()
	_save_settings()
	ok(toasts.size() == 1 and str(toasts[0][0]).begins_with("Settings not saved"), "settings that can't be saved say so, once")
	DirAccess.remove_absolute(set_file)
	toasts.clear()
	_save_settings()
	ok(toasts.is_empty() and FileAccess.file_exists(set_file), "and are quiet when they can")
	# A settings file that was cut short by a flat battery: the one before it is used.
	cfg["tsize"] = 1
	_save_settings()
	_save_settings()
	var cut := FileAccess.open(set_file, FileAccess.WRITE)
	cut.store_string("{\"tsize\": ")
	cut.close()
	cfg["tsize"] = 0
	_load_settings()
	ok(cfg["tsize"] == 1, "settings come back from the spare")
	_save_settings()
	cfg["tsize"] = 0
	_load_settings()
	ok(cfg["tsize"] == 1, "and are whole again")
	cfg = CFG_DEF.duplicate()
	_save_settings()
	fail_saves = true
	st = St.PLAY
	ok(not _save() and not toasts.is_empty(), "nor does a save")
	fail_saves = false
	# News waits its turn when a conversation fills the screen, and isn't lost.
	fresh()
	start_dialog("helm_1")
	toasts = [["One", 1.0], ["Two", 1.0]]
	toast_room = 0
	ui.visible = false # so that nothing measures the room again
	await frames(90)
	ok(toasts.size() == 2 and toasts[1][1] == 1.0, "news waits while there's no room for it")
	st = St.PLAY
	await frames(90)
	ok(toasts.is_empty(), "and then has its say")
	ui.visible = true
	await ways_back()
	await settings()
	fx_off = true
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()

# Opens every row of a menu, and everything inside that, and comes out by B alone.
func ways_back() -> void:
	_to_title()
	await pad(JOY_BUTTON_A, 0) # the lettering comes in first
	await frames(200)
	fresh()
	_set_map("ship", 12.0, 10.0, "d")
	S["quiet_done"] = true
	S["earth_done"] = true
	for i in 40:
		_log_add("Quill", "Line %d." % i)
	st = St.PLAY
	ingame = true
	_save()
	for from in ["title", "pause", "talk"]:
		var rows: Array
		if from == "title":
			_to_title()
			rows = _title_items()
		else:
			pause_back = St.PLAY if from == "pause" else St.DIALOG
			rows = _pause_items()
		for i in rows.size():
			if str(rows[i]) in ["Continue", "Quit", "Resume", "Save game"]:
				continue
			if from == "title":
				_to_title()
			else:
				st = St.PLAY
				start_dialog("helm_1")
				if from == "pause":
					st = St.PLAY
				_open_pause(St.PLAY if from == "pause" else St.DIALOG)
			var home := st
			fx_phase = 0
			confirm.clear()
			menu_i = i
			await pad(JOY_BUTTON_A, 0)
			var opened := st
			var asked := not confirm.is_empty()
			ok(opened != home or asked, "%s: \"%s\" does something" % [from, rows[i]])
			# in as far as it goes, down the first thing that opens
			for deep in 2:
				if st in [St.MENU, St.OPTIONS] and confirm.is_empty():
					await pad(JOY_BUTTON_DPAD_DOWN, 0)
					await pad(JOY_BUTTON_A, 0)
			var tries := 0
			while (st != home or not confirm.is_empty()) and tries < 8:
				tries += 1
				await pad(JOY_BUTTON_B, 0)
				await frames(4)
			ok(st == home and confirm.is_empty(), "%s: B comes back out of \"%s\" (%d)" % [from, rows[i], st])
			ok(menu_i == i, "%s: and is still pointing at \"%s\" (%d)" % [from, rows[i], menu_i])
	# The button and the row that says so go back to the same place.
	_to_title()
	_open_extras()
	menu_items.insert(1, ["Replay a chapter", Callable(self, "_open_chapters")])
	_open_chapters()
	await pad(JOY_BUTTON_B, 0)
	ok(st == St.MENU and menu_title == "Extras", "B on the list of chapters goes back to Extras")
	await pad(JOY_BUTTON_B, 0)
	ok(st == St.TITLE, "and then to the title")
	# Long pages go all the way down.
	_open_log(St.PAUSE)
	for i in 400:
		log_scroll = mini(maxi(0, dlog.size() - 1), log_scroll + 1)
	await frames(2)
	ok(log_scroll == dlog.size() - 1, "the log goes back to its first line")
	st = St.PLAY

# Every row in Settings changes what it says it does, and is remembered.
func settings() -> void:
	_open_options(St.TITLE)
	for page in SET_PAGES.size():
		set_page = page
		var rows := _set_rows()
		for i in rows.size():
			var key: String = rows[i][0]
			if key.begins_with("@") or key == "win":
				continue
			opt_i = i
			var before := _c(key)
			await pad(JOY_BUTTON_DPAD_RIGHT, 0)
			var now := _c(key)
			if now == before:
				await pad(JOY_BUTTON_DPAD_LEFT, 0)
				now = _c(key)
			ok(now != before, "%s can be changed" % rows[i][1])
			var kept = JSON.parse_string(FileAccess.get_file_as_string("user://envoy_settings.json"))
			ok(kept is Dictionary and int(kept.get(key, -1)) == now, "and is remembered")
			cfg[key] = before
			_apply_cfg()
	st = St.TITLE
