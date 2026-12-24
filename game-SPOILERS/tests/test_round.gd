extends "res://tests/test_again.gd"
# The return visits to the seven older small places, walked in every state they can
# be left in, and the three activities that are found there.
const Round = preload("res://story_round.gd")

const LEFT := {
	"tycho": [{ "tycho": "rule" }, { "tycho": "taught", "ty_quill_letter": true }, { "tycho": "told", "ty_slips": true, "ty_sl_read": true }, { "tycho": "kept" }],
	"quiet": [{ "quiet": "left", "qm_open": true, "qm_read": true }, { "quiet": "took", "qm_open": true, "qm_read": true, "frag_quiet": true }, { "quiet": "unread", "qm_open": true }, { "quiet": "shut" }],
	"brink": [{ "brink": "gift", "bk_astrid": "goes" }, { "brink": "trade" }, { "brink": "nothing", "bk_astrid": "stays" }],
	"ember": [{ "ember": "share" }, { "ember": "meridian" }, { "ember": "closed" }, { "ember": "earth" }],
	"concord": [{ "protocol": "yes", "cs_seed": true }, { "protocol": "no" }, { "protocol": "wait", "cs_an_seed": true }, {}],
	"exchange": [{ "exchange": "sold" }, { "exchange": "sold", "oum_done": true }, { "exchange": "impound" }, { "exchange": "marker" }, { "exchange": "told", "frag_lot": true }],
	"mags": [{ "mags": "legit" }, { "mags": "reported" }, { "mags": "quiet" }],
}
const AND := [
	{ },
	{ "ns3": true, "tessera_done": true, "tz_out": "told", "went_done": true, "went": "asked", "wn_lit": true, "ea_th_stand": true, "earth_done": true, "ea_met_mum": true, "oum_done": true, "msg_pref": "all", "ro_knit": true, "ro_cello": true, "kc1": true, "chart_tessera": true },
	{ "ns3": true, "weekend_done": true, "weekend": "people", "rb_any": true, "kc2": true, "msg_pref": "held", "mf": "refused", "ro_mitten": true, "ro_petrov": true, "kc3": true },
	{ "ns3": true, "tz_out": "wait", "tessera_done": true, "reach_done": true, "reach": "tow", "earth_done": true, "ea_met_mum": true, "oum_done": true, "mf": "objected", "vd_e_gift": true, "ro_sale": "card" },
	{ "ember": "share", "mags": "reported", "ro_knit": true },
	{ "ns3": true, "mf": "kept", "tessera_done": true, "mr_wy_told": true },
]

