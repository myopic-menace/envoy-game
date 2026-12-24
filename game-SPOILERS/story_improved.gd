extends RefCounted

# More to do at the games table (story_den.gd). Quill has improved some of the games: each is
# the same game with one thing about it changed. And there's a whole evening of it: three games
# out of a hat, and a prize to send you to bed with.
#
# An improved game is started as its name with a "+" on the end ("!mini:tumble+>den").
# State: tw_<kind> once an improved game has been won; den_last, the last thing played;
# den_eve, how many evenings; den_pr, how many prizes. None of it touches the journey.

# kind: [what Quill has done to it, what to aim for, the rule in the words on the card]
const GAMES := {
	"tumble": ["Tumble, but backwards", 1, "Whoever takes the last stone LOSES. They go first; it's only fair.\n\nTake one, two or three. Everything you know about this game is now the wrong way round."],
	"darts": ["Darts, on a rope", 1, "The board's hung up on a rope, and somebody's given it a push.\n\n{steer}: move your aim. {A}: throw.\n\nAim for where it's going to be. Dolores has the same board, and she's having a wonderful time."],
	"carry": ["The carrying game, with a fish", 60, "It's the same jar. There's a fish in it.\n\n{steer} left and right: lean against the sway.\nHold {A}: stand still until it settles. The fish won't.\n\nWhen the water goes dark on one side, that's where it's about to jump."],
	"radio": ["Sol's radio, with the dial moved", 115, "Everything's somewhere else.\n\n{steer} left and right: tune.\n{steer} up and down: turn the aerial.\n\nHold it steady when it comes in clear. It's never in the same place twice."],
	"pack": ["The locker, half packed", 150, "Quill has made a start for you, and Quill has used rivets. Two things are staying where they are.\n\n{steer}: move what you're holding.\n{X}: turn it round. {A}: put it there.\n{L1} and {R1}: hold something else.\n\nIt does all go in. It's different every time."],
	"hats": ["Where's Dab, until you lose Dab", 5, "The same game, with no end to it. It gets quicker every round, and it stops the first time you lift the wrong hat.\n\n{steer} left and right: choose. {A}: lift it.\n\nFive is very good. Nobody knows what's after twelve."],
	"waltz": ["The Weekend Waltz, with the curtain down", 70, "The curtain's stuck, and it's stuck across the front of the triangles. You'll see them go in. You won't see them come out.\n\nPress {A} when each one reaches the ring.\n\nIt's still ONE, two, three back there."],
	"march": ["The Weekend March, at the double", 70, "It's the same march. They're late for something.\n\nPress {A} as each triangle reaches the ring."],
	"hum": ["The humming game, backwards", 2, "You'll hear a tune. Hum it back from the END to the beginning.\n\n{steer}: touch the crystal on that side.\n\nIf you go wrong you'll hear it again, forwards. Three tunes."],
	"skiff": ["Another canyon", 1, "It's a new canyon every time, and Tully hasn't seen it either.\n\n{steer} left and right: steer. Up: lean into it. Down: ease off.\nHold {A}: brake hard, before a gate.\n\nThe pale streaks are wind. The rocks still don't move."],
	"shoals": ["The Shoals, with a cat", 40, "Magnus would like to sit on the console. He's going to.\n\n{steer}: thrust. Hold {A}: brake.\n\nYou'll be told which button he has his eye on. Push the other way. It's no good asking him to get down."],
	"walk": ["Hull repair, in the dark", 30, "Quill has turned off the Sun. There are three panels to mend, and they've been moved.\n\n{steer}: thruster puffs. Hold {brake}: brake.\n{A} at a panel: start the repair.\n\nYou've got a lamp, and it only reaches so far. Watch for a red blink."],
	"dive": ["The descent, on the turn of the tide", 12, "There's a current. It goes one way for a while, and then it thinks better of it.\n\n{steer}: suit jets. Hold {brake}: brake.\n{A} at a recorder: see to it.\n\nWait for it to go your way. It's a great deal cheaper."],
	"cook": ["The Great Pot, for somebody with a train", 4, "Six steps, and Odo's train goes in two minutes. Everything's quicker. The pot's quicker. Nobody knows how he's done that to the pot.\n\nIt only takes {A} and {steer}."],
	"catch": ["Hold the basket, it's Pinch's birthday", 70, "She's invited her family. All of it.\n\n{steer} left and right: run.\n\nCatch the fish. Let anything with claws go by: a crab in the basket lets some of the fish out again."],
	"board": ["Shuffleboard, with the pies out", 90, "Lunch has put three pies on the board to cool.\n\n{steer} up and down: move along.\nHold {A}, and let go: slide it.\n\nIt's still thirty that you want. Try not to surprise a pie."],
	"cues": ["The noises, after a tidy", 16, "Crackle has been told to keep the table tidy. Crackle tidies it after every line.\n\n{steer}: make the noise on that side, as they reach the ring.\n\nIt's the same script. Nothing's where you left it."],
	"floor": ["The floor is lava, against Pell", 1, "Pell wants the chalk too. First to eight.\n\n{steer}: hop.\n\nShe's quick, and she has never once been burnt. Get between her and the corners."],
}

