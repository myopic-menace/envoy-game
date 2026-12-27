extends RefCounted

const Improved = preload("res://story_improved.gd")

# Evenings aboard, in the observation room. A games table, where anything that has been
# played on the journey can be played again, with somebody else's record to beat; and a
# sideboard, for the things that were brought back from the smaller places.
#
# State: pl_<kind> once it has been played, best_<kind> the best there has been, rec_<kind>
# once the record has fallen and its holder has said so. None of it touches the story: an
# activity played from here never changes the mg_ result that the journey turned on.

# kind: [what it's called, whose record it is, the record, how it is written, taken away from]
# With a fifth entry the number is a time, kept as that many less the seconds.
const GAMES := {
	"tumble": ["Tumble", "TIK", 3, "%d won"],
	"tray": ["The tray", "THESSALY", 85, "%d in the hundred"],
	"darts": ["Darts", "P. PETROV", 140, "%d points"],
	"carry": ["The carrying game", "SOMEBODY SMALL", 85, "%d in the hundred"],
	"radio": ["Sol's radio", "SOL", 130, "%d seconds", 200],
	"waltz": ["The Weekend Waltz", "DEREK (ASLEEP)", 80, "%d in the hundred"],
	"march": ["The Weekend March", "MONDAY", 85, "%d in the hundred"],
	"slowair": ["Slow Air", "DORIS", 90, "%d in the hundred"],
	"hum": ["The humming game", "ONLY JUST", 3, "%d of 3, first go"],
	"skiff": ["The Canyon Run", "TULLY", 55, "%d seconds", 100],
	"shoals": ["The Shoals", "MAGS", 52, "%d seconds", 100],
	"walk": ["Hull repair", "QUILL", 40, "%d left in the tank"],
	"dive": ["The descent", "QUILLON", 40, "%d left in the tank"],
	"cook": ["The Great Pot", "ODO", 5, "%d of 6"],
	"pack": ["The locker", "BEX", 210, "%d seconds", 300],
	"hats": ["Where's Dab?", "DAB'S PARENT", 5, "%d of 5"],
	"catch": ["Hold the basket", "SISI", 85, "%d in the hundred"],
	"floor": ["The floor is lava", "PELL", 12, "%d pieces"],
	"cues": ["The noises", "CRACKLE", 21, "%d of 22"],
	"board": ["Shuffleboard", "EVERYBODY", 100, "%d in the hundred"],
}
const SLATES := {
	"table": ["At the table", ["tumble", "tray", "darts", "carry", "radio", "pack", "hats"]],
	"band": ["In company", ["waltz", "march", "slowair", "hum", "cues", "board"]],
	"out": ["Out of doors", ["skiff", "shoals", "walk", "dive", "cook", "catch", "floor"]],
}

# The story has two ways into some of these. They are the same game.
static func same(kind: String) -> String:
	return { "tumblep": "tumble" }.get(kind, kind)

static func _said(k: String, n: int) -> String:
	var g: Array = GAMES[k]
	return g[3] % ((int(g[4]) - n) if g.size() > 4 else n)

# Keeps the best that there has been. Answers whether this is better than before.
static func keep(s: Dictionary, kind: String, points: int) -> bool:
	var k := same(kind)
	if not GAMES.has(k):
		return false
	s["pl_" + k] = true
	var was := int(s.get("best_" + k, 0))
	var now := was + points if k == "tumble" else maxi(was, points)
	s["best_" + k] = now
	return now > was

# A save from before there was a table has played things too.
static func remember(s: Dictionary) -> void:
	for k in GAMES:
		if s.has("mg_" + k) or (k == "tumble" and s.has("mg_tumblep")):
			s["pl_" + k] = true
	# The locker, the basket, the hats and the chalk came along later than some journeys did.
	for q in [["pack", "launched"], ["catch", "sedge"], ["hats", "oum"], ["floor", "kiln"], ["cues", "harbour_done"], ["board", "weekend_done"]]:
		if s.get(q[1], false):
			s["pl_" + q[0]] = true
	if not s.has("rec_last"): # the cards on the string, for records that fell before there was one
		for k in GAMES:
			if s.get("rec_" + k, false):
				s["rec_last"] = k
	if Improved.played(s, GAMES.keys()).size() >= 3:
		s["den_three"] = true # enough for an evening of it

# Where a game that was played here goes when it's over.
static func after(s: Dictionary, kind: String, points: int) -> String:
	var k := same(kind)
	s["den_last"] = k
	if Improved.played(s, GAMES.keys()).size() >= 3:
		s["den_three"] = true
	var goal: int = GAMES[k][2]
	if int(s.get("best_" + k, 0)) >= goal and not s.get("rec_" + k, false):
		s["rec_" + k] = true
		s["rec_last"] = k
		return "den_%s_w" % k
	return "den_%s_%s" % [k, "a" if (points >= goal or k == "tumble" and points > 0) else "b"]

