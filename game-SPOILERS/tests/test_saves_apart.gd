extends SceneTree
# Two people on one Deck: what one of them has seen stays out of the other's way.
# godot --headless --path game-SPOILERS --script res://tests/test_saves_apart.gd
const Game = preload("res://main.gd")
var checks := 0
var failures := 0
var g: Node
const SAVES := [0, 1, 2, 3, 4]

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL: " + label)

func _write(path: String, d: Dictionary) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()

func _fresh() -> void:
	if g != null:
		g.queue_free()
		await process_frame
	g = Game.new()
	root.add_child(g)
	g.set_process(false)
	g.sim_mode = false

func _press_slot(i: int) -> void:
	g._refresh_saves()
	g.saves_i = i
	g.st = Game.St.SAVES
	g.fx_phase = 0
	g.virt = ["ok"]
	g._u_saves()

func run() -> void:
	# As 1.24 left it: two games being played, and one gallery between them.
	await _fresh()
	for i in 2:
		g._set_slot(i)
		g._new_state()
		g.pname = ["Everett", "Megan"][i]
		g.S["intro_pending"] = false
		check(g._save(), "Saved %d" % i)
	for i in [1, 2, 3, 4]:
		DirAccess.remove_absolute(g._gal_path(i))
	DirAccess.remove_absolute(Game.GAL_APART)
	_write(Game.GALLERY_FILE, { "scenes": ["campus_dawn", "string"], "music": ["title"], "seen": ["s:string"] })
	await _fresh()
	for i in 2:
		g._set_slot(i)
		check(g.gal["scenes"].has("campus_dawn") and g.gal["scenes"].has("string") and g.gal["seen"].has("s:string") and not g.gal["scenes"].has("ceremony"), "Both keep what they could see: %d" % i)
	# A new game in the first save, before anyone else's has been opened, leaves theirs alone.
	for i in SAVES:
		g._delete_slot(i)
		for ext in ["", ".bak"]:
			DirAccess.remove_absolute(g._gal_path(i) + ext)
	for i in [1, 2]:
		g._set_slot(i)
		g._new_state()
		g.S["intro_pending"] = false
		check(g._save(), "Saved %d again" % i)
	for i in SAVES:
		DirAccess.remove_absolute(g._gal_path(i))
	DirAccess.remove_absolute(Game.GAL_APART)
	_write(Game.GALLERY_FILE, { "scenes": ["campus_dawn", "string"], "music": ["title"], "seen": ["s:string"] })
	await _fresh()
	g._set_slot(0)
	g.ngp_on = false
	g._begin_character()
	check(not g.gal["scenes"].has("string"), "The new game starts with a bare wall")
	for i in [1, 2]:
		g._set_slot(i)
		check(g.gal["scenes"].has("string"), "Save %d still has its pictures" % (i + 1))
	# A game brought in from somewhere else brings its own pictures, or none.
	var dest: String = g._docs_dir().path_join("envoy-save-%d.json")
	g.saves_mode = "export"
	g._refresh_saves()
	_press_slot(1)
	check(g._read_json(dest % 2) != null and g._read_json(dest % 2).has("gallery"), "The pictures go out with the save")
	DirAccess.copy_absolute(dest % 2, dest % 4)
	var plain: Dictionary = g._read_json(dest % 2)
	plain.erase("gallery")
	_write(dest % 5, plain)
	g.saves_mode = "import"
	for i in [3, 4]:
		_press_slot(i)
		check(g.saves_info[i]["ok"], "Imported %d" % i)
		g._set_slot(i)
		check(g.gal["scenes"].has("string") == (i == 3), "Its own pictures, or none: %d" % i)
		check(g._load() and not g._read_json(g._slot_path(i)).has("gallery"), "It plays, and the pictures aren't left in it")
		DirAccess.remove_absolute(dest % (i + 1))
		g._delete_slot(i)
	DirAccess.remove_absolute(dest % 2)
	g._delete_slot(2)
	for i in SAVES:
		DirAccess.remove_absolute(g._gal_path(i) + ".bak")
	_write(g._gal_path(0), { "scenes": ["campus_dawn", "string"], "music": ["title"], "seen": ["s:string"] })
	g.gal_slot = -1
	g._set_slot(1)
	g._load_gallery()
	# A gallery that 1.25.0 emptied is put back from what the save shows was seen, and no more.
	var told := ""
	for id in g.nodes:
		if g.nodes[id].has("ch") and str(g.nodes[id].get("bg", "")) != "" and not id.begins_with("_"):
			told = id
			break
	g._set_slot(3)
	g._new_state()
	g.S["intro_pending"] = false
	g.S["ak"] = { g._line_key(told, g.nodes[told]["ch"][0]): 1 }
	check(g._save(), "Saved one to mend")
	_write(g._gal_path(3), { "scenes": [], "music": [], "seen": [] })
	DirAccess.remove_absolute(g._gal_path(3) + ".bak")
	DirAccess.remove_absolute(Game.GAL_APART)
	await _fresh()
	g._set_slot(3)
	var pic: String = g._scene_name(str(g.nodes[told]["bg"]))
	check(g.gal["scenes"].has(pic) and not g._gal_new("s:" + pic), "The picture is back: " + pic)
	check(g.gal["scenes"].size() < 9 and not g.gal["scenes"].has("the_vote"), "Nothing that hasn't been seen: " + str(g.gal["scenes"]))
	check(g.gal["music"].has("title"), "And the tune")
	g._delete_slot(3)
	DirAccess.remove_absolute(g._gal_path(3))
	DirAccess.remove_absolute(g._gal_path(3) + ".bak")
	g._set_slot(1)
	# From here on each has their own.
	g._gal_add("scenes", "ceremony")
	if not g.gal["scenes"].has("ceremony"):
		g.gal["scenes"].append("ceremony")
		g.gal_dirty = true
	g._save_gallery()
	g._set_slot(0)
	check(not g.gal["scenes"].has("ceremony"), "What Megan sees isn't in Everett's")
	g._set_slot(1)
	check(g.gal["scenes"].has("ceremony"), "It's in Megan's")
	# A new game in an empty save.
	g._set_slot(2)
	check(g.gal["scenes"].is_empty() or not g.has_save, "Nothing for a save that isn't there")
	g._new_state()
	g.pname = "New"
	g.ngp_on = false
	g._begin_character()
	check(g.gal["scenes"].size() <= 1, "A new Ambassador has seen nothing: " + str(g.gal["scenes"]))
	g._set_slot(0)
	g._set_slot(2)
	check(g.gal["scenes"].size() <= 1, "And still hasn't after a look at the others")
	# Copying a save takes its pictures along.
	check(g._copy_slot(1, 3), "Copied")
	g._set_slot(3)
	check(g.gal["scenes"].has("ceremony"), "The copy has the pictures")
	# Starting again in one's own save keeps them, and so does carrying the Codex over.
	g._set_slot(1)
	g._begin_character()
	check(g.gal["scenes"].has("ceremony"), "Starting again doesn't empty the wall")
	g._set_slot(4)
	g.ngp_on = true
	g.ngp_slot = 1
	g._begin_character()
	check(g.gal["scenes"].has("ceremony"), "New Game Plus brings them")
	# The first page of the journey counts its own chapter.
	g._new_state()
	for id in g.jdata:
		g.S["j"].append(id)
	for ln in Game.Story.ending(g.S)["lines"]:
		if str(ln).begins_with("Codex entries"):
			var n := str(ln).trim_prefix("Codex entries: ").split(" of ")
			check(int(n[0]) == int(n[1]), "No more found than there are: " + str(ln))
	# Either stick.
	for a in [["left", JOY_AXIS_RIGHT_X, -1.0], ["right", JOY_AXIS_RIGHT_X, 1.0], ["up", JOY_AXIS_RIGHT_Y, -1.0], ["down", JOY_AXIS_RIGHT_Y, 1.0]]:
		var ev := InputEventJoypadMotion.new()
		ev.axis = a[1]
		ev.axis_value = a[2]
		check(InputMap.event_is_action(ev, a[0]), "The right stick goes " + a[0])
	# What it's about, after a while away.
	for id in g.mdata:
		var about: String = g._first_sentence(str(g.mdata[id].get("text", "")))
		check(about.length() > 10 and about.length() < 260, "Can be said in a sentence: %s: %s" % [id, about])
		check(about.count(" '") + int(about.begins_with("'")) <= about.count("' ") + about.count("',") + int(about.ends_with("'")), "Doesn't stop half way through what somebody said: %s: %s" % [id, about])
	# What can't be undone is marked, however far along the line it's settled.
	g._new_state()
	var gaps := []
	for id in g.nodes:
		for c in g.nodes[id].get("ch", []):
			if not c.has("last") and g._settles(str(c.get("to", ""))) and not g._major(c):
				gaps.append(id)
	check(gaps.is_empty(), "Marked: " + str(gaps))
	g.S["k_asha_yes"] = true
	for c in g.nodes["k_decide"]["ch"]:
		if c.get("to") == "k_o_read":
			check(g._major(c), "It asks first when she has agreed")
			g.S.erase("k_asha_yes")
			check(not g._major(c), "Without her, the question that follows does the asking")
	print("%d checks, failures=%d" % [checks, failures])
	await preload("res://tests/audio_cleanup.gd").finish(g)
	quit(1 if failures else 0)
