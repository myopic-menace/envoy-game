extends RefCounted



const Story = preload("res://story.gd")
const Cook = preload("res://games_cook.gd")
const Race = preload("res://games_race.gd")
const Fix = preload("res://games_fix.gd")
const Improved = preload("res://story_improved.gd")
const Again = preload("res://games_again.gd")
# Games that keep themselves to themselves: each has begin, update and draw.
const PARTS := {
	"pack": preload("res://games_pack.gd"), "catch": preload("res://games_catch.gd"),
	"hats": preload("res://games_hats.gd"), "floor": preload("res://games_floor.gd"),
	"cues": preload("res://games_cues.gd"), "board": preload("res://games_board.gd"),
	"drift": preload("res://games_drift.gd"), "slip": preload("res://games_slip.gd"),
}
var part = null
# From the games table only: the same game with one thing about it changed (story_improved.gd).
var twist := false

var main
var kind := ""
var t := 0.0
var play_t := 0.0
var done := false
var cancelled := false
var result := 0
var points := 0 # what goes on the slate aboard; the result, unless an activity says otherwise
var summary := ""
var phase := "intro"
var struggle := 0

const C_AQUA := Color("a8e4f2")
const C_LAV := Color("c4bbe8")
const C_TEXT := Color("f0f4fa")
const C_DIM := Color("97a5bc")
const C_INK := Color("17263e")
const C_GOOD := Color("86dccb")
const C_BAD := Color("efa8c8")
const C_AMB := Color("ffd27a")

const INTRO := {
	"pilot": ["Flight: docking", "Bring the ship to rest inside each docking ring.\n\n{steer}: thrust. There is no air, so you keep drifting.\nHold {A}: brake.\n\nArrive slowly. Hitting rock costs time. Somebody has dropped their parcels: pick one up, and it's two seconds back.\n\nThe last dock has two ways to it. The pale streaks are a current: it goes round the rocks, and carries you."],
	"walk": ["Spacewalk: hull repair", "Three hull panels are damaged, each in its own way. Repair them, then return to the airlock.\n\n{steer}: thruster puffs (uses propellant).\nHold {brake}: brake (uses more).\n{A} at a panel: start the repair.\n\nSmall puffs. Let yourself drift. If you see a spare canister going past, it's ours."],
	"debate": ["Debate practice", "The motion: 'A guest must always finish what is on their plate.'\nInstructor Odile argues for. You argue against.\n\nEach turn, pick the reply that answers what she actually said. Dodging loses ground.\nConceding a fair point costs nothing and earns credibility."],
	"land": ["Mountain approach", "Kiran's courier, your hands. Bring her to rest inside each marker ring on the way up the valley.\n\n{steer}: thrust. The air is thin: you keep drifting, and she pulls left.\nHold {A}: brake.\n\nArrive slowly, and watch the snow for gusts. Clipping rock costs time. Any post you pick up on the way gives you two seconds back. At the top there's a tail wind, if you'd sooner go round."],
	"song1": ["The dusk song", "Noor has cut the song into phrases and marked the ones she is sure of.\n\nWork out what the new phrase says from the pattern. Three phrases, and she missed a bit of the last one.\n\n{steer}: choose, and hear where else a mark was sung."],
	"song2": ["The Choir", "It is speaking slowly, for you. Noor writes each phrase as it comes.\n\nWork out what the new phrase says. Three phrases. After the first, it stops, and it waits for you to say one back.\n\n{steer}: choose, and hear where else a mark was sung."],
	"dive": ["The descent", "Three of Quillon's recorders hang on lines in the kelp. Read each one, then return to the bell.\n\n{steer}: suit jets (uses air).\nHold {brake}: brake (uses more).\n{A} at a recorder: see to it. Each one needs something different.\n\nThe big bubbles are good air. Swim through them."],
	"cook": ["The Great Pot", "Six steps to a stew, and each one is a different thing to do. It says what at the top.\n\nIt only takes {A} and {steer}. There's time. A step that goes wrong is still stew.\n\nOdo gets louder. Do not look at Odo."],
	"skiff": ["The Canyon Run", "Three gates, and the third is the line. First one down wins.\n\n{steer} left and right: steer. You keep drifting.\n{steer} up: lean into it. Down: ease off.\nHold {A}: brake hard.\n\nThe pale streaks are wind: get into them. Go through a gate too fast and you'll be wearing it. The rocks do not move for anyone."],
	"pack": ["The locker", "Nine things that people have given you, and one locker.\n\n{steer}: move what you're holding.\n{X}: turn it round. {A}: put it there, or pick it up again.\n{L1} and {R1}: hold something else.\n\nPut one thing down on top of another and they'll change places. It does all go in. Quill has done the sum."],
	"catch": ["Hold the basket", "She's got a boat full of fish and a very short morning. She throws them. You catch them.\n\n{steer} left and right: run.\n\nThe rings on the boards show where the next one's coming down. If it has claws, let it go by. If it's her lunch, don't."],
	"hats": ["Where's Dab?", "Dab goes under a hat, and then all the hats run about.\n\nKeep your eye on the right one. Two eyes, if two is all you've got.\n\n{steer} left and right: choose. {A}: lift it.\n\nFive rounds. They get quicker. So do the feet."],
	"floor": ["The floor is lava", "You know this one. In Anvil the floor's only warm, but they've never let that stop them.\n\n{steer}: hop.\n\nWhen a square starts to glow, get off it. Pick up the chalk while you're there. Twelve pieces, or until the bell goes.\n\nPell's never been caught. Hopping where Pell hops isn't cheating."],
	"board": ["Shuffleboard", "Six discs, and a board with numbers on it. The further you slide them, the more they're worth, until they go off the end and aren't worth anything.\n\nEverybody in town has thirty. The thing is to finish with thirty as well.\n\n{steer} up and down: move along.\nHold {A}, and let go: slide it.\n\nThey'll knock into one another. If you've got too many, that's how you get rid of some."],
	"cues": ["The noises", "It's a script, and it's going past. Wherever there's a ring in it, there's a noise missing.\n\nThe words will tell you which noise. There are four on the table: one on the left, one at the top, one on the right and one at the bottom.\n\n{steer}: make the noise on that side, as they reach the ring.\n\nIf it's the wrong noise, don't worry. They'll manage. They've had sixty years of it."],
	"tumble": ["Tumble", "Twenty-one stones. On your turn, take one, two or three.\nWhoever takes the last stone wins. You go first.\n\nThere's a trick to it, and Vesh knows it. Watch what he says when he's pleased.\n\nLeft and right: how many. {A}: take them."],
	"tumblep": ["Tumble", "Twenty-one stones. On your turn, take one, two or three.\nWhoever takes the last stone wins. You go first.\n\nThere's a trick to it, and Tik has had sixty years to learn it. Listen to the grumbling.\n\nLeft and right: how many. {A}: take them."],
	"gdebate": ["The Speaking", "The motion: 'The canyon wall is unregistered ground, and may be claimed.'\nFactor Vesh speaks for. You speak against.\n\nAnswer what he actually said. Dodging loses ground.\nConceding a fair point costs nothing and earns credibility."],
	"lumen": ["The recordings", "Each clip shows a light pattern, and what was happening when it was made. Nobody from Camp Fern is in any of them.\n\nWork out what the new pattern says. Three clips. For one of them, Okafor covers up the end, and you say what they'll do.\n\n{steer}: choose, and see where else a sign was made."],
	"vault": ["The spiral wall", "A few marks, cut deep, repeated in different orders. Beside each group there is a small carved picture. Whoever made this wanted it read.\n\nWork out what the lines say, and which of them was cut first.\n\n{steer}: choose, and put a finger on a mark, to see where else it was cut."],
	"push": ["A Push", "The tug is stronger than she looks, and slow to stop. Three legs: out through the ice, in close beside the ship to take the line, and away with her behind you.\n\n{steer}: thrust. You keep drifting.\nHold {A}: brake.\n\nCome to rest inside each ring. Collisions cost three seconds. What's on the line swings, so turn early."],
	"shoals": ["The Shoals", "Ice and rock, all of it drifting. Three legs: out, in close beside the tug, and home with her on the line.\n\n{steer}: thrust. You keep drifting.\nHold {A}: brake.\n\nCome to rest inside each ring. Collisions cost three seconds. She'll swing on the line, so turn early. The blue flares are worth two seconds back."],
	"fdebate": ["The Floor", "The question: what becomes of the Outreach Service.\nDelegate Voss and Delegate Tanaka will each put two questions.\n\nAnswer what they actually said. Dodging loses ground.\nConceding a fair point costs nothing and earns credibility."],
	"waltz": ["The Weekend Waltz", "You're on the triangle. It's only the one note.\n\nPress {A} as each triangle reaches the ring. They land on the beat, so you can go by ear or by eye.\n\nIf you miss one, somebody will cover for you. Nobody will mention it."],
	"march": ["The Weekend March", "You're on the triangle. It's only the one note.\n\nPress {A} as each triangle reaches the ring. They land on the beat, so you can go by ear or by eye.\n\nMostly you're on the first and third. In the middle you're on the second and fourth. It's a march; people will be walking on it."],
	"slowair": ["Slow Air for Lift and Loader", "You're on the triangle. It's only the one note.\n\nPress {A} as each triangle reaches the ring. There aren't many, and they're a long way apart.\n\nIt goes up, and it waits, and it comes down again."],
	"drift": ["Three hats, one ditch", "A hat each for you, Tavi and Orrel, down the salt works' ditch, to see where the water goes.\n\n{steer}: reach out over the water.\n{A}: splash. Any hat that's near is pushed away from your hand, whosever it is.\n\nThe pale streak is the quick water. The lumps of salt aren't quick at all. First hat to the sea wins."],
	"slip": ["Rill's trough", "A board for the weir, mud for the river, eight beads for the eggs, and a boat on a stand.\n\nFirst, Rill's way. {A}: pull the pin.\n\nThen slowly. Hold {A}: lift the gate. Let go: it sinks back.\n\nBring up enough water to float the boat, and leave the beads where they are. When a bead starts to shake, ease off. When Rill shouts 'Bucket!', let go."],
	"hum": ["The humming game", "Four big crystals. Only Just hums a tune on them, and then you hum it back.\n\n{steer}: touch the crystal on that side.\nHold off until the tune is finished.\n\nIf you go wrong you'll hear it again. Three tunes. The last one is from the Field."],
	"carry": ["The carrying game", "Forty ships, and a jar full to the brim. It's somebody else's.\n\n{steer} left and right: lean against the sway, and keep the water level.\nHold {A}: stand still until it settles.\n\nThere's no hurry. Everyone is looking at the ceiling."],
	"darts": ["Darts", "Nine darts against Dolores, three at a time. Most points wins.\n\n{steer}: move your aim. It won't keep still, and neither will she.\n{A}: throw.\n\nThe thin inside ring counts treble, and the thin outside ring counts double. The middle is worth fifty. Loser says something nice about the winner's shift."],
	"radio": ["Sol's radio", "There's Earth in there somewhere. Find three things in the fuzz.\n\n{steer} left and right: tune.\n{steer} up and down: turn the aerial.\n\nWhen the picture on the little screen goes steady, you're there. Hold it still until Sol's sure. You can go by ear or by eye."],
	"tray": ["The tray", "Make six things into two heaps. She'll take the heap that she'd rather have, and you keep the other. It's at its best when neither of you can choose.\n\nLeft and right: touch a thing. Up and down: put it on the blue cloth, or on the gold.\n{A}: offer the heaps.\n\nThe hearts are how much YOU'D like each thing. She isn't allowed to tell you how much she would. But look at her tea."],
	"shoals_mags": ["The Shoals, for no reason", "Nobody's in trouble. Mags has put the Marigold out there, with the cat aboard, to give you something to go round. Three legs: out, in close beside the tug, and home.\n\n{steer}: thrust. You keep drifting.\nHold {A}: brake.\n\nCome to rest inside each ring. Collisions cost three seconds, and Mags will have seen."],
	"translate": ["Translation", "You'll see a few sentences in an unknown script with their meanings, then a new sentence.\n\nWork out what it says from the pattern. Four puzzles, getting harder.\n\nLeft and right: pick out a mark, and see where else it appears."],
}

func start(k: String, m) -> void:
	main = m
	twist = k.ends_with("+")
	k = Improved.trim(k)
	kind = k
	main.tune.pitch_scale = 1.0
	t = 0.0
	play_t = 0.0
	done = false
	cancelled = false
	result = 0
	points = -1
	summary = ""
	phase = "intro"
	struggle = 0
	said_t = 0.0
	said_gap = 0.0
	bits = []
	flash = 0.0
	part = PARTS[k].new() if PARTS.has(k) else null
	if part != null:
		part.begin(self)
	else:
		call("_s_" + k)

func update(d: float) -> bool:
	t += d
	if phase == "intro":
		if main._too_soon(t):
			return false
		if main._just("ok"):
			main._sfx("ok", -8)
			phase = "play"
		elif main._just("back"):
			cancelled = true
			done = true
		return done
	if done:
		return true
	play_t += d
	_u_said(d)
	if play_t > 150.0:
		struggle = maxi(struggle, 3)
	if _can_skip() and main._just("hint"):
		_skip()
		return true
	if part != null:
		part.update(self, d)
	else:
		call("_u_" + kind, d)
	if done and points < 0:
		points = result
	return done

# ---------------------------------------------------------------- somebody's always watching
# A line from whoever is there, with their face beside it. One at a time, unless it can't wait.
var said := ""
var said_by := ""
var said_t := 0.0
var said_high := false
var said_tall := 34.0
var said_gap := 0.0
var bits := [] # sparks, crumbs, confetti: [where, how fast, how long, how long to begin with, colour]

func say(who: String, words: String, now := false) -> void:
	if said_t > 0.0 and not now or said_gap > 0.0 and not now or words == said and said_t > 0.0:
		return
	said = words
	said_by = who
	said_t = 2.0 + words.length() * 0.048
	said_gap = said_t + 1.6

# The voice in your helmet: Quill's, or your instructor's if this is only practice.
func ear(quill: String, odile: String, now := false) -> void:
	if main.sim_mode:
		say("odile", odile, now)
	else:
		say("quill", quill, now)

func burst(at: Vector2, col: Color, n: int) -> void:
	if main.fx_off:
		return
	for i in n:
		if bits.size() < 60:
			var life := randf_range(0.35, 0.8)
			bits.append([at, Vector2.from_angle(randf() * TAU) * randf_range(25.0, 110.0), life, life, col.lightened(randf() * 0.3)])

func _u_said(d: float) -> void:
	said_t = maxf(0.0, said_t - d)
	said_gap = maxf(0.0, said_gap - d)
	for b in bits:
		b[1] = b[1] * exp(-d * 1.5) + Vector2(0, 60.0 * d)
		b[0] += b[1] * d
		b[2] -= d
	bits = bits.filter(func(b): return b[2] > 0.0)

func _d_bits(c: CanvasItem) -> void:
	for b in bits:
		c.draw_circle(b[0], 1.2 + 1.8 * b[2] / b[3], Color(b[4], b[2] / b[3]), true, -1.0, true)

# At the foot of the screen, or at the top if something is happening down there.
func _d_said(c: CanvasItem, high := false) -> void:
	said_high = high
	if said_t <= 0.0:
		return
	var sz := 13 if main._c("tsize") == 0 else 15
	var one: float = main.font.get_string_size(said, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	var w := minf(one + 2.0, 470.0)
	var tall := 34.0 if one <= 470.0 else maxf(44.0, main.font.get_multiline_string_size(said, HORIZONTAL_ALIGNMENT_LEFT, 474.0, sz).y + 16.0)
	said_tall = tall
	var r := Rect2(320.0 - (w + 58.0) / 2.0, 30.0 if high else 368.0 - tall, w + 58.0, tall)
	main._hud_pill(c, r)
	var f: String = Story.WHO[said_by][1]
	if f != "":
		c.draw_texture_rect(main._face(f), Rect2(r.position.x + 10, r.get_center().y - 14, 28, 28), false)
		c.draw_rect(Rect2(r.position.x + 10, r.get_center().y - 14, 28, 28), Color(C_AMB, 0.5), false, 1.0)
	main._wrap(c, Vector2(r.position.x + 46, r.position.y + (22.0 if tall < 40.0 else 18.0)), 474.0, said, sz, C_TEXT)

# The words for the buttons, in a line of instructions.
func _keys(w: String) -> String:
	return main._gtxt(w.replace("{steer}", _steer_word()))

func _relaxed() -> bool:
	return main._c("diff") == 1

# Walking away from it, from the pause menu. A game with a table or a pot in it
# has something to say about that; the rest are simply put down, to try again.
func leave() -> void:
	done = true
	points = 0
	match kind:
		"cook":
			result = c_hits
			summary = "You left the pot. Wamba has written that down."
		"tumble", "tumblep":
			result = 0
			summary = "You left the table. That is a forfeit."
		_:
			if main.sim_mode:
				summary = "You ended the session early."
			else:
				cancelled = true

func _can_skip() -> bool:
	return struggle >= 3 and main._c("skipok") == 1 and not main.sim_mode

func _skip() -> void:

	match kind:
		"pilot", "land":
			result = 79
		"skiff":
			result = 12
		"shoals":
			result = 30
		"walk", "dive":
			result = 30
		"cook":
			result = 3
		"tumble", "tumblep":
			result = 1
		"gdebate":
			result = 3
		"debate", "fdebate":
			result = maxi(result, 3)
		"pack":
			result = 6
		"hats":
			result = 3
		"floor":
			result = 6
		"cues":
			result = 11
		"slip":
			result = 5
		"waltz", "march", "slowair", "carry", "darts", "tray", "catch", "board":
			result = 60
		_:
			result = maxi(result, 2)
	points = 0
	summary = "You let this one go. It has been counted as done."
	main._sfx("ok", -8)
	done = true

# Esc goes back everywhere else, but it opens the pause menu here.
func _brake() -> String:
	return main.binds.key_name(main.binds.key("back")) if main.kb_mode else main._gl("B")

func _steer_word() -> String:
	return "Arrows" if main.kb_mode else "Stick"

# The same flying, told differently where it is somebody else's ship on the line.
func _intro_id() -> String:
	if kind == "shoals":
		return { "reach": "push", "r_mags": "shoals_mags" }.get(str(main.S.get("loc", "")), kind)
	return kind

func _intro_name() -> String:
	if _again() != "":
		return Again.CARDS[_again()][0]
	return Improved.GAMES[kind][0] if twist else INTRO[_intro_id()][0]

# Not the first time round: one of Kiran's runs, or one of Noor's walls.
func _again() -> String:
	var to := str(main.get("mini_next"))
	return to if not twist and Again.CARDS.has(to) and kind == ("pilot" if Again.RUNS.has(to) else { "ns_1b": "translate", "ns_2b": "song2", "ns_3b": "vault" }[to]) else ""

func _intro_text() -> String:
	var words := str(Improved.GAMES[kind][2] if twist else (Again.CARDS[_again()][1] if _again() != "" else INTRO[_intro_id()][1]))
	if first > 0:
		# you've been out through this ice before, so it starts where it gets interesting
		words = words.replace("Three legs: out through the ice, in close beside the ship to take the line, and away with her behind you.", "The way out was easy enough, so that's done. Two legs: in close beside the ship to take the line, and away with her behind you.")
		words = words.replace("Three legs: out, in close beside the tug, and home", "The way out was easy enough, so that's done. Two legs: in close beside the tug, and home")
	var steer := "Arrow keys" if main.kb_mode else "Left stick"
	# Esc cancels menus via _just(), but held braking reads the back action.
	var brake: String = _brake()
	return main._gtxt(words.replace("{steer}", steer).replace("{brake}", brake).replace("{X}", main._gl("X")).replace("{L1}", main._gl("L1")).replace("{R1}", main._gl("R1")))

# With Large Text on, the biggest size up to three more than usual at which the
# words still fit in the room there is for them.
func _size(s: String, w: float, h: float, base: int) -> int:
	if main._c("tsize") == 0:
		return base
	for up in [3, 2, 1]:
		if main.font.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, w, base + up).y <= h:
			return base + up
	return base

func draw(c: CanvasItem) -> void:
	if part != null:
		part.draw(self, c)
	else:
		call("_d_" + kind, c)
	if phase == "intro":
		how(c, [["A", "Start"], ["B", "Cancel"]])
	elif _can_skip():
		var wide: float = main._btns_w([["Y", "Skip this one"]]) + 26.0
		var at := 34.0 + said_tall if said_t > 0.0 and said_high else 30.0 # under whoever is talking up there
		main._hud_pill(c, Rect2(632.0 - wide, at, wide, 26))
		main._btns(c, at + 13.0, [["Y", "Skip this one"]], "", 632.0 - wide / 2.0)

# How it's played: before the first go, and from the pause menu after that.
func how(c: CanvasItem, keys: Array) -> void:
	c.draw_rect(Rect2(0, 0, 640, 400), Color(0.05, 0.08, 0.16, 0.72))
	var words := _intro_text()
	var wide := 372.0 if main._c("tsize") == 0 else 480.0
	var sz := _size(words, wide, 268.0, 14)
	var tall: float = main.font.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, wide, sz).y
	var ph := maxf(250.0, tall + 116.0)
	var top := 195.0 - ph / 2.0
	main._panel(c, Rect2(296.0 - wide / 2.0, top, wide + 48.0, ph))
	main._ctxt(c, top + 34, _intro_name(), 20, C_AQUA)
	main._wrap(c, Vector2(320.0 - wide / 2.0, top + 66), wide, words, sz, C_TEXT)
	main._btns(c, top + ph - 22, keys)

func _hud(c: CanvasItem, left: String, right: String) -> void:
	c.draw_rect(Rect2(0, 0, 640, 24), Color(0.09, 0.13, 0.21, 0.75))
	main._txt(c, Vector2(10, 17), left, 13, C_TEXT)
	c.draw_string(main.font, Vector2(330, 17), right, HORIZONTAL_ALIGNMENT_RIGHT, 300, 13, C_AQUA)


const P_STAGES := [
	{ "start": Vector2(80, 320), "target": Vector2(540, 100), "rocks": [] },
	{ "start": Vector2(70, 210), "target": Vector2(565, 210), "rocks": [[250, 150, 26, 0, 20], [335, 290, 32, 0, -24], [440, 190, 22, 0, 28]] },
	{ "start": Vector2(80, 80), "target": Vector2(555, 320), "rocks": [[200, 200, 30, 14, 10], [320, 120, 24, -10, 20], [385, 300, 34, 8, -16], [470, 215, 20, -18, -8], [265, 330, 22, 12, -12]] },
]
var stage := 0
var pos := Vector2.ZERO
var vel := Vector2.ZERO
var rocks := []
var target := Vector2.ZERO
var hold := 0.0
var clock := 0.0
var penalty := 0.0
var flash := 0.0
var thrust := Vector2.ZERO

const H_STAGES := [
	{ "start": Vector2(60, 340), "target": Vector2(560, 90), "rocks": [[180, 300, 26, 6, -8], [300, 200, 34, -5, 4], [420, 150, 22, 0, 10], [240, 100, 18, 9, 3], [470, 290, 28, -7, -4]] },
	{ "start": Vector2(560, 90), "target": Vector2(320, 220), "rocks": [[440, 130, 20, -9, 6], [380, 260, 24, 6, -6], [250, 160, 28, 4, 8], [330, 110, 16, -6, 9]] },
	{ "start": Vector2(320, 220), "target": Vector2(70, 330), "rocks": [[226, 262, 24, 4, 5], [130, 190, 28, 4, -5], [215, 352, 18, 5, -4], [420, 330, 26, -5, 3]] },
]
# Up a mountain valley: this rock stays where it is.
const L_STAGES := [
	{ "start": Vector2(80, 320), "target": Vector2(540, 120), "rocks": [[300, 250, 24, 0, 0]] },
	{ "start": Vector2(70, 210), "target": Vector2(565, 210), "rocks": [[235, 160, 26, 0, 0], [335, 280, 32, 0, 0], [445, 180, 24, 0, 0]] },
	{ "start": Vector2(80, 110), "target": Vector2(555, 300), "rocks": [[200, 210, 30, 0, 0], [320, 130, 24, 0, 0], [390, 290, 32, 0, 0], [480, 200, 20, 0, 0], [265, 310, 22, 0, 0]] },
]
# The legs of this flight. first is where it starts: a leg you've already learned isn't flown again.
var first := 0
var run := {} # one of Kiran's runs (games_again.gd), or nothing
var way := [] # a current that goes round the edge
var strung := 0.0 # how near the cello is to going off
func _pst() -> Array:
	if not run.is_empty():
		return run["legs"]
	if kind == "land":
		return L_STAGES
	return H_STAGES if kind == "shoals" else P_STAGES
func _s_shoals() -> void:
	_s_pilot()
func _u_shoals(d: float) -> void:
	_u_pilot(d)
func _d_shoals(c: CanvasItem) -> void:
	_d_pilot(c)
# The Canyon Run is in games_race.gd.
var race = null

func _s_skiff() -> void:
	race = Race.new(twist)
func _u_skiff(d: float) -> void:
	flash = maxf(0.0, flash - d)
	race.update(self, d)
func _d_skiff(c: CanvasItem) -> void:
	race.draw(self, c)
	_d_bits(c)
	_d_said(c, true)

func race_done(won: bool, secs: float, bumps: int, hot: int) -> void:
	points = maxi(1, 100 - int(secs))
	result = maxi(25, points) if won else 5
	summary = "The Canyon Run: %d seconds. %s%s" % [int(secs), "You were first." if won else "Tully was first.", " You had words with %s." % ("one rock" if bumps == 1 else "%d rocks" % bumps) if bumps > 0 else (" You wore a gate." if hot > 0 else " And not a scratch.")]
	done = true

func _s_land() -> void:
	_s_pilot()

func _u_land(d: float) -> void:
	_u_pilot(d)

func _d_land(c: CanvasItem) -> void:
	_d_pilot(c)

