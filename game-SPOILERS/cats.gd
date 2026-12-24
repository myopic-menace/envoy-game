extends RefCounted
# Five cats who belong to nobody in the Service and turn up all over it. They are here to be
# found: nothing waits for them, and nothing depends on them. Each is a person ("npc") on the
# map with a sheet of its own (hd/cats), drawn and moved from here.

const NAMES := { "ash": "Ash", "margot": "Margot", "magnus": "Magnus", "chip": "Chip", "alice": "Alice" }
const CELL := 96
const SIZE := 34.0 # a cell, on the ground
const FEET := 0.844 # how far down a cell the floor is

# map: [cat, x, y, facing, what it does, when, where it walks in from if it turns up while you watch,
#        how far over the edge of a table it can be reached from]
const SPOTS := {
	"campus": [["chip", 35.6, 37.0, "l", "roll", ""], ["ash", 34.4, 37.3, "r", "sit", "ct_chip_campus", [-90, 14]]],
	"dorm": [["alice", 9.7, 7.2, "l", "paw", ""]],
	"refectory": [["margot", 22.0, 6.6, "l", "yell", ""]],
	"library": [["magnus", 8.6, 13.2, "r", "spin", ""]],
	"ship": [["alice", 19.2, 13.9, "l", "paw", "launched"]],
	"wgarden": [["chip", 17.4, 9.0, "l", "roll", ""], ["ash", 15.8, 9.4, "r", "sit", "ct_chip_wgarden", [-80, 10]]],
	"wgalley": [["margot", 7.2, 8.4, "l", "yell", ""]],
	"wobs": [["magnus", 13.9, 8.2, "l", "spin", ""]],
	"cquart": [["alice", 8.4, 7.4, "l", "sit", ""]],
	"cobs": [["ash", 12.0, 7.4, "r", "sit", "", null, 60]],
	"vcorr": [["magnus", 15.6, 12.4, "l", "crouch", ""]],
	"weekend_green": [["chip", 9.1, 13.8, "l", "roll", ""]],
}

var main
var here := 0.0 # since this place was entered

func move_in(maps: Dictionary) -> void:
	for m in SPOTS:
		for s in SPOTS[m]:
			var e := { "id": "cat_" + s[0], "kind": "npc", "gfx": "cat", "cat": s[0], "spr": "", "x": s[1], "y": s[2], "face": s[3],
				"does": s[4], "wander": 0, "label": "Say hello", "node": "ct_%s_%s" % [s[0], m] }
			if s[5] != "":
				e["if"] = s[5]
			if s.size() > 6 and s[6] != null:
				e["from"] = s[6]
			if s.size() > 7:
				e["over"] = s[7]
			maps[m]["ents"].append(e)

func enter() -> void:
	here = 0.0

func tick(d: float) -> void:
	here += d
	for a in main.actors:
		if a["e"].get("gfx", "") != "cat":
			continue
		var there: bool = main._vis(a["e"])
		if there and not a.get("was", there) and a["e"].has("from") and here > 0.5 and not main.fx_off:
			a["off"] = Vector2(a["e"]["from"][0], a["e"]["from"][1])
		a["was"] = there
		if not there:
			continue
		a["ct"] = float(a.get("ct", randf() * 5.0)) + d
		var off: Vector2 = a.get("off", Vector2.ZERO)
		if off != Vector2.ZERO:
			a["off"] = off.move_toward(Vector2.ZERO, 62.0 * d)

func draw(c: CanvasItem, a: Dictionary) -> void:
	var e: Dictionary = a["e"]
	var off: Vector2 = a.get("off", Vector2.ZERO)
	var at: Vector2 = a["pos"] + off
	var t := float(a.get("ct", 0.0))
	var f := 0
	var left: bool = str(e["face"]) == "l"
	var side := str(a["face"])
	if side in ["l", "r"]:
		left = side == "l"
	if off != Vector2.ZERO:
		f = 3 + int(t / 0.13) % 4
		left = off.x > 0.0
	else:
		f = frame(str(e["does"]), t, main.ppos.distance_to(at) < 70.0, main.talking == a)
	var k: float = main._cs()
	c.draw_set_transform(at + Vector2(0, -1), 0.0, Vector2(k, 0.34 * k))
	for i in 3:
		c.draw_circle(Vector2.ZERO, 11.0 - 2.6 * i, Color(0.04, 0.05, 0.14, 0.11), true, -1.0, true)
	var wag := sin(t * 26.0) * 0.5 if f == 16 and fposmod(t, 4.0) > 3.0 and not main.fx_off else 0.0
	picture(c, str(e["cat"]), f, at + Vector2(wag, 0), SIZE * k, left, Color.WHITE)