static func slate(s: Dictionary, which: String) -> String:
	if which.begins_with("improved"):
		return Improved.slate(s, int(which.substr(8)))
	var out: Array[String] = [SLATES[which][0].to_upper()]
	for k in SLATES[which][1]:
		if not s.get("pl_" + k, false):
			continue
		var g: Array = GAMES[k]
		var best := int(s.get("best_" + k, 0))
		var whose: String = g[1] if k != "shoals" or s.get("mags_done", false) else "SOMEBODY CALLED MAGS"
		var theirs := "%s, %s" % [whose, _said(k, g[2])]
		if best >= int(g[2]):
			out.append("%s: %s, %s." % [g[0], str(s.get("name", "Ev")).to_upper(), _said(k, best)])
		elif best > 0:
			out.append("%s: %s. (You: %s.)" % [g[0], theirs, _said(k, best)])
		else:
			out.append("%s: %s." % [g[0], theirs])
	if out.size() == 1:
		out.append("Nothing's chalked up here yet.")
	return "\n".join(out)

static func _any(ks: Array) -> String:
	return " | ".join(ks.map(func(k): return "pl_" + k))

static func _say(n: Dictionary, k: String, who: String, won: String, again: String, short: String) -> void:
	n["den_%s_w" % k] = { "who": who, "t": won, "to": "den_wiped" }
	n["den_%s_a" % k] = { "who": "quill", "t": again, "to": "den_hub" }
	n["den_%s_b" % k] = { "who": "quill", "t": short, "to": "den_hub" }