# Ordinary, good and not so good, for any of them.
const WON := [
	"That's the way to do it, Ambassador. I'd thought that I'd made it impossible. I'll have a word with myself.",
	"Beautifully done. I've written 'too easy?' beside it, and I've underlined the question mark.",
	"There. And they said that it couldn't be improved. They said it in writing.",
	"I was cheering, Ambassador. It's a setting. I'd forgotten that I had it.",
]
const LOST := [
	"I may have over-improved it. I'll sand the edges off.",
	"Not this time. I'd like you to know that it beat me four times this morning, and I built it.",
	"Well. We've learned something. I've put down 'something'.",
	"So near! I say that every time, but it's sometimes true.",
]
# The first time each one's won, whoever it belongs to has heard about it.
const FIRST := {
	"tumble": ["tik", "BACKWARDS? Sixty years I've been trying to take the last stone, and all that time I might have been trying not to! Do you know how many games I've WON?"],
	"darts": ["dolores", "Quill put it on a ROPE? Why have we never had it on a rope? We've GOT rope! We've got nothing BUT rope! Kwame! KWAME! Fetch the ladder!"],
	"carry": ["quill", "I wrote to ask whether anybody had ever carried a jar with a fish in it. They replied that it had happened once, and that they still talk about the fish."],
	"radio": ["sol", "You found it when it MOVED? Grandad says the sky's always moving and you've only got to be patient. I'm not patient. I'm going to turn the dial until it comes OFF."],
	"pack": ["bex", "Quill used RIVETS? In a LOCKER? ...I've never been so proud of anybody. Tell it to do the edges next time. No, don't. You'd never get your socks out."],
	"hats": ["dab", "You did FIVE! In a ROW! I've run out of places to be! I'm going to have to learn to be a different SHAPE!"],
	"waltz": ["doris", "With the curtain down, dear? We did a whole season like that. We thought that they'd all gone home. When it came up again there were twice as many."],
	"march": ["monday", "At THAT lick? HA! That's how it's MEANT to go! They slowed it down for Lunch! He gets a stitch!"],
	"hum": ["onlyjust", "You did it from the WRONG END! Now I can't stop hearing it! It's going to be stuck in me for a hundred YEARS! Do another one!"],
	"skiff": ["tully", "A canyon that I've never SEEN? You beat me down a canyon that NOBODY'S ever seen? Send me the map. Don't send me the map! Send me the START!"],
	"shoals": ["mags", "With a cat on the console? That's not a handicap, love. That's just flying. Mine does the docking. I only sign for it."],
	"walk": ["quill", "All three, in the dark. I've turned the Sun back on. There were some letters about it."],
	"dive": ["quillon", "You waited for the TIDE! Everybody fights it! I fought it for eleven years! It isn't even cross with you, it's only going HOME!"],
	"cook": ["odo", "In TWO MINUTES? I caught the train. I'm ON the train. I have wept on a stranger. She's asked for the recipe."],
	"catch": ["ilu", "All of Pinch's family, and you never dropped a fish! Well. You dropped some fish. She says thank you for having them. She says that her uncle's still in your boot."],
	"board": ["lunch", "You went BETWEEN them! They never felt a thing! I've told the custard one all about it, and it's gone all WOBBLY!"],
	"cues": ["crackle", "You did it with everything in the WRONG PLACE? That's what it's like for me every DAY! They keep on TIDYING!"],
	"floor": ["pell", "You BEAT me? Nobody beats me! ...That's all right. I let you. I didn't let you. Can we go again? I'll let you this time."],
}

