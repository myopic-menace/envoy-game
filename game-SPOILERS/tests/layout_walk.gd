extends "res://main.gd"
# Stands in front of every screen there is, every line anybody can say, and every small
# game, in both sizes of text and both reading fonts, while tests/ink.gd watches where
# the words land. Run it with tools/check_layout.py; on its own it sees nothing.

const Player = preload("res://tests/small_player.gd")
const LONG := "Maximiliana Q" # as long as a name can be, near enough
var part := 0
var parts := 1
var drawn := 0
var bench = preload("res://tests/ink.gd")

func _ready() -> void:
	super._ready()
	part = int(OS.get_environment("ENVOY_PART"))
	parts = maxi(1, int(OS.get_environment("ENVOY_PARTS")))
	bench.main = self
	_walk.call_deferred()

func _process(_d: float) -> void:
	pass # nothing moves until it's told to

func mine(n: int) -> bool:
	return n % parts == part

func see(how_many := 1) -> void:
	for i in how_many:
		drawn += 1
		ui.self_modulate = Color.WHITE
		ui.position = Vector2.ZERO
		ui.queue_redraw()
		await get_tree().process_frame

func fresh() -> void:
	_new_state()
	pname = LONG
	S["name"] = LONG
	S["has_quill"] = true
	fx_phase = 0
	ingame = true
	toasts.clear()
	confirm.clear()

func _walk() -> void:
	for i in 5: # whatever the opening had left to draw
		await get_tree().process_frame
	bench.pages.clear()
	for how in [[0, 0], [1, 0], [0, 1], [1, 1]]:
		cfg["tsize"] = how[0]
		cfg["font"] = how[1]
		_apply_cfg()
		if mine(0):
			await menus()
			await people()
		if mine(1):
			await places()
			await codex()
		await endings()
		await games()
		await talk()
	bench._read_all()
	print("WALK DONE %d screens, %d words" % [drawn, bench.looked])
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()

# ---- every line there is -------------------------------------------------------
func talk() -> void:
	var ids: Array = nodes.keys()
	fresh()
	_set_map("ship", 12.0, 10.0, "d")
	for n in ids.size():
		var id: String = ids[n]
		var nd: Dictionary = nodes[id]
		if not mine(n) or not nd.has("t") or id.begins_with("_"):
			continue
		st = St.DIALOG
		dnode = nd
		dnode_id = id
		dmode = "text"
		dpages = []
		for pg in (nd["t"] if nd["t"] is Array else [nd["t"]]):
			dpages.append(Story.fmt(pg, S))
		for k in dpages.size():
			dpage = k
			_find_terms(dpages[k])
			dchars = dpages[k].length()
			await see()
		if nd.has("ch"):
			dchoices = nd["ch"]
			dmode = "choice"
			choice_t = 0.0
			for k in dchoices.size(): # the list moves on as you go down it
				dsel = k
				await see()
			if not _star_mode() and dlg_gap < 0.0:
				print("FAIL the answers cover what was said: %s, by %d" % [id, int(-dlg_gap)])

# ---- the cards that open and close a place, and the page that adds it up ---------------
# How each one reads depends on what was done there, so a good many ways are tried.
func endings() -> void:
	var said := { }
	for id in nodes:
		for s in _sets(nodes[id]):
			var at: int = s.find("=")
			var k: String = s.left(at) if at > 0 else s
			if k.contains(":") or k.contains("+"):
				continue
			var v = s.substr(at + 1) if at > 0 else "true"
			if not said.has(k):
				said[k] = []
			if not said[k].has(v):
				said[k].append(v)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var seen := { }
	if mine(0):
		fresh()
		for t in Story.INTRO:
			await card(["sys", t[0], t[1]])
	for n in WORLD_ORDER.size() + 1:
		if not mine(n):
			continue
		for go in 60:
			fresh()
			for k in said:
				if rng.randf() < 0.55:
					var v: String = said[k][rng.randi() % said[k].size()]
					S[k] = true if v == "true" else (false if v == "false" else (int(v) if v.is_valid_int() else v))
			S["name"] = LONG
			end_world = WORLD_ORDER[n] if n < WORLD_ORDER.size() else ""
			end_info = Story.world_ending(end_world, S) if end_world != "" else Story.ending(S)
			for cc in end_info["cards"]:
				if not seen.has(cc[1]):
					seen[cc[1]] = true
					await card(cc)
			st = St.SUMMARY
			await see()

