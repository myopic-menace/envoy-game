extends RefCounted

# What keeps the second go from being the first go over again. Kiran's three runs and Noor's
# three walls each have something of their own to them, and the people at a debate say what
# they made of your answer. minigames.gd looks here; none of it is kept in the save.

# Where the activity is going next says which one it is: [what it's called, the words on the card].
const CARDS := {
	"kc_1b": ["Flight: seed potatoes", "Thirty kilos of potatoes, and the net has come undone. They're going the same way as we are, more or less.\n\n{steer}: thrust. You keep drifting.\nHold {A}: brake.\n\nTwo docks. Pick up what you can: each potato is a second back. The pale streaks are a current. It goes the long way round, and it'll carry you."],
	"kc_2b": ["Flight: one cello", "It's strapped down, and it hums when you brake.\n\n{steer}: thrust. You keep drifting.\nHold {A}: brake, in short dabs. If the ring round you fills up, the strings go, and that's two seconds.\n\nTwo docks. Letting go settles it. So does turning round and pushing the other way."],
	"kc_3b": ["Flight: one passenger", "He used to sell lamps out here. Some of them are still up, and none of them are lit.\n\n{steer}: thrust. You keep drifting.\nHold {A}: brake.\n\nTwo docks, and he's in no hurry. Go close by a lamp and it'll come on. It's worth two seconds, and he'd like it."],
	"ns_1b": ["The primer", "Somebody learned to read from this. Four lines, and each one wants something different.\n\nFill in a mark, put a line together, find the line for a picture. The last one's only reading.\n\n{steer}: choose, and see where else a mark was used. {A}: that one."],
	"ns_2b": ["The verse nobody sings", "It's from the same recordings, and it's never been sung to anybody.\n\nThree phrases. One has a hole in it, one has to be found, and one's only to be read.\n\n{steer}: choose, and hear where else a mark was sung. {A}: that one."],
	"ns_3b": ["The rubbing", "It's charcoal on paper, and the paper's been folded. You've seen these marks before.\n\nThree lines. Put one together, find one from its picture, and read the last.\n\n{steer}: choose, and see where else a mark was cut. {A}: that one."],
}

# ---------------------------------------------------------------- Flying
# Another pair of docks each time, and something about the load. "way" is the current: a bend
# or two of open space, well clear of the rocks, that carries you along.
const RUNS := {
	"kc_1b": { "load": "spuds", "worth": 1.0, "for": "the potatoes", "at": [34.0, -30.0, 42.0, -38.0, 26.0], "legs": [
		{ "start": Vector2(560, 330), "target": Vector2(90, 120), "rocks": [[400, 250, 26, 6, 14], [250, 190, 24, -8, -16]] },
		{ "start": Vector2(90, 120), "target": Vector2(550, 130), "rocks": [[210, 170, 30, 8, 12], [320, 110, 26, -8, 14], [430, 180, 30, 6, -14]], "floor": 270.0, "sides": Vector2(170, 440),
			"way": [Vector2(90, 190), Vector2(130, 335), Vector2(470, 335), Vector2(545, 215)] }],
		"find": ["One potato!", "That one's got an eye on us, Ambassador.", "Two in one go would have been showing off."],
		"in": ["That's the first dock. I've put my foot against the net."] },
	"kc_2b": { "load": "cello", "worth": 2.0, "for": "the post", "at": [78.0, -74.0, 66.0], "legs": [
		{ "start": Vector2(70, 90), "target": Vector2(330, 320), "rocks": [[190, 250, 28, 6, -10], [360, 170, 26, -8, 10]] },
		{ "start": Vector2(330, 320), "target": Vector2(570, 90), "rocks": [[420, 300, 24, -4, -12], [480, 170, 26, 6, 10], [370, 150, 22, 8, -8]] }],
		"twang": ["That was an A. It used to be an A.", "It's all right. It's only sulking. In D minor.", "I've told it that we're nearly there. I've told it twice."],
		"in": ["Very smooth. It only hummed when I did."] },
	"kc_3b": { "load": "lamps", "worth": 2.0, "for": "the lamps", "at": [62.0, -58.0, 54.0], "legs": [
		{ "start": Vector2(320, 340), "target": Vector2(80, 90), "rocks": [[220, 260, 26, 8, -8], [200, 130, 24, -6, 10]] },
		{ "start": Vector2(80, 90), "target": Vector2(560, 310), "rocks": [[200, 210, 26, 8, 12], [330, 220, 30, -8, 10], [440, 300, 26, 6, -12]], "roof": 130.0,
			"way": [Vector2(140, 60), Vector2(520, 60), Vector2(594, 110), Vector2(590, 250)] }],
		"find": ["He says that's one of his. He says that it wants a clean.", "Another! He's got up to look.", "He's stopped telling me the prices, Ambassador."],
		"in": ["He says thank you. He says that he'd forgotten how far it was."] },
}
# The same offer on the hardest leg of the flights that were here already: through the rocks, where
# whatever's been dropped is, or round the edge with the current behind you.
const WAY_PILOT := [Vector2(140, 60), Vector2(520, 60), Vector2(594, 110), Vector2(590, 250)]
const WAY_LAND := [Vector2(150, 80), Vector2(520, 80), Vector2(594, 122), Vector2(590, 240)]