static func nodes() -> Dictionary:
	var n := { }
	var all := _any(GAMES.keys())

	# ---------------------------------------------------------------- The table
	n["den_table"] = { "branch": [["den_met", "den_hub"], [all, "den_1"], ["", "den_0"]] }
	n["den_0"] = { "who": "sys", "t": "A round table with a green top, bolted to the deck. It has a board on it, some stones in a heap, and a slate with nothing written down. Nobody has taught you anything to play on it yet.", "to": "" }
	n["den_1"] = { "who": "quill", "set": ["den_met"], "t": [
		"I've been meaning to show you this, Ambassador. You'll have noticed that there's a training simulator in the ship's computer. It has a module for forms. It has another module for forms.",
		"I've put some of our better hours into it. It's strictly for training. I've also written to everybody, to ask what they'd scored themselves, and I have chalked it up. One likes to know what one's aiming at."], "to": "den_hub" }
	n["den"] = { "branch": [["", "den_hub"]] }
	n["den_hub"] = { "branch": [["den_all", "den_hub_2"], [" & ".join(GAMES.keys().map(func(k): return "rec_" + k)), "den_all_1"], ["", "den_hub_1"]] }
	var rows := [
		{ "t": "That one again.", "if": "den_last", "to": "!again" },
		{ "t": "Something at the table.", "if": _any(SLATES["table"][1]), "to": "den_table_l" },
		{ "t": "Something in company.", "if": _any(SLATES["band"][1]), "to": "den_band_l" },
		{ "t": "Something out of doors.", "if": _any(SLATES["out"][1]), "to": "den_out_l" },
		{ "t": "One of your improvements.", "if": _any(Improved.GAMES.keys()), "to": "den_impr" },
		{ "t": "Three, out of the hat.", "if": "den_three", "to": "!evening" },
		{ "t": "Let me see the slate.", "to": "den_slate" },
		{ "t": "That's all for tonight.", "to": "" }]
	n["den_hub_1"] = { "who": "quill", "t": "The simulator's warm. What shall we play?", "ch": rows }
	n["den_hub_2"] = { "who": "quill", "t": "The simulator's warm. You've nothing left to prove, so I imagine that we'll be doing it for fun. What shall we play?", "ch": rows }
	for which in SLATES:
		var ch := []
		for k in SLATES[which][1]:
			ch.append({ "t": GAMES[k][0] + ".", "if": "pl_" + k, "to": "!mini:%s>den" % k })
		ch.append({ "t": "Something else.", "to": "den_hub" })
		n["den_%s_l" % which] = { "who": "quill", "t": { "table": "I've cleared a space. What'll it be?", "band": "I'll turn the lights down. It sounds better, though I can't think why it should. Which one?", "out": "I shall say 'mind the rock' at suitable moments. Where to?" }[which], "ch": ch }
	n["den_slate"] = { "who": "sys", "t": ["{slate:table}", "{slate:band}", "{slate:out}", "{slate:improved0}", "{slate:improved1}"], "to": "den_hub" }
	n["den_wiped"] = { "who": "sys", "t": "Quill wipes a line off the slate with its sleeve, and writes yours in, and underlines it. Then it goes back and does the underlining again, with a ruler.", "to": "den_hub" }
	n["den_all_1"] = { "who": "sys", "set": ["den_all"], "t": [
		"The slate's full, and it's your name all the way down. Quill reads it through from the top. It has got something behind its back.",
		"It's a rosette. It's made out of a coffee filter, and it's rather good. There's a word on it, in very neat capitals: 'PARTICIPANT'. And then, underneath, where there wasn't quite the room: '(IN EVERYTHING)'."], "to": "den_all_2" }
	n["den_all_2"] = { "who": "quill", "t": "I had one that said 'BEST', Ambassador. I looked at it for some time. It isn't so. There's a lift at Weekend who's better than you are at the waltz, if anybody could wake him. But I've never met anyone else who, wherever we went, said 'Can I have a go?'", "to": "den_hub" }

	n.merge(Improved.nodes(SLATES))

	# ---------------------------------------------------------------- What's said
	_say(n, "tumble", "tik", "Three. I have seen the sheet. I would like it known that I taught you, and I would like it known at some length. Quill will have to hold the pen; it is a long way up.",
		"You leave them four, and then you look out of the window. It's the window that I find so cruel.",
		"Leave them four, Ambassador, and they can't win. Or eight, or twelve. I only mention it.")
	_say(n, "tray", "thessaly", "Quill has sent me the tray, just as you left it. It's been on my desk since this morning. I can't choose either. I've had to cancel a meeting.",
		"Neither heap's the better one. I checked. I weighed the marble.",
		"She'd have liked the string, Ambassador. Nearly everybody forgets the string.")
	_say(n, "darts", "dolores", "You've beaten PETROV? Nobody's ever beaten Petrov! He's never even been in the ROOM! HA! I'm ringing the bell! ...We've not got a bell! I'm hitting the HOPPER!",
		"That's Petrov beaten twice. I've written to him at Concord to break the news. He has replied that he doesn't play darts. I thought that it was very dignified.",
		"The wall has been extremely good about it.")
	_say(n, "pack", "bex", "Quill sent me the time. I've read it to the whole workshop, and then I went and tried it again with my own sock drawer. You've got a gift, Ambassador. It's not a USEFUL gift. But it's a gift.",
		"All in, and the door shut. I timed the door as well. It resisted for less long than usual.",
		"Bex does the umbrella first, Ambassador. I've seen her. She doesn't look at it. She just knows.")
	_say(n, "hats", "dabp", "Five. FIVE. I've lived in the same house as that child for years, and I've never once had five. Which hat do you look at? No. Don't tell me. I'd have to start winning.",
		"Five out of five. I do the hats myself, Ambassador, with five saucers. I'd like it known that I tried very hard.",
		"I ought to say that it's five saucers and a sugar lump. If you listen for the lump, you'll do rather better.")
	_say(n, "catch", "sisi", "You beat me? You BEAT me? But you're so SLOW! Do it again! Do it when I'm watching! I'm always watching!",
		"Hardly a fish on the floor. I say 'fish'. I've been throwing you rolled-up socks. I thought that you'd rather not know.",
		"The rings on the floor are the thing, Ambassador. Look at the ring, and leave the fish to look after itself.")
	_say(n, "floor", "pell", "TWELVE? I told everybody. Nobody believed me, so I drew it. You're the one with the big feet. I've put it on the wall, by the door.",
		"All twelve. I turned the deck heating up, for the atmosphere. I've turned it down again now. It was a poor idea.",
		"It's the seams that light up first. If you wait for the square, you've waited too long.")
	_say(n, "board", "gerald", "A hundred in the hundred! That's what we've all got! I read it out from the bandstand, and nobody cheered, because it's precisely what everybody expected of you. We were so proud.",
		"Level with everyone, and not a point in it. I once finished nine hundred and four ahead. I still think about it at night.",
		"A little out. They'll have moved the whole town over to match you by the morning. They're very good about it.")
	_say(n, "cues", "crackle", "Twenty-ONE? I only ever got twenty-one because I SNEEZED! Do you want to be the rain on Sundays? You can be the rain on Sundays!",
		"I was moved, Ambassador. I'd been doing the voices, and I had to stop for a moment, at the cup.",
		"There was a horse in the kitchen again. I've grown rather fond of it. I think that we should give it a name.")
	_say(n, "carry", "quill", "I haven't told anybody, Ambassador. One doesn't, there. But next time that they're in range, I'm going to leave a full cup on the sill, very level, where it might be noticed.",
		"Not a drop. I had a cloth ready. I've put it away again, where you couldn't see me do it.",
		"The floor's known worse. It's known stew.")
	_say(n, "radio", "sol", "That's not FAIR! It's MY radio! You're quicker than me and it's MY one! ...Did you get the duck? Is it still cross? Tell it I said hello.",
		"There they are. I've heard that duck a good many times by now. I believe that I'm on its side.",
		"We got there. I don't mind it slow, if I'm honest. I like the bit just before.")
	_say(n, "waltz", "doris", "You've passed Derek, dear. Eighty, he got, and fast asleep; it's only his foot that goes. We've not told him. We thought that we'd let him find out.",
		"I counted, Ambassador. ONE two three. I may have swayed. The gyroscopes have been informed.",
		"You were a shade late for the second bar, and a shade early for the third. Taken all together, you were on time.")
	_say(n, "march", "monday", "That was MY record. Thirty-one years I've had that. ...RIGHT. Good. Do it again. Do it LOUDER. That's you up, then.",
		"I found that I'd walked to the galley and back. I didn't need anything from the galley.",
		"It's the change in the middle that does it. It's a cruel thing to do to a triangle.")
	_say(n, "slowair", "doris", "That was mine, dear. I hum it down the quiet lines, for when there's somebody can't sleep. I'm glad that you've got it. You can have Thursdays.",
		"...I'd forgotten that you were playing it. I was only listening. I hope you'll take that the right way.",
		"It's the waiting that's difficult. One does so want to be helpful.")
	_say(n, "hum", "onlyjust", "ALL of them? First GO? You haven't even got anything to hum WITH! You've just got a WET bit! ...Do you want to be on my side? We haven't got sides. We could get some.",
		"All three, first time. I had it in four-part harmony, on the inside.",
		"They're only four notes. I've always thought that made it harder.")
	_say(n, "skiff", "tully", "NO. No! Who's your mechanic? Is it FENN? Don't move. I'm coming to wherever you are. I want a rematch, and I want lunch!",
		"You braked before the gate. I've told Tully. I'm afraid that she shouted something, and hung up, and I heard an engine.",
		"The rocks haven't moved. I feel that it's worth saying again.")
	_say(n, "shoals", "mags", "Under fifty seconds? In that great wardrobe of a ship? ...Thirty years I've had that. Well. I'd sooner you than somebody I don't like. Come and get your dinner.",
		"I had my eyes shut for the second leg. I'd like that not to go in the log. I keep the log.",
		"There's a little ice in the port intake, Ambassador. I'm sure that it was there before.")
	n["den_shoals_m"] = n["den_shoals_w"]
	n["den_shoals_w"] = { "branch": [["mags_done", "den_shoals_m"], ["", "den_shoals_n"]] }
	n["den_shoals_n"] = { "who": "quill", "t": "There's a wire, Ambassador, from somebody called Mags, whom we've never met. It says, 'Thirty years I've had that.' And then it says, 'Who ARE you?' I believe that we've been asked to dinner.", "to": "den_wiped" }
	_say(n, "walk", "quill", "That one was mine. I set it before you were born, and I'd grown rather attached to it. ...No, let me. I should like to be the one who rubs it out.",
		"Hardly a puff. You simply waited until the ship had come round to you. I taught you that. I'd like it noted somewhere that I taught you that.",
		"One pushes, and then one spends a long time being sorry. I've seen whole careers like it.")
	for k in ["w", "a", "b"]:
		n["den_walk_" + k]["bg"] = "spacewalk"
	_say(n, "dive", "quillon", "You did it on THAT much air? I took a cylinder and a half, and I sang the whole way down. I couldn't help it. I expect that's where the air went.",
		"I didn't have to haul on the line at all. I held it, though. I do like to hold it.",
		"You came up a little quickly. The kelp's still waving. I think that it's only being polite.")
	_say(n, "cook", "odo", "SIX? You salted it? At the END? I have been in tears since the telegram. I've had to sit down on a swede. ...Come and work for me. You would hate it.",
		"All of them. I can't taste it, Ambassador, but I've stood next to it for some time.",
		"It's stew. I've read a good deal about stew, and there's nothing here to say that it isn't.")

	# ---------------------------------------------------------------- The sideboard
	n["den_side"] = { "who": "sys", "t": "A long sideboard, with a red runner and nothing on it. It's been dusted. There's a card propped up at one end, in Quill's writing: 'In case.'", "to": "" }
	n["den_k_quiet"] = { "branch": [["ro_unless", "den_k_quiet_2"], ["", "den_k_quiet_1"]] }
	n["den_k_quiet_1"] = { "who": "sys", "t": "A brass plate, and nothing standing behind it. The plate says: 'THE QUIET MOON. We brought back nothing. It is just here.' People have been asked not to put their cups on it.", "to": "" }
	n["den_k_quiet_2"] = { "who": "sys", "t": "A brass plate, and nothing standing behind it. The plate says: 'THE QUIET MOON. We brought back nothing. It is just here.' Someone has polished one corner rather more than the others. It's about where you'd put a hand.", "to": "" }
	n["den_k_mags"] = { "who": "sys", "t": "A tomato from Mags' Rest. It's a different tomato every week. Quill says that it's the same exhibit.", "to": "" }
	n["den_k_exchange"] = { "who": "sys", "t": "A star of blue glass from the Meridian Exchange. They give one to every visitor who goes away without buying anything. The box says that it's number four. The Exchange is three hundred years old.", "to": "" }
	n["den_k_weekend"] = { "branch": [["wd_quill==freed", "den_k_wk_2"], ["", "den_k_wk_1"]] }
	n["den_k_wk_1"] = { "who": "sys", "t": "A brass tag from Weekend, with a hole for a string. Everybody there has got one, with their name on. Yours came in the post, and it's blank. 'Put what you like on it, dear,' says the note. You haven't made up your mind.", "to": "" }
	n["den_k_wk_2"] = { "who": "sys", "t": "A brass tag from Weekend, with a hole for a string. It's blank on one side. On the other, very small, somebody has scratched 'ON HOLIDAY'. It's turned to face the wall during working hours.", "to": "" }
	n["den_k_clinker"] = { "branch": [["clinker==made | clinker==reached", "den_k_ck_2"], ["rw_drop", "den_k_ck_3"], ["clinker==waited | rw_cop", "den_k_ck_1"], ["", "den_k_ck_4"]] }
	n["den_k_ck_3"] = { "who": "sys", "t": "A small stand, the right size for a copper coil, with no coil on it. The ticket says: 'MISLAID, on Clinker, in the dark, through carelessness.' It has been signed, and dated, and framed.", "to": "" }
	n["den_k_ck_4"] = { "who": "sys", "t": "A coil of copper, out of Quill's own workings. It was very nearly offered to somebody on Clinker. 'I took it out to look at,' says Quill, 'and then I couldn't seem to put it back in. I'd got as far as thinking whose it was.'", "to": "" }
	n["den_k_ck_1"] = { "who": "sys", "t": "A coil of copper, out of Quill's own workings. It was offered to somebody on Clinker, and nobody there ever asked for it. 'I couldn't put it back in,' says Quill. 'It's been a present. One can't un-be that.'", "to": "" }
	n["den_k_ck_2"] = { "who": "sys", "t": "A coil of copper, brand new, from the ship's stores. The ticket says: 'SPARE, for Quill. NOT FITTED.' And under that, in the same neat hand: 'Leave it. I like the draught.'", "to": "" }
	n["den_k_went"] = { "who": "sys", "t": "A spoon. It came aboard from the String, and isn't a gift. They were very clear about that. It's only the extra one. It has worn quite thin on the left-hand side.", "to": "" }
	n["den_k_went_s"] = { "who": "sys", "t": "One clay jar of water, full to the brim. It's exactly what a night's work would cost. You haven't drunk it, and you haven't poured it away. Quill tops it up, for the evaporation, and doesn't discuss it.", "to": "" }
	n["den_k_reach_c"] = { "who": "sys", "t": "A cutting, in a jar. It wants to be kept wet and told things. It's got one more leaf than it had when you heard about the weather. In thirty years it'll be a ship.", "to": "" }
	n["den_k_reach"] = { "who": "sys", "t": "A bun, in its wrapper, from a vending machine that wanted you to have it. The date on it has gone by. Neither of you has felt able to say so.", "to": "" }
	return n

static func weave(n: Dictionary) -> void:
	# the pair, once there is one
	n["den_mitten_1"] = n["ewr_k_knitting"]
	n["den_mitten_2"] = { "who": "sys", "t": "Two small mittens from Tycho Relay. They were knitted on the same night, and never knew. Quill has pinned them together at the cuff, so that neither can get lost without the other one noticing.", "to": "" }
	n["ewr_k_knitting"] = { "branch": [["ro_mitten", "den_mitten_2"], ["", "den_mitten_1"]] }