# Who is in the other seat, and what they have to say about it.
const CREW := {
	"odile": { "hit": ["That was a rock, cadet. It's on the chart.", "Again. You're looking at the rock. Look at the ring.", "In the field, that would be a letter to somebody's family."],
		"in": ["Better. Now with something in the way.", "Good. Now with everything in the way."], "near": ["Close. I didn't say stop."], "find": ["You stopped for the post. ...I'd have stopped for the post."] },
	"quill": { "hit": ["I felt that, Ambassador. So did the crockery.", "Dented. I'll add it to the list. It's a long list.", "That one was larger than it looked. So was the noise."],
		"in": ["Very neat. I had my eyes shut.", "Beautifully done. Next one, and there's more in the way."], "near": ["I should like to keep that antenna, if it's all the same."], "find": ["Somebody's parcel! It says 'Do not drop'."] },
	"kiran": { "hit": ["HEY. She's NEW. ...She's newish.", "That's coming out of somebody's pay, and I don't pay you!", "The mountain was THERE. It's always been there!"],
		"in": ["Huh. All right. Up we go.", "Okay, now it gets narrow. Breathe. No, that was me."], "near": ["I could've licked that rock!"], "find": ["That's MY post! I wondered where that went!"], "gust": ["Gust! From the %s!", "Here it comes, off the %s!"] },
	"tumm": { "hit": ["Other left! OTHER left!", "Ice! That's ice! Ice is slow and you still FOUND it!", "It's all right! I can fix that! I can fix nearly all of that!"],
		"in": ["That's it! Now in close, gently, gently!", "Line's on! She'll swing! Turn early, turn EARLY!"], "near": ["Under! Under! ...You went over. Over's good too!"], "find": ["A flare! That's one of ours! Two seconds!"], "tug": ["Mind the Marigold! She's behind you! She's BESIDE you!", "She's all right! She bounces!"] },
	"wynn": { "hit": ["HA! That one's got my paint on it from LAST time!", "You found another! They should put you on the chart!", "Right through the middle! Of the rock!"],
		"in": ["Grandmother stops for a rest. Lovely. Come on.", "Got her. Now home, and don't you dare be careful."], "near": ["THAT'S the way! Closer!"], "find": ["Ooh, a flare. Finders keepers."], "tug": ["There goes the Marigold! Hello, Marigold!", "The cat's going to write to you about that."] },
	"gerald": { "hit": ["We have struck something! I believe it was foreign!", "Not to worry! That's what the front is for!", "Magnificent says 'ow'. She says it's a formality."],
		"in": ["Splendid! Alongside, if you please. As one would a dowager.", "She has the line! We are towing! Lunch is counting! He's reached four!"], "near": ["I do believe that I closed my eyes. How novel."], "find": ["A flare! We shall hand it in."], "tug": ["Our apologies, Captain! It's a very wide road!", "She's swinging! I've never been so proud!"] },
}
var finds := [] # parcels and flares: [where, whether it's still there]
var bonus := 0.0
var gust_t := 4.0
var gust := 0.0
var gust_way := 1.0
var tug := Vector2.ZERO
var tugv := Vector2.ZERO
var tug_t := 0.0
var near_t := 0.0
var hits := 0
var got := 0
var hurt := 0.0 # one knock at a time
const ROPE := 46.0

func _crew() -> String:
	if kind == "land":
		return "kiran"
	if main.sim_mode:
		return "odile"
	if kind == "shoals" and main.mini_next != "den":
		return { "reach": "gerald", "r_mags": "wynn" }.get(str(main.S.get("loc", "")), "tumm")
	return "quill"

func _crew_say(what: String, n: int, now := false) -> void:
	var who := _crew()
	if not CREW[who].has(what):
		who = "quill"
	var l: Array = CREW[who].get(what, ["She's swinging, Ambassador. Rather a lot."])
	say(who, l[n % l.size()], now)

func _towing() -> bool:
	return kind == "shoals" and stage == 2

# How long the way out takes somebody who's done it before. It's still counted towards how it went.
const OUT := 12.0

func _s_pilot() -> void:
	run = Again.RUNS[_again()] if kind == "pilot" and _again() != "" else {}
	first = 1 if kind == "shoals" and not twist and not main.sim_mode and main.mini_next != "den" and main.S.get("pl_shoals", false) else 0
	stage = first
	clock = 0.0
	penalty = 0.0
	bonus = 0.0
	hits = 0
	twangs = 0
	got = 0
	hurt = 0.0
	cat_t = 5.0
	cat_way = Vector2.ZERO
	upside = twist and randf() < 0.5
	_p_load()

# The long way round, where there is one: past the worst of the rocks, on the last leg.
func _round() -> Array:
	if kind == "land" and stage == 2:
		return Again.WAY_LAND
	return Again.WAY_PILOT if kind == "pilot" and run.is_empty() and stage == 2 else []

# The same stretch of space, or the same one the other way up.
func _leg() -> Dictionary:
	var s: Dictionary = _pst()[stage]
	if not upside:
		return s
	var over := func(y: float) -> float: return 424.0 - y
	return { "way": s.get("way", _round()).map(func(q): return Vector2(q.x, over.call(q.y))), "start": Vector2(s["start"].x, over.call(s["start"].y)), "target": Vector2(s["target"].x, over.call(s["target"].y)),
		"rocks": s["rocks"].map(func(q): return [q[0], over.call(q[1]), q[2], q[3], -q[4]]) }

# Magnus looks at a button for a bit. Then he sits on it.
const CAT_LOOK := 1.3
const CAT_SIT := 1.2
var upside := false
var cat_t := 0.0
var cat_way := Vector2.ZERO

func _cat(d: float) -> void:
	cat_t -= d
	if cat_t <= 0.0:
		if cat_way == Vector2.ZERO:
			cat_way = [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN].pick_random()
			cat_t = CAT_LOOK + CAT_SIT
			main._sfx("cat_mrrp", -18)
			say("quill", ["He's looking at %s, Ambassador.", "I think that it's going to be %s.", "Magnus. Magnus, not %s."].pick_random() % { Vector2.LEFT: "left", Vector2.RIGHT: "right", Vector2.UP: "up", Vector2.DOWN: "down" }[cat_way], true)
		else:
			cat_way = Vector2.ZERO
			cat_t = randf_range(2.5, 4.5) * (1.4 if _relaxed() else 1.0)
	elif cat_way != Vector2.ZERO and cat_t < CAT_SIT:
		vel += cat_way * (42.0 if _relaxed() else 66.0) * d

func _d_cat(c: CanvasItem) -> void:
	var at := Vector2(592, 352)
	main._panel(c, Rect2(548, 288, 84, 78))
	for w in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var on: bool = w == cat_way
		var p: Vector2 = Vector2(590, 344) + w * Vector2(28, 14)
		var side: Vector2 = w.orthogonal() * 5.0
		c.draw_colored_polygon(PackedVector2Array([p + w * 6.0, p + side - w * 3.0, p - side - w * 3.0]), C_AMB if on else Color(1, 1, 1, 0.25))
	var sits := cat_way != Vector2.ZERO and cat_t < CAT_SIT
	var frame := 17 if cat_way != Vector2.ZERO else (0 if main.fx_off or fposmod(t, 6.0) < 4.6 else 1)
	main.cats.picture(c, "magnus", frame, at + (cat_way * Vector2(14, 8) if sits else Vector2.ZERO), 58.0, cat_way == Vector2.LEFT, Color.WHITE)

func _p_load() -> void:
	var s := _leg()
	pos = s["start"]
	vel = Vector2.ZERO
	target = s["target"]
	rocks = []
	for r in s["rocks"]:
		rocks.append([Vector2(r[0], r[1]), float(r[2]) * (0.85 if _relaxed() else 1.0), Vector2(r[3], r[4]) * (0.6 if _relaxed() else 1.0)])
	way = s.get("way", _round())
	strung = 0.0
	hold = 0.0
	gust = 0.0
	gust_t = 3.0
	tug = pos + Vector2(26, -24)
	tugv = Vector2.ZERO
	finds = []
	var to := target - pos
	var side: Array = run.get("at", [78.0, -74.0, 66.0])
	for i in side.size():
		var p: Vector2 = pos + to * (0.22 + i * 0.52 / (side.size() - 1)) + to.normalized().orthogonal() * side[(i + stage) % side.size()]
		p = p.clamp(Vector2(40, 60), Vector2(600, 345))
		for r in s["rocks"]:
			var off: Vector2 = p - Vector2(r[0], r[1])
			if off.length() < float(r[2]) + 20.0:
				p = Vector2(r[0], r[1]) + (off.normalized() if off.length() > 1.0 else Vector2.UP) * (float(r[2]) + 20.0)
		finds.append([p, true])

# In the current you're carried, up to a point. It lets go of you before the dock.
func _carried(d: float) -> void:
	if way.is_empty():
		return
	var go: Vector2 = Again.current(way, pos)
	if go != Vector2.ZERO and vel.dot(go) < 105.0:
		vel += go * Again.PULL * d

# The cello doesn't mind the going. It's the stopping.
func _cello(d: float) -> void:
	if Input.is_action_pressed("ok") and vel.length() > 25.0:
		strung += d * (0.8 if _relaxed() else 1.2)
	else:
		strung = maxf(0.0, strung - d * 0.7)
	if strung >= 1.0:
		_twang()

func _twang() -> void:
	strung = 0.0
	penalty += 1.0 if _relaxed() else 2.0
	twangs += 1
	for n in [0, 4, 7]:
		main._pitched("crystal", n - 12, -10.0)
	burst(pos, C_AMB, 8)
	say("quill", run["twang"][(twangs - 1) % run["twang"].size()], true)
var twangs := 0

# Thin air, on the way up the valley: she pulls left, and now and then the wind has a go.
func _wind(d: float) -> void:
	var soft := 0.5 if _relaxed() else 1.0
	vel.x -= 6.0 * soft * d
	gust_t -= d
	if gust_t <= 0.0:
		if gust == 0.0:
			gust = 2.4
			gust_way = -1.0 if randf() < 0.5 else 1.0
			_say_gust()
		gust = maxf(0.0, gust - d)
		if gust < 1.5:
			vel.x += gust_way * 62.0 * soft * sin(gust / 1.5 * PI) * d
		if gust <= 0.0:
			gust_t = randf_range(3.0, 5.5)

func _say_gust() -> void:
	var l: Array = CREW["kiran"]["gust"]
	say("kiran", str(l[int(clock) % l.size()]) % ("left" if gust_way > 0.0 else "right"), true)
	main._sfx("far_steam", -14)

# She's as heavy as you are, and she's only tied on by the front.
func _tow(d: float) -> void:
	tugv *= 1.0 - (0.25 if not Input.is_action_pressed("ok") else 1.4) * d
	tug += tugv * d
	tug_t = maxf(0.0, tug_t - d)
	var line := tug - pos
	if line.length() > ROPE:
		var n := line.normalized()
		var out := (tugv - vel).dot(n)
		if out > 0.0:
			vel += n * out * 0.24
			tugv -= n * out * 0.76
		tug -= n * (line.length() - ROPE) * 0.9
		pos += n * (line.length() - ROPE) * 0.1
	for r in rocks:
		var off: Vector2 = tug - r[0]
		if off.length() < r[1] + 12.0:
			tug = r[0] + off.normalized() * (r[1] + 13.0)
			tugv = off.normalized() * 48.0
			if tug_t <= 0.0:
				tug_t = 1.5
				penalty += 0.5 if _relaxed() else 1.0
				burst(tug, Color("bfe6ff"), 8)
				main._sfx("clatter", -10)
				_crew_say("tug", int(clock))

func _u_pilot(d: float) -> void:
	thrust = Input.get_vector("left", "right", "up", "down")
	vel += thrust * 95.0 * d
	near_t = maxf(0.0, near_t - d)
	hurt = maxf(0.0, hurt - d)
	if kind == "land":
		_wind(d)
	if _towing():
		_tow(d)
	if twist:
		_cat(d)
	_carried(d)
	if run.get("load", "") == "cello":
		_cello(d)
	for f in finds:
		if f[1] and pos.distance_to(f[0]) < (34.0 if run.get("load", "") == "lamps" else 19.0):
			f[1] = false
			bonus += run.get("worth", 2.0)
			got += 1
			main._sfx("journal", -8)
			burst(f[0], Color("ffd27a"), 10)
			if run.has("find"):
				say("quill", run["find"][(got - 1) % run["find"].size()])
			else:
				_crew_say("find", 0)
	if Input.is_action_pressed("ok"):
		vel = vel.move_toward(Vector2.ZERO, 150.0 * d)
	vel *= (1.0 - 0.1 * d)
	pos += vel * d
	if pos.x < 14 or pos.x > 626:
		vel.x *= -0.4
		pos.x = clampf(pos.x, 14, 626)
	if pos.y < 38 or pos.y > 386:
		vel.y *= -0.4
		pos.y = clampf(pos.y, 38, 386)
	clock += d
	flash = maxf(0.0, flash - d)
	# where there's a current, the rocks keep to their own side of it
	var roof := 50.0
	var floor_y := 370.0
	var sides := Vector2(120, 520)
	if not run.is_empty():
		roof = _leg().get("roof", 50.0)
		floor_y = _leg().get("floor", 370.0)
		sides = _leg().get("sides", sides)
	elif not way.is_empty():
		roof = 118.0
	for r in rocks:
		r[0] += r[2] * d
		if r[0].y < roof or r[0].y > floor_y:
			r[2].y = absf(r[2].y) * (1.0 if r[0].y < roof else -1.0)
		if r[0].x < sides.x or r[0].x > sides.y:
			r[2].x = absf(r[2].x) * (1.0 if r[0].x < sides.x else -1.0)
		if pos.distance_to(r[0]) < r[1] + 11.0:
			vel = (pos - r[0]).normalized() * 75.0
			pos = r[0] + (pos - r[0]).normalized() * (r[1] + 12.0)
			if hurt > 0.0:
				continue
			hurt = 1.0
			penalty += 1.5 if _relaxed() else 3.0
			struggle += 1
			flash = 0.4 if main._c("flash") == 1 else 0.0
			main._sfx("dart", -4)
			main._rumble(0.3, 0.3, 0.12)
			burst(pos, Color("d8c4b0"), 10)
			hits += 1
			_crew_say("hit", hits, true)
			if run.get("load", "") == "cello":
				_twang()
		elif near_t <= 0.0 and vel.length() > 62.0 and pos.distance_to(r[0]) < r[1] + 19.0:
			near_t = 8.0
			_crew_say("near", 0)
	if pos.distance_to(target) < 16.0 and vel.length() < 20.0:
		hold += d
		if hold > 0.8:
			main._sfx("mission", -8)
			stage += 1
			if stage >= _pst().size():
				var total := maxf(1.0, clock + penalty - bonus)
				result = int(total)
				if kind == "shoals":
					result = maxi(1, 100 - int(total + first * OUT))
					if first > 0:
						points = 0 # two legs of it are nobody's record
				var easy := 50.0 if run.is_empty() else 35.0
				var grade := "Excellent" if total < easy else ("Good" if total < easy + 30.0 else "Completed")
				summary = "Flight: %s. %d seconds, including %d seconds of penalties for collisions." % [grade, int(total), int(penalty)]
				if kind == "shoals":
					summary = "%s: %%d seconds, including %%d seconds of ice and rock." % ("The tow" if _crew() == "gerald" else "The Shoals") % [int(total), int(penalty)]
				if bonus > 0.0:
					summary += " You were given %d back, for %s." % [int(bonus), "the flares" if kind == "shoals" else run.get("for", "the post")]
				if twangs > 0:
					summary += " The cello went off %s." % ("once" if twangs == 1 else ("twice" if twangs == 2 else "%d times" % twangs))
				done = true
			else:
				_p_load()
				burst(pos, C_GOOD, 14)
				if run.has("in"):
					say("quill", run["in"][0], true)
				else:
					_crew_say("in", stage - 1, true)
	else:
		hold = 0.0

# A few near stars over the painted field, each breathing at its own pace.
func _stars(c: CanvasItem, sd: int, n: int) -> void:
	for i in n:
		var p := Vector2(fposmod(i * 137.5 + sd * 71.0, 640.0), 26.0 + fposmod(i * 89.3 + sd * 37.0, 370.0))
		var b := 0.55 if main.fx_off else 0.4 + 0.3 * sin(t * (0.6 + (i % 5) * 0.23) + i * 1.7)
		var r := 0.7 + (i % 4) * 0.25
		c.draw_circle(p, r, Color([Color("dfe8ff"), Color("ffe9c4"), Color("cfe6ff")][i % 3], b), true, -1.0, true)
		if i % 9 == 0:
			c.draw_line(p - Vector2(r * 3.0, 0), p + Vector2(r * 3.0, 0), Color(1, 1, 1, b * 0.35), 0.7, true)
			c.draw_line(p - Vector2(0, r * 3.0), p + Vector2(0, r * 3.0), Color(1, 1, 1, b * 0.35), 0.7, true)

func _planet(c: CanvasItem, n: String, at: Vector2, r: float, air: Color) -> void:
	for i in 5:
		c.draw_circle(at, r + 2.0 + i * r * 0.018, Color(air, 0.05), true, -1.0, true)
	c.draw_texture_rect(main._img("spr/%s.png" % n), Rect2(at.x - r * 1.08, at.y - r * 1.08, r * 2.16, r * 2.16), false, Color(0.86, 0.86, 0.92))

# The valley from above: heather, then scree, then snow, and the walls closing in.
func _valley(c: CanvasItem) -> void:
	var g: String = ["ground/alpine_heather.jpg", "ground/peak_scree.jpg", "ground/snow.jpg"][mini(stage, 2)]
	c.draw_texture_rect(main._img(g), Rect2(0, 0, 640, 640), false, [Color(0.86, 0.88, 0.94), Color(0.90, 0.92, 1.0), Color(0.92, 0.95, 1.0)][mini(stage, 2)])
	for i in 9:
		var hh := 0.8 + 0.5 * fposmod(i * 0.37 + stage * 0.21, 1.0)
		for low in 2:
			var x := i * 80.0 + (34.0 if low else 0.0) - 20.0
			var y := 28.0 if low == 0 else 404.0
			var w := 104.0 * hh
			var snow: bool = stage == 2 or (stage == 1 and i % 2 == 0)
			var tex: Texture2D = main._img("spr/snow_rock.png" if snow else "spr/moon_rock_%s.png" % ("a" if i % 2 else "b"))
			var h := w * tex.get_height() / tex.get_width()
			c.draw_texture_rect(tex, Rect2(x - w / 2.0, y - h * (0.62 if low == 0 else 0.5), w, h), false, Color(0.80, 0.84, 0.94))
	# cloud shadows sliding up the valley, and snow on the wind
	for i in 3:
		var cx := fposmod(i * 260.0 + (0.0 if main.fx_off else t * 9.0), 900.0) - 130.0
		for k in 4:
			c.draw_circle(Vector2(cx + k * 34.0, 110.0 + i * 90.0 + (k % 2) * 16.0), 40.0, Color(0.10, 0.14, 0.26, 0.05), true, -1.0, true)
	for i in 8 + stage * 22:
		var q := 0.0 if main.fx_off else t
		c.draw_circle(Vector2(fposmod(i * i * 31.7 + i * 83.0 - q * (22.0 + i % 7 * 6.0), 660.0) - 10.0, fposmod(i * i * 17.3 + i * 47.0 + q * (14.0 + i % 5 * 5.0), 380.0) + 24.0), 0.9 + (i % 3) * 0.4, Color(1, 1, 1, 0.75), true, -1.0, true)

func _d_pilot(c: CanvasItem) -> void:
	var ld: bool = kind == "land"
	if ld:
		_valley(c)
		# the marker: a ring of lamps that light one after another
		c.draw_circle(target, 27.0, Color(0.08, 0.12, 0.22, 0.45), true, -1.0, true)
		for i in 8:
			var on := 1.0 if main.fx_off or int(t * 6.0) % 8 == i else 0.45
			c.draw_circle(target + Vector2.from_angle(i * TAU / 8.0) * 27.0, 3.4, Color("5a4326"), true, -1.0, true)
			c.draw_circle(target + Vector2.from_angle(i * TAU / 8.0) * 27.0, 2.3, Color("ffc861", on), true, -1.0, true)
	else:
		c.draw_texture_rect(main._img("ground/starfield.jpg"), Rect2(0, 0, 640, 400), true)
		_stars(c, stage + (4 if kind == "shoals" else 1), 60)
		if kind == "shoals":
			_planet(c, "planet_ice", Vector2(520, 420), 190.0, Color("a9d8ff"))
		else:
			match mini(stage, 2):
				0: _planet(c, "planet_sea", Vector2(130, 90), 74.0, Color("7fd0ff"))
				1: _planet(c, "planet_giant", Vector2(330, 470), 260.0, Color("ffc48a"))
				_: _planet(c, "planet_ice", Vector2(110, 360), 96.0, Color("a9d8ff"))
		if kind == "shoals":
			if stage != 1:
				c.draw_texture_rect(main._img("spr/buoy.png"), Rect2(target.x - 12, target.y - 12, 24, 24), false)
			else:
				c.draw_texture_rect(main._img("spr/fly_drifter.png"), Rect2(target.x - 30, target.y - 62, 60, 45), false)
		else:
			c.draw_texture_rect(main._img("spr/dock_ring_c.png"), Rect2(target.x - 30, target.y - 30, 60, 60), false)
	var near := pos.distance_to(target) < 16.0
	c.draw_arc(target, 22.0, 0, TAU, 40, C_GOOD if near else C_AQUA, 2.0, true)
	c.draw_arc(target, 16.0 + sin(t * 3.0) * 2.0, 0, TAU, 40, Color(C_AQUA, 0.4), 1.0, true)
	if hold > 0.0:
		c.draw_arc(target, 26.0, -PI / 2, -PI / 2 + TAU * hold / 0.8, 40, C_GOOD, 3.0, true)
	var ri := 0
	for r in rocks:
		ri += 1
		if ld:
			var lw: float = r[1] * 2.5
			c.draw_circle(r[0] + Vector2(4, 5), r[1], Color(0.08, 0.12, 0.26, 0.35), true, -1.0, true)
			c.draw_texture_rect(main._img("spr/snow_rock.png" if stage > 0 or ri % 2 else "spr/moon_rock_a.png"), Rect2(r[0].x - lw / 2.0, r[0].y - lw * 0.52, lw, lw * 0.93), false)
			continue
		var names := ["asteroid_a", "ice_chunk_a", "asteroid_b", "asteroid_c", "ice_chunk_b", "asteroid_d"] if kind == "shoals" else ["asteroid_a", "asteroid_b", "asteroid_c", "asteroid_d"]
		var rr: float = r[1] * 1.18
		c.draw_texture_rect(main._img("spr/%s.png" % names[ri % names.size()]), Rect2(r[0].x - rr, r[0].y - rr, rr * 2.0, rr * 2.0), false)
	_d_way(c)
	for f in finds:
		match str(run.get("load", "")):
			"lamps":
				_lamp(c, f[0], not f[1])
			"spuds":
				if f[1]:
					_spud(c, f[0])
			_:
				if f[1]:
					_find(c, f[0])
	if ld and gust > 0.0 and not main.fx_off:
		var blow := clampf((2.4 - gust) * 1.6, 0.0, 1.0) * clampf(gust * 2.0, 0.0, 1.0)
		for i in 26:
			var gx := fposmod(i * 71.0 + gust_way * t * (420.0 + i % 5 * 60.0), 760.0) - 60.0
			var gy := 40.0 + fposmod(i * 47.0, 330.0)
			c.draw_line(Vector2(gx, gy), Vector2(gx + 34.0 + i % 4 * 9.0, gy + 2.0), Color(1, 1, 1, 0.55 * blow), 1.6, true)
	if _towing():
		var slack := clampf(1.0 - pos.distance_to(tug) / ROPE, 0.0, 1.0) * 22.0
		var rope := PackedVector2Array()
		for k in 9:
			rope.append(pos.lerp(tug, k / 8.0) + Vector2(0, sin(k / 8.0 * PI) * slack))
		c.draw_polyline(rope, Color("e9c66f"), 1.6, true)
		c.draw_set_transform(tug, 0.0 if main.fx_off else clampf(tugv.x / 160.0, -0.5, 0.5), Vector2.ONE)
		c.draw_texture_rect(main._img("spr/fly_drifter.png"), Rect2(-20, -15, 40, 30), false, Color(1, 0.7, 0.7) if tug_t > 1.2 else Color.WHITE)
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if thrust.length() > 0.2:
		for i in 3:
			c.draw_circle(pos - thrust.normalized() * (14.0 + i * 5.0) + Vector2(randf() - 0.5, randf() - 0.5) * 3.0, 3.0 - i * 0.8, Color(0.6, 0.95, 1.0, 0.7 - i * 0.2), true, -1.0, true)
	if strung > 0.02:
		c.draw_arc(pos, 25.0, -PI / 2, -PI / 2 + TAU * strung, 40, C_AMB if strung < 0.65 else C_BAD, 3.0, true)
	var tex: Texture2D = main._img("spr/fly_courier.png" if ld else "spr/fly_wren.png")
	if ld:
		c.draw_texture_rect(tex, Rect2(pos.x + 3, pos.y - 2, 26, 34), false, Color(0.05, 0.08, 0.2, 0.35))
	# she leans the way she's going
	c.draw_set_transform(pos, 0.0 if main.fx_off else clampf(vel.x / 120.0, -1.0, 1.0) * 0.32, Vector2.ONE)
	c.draw_texture_rect(tex, Rect2(-15, -17, 30, 33), false, Color(1, 0.6, 0.6) if flash > 0 else Color.WHITE)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var sp := vel.length()
	_hud(c, ("Marker %d of %d      Speed %d" if ld else ("Ring %d of %d      Speed %d" if kind == "shoals" else "Dock %d of %d      Speed %d")) % [stage + 1 - first, _pst().size() - first, int(sp)], "Time %d  (%s%d)" % [int(clock), "+" if penalty >= bonus else "-", absi(int(penalty - bonus))])
	c.draw_rect(Rect2(250, 8, 60, 8), Color(1, 1, 1, 0.15))
	c.draw_rect(Rect2(250, 8, clampf(sp / 120.0, 0, 1) * 60, 8), C_GOOD if sp < 20 else (C_AQUA if sp < 60 else C_BAD))
	if main._c("cb") == 1:
		main._txt(c, Vector2(316, 17), "slow enough" if sp < 20 else ("fast" if sp >= 60 else ""), 11, C_TEXT)
	var x := 380.0
	if ld:
		c.draw_rect(Rect2(0, 372, 640, 28), Color(0.07, 0.10, 0.18, 0.78))
	x += main._btn(c, Vector2(x, 386), "A", "Brake")
	main._txt(c, Vector2(x, 391), _steer_word() + ": thrust", 13, C_TEXT)
	if twist:
		_d_cat(c)
	_d_bits(c)
	_d_said(c, pos.y > 210.0 and target.y > 110.0)

