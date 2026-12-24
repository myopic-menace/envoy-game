extends "res://tests/test_again.gd"
# Harbour Street, from the first call to what comes over the radio afterwards: every line
# can be reached, every way of opening the door ends somewhere, the pictures and faces are
# there, and what's heard aboard goes the way that each world was left.
const Harbour = preload("res://story_harbour.gd")
const Quarter = preload("res://story_quarter.gd")
const Cues = preload("res://games_cues.gd")

const LEFT_WAYS := {
	"sedge": [{ "sedge": "dry" }, { "sedge": "flood" }, { "sedge": "machine" }, { "sedge": "shared" }, { "sedge": "shared", "sedge_joint": true }, { "sedge": "meridian" }, { "sedge": "dry", "src_back": true, "reg": "none" }],
	"oum": [{ "oum": "hood" }, { "oum": "own" }, { "oum": "hood_half" }, { "oum": "dark" }, { "oum": "gift" }, { "oum": "wrong" }, { "oum": "kesh" }],
	"kiln": [{ "kiln": "names" }, { "kiln": "reading" }, { "kiln": "alone" }, { "kiln": "year" }, { "kiln": "assembly" }, { "kiln": "exodus" }, { "kiln": "sealed" }],
	"halcyon": [{ "halcyon": "duet" }, { "halcyon": "bridge" }, { "halcyon": "silence", "h_silence": "asked" }, { "halcyon": "silence", "h_silence": "baffles" }],
	"gala": [{ "gala": "champion" }, { "gala": "own" }, { "gala": "rules" }, { "gala": "lease" }, { "gala": "lost" }],
	"verdance": [{ "verdance": "recognised" }, { "verdance": "recognised", "vd_shaky": true }, { "verdance": "stay" }, { "verdance": "cleared" }],
}
# The line that each of those ought to bring out.
const SAYS := { "sedge": ["dry", "flood", "machine", "shared", "joint", "meridian", "hid"], "oum": ["hood", "own", "hood_half", "dark", "gift", "wrong", "kesh"],
	"kiln": ["names", "reading", "alone", "year", "assembly", "exodus", "sealed"], "halcyon": ["duet", "bridge", "asked", "silence"], "gala": ["champion", "own", "rules", "lease", "lost"],
	"verdance": ["recognised", "shaky", "stay", "cleared"] }

func arrive() -> void:
	_new_state()
	S["name"] = "Ev"
	S["launched"] = true
	S["worlds"] = 2
	S["loc"] = "space"

