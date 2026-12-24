extends SceneTree
# godot --headless --path game-SPOILERS --script res://tests/test_codex_artifacts.gd
const Game = preload("res://main.gd")
class CodexProbe extends Node2D:
	var game
	var frames := 0
	func _draw() -> void:
		game._d_codex(self)
		frames += 1
var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func run() -> void:
	var g := Game.new()
	root.add_child(g)
	g.set_process(false)
	g.sim_mode = true
	g._new_state()
	g.tab_i = Game.TABS.find("Artifacts")
	check(g._codex_list().is_empty(), "New journal shows no undiscovered artifacts")
	var ids: Array = []
	for id in g.jdata:
		if g.jdata[id].get("cat") == "Artifacts":
			ids.append(id)
	check(ids.size() == 9, "All nine authored artifact IDs are covered")
	g.S["j"] = [ids[0]]
	check(g._codex_list().size() == 1, "Only the artifact that was recorded appears")
	g.S["j"] = ids
	var list := g._codex_list()
	check(list.size() == ids.size(), "Recorded artifacts all present")
	var gallery_before := g.gal.duplicate(true)
	var probe := CodexProbe.new()
	probe.game = g
	root.add_child(probe)
	g.st = Game.St.CODEX
	g.codex_back = Game.St.PLAY
	for i in list.size():
		var e: Dictionary = list[i]
		var layout: Dictionary = g._cx_layout(e)
		var art: Array = layout["art"]
		check(layout["kind"] == "artifact" and art.size() == 2 and art[1] is Texture2D and art[1].get_width() > 4, "Artifact resolves to real art: " + e["id"])
		check(layout["top"] == 162.0 and layout["first"] == 162.0, "Same framed detail spacing as Contacts/Species")
		for size in [0, 1]:
			g.cfg["tsize"] = size
			var pages: Array = g._cx_pages(e)
			check(" ".join(pages) == e["text"], "No artifact text lost across pages")
			for page in pages:
				check(g._rich(null, Vector2.ZERO, 320.0, page, 0, g._rsize(15), Game.C_TEXT) <= Game.CX_BOTTOM - 162.0, "Text stays inside the panel")
			g.cx_page = pages.size() - 1
			g.j_sel = i
			var before := probe.frames
			probe.queue_redraw()
			await process_frame
			await process_frame
			check(probe.frames > before, "Selected artifact detail draws at this text size")
	check(g.gal == gallery_before, "Reading artifact art does not unlock cinematic gallery entries")
	for id in ["sp_ilu", "p_ines"]:
		var d: Dictionary = g.jdata[id]
		var control := {"id":id, "title":d["title"], "text":d["text"], "sub":d["world"]}
		check(g._cx_layout(control)["kind"] == "face", "Species/contact portrait remains unchanged")
	var unknown := {"id":"synthetic_no_art", "title":"Unillustrated fixture", "text":"A record without art.", "sub":""}
	check(g._cx_layout(unknown)["kind"] == "" and g._cx_layout(unknown)["first"] == 114.0, "Unknown art still falls back to the complete text layout")
	g.virt.append("back")
	g._u_codex()
	check(g.st == Game.St.PLAY, "Back returns to play")
	# A page doesn't know more than you do, and gets longer when you find something out.
	for id in g.jdata:
		var d: Dictionary = g.jdata[id]
		if not d.has("more"):
			continue
		g.S = {"j": [id], id: true, "m": {}}
		check(g._page_text(d) == d["text"], "Nothing's given away at first: " + id)
		for m in d["more"]:
			var flag := str(m[0]).split(" ")[0]
			check(not flag.contains("=") and g._cond(m[0]) == false, "It waits for something: " + id)
			g.S[flag] = true
			check(g._page_text(d).ends_with(m[1]), "And then it's written down: " + id)
	print("CODEX ARTIFACTS: %d checks, %d failed" % [checks, failures])
	await preload("res://tests/audio_cleanup.gd").finish(g)
	quit(0 if failures == 0 else 1)