# The current: pale streaks, all going the same way.
func _d_way(c: CanvasItem) -> void:
	if way.is_empty():
		return
	var long: float = Again.shape(way)
	var ld: bool = kind == "land"
	for i in 46:
		var lane: float = ((i * 7) % 9 - 4) * 4.6
		var u := fposmod(i * long / 46.0 + (0.0 if main.fx_off else t * (70.0 + (i % 4) * 14.0)), long)
		var a: Vector2 = Again.along(way, u)
		var b: Vector2 = Again.along(way, minf(long, u + 16.0))
		if a.distance_to(b) < 1.0:
			continue
		var off := (b - a).normalized().orthogonal() * lane
		var fade := clampf(u / 40.0, 0.0, 1.0) * clampf((long - u) / 60.0, 0.0, 1.0)
		c.draw_line(a + off, b + off, Color(Color.WHITE if ld else Color("bfe6ff"), (0.75 if ld else 0.42) * fade), 1.6, true)
	for i in 4: # and which way that is, for anybody who can't see it move
		var at: Vector2 = Again.along(way, long * (0.14 + i * 0.22))
		var go := (Again.along(way, long * (0.14 + i * 0.22) + 6.0) - at).normalized()
		c.draw_polyline(PackedVector2Array([at - go * 5.0 + go.orthogonal() * 7.0, at + go * 5.0, at - go * 5.0 - go.orthogonal() * 7.0]), Color(Color.WHITE if ld else C_AQUA, 0.9 if ld else 0.6), 2.0, true)

func _spud(c: CanvasItem, p: Vector2) -> void:
	c.draw_circle(p, 13.0, Color(1.0, 0.82, 0.48, 0.16), true, -1.0, true)
	c.draw_set_transform(p, 0.4 if main.fx_off else t * 0.8 + p.x, Vector2(1.0, 0.72))
	c.draw_circle(Vector2(1, 1), 8.6, Color("6b4a2c"), true, -1.0, true)
	c.draw_circle(Vector2.ZERO, 8.0, Color("c89a5e"), true, -1.0, true)
	c.draw_circle(Vector2(-2, -2), 4.6, Color("dcb47a"), true, -1.0, true)
	for e in [Vector2(3, 2), Vector2(-4, 3), Vector2(1, -4)]:
		c.draw_circle(e, 1.0, Color("7d5a3a"), true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _lamp(c: CanvasItem, p: Vector2, on: bool) -> void:
	if on:
		for k in 4:
			c.draw_circle(p + Vector2(0, -12), 10.0 + k * 7.0, Color(1.0, 0.82, 0.48, 0.07), true, -1.0, true)
	else:
		c.draw_arc(p, 30.0, 0, TAU, 36, Color(C_AMB, 0.28), 1.0, true)
	c.draw_texture_rect(main._img("spr/varr_lamp_hooded.png" if on else "spr/varr_lamp.png"), Rect2(p.x - 6.5, p.y - 24, 13, 48), false, Color.WHITE if on else Color(0.62, 0.64, 0.76))

# Something that somebody would like back: a parcel, tied with string, or a blue flare.
func _find(c: CanvasItem, p: Vector2) -> void:
	var bob := 0.0 if main.fx_off else sin(t * 2.0 + p.x) * 2.5
	p.y += bob
	if kind == "shoals":
		c.draw_circle(p, 13.0 + bob, Color(0.35, 0.75, 1.0, 0.16), true, -1.0, true)
		c.draw_circle(p, 7.0, Color(0.45, 0.82, 1.0, 0.45), true, -1.0, true)
		c.draw_circle(p, 3.2, Color("eafaff"), true, -1.0, true)
		return
	c.draw_circle(p, 13.0, Color(1.0, 0.85, 0.5, 0.16), true, -1.0, true)
	c.draw_set_transform(p, 0.25 + bob * 0.05, Vector2.ONE)
	c.draw_rect(Rect2(-7.5, -6, 15, 12), Color("8a5f38"))
	c.draw_rect(Rect2(-6.5, -5, 13, 10), Color("d2a36a"))
	c.draw_line(Vector2(0, -6), Vector2(0, 6), Color("fff0d8"), 1.4, true)
	c.draw_line(Vector2(-7, 0), Vector2(7, 0), Color("fff0d8"), 1.4, true)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# The side of the ship: one long rounded hull, lit from the upper left.
func _hull(c: CanvasItem) -> void:
	var went: bool = str(main.get("mini_next")).begins_with("wn_")
	var tex: Texture2D = main._img("ground/hull_patch.jpg" if went else "ground/hull_cream.jpg")
	var shape := func(gx: float, gy: float, r: float) -> PackedVector2Array:
		var o := PackedVector2Array()
		for k in 4:
			var cc := Vector2(590.0 - gx - r if k in [0, 3] else 50.0 + gx + r, 362.0 - gy - r if k < 2 else 50.0 + gy + r)
			for a in 9:
				o.append(cc + Vector2.from_angle((k + a / 8.0) * PI / 2.0) * r)
		return o
	var fill := func(pts: PackedVector2Array, col: Color) -> void:
		var uv := PackedVector2Array()
		for p in pts:
			uv.append((p - Vector2(50, 50)) / 545.0)
		c.draw_polygon(pts, PackedColorArray([col]), uv, tex)
	fill.call(shape.call(0.0, 0.0, 74.0), Color(0.40, 0.38, 0.50))
	for k in 6:
		fill.call(shape.call(4.0 + k * 3.0, 3.0 + k * 3.0, 70.0 - k * 2.0), Color(0.48, 0.46, 0.56).lerp(Color(0.93, 0.91, 0.94), (k + 1) / 6.0))
	var rim: PackedVector2Array = shape.call(0.0, 0.0, 74.0)
	rim.append(rim[0])
	c.draw_polyline(rim, Color("b98d4a"), 2.5, true)
	# the belt line, a row of lit portholes, and somebody going past inside
	c.draw_rect(Rect2(53, 226, 534, 26), Color("24507e") if not went else Color("5d4a3a"))
	c.draw_rect(Rect2(53, 224, 534, 2), Color("d8b877"))
	c.draw_rect(Rect2(53, 252, 534, 2), Color("d8b877"))
	for i in 9:
		var p := Vector2(88.0 + i * 58.0, 239.0)
		c.draw_circle(p, 9.5, Color("d8b877"), true, -1.0, true)
		c.draw_circle(p, 7.5, Color("ffdc93"), true, -1.0, true)
		var walker := fposmod(t * 22.0, 900.0) + 40.0
		if not main.fx_off and absf(walker - p.x) < 9.0:
			c.draw_circle(p + Vector2(clampf(walker - p.x, -3.5, 3.5), 2.0), 3.6, Color("6b4a35"), true, -1.0, true)
		c.draw_arc(p, 6.0, PI, PI * 1.5, 8, Color(1, 1, 1, 0.7), 1.2, true)
	c.draw_texture_rect(main._img("spr/hull_antenna.png"), Rect2(516, 268, 44, 66), false, Color(0.9, 0.9, 0.95))
	c.draw_texture_rect(main._img("spr/hull_antenna.png"), Rect2(84, 270, 40, 60), false, Color(0.86, 0.86, 0.92))
	for p in [Vector2(74, 90), Vector2(566, 90)]:
		var lit := 0.8 if main.fx_off else maxf(0.15, sin(t * 2.4 + p.x))
		c.draw_circle(p, 9.0, Color(1.0, 0.45, 0.35, 0.18 * lit), true, -1.0, true)
		c.draw_circle(p, 3.0, Color(1.0, 0.45, 0.35, 0.35 + 0.65 * lit), true, -1.0, true)

# Kelp and coral at the edges, and the bell hanging where the line begins.
func _seabed(c: CanvasItem) -> void:
	var weed := [["kelp_b", 34, 120, 0.0], ["kelp_a", 84, 88, 1.4], ["glow_coral_b", 128, 44, 9.0], ["kelp_b", 604, 136, 2.2], ["kelp_a", 556, 96, 3.1], ["glow_coral_a", 512, 46, 9.0]]
	for w in weed:
		var tex: Texture2D = main._img("spr/%s.png" % w[0])
		var h: float = w[2]
		var sway := 0.0 if main.fx_off or w[3] > 8.0 else sin(t * 0.8 + w[3]) * 0.07
		c.draw_set_transform(Vector2(w[1], 398), sway, Vector2.ONE)
		c.draw_texture_rect(tex, Rect2(-h * tex.get_width() / tex.get_height() / 2.0, -h, h * tex.get_width() / tex.get_height(), h), false, Color(0.82, 0.9, 1.0))
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	c.draw_line(W_LOCK + Vector2(0, -44), Vector2(W_LOCK.x, 24), Color(0.10, 0.12, 0.18, 0.8), 3.0, true)
	c.draw_line(W_LOCK + Vector2(0, -44), Vector2(W_LOCK.x, 24), Color("c39a55"), 1.2, true)
	for k in 5:
		c.draw_circle(W_LOCK + Vector2(0, -4), 22.0 + k * 9.0, Color(1.0, 0.86, 0.5, 0.035), true, -1.0, true)
	c.draw_texture_rect_region(main._img("spr/dive_bell.png"), Rect2(W_LOCK.x - 28, W_LOCK.y - 60, 56, 92), Rect2(95, 72, 97, 160))

const W_PANELS := [Vector2(140, 130), Vector2(490, 160), Vector2(310, 92)]
var panels := W_PANELS.duplicate()
const W_LOCK := Vector2(320, 318)
var prop := 100.0
var fixed := [false, false, false]
var rep_i := -1
var fix = null # the job in hand, from games_fix.gd
var cans := [] # spare canisters, or good air: [where, which way]
var can_t := 0.0
var tows := 0

func _s_walk() -> void:
	pos = W_LOCK + Vector2(0, -20)
	vel = Vector2.ZERO
	prop = 100.0
	fixed = [false, false, false]
	rep_i = -1
	tows = 0
	met = [0.0, 0.0, 0.0]
	clock = 0.0
	fix = null
	cans = []
	can_t = 3.0
	panels = W_PANELS.duplicate()
	if twist and kind == "walk":
		panels = []
		while panels.size() < 3:
			var p := Vector2(randf_range(90, 550), randf_range(80, 215))
			if panels.all(func(q): return q.distance_to(p) > 130.0):
				panels.append(p)

# After dark: as far as the lamp goes, and no further.
var lamp: GradientTexture2D
func _d_dark(c: CanvasItem) -> void:
	if lamp == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.14, 0.27])
		g.colors = PackedColorArray([Color(0.01, 0.02, 0.05, 0.0), Color(0.01, 0.02, 0.05, 0.25), Color(0.01, 0.02, 0.05, 0.97)])
		lamp = GradientTexture2D.new()
		lamp.gradient = g
		lamp.fill = GradientTexture2D.FILL_RADIAL
		lamp.fill_from = Vector2(0.5, 0.5)
		lamp.fill_to = Vector2(1.0, 0.5)
		lamp.width = 512
		lamp.height = 512
	var r := 1400.0 if _relaxed() else 1100.0 # four corners of the screen, wherever you are
	c.draw_texture_rect(lamp, Rect2(pos - Vector2(r, r) / 2.0, Vector2(r, r)), false)
	for e in [Rect2(0, 0, pos.x - r / 2.0, 400), Rect2(pos.x + r / 2.0, 0, 640, 400)]:
		if e.size.x > 0.0:
			c.draw_rect(e, Color(0.01, 0.02, 0.05, 0.97))
	c.draw_circle(W_LOCK, 4.0, C_AMB, true, -1.0, true)
	c.draw_circle(W_LOCK, 11.0, Color(C_AMB, 0.2), true, -1.0, true)
	for i in 3:
		var u := fposmod(t + i * 0.9, 2.7)
		if not fixed[i] and u < 0.35:
			c.draw_circle(panels[i], 3.0, C_BAD, true, -1.0, true)
			c.draw_circle(panels[i], 9.0, Color(C_BAD, 0.25), true, -1.0, true)

# The tide, going one way and then the other.
func _tide() -> float:
	return sin(clock * 0.42) * (14.0 if _relaxed() else 20.0) if twist and kind == "dive" else 0.0

# Something useful, going past. There's always another.
func _can(d: float) -> void:
	can_t -= d
	if can_t <= 0.0 and cans.size() < 2:
		can_t = randf_range(5.0, 8.0)
		if kind == "dive":
			cans.append([Vector2(randf_range(70, 570), 410), Vector2(0, -26)])
		else:
			var left := randf() < 0.5
			cans.append([Vector2(8 if left else 632, randf_range(70, 270)), Vector2(24 if left else -24, randf_range(-5, 5))])
	for q in cans:
		q[0] += q[1] * d
		if kind == "dive":
			q[0].x += sin(t * 1.6 + q[0].y * 0.02) * 12.0 * d
		if rep_i < 0 and pos.distance_to(q[0]) < 24.0:
			q[0] = Vector2(-999, 0)
			prop = minf(100.0, prop + 12.0)
			main._sfx("journal", -8)
			burst(pos, C_AQUA, 10)
			if kind == "dive":
				say("quillon", ["Oh, well swum! That's a lungful of the good stuff!", "It breathes out, you know. Very, very slowly."][tows % 2])
			else:
				ear(["Ah. That's the canister I lost in the spring.", "And that's the one that I said I hadn't lost."][fixed.count(true) % 2], "Spare canister. Somebody was careless. It was me; I put it there.")
	cans = cans.filter(func(q): return q[0].x > -30.0 and q[0].x < 670.0 and q[0].y > 20.0 and q[0].y < 430.0)

# Stop beside whoever lives down here, and they'll have a look at you.
var met := [0.0, 0.0, 0.0]
func _meet(d: float) -> void:
	for i in 3:
		if met[i] < 1.0 and rep_i < 0:
			var q: Array = Again.LIVES[i]
			if pos.distance_to(q[0]) < 38.0 and vel.length() < 34.0:
				met[i] = minf(1.0, met[i] + d * 2.0)
				if met[i] >= 1.0:
					main._pitched("crystal", [0, 4, 7][i], -10.0)
					burst(q[0], C_AQUA, 12)
					say("quillon", q[3], true)
			else:
				met[i] = maxf(0.0, met[i] - d)

func _d_lives(c: CanvasItem) -> void:
	for i in 3:
		var q: Array = Again.LIVES[i]
		var open: float = met[i]
		var p: Vector2 = q[0] + (Vector2.ZERO if main.fx_off or i > 0 else Vector2(sin(t * 0.7) * 5.0, sin(t * 1.1) * 6.0))
		for k in 4:
			c.draw_circle(p, q[2] * (0.35 + k * 0.16), Color(0.6, 0.95, 1.0, 0.05 * open), true, -1.0, true)
		var tex: Texture2D = main._img("spr/%s.png" % q[1])
		var h: float = q[2] * (0.72 + 0.28 * open)
		var w := h * tex.get_width() / tex.get_height()
		c.draw_texture_rect(tex, Rect2(p.x - w / 2.0, p.y - h / 2.0, w, h), false, Color(0.40, 0.50, 0.62).lerp(Color.WHITE, open))
		if i == 1 and open > 0.0: # the lodger
			for e in [-3.0, 3.0]:
				var eye := p + Vector2(-5.0 + e, -h * 0.40 - 5.0 * open)
				c.draw_circle(eye, 2.8, Color("fff6dc"), true, -1.0, true)
				c.draw_circle(eye + (pos - eye).normalized() * 1.1, 1.4, C_INK, true, -1.0, true)

func _u_walk(d: float) -> void:
	clock += d
	_can(d)
	if kind == "dive":
		_meet(d)
	if rep_i >= 0:
		vel = Vector2.ZERO
		if fix.update(self, d):
			fixed[rep_i] = true
			burst(Fix.MID, C_GOOD, 18)
			main._sfx("mission", -8)
			var n: int = fixed.count(true)
			if kind == "dive":
				say("quillon", ["That one's from the spring! It was humming, in the spring!", "Listen to that! No, don't. You'll be there all day. I was.", "All three! Home, please, before I cry on the radio."][n - 1], true)
			elif main.sim_mode:
				say("odile", ["Adequate. That is a compliment.", "Good. You read the panel before you touched it.", "All three. Now come in. People forget to come in."][n - 1], true)
			else:
				say("quill", ["That's holding. I've stopped holding it from in here.", "Two. She's stopped whistling. I'd rather got used to it.", "That's all of them. Do come in, Ambassador. There's tea."][n - 1], true)
			rep_i = -1
		return
	thrust = Input.get_vector("left", "right", "up", "down")
	if prop > 0.0:
		vel += thrust * 62.0 * d
		prop -= thrust.length() * (5.5 if _relaxed() else 9.0) * d
		if Input.is_action_pressed("back"):
			vel = vel.move_toward(Vector2.ZERO, 90.0 * d)
			prop -= (8.0 if _relaxed() else 13.0) * d
	vel.x += _tide() * d
	pos += vel * d
	if pos.x < 20 or pos.x > 620:
		vel.x *= -0.5
		pos.x = clampf(pos.x, 20, 620)
	if pos.y < 44 or pos.y > 380:
		vel.y *= -0.5
		pos.y = clampf(pos.y, 44, 380)
	var off := pos - W_LOCK
	if off.length() > 330.0:
		vel -= off.normalized() * 140.0 * d
	if prop <= 0.0 and vel.length() < 6.0 or prop <= -1.0:
		pos = W_LOCK + Vector2(0, -20)
		vel = Vector2.ZERO
		prop = 50.0
		tows += 1
		struggle += 2
		main._sfx("door", -8)
		if kind == "dive":
			say("quillon", "I've got you. Back to the bell. Breathe. There's no prize for it.", true)
		else:
			ear("I have the line, Ambassador. In you come. We'll say no more about it.", "Empty. I'm pulling you in, cadet. Half a tank, and think about it this time.", true)
	for i in 3:
		if not fixed[i] and pos.distance_to(panels[i]) < 24.0 and vel.length() < 38.0 and main._just("ok"):
			rep_i = i
			fix = Fix.new("plate" if kind == "walk" and str(main.get("mini_next")).begins_with("wn_") else kind, i)
			main._sfx("scan", -8)
	if fixed.count(true) == 3 and pos.distance_to(W_LOCK) < 26.0 and vel.length() < 45.0:
		result = int(prop)
		var grade := "Excellent" if (tows == 0 and prop > 40) else ("Good" if tows == 0 else "Completed")
		summary = "Spacewalk: %s. %d%% propellant left, %d seconds, towed back %d time%s." % [grade, int(prop), int(clock), tows, "" if tows == 1 else "s"]
		if kind == "dive":
			summary = "Descent: %s. %d%% air left, %d seconds, hauled back to the bell %d time%s." % [grade, int(prop), int(clock), tows, "" if tows == 1 else "s"]
			var n := met.count(1.0)
			if n > 0:
				summary += " And you met %s of the locals." % ["one", "two", "three"][n - 1]
		done = true

func _d_walk(c: CanvasItem) -> void:
	var dv: bool = kind == "dive"
	if dv:
		main._scene(c, "first_descent", 0.45)
	else:
		c.draw_texture_rect(main._img("ground/starfield.jpg"), Rect2(0, 0, 640, 400), true)
		_stars(c, 3, 60)
		_hull(c)
	if dv:
		_seabed(c)
		_d_lives(c)
	else:
		c.draw_texture_rect(main._img("spr/hull_hatch.png"), Rect2(W_LOCK.x - 24, W_LOCK.y - 22, 48, 48), false)
	if fixed.count(true) == 3:
		c.draw_arc(W_LOCK, 30.0 + (0.0 if main.fx_off else sin(t * 3.0) * 2.0), 0, TAU, 40, C_AQUA, 2.0, true)
	var tag := "BELL" if dv else "AIRLOCK"
	var tw: float = main.font.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 12.0
	c.draw_rect(Rect2(W_LOCK.x - tw / 2.0, W_LOCK.y + 32, tw, 15), Color(0.07, 0.10, 0.18, 0.8))
	main._ctxt(c, W_LOCK.y + 43, tag, 11, C_TEXT, W_LOCK.x - 40, 80)
	for i in 3:
		var p: Vector2 = panels[i]
		if dv:
			# a brass recorder on its weighted foot, with a lamp and two reels
			c.draw_rect(Rect2(p.x - 18, p.y - 14, 36, 28), Color("6d5230"))
			c.draw_rect(Rect2(p.x - 16, p.y - 12, 32, 22), Color("c39a55"))
			c.draw_rect(Rect2(p.x - 13, p.y - 9, 26, 12), Color("16323c"))
			for e in [-6.0, 6.0]:
				c.draw_circle(p + Vector2(e, -3), 4.5, Color("e8d3a0"), true, -1.0, true)
				c.draw_line(p + Vector2(e, -3) + Vector2.from_angle(t * 2.0) * 4.0, p + Vector2(e, -3) - Vector2.from_angle(t * 2.0) * 4.0, Color("6d5230"), 1.0, true)
			c.draw_circle(p + Vector2(0, 7), 2.2, C_GOOD if fixed[i] else Color(C_BAD, 0.5 + 0.5 * sin(t * 5.0)), true, -1.0, true)
		else:
			c.draw_texture_rect(main._img("spr/hull_panel_ok.png" if fixed[i] else "spr/hull_panel_damaged.png"), Rect2(p.x - 20, p.y - 20, 40, 40), false)
		c.draw_rect(Rect2(p.x - 18, p.y - 14, 36, 28), C_GOOD if fixed[i] else C_BAD, false, 2.0)
		if main._c("cb") == 1:
			main._ctxt(c, p.y - 20, "sealed" if fixed[i] else "open", 11, C_TEXT, p.x - 40, 80)
		if not fixed[i]:
			for k in 3:
				var a := t * 7.0 + k * 2.1 + i
				c.draw_circle(p + Vector2(cos(a) * 9.0, sin(a * 1.3) * 7.0), 1.5, Color(1, 0.8, 0.4, 0.5 + 0.5 * sin(a * 3.0)), true, -1.0, true)
			if rep_i < 0 and pos.distance_to(p) < 24.0:
				main._btn(c, p + Vector2(-20, -26), "A", ("Read" if dv else "Repair") if vel.length() < 38.0 else "Too fast")
	# the line back: slack hangs in a curve, and a taut one runs straight
	var sag := clampf(1.0 - pos.distance_to(W_LOCK) / 320.0, 0.0, 1.0) * 46.0
	var line := PackedVector2Array()
	for k in 21:
		var q := k / 20.0
		line.append(W_LOCK.lerp(pos, q) + Vector2(sin(q * PI) * sag, sin(q * TAU) * sag * 0.25))
	if not dv:
		c.draw_circle(pos + Vector2(5, 7), 11.0, Color(0.16, 0.12, 0.16, 0.28), true, -1.0, true)
	c.draw_polyline(line, Color(0.12, 0.10, 0.12, 0.45), 3.0, true)
	c.draw_polyline(line, Color("e9c66f"), 1.5, true)
	if dv:
		for k in 7:
			var u := fposmod((0.5 if main.fx_off else t * 0.5) + k / 7.0, 1.0)
			c.draw_arc(pos + Vector2(sin(u * 9.0 + k) * 5.0, -16.0 - u * 74.0), 1.4 + u * 2.6, 0, TAU, 12, Color(0.8, 0.96, 1.0, 0.7 * (1.0 - u)), 1.0, true)
	if rep_i < 0 and thrust.length() > 0.2 and prop > 0:
		c.draw_circle(pos - thrust.normalized() * 14.0, 3.0, Color(0.8, 0.95, 1.0, 0.7), true, -1.0, true)
	main._fig(c, main._char(main._suit_sheet()), Rect2(pos.x - 20, pos.y - 28, 40, 40), Rect2(0, 0, 96, 96))
	if twist and dv and not main.fx_off:
		var run := _tide()
		for i in 18:
			var gx := fposmod(i * 71.0 - cos(clock * 0.42) * 190.0, 700.0) - 30.0
			var gy := 46.0 + fposmod(i * 47.0, 320.0)
			c.draw_line(Vector2(gx, gy), Vector2(gx + run * 1.3, gy), Color(0.8, 0.96, 1.0, absf(run) / 20.0 * 0.45), 1.5, true)
	if twist and not dv and rep_i < 0:
		_d_dark(c)
	_hud(c, ("Recorders read %d of 3      Speed %d" if dv else "Panels repaired %d of 3      Speed %d") % [fixed.count(true), int(vel.length())], ("Air %d%%" if dv else "Propellant %d%%") % int(maxf(prop, 0)))
	c.draw_rect(Rect2(250, 8, 80, 8), Color(1, 1, 1, 0.15))
	c.draw_rect(Rect2(250, 8, clampf(prop / 100.0, 0, 1) * 80, 8), C_GOOD if prop > 30 else C_BAD)
	if main._c("cb") == 1 and prop <= 30:
		main._txt(c, Vector2(336, 17), "LOW", 11, C_TEXT)
	for q in cans:
		if dv:
			for k in 3:
				c.draw_circle(q[0] + Vector2([0, 12, -11][k], [0, 9, 11][k]), [11.0, 6.0, 5.0][k], Color(0.7, 0.95, 1.0, 0.22), true, -1.0, true)
				c.draw_arc(q[0] + Vector2([0, 12, -11][k], [0, 9, 11][k]), [11.0, 6.0, 5.0][k], 0, TAU, 24, Color(0.85, 0.98, 1.0, 0.85), 1.3, true)
		else:
			c.draw_circle(q[0], 15.0, Color(0.6, 0.9, 1.0, 0.18), true, -1.0, true)
			c.draw_set_transform(q[0], t * 0.9, Vector2.ONE)
			main._box(c, Rect2(-5, -10, 10, 19), Color("2f7f9a"), 4)
			c.draw_rect(Rect2(-5, -3, 10, 4), Color("fff0d8"))
			c.draw_rect(Rect2(-2, -13, 4, 4), Color("d8b877"))
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if rep_i >= 0:
		fix.draw(self, c)
	else:
		var x := 300.0
		if main.kb_mode:
			main._txt(c, Vector2(x, 391), "Hold %s: brake" % _brake(), 13, C_TEXT)
			x += 110.0
		else:
			x += main._btn(c, Vector2(x, 386), "B", "Brake")
		main._txt(c, Vector2(x, 391), _steer_word() + (": suit jets" if kind == "dive" else ": thruster puffs"), 13, C_DIM)
		if fixed.count(true) == 3:
			main._ctxt(c, 48, "All three read. Back to the bell." if dv else "All panels sealed. Return to the airlock.", 13, C_GOOD)
	_d_bits(c)
	_d_said(c, true)