func card(cc: Array) -> void:
	st = St.CARDS
	cards = [cc]
	card_i = 0
	card_in = 1.0
	card_chars = 9999
	await see()

func _sets(n: Dictionary) -> Array:
	var out: Array = n.get("set", []).duplicate()
	for c in n.get("ch", []):
		out.append_array(c.get("set", []))
	return out

# ---- every small game, its card, and a little of each ----------------------------
func games() -> void:
	var all: Array = mini.INTRO.keys().filter(func (k): return not k in ["push", "shoals_mags"]) # what the shoals is called elsewhere
	for k in Story.Improved.GAMES:
		all.append(k + "+")
	for k in ["pilot>kc_1b", "pilot>kc_2b", "pilot>kc_3b", "translate>ns_1b", "song2>ns_2b", "vault>ns_3b", "shoals>ro_wy_fly", "walk>wn_done"]:
		all.append(k) # not the first time round
	for n in all.size():
		if not mine(n):
			continue
		fresh()
		seed(4)
		st = St.MINI
		mini_next = all[n].get_slice(">", 1) if ">" in all[n] else "den"
		S["pl_shoals"] = true
		mini.start(all[n].get_slice(">", 0), self)
		await see()
		_open_pause(St.MINI) # and asked for again in the middle of it
		how_on = true
		await see()
		how_on = false
		st = St.MINI
		mini.phase = "play"
		var hands := Player.new()
		if mini.kind.ends_with("debate"):
			await answers()
		elif mini.has_method("_u_" + mini.kind) and mini.INTRO.has(mini.kind) and mini.kind in ["translate", "song1", "song2", "lumen", "vault"]:
			for i in mini.tp.size(): # each of them got wrong, as well as right
				mini.q_i = i
				mini._q_new()
				for w in 3:
					mini._q_wrong()
					mini.q_out = range(w + 1)
					await see()
				mini._q_new()
				mini._q_right()
				await see()
			mini._s_translate()
		for i in 1500:
			var w: Array = hands.want(mini)
			var s: Vector2 = w[0]
			for a in [["left", -s.x], ["right", s.x], ["up", -s.y], ["down", s.y]]:
				if a[1] > 0.05:
					Input.action_press(a[0], a[1])
				else:
					Input.action_release(a[0])
			for b in ["left", "right", "up", "down"]:
				if w[3] == b and i % 12 < 3:
					Input.action_press(b)
			for b in ["ok", "back", "codex", "tabl", "tabr"]:
				if InputMap.has_action(b):
					if (b == "ok" and w[1]) or (w[3] == b and i % 12 < 3):
						Input.action_press(b)
					else:
						Input.action_release(b)
			mini.update(1.0 / 60.0)
			if mini.done:
				break
			if i % 6 == 0:
				await see()
			else:
				await get_tree().process_frame
		for a in ["left", "right", "up", "down", "ok", "back", "codex", "tabl", "tabr"]:
			if InputMap.has_action(a):
				Input.action_release(a)
		if mini.done and mini.summary != "":
			st = St.DIALOG
			dnode = { "who": "sys", "t": mini.summary }
			dnode_id = "_mg " + mini.kind
			dpages = [mini.summary]
			dpage = 0
			dmode = "text"
			dchars = 999
			await see()

# Every answer in a debate, and what the floor makes of it.
func answers() -> void:
	mini._s_debate()
	for n in mini.dr.size():
		for o in mini.dr[n][1]:
			mini.d_round = n
			mini.d_reply = o[3]
			mini.d_last = o[1]
			mini.room_line = mini.Again.room_line(mini.kind, mini.dr, n, o)
			var was: int = mini._room_count()
			mini.d_ground = o[1] * 2
			mini._room_moves(was)
			await see()
			for p in mini.room:
				p[1] = p[2]
			await see()
	mini._s_debate()

