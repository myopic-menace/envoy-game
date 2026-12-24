extends RefCounted

# Coming home. When a place has been left behind and the pictures are over, Quill has one
# thing to suggest for the evening: a record that somebody you've just met would like you to
# try for, or a game; something to eat; or nothing at all, which is as good an answer.
#
# And the cards: for every record that has fallen, whoever held it has sent one, and they
# hang on a string across the window in the observation room.
#
# State: hm, the place just left; hm_n, hm_snack, hm_quiet, how often; rec_last, whose card
# came last. None of it touches the journey.

const Den = preload("res://story_den.gd")
const PEGS := ["f2c14e", "e8795a", "7fc8b8", "d9a3d6", "f4ead0", "8fb4e8"]

# place: [the game, when it can be offered, what Quill says about it]
const DARE := {
	"sedge": ["catch", "p_sisi", "Home, Ambassador. There's a message from Sisi already. It says, 'NOBODY holds a basket like me.' There's a score underneath. She's underlined it, and I think that she's bitten the paper."],
	"oum": ["hats", "u_met_dab", "Home, Ambassador. There's word from Lowtide. Dab would like to know whether you can still find Dab. I believe that Dab has been hiding ever since we left."],
	"kiln": ["floor", "k_met_pell", "You needn't do a thing tonight, Ambassador. Only, there's a note from Pell. It says that the floor of a ship is lava too, if you do it properly. I've moved the rug, in case."],
	"halcyon": ["dive", "h_met_quillon", "Home, Ambassador. Quillon's sent a cylinder gauge, with a ribbon round it. The card says, 'Forty left, at the bottom. Beat that.' I've dried it off."],
	"gala": ["tumble", "g_met_tik", "Home, Ambassador. There's a parcel from Tik. It's a set of Tumble stones, with a note: 'These are the lucky ones. I've kept the good ones.'"],
	"mags": ["shoals", "", "Home, Ambassador. Mags has wired. It's a number, and then it says 'SECONDS', and then it says 'WELL?'"],
	"weekend": ["board", "", "Home, Ambassador. There's a postcard from Weekend, and everybody has signed it. They've got a hundred at shuffleboard, between them. They'd like to know what you've got, between you."],
	"harbour": ["cues", "hb_met_crackle", "Home, Ambassador. There's something on the set. I thought that it was a kettle. It's a goose, now. I believe that it's Crackle, and that we're being invited to guess."],
	"went": ["walk", "", "Home, Ambassador. Watching you out there with the plates, I was reminded of something. There's a record for hull repair on this ship. It's mine. I've never liked to mention it. I'm mentioning it."],
}
const HOME := [
	"Home, Ambassador. The kettle's on. There's a game set out, if you'd like one, and there's something to eat, if you'd like that. Or there's nothing at all. I'm good at that one.",
	"Welcome aboard. You've been a diplomat since breakfast. You're allowed to stop.",
	"There we are. It's the same ship. I've checked. What shall we do with the evening?",
	"Home. I've turned the lamps down, and I've told the cats that you're not to be sat on until you've got your boots off.",
	"Home, Ambassador. I've put your slippers by the heater. One of them has a cat in it. I'd start with the other.",
	"There. That's the hatch shut, and that's everybody else on the far side of it. What would you like?",
	"You've got sand in your collar, Ambassador, or something like it. Leave it. It can wait until morning, and so can the report.",
]
const SNACK := [
	["Toast. I've cut it into triangles, Ambassador. I've read that it tastes better. You'll have to tell me whether that's so, or whether it's only geometry.", "You tell it that it's so. Quill writes it down. It doesn't say anything, but the next one's cut into very small ones."],
	["Soup. The tin had lost its label, so it's a surprise for both of us. It's orange. I'd say that it was orange soup.", "It's orange soup. It's really very good. Neither of you ever finds out what it was."],
	["Biscuits. There are four. There were five. I've questioned all of the cats separately, and their stories agree, which I find suspicious.", "You have two each, in a manner of speaking. Quill keeps its two on a saucer, and looks pleased to have been asked."],
	["Cocoa. I've put a marshmallow in it. It floats. I stood and watched it for some time, and I'm sorry if it's a little cold.", "It is a little cold. The marshmallow bobs about. You can see how one might."],
	["Cheese on toast. I set off the alarm, and I've apologised to it. We've agreed to say no more about it.", "It's burnt along one edge, exactly the way you like it. The alarm gives one small beep, and thinks better of it."],
	["Cake. It's half of one. I baked a whole one, Ambassador, and then I needed to know what the middle was like.", "The middle's fine. The two of you look at it, for a while, from the side."],
]
const QUIET := [
	"Of course. I'll be over here, not saying anything. You'll hardly notice me not saying it.",
	"Quiet it is. I'll dim the lamps, and hum at a pitch that you can't hear.",
	"Good. I'd quite run out of remarks. That was the last one.",
]
const CARD := {
	"tumble": "From Tik: 'You did NOT learn that from me.' There's a second card behind it: 'You did. I've told everyone.'",
	"tray": "From Envoy Thessaly: a very good card, very well chosen. There's a list on the back of the six that weren't.",
	"darts": "From Officer Petrov: 'I am told I have been beaten at darts. I was not aware that I played.'",
	"carry": "From somebody small. It's a drawing of a jar, with a face. The jar's crying, but only in a sporting way.",
	"radio": "From Sol: 'I heard you beat it. I hear everything.'",
	"waltz": "From Derek, who's asleep. It was posted by somebody else, who has written 'he'd be furious' and drawn a pillow.",
	"march": "From Monday: 'Well MARCHED. I've had it put on the notice board. I've had the notice board polished.'",
	"slowair": "From Doris: 'I played it slower, dear, but there was less of it to get wrong when I was young.'",
	"hum": "From Only Just. There's nothing written on it. If you hold it up to your ear, it's very slightly in tune.",
	"skiff": "From Tully: 'BEST OF THREE.' It's written on the back of a repair bill. It's quite a long bill.",
	"shoals": "From Mags: 'Thirty years. You owe me a dinner, and I'm cooking it.'",
	"walk": "From Quill: 'Congratulations.' It was handed to you, by Quill, who then waited while you read it.",
	"dive": "From Quillon. The ink's run. You can make out 'air', and 'how', and three exclamation marks.",
	"cook": "From Odo. It's mostly gravy. The parts that aren't gravy are very proud of you.",
	"pack": "From Bex: 'All right. But did you label anything?'",
	"hats": "From Dab's parent: 'Dab says that Dab let you.' There's a small damp print beside it that seems to agree.",
	"catch": "From Sisi: 'FINE.' Under that, in smaller letters: 'Pinch says you can be in her club.'",
	"floor": "From Pell: a piece of chalk, taped to a card. 'You'll need your own,' it says.",
	"cues": "From Crackle: 'Bravo!' The word's been underlined, by the sound of it, with a goose.",
	"board": "From everybody at Weekend. There wasn't room for all the names, so they've sent the other half in a separate envelope.",
}