const D_ROUNDS := [
	["An empty plate is the oldest thank-you there is. To leave food is to tell your host their work was not worth finishing.", [
		["Oldest where? On how many worlds have you checked?", 2, 0, "...Fewer than I implied. Go on."],
		["On Tessaly Station an empty bowl is an insult. It says the host was stingy.", 1, 0, "One station. Noted. One example is a start, not a case."],
		["Gratitude lives in the intention, not the crockery.", 1, 0, "Pretty. Hosts cannot see intentions. They can see plates."],
		["That's just your opinion.", -1, 0, "It is. That is how debates begin. Try answering it."]]],
	["Then learn each host's custom and follow it. Finish where finishing is polite. The principle stands: do as the host expects.", [
		["That's a different claim. You've stopped defending 'always'.", 2, 0, "Caught. Yes. I moved, and hoped you wouldn't notice."],
		["And if what the host expects would make me ill?", 1, 0, "Then we have a harder question, which I notice you have not answered either."],
		["That's fair. Where I know the custom, I should follow it.", 0, 1, "Good. You gave up nothing true and the room trusts you more."],
		["Rules are made to be broken.", -1, 0, "By people who have understood them first. You have not shown that yet."]]],
	["A guest who refuses food puts their own comfort above their host's dignity. Is your stomach worth more than their honour?", [
		["That's a false choice. I can honour them by saying why, and asking what would.", 2, 0, "Yes. There were never only two doors. Well seen."],
		["Half the Service's medical evacuations begin with a polite ambassador and an unfamiliar plate.", 1, 0, "The room laughed. Laughter is not a refutation, but I'll allow it."],
		["Sometimes, yes. A little discomfort is a fair price for their dignity.", 0, 1, "An honest answer. It will make your next point land harder."],
		["My stomach is none of your business.", -1, 0, "It is the entire subject of the motion."]]],
	["And when you cannot explain? No shared language. Forty people watching. The dish is in front of you.", [
		["Then I eat what I safely can, get some of it wrong, and apologise afterwards. There's no clean answer.", 2, 1, "Good. Most candidates invent a clean answer. There isn't one."],
		["Then 'always finish' still fails. It has only become harder to avoid.", 1, 0, "True, and a little too comfortable. You answered the motion, not the moment."],
		["That's what a survey unit is for. Scan first, eat second.", 1, 0, "Practical. Until the day the unit is in orbit and you are not."],
		["That would never happen.", -1, 0, "It happens on roughly one posting in three."]]],
	["So your position is that there is no rule at all. How convenient.", [
		["No. My rule is: ask first; when you can't, do the least harm and own it. That's harder than 'always'.", 2, 0, "It is. And that is why it is the better rule."],
		["Is 'always' a rule, or a way to stop thinking?", 1, 0, "A sharp question. I'd have liked your answer to it as well."],
		["It's less tidy than yours. I'd rather be untidy and right.", 1, 1, "Hm. I can't argue with the untidiness."],
		["At least I'm not wrong.", -1, 0, "That remains to be shown, and that sentence did not show it."]]],
]
const G_ROUNDS := [
	["The ground was never registered. Nine hundred years, and not one signature. I registered it. Where is the wrong?", [
		["The Ledger stands on a lectern two paces high and must be signed 'unassisted'. They couldn't reach the pen.", 2, 0, "A fact, and I can't deny it. I have seen the lectern."],
		["Living somewhere for nine hundred years is a kind of signature.", 1, 0, "Poetic. The Rulebook has no entry under 'kind of'."],
		["It was unregistered. That part is true.", 0, 1, "Thank you. It's rare to be granted the true part."],
		["You're a thief.", -1, 0, "I am a claimant. Thieves don't file in triplicate."]]],
	["The rules are the same for everyone. One counter, one skiff, one table. What could be fairer than that?", [
		["The same step isn't the same climb. A rule can treat everyone alike and still only let some through.", 2, 0, "...Yes. I have known that for some time. It is how I chose this canyon."],
		["Then you won't object if the next counter is forty centimetres high. For everyone.", 1, 0, "The stands enjoyed that rather more than I did."],
		["Equal rules matter. I wouldn't want a Fair without them.", 0, 1, "Nor would I. We agree on more than this crowd would like."],
		["Rules are only words.", -1, 0, "On this world, Ambassador, words are all that stands between a quarrel and a war."]]],
	["I have offered them wages and their doors. Nobody is harmed. Who here is worse off if I win?", [
		["They'd keep the doors and lose the right to say whose doors they are. That is the harm.", 2, 0, "That is... precisely what a title is. Well put."],
		["Ask them. They are at your knee. You haven't once looked down.", 1, 1, "...I have now. I take the point."],
		["The wages are fair. I'll say that for the offer.", 0, 1, "They are. I do not cheat on wages. It is bad for the valves."],
		["Everyone. Somehow.", -1, 0, "'Somehow' is not an argument. It is a weather report."]]],
	["Then change the rule, if you can. Until somebody does, the law is the law, and I am inside it.", [
		["You are. So the question isn't whether you broke the law. It's what kind of Fair this law makes.", 2, 0, "That is a question for them, not for me. And I notice they are listening."],
		["Who lit this tent, Factor? Who strung it? Whose water is everybody here drinking?", 2, 0, "The stands are answering for me. I had hoped they wouldn't."],
		["That's true. You have been inside the law the whole time.", 0, 1, "I have. Thank you for saying so in front of sixty thousand."],
		["The law is wrong, so it doesn't count.", -1, 0, "Then nothing counts, and I'll have the canyon by lunchtime."]]],
]
const F_ROUNDS := [
	["The Meridian reaches every world before us, and leaves a bill. One ship cannot be everywhere. Fifty can. Where is the flaw?", [
		["Fifty ships arrive fifty times as fast. Nothing in your motion makes them listen fifty times as well.", 2, 0, "...No. It doesn't. That would need a second motion."],
		["Being first is not the same as being wanted.", 1, 0, "A slogan. Though I notice I can't put a number against it."],
		["You're right that one ship is too few. I have felt it.", 0, 1, "Thank you. Then we differ only on the cure."],
		["The Meridian isn't our concern.", -1, 0, "It is the concern of every world it reaches. You, of all people, know that."]], "Delegate Voss", "delegate_voss"],
	["We went to Asterion to help, and Asterion fell. Two hundred years of atonement, and still we go out. When does a people learn?", [
		["Asterion asked us to leave, and we stayed. The lesson is to leave when asked. Not never to come.", 2, 0, "...That is a narrower lesson than mine. It may be the truer one."],
		["Some of the worlds that wrote to us would have had nobody.", 1, 0, "Yes. And some would have been better with nobody. You cannot tell me which in advance."],
		["I can't promise that we've learned. I can only tell you what I did.", 0, 1, "That is the first honest sentence spoken in this chamber today."],
		["That was two hundred years ago.", -1, 0, "It was. I had hoped that would make us wiser, and not merely later."]], "Delegate Tanaka", "delegate_tanaka"],
	["Then train them well, and send them. If the fault is in the listening, teach listening. You learned it. So can fifty more.", [
		["I learned it by being alone with it. Fifty with a fleet behind them never will be.", 2, 0, "You are saying the weakness is the method. That is... inconvenient."],
		["I had a year, a robot, and a great deal of luck.", 1, 0, "Modest. Not an argument. But I'll grant you the luck."],
		["They could learn. I would want to teach them myself.", 0, 1, "Then I shall hold you to that, whichever way this goes."],
		["Nobody can be taught this.", -1, 0, "Then what, precisely, is the Academy on that hill for?"]], "Delegate Voss", "delegate_voss"],
	["And if we stay home, and the worlds still call? I have thought about it. We let the call go unanswered. It is terrible. It is also the only help that has never once done harm.", [
		["It is the only help we never have to look at. That isn't the same as doing no harm.", 2, 0, "...No. It is not. I have been careful, all these years, not to look at that."],
		["The Meridian will answer instead, and send the bill.", 1, 0, "Yes. And the bill, at least, is honest about what it is."],
		["You may be right. I haven't an answer that would satisfy you.", 0, 1, "I did not ask to be satisfied. Thank you for not pretending."],
		["Staying home is cowardice.", -1, 0, "At my age one learns that some of it is. Not all."]], "Delegate Tanaka", "delegate_tanaka"],
]
func _s_fdebate() -> void:
	_s_debate()
func _u_fdebate(d: float) -> void:
	_u_debate(d)
func _d_fdebate(c: CanvasItem) -> void:
	_d_debate(c)
var dr: Array = D_ROUNDS
func _s_gdebate() -> void:
	_s_debate()
func _u_gdebate(d: float) -> void:
	_u_debate(d)
func _d_gdebate(c: CanvasItem) -> void:
	_d_debate(c)
var d_round := 0
var d_sel := 0
var d_ground := 0
var d_cred := 0
var d_reply := ""
var d_last := 0

var d_opts := []

# The people in the room. They stand nearer whoever they're agreeing with, and
# they walk over when they change their minds.
const ROOM := {
	"debate": ["reyes", "citizen_a", "moreau", "peer_woman", "juno", "peer_man", "citizen_c", "ines", "tomas", "citizen_d", "oskar", "citizen_b"],
	"gdebate": ["jubb_citizen_a", "nim_citizen_a", "jubb_citizen_b", "nim_citizen_b", "nim_child", "jubb_citizen_a", "nim_engineer", "jubb_citizen_b", "nim_citizen_a", "chef", "nim_citizen_b", "racer"],
	"fdebate": ["citizen_a", "delegate_ruiz", "journalist", "concord_citizen", "citizen_c", "old_ambassador", "citizen_b", "concord_citizen", "clerk_of_assembly", "citizen_d", "juno", "keeper"],
}
const ROOM_SAID := {
	"over": ["%s to your side. One of them brings a chair.", "%s to your side, and pretend to have been there all along.", "%s to your side. Somebody at the back says, 'Hm!'", "%s to your side. It gets crowded. They're pleased about it."],
	"away": ["Feet shuffle. %s the other way.", "Somebody coughs. %s the other way.", "%s the other way, looking at the floor."],
	"still": ["Nobody moves, but there's a good deal of nodding.", "A quiet sort of rustle. They liked that you said it.", "Nobody changes sides. Somebody writes it down."],
}
var room := [] # each of them: [who, where they are, where they're going]
var room_said := ""
var room_who := 0 # who's saying what your answer did
var room_line := ""

func _room_place(i: int, mine: bool) -> float:
	return 352.0 + (i / 2) * 42.0 + (i % 2) * 14.0 if mine else 288.0 - (i / 2) * 42.0 - (i % 2) * 14.0

# How many of the twelve are on your side. It starts even.
func _room_count() -> int:
	return clampi(6 + int(round(d_ground * 0.75)), 1, 12)

func _room_sort() -> void:
	var n := _room_count()
	var by := range(room.size())
	by.sort_custom(func(a, b): return room[a][1] > room[b][1])
	for k in by.size():
		room[by[k]][2] = _room_place(n - 1 - k, true) if k < n else _room_place(k - n, false)

func _room_moves(was: int) -> void:
	var n := _room_count() - was
	var words := ["Nobody comes", "One of them comes", "Two of them come", "Three of them come", "Four of them come"]
	if n > 0:
		room_said = str(ROOM_SAID["over"][d_round % 4]) % (words[mini(n, 4)] + " over")
	elif n < 0:
		room_said = str(ROOM_SAID["away"][d_round % 3]) % str(words[mini(-n, 4)]).replace("comes", "goes").replace("come", "go")
	else:
		room_said = str(ROOM_SAID["still"][d_round % 3])
	_room_sort()
	# Somebody says why: one of those who are walking, or else somebody on the side that liked it.
	var best := 9999.0
	for i in room.size():
		var over: bool = (room[i][1] > 320.0) != (room[i][2] > 320.0)
		var how := absf(room[i][2] - 320.0) + (0.0 if over else 1000.0) + (0.0 if (room[i][2] > 320.0) == (d_last >= 0) else 2000.0)
		if how < best:
			best = how
			room_who = i

func _s_debate() -> void:
	d_opts = []
	dr = G_ROUNDS if kind == "gdebate" else (F_ROUNDS if kind == "fdebate" else D_ROUNDS)
	for r in dr:
		var o: Array = r[1].duplicate()
		o.shuffle()
		d_opts.append(o)
	d_round = 0
	d_sel = 0
	d_ground = 0
	d_cred = 0
	d_reply = ""
	room = []
	for i in 12:
		var x := _room_place(i / 2, i % 2 == 0)
		room.append([ROOM[kind][i], x, x])
	_room_sort()

func _u_debate(d: float) -> void:
	for p in room:
		p[1] = p[2] if main.fx_off else move_toward(p[1], p[2], 70.0 * d)
	if d_reply != "":
		if main._just("ok"):
			d_reply = ""
			d_round += 1
			d_sel = 0
			if d_round >= dr.size():
				var total := d_ground + mini(d_cred, 2)
				result = total
				var grade := "You carried the room" if total >= 7 else ("You held your ground" if total >= 4 else "You lost the room")
				summary = "Debate: %s. Ground %d, credibility %d. %d of the twelve finished on your side." % [grade, d_ground, d_cred, _room_count()]
				if total >= 4 and kind != "debate" and Again.CREED.has(main.S.get("creed", "")):
					summary += " " + Again.CREED[main.S["creed"]]
				done = true
		return
	var n: int = d_opts[d_round].size()
	if main._rep("down"):
		d_sel = (d_sel + 1) % n
		main._sfx("move", -12)
	if main._rep("up"):
		d_sel = (d_sel + n - 1) % n
		main._sfx("move", -12)
	if main._just("ok"):
		var o: Array = d_opts[d_round][d_sel]
		var was := _room_count()
		d_ground += o[1]
		d_cred += o[2]
		d_last = o[1]
		d_reply = o[3]
		main._sfx("ok" if o[1] > 0 or o[2] > 0 else "back", -6)
		room_line = Again.room_line(kind, dr, d_round, o)
		_room_moves(was)
		if o[1] >= 2:
			burst(Vector2(470, 300), C_AMB, 16)
		if not (o[1] > 0 or o[2] > 0):
			struggle += 1

func _d_debate(c: CanvasItem) -> void:
	var gd: bool = kind == "gdebate"
	var fd: bool = kind == "fdebate"
	var rd: Array = dr[mini(d_round, dr.size() - 1)]
	main._scene(c, "assembly_in_session" if fd else ("opening_parade" if gd else "space_transit"), 0.72 if gd or fd else 0.6)
	main._ctxt(c, 30, "Question: what becomes of the Outreach Service" if fd else ("Motion: the canyon wall is unregistered ground, and may be claimed" if gd else "Motion: a guest must always finish what is on their plate"), 14, C_TEXT if gd or fd else C_DIM)

	var bar := Rect2(140, 44, 360, 10)
	c.draw_rect(bar, Color(1, 1, 1, 0.12))
	c.draw_rect(Rect2(bar.position.x + 180 - 1, bar.position.y - 3, 2, 16), C_DIM)
	var gx := clampf(180.0 + d_ground * 18.0, 0, 360)
	c.draw_rect(Rect2(bar.position.x + minf(180, gx), bar.position.y, absf(gx - 180), 10), C_GOOD if d_ground >= 0 else C_BAD)
	c.draw_circle(Vector2(bar.position.x + gx, bar.position.y + 5), 6.0, C_TEXT, true, -1.0, true)
	main._txt(c, Vector2(86, 54), str(rd[2]).split(" ")[1] if fd else ("Vesh" if gd else "Odile"), 12, C_DIM)
	main._txt(c, Vector2(508, 54), "You", 12, C_DIM)
	main._txt(c, Vector2(508, 72), "Credibility " + "+".repeat(d_cred), 12, C_LAV)
	c.draw_texture_rect(main._face(str(rd[3]) if fd else ("rival" if gd else "odile")), Rect2(40, 84, 110, 110), false)
	c.draw_rect(Rect2(40, 84, 110, 110), Color("4b5984"), false, 1.5)
	main._panel(c, Rect2(164, 84, 436, 110))
	main._txt(c, Vector2(178, 104), str(rd[2]) if fd else ("Factor Vesh" if gd else "Instructor Odile"), 13, C_AQUA)
	var line: String = d_reply if d_reply != "" else dr[d_round][0]
	main._wrap(c, Vector2(178, 124), 410, line, _size(line, 410.0, 78.0, 14), C_TEXT)
	if d_reply != "":
		var verdict := "Strong point" if d_last >= 2 else ("Fair point" if d_last == 1 else ("Conceded honestly" if d_last == 0 else "Dodged"))
		main._ctxt(c, 226, verdict, 15, C_GOOD if d_last > 0 else (C_LAV if d_last == 0 else C_BAD))
		main._ctxt(c, 248, room_said, 13, C_TEXT)
		main._btns(c, 272, [["A", "Continue"]])
		_d_room(c)
	else:
		var opts: Array = d_opts[d_round]
		main._panel(c, Rect2(40, 206, 560, opts.size() * 40 + 12))
		var osz := 16
		for o in opts:
			osz = mini(osz, _size(str(o[0]), 530.0, 40.0, 13))
		for i in opts.size():
			var y := 212.0 + i * 40
			if i == d_sel:
				main._box(c, Rect2(44, y, 552, 38), Color(C_AQUA, 0.16))
			var one: bool = main.font.get_string_size(str(opts[i][0]), HORIZONTAL_ALIGNMENT_LEFT, -1, osz).x <= 530.0
			main._wrap(c, Vector2(58, y + (24 if one else 16)), 530, opts[i][0], osz, C_TEXT if i == d_sel else C_DIM)
		main._ctxt(c, 392, "Round %d of %d" % [d_round + 1, dr.size()], 12, C_DIM)



const T_PUZZLES := [
	{ "ex": [[[1, 2], "Water flows."], [[1, 3], "Water sleeps."], [[4, 2], "Time flows."]],
	 "q": [4, 3], "opts": ["Time sleeps.", "Water flows.", "Time flows.", "Sleep flows."], "a": 0,
	 "why": "The first mark is the thing, the second is what it does." },
	{ "ex": [[[1, 2], "Water flows."], [[5, 1, 2], "Water does not flow."], [[6, 3], "The child sleeps."]],
	 "q": [5, 6, 3], "opts": ["The child sleeps.", "The child does not sleep.", "Water does not sleep.", "The child does not flow."], "a": 1,
	 "why": "One mark at the front turns the whole sentence into 'not'." },
	{ "ex": [[[6, 7, 1], "The child drinks water."], [[6, 6, 3], "The children sleep."], [[5, 6, 3], "The child does not sleep."]],
	 "q": [5, 6, 6, 7, 1], "opts": ["The child does not drink water.", "The children drink water.", "The children do not drink water.", "The children do not sleep."], "a": 2,
	 "why": "A doubled mark means more than one, and 'not' still leads." },
	{ "ex": [[[8, 7, 1], "The guest drinks water."], [[8, 3], "The stranger sleeps."], [[6, 2], "The child leaves."], [[1, 2], "Water flows."]],
	 "q": [5, 8, 8, 2], "opts": ["The strangers do not flow.", "The guest does not leave.", "The guests do not leave.", "The children do not leave."], "a": 2,
	 "why": "'Guest' and 'stranger' are one mark, and so are 'flow' and 'leave'. The rest of the sentence tells you which. People can't flow." },
]
var q_i := 0
var q_sel := 0
var q_tries := 0
var q_first := 0
var q_state := ""
var q_at := 0 # the mark in the question that you're pointing at
var q_out := [] # answers it isn't
var q_note := -1.0 # the phrase, played through when you have it

var q_order := [0, 1, 2, 3]
var tp: Array = T_PUZZLES
const S1_PUZZLES := [
	{ "ex": [[[11, 12], "We hear."], [[13, 14], "The small one sings."]],
	 "q": [11, 14], "opts": ["We sing.", "We hear.", "The small one hears.", "The small one sings."], "a": 0,
	 "why": "First who, then what they do. It is a very plain grammar. It wants to be understood." },
	{ "ex": [[[13, 14], "The small one sings."], [[13, 13, 14], "The small ones sing."], [[11, 12, 13], "We hear the small one."]],
	 "q": [11, 12, 13, 13], "opts": ["We hear the small one.", "The small ones hear us.", "We hear the small ones.", "The small ones sing."], "a": 2,
	 "why": "A doubled mark is more than one. It has noticed there are several of them." },
	{ "how": "gap", "ex": [[[13, 13, 14], "The small ones sing."], [[13, 13, 14, 16], "Do the small ones sing?"], [[11, 17], "We are afraid."]],
	 "means": "Are the small ones afraid?", "q": [13, 13, 17, 0], "opts": [16, 14, 12, 11], "a": 0,
	 "why": "The last mark rises. It turns the whole phrase into a question." },
]
const S2_PUZZLES := [
	{ "ex": [[[11, 23], "We are quiet."], [[21, 14], "The gardeners sing."], [[11, 14], "We sing."]],
	 "q": [21, 23], "opts": ["The gardeners sing.", "We are quiet.", "The gardeners are quiet.", "We are the gardeners."], "a": 2,
	 "why": "A new word, for someone who is neither 'we' nor 'the small ones'." },
	{ "how": "say", "ex": [[[21, 25], "The gardeners come."], [[24, 11, 14], "We do not sing."], [[21, 23], "The gardeners are quiet."]],
	 "means": "The gardeners do not come.", "q": [24, 21, 25], "tray": [21, 11, 25, 24, 23],
	 "why": "The mark at the front is 'not'. It sings it back to you, more slowly than the others." },
	{ "ex": [[[26, 14], "You sing."], [[13, 13, 17, 16], "Are the small ones afraid?"], [[21, 23], "The gardeners are quiet."]],
	 "q": [26, 21, 16], "opts": ["You are the gardeners.", "Are the gardeners quiet?", "Are you the gardeners?", "Do you sing?"], "a": 2,
	 "why": "No doing-word at all: 'you', 'gardeners', and the rising mark. It is asking who you are." },
]
const L_PUZZLES := [
	{ "ex": [[[41], "Bao, crossing the camp with the bowl."], [[41, 42], "Bao, walking past the ringed garden."], [[43], "The old silver one, arriving."]],
	 "q": [43, 42], "opts": ["The old one, at the garden.", "Bao, at the garden.", "The old one and Bao.", "The garden is old."], "a": 0,
	 "why": "A sign for a who and a sign for a where. They can be put together in ways nobody showed them." },
	{ "ex": [[[41, 42], "Bao, at the garden."], [[41, 44], "Flashed at the mess window. Bao is across camp."], [[43, 42], "The old one, at the garden."]],
	 "how": "pick", "ask": "The same window, with the end of the clip covered up. This time Bao's standing right there. It's the old silver one who's gone. What will they flash?", "opts": [[43, 44], [43, 42], [41, 44], [41, 42]], "a": 0,
	 "why": "'The old one: not here.' And there it is. The window was a coincidence. The sign goes wherever somebody is missing." },
	{ "ex": [[[45, 42], "Two years ago: another silver one, alive, at the garden."], [[43, 44], "The old one: not here."]],
	 "q": [45, 44], "opts": ["That one is at the stones.", "The stones are not here.", "That one: not here.", "Come to the garden."], "a": 2,
	 "why": "This is seen only at the heap of stones, at dusk. They are saying it of someone who died." },
]
const V_PUZZLES := [
	{ "ex": [[[51, 52], "We tend. (Beside it: a hand over a seedling.)"], [[51, 54], "We listen. (A figure, sitting, head tilted.)"], [[52, 53], "Tending, too much. (A seedling bent under a hand.)"]],
	 "q": [51, 52, 53], "opts": ["We tended too much.", "We listen too much.", "We tend.", "Too much listening."], "a": 0,
	 "why": "They carved the bent seedling very carefully. They wanted that picture understood." },
	{ "how": "order", "ex": [[[51, 54], "We listen."], [[55, 52], "Now: tending. (A sun, directly overhead.)"], [[52, 53], "Tending, too much. (A seedling bent under a hand.)"]],
	 "ask": "Three lines, from three arms of the spiral. Which was cut first, and which after that?", "lines": [[51, 52], [51, 52, 53], [55, 51, 54]],
	 "why": "'We tend. We tended too much. Now we listen.' Something changed, and the last one says what it changed to." },
	{ "ex": [[[56, 52], "No tending."], [[51, 57], "We come. (A small ship above a world.)"], [[55, 51, 54], "Now we listen."]],
	 "q": [51, 56, 57], "opts": ["We come now.", "Do not come.", "We do not come.", "We do not listen."], "a": 2,
	 "why": "Not 'we cannot'. 'We do not'. It was a decision, and they wrote it where it would be found." },
]
func _s_vault() -> void:
	_s_translate()
func _u_vault(d: float) -> void:
	_u_translate(d)
func _d_vault(c: CanvasItem) -> void:
	_d_translate(c)
func _s_lumen() -> void:
	_s_translate()
func _u_lumen(d: float) -> void:
	_u_translate(d)
func _d_lumen(c: CanvasItem) -> void:
	_d_translate(c)
func _s_song1() -> void:
	_s_translate()
func _u_song1(d: float) -> void:
	_u_translate(d)
func _d_song1(c: CanvasItem) -> void:
	_d_translate(c)
func _s_song2() -> void:
	_s_translate()
func _u_song2(d: float) -> void:
	_u_translate(d)
func _d_song2(c: CanvasItem) -> void:
	_d_translate(c)
func _s_dive() -> void:
	_s_walk()
func _u_dive(d: float) -> void:
	_u_walk(d)
func _d_dive(c: CanvasItem) -> void:
	_d_walk(c)

# What somebody on the floor made of it.
func _d_heard(c: CanvasItem, head: Vector2) -> void:
	var sz := 13 if main._c("tsize") == 0 else 15
	var w: float = main.font.get_string_size(room_line, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x + 22.0
	var r := Rect2(clampf(head.x - w / 2.0, 8.0, 632.0 - w), 289, w, 24)
	var tip := Vector2(clampf(head.x, r.position.x + 12.0, r.end.x - 12.0), 312)
	main._box(c, r, Color("fff3dc"), 9)
	c.draw_colored_polygon(PackedVector2Array([tip + Vector2(-6, 0), tip + Vector2(6, 0), Vector2(head.x, maxf(head.y - 1.0, 318.0))]), Color("fff3dc"))
	main._txt(c, Vector2(r.position.x + 11, 306), room_line, sz, C_INK)

# The floor between the two of you, and everyone standing on it.
func _d_room(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 340, 640, 60), Color(0.05, 0.06, 0.13, 0.72))
	c.draw_line(Vector2(0, 340), Vector2(640, 340), Color("d8b877"), 1.5, true)
	c.draw_dashed_line(Vector2(320, 342), Vector2(320, 398), Color(C_AMB, 0.7), 1.5, 5.0)
	for side in 2:
		var i := 0
		for p in room:
			var walking: bool = absf(p[2] - p[1]) > 1.0
			var right: bool = p[1] > 320.0
			var front := i % 2 == 1
			i += 1
			if front != (side == 1):
				continue
			var tall := 62.0 if not str(p[0]).begins_with("nim") else 46.0
			var hop := 0.0 if walking or main.fx_off or not right or d_last < 1 else absf(sin(t * 7.0 + p[1])) * 3.0
			j_at = t
			if p == room[room_who]:
				_d_heard(c, Vector2(p[1], 382.0 + side * 9.0 - tall))
			_j_fig(c, p[0], Vector2(p[1], 382.0 + side * 9.0 - hop), (2 if p[2] > p[1] else 1) if walking else 0, walking, tall)
	_d_bits(c)