# How strongly a current takes you, and how wide it is.
const PULL := 80.0
const WIDE := 24.0

# Which way the current runs at a place, or nothing if you're not in it.
static func current(way: Array, at: Vector2) -> Vector2:
	var how := WIDE
	var run := Vector2.ZERO
	for i in way.size() - 1:
		var q := Geometry2D.get_closest_point_to_segment(at, way[i], way[i + 1])
		if at.distance_to(q) < how:
			how = at.distance_to(q)
			run = (way[i + 1] - way[i]).normalized() + (q - at) / WIDE * 0.35
	return run

static func shape(way: Array) -> float:
	var long := 0.0
	for i in way.size() - 1:
		long += way[i].distance_to(way[i + 1])
	return long

static func along(way: Array, far: float) -> Vector2:
	for i in way.size() - 1:
		var l: float = way[i].distance_to(way[i + 1])
		if far <= l:
			return way[i].lerp(way[i + 1], far / l)
		far -= l
	return way[-1]

# ---------------------------------------------------------------- Under the sea
# Things that live down there. They're nobody's job. Stop beside one, and it'll have a look at you.
const LIVES := [
	[Vector2(82, 236), "light_jelly", 40.0, "They've come to see your lamp! They think it's one of them! Don't tell them!"],
	[Vector2(566, 268), "fun_boot_wet", 34.0, "That's MY BOOT! I lost that in my second year! There's somebody LIVING in it!"],
	[Vector2(414, 226), "glow_coral_b", 42.0, "Oh, it's opened! It never opens for me! I expect I talk too much!"],
]

# ---------------------------------------------------------------- Reading
# "how" is what you do with it. Without one, you say what a line means. "gap": which mark is
# missing. "say": put the line together. "pick": which line it'll be. "order": which came first.
const PRIMER := [
	{ "how": "gap", "ex": [[[6, 6, 3], "The children sleep."], [[8, 3], "The guest sleeps."], [[6, 2], "The child leaves."]],
	 "means": "The guests leave.", "q": [8, 0, 2], "opts": [8, 2, 6, 3], "a": 0,
	 "why": "Twice over, for more than one. There's a drawing in the margin: two guests, and one hat." },
	{ "how": "say", "ex": [[[5, 1, 2], "Water does not flow."], [[8, 7, 1], "The stranger drinks water."], [[6, 3], "The child sleeps."]],
	 "means": "The child does not drink water.", "q": [5, 6, 7, 1], "tray": [6, 1, 5, 3, 7],
	 "why": "'Not' goes at the front, and the rest carry on as though nothing had happened." },
	{ "how": "pick", "ex": [[[8, 3], "The stranger sleeps."], [[8, 7, 1], "The guest drinks water."], [[6, 2], "The child leaves."]],
	 "ask": "There's a picture of somebody with a suitcase, going out at a gate, and waving. They're a good deal taller than the child. Which line goes under it?", "opts": [[8, 2], [8, 3], [6, 2], [6, 7, 1]], "a": 0,
	 "why": "A guest, or a stranger. It's the same mark, and the picture doesn't say which." },
	{ "ex": [[[8, 7, 1], "The guest drinks water."], [[5, 1, 2], "Water does not flow."], [[6, 2], "The child leaves."]],
	 "q": [5, 8, 2], "opts": ["The guest does not leave.", "The stranger does not flow.", "The child does not leave.", "The guest does not drink."], "a": 0,
	 "why": "One mark does for 'flow' and for 'leave'. People can't flow, so it's the other one." },
]
const VERSE := [
	{ "how": "gap", "ex": [[[11, 14], "We sing."], [[21, 14], "The gardeners sing."], [[24, 11, 14], "We do not sing."]],
	 "means": "The gardeners do not sing.", "q": [0, 21, 14], "opts": [24, 11, 13, 16], "a": 0,
	 "why": "'Not', at the front, and slowly. It's the same song. It's only that nobody sings this part." },
	{ "how": "pick", "ex": [[[11, 27], "We wait. (And then there's nothing at all.)"], [[11, 14], "We sing."], [[21, 14], "The gardeners sing."]],
	 "ask": "Next on the recording: all of them stop, and wait. Then all of them sing. Which line is that?", "opts": [[11, 27, 14], [11, 14, 27], [24, 11, 14], [21, 27, 14]], "a": 0,
	 "why": "The quiet part has a mark of its own, the same as everything else." },
	{ "ex": [[[26, 14], "You sing."], [[11, 27], "We wait."], [[11, 14], "We sing."]],
	 "q": [11, 27, 26, 14], "opts": ["We wait, and you sing.", "You wait, and we sing.", "We sing, and you wait.", "You sing, and we sing."], "a": 0,
	 "why": "It doesn't say who 'you' is. You both look for it. It isn't anywhere." },
]
const RUBBING := [
	{ "how": "say", "ex": [[[51, 54], "We listen."], [[56, 52], "No tending."], [[51, 57], "We come."]],
	 "means": "We do not tend.", "q": [51, 56, 52], "tray": [56, 54, 52, 57, 51],
	 "why": "Who, and then 'not', and then what. Whoever cut this never once changed the order." },
	{ "how": "pick", "ex": [[[51, 57], "We come. (A small ship above a world.)"], [[56, 52], "No tending. (An open, empty hand.)"], [[51, 54], "We listen."]],
	 "ask": "Here's a picture of a small ship above a world. Beside it, there's an open, empty hand. Which line was next to that?", "opts": [[51, 56, 57], [51, 57], [51, 56, 54], [51, 54, 57]], "a": 0,
	 "why": "The ship is 'come', and the empty hand is 'not'. It's the line that you know." },
	{ "ex": [[[51, 56, 57], "We do not come."], [[52, 58], "Tending, unless. (A hand, held back.)"]],
	 "q": [51, 56, 57, 58], "opts": ["We do not come, unless.", "We come, unless.", "We do not tend, unless.", "We do not come now."], "a": 0,
	 "why": "There's one more mark on the end, very faint. After that, the stone's worn smooth." },
]
const WALLS := { "ns_1b": PRIMER, "ns_2b": VERSE, "ns_3b": RUBBING }