func picture(c: CanvasItem, who: String, f: int, at: Vector2, size: float, left: bool, tint: Color) -> void:
	c.draw_set_transform(at, 0.0, Vector2(-1.0 if left else 1.0, 1.0))
	c.draw_texture_rect_region(main._img("cats/%s.png" % who), Rect2(-size / 2.0, -size * FEET, size, size), Rect2(f % 6 * CELL, f / 6 * CELL, CELL, CELL), tint)
	c.draw_set_transform(Vector2.ZERO)

# Which picture, t seconds into whatever it is doing.
func frame(does: String, t: float, near: bool, met: bool) -> int:
	match does:
		"yell":
			var y := fposmod(t, 4.2)
			return 2 if y < 0.6 or (y > 1.0 and y < 1.35) or met else 0
		"roll":
			if not near:
				return 7 if fposmod(t, 14.0) < 8.0 else 8
			return [7, 9, 10, 9, 10, 9, 7, 7][int(t / 0.55) % 8]
		"spin":
			var s := fposmod(t, 6.0)
			if met or s > 2.6:
				return 0 if s < 4.4 else 16
			return 12 + int(s / 0.12) % 4
		"paw":
			var p := fposmod(t, 5.0)
			return 11 if p < 0.35 or (p > 0.7 and p < 1.05) else (17 if near else 1)
		"crouch":
			return 17 if met else 16
	return 17 if near else (0 if fposmod(t, 7.0) < 5.0 else 1)

# What a cat says when spoken to. Once it knows you, it purrs; Margot has more to say first.
func greet(who: String, knows_you: bool) -> void:
	if who == "margot":
		main._sfx("cat_yell", -21.0)
	else:
		main._sfx("cat_purr" if knows_you else "cat_mrrp", -14.0 if knows_you else -20.0)