func _s_translate() -> void:
	tp = S1_PUZZLES if kind == "song1" else (S2_PUZZLES if kind == "song2" else (L_PUZZLES if kind == "lumen" else (V_PUZZLES if kind == "vault" else T_PUZZLES)))
	if _again() != "":
		tp = Again.WALLS[_again()]
	q_i = 0
	q_first = 0
	_q_new()

var q_how := "read" # what this one wants done with it: see games_again.gd
var q_put := [] # the marks put down so far, or the lines, in the order that you've said

func _q_new() -> void:
	q_how = str(tp[q_i].get("how", "read"))
	q_order = range(tp[q_i]["lines"].size() if q_how == "order" else 4)
	q_order.shuffle()
	while q_how == "order" and q_order == range(q_order.size()):
		q_order.shuffle() # never the right way round to begin with
	q_sel = 0
	q_tries = 0
	q_state = ""
	q_at = 0
	q_out = []
	q_put = []
	q_note = -1.0

# The marks that you're choosing among them with left and right, and the one you're pointing at.
func _q_line() -> Array:
	var pz: Dictionary = tp[q_i]
	match q_how:
		"say":
			return pz["tray"]
		"pick":
			return pz["opts"][q_order[q_sel]]
		"order":
			return pz["lines"][q_order[q_sel]]
		"gap":
			return [pz["opts"][q_order[q_sel]]]
	return pz["q"]

func _q_mark() -> int:
	var l := _q_line()
	return int(l[clampi(q_at, 0, l.size() - 1)])

# The whole thing, once it's done.
func _q_whole() -> Array:
	var pz: Dictionary = tp[q_i]
	match q_how:
		"gap":
			return pz["q"].map(func(m): return pz["opts"][pz["a"]] if m == 0 else m)
		"pick":
			return pz["opts"][pz["a"]]
		"order":
			return pz["lines"][-1]
	return pz["q"]

func _q_right() -> void:
	if q_tries == 0:
		q_first += 1
	q_state = "right"
	q_note = 0.0
	_q_sing(int(_q_whole()[0]))
	burst(Vector2(320, 200), C_LAV, 14)

func _q_wrong() -> void:
	q_tries += 1
	struggle += 1
	q_state = "wrong"
	main._sfx("back", -6)

# Every mark has a note of its own, the same wherever it turns up.
func _q_sing(id: int) -> void:
	main._pitched("crystal", [0, 2, 4, 7, 9, 12, 14, 16, 5, 11][(id * 3 + id / 10) % 10], -11.0)

func _u_translate(d: float) -> void:
	if q_note >= 0.0:
		var whole := _q_whole()
		var was := int(q_note)
		q_note += d * 3.4
		if int(q_note) != was:
			if int(q_note) < whole.size():
				_q_sing(int(whole[int(q_note)]))
			else:
				q_note = -1.0
	if q_state == "right":
		if main._just("ok"):
			q_i += 1
			if q_i >= tp.size():
				q_i = tp.size() - 1
				result = q_first
				summary = "Translation: %d of %d solved on the first try." % [q_first, tp.size()]
				done = true
			else:
				_q_new()
		return
	if q_how != "say":
		for k in [["down", 1], ["up", q_order.size() - 1]]:
			if main._rep(k[0]):
				q_sel = (q_sel + k[1]) % q_order.size()
				if q_how == "gap":
					_q_sing(_q_mark())
				else:
					main._sfx("move", -12)
				if q_how != "read":
					q_at = 0
	var line := _q_line()
	if line.size() > 1:
		for k in [["right", 1], ["left", line.size() - 1]]:
			if main._just(k[0]):
				q_at = (q_at + k[1]) % line.size()
				_q_sing(_q_mark())
	if q_how in ["say", "order"] and main._just("back") and not q_put.is_empty():
		q_put.pop_back()
		main._sfx("back", -12)
	if not main._just("ok"):
		return
	match q_how:
		"say":
			_q_sing(_q_mark())
			q_put.append(_q_mark())
			var want: Array = tp[q_i]["q"]
			if q_put.size() < want.size():
				q_state = ""
			elif q_put.map(func(m): return int(m)) == want.map(func(m): return int(m)):
				_q_right()
			else:
				_q_wrong()
				# as far as it was right, it stays
				var n := 0
				while int(q_put[n]) == int(want[n]):
					n += 1
				q_put = q_put.slice(0, n)
		"order":
			if q_put.has(q_order[q_sel]):
				return
			q_put.append(q_order[q_sel])
			main._sfx("ok", -10)
			q_state = ""
			if q_put.size() == q_order.size():
				if q_put == range(q_put.size()):
					_q_right()
				else:
					_q_wrong()
					q_put = []
		_:
			if q_order[q_sel] == int(tp[q_i]["a"]):
				_q_right()
			else:
				_q_wrong()
				if not q_out.has(q_order[q_sel]):
					q_out.append(q_order[q_sel])

func _glyph(c: CanvasItem, id: int, p: Vector2, s: float, col: Color) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = id * 7919 + 13
	var n := 3 + rng.randi() % 2
	for i in n:
		var kind_i := rng.randi() % 3
		var a := Vector2(rng.randf(), rng.randf()) * s
		var b := Vector2(rng.randf(), rng.randf()) * s
		if kind_i == 0:
			c.draw_line(p + a, p + b, col, 2.0, true)
		elif kind_i == 1:
			c.draw_arc(p + Vector2(s, s) * 0.5, s * (0.25 + 0.2 * rng.randf()), rng.randf() * TAU, rng.randf() * TAU + PI, 12, col, 2.0, true)
		else:
			c.draw_circle(p + a, 2.2, col, true, -1.0, true)
			c.draw_line(p + a, p + Vector2(a.x, b.y), col, 2.0, true)

func _sentence(c: CanvasItem, ids: Array, p: Vector2, s: float, col: Color, lit := -1) -> float:
	var x := p.x
	for id in ids:
		if int(id) == lit:
			main._box(c, Rect2(x - 3, p.y - 3, s + 6, s + 6), Color(C_AMB, 0.26), 5)
		_glyph(c, int(id), Vector2(x, p.y), s, col)
		x += s + 8.0
	return x

func _d_translate(c: CanvasItem) -> void:
	main._scene(c, "singing_dock" if kind == "song1" else ("the_choir" if kind == "song2" else ("the_garden" if kind == "lumen" else ("vault_opens" if kind == "vault" else "space_transit"))), 0.65)
	var pz: Dictionary = tp[q_i]
	main._ctxt(c, 30, ("Translation %d of %d" if kind == "translate" else "Phrase %d of %d") % [q_i + 1, tp.size()], 14, C_DIM)
	var row := 34.0 if pz["ex"].size() < 4 else 25.5
	main._panel(c, Rect2(40, 42, 560, row * pz["ex"].size() + 16))
	var y := 52.0
	# The meanings start in the middle, or sooner if one of them is long.
	var tz := 14 if main._c("tsize") == 0 else 17
	var mx := 250.0
	for ex in pz["ex"]:
		mx = minf(mx, 584.0 - main.font.get_string_size(str(ex[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, tz).x)
	var won := q_state == "right"
	var whole := _q_whole()
	var here := int(q_note) if won else q_at
	var mark: int = (int(whole[here]) if here >= 0 and here < whole.size() else -1) if won else _q_mark()
	for ex in pz["ex"]:
		_sentence(c, ex[0], Vector2(58, y), 22.0, C_AQUA, mark)
		main._txt(c, Vector2(mx, y + 17), ex[1], tz, C_TEXT)
		y += row
	y += 22.0
	match q_how:
		"read":
			main._txt(c, Vector2(58, y + 20), "What does this say?", 13, C_DIM)
			var qx := maxf(mx, 200.0)
			if mark >= 0:
				main._box(c, Rect2(qx + here * 36.0 - 4, y - 4, 36, 36), Color(C_AMB, 0.26), 6)
			_sentence(c, pz["q"], Vector2(qx, y), 28.0, C_LAV)
			if not won:
				main._txt(c, Vector2(maxf(qx + pz["q"].size() * 36.0 + 14.0, 470.0), y + 20), "<  >  Where else?", 13, C_DIM)
		"gap", "say":
			var words: String = pz["means"]
			main._txt(c, Vector2(58, y + 20), words, tz, C_TEXT)
			var qx: float = maxf(250.0, 58.0 + main.font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, tz).x + 24.0)
			for i in pz["q"].size():
				var box := Rect2(qx + i * 36.0 - 4, y - 4, 34, 34)
				var id := int(whole[i])
				if not won:
					id = int(pz["q"][i]) if q_how == "gap" else (int(q_put[i]) if i < q_put.size() else 0)
				if q_how == "say" or int(pz["q"][i]) == 0:
					main._box(c, box, Color(C_LAV, 0.16), 6)
					c.draw_rect(box, Color(C_LAV, 0.55), false, 1.0)
				if won and i == here:
					main._box(c, box, Color(C_AMB, 0.26), 6)
				if id != 0:
					_glyph(c, id, Vector2(qx + i * 36.0, y), 26.0, C_LAV)
			if q_how == "gap" and not won:
				main._txt(c, Vector2(qx + pz["q"].size() * 36.0 + 12.0, y + 20), "Which one's missing?", 13, C_DIM)
		_:
			var words: String = pz["ask"]
			main._wrap(c, Vector2(58, y + 8), 524, words, _size(words, 524.0, 40.0, 13), C_TEXT)
	y += 44.0
	main._panel(c, Rect2(40, y, 560, 4 * 26 + 12))
	if q_how == "say":
		for i in pz["tray"].size():
			var box := Rect2(320.0 - pz["tray"].size() * 41.0 + i * 82.0 + 8.0, y + 22, 66, 66)
			var on: bool = i == q_at and not won
			main._box(c, box, Color(C_AQUA, 0.20) if on else Color(1, 1, 1, 0.05), 8)
			if on:
				c.draw_rect(box, C_AQUA, false, 1.5)
			_glyph(c, int(pz["tray"][i]), box.position + Vector2(17, 17), 32.0, C_TEXT if on else C_DIM)
	else:
		var tall := 26.0 if q_order.size() == 4 else 34.0
		for i in q_order.size():
			var oy := y + 6 + i * tall
			var id: int = q_order[i]
			var out: bool = q_out.has(id)
			var on: bool = i == q_sel and not won
			if i == q_sel:
				main._box(c, Rect2(44, oy, 552, tall), Color(C_AQUA, 0.16))
			var ink := Color(C_DIM, 0.55) if out else (C_TEXT if i == q_sel else C_DIM)
			var long := 0.0
			match q_how:
				"read":
					main._txt(c, Vector2(60, oy + 18), pz["opts"][id], tz, ink)
					long = main.font.get_string_size(pz["opts"][id], HORIZONTAL_ALIGNMENT_LEFT, -1, tz).x
				"order":
					var n := q_put.find(id)
					c.draw_circle(Vector2(74, oy + tall / 2.0), 11.0, C_AMB if n >= 0 else Color(1, 1, 1, 0.10), true, -1.0, true)
					if n >= 0:
						main._ctxt(c, oy + tall / 2.0 + 5.0, str(n + 1), 14, C_INK, 54, 40)
					_sentence(c, pz["lines"][id], Vector2(104, oy + 6), 22.0, ink, mark if on else -1)
				_:
					long = _sentence(c, [pz["opts"][id]] if q_how == "gap" else pz["opts"][id], Vector2(66, oy + 3), 20.0, ink, mark if on else -1) - 66.0
			if out:
				c.draw_line(Vector2(58, oy + 13), Vector2(62 + long, oy + 13), Color(C_BAD, 0.6), 1.4, true)
	y += 4 * 26 + 22
	if won:
		var why: String = ("Yes. " if q_tries == 0 else "That's it. ") + pz["why"]
		# two lines of it still end above the button
		var more: float = main.font.get_multiline_string_size(why, HORIZONTAL_ALIGNMENT_LEFT, 520, 13).y - main.font.get_height(13)
		main._wrap(c, Vector2(60, minf(y + 6, 368.0 - more)), 520, why, 13, C_GOOD)
		main._btns(c, 388, [["A", "Next"]])
	else:
		if q_state == "wrong":
			var words: String = ["Not that one. Left and right will show you where each mark has been before.", "Not that either. Start with the first mark. Who, or what, does it always go with?", "That leaves one. You'd have got there. You HAVE got there."][clampi(q_out.size() - 1, 0, 2)]
			match q_how:
				"gap":
					words = "That leaves one. You'd have got there. You HAVE got there." if q_out.size() > 2 else "Not that one. As you go up and down, each mark lights up where it's been before."
				"say":
					words = "Not quite. What you had right is still there. See what goes first, further up."
				"order":
					words = "Not that way round. One of them has a mark in it for 'now'."
			main._ctxt(c, y + 8, words, 13, C_BAD)
		if q_how in ["say", "order"]:
			if main.kb_mode: # Esc is for the pause menu, in here
				main._btns(c, 388, [["A", "This one next"]], "%s: take one back" % _brake())
			else:
				main._btns(c, 388, [["A", "This one next"], ["B", "Take one back"]])
	_d_bits(c)



# ---------------------------------------------------------------- The Great Pot
# The six steps are in games_cook.gd.
var c_hits := 0
var cook = null

func _s_cook() -> void:
	c_hits = 0
	cook = Cook.new()
	cook.begin(self)

func _u_cook(d: float) -> void:
	cook.update(self, d)

func cook_done() -> void:
	result = c_hits
	var grade := "A stew to be proud of" if c_hits >= 5 else ("A respectable stew" if c_hits >= 3 else "Technically a stew")
	summary = "The Great Pot: %s. %d of %d steps done well." % [grade, c_hits, Cook.STEPS.size()]
	done = true

# One canvas point per hundredth of a pot. Pictures were made with their point
# of use (the middle of the food, the tip of the tool) at a known place.
const C_U := 100.0
func _cput(c: CanvasItem, n: String, at: Vector2, w: float, h: float, below: float, turn := 0.0) -> void:
	c.draw_set_transform(at, turn, Vector2.ONE)
	c.draw_texture_rect(main._img("spr/%s.png" % n), Rect2(-w * C_U / 2.0, (below - h / 2.0) * C_U, w * C_U, h * C_U), false)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _steam(c: CanvasItem, at: Vector2, n: int, col: Color) -> void:
	for i in n:
		var u := fposmod((0.37 if main.fx_off else t * 0.28) + i / float(n), 1.0)
		c.draw_circle(at + Vector2(sin(u * 5.0 + i * 2.1) * 12.0 + (i % 5 - 2) * 26.0, -u * 90.0), 7.0 + u * 17.0, Color(col, 0.13 * sin(u * PI)), true, -1.0, true)

func _d_cook(c: CanvasItem) -> void:
	cook.draw(self, c)
	_d_bits(c)
	_d_said(c)


var n_left := 21
var n_take := 1
var n_turn := 0
var n_wait := 0.0
var n_log := ""
var n_piles := [0, 0] # yours, and theirs
var n_fly := [] # stones on their way to a pile: [from, whose, how far along]
# What they let slip. If it's your turn and the count is good for you, they know it.
const TELLS := {
	"tumble": {
		"glad": ["I find that I'm enjoying this.", "Take your time. It won't help, but take it.", "A pleasant evening. Don't you think?", "Do go on. I'm in no hurry whatever."],
		"cross": ["...I ought to have counted that.", "It's warm in here. Is it warm in here?", "You needn't look at it quite so closely.", "Hm. Was that three? I'd meant two."],
		"caught": ["...Oh. Oh, that IS annoying.", "I see. You've been counting. In fours.", "I taught that to somebody once. I regret it."],
	},
	"tumblep": {
		"glad": ["I have played this for sixty years. No reason. Carry on.", "Good. Yes. Lovely move. For me.", "My knees don't hurt at all just now. Funny, that.", "Oh, take whichever you like, dear."],
		"cross": ["...Somebody moved my stones. It was me.", "Let's say that I was distracted by a bird.", "Don't count. It's rude to count.", "Hm! No, no. I meant to do that. Don't look at it."],
		"caught": ["Who's been TEACHING you?", "Fours! It's always fours! Sixty years, and it's still fours!", "I'm old. You might at least have pretended."],
	},
}

func _n_say(what: String) -> void:
	var l: Array = TELLS[kind][what]
	say(_n_who(), l[(n_left + n_piles[1]) % l.size()], true)

func _n_who() -> String:
	return "vesh" if kind == "tumble" else "tik"

# Where stone number i sits on the slab.
func _n_at(i: int) -> Vector2:
	var row := 0
	while i >= 6 - row:
		i -= 6 - row
		row += 1
	return Vector2(320.0 + (i - (5 - row) / 2.0) * 34.0, 92.0 + row * 31.0)

func _n_pile(whose: int, k: int) -> Vector2:
	return Vector2((566.0 if whose == 0 else 74.0) + (k % 3 - 1) * 25.0 + (k / 3 % 2) * 5.0, 268.0 - (k / 3) * 17.0)

func _n_takes(whose: int, k: int) -> void:
	for i in k:
		n_fly.append([_n_at(n_left - 1 - i), whose, -0.15 * i, n_piles[whose]])
		n_piles[whose] += 1
	n_left -= k

func _s_tumble() -> void:
	n_left = 21
	n_take = 1
	n_turn = 0
	n_wait = 0.0
	n_log = "Your move."
	n_piles = [0, 0]
	n_fly = []
	if twist:
		n_turn = 1
		n_wait = 1.8
		n_log = "%s goes first." % _n_name()

# How many are left over once you've taken them down to where you want them.
func _n_over() -> int:
	return (n_left + 3 if twist else n_left) % 4

func _s_tumblep() -> void:
	_s_tumble()

func _u_tumblep(d: float) -> void:
	_u_tumble(d)

func _d_tumblep(c: CanvasItem) -> void:
	_d_tumble(c)

func _n_name() -> String:
	return "Vesh" if kind == "tumble" else "Tik"

func _n_end(won: bool) -> void:
	result = 1 if won else 0
	summary = "Tumble: you took the last stone." if won != twist else "Tumble: %s took the last stone." % _n_name()
	if twist:
		summary += " So you've won." if won else " So you've lost. It takes some getting used to."
	n_turn = 2
	n_wait = 1.4

func _u_tumble(d: float) -> void:
	for f in n_fly:
		var was: float = f[2]
		f[2] = 1.0 if main.fx_off else minf(1.0, f[2] + d * 2.6)
		if was < 1.0 and f[2] >= 1.0:
			main._sfx("clatter", -20)
	if n_turn == 2:
		n_wait -= d
		if n_wait <= 0.0:
			done = true
		return
	if n_turn == 1:
		n_wait -= d
		if n_wait <= 0.0:
			var k := _n_over()
			# they know the trick, but they do like to talk, and it's early yet
			if randf() < (0.4 if _relaxed() else 0.3) and (_relaxed() or n_left > 7):
				k = 0
			if k == 0:
				k = 1 + randi() % mini(3, n_left)
			_n_takes(1, k)
			n_log = "%s takes %d." % [_n_name(), k]
			main._sfx("move", -8)
			if n_left <= 0:
				_n_end(twist)
			else:
				n_turn = 0
				n_take = mini(n_take, n_left)
				_n_say("glad" if _n_over() == 0 else "cross")
		return
	var top: int = mini(3, n_left)
	if main._rep("right") or main._rep("up"):
		n_take = n_take % top + 1
		main._sfx("move", -12)
	if main._rep("left") or main._rep("down"):
		n_take = (n_take + top - 2) % top + 1
		main._sfx("move", -12)
	if main._just("ok"):
		_n_takes(0, n_take)
		n_log = "You take %d." % n_take
		main._sfx("ok", -8)
		if n_left <= 0:
			_n_end(not twist)
		else:
			n_turn = 1
			n_wait = 1.5
			if _n_over() == 0 and n_left <= 12:
				_n_say("caught")

func _d_tumble(c: CanvasItem) -> void:
	main._scene(c, "the_board", 0.7)
	_hud(c, "Stones left: %d" % n_left, "Last stone loses" if twist else "Last stone wins")
	# a sandstone slab with a hollow for each stone, on a wooden tray
	c.draw_rect(Rect2(146, 62, 356, 238), Color(0, 0, 0, 0.35))
	c.draw_texture_rect_region(main._img("ground/deck_planks.jpg"), Rect2(140, 52, 360, 240), Rect2(0, 0, 540, 360), Color(0.62, 0.44, 0.38))
	c.draw_rect(Rect2(140, 52, 360, 240), Color("e8b26a"), false, 1.5)
	c.draw_texture_rect_region(main._img("ground/salt_flat.jpg"), Rect2(152, 63, 336, 218), Rect2(0, 0, 380, 246), Color(0.80, 0.68, 0.54))
	c.draw_rect(Rect2(152, 63, 336, 3), Color(0.15, 0.06, 0.05, 0.45))
	c.draw_rect(Rect2(152, 63, 3, 218), Color(0.15, 0.06, 0.05, 0.35))
	var i := 0
	for row in 6:
		var cnt: int = 6 - row
		for k in cnt:
			var p := Vector2(320.0 + (k - (cnt - 1) / 2.0) * 34.0, 92.0 + row * 31.0)
			var here: bool = i < n_left
			var sel: bool = n_turn == 0 and here and i >= n_left - n_take
			if here:
				# a river-smoothed stone: shadow, body, and the light on its shoulder
				var body := Color("d8b877") if sel else Color("b5452f")
				if sel:
					p.y -= 2.0
				c.draw_circle(p + Vector2(1.5, 4.0 if sel else 2.5), 12.5, Color(0, 0, 0, 0.35), true, -1.0, true)
				c.draw_circle(p, 12.0, body.darkened(0.35), true, -1.0, true)
				c.draw_circle(p + Vector2(-0.8, -1.0), 10.6, body, true, -1.0, true)
				c.draw_circle(p + Vector2(-2.4, -3.0), 6.8, body.lightened(0.14), true, -1.0, true)
				c.draw_circle(p + Vector2(-4.0, -5.0), 2.4, Color(1, 0.95, 0.85, 0.55), true, -1.0, true)
			else:
				c.draw_circle(p, 12.0, Color(0, 0, 0, 0.22), true, -1.0, true)
				c.draw_arc(p, 12.0, 0.3, 2.8, 16, Color(1, 1, 1, 0.10), 1.0, true)
			i += 1
	for side in 2:
		var px := 566.0 if side == 0 else 74.0
		main._ctxt(c, 306, "You" if side == 0 else _n_name(), 13, C_DIM, px - 60.0, 120.0)
		main._box(c, Rect2(px - 46, 206, 92, 82), Color(0.05, 0.06, 0.13, 0.5), 8)
	c.draw_texture_rect(main._face(str(Story.WHO[_n_who()][1])), Rect2(40, 126, 68, 68), false)
	c.draw_rect(Rect2(40, 126, 68, 68), Color("e8b26a"), false, 1.5)
	for f in n_fly:
		var k: float = smoothstep(0.0, 1.0, clampf(f[2], 0.0, 1.0))
		var p: Vector2 = f[0].lerp(_n_pile(f[1], f[3]), k) - Vector2(0, sin(k * PI) * 40.0)
		c.draw_circle(p, 11.0, Color("b5452f").darkened(0.35), true, -1.0, true)
		c.draw_circle(p + Vector2(-0.8, -1.0), 9.6, Color("b5452f"), true, -1.0, true)
		c.draw_circle(p + Vector2(-2.4, -3.0), 6.0, Color("b5452f").lightened(0.14), true, -1.0, true)
	_d_said(c, true)
	main._ctxt(c, 320, n_log, 16, C_TEXT)
	if n_turn == 0:
		main._ctxt(c, 346, "Take:   <  %d  >" % n_take, 16, C_AQUA)
		main._btns(c, 366, [["A", "Take"]])
	elif n_turn == 1:
		main._ctxt(c, 346, "%s is thinking." % _n_name(), 14, C_DIM)


# ---------------------------------------------------------------- The Weekend Band
# One triangle against a recorded band. Each tune: beats a minute, beats a bar,
# the beats the triangle falls on, and the beat it ends on.
const BAND := {
	"waltz": [126.0, 3, [3, 6, 9, 12, 14, 15, 18, 21, 22, 23, 24, 27, 29, 30, 32, 33, 35, 36, 37, 38, 39, 42, 43, 44, 45, 48], 51],
	"march": [108.0, 4, [4, 6, 8, 10, 12, 14, 16, 17, 18, 20, 22, 24, 26, 28, 29, 30, 31, 32, 37, 39, 41, 43, 45, 47, 48, 49, 50, 51, 52, 53, 54], 56],
	"slowair": [63.0, 3, [3, 6, 8, 9, 12, 15, 18, 20, 21, 24, 27, 30, 32, 33, 36, 38], 39],
}
const BAND_LANE := Vector2(150, 334)
var b_hit := [] # for each note: 0 to come, 1 near enough, 2 right on it, -1 missed
var b_stray := 0
var b_word := ""
var b_word_t := 0.0
var b_ring := 0.0
var b_run := 0 # how many in a row: each one lights a lamp on the string
const LAMPS := 12

func musical() -> bool:
	return kind in ["waltz", "march", "slowair", "hum", "radio"] and phase == "play"

func _s_waltz() -> void:
	clock = 0.0
	b_hit = []
	for _i in BAND[kind][2]:
		b_hit.append(0)
	b_stray = 0
	b_word = ""
	b_word_t = 0.0
	b_ring = 0.0
	b_run = 0
	main.tune.pitch_scale = _b_rate()

# At the double, everything's a quarter as quick again, the recording included.
func _b_rate() -> float:
	return 1.25 if twist and kind == "march" else 1.0
func _s_march() -> void:
	_s_waltz()
func _s_slowair() -> void:
	_s_waltz()
func _u_march(d: float) -> void:
	_u_waltz(d)
func _u_slowair(d: float) -> void:
	_u_waltz(d)
func _d_march(c: CanvasItem) -> void:
	_d_waltz(c)
func _d_slowair(c: CanvasItem) -> void:
	_d_waltz(c)

func _u_waltz(d: float) -> void:
	# The recording is the truth when there is one; without sound, the clock is.
	d *= _b_rate()
	clock = main.tune_sync("band_" + kind, clock + d, d)
	b_word_t = maxf(0.0, b_word_t - d)
	b_ring = maxf(0.0, b_ring - d * 2.5)
	var spb: float = 60.0 / float(BAND[kind][0])
	var at: Array = BAND[kind][2]
	var win := (0.21 if _relaxed() else 0.15) * _b_rate()
	if main._just("ok"):
		main._sfx("tri", -12)
		var best := -1
		var gap := 9.0
		for i in at.size():
			var g := absf(float(at[i]) * spb - clock)
			if b_hit[i] == 0 and g < gap:
				gap = g
				best = i
		if best >= 0 and gap <= win:
			b_hit[best] = 2 if gap <= win * 0.45 else 1
			b_run += 1
			if b_run % LAMPS == 0:
				for i in 6:
					burst(Vector2(214 + i * 35, 376), [C_AMB, C_AQUA, C_BAD][i % 3], 7)
			b_ring = 1.0
			_b_say("Right on it" if b_hit[best] == 2 else ("A shade early" if float(at[best]) * spb > clock else "A shade late"))
			main._rumble(0.0, 0.25, 0.05)
		else:
			b_stray += 1
	for i in at.size():
		if b_hit[i] == 0 and clock > float(at[i]) * spb + win:
			b_hit[i] = -1
			b_run = 0
			struggle = maxi(struggle, int(b_hit.count(-1) / 4))
			_b_say(["Lunch covers for you", "Doris hums that one", "Derek stirs, and settles", "Gerald nods encouragingly"][i % 4])
	if clock >= float(BAND[kind][3]) * spb + 1.2:
		var n := at.size()
		var got := n - b_hit.count(-1) - b_hit.count(0)
		result = clampi(int(round(100.0 * got / n)) - maxi(0, b_stray - 2) * 3, 1, 100)
		summary = "%s: %d of %d, and %d of those right on the beat." % [_intro_name(), got, n, b_hit.count(2)]
		done = true

# It's come down across the last yard of the way in, and it won't go up again.
func _d_curtain(c: CanvasItem) -> void:
	for i in 17:
		var x := i * 16.0
		c.draw_rect(Rect2(x, 301, 16, 67), Color("7c2436").lerp(Color("a63a48"), 0.5 + 0.5 * sin(i * 1.9)))
		c.draw_line(Vector2(x, 301), Vector2(x, 368), Color(0.15, 0.02, 0.06, 0.6), 2.0, true)
	c.draw_rect(Rect2(0, 361, 272, 5), Color("e8c06a"))
	c.draw_arc(BAND_LANE, 19.0, 0, TAU, 40, C_AQUA, 2.0, true)
	if b_ring > 0.0:
		c.draw_circle(BAND_LANE, 19.0, Color(C_AMB, 0.5 * b_ring), true, -1.0, true)

func _b_say(s: String) -> void:
	b_word = s
	b_word_t = 1.1

func _b_tri(c: CanvasItem, p: Vector2, r: float, col: Color, w: float) -> void:
	var a := p + Vector2(0, -r)
	var b := p + Vector2(r * 0.92, r * 0.62)
	var e := p + Vector2(-r * 0.92, r * 0.62)
	# open at one corner, as a triangle is
	c.draw_polyline(PackedVector2Array([b.lerp(e, 0.18), b, a, e, e.lerp(b, 0.62)]), col, w, true)

func _d_waltz(c: CanvasItem) -> void:
	main._scene(c, "weekend_dusk" if kind == "slowair" else "weekend_band", 0.12)
	var spb: float = 60.0 / float(BAND[kind][0])
	var beat := clock / spb
	var bar: int = BAND[kind][1]
	var pulse := 0.0 if main.fx_off else pow(1.0 - fposmod(beat, 1.0), 3.0)
	# lamps along the footlights: one comes on for every note you get in a row
	var full := b_run >= LAMPS
	for i in LAMPS:
		var fp := Vector2(214.0 + i * 16.0, 384)
		var tint: Color = [Color("ffc46b"), Color("7fd8e8"), Color("f59ac0")][i % 3]
		var on := full or i < b_run
		if on:
			c.draw_circle(fp, 9.0 + (2.5 * pulse if full else 0.0), Color(tint, 0.28), true, -1.0, true)
		c.draw_circle(fp, 5.0, tint if on else Color(tint.darkened(0.65), 0.9), true, -1.0, true)
		if on:
			c.draw_circle(fp, 2.4, Color("fffaf0"), true, -1.0, true)
	_d_bits(c)
	# lamps along the front of the bandstand, one lit for each beat of the bar
	for i in bar:
		var lp := Vector2(320.0 + (i - (bar - 1) / 2.0) * 26.0, 282)
		var lit := int(floor(beat)) % bar == i and phase == "play"
		c.draw_circle(lp, 7.0, Color(0.05, 0.04, 0.10, 0.6), true, -1.0, true)
		c.draw_circle(lp, 5.0, Color("ffd27a") if lit else Color(1, 0.85, 0.6, 0.22), true, -1.0, true)
		if lit:
			c.draw_circle(lp, 9.0 + 3.0 * pulse, Color(1.0, 0.8, 0.45, 0.22), true, -1.0, true)
	c.draw_rect(Rect2(0, 300, 640, 68), Color(0.06, 0.05, 0.13, 0.82))
	c.draw_line(Vector2(0, 300), Vector2(640, 300), Color("d8b877"), 1.5, true)
	c.draw_line(Vector2(0, 368), Vector2(640, 368), Color("d8b877"), 1.5, true)
	c.draw_line(Vector2(0, BAND_LANE.y), Vector2(640, BAND_LANE.y), Color(1, 1, 1, 0.12), 1.0, true)
	var speed := 86.0 / spb if kind != "slowair" else 74.0 / spb
	for k in range(int(floor(beat)) - 4, int(floor(beat)) + 9):
		var x: float = BAND_LANE.x + (k * spb - clock) * speed
		if k >= 0 and k <= int(BAND[kind][3]):
			c.draw_line(Vector2(x, 304 if k % bar == 0 else 324), Vector2(x, 364 if k % bar == 0 else 344), Color(1, 1, 1, 0.22 if k % bar == 0 else 0.10), 1.0, true)
	c.draw_circle(BAND_LANE, 19.0, Color(C_AQUA, 0.10 + 0.10 * pulse + 0.35 * b_ring), true, -1.0, true)
	c.draw_arc(BAND_LANE, 19.0 + 2.0 * pulse, 0, TAU, 40, C_AQUA, 2.0, true)
	if b_ring > 0.0 and not main.fx_off:
		c.draw_arc(BAND_LANE, 19.0 + 26.0 * (1.0 - b_ring), 0, TAU, 40, Color(C_AMB, b_ring), 2.0, true)
	var at: Array = BAND[kind][2]
	for i in at.size():
		var nx: float = BAND_LANE.x + (float(at[i]) * spb - clock) * speed
		if nx < -20 or nx > 660 or b_hit.size() <= i:
			continue
		if b_hit[i] > 0:
			continue
		var col := C_AMB if b_hit[i] == 0 else Color(C_DIM, 0.45)
		_b_tri(c, Vector2(nx, BAND_LANE.y + 1.0), 12.0, Color(0.05, 0.04, 0.1, 0.8), 6.0)
		_b_tri(c, Vector2(nx, BAND_LANE.y + 1.0), 12.0, col, 3.0)
	if twist and kind == "waltz":
		_d_curtain(c)
	if b_word_t > 0.0:
		main._ctxt(c, 391, b_word, 13, Color(C_TEXT, minf(1.0, b_word_t * 2.0)), 400, 230)
	var got := b_hit.count(1) + b_hit.count(2)
	_hud(c, _intro_name(), "%d of %d" % [got, at.size()])
	main._btn(c, Vector2(BAND_LANE.x - 24, 386), "A", "Ting")


# ---------------------------------------------------------------- The humming game
# Four crystals, one to each side. Colour, shape and note all say which is which.
const H_NOTE := { "left": 0, "up": 5, "right": 9, "down": 2 } # half-steps above the lowest
const H_AT := { "left": Vector2(196, 196), "up": Vector2(320, 118), "right": Vector2(444, 196), "down": Vector2(320, 268) }
const H_COL := { "left": Color("7fd8e8"), "up": Color("b9a2ff"), "right": Color("ffc46b"), "down": Color("f59ac0") }
const H_FIELD := ["left", "up", "right", "left", "up", "right"]
var h_tune := []
var h_round := 0
var h_first := 0
var h_slips := 0
var h_i := 0
var h_t := 0.0
var h_state := "" # listen, try, good, slip
var h_lit := ""
var h_glow := 0.0

func _s_hum() -> void:
	h_round = 0
	h_first = 0
	h_slips = 0
	_h_new()

func _h_new() -> void:
	if h_round == 2:
		h_tune = H_FIELD.duplicate()
	else:
		var keys := H_NOTE.keys()
		h_tune = []
		for i in ((3 if _relaxed() else 4) if h_round == 0 else (4 if _relaxed() else 5)):
			var k: String = keys[randi() % 4]
			while i > 0 and k == h_tune[i - 1]:
				k = keys[randi() % 4]
			h_tune.append(k)
	h_slips = 0
	_h_listen()

func _h_listen() -> void:
	h_state = "listen"
	h_i = 0
	h_t = 0.9
	h_lit = ""

# The one that ought to come next.
func _h_next() -> String:
	return h_tune[h_tune.size() - 1 - h_i if twist else h_i]

func _h_ring(k: String) -> void:
	h_lit = k
	h_glow = 1.0
	main._pitched("crystal", int(H_NOTE[k]), -9.0)

func _u_hum(d: float) -> void:
	h_glow = maxf(0.0, h_glow - d * 1.7)
	h_t -= d
	match h_state:
		"listen":
			if h_t <= 0.0:
				if h_i < h_tune.size():
					_h_ring(h_tune[h_i])
					h_i += 1
					h_t = 0.78 if _relaxed() else 0.62
					# the tune from the Field has a breath in the middle
					if h_round == 2 and h_i == 3:
						h_t += 0.45
				else:
					h_state = "try"
					h_i = 0
		"try":
			for k in H_NOTE:
				if main._just(k):
					_h_ring(k)
					if k == _h_next():
						h_i += 1
						if h_i >= h_tune.size():
							h_state = "good"
							h_t = 1.3
							if h_slips == 0:
								h_first += 1
							main._sfx("mission", -12)
					else:
						h_slips += 1
						struggle += 1
						h_state = "slip"
						h_t = 1.1
					break
		"good":
			if h_t <= 0.0:
				h_round += 1
				if h_round >= 3:
					result = h_first
					summary = _intro_name() + ": three tunes, and %s." % ["every one of them took a second go", "one of them right first time", "two of them right first time", "all of them right first time"][h_first]
					h_round = 2
					done = true
				else:
					_h_new()
		"slip":
			if h_t <= 0.0:
				_h_listen()

func _h_shape(k: String, p: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	match k:
		"left": # six-sided
			for i in 6:
				pts.append(p + Vector2.from_angle(TAU * i / 6.0 + PI / 6.0) * r * Vector2(0.88, 1.12))
		"up": # a tall splinter
			pts = PackedVector2Array([p + Vector2(0, -r * 1.5), p + Vector2(r * 0.62, -r * 0.35), p + Vector2(r * 0.42, r * 0.95), p + Vector2(-r * 0.42, r * 0.95), p + Vector2(-r * 0.62, -r * 0.35)])
		"right": # three-sided
			pts = PackedVector2Array([p + Vector2(0, -r * 1.2), p + Vector2(r * 1.1, r * 0.85), p + Vector2(-r * 1.1, r * 0.85)])
		_: # a square block, standing in steps
			pts = PackedVector2Array([p + Vector2(-r * 0.95, -r * 0.3), p + Vector2(-r * 0.3, -r * 0.3), p + Vector2(-r * 0.3, -r * 0.95), p + Vector2(r * 0.95, -r * 0.95), p + Vector2(r * 0.95, r * 0.9), p + Vector2(-r * 0.95, r * 0.9)])
	return pts

func _d_hum(c: CanvasItem) -> void:
	c.draw_texture_rect(main._img("room/clinker_hollow.jpg"), Rect2(0, -14, 640, 427), false)
	c.draw_rect(Rect2(0, 0, 640, 400), Color(0.05, 0.05, 0.14, 0.55))
	for k in H_NOTE:
		var p: Vector2 = H_AT[k]
		var col: Color = H_COL[k]
		var on: float = h_glow if h_lit == k else 0.0
		var bob := 0.0 if main.fx_off else sin(t * 1.3 + p.x) * 2.0
		p.y += bob
		if on > 0.0:
			for g in 4:
				c.draw_circle(p, 44.0 + g * 11.0 * (1.4 - on), Color(col, 0.10 * on), true, -1.0, true)
		c.draw_set_transform(p + Vector2(0, 38 - bob), 0.0, Vector2(1, 0.3))
		c.draw_circle(Vector2.ZERO, 30.0, Color(0, 0, 0.05, 0.35), true, -1.0, true)
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var pts := _h_shape(k, p, 30.0)
		c.draw_colored_polygon(pts, col.darkened(0.45).lerp(col.lightened(0.35), on))
		# facets: light from the upper left on every one
		for i in pts.size():
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[(i + 1) % pts.size()]
			var mid := (a + b) * 0.5 - p
			var lum := clampf(0.5 - (mid.x + mid.y) / 70.0, 0.0, 1.0)
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-4, -6), a, b]), Color(col.lightened(0.5 * lum), 0.18 + 0.5 * lum * (0.6 + 0.4 * on)))
		var edge := pts.duplicate()
		edge.append(pts[0])
		c.draw_polyline(edge, Color(col.lightened(0.6), 0.55 + 0.45 * on), 1.6, true)
	var mid_s := Vector2(320, 196)
	var dirs := { "left": Vector2(-1, 0), "right": Vector2(1, 0), "up": Vector2(0, -1), "down": Vector2(0, 1) }
	for k in dirs:
		var dv: Vector2 = dirs[k]
		var tip := mid_s + dv * 26.0
		var sd := Vector2(-dv.y, dv.x) * 7.0
		c.draw_colored_polygon(PackedVector2Array([tip, tip - dv * 12.0 + sd, tip - dv * 12.0 - sd]), Color(H_COL[k], 0.95 if h_state == "try" else 0.3))
	# how much of the tune there is, and how far along
	for i in h_tune.size():
		var dp := Vector2(320.0 + (i - (h_tune.size() - 1) / 2.0) * 20.0, 338)
		c.draw_circle(dp, 6.0, Color(0, 0, 0.05, 0.5), true, -1.0, true)
		var from_end: bool = twist and h_state == "try"
		var lit: bool = (h_tune.size() - 1 - i if from_end else i) < h_i or h_state == "good"
		c.draw_circle(dp, 4.0, (C_GOOD if h_state in ["try", "good"] else C_LAV) if lit else Color(1, 1, 1, 0.25), true, -1.0, true)
	var say: String = str({ "listen": "Listen.", "try": "Now you. Backwards!" if twist else "Now you.", "good": "YES! That's it!", "slip": "Ooh, nearly. I'll do it again." }.get(h_state, ""))
	if h_round == 2 and h_state == "listen" and h_slips == 0:
		say = "This one's from the Field."
	c.draw_rect(Rect2(170, 352, 300, 24), Color(0.05, 0.05, 0.13, 0.7))
	main._ctxt(c, 369, say, 14, C_BAD if h_state == "slip" else (C_GOOD if h_state == "good" else C_TEXT))
	_hud(c, _intro_name(), "Tune %d of 3" % (h_round + 1))
	if h_state == "try":
		main._ctxt(c, 392, _steer_word() + ": touch a crystal", 12, C_DIM)