static func fallen(s: Dictionary) -> Array:
	return Den.GAMES.keys().filter(func(k): return s.get("rec_" + k, false))

# In the observation room, from corner to corner of the window: a string, and the cards on it.
static func draw(c: CanvasItem, s: Dictionary) -> void:
	var ks := fallen(s)
	if ks.is_empty():
		return
	var a := Vector2(112, 33)
	var b := Vector2(463, 33)
	var at := func(q: float) -> Vector2: return a.lerp(b, q) + Vector2(0, 9.0 * 4.0 * q * (1.0 - q))
	var line := PackedVector2Array()
	for i in 25:
		line.append(at.call(i / 24.0))
	c.draw_polyline(line, Color("d8c7a0"), 1.0, true)
	for i in ks.size():
		var p: Vector2 = at.call((i + 1.0) / (ks.size() + 1.0))
		c.draw_set_transform(p, 0.12 * sin(i * 2.3), Vector2.ONE)
		c.draw_rect(Rect2(-4.6, 1.4, 10, 12.6), Color(0, 0, 0, 0.25))
		c.draw_rect(Rect2(-5, 1, 10, 12.6), Color(PEGS[i % PEGS.size()]))
		c.draw_rect(Rect2(-3.4, 3, 6.8, 5), Color(1, 1, 1, 0.55))
		c.draw_line(Vector2(-3, 10.2), Vector2(3, 10.2), Color(0.2, 0.15, 0.15, 0.6), 0.8, true)
		c.draw_rect(Rect2(-0.9, -1.6, 1.8, 4), Color("a8763f"))
	c.draw_set_transform(Vector2.ZERO)

static func _turn(n: Dictionary, id: String, count: int, node: Callable) -> void:
	var to := []
	for i in range(count - 1, -1, -1):
		node.call(i)
		to.append(["%s>=%d" % [id, i + 1], "%s_%d" % [id, i]])
	n["%s_%d" % [id, count - 1]]["set"] = [id + "=0"] # and round again
	n[id] = { "set": [id + "+1"], "branch": to }

static func _choices(dare: String) -> Array:
	var any := " | ".join(Den.GAMES.keys().map(func(k): return "pl_" + k))
	var ch := []
	if dare != "":
		ch.append({ "t": "Let me see about that.", "to": "!mini:%s>den" % dare })
	else:
		ch.append({ "t": "A game, then.", "if": any, "to": "den_table" })
	ch.append({ "t": "Is there anything to eat?", "to": "hm_snack" })
	ch.append({ "t": "Just quiet, tonight.", "to": "hm_quiet" })
	return ch

static func nodes() -> Dictionary:
	var n := { }
	var to := []
	for w in DARE:
		var d: Array = DARE[w]
		to.append(["hm==%s & pl_%s & !rec_%s%s" % [w, d[0], d[0], " & " + d[1] if d[1] != "" else ""], "hm_d_" + w])
		n["hm_d_" + w] = { "who": "quill", "t": d[2], "ch": _choices(d[0]) }
	to.append(["", "hm_n"])
	n["hm_home"] = { "branch": to }
	_turn(n, "hm_n", HOME.size(), func(i): n["hm_n_%d" % i] = { "who": "quill", "t": HOME[i], "ch": _choices("") })
	_turn(n, "hm_snack", SNACK.size(), func(i):
		n["hm_snack_%d" % i] = { "who": "quill", "t": SNACK[i][0], "to": "hm_snack_%d_b" % i }
		n["hm_snack_%d_b" % i] = { "who": "sys", "t": SNACK[i][1], "to": "" })
	_turn(n, "hm_quiet", QUIET.size(), func(i): n["hm_quiet_%d" % i] = { "who": "quill", "t": QUIET[i], "to": "" })
	n["hm_cards"] = { "branch": CARD.keys().map(func(k): return ["rec_last==" + k, "hm_c_" + k]) + [["", ""]] }
	for k in CARD:
		n["hm_c_" + k] = { "who": "sys", "t": "Cards, on a string across the window: one from everybody whose record you've got. The newest is " + str(CARD[k]).left(1).to_lower() + str(CARD[k]).substr(1), "to": "" }
	return n

static func move_in(maps: Dictionary) -> void:
	maps["wobs"]["ents"].append({ "id": "hm_cards", "kind": "zone", "x": 14.6, "y": 6.6, "w": 4.0, "h": 0.4, "node": "hm_cards", "label": "Look", "if": "rec_last" })
