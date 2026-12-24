extends SceneTree
# What came of the big worlds, on the last page: every outcome has a line of its own, the
# cards fit, and an answer that settles a world always asks first.
# godot --headless --path game-SPOILERS --script res://tests/test_kept.gd
const Game = preload("res://main.gd")
const Kept = preload("res://story_kept.gd")
const OUT := {
	"sedge": ["dry", "flood", "machine", "shared", "meridian"], "oum": ["hood", "own", "hood_half", "dark", "gift", "wrong", "kesh"],
	"halcyon": ["duet", "bridge", "silence"], "gala": ["rules", "own", "champion", "lease", "lost"],
	"verdance": ["recognised", "stay", "cleared"], "kiln": ["names", "reading", "alone", "year", "assembly", "exodus", "sealed"],
}
var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL: " + label)

func _ask(g: Node, id: String, starts: String) -> bool:
	for c in g.nodes[id]["ch"]:
		if str(c["t"]).begins_with(starts):
			return g._major(c)
	check(false, "%s has no '%s'" % [id, starts])
	return false

func run() -> void:
	var g := Game.new()
	root.add_child(g)
	g.set_process(false)
	g.sim_mode = false
	g._new_state()
	var said := { }
	for w in OUT:
		for o in OUT[w]:
			for extra in [{ }, { "sedge_joint": true }, { "h_silence": "asked" }, { "vd_shaky": true }, { "src_back": true, "reg": "none" }]:
				var s: Dictionary = { w: o, w + "_done": true }
				s.merge(extra)
				var c: Array = Kept.cards(s)
				check(c.size() == 1, "One card for %s %s" % [w, o])
				var key := "%s %s" % [w, o]
				if extra.is_empty():
					check(not said.has(c[0][1]), "A line of its own: " + key)
					said[c[0][1]] = key
				check(ResourceLoader.exists("res://hd/scene/%s.jpg" % c[0][2]), "A picture for it: %s, %s" % [key, c[0][2]])
	for i in 300:
		seed(i)
		var s2: Dictionary = { "oath": ["listen", "harm", "free", ""][i % 4], "ea_over_own": i % 3 == 0 }
		for w in OUT:
			if randi() % 5 > 0:
				s2[w] = OUT[w][randi() % OUT[w].size()]
				s2[w + "_done"] = true
		for c in Kept.cards(s2):
			check(str(c[1]).length() <= 345, "Fits its card: " + str(c[1]).left(60))
	# The star map
	for n in 7:
		var s3 := { "worlds": n }
		for i in n:
			s3[Kept.BIG[i] + "_done"] = true
		for after in [[], ["earth_done"], ["earth_done", "tessera_done"]]:
			for a in after:
				s3[a] = true
			check(Kept.star_big(s3).begins_with("The star map."), "The star map has something to say")
	# With all six answered, each trip after that finds something else on it.
	var s5 := { "worlds": 6 }
	for w in Kept.BIG:
		s5[w + "_done"] = true
	var seen := []
	for w in ["", "tycho_done", "brink_done", "ember_done"]:
		if w != "":
			s5[w] = true
		check(Kept.star_big(s5) == Kept.star_big(s5) and not seen.has(Kept.star_big(s5)), "The star map doesn't repeat itself")
		seen.append(Kept.star_big(s5))
	for n in Kept.SMALL.size() + 1:
		var s4 := { }
		for i in n:
			s4[Kept.SMALL[i] + "_done"] = true
		check(Kept.star_small(s4).length() > 40, "So do the smaller lights")
	# Asked first
	for q in [["council_2", "Hathe is right"], ["council_2", "Lume is right"], ["council_2", "Neither city"], ["u_c_what", "Take the lamps"], ["h_council_q", "Sing back"], ["h_council_q", "Buy the baffles"],
			["vd_ru_yes", "They teach"], ["g_ti_lease", "Sign"], ["mx_sale_2", "Say nothing"], ["mx_sale_2", "I bid"], ["bk_to_hub", "Then I'll respect"], ["em_do_hub", "Earth's"], ["mr_ma_hold", "I saw six"], ["u_council_q", "Runoff"]]:
		check(_ask(g, q[0], q[1]), "Asks first: %s, %s" % q)
	check(not _ask(g, "council_2", "The river is a machine"), "Telling them everything isn't the end of it")
	# What Quill already knows, Quill says.
	g.S["u_test"] = true
	g.S["u_obs_lamps"] = true
	check(not _ask(g, "u_council_q", "Runoff"), "There's somebody to object, so it doesn't ask yet")
	for w in ["salt", "song"]:
		check(g._leaf("u_c_" + w) == "u_c_%s_t" % w, "Quill speaks up about the cloth: " + w)
	g.S["src_back"] = true
	g.S["reg"] = "none"
	for o in ["dry", "flood"]:
		check(g._leaf("c_say_" + o) == "c_hid_" + o, "Quill speaks up about the door: " + o)
	print("%d checks, failures=%d" % [checks, failures])
	await preload("res://tests/audio_cleanup.gd").finish(g)
	quit(1 if failures else 0)