# ---------------------------------------------------------------- What the room made of it
# One line for each answer, in the order that they're written in minigames.gd: what it did,
# from somebody on the floor. Never who's right about the question itself.
const ROOM := {
	"debate": [
		["She said 'the oldest', and she can't say where.", "So it isn't like that everywhere. That's one place, anyway.", "I know what you mean. I'm not sure that a host would.", "But she gave a reason. What's wrong with the reason?"],
		["Wait, she's dropped 'always'. I'd missed that!", "She hasn't answered that one. I'd like her to.", "That was fair. I'll listen to the next one.", "Which rules? You could say that about anything."],
		["Oh! You could just TELL them why.", "It's a risk, all right. She was asking about their honour.", "It's easier to trust somebody who'll admit it.", "It's a debate about dinner. It IS our business."],
		["No neat answer. I can believe that one.", "True. But what would you actually do?", "And when there isn't a scanner?", "It happened to my flatmate. Twice."],
		["So there IS a rule. It's only a harder one.", "Good question. I wanted the answer as well.", "Untidy, and says so. I can work with that.", "She'll want to know why. So do I."]],
	"gdebate": [
		["It's true about the lectern! It's two paces high!", "Nine hundred years! Is there a rule about that?", "Gave him that one, and never blinked. Go on, then.", "He's got the forms, though. What about the forms?"],
		["The same rule for everybody, and it lets some of us in. Huh.", "Ha! He didn't like that. He didn't answer it, either.", "Nobody's trying to lose the rules, then. Good.", "ONLY words? At the FAIR?"],
		["So it isn't about the doors. It's about who gets to say.", "He looked down. I saw him do it!", "Fair's fair. It IS a good wage.", "Somehow? How, though?"],
		["He's right about the law. So now it's about the law.", "I know who strung those lanterns. We all do!", "He's kept to every rule. Somebody had to say so.", "If that one doesn't count, which ones do?"]],
	"fdebate": [
		["Fifty ships won't hear any better than one. Voss granted that.", "It's a good line. It isn't a number.", "They agree about the trouble. It's only the cure.", "It is, though. That's why they're asking."],
		["'Leave when you're asked.' So that's the lesson. I've got that.", "Somebody needed us, and somebody didn't. Which, though?", "No promises. I trust that more than a promise.", "That's a date. It isn't an answer."],
		["So it only works because there's one. I'd not thought of that.", "Luck's honest. You can't train for it, though.", "That was an offer. Somebody write down that it was an offer.", "There's a whole Academy up there that does it."],
		["We don't look at it, so we don't count it. That went home.", "That's about the Meridian. The question was about us.", "Nobody's pretending. You don't often get that in here.", "You can't say that to Tanaka. Not in here."]],
}
# On the way out, if it went well: what you told your examiners once, coming back to you.
const CREED := {
	"guest": "On the way out, somebody says to somebody else, 'It's their world, so it's their answer. That's what that was about.'",
	"guardian": "On the way out, somebody says to somebody else, 'People first, and then the paper. That's what that was about.'",
	"bridge": "On the way out, somebody says to somebody else, 'You tell the people that it falls on. That's what that was about.'",
}

static func room_line(kind: String, rounds: Array, n: int, o: Array) -> String:
	for i in rounds[n][1].size():
		if rounds[n][1][i][0] == o[0]:
			return ROOM[kind][n][i]
	return ""
