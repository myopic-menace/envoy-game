extends "res://tests/test_round.gd"
# Suppers for the seven older small places: every line can be reached, the menu offers what
# is still to talk over and nothing else, and the last page has room for all twelve.
const Supper = preload("res://story_supper.gd")

const MORE := [
	{ },
	{ "ro_back": true, "ro_lot": "taken", "bk_astrid": "goes", "msg_pref": "all", "th_honest": true, "ty_quill_letter": true, "tessera_done": true },
	{ "ro_lot": "kept", "msg_pref": "held", "qm_open": false, "qm_read": false },
	{ "qm_read": true, "msg_pref": "sender" },
]

func menu_of(id: String) -> Array:
	st = St.PLAY
	start_dialog(id)
	dchars = 99999
	_dialog_ok()
	var out := []
	if dmode == "choice":
		for c in dchoices:
			out.append(str(c["to"]))
	st = St.PLAY
	return out

func _t() -> void:
	await frames(5)
	pname = "Ev"
	st = St.PLAY
	ingame = true
	var rng := RandomNumberGenerator.new()
	rng.seed = 47
	var mine := Supper.nodes()
	for w in LEFT:
		for a in LEFT[w]:
			for b in MORE:
				for _i in 6:
					setup(w, a, b)
					S["loc"] = "space"
					wander("sup_" + w, rng)
					ok(S.get("sup_" + w, false), "%s has been talked over" % w)
	for x in wrong:
		ok(false, "%s is missing (from %s)" % [x, wrong[x]])
	var unseen := []
	for id in mine:
		if not been.has(id) and not mine[id].has("branch"):
			unseen.append(id)
	ok(unseen.is_empty(), "every line can be reached; not reached: %s" % str(unseen))

	# the menus: one place, all of them, and none
	_new_state()
	S["launched"] = true
	ok(not "sup_small" in menu_of("sup_menu"), "no small places before there have been any")
	var all: Array = Supper.WORLDS + Again.WORLDS + ["harbour"]
	for w in all:
		S[w + "_done"] = true
	ok("sup_small" in menu_of("sup_menu"), "the small places are offered")
	ok(menu_of("sup_small").size() == 13, "all twelve of them, and something else")
	for i in all.size():
		ok(menu_of("sup_small")[0] == "sup_" + all[i], "%s is the next of them" % all[i])
		ok("sup_small" in menu_of("sup_menu") and "sup_hub_on" == _first("sup_hub") and "sup_set" == _first("ewr_table"), "supper is laid while there's %s to talk over" % all[i])
		S["sup_" + all[i]] = true
	ok(not "sup_small" in menu_of("sup_menu"), "and not once they've all been talked over")
	ok(_first("sup_hub") == "sup_hub_off", "nothing on the hob")

	# the last page
	ok(Supper.echo({}).is_empty(), "nothing is said of places nobody went to")
	var most := 0
	for i in 4:
		for b in MORE:
			var s := {}
			for w in all:
				s[w + "_done"] = true
			for w in LEFT:
				s.merge(LEFT[w][i % LEFT[w].size()])
			s.merge(b, true)
			var cards := Supper.echo(s)
			ok(cards.size() <= 3, "the seven take three cards at most (%d)" % cards.size())
			for c in cards:
				most = maxi(most, str(c[1]).length())
				ok(ResourceLoader.exists("res://hd/scene/%s.jpg" % c[2]), "a picture for %s" % c[2])
	ok(most <= 345, "the longest of them is %d letters" % most)
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()

func _first(id: String) -> String:
	for b in nodes[id]["branch"]:
		if _cond(b[0]):
			return str(b[1])
	return ""
