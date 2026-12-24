extends "res://tests/test_134.gd"
# The return visits to the four newest small places, in every state they can be
# left in: everybody there answers, nothing leads nowhere, and every line written
# for them can be reached by somebody.
const Again = preload("res://story_again.gd")

const STATES := {
	"weekend": [{ "weekend": "people" }, { "weekend": "paper" }, { "weekend": "stay" }, { "weekend": "left" }],
	"clinker": [{ "clinker": "made" }, { "clinker": "reached" }, { "clinker": "waited" }, { "clinker": "left" }],
	"harbour": [{ "harbour": "ida", "hb_red": "warm", "hb_met_asyou": true, "hb_met_mean": true, "hb_met_crackle": true }, { "harbour": "child", "hb_red": "loud", "hb_met_mean": true }, { "harbour": "true", "hb_red": "owned", "hb_met_mean": true }, { "harbour": "you", "hb_met_mean": true }, { "harbour": "left" }, { "harbour": "left", "hb_met_asyou": true, "hb_met_mean": true, "hb_met_crackle": true }],
	"went": [{ "went": "swap", "wn_lit": true }, { "went": "asked", "wn_greet": true }, { "went": "left", "tz_out": "told" }, { "went": "secret" }],
	"reach": [{ "reach": "tow", "rc_told": "self" }, { "reach": "coil", "rc_told": "quiet" }, { "reach": "asked", "rc_told": "you" }, { "reach": "coil", "rc_told": "self" }, { "reach": "left" }, { "reach": "left", "rc_met_wick": true }],
}
const EXTRA := [
	{ "wd_quill": "later" },
	{ "wd_quill": "asked", "wd_hook": true, "wd_count": true, "rc_an_talk": true, "rc_mu_calm": true, "ck_same": true },
	{ "wd_quill": "kept", "wd_hook": true, "rb_any": true },
	{ "wd_quill": "freed", "wd_hook": true, "rb_any": true, "rb_all": true },
	{ "wd_hook": true },
]
var been := {}
var wrong := {}

func setup(w: String, a: Dictionary, b: Dictionary) -> void:
	_new_state()
	S["name"] = "Ev"
	S["worlds"] = 5
	S["launched"] = true
	S[w + "_done"] = true
	for k in a:
		S[k] = a[k]
	for k in b:
		S[k] = b[k]
	S["loc"] = "r_" + w

# Walks a conversation, choosing at random, and playing any activity badly, well or in between.
func wander(id: String, rng: RandomNumberGenerator) -> void:
	way_plain = true
	st = St.PLAY
	start_dialog(id)
	var g := 0
	while g < 90 and (st == St.DIALOG or st == St.MINI):
		g += 1
		if st == St.MINI:
			var k: String = mini.kind
			mini.phase = "play"
			S["mg_" + k] = [10, 55, 70, 88, 100][rng.randi_range(0, 4)] if k != "hum" else rng.randi_range(0, 3)
			var nx: String = mini_next
			mini.done = false
			mini.kind = ""
			st = St.PLAY
			start_dialog(nx)
			continue
		if dnode_id != "":
			been[dnode_id] = true
			if not nodes.has(dnode_id):
				wrong[dnode_id] = id
		if dmode == "choice":
			dsel = rng.randi_range(0, dchoices.size() - 1)
			choice_t = 0.0
		dchars = 99999
		_dialog_ok()
	if g >= 90:
		# a hub can be gone round for ever; that is the player's business
		st = St.PLAY