# ---------------------------------------------------------------- The carrying game
# A full jar, forty ships, and a floor that will not keep still.
const J_SHIPS := 40.0
const J_LIP := 0.30
var j_at := 0.0
var j_tilt := 0.0
var j_spin := 0.0
var j_water := 100.0
var j_lean := 0.0
var j_walk := 0.0
var j_over := 0.0
var j_drops := []

func _s_carry() -> void:
	j_at = 0.0
	j_tilt = 0.0
	j_spin = 0.0
	j_water = 100.0
	j_lean = 0.0
	j_walk = 0.0
	j_over = 0.0
	j_drops = []
	fish_t = 4.0

# Whoever put it in there meant well.
const FISH_LOOK := 0.9
const FISH_JUMP := 0.7
var fish_t := 0.0
var fish_way := 1.0

func _fish(d: float) -> void:
	var was := fish_t
	fish_t -= d
	if was > FISH_LOOK and fish_t <= FISH_LOOK:
		fish_way = -1.0 if randf() < 0.5 else 1.0
	if was > 0.0 and fish_t <= 0.0:
		j_spin += fish_way * (0.55 if _relaxed() else 0.85)
		main._sfx("step_wet", -8)
		say("quill", ["It's enjoying itself.", "It says hello, I think.", "It's only stretching its fins, Ambassador.", "One of you is very calm."].pick_random())
	if fish_t <= -FISH_JUMP:
		fish_t = randf_range(2.4, 4.6)

func _j_sway(x: float) -> float:
	return sin(x * 1.7) * 0.55 + sin(x * 2.9 + 1.3) * 0.35 + sin(x * 0.63 + 0.4) * 0.5

func _u_carry(d: float) -> void:
	var stand: bool = Input.is_action_pressed("ok")
	j_lean = Input.get_axis("left", "right")
	var easy := 0.65 if _relaxed() else 1.0
	j_walk = move_toward(j_walk, 0.0 if stand else 1.0, d * 3.0)
	j_at += j_walk * 0.95 * d
	# the further back along the line, the more it swings
	var far := j_at / J_SHIPS
	j_spin += (_j_sway(j_at * 1.15) * (0.9 + 1.0 * far) * j_walk * easy + j_tilt * 1.2 + j_lean * 2.6) * d
	j_spin *= exp(-d * (5.0 if stand else 1.5))
	if stand:
		j_tilt = lerpf(j_tilt, 0.0, 1.0 - exp(-d * 3.0))
	if twist:
		_fish(d)
	j_tilt = clampf(j_tilt + j_spin * d, -0.8, 0.8)
	if absf(j_tilt) >= 0.8:
		j_spin = 0.0
	# a fuller jar spills sooner
	var lip := J_LIP + (100.0 - j_water) / 100.0 * 0.34
	if absf(j_tilt) > lip:
		if j_over <= 0.0:
			struggle += 1 if randi() % 3 == 0 else 0
			main._sfx("spill", -10)
		j_over = 0.5
		j_water = maxf(9.0, j_water - (absf(j_tilt) - lip) * 46.0 * easy * d)
		if j_drops.size() < 26:
			j_drops.append([Vector2(signf(j_tilt) * 34.0, -34.0), Vector2(signf(j_tilt) * randf_range(20, 60), randf_range(-40, 0)), 0.8])
	j_over = maxf(0.0, j_over - d)
	for q in j_drops:
		q[1].y += 260.0 * d
		q[0] += q[1] * d
		q[2] -= d
	j_drops = j_drops.filter(func(q): return q[2] > 0.0)
	if j_at >= J_SHIPS:
		result = clampi(int(round(j_water)), 1, 100)
		summary = "The carrying game: forty ships, and %d%% of the water. %s" % [result, "Showing off." if result >= 85 else ("Perfectly respectable." if result >= 50 else "The floor is grateful.")]
		done = true

func _j_fig(c: CanvasItem, sheet: String, p: Vector2, face: int, step: bool, h: float, tint := Color.WHITE) -> void:
	var tex: Texture2D = main._char(sheet)
	var cell: float = main._walk_sheet_cell(tex)
	var row := (int(j_at * 6.0) % 2) if step else 0
	c.draw_set_transform(p, 0.0, Vector2(1, 0.32))
	c.draw_circle(Vector2.ZERO, h * 0.24, Color(0.05, 0.04, 0.1, 0.35), true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var hh := h * cell / 96.0
	main._fig(c, tex, Rect2(p.x - h / 2.0, p.y - hh + h * 0.05, h, hh), Rect2(face * 96, row * cell, 96, cell), tint)

func _d_carry(c: CanvasItem) -> void:
	const FLOOR := 232.0
	const STEP := 210.0
	c.draw_rect(Rect2(0, 0, 640, 400), Color("120d1c"))
	var x0 := j_at * STEP
	var first := int(floor((x0 - 320.0) / STEP)) - 1
	var woods := [Color("6b4a3a"), Color("5a5140"), Color("4d4a5e"), Color("6a5134"), Color("4a5650"), Color("654050")]
	for i in range(first, first + 6):
		var x := i * STEP - x0 + 200.0
		var wood: Color = woods[posmod(i * 5 + 2, woods.size())]
		var sway := 0.0 if main.fx_off else _j_sway(j_at * 1.15 + i) * 3.0
		# one ship's length of passage: wall, dado, lamp-shelf, doorway
		c.draw_texture_rect_region(main._img("ground/deck_planks.jpg"), Rect2(x, 44 + sway, STEP, FLOOR - 74), Rect2(0, 0, 420, 300), wood.lightened(0.35))
		c.draw_rect(Rect2(x, 44 + sway, STEP, 26), Color(0, 0, 0, 0.34))
		c.draw_rect(Rect2(x, FLOOR - 62 + sway, STEP, 4), wood.lightened(0.25))
		c.draw_texture_rect_region(main._img("ground/ship_deck.jpg"), Rect2(x, FLOOR - 32, STEP, 60), Rect2(0, 0, 420, 120), wood.lightened(0.15))
		c.draw_rect(Rect2(x, FLOOR - 32, STEP, 8), Color(0, 0, 0, 0.30))
		var dx := x + 118.0
		c.draw_rect(Rect2(dx - 31, 76 + sway, 62, FLOOR - 108), wood.darkened(0.5))
		c.draw_rect(Rect2(dx - 26, 81 + sway, 52, FLOOR - 113), Color("2a1d22"))
		for g in 5:
			c.draw_circle(Vector2(dx, 128 + sway), 40.0 - g * 7.0, Color(1.0, 0.72, 0.4, 0.05), true, -1.0, true)
		if i >= 0 and i < int(J_SHIPS):
			var who: String = ["went_knocked", "went_swept", "went_mended", "went_notyet"][posmod(i * 7 + 1, 4)]
			_j_fig(c, who, Vector2(dx, FLOOR - 34 + sway), 0 if i % 3 != 1 else 3, false, 84.0 if who != "went_notyet" else 70.0, Color(0.78, 0.72, 0.8))
		# where one ship is roped to the next
		c.draw_rect(Rect2(x - 9, 44, 18, FLOOR - 16), Color("1a1422"))
		c.draw_rect(Rect2(x - 5, 44, 10, FLOOR - 16), wood.darkened(0.35))
		c.draw_line(Vector2(x, 44), Vector2(x, FLOOR + 28), Color(1, 0.9, 0.7, 0.16), 1.0, true)
	c.draw_rect(Rect2(0, 24, 640, 20), Color("0d0915"))
	c.draw_rect(Rect2(0, FLOOR + 28, 640, 400), Color("0d0915"))
	var moving := j_walk > 0.2
	_j_fig(c, "went_notyet", Vector2(402, FLOOR + 14), 2, moving, 88.0)
	c.draw_rect(Rect2(404, FLOOR - 42, 15, 24), Color("aeb9c9"))
	c.draw_rect(Rect2(406, FLOOR - 42, 4, 24), Color("e8eef6"))
	c.draw_rect(Rect2(406, FLOOR - 46, 11, 5), Color("7c8798"))
	_j_fig(c, main._outfit_sheet(), Vector2(292, FLOOR + 16), 2, moving, 104.0)
	c.draw_circle(Vector2(312, FLOOR - 33), 9.0, Color("8a5238"), true, -1.0, true)
	c.draw_circle(Vector2(310, FLOOR - 35), 5.5, Color("bb7a54"), true, -1.0, true)
	# the jar, close to
	var o := Vector2(320, 322)
	main._panel(c, Rect2(214, 266, 212, 108))
	c.draw_set_transform(o, j_tilt * 0.75, Vector2.ONE)
	var body := PackedVector2Array([Vector2(-26, -36), Vector2(-24, -28), Vector2(-40, -8), Vector2(-38, 14), Vector2(-24, 28), Vector2(24, 28), Vector2(38, 14), Vector2(40, -8), Vector2(24, -28), Vector2(26, -36)])
	c.draw_colored_polygon(body, Color("8a5238"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(-22, -28), Vector2(-34, -8), Vector2(-32, 12), Vector2(-20, 24), Vector2(-8, 24), Vector2(-14, -8), Vector2(-10, -28)]), Color("b57350"))
	c.draw_line(Vector2(-39, -4), Vector2(39, -4), Color("5c3323"), 2.0, true)
	c.draw_line(Vector2(-38, 2), Vector2(38, 2), Color("d59a6d"), 1.0, true)
	c.draw_circle(Vector2(14, -30), 2.5, Color("5c3323"), true, -1.0, true) # the maker's thumb
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the water keeps its own level, whatever the jar is doing
	var a1 := o + Vector2(-25, -35).rotated(j_tilt * 0.75)
	var a2 := o + Vector2(25, -35).rotated(j_tilt * 0.75)
	c.draw_line(a1, a2, Color("3a2019"), 6.0, true)
	var hot := absf(j_tilt) > J_LIP * 0.8
	c.draw_line(a1.lerp(a2, 0.08), a1.lerp(a2, 0.92), C_AQUA if not hot else C_BAD, 3.0, true)
	if twist:
		if fish_t > 0.0 and fish_t < FISH_LOOK:
			c.draw_circle(a1.lerp(a2, 0.5 + fish_way * 0.3) + Vector2(0, 1), 5.5, Color("1d3b57"), true, -1.0, true)
		elif fish_t <= 0.0:
			var u := -fish_t / FISH_JUMP
			var tex: Texture2D = main._img("spr/fun_gold.png")
			var h := 34.0 * tex.get_height() / tex.get_width()
			c.draw_set_transform(o + Vector2(fish_way * lerpf(20.0, -14.0, u), -38.0 - sin(u * PI) * 30.0), 0.0 if main.fx_off else lerpf(-0.9, 0.9, u) * -fish_way, Vector2(-fish_way, 1))
			c.draw_texture_rect(tex, Rect2(-17, -h / 2.0, 34, h), false)
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for q in j_drops:
		c.draw_circle(o + q[0], 2.2, Color(0.7, 0.9, 1.0, minf(1.0, q[2] * 2.0)), true, -1.0, true)
	# a level: keep the bubble between the lines
	var lv := Rect2(232, 358, 176, 10)
	c.draw_rect(lv, Color(1, 1, 1, 0.10))
	var lip := (J_LIP + (100.0 - j_water) / 100.0 * 0.34) / 0.8 * 88.0
	c.draw_rect(Rect2(320 - lip, 358, lip * 2.0, 10), Color(C_GOOD, 0.35))
	c.draw_circle(Vector2(320 + j_tilt / 0.8 * 84.0, 363), 6.0, C_BAD if j_over > 0.0 else C_TEXT, true, -1.0, true)
	c.draw_line(Vector2(320, 356), Vector2(320, 370), C_DIM, 1.0, true)
	if j_over > 0.0 and main._c("cb") == 1:
		main._txt(c, Vector2(434, 362), "spilling", 12, C_TEXT)
	_hud(c, "Ship %d of 40" % mini(40, int(j_at) + 1), "Water %d%%" % int(round(j_water)))
	c.draw_rect(Rect2(250, 8, 80, 8), Color(1, 1, 1, 0.15))
	c.draw_rect(Rect2(250, 8, j_water / 100.0 * 80, 8), C_AQUA)
	var bx := 214.0
	bx += main._btn(c, Vector2(bx, 386), "A", "Stand still")
	main._txt(c, Vector2(bx, 391), _steer_word() + ": lean", 13, C_DIM)
	_d_said(c, true)