func nodes() -> Dictionary:
	var n := { }
	# a spot: the first time, then what is said from then on, in turn
	_spot(n, "chip", "campus", [["sys", "A tabby with light brown spots, on the grass. She sees you looking, and goes over sideways like a sack of flour. The tag says CHIP. There's nothing else on it. She looks as if she thinks that's plenty."],
		["sys", "You make a fuss of Chip. She rolls to the left. She rolls to the right. She has no bones at all. Behind you, somebody clears a very small throat."]],
		[["sys", "Chip shows you the other side, in case you'd missed it."], ["sys", "She rolls clean over your boot and out the far end, and looks round for the applause."]])
	_spot(n, "ash", "campus", [["sys", "A blue-grey cat has come and sat down exactly between you and Chip. He isn't cross. He only thinks that there's been a mistake. His tag says ASH."],
		["sys", "You make a fuss of Ash. The mistake has been put right."]],
		[["sys", "Ash allows it. If you so much as look at Chip, he puts a paw on your boot."], ["sys", "Ash turns round once, so that nobody has to go without the other side of him."]])
	_spot(n, "alice", "dorm", [["sys", "There were three pens on your desk. There are two, and a black cat, who's down here with the other one. She looks at you, and she puts a paw on it."],
		["sys", "It goes under the bed. Her tag says ALICE. Somebody has scratched NO under it. She doesn't seem to have taken that as advice."]],
		[["sys", "You put the pen back. Alice waits, politely, until you've finished. Then there are two pens on the desk."], ["sys", "You find the pen. It's in your shoe. Alice is looking the other way, with great interest, at nothing."]])
	_spot(n, "margot", "refectory", [["sys", "A tuxedo cat is sitting in front of the counter, addressing the kitchen. She's been at it for some time. Her tag says MARGOT."],
		["sys", "You ask her what the matter is. She tells you. She tells you all of it. The matter is lunch, and it was four minutes ago."]],
		[["sys", "MARGOT. The whole refectory hears her. The whole refectory's used to it."], ["sys", "You say 'I know' to Margot. She says that you don't know. You say that you do, a bit. This could go on."]])
	_spot(n, "magnus", "library", [["sys", "A Siamese cat is going round and round, very fast, after something long and brown that's always just ahead of him. It's his. He stops. He's forgotten which way up the library goes."],
		["sys", "His tag says MAGNUS. He looks at the ribbon in your book. He looks at it in a way that makes you hold on to the book."]],
		[["sys", "Magnus has nearly got it this time. He says that every time."], ["sys", "You undo a bootlace, and draw it slowly over the floor. For a minute and a half, you're the most important person in the Outreach Service."]])
	_spot(n, "alice", "ship", [["sys", "There's a black cat in with the cargo. She wasn't there at the checks. She's got one paw against a crate marked FRAGILE, and she's thinking about the word."],
		["quill", "That's Alice, Ambassador. She isn't on the manifest. I've put her on it twice, and both times I've found the manifest on the floor."]],
		[["sys", "Alice moves a small bolt four inches to the left, and then off the edge. You both listen to where it goes."], ["quill", "I'm missing a number nine spanner, a glove, and the lid of something. I've not accused anybody. I've only looked at her while I said it."]])
	_spot(n, "chip", "wgarden", [["sys", "The tabby from the campus lawn is lying in the lamplight between the planters, a very long way from any lawn. She sees you, and falls over."],
		["quill", "I've gone through the airlock log, and then I've gone through the airlock. I don't know how they do it. There's one more bowl out in the morning than I've put down."]],
		[["sys", "Chip rolls under the fern, and out again wearing some of it."], ["sys", "You rub Chip's chin. She melts, by degrees, into the shape of the floor."]])
	_spot(n, "ash", "wgarden", [["sys", "You hadn't seen Ash. That was the trouble, from where he was sitting. He comes over, and he leans on your leg with his entire weight."],
		["quill", "He was in the helm chair when we came out of the last jump. I explained about the chair. He explained about it back."]],
		[["sys", "Ash gets the good spot, behind the left ear. He checks that Chip can see."], ["sys", "Ash sits on your foot. It's his foot now."]])
	_spot(n, "margot", "wgalley", [["sys", "Margot is under the jars, telling them something. It has a beginning, and a middle, and she's very sure of the end of it."],
		["quill", "I've learned a little of it, Ambassador. That one's 'now'. That one's 'now' as well. I'm fairly certain that the long one's 'now', with feeling."]],
		[["sys", "MARGOT. A spoon hums on its hook."], ["quill", "I did try telling her that she'd eaten. She asked to see it in writing."]])
	_spot(n, "magnus", "wobs", [["sys", "Magnus has found the cord on the brass telescope, and then he's found his tail. He can't have both. It's a wonderful evening, and it's tearing him in two."],
		["quill", "He watched a comet for an hour last night. It had a tail. I had to close the blind in the end, for the sake of the glass."]],
		[["sys", "Magnus sits quite still, like a cat in a painting. His tail twitches. Well, he's only a cat."], ["sys", "You wiggle a finger along the floor. Magnus knows perfectly well that it's a finger. He goes for it anyway, out of respect."]])
	_spot(n, "alice", "cquart", [["sys", "Alice is sitting by the bed, with nothing near her at all. There are four tidy guests' slippers, and one of them's wet."],
		["sys", "You left her aboard the ship. The ship's locked. She blinks at you, slowly, with both of her gold eyes, and it's as near as you'll get to a statement."]],
		[["sys", "Alice walks along the back of the shelf, touching every ornament once. She's only counting them. She's only counting them."], ["sys", "Something falls over in the next room. Alice is right here. She looks as surprised as you do. She looks rather impressed."]])
	_spot(n, "ash", "cobs", [["sys", "Ash is sitting on the table, because it's in the middle of the room. Behind him there's a window with about nine thousand stars in it. He'd like you to notice what's in front of them."],
		["sys", "You tell him that he's the best thing in it. He'd thought so. He's glad that it's been said."]],
		[["sys", "Two dock officers have stopped to look at the view. Ash moves a little to the left, to help them."], ["sys", "Ash lets you scratch his chin, and gives the stars a look over your shoulder."]])
	_spot(n, "magnus", "vcorr", [["sys", "There's a price ticket hanging off that bench, on a long gold string. Magnus is as flat as a rug, three feet away. Only the end of his tail is giving him up."],
		["quill", "I've had a look at the ticket, Ambassador. The string's extra. I think we ought to go and be somewhere else, and take him with us."]],
		[["sys", "He wiggles. He's going to do it. He's going to... he's seen his own tail."], ["sys", "The ticket sways a little, in no wind. 'Magnus,' you say. He's never heard the name before in his life."]])
	_spot(n, "chip", "weekend_green", [["sys", "Chip is on the grass, upside down. She's found a whole town with nothing to do all day but be kind to her, and she can't see why anybody would live anywhere else."],
		["quill", "Four of them have asked me what she's for. I said that I didn't think she was for anything. They were ever so pleased."]],
		[["sys", "Chip rolls down the slope, and gets to the bottom, and seems to think that it was the slope's idea."], ["sys", "You rub her tummy. It's a trap, with some cats. It's only a tummy, with Chip."]])
	# all five of them met, wherever it happened
	n["ct_five"] = { "who": "sys", "set": ["j:rv_r_cats"], "t": "That's all five of them, now. You've met Ash, and Margot, and Magnus, and Chip, and Alice. You write it in the log, under Other Business, where the important things go.", "to": "" }
	return n