func _t() -> void:
	await frames(5)
	pname = "Ev"
	st = St.PLAY
	ingame = true
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var mine := Again.nodes()
	# every place a line can lead to is there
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
	for w in STATES:
		for a in STATES[w]:
			for b in EXTRA + EXTRA:
				setup(w, a, b)
				var secret: bool = str(a.get("went", "")) == "secret"
				ok(_cond(Again.OPEN[w]) == not secret, "%s %s can be gone back to: %s" % [w, str(a), str(not secret)])
				for other in ["rv_go_" + w, "rv_hatch_" + w, "rv_arr_" + w, "sup_" + w]:
					if secret and other != "sup_" + w:
						continue
					for _i in 3:
						wander(other, rng)
				S["loc"] = "space"
				for _i in 3:
					S.erase("lt_" + w)
					wander("lt_hub", rng)
				S["loc"] = "r_" + w
				if secret:
					continue
				ok(Again.hint(S) != "", "%s %s: Quill has something to say" % [w, str(a)])
				for m in Again.MAPS[w]:
					setup(w, a, b)
					_set_map(m, 12.0, 10.0, "d")
					var folk := 0
					for t in 7:
						for act in actors.duplicate():
							var e: Dictionary = act["e"]
							if not _vis(e) or str(e.get("node", "")) == "":
								continue
							folk += 1
							wander(str(e["node"]), rng)
							if S["loc"] != "r_" + w:
								S["loc"] = "r_" + w
						if map_id != m:
							_set_map(m, 12.0, 10.0, "d")
					ok(folk > 0, "%s has somebody in it" % m)
					Again.hint(S)
	setup("weekend", { "weekend": "left" }, {})
	setup("weekend", { "weekend": "paper" }, { "went_done": true, "went": "swap" })
	S["loc"] = "space"
	for _i in 12:
		wander("lt_hub", rng)
	for x in wrong:
		ok(false, "%s is missing (from %s)" % [x, wrong[x]])
	var unseen := []
	for id in mine:
		if not been.has(id) and not mine[id].has("branch"):
			unseen.append(id)
	ok(unseen.is_empty(), "every line can be reached; not reached: %s" % str(unseen))

	# everything fits, at the largest text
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

	# the lamp at the table lights in both of the ways it can
	setup("went", { "went": "asked", "tz_out": "told" }, {})
	await dl("ra_sw", ["Some evenings"])
	ok(S.get("wn_lit", false), "telling Swept about the cups lights the lamp")
	# telling the captain, late
	setup("reach", { "reach": "coil", "rc_told": "quiet" }, {})
	await dl("ra_mu", ["I know what stopped you"])
	ok(str(S["rc_told"]) == "you" and S.get("rw_told", "") == "you", "the captain can still be told")
	# Quill's question, late
	setup("weekend", { "weekend": "left" }, { "wd_quill": "later" })
	await dl("ra_do", ["Quill?", "What do you want"])
	ok(str(S["wd_quill"]) == "asked", "Quill's question can still be asked")
	await dl("ra_19w", ["Nobody's going to come"])
	ok(S.get("rw_late", false), "somebody can be stood down")

	# the last page: two cards at the most, each with a picture that exists, and no more than fits
	var most := 0
	for a in STATES["weekend"]:
		for b in STATES["clinker"]:
			for c in STATES["went"]:
				for d in STATES["reach"]:
					var s := {}
					for w in STATES:
						s[w + "_done"] = true
					for p in [a, b, c, d]:
						s.merge(p)
					var cards := Again.echo(s)
					if cards.size() != 2:
						ok(false, "two cards for four places")
					for k in cards:
						most = maxi(most, str(k[1]).length())
	ok(most <= 330, "the longest card at the end is %d letters" % most)
	ok(Again.echo({}).is_empty() and Again.echo({ "went_done": true }).size() == 1, "nothing is said of places nobody went to")

	# the band keeps time by itself when there is no sound, and is fair
	for k in ["waltz", "march", "slowair"]:
		mini.start(k, self)
		mini.phase = "play"
		var n: int = mini.BAND[k][2].size()
		var spb: float = 60.0 / float(mini.BAND[k][0])
		var g := 0
		while not mini.done and g < 6000:
			g += 1
			mini._u_waltz(1.0 / 60.0)
		ok(mini.done and mini.result == 1, "%s ends by itself, and nobody played (%d)" % [k, mini.result])
		ok(float(mini.BAND[k][2][n - 1]) < float(mini.BAND[k][3]) and spb > 0.4, "%s is playable" % k)
	st = St.PLAY
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