# What there is in the hat at the end of an evening. One each time that all three are won.
const PRIZES := [
	"It's a paper crown. It has been measured. Quill must have done it while you were asleep.",
	"It's a certificate. 'FOR CONSPICUOUS HAVING A GO.' The seal's real. You'd rather not know which treaty it came off.",
	"It's a teaspoon with a ribbon round it. 'The big spoons are for ordinary Tuesdays,' says Quill.",
	"It's a very small cup, with two handles. It's an egg cup, with an extra handle. The handle's still warm.",
	"It's a medal. It says 'SWIMMING, 25 METRES'. 'It was in the drawer when I came,' says Quill. 'I've always wanted to give it to somebody.'",
	"It's a sash. It says 'MISS LUNAR FREIGHT 2688'. You both agree that it's a good colour on you.",
	"It's a jar with the lid on, and nothing inside. The label says 'APPLAUSE'. You take off the lid. Quill claps, once, and looks away.",
	"It's a ticket, to be exchanged for one (1) argument that you'd like Quill to let you win. There's no expiry date. Quill has checked that twice.",
	"It's a rubber duck, in a captain's hat. The hat's been darned.",
	"It's a badge: 'I HAVE MET MYSELF AND I WAS FINE'. You decide not to ask what the others said.",
	"It's half a biscuit, in tissue paper. The cats have clearly been consulted.",
	"It's a photograph of you, with your tongue out, concentrating. It's in a silver frame. 'I have the negative,' says Quill, 'and I shall never part with it.'",
]
const SOME := [
	"Two out of three. There's no prize for two, but there's a round of applause, and it goes on for longer than you'd think.",
	"Two! I'd call that an evening. Nobody ought to win everything. One gets asked to give talks.",
]
const FEW := [
	"One out of three, and we laughed at all of them. I counted. I laughed four times. It's a personal best.",
	"One. It was a good one, though. I shall describe it to people as though there'd been three.",
]
const NONE := [
	"Not one of the three! Do you know how unlikely that is? I do. I'd rather not say. Goodnight, Ambassador.",
	"None at all. I think that it was the lighting. I'll speak to the lighting.",
]

static func trim(k: String) -> String:
	return k.trim_suffix("+")

# The things that somebody has played, and what may come out of the hat.
static func played(s: Dictionary, all: Array) -> Array:
	return all.filter(func(k): return s.get("pl_" + k, false))

static func hat(s: Dictionary, all: Array) -> Array:
	var ks := played(s, all)
	ks.shuffle()
	return ks.slice(0, 3).map(func(k): return k + "+" if GAMES.has(k) and randf() < 0.5 else k)

static func won(k: String, result: int, points: int) -> bool:
	match k:
		"skiff":
			return result >= 25 # she wasn't first
		"darts":
			return result >= 100
	return points >= int(GAMES[k][1])

# Out of the hat, nobody has to break a record: a decent go at it will do.
static func fair(k: String, record: int) -> int:
	return { "tumble": 1, "hats": 4, "floor": 8, "cues": 14, "board": 80, "cook": 4, "hum": 2, "skiff": 40, "shoals": 35, "walk": 20, "dive": 20, "pack": 150, "radio": 90, "darts": 100 }.get(k, int(record * 0.75))

# Where an improved game goes when it's over.
static func after(s: Dictionary, k: String, good: bool) -> String:
	if good and not s.get("tw_" + k, false):
		s["tw_" + k] = true
		return "den_i_%s" % k
	return "den_i_%s%d" % ["won" if good else "lost", randi() % (WON.size() if good else LOST.size())]

static func slate(s: Dictionary, page: int) -> String:
	var out: Array[String] = ["WITH IMPROVEMENTS"]
	for k in GAMES.keys().slice(page * 9, page * 9 + 9):
		if s.get("pl_" + k, false):
			out.append("%s: %s." % [GAMES[k][0], str(s.get("name", "Ev")).to_upper() if s.get("tw_" + k, false) else "NOBODY YET"])
	if out.size() == 1:
		out.append("Nobody yet, and nothing to have a go at.")
	return "\n".join(out)