const ALL := "ct_ash & ct_margot & ct_magnus & ct_chip & ct_alice & !rv_r_cats"

func _spot(n: Dictionary, who: String, m: String, first: Array, later: Array) -> void:
	var id := "ct_%s_%s" % [who, m]
	var b := []
	for i in later.size():
		n["%s_l%d" % [id, i]] = { "who": later[i][0], "t": later[i][1], "to": "ct_end", "cat": who, "purr": true }
	for i in first.size():
		n["%s_f%d" % [id, i]] = { "who": first[i][0], "t": first[i][1], "to": "%s_f%d" % [id, i + 1] if i + 1 < first.size() else "ct_end", "cat": who if i == 0 else "" }
	n[id + "_f0"]["set"] = ["ct_" + who, id]
	b.append(["!" + id, id + "_f0"])
	b.append([id + "_two", id + "_two1"])
	b.append(["", id + "_two0"])
	n[id + "_two0"] = { "set": [id + "_two"], "branch": [["", id + "_l0"]] }
	n[id + "_two1"] = { "set": [id + "_two=0"], "branch": [["", id + "_l1"]] }
	n[id] = { "branch": b }
	n["ct_end"] = { "branch": [[ALL, "ct_five"], ["", ""]] }

func journal() -> Dictionary:
	return { "rv_r_cats": { "cat": "Records", "world": "The Wren", "title": "Other business", "text": "Five cats, no fixed post. Ash, who would like it noted that he's first. Margot, who has notes. Magnus, who has nearly caught it. Chip, who has fallen over. Alice, who knows where the other pen is. Nobody assigned them, nobody has ever seen one board, and no ship in the Service has the right number of bowls." } }

# One of them, a different one each time, sits on the balustrade of the title screen.
var guest := ""

func on_the_wall(c: CanvasItem, t: float, cam: Vector2, tint: Color) -> void:
	if guest == "":
		guest = NAMES.keys().pick_random()
	var does: String = { "margot": "yell", "alice": "paw", "chip": "sit", "magnus": "sit", "ash": "sit" }[guest]
	picture(c, guest, frame(does, t, false, false), Vector2(204, 338) + cam * Vector2(168, 105), 37.0, false, tint)