func _t() -> void:
	await frames(5)
	pname = "Ev"
	st = St.PLAY
	ingame = true
	var rng := RandomNumberGenerator.new()
	rng.seed = 43
	var mine := Round.nodes()
	for id in mine:
		var nd: Dictionary = mine[id]
		var to := []
		if nd.has("to"):
			to.append(str(nd["to"]))
		for c in nd.get("ch", []):
			to.append(str(c["to"]))
		for b in nd.get("branch", []):
			to.append(str(b[1]))
		for x in to:
			if x.begins_with("!mini:"):
				x = x.get_slice(">", 1)
			if x == "" or x.begins_with("!"):
				continue
			if not nodes.has(x):
				ok(false, "%s leads to %s, which isn't there" % [id, x])
		if nd.has("who") and str(nd["who"]) != "sys":
			ok(Story.WHO.has(str(nd["who"])), "%s has somebody to say it (%s)" % [id, nd["who"]])
	for key in Round.ENT:
		var m: String = key.get_slice(":", 0)
		ok(maps[m]["ents"].any(func(e): return e["id"] == key.get_slice(":", 1)), "%s is on its map" % key)
	for w in LEFT:
		for a in LEFT[w]:
			for b in AND + AND:
				setup(w, a, b)
				ok(_cond(Round.OPEN[w]), "%s %s can be gone back to" % [w, str(a)])
				S["loc"] = "space"
				for _i in 4:
					S.erase("lt_" + w)
					wander("lt_hub", rng)
				for other in ["rv_go_" + w, "rv_hatch_" + w, "rv_arr_" + w]:
					for _i in 2:
						wander(other, rng)
				setup(w, a, b)
				ok(Round.hint(S) != "", "%s %s: Quill has something to say" % [w, str(a)])
				# twice round, and sometimes the other way about
				var way: Array = Round.MAPS[w].duplicate()
				if rng.randf() < 0.4:
					way.reverse()
				for m in way + way:
					_set_map(m, 12.0, 10.0, "d")
					for t in 3:
						for act in actors.duplicate():
							var e: Dictionary = act["e"]
							if not _vis(e) or str(e.get("node", "")) == "":
								continue
							wander(str(e["node"]), rng)
							S["loc"] = "r_" + w
						if map_id != m:
							_set_map(m, 12.0, 10.0, "d")
					# and what isn't a person: signs, shelves and views
					for e0 in maps[m]["ents"]:
						if str(e0.get("kind", "")) != "zone":
							continue
						var e := Story.After.rv_ent(S, m, e0)
						if str(e.get("node", "")) != "" and _vis(e):
							for _i in 3:
								wander(str(e["node"]), rng)
								S["loc"] = "r_" + w
						if map_id != m:
							_set_map(m, 12.0, 10.0, "d")
					Round.hint(S)
	for x in wrong:
		ok(false, "%s is missing (from %s)" % [x, wrong[x]])
	var unseen := []
	for id in mine:
		if not been.has(id) and not mine[id].has("branch"):
			unseen.append(id)
	ok(unseen.is_empty(), "every line can be reached; not reached: %s" % str(unseen))

	cfg["tsize"] = 1
	for id in mine:
		var nd: Dictionary = mine[id]
		if not nd.has("t"):
			continue
		var who := str(nd.get("who", "sys"))
		var tw := 478.0 if who != "sys" else 572.0
		for pg in (nd["t"] if nd["t"] is Array else [nd["t"]]):
			var tall := _rich(null, Vector2.ZERO, tw, Story.fmt(str(pg), { "name": "Maximiliana Q" }), 0, _rsize(15), C_TEXT)
			tall = maxf(108.0, (30.0 if who != "sys" else 14.0) + tall + 12.0)
			if nd.has("ch"):
				tall += nd["ch"].size() * float(_rsize(15) + 9) + 16.0
			if tall >= 360.0:
				ok(false, "%s fits at large text (%d)" % [id, int(tall)])
	cfg["tsize"] = 0

	# darts: the numbers run as they do on a real board
	mini.start("darts", self)
	mini.phase = "play"
	var r: float = mini.Q_R
	for q in [[Vector2.ZERO, 50], [Vector2(0, -r * 0.6), 60], [Vector2(0, -r * 0.3), 20], [Vector2(0, -r * 0.96), 40], [Vector2(r * 0.8, 0), 6], [Vector2(0, r * 0.8), 3], [Vector2(-r * 0.8, 0), 11], [Vector2(r * 1.1, 0), 0], [Vector2(r * 0.07, 0), 25]]:
		ok(int(mini._q_score(q[0])[0]) == q[1], "a dart at %s is worth %d" % [str(q[0]), q[1]])
	var g := 0
	while not mini.done and g < 9000:
		g += 1
		if mini._q_yours() and mini.q_wait <= 0.0 and mini.q_fly < 0.0 and mini.q_turn < 18:
			mini._q_throw(Vector2(0, -r * 0.6))
		mini._u_darts(1.0 / 60.0)
	ok(mini.done and mini.result == 200 and mini.q_mine.size() == 9 and mini.q_hers.size() == 9, "nine perfect darts win (%d)" % mini.result)

	# the radio: the third thing can't be found first, and all three can be found
	mini.start("radio", self)
	mini.phase = "play"
	mini.w_f = mini.W_FIND[2]["f"]
	mini.w_a = mini.W_FIND[2]["a"]
	for _i in 240:
		mini._u_radio(1.0 / 60.0)
	ok(mini.w_got.is_empty(), "the quiet one can't be found first")
	for i in 3:
		mini.w_f = mini.W_FIND[i]["f"]
		mini.w_a = mini.W_FIND[i]["a"]
		for _i in 800:
			if not mini.done:
				mini._u_radio(1.0 / 60.0)
		ok(mini.w_got.has(i), "station %d is found" % i)
	ok(mini.done and mini.result == 3, "and then it's over")

	# the tray: every trayful can be shared so that neither can choose
	mini.start("tray", self)
	mini.phase = "play"
	for q in 3:
		mini.y_round = q
		var fair := 0
		for c in 64:
			mini.y_heap = []
			for i in 6:
				mini.y_heap.append(1 + ((c >> i) & 1))
			if mini._y_gap(2) == 0 and mini._y_gap(3) == 0:
				fair += 1
		ok(fair > 0, "trayful %d can be shared fairly" % (q + 1))
	st = St.PLAY
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