func _t() -> void:
	await frames(5)
	pname = "Ev"
	st = St.PLAY
	ingame = true
	var rng := RandomNumberGenerator.new()
	rng.seed = 1845
	var mine := Harbour.nodes()
	mine.merge(Quarter.nodes())
	for id in mine:
		var nd: Dictionary = mine[id]
		var to := [str(nd.get("to", ""))]
		for c in nd.get("ch", []):
			to.append(str(c["to"]))
		for b in nd.get("branch", []):
			to.append(str(b[1]))
		for x in to:
			if x.begins_with("!mini:"):
				x = x.get_slice(">", 1)
			ok(x in ["", "_hint"] or x.begins_with("!") or nodes.has(x), "%s leads to %s" % [id, x])
		if nd.has("who"):
			ok(Story.WHO.has(str(nd["who"])), "%s has a speaker" % id)
			var f: String = Story.WHO[nd["who"]][1]
			ok(f == "" or _face(f) != null, "%s has a face" % nd["who"])
		if nd.has("bg"):
			ok(ResourceLoader.exists("res://hd/scene/%s.jpg" % nd["bg"]), "%s has a picture" % id)

	# it isn't offered before the first world, and then it is, until it's done
	arrive()
	S["worlds"] = 0
	ok(not "hb_go" in _offers("small_fly"), "no call yet")
	S["worlds"] = 1
	ok("hb_go" in _offers("small_fly"), "a call")
	S["harbour_done"] = true
	ok(not "hb_go" in _offers("small_fly"), "and not again")

	# wander about it at random, many times
	var ends := {}
	for i in 240:
		arrive()
		wander("hb_go", rng)
		if str(S["loc"]) != "harbour":
			wander("hb_go2", rng)
		ok(str(S["loc"]) == "harbour", "you're there")
		var stops := ["hb_hatch", "hb_starmap", "hb_comms", "hb_qs", "hb_helm", "e_hatch", "e_quill_ship"]
		for m in ["harbour_street", "harbour_set", "harbour_nine"]:
			for e in maps[m]["ents"]:
				if e.has("node"):
					stops.append(str(e["node"]))
		stops.append_array(stops)
		for k in range(stops.size() - 1, 0, -1):
			var j := rng.randi_range(0, k)
			var was: String = stops[k]
			stops[k] = stops[j]
			stops[j] = was
		for s in stops:
			if rng.randf() < (0.6 if s != "hb_helm" else 0.05) and str(S.get("harbour", "")) == "":
				S["loc"] = "harbour"
				wander(s, rng)
		if str(S.get("harbour", "")) != "":
			ends[S["harbour"]] = int(ends.get(S["harbour"], 0)) + 1
	print("     how it went: %s" % str(ends))
	# and each way to the door on purpose
	for o in ["ida", "child", "true", "you", "left"]:
		for part in ["lodger", "gate", "passing"]:
			for red in ["", "warm", "loud", "owned"]:
				for does in [false, true]:
					arrive()
					S["loc"] = "harbour"
					S["harbour"] = o
					S["hb_part"] = part
					if red != "":
						S["hb_red"] = red
					if does:
						S["hb_q_does"] = true
					wander({ "ida": "hb_oi_1", "child": "hb_oc_1", "true": "hb_ot_1", "you": "hb_oy_" + part, "left": "hb_o_left" }[o], rng)
					var e := Story.world_ending("harbour", S)
					ok(e["cards"].size() >= 3 and str(e["title"]) != "" and ResourceLoader.exists("res://hd/scene/%s.jpg" % e["scene"]), "%s has an ending" % o)
					for c in e["cards"]:
						ok(str(c[1]).length() > 20 and str(c[1]).length() < 420 and ResourceLoader.exists("res://hd/scene/%s.jpg" % c[2]), "a card for %s" % o)
	# the hints never run dry
	for i in 40:
		arrive()
		S["loc"] = "harbour"
		for k in ["hb_met_tuned", "hb_met_asyou", "hb_met_mean", "hb_met_crackle"]:
			if rng.randf() < 0.5:
				S[k] = true
		ok(Story.hint(S).length() > 30, "a hint")

	# aboard afterwards: every episode, however the world was left
	for w in LEFT_WAYS:
		for i in LEFT_WAYS[w].size():
			arrive()
			S["harbour_done"] = true
			S["harbour"] = "child"
			S["qt_met"] = true
			S[w + "_done"] = true
			S.merge(LEFT_WAYS[w][i], true)
			been = been
			var want := "qt_%s_%s" % [w, SAYS[w][i]]
			ok(_resolve("qt_%s_b" % w) == want, "%s: %s" % [want, _resolve("qt_%s_b" % w)])
			wander("qt_go", rng)
			ok(S.get("qt_" + w, false), "%s has been on" % w)
	for o in ["ida", "child", "true", "you", "left"]:
		for i in 10:
			arrive()
			S["harbour_done"] = true
			S["harbour"] = o
			if i % 2 == 0:
				S["sedge_done"] = true
				S["sedge"] = "shared"
				S["oum_done"] = true
				S["oum"] = "hood"
			for s in ["e_comms", "ms_hub", "qt_go", "qt_go", "qt_go", "qt_go", "qt_go", "lt_hub", "den_k_harbour", "sup_harbour", "sup_harbour", "sup_harbour"]:
				S["loc"] = "space"
				wander(s, rng)
			if o == "left": # met for the first time on going back
				S["loc"] = "r_harbour"
				wander("rh_me", rng)
				ok(not S.has("hb_me_asks") or S.has("rh_me"), "what's asked then isn't asked twice")
		ok(Quarter.echo(S).size() == 1, "a last word for %s" % o)
		ok(S.get("lt_harbour", false) and S.get("sup_harbour", false), "a letter and a supper for %s" % o)
	ok(Quarter.echo({}).is_empty(), "nothing's said if you never went")
	arrive()
	ok(_resolve("e_comms") == "comms_home", "the set's the same as ever until then")

	for x in wrong:
		ok(false, "%s is missing (from %s)" % [x, wrong[x]])
	var unseen := []
	for id in mine:
		if not been.has(id) and not mine[id].has("branch"):
			unseen.append(id)
	ok(unseen.is_empty(), "every line can be reached; not reached: %s" % str(unseen))

	# the script: every noise in it is on the table when it's wanted
	for s in Cues.SCENES:
		ok(s[1].size() == 4, "four things on the table")
		for l in s[2]:
			ok(l[0].count("*") == l[1].size(), "as many noises as rings: %s" % l[0])
			for k in l[1]:
				ok(k in s[1] and Cues.WRONG.has(k) and Cues.NAMES.has(k), "%s is there" % k)
				ok(ResourceLoader.exists("res://audio/cue_%s.wav" % k) and ResourceLoader.exists("res://hd/spr/cue_%s.png" % k), "%s can be heard and seen" % k)
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()

func _offers(id: String) -> Array:
	return nodes[id]["ch"].filter(func(c): return _cond(str(c.get("if", "")))).map(func(c): return c["to"])

func _resolve(id: String) -> String:
	while nodes[id].has("branch"):
		for b in nodes[id]["branch"]:
			if _cond(str(b[0])):
				id = str(b[1])
				break
	return id