# ---------------------------------------------------------------- Darts
# A proper board: the numbers in their proper order, and the rings to scale but
# for the two thin ones, which are a little fatter than the rules allow.
const Q_NUM := [20, 1, 18, 4, 13, 6, 10, 15, 2, 17, 3, 19, 7, 16, 8, 11, 14, 9, 12, 5]
const Q_AT := Vector2(196, 208)
const Q_R := 142.0
const Q_BULL := 0.045
const Q_OUTER := 0.10
const Q_TRE := [0.56, 0.64]
const Q_DBL := [0.92, 1.0]
var q_aim := Vector2.ZERO
var q_v := Vector2.ZERO
var q_jolt := Vector2.ZERO
var q_ha := 0.0
var q_darts := [] # in the board now: [where, whose]
var q_mine := []
var q_hers := []
var q_turn := 0 # darts thrown so far, by both; three each, turn about
var q_fly := -1.0
var q_to := Vector2.ZERO
var q_wait := 0.0
var q_say := ""
var q_say_t := 0.0

func _s_darts() -> void:
	q_aim = Vector2(0, 30)
	q_v = Vector2.ZERO
	q_jolt = Vector2.ZERO
	q_ha = 0.0
	q_darts = []
	q_mine = []
	q_hers = []
	q_turn = 0
	q_fly = -1.0
	q_wait = 0.4
	q_say = "'Ambassador first! It's only manners!'"
	q_say_t = 2.6

# What a dart is worth, [points, what they'd call it], by where it is from the middle.
func _q_score(p: Vector2) -> Array:
	var r := p.length() / Q_R
	if r > Q_DBL[1]:
		return [0, "the wall"]
	if r < Q_BULL:
		return [50, "the bull"]
	if r < Q_OUTER:
		return [25, "outer bull"]
	var n: int = Q_NUM[int(round(fposmod(p.angle() + PI / 2.0, TAU) / (TAU / 20.0))) % 20]
	if r >= Q_DBL[0]:
		return [n * 2, "double %d" % n]
	if r >= Q_TRE[0] and r <= Q_TRE[1]:
		return [n * 3, "treble %d" % n]
	return [n, str(n)]

func _q_yours() -> bool:
	return int(q_turn / 3) % 2 == 0

func _q_hand() -> Vector2:
	var a := 11.0 if _relaxed() else 19.0
	return q_aim + q_jolt + Vector2(sin(t * 1.9) * a + sin(t * 4.3 + 1.0) * a * 0.35, sin(t * 2.7 + 0.6) * a * 0.9 + cos(t * 5.1) * a * 0.3)

# Where the board has got to, if it's on a rope.
func _q_swing() -> Vector2:
	if not twist:
		return Vector2.ZERO
	var a := sin(t * 1.7) * (0.05 if _relaxed() else 0.08)
	return Vector2(sin(a), cos(a) - 1.0) * 330.0

func _q_sum(l: Array) -> int:
	var n := 0
	for x in l:
		n += int(x)
	return n

func _q_talk(s: String) -> void:
	q_say = s
	q_say_t = 2.6

func _u_darts(d: float) -> void:
	q_say_t = maxf(0.0, q_say_t - d)
	q_ha = maxf(0.0, q_ha - d)
	q_jolt = q_jolt.lerp(Vector2.ZERO, 1.0 - exp(-d * 4.0))
	if q_fly >= 0.0:
		q_fly += d / 0.16
		if q_fly >= 1.0:
			q_fly = -1.0
			_q_land()
		return
	q_wait = maxf(0.0, q_wait - d)
	if q_turn >= 18:
		if q_wait <= 0.0:
			var a := _q_sum(q_mine)
			var b := _q_sum(q_hers)
			result = clampi(int(100.0 * a / maxi(1, b)), 1, 200)
			points = a
			summary = "Darts: you %d, Dolores %d. %s" % [a, b, "She's shaking your hand. She's still shaking it." if a >= b else "She says that it was closer than it looked. It wasn't."]
			done = true
		return
	if _q_yours():
		q_v = q_v.move_toward(Input.get_vector("left", "right", "up", "down") * 135.0, d * 900.0)
		q_aim = (q_aim + q_v * d).limit_length(Q_R * 1.15)
		# She can't help it. It's only when you're settled.
		if q_wait <= 0.0 and q_ha <= 0.0 and randf() < d * 0.11 and not _relaxed():
			q_ha = 1.3
			q_jolt = Vector2.from_angle(randf() * TAU) * 26.0
			main._sfx("voice_h", -12)
		if q_wait <= 0.0 and main._just("ok"):
			_q_throw(_q_hand() + Vector2(randfn(0.0, 2.2), randfn(0.0, 2.2)))
	elif q_wait <= 0.0:
		var want := _q_swing() + (Vector2(0, -Q_R * 0.60) if q_turn % 3 != 2 else Vector2.ZERO)
		var wild := Q_R * (0.33 if _relaxed() else 0.26)
		_q_throw(want + Vector2(randfn(0.0, wild), randfn(0.0, wild)))

func _q_throw(p: Vector2) -> void:
	q_to = p
	q_fly = 0.0
	main._sfx("move", -14)

func _q_land() -> void:
	var yours := _q_yours()
	q_to -= _q_swing()
	var got := _q_score(q_to)
	main._sfx("dart" if int(got[0]) > 0 else "clatter", -8)
	main._rumble(0.0, 0.3, 0.06)
	q_darts.append([q_to, yours])
	(q_mine if yours else q_hers).append(got[0])
	q_turn += 1
	q_wait = 0.35 if yours else 0.8
	if yours:
		if int(got[0]) == 0:
			_q_talk(["'Mind the calendar!'", "Somebody moves their chair back a little.", "'That one's gone in Petrov's hat! He left it! HA!'"][q_mine.size() % 3])
		elif int(got[0]) >= 38:
			_q_talk(["'OI! Who taught you that?'", "Kwame puts his cup down, to clap.", "'HA! Do that again! You can't do that again!'"][q_mine.size() % 3])
		else:
			_q_talk("%s." % str(got[1]).capitalize() if str(got[1]).length() > 2 else "%s." % got[1])
	elif int(got[0]) == 0:
		_q_talk(["'The WALL! That's where I was aiming! HA!'", "'It's a very old wall! It doesn't mind!'"][q_hers.size() % 2])
	else:
		_q_talk("'%s! HA!'" % (str(got[1]).capitalize() if str(got[1]).length() > 2 else str(got[1])))
	if q_turn % 3 == 0:
		q_wait = 1.5

func _d_darts(c: CanvasItem) -> void:
	c.draw_texture_rect_region(main._img("room/ember_office.jpg"), Rect2(0, 0, 640, 400), Rect2(200, 40, 760, 475), Color(0.50, 0.46, 0.46))
	c.draw_rect(Rect2(0, 0, 640, 400), Color(0.07, 0.05, 0.07, 0.42))
	# the wood behind it, with every miss that there's ever been
	var back := Rect2(Q_AT.x - 180, Q_AT.y - 180, 360, 360)
	c.draw_texture_rect_region(main._img("ground/deck_planks.jpg"), back, Rect2(0, 0, 420, 420), Color(0.62, 0.50, 0.42))
	c.draw_rect(back, Color("2a1b16"), false, 4.0)
	for i in 46:
		var hp := Vector2.from_angle(i * 2.39996) * (Q_R * (1.12 + 0.16 * fposmod(i * 0.618, 1.0)))
		c.draw_circle(Q_AT + hp, 1.5, Color(0.12, 0.07, 0.05, 0.9), true, -1.0, true)
	var swing := _q_swing()
	if twist:
		for k in [-1.0, 1.0]:
			c.draw_line(Vector2(Q_AT.x + k * 46.0, 24), Q_AT + swing + Vector2(k * 46.0, -Q_R * 1.05), Color("2a1b16"), 5.0, true)
			c.draw_line(Vector2(Q_AT.x + k * 46.0, 24), Q_AT + swing + Vector2(k * 46.0, -Q_R * 1.05), Color("c9a66b"), 3.0, true)
	c.draw_set_transform(swing, 0.0, Vector2.ONE)
	c.draw_circle(Q_AT + Vector2(4, 7), Q_R * 1.19, Color(0, 0, 0, 0.4), true, -1.0, true)
	c.draw_circle(Q_AT, Q_R * 1.18, Color("191514"), true, -1.0, true)
	c.draw_arc(Q_AT, Q_R * 1.18, 0, TAU, 80, Color("5a4a40"), 1.5, true)
	var step := TAU / 20.0
	for i in 20:
		var a0 := -PI / 2.0 + (i - 0.5) * step
		var dark := i % 2 == 0
		var plain := Color("241d1b") if dark else Color("e3cfa4")
		var hot := Color("b5402f") if dark else Color("2f7a55")
		_q_wedge(c, a0, step, Q_OUTER, Q_TRE[0], plain)
		_q_wedge(c, a0, step, Q_TRE[0], Q_TRE[1], hot)
		_q_wedge(c, a0, step, Q_TRE[1], Q_DBL[0], plain)
		_q_wedge(c, a0, step, Q_DBL[0], Q_DBL[1], hot)
		var np := Q_AT + Vector2.from_angle(a0 + step / 2.0) * Q_R * 1.09
		c.draw_string(main.font, np + Vector2(-20, 5), str(Q_NUM[i]), HORIZONTAL_ALIGNMENT_CENTER, 40, 13, Color("efe6d4"))
	for i in 20:
		var w := Vector2.from_angle(-PI / 2.0 + (i - 0.5) * step)
		c.draw_line(Q_AT + w * Q_R * Q_OUTER, Q_AT + w * Q_R, Color(0.80, 0.80, 0.78, 0.55), 1.0, true)
	for r in [Q_TRE[0], Q_TRE[1], Q_DBL[0], Q_DBL[1]]:
		c.draw_arc(Q_AT, Q_R * r, 0, TAU, 80, Color(0.80, 0.80, 0.78, 0.55), 1.0, true)
	c.draw_circle(Q_AT, Q_R * Q_OUTER, Color("2f7a55"), true, -1.0, true)
	c.draw_circle(Q_AT, Q_R * Q_BULL, Color("b5402f"), true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for x in q_darts.slice(int((q_turn - (1 if q_turn % 3 == 0 and q_turn > 0 and (q_wait > 0.0 or q_turn >= 18) else 0)) / 3) * 3):
		_q_dart(c, Q_AT + swing + x[0], 1.0, x[1])
	if q_fly >= 0.0:
		var yours := _q_yours()
		var from := Vector2(320, 430)
		_q_dart(c, from.lerp(Q_AT + q_to, q_fly) + Vector2(0, -60.0 * sin(q_fly * PI)), 1.0 + 2.2 * (1.0 - q_fly), yours)
	elif _q_yours() and q_turn < 18 and phase == "play":
		var h := _q_hand()
		var over := _q_score(h - swing)
		var hp := Q_AT + h
		var ready := q_wait <= 0.0
		for w in [[4.0, Color(0, 0, 0, 0.75)], [2.0, C_AQUA if ready else C_DIM]]:
			c.draw_arc(hp, 11.0, 0, TAU, 28, w[1], w[0], true)
			for k in 4:
				var u := Vector2.from_angle(k * PI / 2.0)
				c.draw_line(hp + u * 6.0, hp + u * 17.0, w[1], w[0], true)
		if ready:
			var word := str(over[1])
			c.draw_rect(Rect2(hp.x + 15, hp.y + 10, main.font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 8, 16), Color(0.05, 0.06, 0.1, 0.8))
			main._txt(c, hp + Vector2(19, 22), word, 12, C_TEXT)
	# the slate
	var sl := Rect2(402, 44, 216, 240)
	c.draw_rect(sl.grow(7), Color("6e4a30"))
	c.draw_rect(sl.grow(7), Color("3b2618"), false, 2.0)
	c.draw_rect(sl, Color("232b2d"))
	var chalk := Color("e9ece4")
	main._txt(c, Vector2(418, 68), "YOU", 15, chalk)
	main._txt(c, Vector2(526, 68), "DOLORES", 15, chalk)
	c.draw_line(Vector2(412, 75), Vector2(608, 75), Color(chalk, 0.6), 1.5, true)
	c.draw_line(Vector2(510, 54), Vector2(510, 226), Color(chalk, 0.6), 1.5, true)
	for i in 9:
		var y := 94.0 + i * 13.0 + int(i / 3) * 5.0
		if i < q_mine.size():
			main._txt(c, Vector2(426, y), str(q_mine[i]), 13, chalk)
		if i < q_hers.size():
			main._txt(c, Vector2(534, y), str(q_hers[i]), 13, chalk)
	c.draw_line(Vector2(412, 230), Vector2(608, 230), Color(chalk, 0.6), 1.5, true)
	main._txt(c, Vector2(426, 249), str(_q_sum(q_mine)), 18, C_AMB)
	main._txt(c, Vector2(534, 249), str(_q_sum(q_hers)), 18, C_AMB)
	main._ctxt(c, 274, "ALL-TIME BEST: P. PETROV", 12, Color(chalk, 0.75), 402, 216)
	main._portrait(c, "dolores", Rect2(402, 300, 62, 62))
	if q_ha > 0.0:
		main._txt(c, Vector2(476, 336), "HA!", 22, C_AMB)
	elif q_say_t > 0.0:
		main._wrap(c, Vector2(474, 316), 158, q_say, _size(q_say, 158.0, 56.0, 13), C_TEXT)
	else:
		main._txt(c, Vector2(474, 326), "Your throw" if _q_yours() else "Her throw", 13, C_DIM)
	_hud(c, "Darts", "Round %d of 3" % clampi(int(q_turn / 6) + 1, 1, 3))
	main._btn(c, Vector2(404, 384), "A", "Throw")

func _q_wedge(c: CanvasItem, a0: float, da: float, r0: float, r1: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for k in 5:
		pts.append(Q_AT + Vector2.from_angle(a0 + da * k / 4.0) * Q_R * r1)
	for k in 5:
		pts.append(Q_AT + Vector2.from_angle(a0 + da * (4 - k) / 4.0) * Q_R * r0)
	c.draw_colored_polygon(pts, col)

# Yours are blue and hers are orange, and the flights are different shapes as well.
func _q_dart(c: CanvasItem, p: Vector2, s: float, yours: bool) -> void:
	var u := Vector2(0.42, 0.91) * s
	var side := Vector2(0.91, -0.42) * s
	var col := Color("8fd4ff") if yours else Color("ff9a5c")
	c.draw_line(p + Vector2(3, 3), p + u * 24.0 + Vector2(5, 3), Color(0, 0, 0, 0.35), 3.0 * s, true)
	c.draw_line(p, p + u * 8.0, Color("d9dde2"), 1.6 * s, true)
	c.draw_line(p + u * 7.0, p + u * 17.0, Color("b98a3e"), 3.4 * s, true)
	c.draw_line(p + u * 16.0, p + u * 24.0, Color("30343c"), 1.6 * s, true)
	var b := p + u * 20.0
	if yours:
		c.draw_colored_polygon(PackedVector2Array([b, b + u * 5.0 + side * 6.0, b + u * 13.0 + side * 6.0, b + u * 9.0, b + u * 13.0 - side * 6.0, b + u * 5.0 - side * 6.0]), col)
	else:
		c.draw_colored_polygon(PackedVector2Array([b, b + u * 6.0 + side * 7.0, b + u * 12.0, b + u * 6.0 - side * 7.0]), col)
	c.draw_line(b, b + u * 11.0, Color(0, 0, 0, 0.35), 1.0 * s, true)


# ---------------------------------------------------------------- Sol's radio
# Each thing is at one place on the dial, and is loudest from one quarter of the
# sky. The last can't be heard at all until the others have been found.
const W_FIND := [
	{ "f": 0.31, "a": 0.42, "snd": "rad_duck", "name": "A duck", "sol": "It's the DUCK! It's a whole duck! There's some more ducks! They're having a FIGHT!" },
	{ "f": 0.74, "a": -0.55, "snd": "rad_song", "name": "Somebody's grandma", "sol": "Ssh! Somebody's singing! That's plates. She's doing the washing-up. She doesn't know we're here!" },
	{ "f": 0.53, "a": 0.80, "snd": "rad_trees", "name": "Not fuzz", "sol": "That's just more fuzz. ...No it isn't. It's not fuzz. It's got a BIRD in it. Grandad! GRANDAD! Come and listen to this!" },
]
var w_find: Array = W_FIND
var w_f := 0.05
var w_a := 0.0
var w_got := []
var w_hold := 0.0
var w_stay := 0.0
var w_cold := 0.0
var w_on := 0 # which one is nearest
var w_sig := 0.0
var w_turn := 0.0

func _s_radio() -> void:
	w_f = 0.05
	w_find = W_FIND
	if twist:
		w_find = W_FIND.duplicate(true)
		var spots := [randf_range(0.14, 0.32), randf_range(0.45, 0.60), randf_range(0.73, 0.92)]
		spots.shuffle()
		for i in 3:
			w_find[i]["f"] = spots[i]
			w_find[i]["a"] = randf_range(0.30, 0.85) * (1.0 if randf() < 0.5 else -1.0)
	w_a = -0.1
	w_got = []
	w_hold = 0.0
	w_stay = 0.0
	w_cold = 0.0
	w_on = 0
	w_sig = 0.0
	w_turn = 0.0
	clock = 0.0

func _w_signal(i: int) -> float:
	if i == 2 and w_got.size() < 2:
		return 0.0
	var wide := 1.35 if _relaxed() else 1.0
	var x := (w_f - float(w_find[i]["f"])) / (0.034 * wide)
	var y := (w_a - float(w_find[i]["a"])) / (0.34 * wide)
	return exp(-x * x) * (0.22 + 0.78 * exp(-y * y))

func _u_radio(d: float) -> void:
	var v := Input.get_vector("left", "right", "up", "down")
	if w_stay > 0.0:
		w_stay -= d
		w_sig = move_toward(w_sig, 1.0, d)
		if w_stay <= 0.0 and w_got.size() >= 3:
			result = 3
			points = clampi(200 - int(clock), 1, 200)
			summary = "Sol's radio: a duck, somebody's grandma, and a wood."
			done = true
	else:
		clock += d
		w_turn = move_toward(w_turn, v.x, d * 3.0)
		w_f = clampf(w_f + w_turn * 0.17 * d, 0.0, 1.0)
		w_a = clampf(w_a - v.y * 0.75 * d, -1.0, 1.0)
		var best := 0
		for i in 3:
			if _w_signal(i) > _w_signal(best):
				best = i
		w_on = best
		w_sig = _w_signal(best)
		w_cold += d
		if not w_got.has(best) and w_sig > 0.70:
			w_hold += d
			if w_hold > 2.0:
				w_got.append(best)
				w_hold = 0.0
				w_cold = 0.0
				struggle = 0
				w_stay = 8.5 if best == 2 else 5.0
				main._rumble(0.0, 0.3, 0.12)
		else:
			w_hold = maxf(0.0, w_hold - d * 1.5)
		if w_cold > 45.0:
			struggle = 3
	main.tune_pair("rad_fuzz", pow(1.0 - w_sig, 0.8) * 0.75, w_find[w_on]["snd"], w_sig)

# What Sol says. After a while with nothing to show for it, it gets more useful.
func _w_says() -> String:
	if w_stay > 0.0:
		return str(w_find[w_on]["sol"])
	if w_got.has(w_on) and w_sig > 0.3:
		return "We've had that one. I've written it down. There's others!"
	if w_hold > 0.0:
		return "That's it! That's IT! Don't move! Nobody move!"
	var i := -1
	for k in 3:
		if not w_got.has(k) and (k < 2 or w_got.size() == 2) and (i < 0 or absf(w_f - w_find[k]["f"]) < absf(w_f - w_find[i]["f"])):
			i = k
	var off: float = w_find[i]["f"] - w_f
	if absf(off) < 0.03:
		return "There's something! It's really faint. Turn the aerial! " + ("Up a bit!" if w_find[i]["a"] > w_a else "Down a bit!")
	if absf(off) < 0.09:
		return "It went funny! Go back! No, go on! " + ("Right a bit!" if off > 0 else "Left a bit!")
	if w_cold > 9.0:
		return "I think that it's more over to the %s." % ("right" if off > 0 else "left")
	if w_got.size() == 2:
		return "There's one more. It's a really quiet one. I've only ever heard it by accident."
	return "It's all fuzz. It's always fuzz to begin with."

func _w_wave(i: int, x: float) -> float:
	match i:
		0:
			var q := fposmod(x * 0.9 + t * 0.8, 1.0)
			return sin(x * 95.0 + t * 30.0) * (1.0 if q < 0.42 else 0.10) * (0.5 + 0.5 * sin(q * 7.4))
		1:
			return sin(x * 24.0 + t * 6.0 + sin(t * 1.3)) * (0.62 + 0.30 * sin(x * 3.0 - t * 1.6))
	return (sin(x * 9.0 - t * 1.1) * 0.5 + sin(x * 17.0 - t * 0.7) * 0.28 + sin(x * 4.0 + t * 0.5) * 0.3) * 0.8

func _d_radio(c: CanvasItem) -> void:
	c.draw_texture_rect_region(main._img("room/brink_common.jpg"), Rect2(0, 0, 640, 400), Rect2(180, 60, 760, 475), Color(0.58, 0.60, 0.72))
	c.draw_rect(Rect2(0, 0, 640, 400), Color(0.05, 0.07, 0.13, 0.45))
	# the set: a lunch tin, a lamp-glass, and a good deal of tape
	var b := Rect2(28, 60, 392, 216)
	c.draw_rect(Rect2(b.position + Vector2(5, 8), b.size), Color(0, 0, 0, 0.4))
	c.draw_rect(b, Color("4a5d63"))
	c.draw_rect(Rect2(b.position, Vector2(b.size.x, 5)), Color("7d949a"))
	c.draw_rect(Rect2(b.position.x, b.end.y - 8, b.size.x, 8), Color("33434a"))
	c.draw_rect(b, Color("22303a"), false, 2.0)
	for k in [Vector2(37, 70), Vector2(411, 70), Vector2(37, 264), Vector2(411, 264)]:
		c.draw_circle(k, 3.5, Color("9fb2b6"), true, -1.0, true)
		c.draw_line(k + Vector2(-2, -2), k + Vector2(2, 2), Color("3a4a50"), 1.0, true)
	for tp in [[Vector2(28, 118), 0.5], [Vector2(396, 236), -0.6]]:
		c.draw_set_transform(tp[0], tp[1], Vector2.ONE)
		c.draw_rect(Rect2(-24, -8, 54, 16), Color("d9d2ba", 0.85))
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the little screen
	var sc := Rect2(62, 78, 216, 92)
	c.draw_rect(sc.grow(5), Color("1b2529"))
	c.draw_rect(sc, Color("07211c"))
	for k in range(1, 6):
		c.draw_line(Vector2(sc.position.x + k * 36, sc.position.y), Vector2(sc.position.x + k * 36, sc.end.y), Color(0.4, 1, 0.8, 0.10), 1.0, true)
	c.draw_line(Vector2(sc.position.x, sc.get_center().y), Vector2(sc.end.x, sc.get_center().y), Color(0.4, 1, 0.8, 0.16), 1.0, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(t * (3.0 if main.fx_off else 18.0))
	var line := PackedVector2Array()
	for k in 109:
		var x := k / 108.0
		var y := _w_wave(w_on, x) * w_sig + rng.randf_range(-0.85, 0.85) * pow(1.0 - w_sig, 1.3)
		line.append(Vector2(sc.position.x + x * sc.size.x, sc.get_center().y - clampf(y, -1.0, 1.0) * 40.0))
	c.draw_polyline(line, Color(0.45, 1.0, 0.78, 0.25), 5.0)
	c.draw_polyline(line, Color("8dffd2"), 1.6, true)
	# how sure it is
	var m := Vector2(344, 152)
	c.draw_circle(m, 48.0, Color("1b2529"), true, -1.0, true)
	c.draw_circle(m, 44.0, Color("efe4c4"), true, -1.0, true)
	c.draw_arc(m, 34.0, PI * 1.62, PI * 1.84, 14, C_GOOD.darkened(0.3), 6.0, true)
	for k in 7:
		var u := Vector2.from_angle(PI * (1.16 + k * 0.68 / 6.0))
		c.draw_line(m + u * 36.0, m + u * 42.0, Color("4a4034"), 1.5, true)
	var shiver := 0.0 if main.fx_off else sin(t * 23.0) * 0.012 * (1.0 - w_sig)
	c.draw_line(m, m + Vector2.from_angle(PI * (1.16 + 0.68 * (w_sig + shiver))) * 39.0, Color("a83a2c"), 2.0, true)
	c.draw_circle(m, 5.0, Color("4a4034"), true, -1.0, true)
	main._ctxt(c, 181, "IS IT EARTH", 10, Color("4a4034"), 296, 96)
	if w_hold > 0.0:
		c.draw_arc(m, 47.0, -PI / 2.0, -PI / 2.0 + TAU * minf(1.0, w_hold / 2.0), 40, C_AMB, 4.0, true)
	# the dial, with Sol's chalk on it
	var dl := Rect2(62, 206, 326, 40)
	c.draw_rect(dl.grow(4), Color("1b2529"))
	c.draw_rect(dl, Color("f2dfae"))
	for k in 41:
		var x := dl.position.x + 8 + k * 7.75
		c.draw_line(Vector2(x, dl.end.y), Vector2(x, dl.end.y - (14.0 if k % 5 == 0 else 7.0)), Color("6a5638"), 1.0, true)
	for i in w_got:
		var x: float = dl.position.x + 8 + w_find[i]["f"] * 310.0
		c.draw_line(Vector2(x - 6, 212), Vector2(x + 6, 220), Color("b5402f"), 2.0, true)
		c.draw_line(Vector2(x + 6, 212), Vector2(x - 6, 220), Color("b5402f"), 2.0, true)
	var nx := dl.position.x + 8 + w_f * 310.0
	c.draw_rect(Rect2(nx - 1.5, dl.position.y - 3, 3, dl.size.y + 6), Color("c8322a"))
	c.draw_circle(Vector2(nx, dl.position.y - 3), 5.0, Color("c8322a"), true, -1.0, true)
	# the aerial, up on the turbine
	var p := Rect2(440, 60, 180, 150)
	c.draw_rect(p.grow(3), Color("1b2529"))
	c.draw_rect(p, Color("101a33"))
	c.draw_rect(Rect2(p.position.x, p.position.y + 50, p.size.x, 60), Color("1c3150", 0.7))
	for k in 24:
		c.draw_circle(p.position + Vector2(fposmod(k * 67.3, 174.0) + 3, fposmod(k * 29.7, 96.0) + 3), 1.0, Color(1, 1, 1, 0.3 + 0.3 * fposmod(k * 0.37, 1.0)), true, -1.0, true)
	c.draw_colored_polygon(PackedVector2Array([Vector2(440, 196), Vector2(494, 184), Vector2(560, 190), Vector2(620, 180), Vector2(620, 210), Vector2(440, 210)]), Color("b9cfe2"))
	var hub := Vector2(520, 142)
	c.draw_line(Vector2(520, 200), hub, Color("8fa3b5"), 5.0, true)
	c.draw_arc(hub, 44.0, -PI * 0.86, -PI * 0.14, 30, Color(1, 1, 1, 0.16), 1.5, true)
	var dir := Vector2.from_angle(-PI / 2.0 + (0.5 - (w_a + 1.0) / 2.0) * PI * 0.72)
	var side := dir.orthogonal()
	c.draw_line(hub, hub + dir * 40.0, Color("e4ebf2"), 3.0, true)
	for k in 4:
		var hw := 15.0 - k * 2.6
		c.draw_line(hub + dir * (10.0 + k * 9.0) + side * hw, hub + dir * (10.0 + k * 9.0) - side * hw, Color("e4ebf2"), 2.0, true)
	c.draw_circle(hub, 5.0, Color("c8d4de"), true, -1.0, true)
	if w_sig > 0.25:
		for k in 3:
			var far := 74.0 - fposmod(t * 26.0 + k * 12.0, 36.0) if not main.fx_off else 48.0 + k * 10.0
			c.draw_arc(hub, far, dir.angle() - 0.22, dir.angle() + 0.22, 8, Color(C_GOOD, w_sig * 0.7), 2.0, true)
	# Sol's list
	c.draw_set_transform(Vector2(446, 224), 0.02, Vector2.ONE)
	c.draw_rect(Rect2(3, 4, 170, 74), Color(0, 0, 0, 0.35))
	c.draw_rect(Rect2(0, 0, 170, 74), Color("efe9d8"))
	main._txt(c, Vector2(10, 16), "THINGS FROM EARTH", 11, Color("4a5a80"))
	for i in w_got.size():
		main._txt(c, Vector2(10, 33 + i * 16), "%d. %s" % [i + 1, w_find[w_got[i]]["name"]], 13, Color("33323a"))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	main._panel(c, Rect2(28, 306, 592, 62))
	main._portrait(c, "sol", Rect2(34, 312, 50, 50))
	main._wrap(c, Vector2(96, 332), 512, _w_says(), _size(_w_says(), 512.0, 44.0, 14), C_TEXT)
	_hud(c, "Sol's radio", "%d s   Found %d of 3" % [int(clock), w_got.size()])
	main._txt(c, Vector2(34, 391), _steer_word() + ": left and right to tune, up and down to turn the aerial", 13, C_DIM)


# ---------------------------------------------------------------- The tray
# What each thing is worth to you, and to her; and what she does when you touch it.
# Every trayful can be made into two heaps that are worth the same to you both.
const Y_TRAY := [
	[["biscuit", "a ginger biscuit", 5, 4, "'I believe that they are eaten.' She believes it very firmly."],
	["button", "a brass button", 3, 5, "She stops talking in the middle of a word, and then finishes the word."],
	["sweet", "a boiled sweet", 5, 4, "'Those are for children,' she says. Her chair's a little nearer than it was."],
	["ticket", "a used ticket", 4, 0, "She looks at you politely, and waits for you to touch something else."],
	["acorn", "an acorn", 2, 2, "'Is it a hat?' she says. She doesn't seem to mind which way you answer."],
	["marble", "a glass marble", 5, 3, "She follows it with her eyes until it's stopped rolling."]],
	[["whistle", "a tin whistle", 5, 5, "'Does it still work?' she says, much too quickly."],
	["stamp", "a foreign stamp", 2, 1, "She's seen one. She says so."],
	["jam", "a pot of jam", 5, 0, "'Red,' she observes."],
	["bell", "a small bell", 5, 4, "It rings. She was about to say something, and hasn't."],
	["key", "a key to nothing", 2, 3, "'To nothing at all?' She turns that over for a moment."],
	["feather", "a feather", 5, 1, "'It has come off something,' she says, and she's sorry for the something."]],
	[["shell", "a sea shell", 4, 4, "She'd like to be asked whether she's heard the sea in it. You can tell, because she says 'charming' twice."],
	["pencil", "half a pencil", 4, 1, "She has a pencil. She has several."],
	["photo", "a photo of a dog", 3, 5, "She asks its name. Then she asks whether it's a GOOD dog. Then she looks out of the window for a while."],
	["string", "a piece of string", 1, 5, "She doesn't look at it. She goes on not looking at it, so hard that you can nearly hear it."],
	["thimble", "a thimble", 3, 0, "'A very small bucket,' she says, and that's all that she has to say about it."],
	["boat", "a paper boat", 3, 5, "Her hand's come up off the arm of the chair. She puts it back. She holds it there with the other one."]],
]
var y_round := 0
var y_at := 0
var y_heap := [] # 0 not placed, 1 blue, 2 gold
var y_seen := []
var y_state := "" # sort, shown
var y_wait := 0.0
var y_got := []
var y_word := ""
var y_took := 0

func _s_tray() -> void:
	y_round = 0
	y_got = []
	_y_new()

func _y_new() -> void:
	y_at = 0
	y_heap = [0, 0, 0, 0, 0, 0]
	y_seen = [true, false, false, false, false, false]
	y_state = "sort"
	y_wait = 0.0
	y_took = 0
	y_word = "She has seen you looking at her tea. She's moved it. She's nearly smiling." if y_round == 2 and not _y_tea() else ""

# How the heaps compare: blue less gold, for you ([2] of each thing) or for her ([3]).
func _y_gap(col: int) -> int:
	var g := 0
	for i in 6:
		g += int(Y_TRAY[y_round][i][col]) * (1 if y_heap[i] == 1 else (-1 if y_heap[i] == 2 else 0))
	return g

# The tea tells you, until she notices that you've been watching it.
func _y_tea() -> bool:
	return y_round < 2 or _relaxed()

func _u_tray(d: float) -> void:
	y_wait += d
	if y_state == "shown":
		if y_wait > 0.8 and main._just("ok"):
			main._sfx("ok", -8)
			if y_round >= 2:
				var n := 0
				for g in y_got:
					n += int(g)
				result = clampi(int(round(n / 3.0)), 1, 100)
				summary = "The tray: %s." % ("neither of you could choose" if result >= 85 else ("fairly done, on both sides" if result >= 60 else "somebody has gone home with the string"))
				done = true
			else:
				y_round += 1
				_y_new()
		return
	for k in [["left", -1], ["right", 1]]:
		if main._just(k[0]):
			y_at = posmod(y_at + k[1], 6)
			y_seen[y_at] = true
			y_word = ""
			main._sfx("move", -12)
	for k in [["up", 1], ["down", 2]]:
		if main._just(k[0]) and y_heap[y_at] != k[1]:
			y_heap[y_at] = k[1]
			y_word = ""
			main._sfx("tick", -8)
	if main._just("ok"):
		if y_heap.has(0):
			main._sfx("back", -10)
			y_word = "There's something left on the tray. She's too polite to mention it."
			return
		var mine := absi(_y_gap(2))
		var hers := absi(_y_gap(3))
		y_got.append(maxi(0, 100 - 12 * mine - 12 * hers))
		y_took = 0 if hers == 0 else (1 if _y_gap(3) > 0 else 2)
		y_state = "shown"
		y_wait = 0.0
		main._sfx("tri" if hers == 0 and mine == 0 else "ok", -11 if hers == 0 and mine == 0 else -6)
		if hers == 0 and mine == 0:
			y_word = ["She reaches out. She stops. She reaches for the other one. She puts both hands in her lap.", "'One moment,' she says. It's a good deal longer than one moment.", "She looks from the one to the other. She laughs. You don't think that either of you was expecting it."][y_round]
		elif hers == 0:
			y_word = "She couldn't choose, and she's delighted. But you could have. She's seen you looking at the one that she took."
			y_took = 1 if _y_gap(2) > 0 else 2
		elif mine == 0:
			y_word = "It was all the same to you. It wasn't to her. She chose at once, and looks a little sorry to have found it so easy."
		elif mine + hers <= 4:
			y_word = "She takes some time over it. It's very nearly even, and she touches the other heap once, on the way past."
		else:
			y_word = "She chooses straight away. She thanks you for it. It's the kind of thanks that you'd give a waiter."

func _d_tray(c: CanvasItem) -> void:
	c.draw_texture_rect_region(main._img("room/c_observation.jpg"), Rect2(0, 0, 640, 400), Rect2(200, 20, 760, 475), Color(0.62, 0.62, 0.72))
	c.draw_rect(Rect2(0, 0, 640, 400), Color(0.05, 0.06, 0.13, 0.40))
	var set_: Array = Y_TRAY[y_round]
	# her side of the table
	main._panel(c, Rect2(16, 32, 608, 76))
	main._portrait(c, "thessaly", Rect2(22, 38, 64, 64))
	var says := y_word
	if y_state == "sort" and says == "":
		says = "You touch %s. %s" % [set_[y_at][1], set_[y_at][4]]
	main._wrap(c, Vector2(98, 56), 420, says, _size(says, 420.0, 40.0, 14), C_TEXT)
	_y_cup(c, Vector2(574, 72), int(set_[y_at][3]) if y_state == "sort" else 0)
	# two cloths, and the tray between them
	var rows := { 1: 118.0, 0: 198.0, 2: 278.0 }
	for r in [[1, Color("33568e"), "Blue"], [2, Color("9a7426"), "Gold"]]:
		var box := Rect2(60, rows[r[0]], 520, 76)
		c.draw_rect(Rect2(box.position + Vector2(3, 5), box.size), Color(0, 0, 0, 0.35))
		c.draw_rect(box, r[1])
		c.draw_rect(box.grow(-4), Color(1, 1, 1, 0.20), false, 1.0)
		for k in 26:
			c.draw_line(Vector2(box.position.x - 5, box.position.y + 2 + k * 2.9), Vector2(box.position.x, box.position.y + 2 + k * 2.9), Color(r[1].lightened(0.25)), 1.0, true)
			c.draw_line(Vector2(box.end.x, box.position.y + 2 + k * 2.9), Vector2(box.end.x + 5, box.position.y + 2 + k * 2.9), Color(r[1].lightened(0.25)), 1.0, true)
		if y_state == "shown" and y_took == r[0]:
			c.draw_rect(box.grow(3), C_AMB, false, 2.5)
			main._txt(c, Vector2(box.position.x + 2, box.position.y - 3 if r[0] == 1 else box.end.y + 13), "She takes this one", 12, C_AMB)
	c.draw_rect(Rect2(52, 198, 536, 76), Color("8d97a6"))
	c.draw_rect(Rect2(56, 202, 528, 68), Color("aeb8c6"))
	c.draw_line(Vector2(56, 203), Vector2(584, 203), Color(1, 1, 1, 0.6), 1.5, true)
	for i in 6:
		var it: Array = set_[i]
		var p := Vector2(103 + i * 87, rows[y_heap[i]] + 30)
		if y_state == "sort" and i == y_at:
			c.draw_rect(Rect2(p.x - 39, p.y - 27, 78, 70), Color(1, 1, 1, 0.22))
			c.draw_rect(Rect2(p.x - 39, p.y - 27, 78, 70), C_TEXT, false, 2.0)
		c.draw_set_transform(p + Vector2(0, 17), 0.0, Vector2(1, 0.3))
		c.draw_circle(Vector2.ZERO, 17.0, Color(0, 0, 0, 0.28), true, -1.0, true)
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_y_thing(c, str(it[0]), p)
		for k in 5:
			_y_heart(c, Vector2(p.x - 26 + k * 13, p.y + 27), k < int(it[2]))
		if y_state == "shown" or (_y_tea() and y_seen[i]):
			for k in 5:
				var q := Vector2(p.x - 26 + k * 13, p.y + 37)
				c.draw_arc(q, 3.2, 0, TAU, 12, Color(0.05, 0.08, 0.15, 0.55), 3.0, true)
				if k < int(it[3]):
					c.draw_circle(q, 3.6, Color("ffe2a8"), true, -1.0, true)
	main._txt(c, Vector2(592, 160), "Blue", 13, C_TEXT)
	main._txt(c, Vector2(592, 320), "Gold", 13, C_TEXT)
	var mine := 0
	var gold := 0
	for i in 6:
		mine += int(set_[i][2]) if y_heap[i] == 1 else 0
		gold += int(set_[i][2]) if y_heap[i] == 2 else 0
	for h in [[Vector2(20, 160), mine], [Vector2(20, 320), gold]]:
		_y_heart(c, h[0], true)
		main._txt(c, h[0] + Vector2(8, 5), str(h[1]), 14, C_TEXT)
	_hud(c, "The tray", "Trayful %d of 3" % (y_round + 1))
	var bx := 60.0
	if y_state == "shown":
		bx += main._btn(c, Vector2(bx, 384), "A", "Go on")
		main._txt(c, Vector2(bx + 6, 389), "Hearts are yours. Pale dots are hers.", 13, C_DIM)
	else:
		bx += main._btn(c, Vector2(bx, 384), "A", "Offer the heaps")
		main._txt(c, Vector2(bx + 6, 389), _steer_word() + ": left, right to choose, up for blue, down for gold", 13, C_DIM)

func _y_heart(c: CanvasItem, p: Vector2, full: bool) -> void:
	var col := Color("d8245c") if full else Color(0.05, 0.08, 0.15, 0.22)
	if full:
		c.draw_circle(p + Vector2(0, 0.6), 6.2, Color(1, 1, 1, 0.55), true, -1.0, true)
	c.draw_circle(p + Vector2(-2, -1), 2.6, col, true, -1.0, true)
	c.draw_circle(p + Vector2(2, -1), 2.6, col, true, -1.0, true)
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-4.4, 0.2), p + Vector2(4.4, 0.2), p + Vector2(0, 5)]), col)

