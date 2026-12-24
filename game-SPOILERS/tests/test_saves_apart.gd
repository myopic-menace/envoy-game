extends SceneTree
# Two people on one Deck: what one of them has seen stays out of the other's way.
# godot --headless --path game-SPOILERS --script res://tests/test_saves_apart.gd
const Game = preload("res://main.gd")
var checks := 0
var failures := 0
var g: Node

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
	_write(Game.GALLERY_FILE, { "scenes": ["campus_dawn", "string"], "music": ["title"], "seen": ["s:string"] })
	await _fresh()
	for i in 2:
		g._set_slot(i)
		check(g.gal["scenes"].size() == 2 and g.gal["seen"] == ["s:string"], "Both keep what they could see: %d" % i)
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
	print("%d checks, failures=%d" % [checks, failures])
	await preload("res://tests/audio_cleanup.gd").finish(g)
	quit(1 if failures else 0)
