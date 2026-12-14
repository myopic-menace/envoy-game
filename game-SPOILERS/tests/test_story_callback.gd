extends SceneTree
# Run with a fresh XDG data/config/cache directory and ENVOY_TEST=1.
const Game = preload("res://main.gd")
var g: Game
var checks := 0
var failures := 0

func _initialize() -> void:
	var sandbox := OS.get_environment("ENVOY_CALLBACK_ROOT")
	if sandbox.is_empty() or not OS.get_user_data_dir().begins_with(sandbox + "/") or OS.get_environment("ENVOY_TEST") != "1":
		push_error("Use a disposable XDG profile rooted at ENVOY_CALLBACK_ROOT and set ENVOY_TEST=1.")
		quit(1)
		return
	_run.call_deferred()

func check(condition: bool, name: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(name)

func press_ok() -> void:
	g.virt.append("ok")
	g._u_dialog(0.5)
	g.virt.erase("ok")

func show_choices() -> void:
	for i in 40:
		if g.st != Game.St.DIALOG or g.dmode == "choice":
			return
		press_ok()

func choose(index: int) -> void:
	show_choices()
	if g.st != Game.St.DIALOG or g.dmode != "choice" or index >= g.dchoices.size():
		check(false, "Expected a selectable dialogue choice")
		return
	g.dsel = index
	press_ok()

func close_line() -> void:
	for i in 40:
		if g.st != Game.St.DIALOG:
			return
		press_ok()

func speak() -> void:
	g._set_map("ante", 12, 13.6, "u")
	g.st = Game.St.PLAY
	for a in g.actors:
		if a["e"].get("id", "") == "thessaly":
			g.ppos = a["pos"] + Vector2(0, 12)
			g.virt.append("ok")
			g._u_play(0.016)
			return

func can_recommend() -> bool:
	return g._choices(g.nodes["ea_fl_rec"]).any(func(c): return c.get("set", []).has("ea_rec=protocol"))

func _case(prior: String, accept: bool) -> void:
	g._new_state()
	if prior != "":
		g.start_dialog("cs_th_3")
		choose(["yes", "no", "later"].find(prior))
		close_line()
		check(g.S.get("protocol") == prior, "Actual first choice records " + prior)
	else:
		g.S["thessaly"] = "wary" # Synthetic compatibility case with no recorded proposal.
	g.S["loc"] = "earth"
	check(can_recommend() == (prior == "yes"), "Recommendation eligibility before follow-up")
	speak()
	var branch := {"yes":"ea_th_yes", "no":"ea_th_reopen", "later":"ea_th_ask", "":"ea_th_first"}
	check(g.st == Game.St.DIALOG and g.dnode_id == branch[prior], "Resolved the right greeting for prior state: " + prior)
	check(("I said that I would ask again" in " ".join(g.dpages)) == (prior == "later"), "Only deferral remembers a promise")
	show_choices()
	if prior == "":
		check(g.dchoices.size() == 2 and g.dchoices[1]["t"] == "No.", "First-time refusal is neutral")
	choose(0 if accept else 1)
	close_line()
	check(g.S.get("ea_th_done", false), "Follow-up is marked done")
	check(g.S.get("ea_th_stand", false) == accept, "Support at the next scene follows the selected choice")
	var expected := "yes" if prior == "yes" or accept else prior
	check(g.S.get("protocol", "") == expected and (prior != "" or accept or not g.S.has("protocol")), "Prior refusal or absence is not rewritten")
	check(can_recommend() == (expected == "yes"), "Recommendation still requires acceptance")
	speak()
	check(g.dnode_id == "ea_th_again" and g._choices(g.dnode).is_empty(), "Repeat interaction does not reopen the decision")
	close_line()

func _run() -> void:
	g = Game.new()
	root.add_child(g)
	g.set_process(false)
	for prior in ["yes", "no", "later", ""]:
		for accept in [true, false]:
			_case(prior, accept)
	print("CALLBACK DONE checks=%d fails=%d" % [checks, failures])
	await preload("res://tests/audio_cleanup.gd").finish(g)
	quit(0 if failures == 0 else 1)