# Her tea, seen from above: a ring in it for each mark, spreading from the middle.
func _y_cup(c: CanvasItem, p: Vector2, want: int) -> void:
	c.draw_circle(p + Vector2(2, 3), 32.0, Color(0, 0, 0, 0.35), true, -1.0, true)
	c.draw_circle(p, 32.0, Color("d7dff0"), true, -1.0, true)
	c.draw_circle(p, 27.0, Color("b7c3dc"), true, -1.0, true)
	if not _y_tea():
		main._ctxt(c, p.y + 4, "(moved)", 12, C_INK, p.x - 32, 64)
		return
	c.draw_circle(p, 25.0, Color("f3f5fb"), true, -1.0, true)
	c.draw_circle(p, 22.0, Color("8a4d22"), true, -1.0, true)
	for k in want:
		var r := 4.0 + k * 4.0 + (0.0 if main.fx_off else sin(t * 5.0 - k * 0.9) * 0.7)
		c.draw_arc(p, r, 0, TAU, 32, Color(1.0, 0.86, 0.62, 0.95), 1.5, true)

func _y_thing(c: CanvasItem, id: String, p: Vector2) -> void:
	var ink := Color("2c2a38")
	match id:
		"biscuit":
			c.draw_circle(p, 16.0, Color("8a5426"), true, -1.0, true)
			c.draw_circle(p + Vector2(-1, -1), 14.0, Color("bb7a3a"), true, -1.0, true)
			for k in 7:
				c.draw_circle(p + Vector2.from_angle(k * 2.4) * (3.0 + k * 1.4), 1.7, Color("7a4820"), true, -1.0, true)
		"button":
			c.draw_circle(p, 14.0, Color("8a6520"), true, -1.0, true)
			c.draw_circle(p, 12.0, Color("d8ae4e"), true, -1.0, true)
			c.draw_arc(p, 9.0, PI, PI * 1.6, 12, Color("fff0b8"), 2.0, true)
			for k in 4:
				c.draw_circle(p + Vector2.from_angle(PI / 4 + k * PI / 2) * 3.6, 1.8, ink, true, -1.0, true)
		"sweet":
			for s in [-1.0, 1.0]:
				c.draw_colored_polygon(PackedVector2Array([p + Vector2(8 * s, 0), p + Vector2(20 * s, -9), p + Vector2(17 * s, 0), p + Vector2(20 * s, 9)]), Color("f4c4d8"))
			c.draw_circle(p, 10.5, Color("d6447a"), true, -1.0, true)
			c.draw_arc(p, 6.0, 0.4, 2.6, 10, Color("f7a8c6"), 2.5, true)
			c.draw_circle(p + Vector2(-4, -4), 2.2, Color("ffe3ee"), true, -1.0, true)
		"ticket":
			c.draw_set_transform(p, -0.18, Vector2.ONE)
			c.draw_rect(Rect2(-18, -10, 36, 20), Color("e9d6a6"))
			c.draw_rect(Rect2(-18, -10, 36, 20), Color("a8874c"), false, 1.5)
			c.draw_circle(Vector2(18, 0), 5.0, Color("aeb8c6"), true, -1.0, true)
			for k in 3:
				c.draw_line(Vector2(-13, -5 + k * 5), Vector2(6 - k * 3, -5 + k * 5), Color("8a6a3a"), 1.5, true)
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"acorn":
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-9, -3), p + Vector2(9, -3), p + Vector2(7, 8), p + Vector2(0, 16), p + Vector2(-7, 8)]), Color("b98a45"))
			c.draw_line(p + Vector2(-3, 0), p + Vector2(-2, 9), Color("e0bb78"), 2.0, true)
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-12, -3), p + Vector2(-9, -11), p + Vector2(0, -14), p + Vector2(9, -11), p + Vector2(12, -3)]), Color("6a4c2a"))
			c.draw_line(p + Vector2(0, -13), p + Vector2(3, -19), Color("6a4c2a"), 2.5, true)
		"marble":
			c.draw_circle(p, 13.0, Color("2f6f9a"), true, -1.0, true)
			c.draw_circle(p + Vector2(-1, -1), 11.0, Color("69b7d8"), true, -1.0, true)
			c.draw_arc(p + Vector2(3, 5), 9.0, PI * 1.05, PI * 1.75, 12, Color("ffd27a"), 3.5, true)
			c.draw_circle(p + Vector2(-5, -5), 2.8, Color(1, 1, 1, 0.9), true, -1.0, true)
		"whistle":
			c.draw_line(p + Vector2(-19, 8), p + Vector2(19, -8), Color("6e7a86"), 9.0, true)
			c.draw_line(p + Vector2(-18, 6), p + Vector2(18, -9), Color("cfd9e2"), 5.0, true)
			for k in 5:
				c.draw_circle(p + Vector2(-6 + k * 5.2, 2.4 - k * 2.2), 1.7, ink, true, -1.0, true)
		"stamp":
			c.draw_rect(Rect2(p.x - 12, p.y - 14, 24, 28), Color("f4efe2"))
			for k in 5:
				for s in [-12.0, 12.0]:
					c.draw_circle(p + Vector2(s, -12 + k * 6), 1.7, Color("aeb8c6"), true, -1.0, true)
			c.draw_rect(Rect2(p.x - 8, p.y - 10, 16, 20), Color("3f8f7a"))
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-8, 10), p + Vector2(-1, -3), p + Vector2(3, 3), p + Vector2(5, 0), p + Vector2(8, 10)]), Color("e8f4ea"))
		"jam":
			c.draw_rect(Rect2(p.x - 11, p.y - 8, 22, 22), Color("8e1f35"))
			c.draw_rect(Rect2(p.x - 8, p.y - 6, 4, 17), Color("dd5a6e"))
			c.draw_rect(Rect2(p.x - 9, p.y - 1, 18, 9), Color("f4efe2"))
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-12, -8), p + Vector2(-9, -15), p + Vector2(9, -15), p + Vector2(12, -8)]), Color("e7e2f2"))
			for k in 4:
				c.draw_line(p + Vector2(-8 + k * 5, -15), p + Vector2(-9 + k * 6, -8), Color("c2506a"), 1.5, true)
		"bell":
			c.draw_circle(p + Vector2(0, 11), 3.5, Color("7a5a1c"), true, -1.0, true)
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-13, 9), p + Vector2(-9, 2), p + Vector2(-7, -8), p + Vector2(0, -13), p + Vector2(7, -8), p + Vector2(9, 2), p + Vector2(13, 9)]), Color("d8ae4e"))
			c.draw_line(p + Vector2(-5, -6), p + Vector2(-7, 5), Color("fff0b8"), 2.5, true)
			c.draw_arc(p + Vector2(0, -15), 3.5, 0, TAU, 12, Color("8a6520"), 2.0, true)
		"key":
			c.draw_arc(p + Vector2(-10, 0), 7.0, 0, TAU, 20, Color("4c545e"), 4.5, true)
			c.draw_line(p + Vector2(-3, 0), p + Vector2(18, 0), Color("4c545e"), 4.0, true)
			c.draw_line(p + Vector2(12, 0), p + Vector2(12, 8), Color("4c545e"), 4.0, true)
			c.draw_line(p + Vector2(17, 0), p + Vector2(17, 6), Color("4c545e"), 3.0, true)
			c.draw_arc(p + Vector2(-10, 0), 7.0, PI, PI * 1.5, 8, Color("93a0ae"), 2.0, true)
		"feather":
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-13, 12), p + Vector2(-9, -1), p + Vector2(3, -13), p + Vector2(17, -16), p + Vector2(12, -3), p + Vector2(0, 8)]), Color("4d6fb4"))
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-13, 12), p + Vector2(17, -16), p + Vector2(12, -3), p + Vector2(0, 8)]), Color("7f9fdc"))
			c.draw_line(p + Vector2(-19, 17), p + Vector2(15, -14), Color("eef2fb"), 1.5, true)
			for k in 3:
				c.draw_line(p + Vector2(-7 + k * 7, 6 - k * 6), p + Vector2(-1 + k * 6, 6 - k * 5), Color("3a5590"), 1.0, true)
		"shell":
			var fan := PackedVector2Array([p + Vector2(0, 14)])
			for k in 9:
				fan.append(p + Vector2(0, 2) + Vector2.from_angle(PI + k * PI / 8.0) * (16.0 if k % 2 == 0 else 14.6))
			c.draw_colored_polygon(fan, Color("f2c7ae"))
			for k in 7:
				c.draw_line(p + Vector2(0, 12), p + Vector2(0, 2) + Vector2.from_angle(PI * (k + 1) / 8.0 + PI) * 14.0, Color("c98768"), 1.2, true)
		"pencil":
			c.draw_line(p + Vector2(-15, 9), p + Vector2(9, -5), Color("e2a92e"), 7.0, true)
			c.draw_line(p + Vector2(-15, 7), p + Vector2(8, -7), Color("f7d374"), 2.0, true)
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(7, -9), p + Vector2(18, -10.5), p + Vector2(11, -2)]), Color("ecd6ae"))
			c.draw_line(p + Vector2(15, -9), p + Vector2(18, -10.5), ink, 2.5, true)
			c.draw_circle(p + Vector2(-16, 9.5), 3.6, Color("8a5a3a"), true, -1.0, true)
		"photo":
			c.draw_set_transform(p, 0.08, Vector2.ONE)
			c.draw_rect(Rect2(-15, -16, 30, 33), Color("f7f5ee"))
			c.draw_rect(Rect2(-12, -13, 24, 22), Color("8fb7cf"))
			c.draw_circle(Vector2(0, 0), 7.0, Color("8a5a34"), true, -1.0, true)
			c.draw_colored_polygon(PackedVector2Array([Vector2(-6, -4), Vector2(-10, 4), Vector2(-6, 4)]), Color("5e3a20"))
			c.draw_colored_polygon(PackedVector2Array([Vector2(6, -4), Vector2(10, 4), Vector2(6, 4)]), Color("5e3a20"))
			c.draw_circle(Vector2(0, 3), 3.6, Color("d8b088"), true, -1.0, true)
			c.draw_circle(Vector2(0, 1.5), 1.5, ink, true, -1.0, true)
			c.draw_circle(Vector2(-3, -2), 1.1, ink, true, -1.0, true)
			c.draw_circle(Vector2(3, -2), 1.1, ink, true, -1.0, true)
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"string":
			var loop := PackedVector2Array()
			for k in 60:
				var w := k / 59.0
				loop.append(p + Vector2(-17.0 + w * 34.0 + sin(w * 19.0) * 6.0, cos(w * 19.0) * 8.0 * (1.0 - 0.5 * w) + w * 6.0 - 1.0))
			c.draw_polyline(loop, Color("8a7350"), 3.6, true)
			c.draw_polyline(loop, Color("e2cfa4"), 2.0, true)
		"thimble":
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-11, 13), p + Vector2(-8, -8), p + Vector2(-4, -13), p + Vector2(4, -13), p + Vector2(8, -8), p + Vector2(11, 13)]), Color("8794a4"))
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-8, 10), p + Vector2(-6, -8), p + Vector2(-2, -11), p + Vector2(-1, 10)]), Color("d3dce6"))
			for j in 3:
				for k in 4:
					c.draw_circle(p + Vector2(-5 + k * 3.6, -6 + j * 5), 1.0, Color("55606e"), true, -1.0, true)
			c.draw_line(p + Vector2(-12, 13), p + Vector2(12, 13), Color("5d6875"), 3.0, true)
		"boat":
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-9, 4), p + Vector2(0, -15), p + Vector2(9, 4)]), Color("d5dce8"))
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(0, 4), p + Vector2(0, -15), p + Vector2(9, 4)]), Color("aebace"))
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-20, -2), p + Vector2(0, 5), p + Vector2(20, -2), p + Vector2(12, 13), p + Vector2(-12, 13)]), Color("f5f7fb"))
			c.draw_line(p + Vector2(0, 5), p + Vector2(0, 13), Color("aebace"), 1.0, true)