# ---- every menu, with every kind of button named on it ------------------------------
func menus() -> void:
	fresh()
	var full := []
	for i in SLOTS:
		full.append({ "ok": true, "name": LONG, "her": i % 2 == 0, "place": "A place with a rather long name to it", "done": true, "pt": 3599999.0, "when": 1798000000, "snaps": [] })
	for hands in [["pad", 0], ["pad", 1], ["pad", 2], ["keys", 0]]:
		kb_mode = hands[0] == "keys"
		cfg["glyph"] = hands[1]
		st = St.TITLE
		saves_info = full
		for i in _title_items().size():
			menu_i = i
			await see()
		for mode in ["load", "new", "copy", "chapter", "export", "import"]:
			saves_mode = mode
			for some in [full, full.map(func (_x): return { "ok": false })]:
				saves_info = some
				st = St.SAVES
				await see()
		saves_info = full
		_open_options(St.TITLE)
		for page in SET_PAGES.size():
			set_page = page
			for i in _set_rows().size():
				opt_i = i
				await see()
		_open_info("How to play", _howto(), St.MENU, _howto)
		await see()
		_open_info("Controls", _controls(), St.MENU, _controls)
		await see()
		_open_info("Credits", _credits(), St.MENU)
		await see()
		_open_extras()
		saves_info = full
		await see()
		_open_chapters()
		await see()
		mini.start("hats", self)
		for back in [St.PLAY, St.MINI, St.DIALOG]:
			pause_back = back
			st = St.PAUSE
			for i in _pause_items().size():
				menu_i = i
				await see()
		_open_notes()
		for i in menu_items.size():
			menu_sel = i
			await see()
		for k in NOTE_KINDS:
			_jot_start(k)
			await see()
			jot_text = "A few words that somebody has put in with a keyboard, going on for quite some time about a chair that was not where they left it"
			await see()
		pause_back = St.PLAY
		_open_report()
		await see()
		binds.open()
		st = St.BINDS
		for i in binds.rows().size():
			binds.sel = i
			await see()
		st = St.TITLE
		for q in ["Delete Save 5 (%s)? This cannot be undone." % LONG, "New Game Plus: start with the Codex that Ambassador %s filled in? It gives the whole story away. Choose No if this is your first time." % LONG, "This is a choice that lasts.\n\n\"%s\"" % "Something long enough to need a second line, and then a little more after that, to be sure."]:
			_ask(q, func (): pass)
			await see()
		confirm.clear()
	kb_mode = false
	cfg["glyph"] = 0
	for tab in 2:
		_open_gallery()
		gal_tab = tab
		var labels: Dictionary = Story.Gallery.SCENES if tab == 0 else Story.Gallery.MUSIC
		gal = { "scenes": Story.Gallery.SCENES.keys(), "music": Story.Gallery.MUSIC.keys() }
		for i in _gal_list().size():
			gal_i = i
			await see()
			if tab == 0:
				gal_view = true
				await see()
				gal_view = false
		if labels.is_empty():
			print("FAIL nothing in the gallery")
	gal = { "scenes": [], "music": [] }

# ---- making somebody ---------------------------------------------------------------
func people() -> void:
	fresh()
	for again in [false, true]:
		create_return = again
		st = St.CREATE
		for i in _create_rows().size():
			create_row = i
			for k in TRACKS.size():
				look["track"] = k
				await see()
		look["track"] = 0
		_start_name()
		for at in [Vector2i(0, 0), Vector2i(3, 2)]:
			name_cur = at
			await see()
		name_edit = false
	create_return = false

# ---- every place, every thing there is to do in it, and the maps ---------------------
func places() -> void:
	for id in maps:
		fresh()
		_set_map(id, float(maps[id].get("w", 20)) / 2.0, float(maps[id].get("h", 14)) / 2.0, "d")
		st = St.PLAY
		banner_t = 2.0
		await see()
		_open_map()
		await see()
		map_exits_tab = true
		await see()
		st = St.JOURNEY
		for tab in 3:
			jr_tab = tab
			await see()
	fresh()
	_set_map("ship", 12.0, 10.0, "d")
	for id in mdata:
		S["m"] = { id: 0 }
		S["pin"] = id
		st = St.PLAY
		await see()
		pause_back = St.PLAY
		st = St.PAUSE
		await see()

# ---- the Codex, all of it --------------------------------------------------------------
func codex() -> void:
	fresh()
	for id in jdata:
		if not S["j"].has(id):
			S["j"].append(id)
	for id in mdata:
		S["m"][id] = hash(id) % 3
	st = St.CODEX
	for tab in TABS.size():
		tab_i = tab
		var list := _codex_list()
		for i in list.size():
			j_sel = i
			for pg in _cx_pages(list[i]).size():
				cx_page = pg
				await see()
