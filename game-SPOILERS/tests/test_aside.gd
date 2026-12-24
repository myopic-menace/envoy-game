extends "res://tests/test_134.gd"
# What Quill says when you stand still: said once, never in the way, and somewhere to say it.
const Aside = preload("res://story_aside.gd")

func _t() -> void:
	await frames(5)
	pname = "Ev"
	ingame = true
	var seen := {}
	for book in [Aside.SAID, Aside.AGAIN]:
		for m in book:
			ok(maps.has(m), "%s is a place" % m)
			for r in book[m]:
				var said := str(r[1])
				ok(not seen.has(said), "said in one place only: %s" % said)
				seen[said] = true
				for big in [0, 1]:
					cfg["tsize"] = big
					ok(_fit_lines(rfont, said, 236.0, _rsize(13)).size() <= 5, "fits its bubble: %s" % said)
				cfg["tsize"] = 0
	for m in Aside.OVERHEARD:
		for who in Aside.OVERHEARD[m]:
			ok(maps[m]["ents"].any(func(e): return e["id"] == who and e["kind"] == "npc"), "%s is somebody at %s" % [who, m])
			for r in Aside.OVERHEARD[m][who]:
				ok(not seen.has(r[1]), "overheard in one place only: %s" % r[1])
				seen[r[1]] = true
				ok(str(r[1]).length() <= 95, "short enough to catch: %s" % r[1])
	for m in maps:
		ok(m == "ship" or Aside.SAID.has(m), "there is something to say at %s" % m)

	_new_state()
	S["launched"] = true
	st = St.PLAY
	_set_map("lume", 34.5, 15.3, "d")
	banner_t = 0.0
	idle_t = 9.0
	_u_aside(0.1)
	ok(aside == "", "nothing before Quill has come aboard")
	S["has_quill"] = true
	cfg["asides"] = 0
	_u_aside(0.1)
	ok(aside == "", "nothing when it's turned off")
	cfg["asides"] = 1
	idle_t = 2.0
	_u_aside(0.1)
	ok(aside == "", "nothing until you have stood still for a while")
	idle_t = 9.0
	_u_aside(0.1)
	var first := aside
	ok(first == Aside.SAID["lume"][0][1], "then the first thing")
	for _i in 400:
		_u_aside(0.1)
		idle_t = 0.0
	ok(aside == "", "and it goes by itself")
	idle_t = 9.0
	_u_aside(0.1)
	ok(aside == Aside.SAID["lume"][1][1], "the second thing, a while later")
	ok(dlog[-1] == ["Quill", aside], "and the conversation log has it")
	st = St.DIALOG
	_u_aside(0.1)
	ok(aside == "", "a conversation comes first")
	st = St.PLAY
	aside_gap = 0.0
	_u_aside(0.1)
	ok(aside == "", "and nothing is said twice")
	_set_map("tide", 12.0, 12.0, "d")
	banner_t = 0.0
	_u_aside(0.1)
	ok(aside != "", "another place, another thing to say")
	_set_map("lume", 34.5, 15.3, "d")
	ok(aside == "", "it isn't carried through a door")

	# somebody going by
	aside_gap = 0.0
	banner_t = 0.0
	idle_t = 0.0
	var them: Dictionary = actors.filter(func(a): return a["e"]["id"] == "cit1")[0]
	ppos = them["pos"] + Vector2(300, 0)
	near = null
	_u_aside(0.1)
	ok(aside_who.is_empty() or aside_who["e"]["id"] != "cit1", "not from the other end of the street")
	aside = ""
	aside_gap = 0.0
	ppos = them["pos"] + Vector2(30, 0)
	for k in ["cit2", "cit3", "sellA", "sellB"]:
		S["qa"][str(str(Aside.OVERHEARD["lume"][k][0][1]).hash())] = 1
	near = them
	_u_aside(0.1)
	ok(aside == "", "not while you're about to talk to them")
	near = null
	_u_aside(0.1)
	ok(aside == Aside.OVERHEARD["lume"]["cit1"][0][1] and aside_who == them, "but in passing")
	aside = ""

	# going back to a small place
	S["loc"] = "r_tycho"
	ok(Aside.rows(S, "tycho") == Aside.AGAIN["tycho"], "something new on a second visit")
	S["loc"] = "r_sedge"
	ok(Aside.rows(S, "r_sedge") == Aside.SAID["r_sedge"], "and at the outposts")

	# there is only ever one of it
	S["loc"] = "space"
	_set_map("wobs", 12.0, 12.0, "u")
	ok(_quill_along(), "Quill comes up to the observation deck")
	S["pl_tray"] = true
	ok(not _quill_along(), "unless it's at the table already")
	_set_map("ship", 12.0, 12.0, "u")
	ok(not _quill_along(), "or at its post")
	# Somebody who speaks gets a page in the Codex, once.
	for who in Story.KNOWN:
		ok(Story.WHO.has(who) and jdata.has(Story.KNOWN[who]), "%s has a page" % who)
	_new_state()
	start_dialog("cs_an_1")
	ok(S["j"].count("cs_p_anouk") == 1, "and gets it by speaking")
	start_dialog("cs_an_1")
	ok(S["j"].count("cs_p_anouk") == 1, "only the once")
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
