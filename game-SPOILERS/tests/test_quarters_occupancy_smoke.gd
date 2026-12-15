extends SceneTree

const Game = preload("res://main.gd")
var g: Game
var failures := 0
var checks := 0

class Probe extends Node2D:
	var game: Node
	var hits := 0
	func _draw() -> void:
		game.draw_world(self)
		hits += 1

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func run() -> void:
	g = Game.new()
	root.add_child(g)
	g.set_process(false)
	var c := Probe.new()
	c.game = g
	root.add_child(c)
	g._new_state()
	g._set_map("dquart", 12.0, 14.2, "u")
	g.st = Game.St.PLAY
	check(not g._quarters_occupied(), "Missing flag: old save stays empty.")
	check(g._leaf("emr_bunks") == "mr_bk_a", "Missing flag: empty description.")
	c.queue_redraw()
	await process_frame
	await process_frame
	check(c.hits > 0 and not g.tex.has("spr/d_quarters_resting.png"), "Empty room does not draw or load the overlay.")
	g.S["mr_rescued"] = false
	check(not g._quarters_occupied(), "False flag: empty.")
	g.S["mr_rescued"] = true
	check(g._quarters_occupied() and g._leaf("emr_bunks") == "mr_bk_b", "Rescued state: art and text share the flag.")
	c.queue_redraw()
	await process_frame
	await process_frame
	check(g.tex.has("spr/d_quarters_resting.png"), "Occupied room drew the new overlay through the renderer.")
	var art: Texture2D = g.tex.get("spr/d_quarters_resting.png")
	check(art != null and art.get_size() == Vector2(176, 108), "Expected source size loaded.")
	check(str(g.nodes["mr_bk_b"]["t"]).begins_with("The bunks. Two people") and str(g.nodes["mr_bk_b"]["t"]).contains("other four"), "Examined bunks entry accounts for two visible people and four others.")
	g._set_map("ship", 12.0, 12.0, "d")
	check(not g._quarters_occupied(), "Effect does not follow the player to another map.")
	g._set_map("dquart", 12.0, 14.2, "u")
	check(g._quarters_occupied(), "State-aware artwork survives leaving and re-entering.")
	print("QUARTERS OCCUPANCY checks=%d failures=%d" % [checks, failures])
	await preload("res://tests/audio_cleanup.gd").finish(g)
	quit(1 if failures else 0)