# Between the games of an evening, and after the last of them. How many so far, how many won.
static func between(s: Dictionary, next: String, name_: String, done: int, wins: int) -> Dictionary:
	if next != "":
		var what: String = str(GAMES[trim(next)][0]) if next.ends_with("+") else name_
		var lead: String = ["Three games, out of the hat. No peeking; I've got my eyes shut as well.", "That's one.", "That's two, and there's the one left."][done]
		return { "who": "quill", "t": "%s %s it says: '%s.'" % [lead, ["The first", "The next", "The last"][done], what], "ch": [
			{ "t": "Let's have it.", "to": "!evening:on" }, { "t": "I think that I'll turn in.", "to": "!evening:off" }] }
	s["den_eve"] = int(s.get("den_eve", 0)) + 1
	var n := int(s["den_eve"])
	if wins < 3:
		var l: Array = [NONE, FEW, SOME][wins]
		return { "who": "quill", "t": l[n % l.size()], "to": "den_hub" }
	var p := int(s.get("den_pr", 0))
	s["den_pr"] = p + 1
	var t := ["All three. ALL three! Quill goes to a cupboard, and comes back with something behind its back.", PRIZES[p % PRIZES.size()]]
	if p + 1 == PRIZES.size():
		t.append("That was the last thing in the cupboard. Quill looks into it for some time. 'I'll have to go round again,' it says. 'I'm sure that they'd like to be won twice.'")
	return { "who": "sys", "t": t, "to": "den_hub" }

static func nodes(slates: Dictionary) -> Dictionary:
	var n := { }
	for k in GAMES:
		n["den_i_" + k] = { "who": FIRST[k][0], "t": FIRST[k][1], "to": "den_i_star" }
	# somebody who hasn't been met yet can't very well ring up about it
	n["den_i_shoals_q"] = { "who": "quill", "t": "Home, all three legs, with Magnus on the console. He's washing. I believe that he thinks he did it.", "to": "den_i_star" }
	n["den_i_shoals_m"] = n["den_i_shoals"]
	n["den_i_shoals"] = { "branch": [["mags_done", "den_i_shoals_m"], ["", "den_i_shoals_q"]] }
	n["den_i_star"] = { "who": "sys", "t": "Quill crosses out NOBODY YET on the slate, and writes your name in, and draws a small star beside it. It isn't a very good star. It's Quill's first.", "to": "den_hub" }
	for i in WON.size():
		n["den_i_won%d" % i] = { "who": "quill", "t": WON[i], "to": "den_hub" }
	for i in LOST.size():
		n["den_i_lost%d" % i] = { "who": "quill", "t": LOST[i], "to": "den_hub" }
	n["den_impr"] = { "branch": [["den_i_met", "den_impr_l"], ["", "den_impr_1"]] }
	n["den_impr_1"] = { "who": "quill", "set": ["den_i_met"], "t": [
		"I've been improving some of the games, Ambassador. Only in the evenings. I've taken one thing about each of them and changed it.",
		"I did try to improve the tray, and I tried to improve Slow Air. I put them both back as they were, and I apologised."], "to": "den_impr_l" }
	var which := []
	for w in slates:
		var ks: Array = slates[w][1].filter(func(k): return GAMES.has(k))
		which.append({ "t": { "table": "One for the table.", "band": "One in company.", "out": "One out of doors." }[w], "if": " | ".join(ks.map(func(k): return "pl_" + k)), "to": "den_impr_" + w })
		var ch := []
		for k in ks:
			ch.append({ "t": GAMES[k][0] + ".", "if": "pl_" + k, "to": "!mini:%s+>den" % k })
		ch.append({ "t": "Something else.", "to": "den_impr_l" })
		n["den_impr_" + w] = { "who": "quill", "t": { "table": "I've sanded these. Which one?", "band": "They were very good about it. They only asked me why. Which one?", "out": "I did check the rocks. They're the same rocks. Which one?" }[w], "ch": ch }
	which.append({ "t": "Something else.", "to": "den_hub" })
	n["den_impr_l"] = { "who": "quill", "t": "Mind the edges. What sort of thing would you like?", "ch": which }
	return n
