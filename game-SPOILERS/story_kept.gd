extends RefCounted
# What becomes of the six big worlds, for the last page of the story, and of the things
# that the Ambassador said out loud at the beginning of it. One line for each, in a word
# or two that only makes sense if you were there.

const CARD := 330 # as many letters as sit comfortably on one card

const SEDGE := {
	"dry": "On Sedge the reservoir stands a hand's breadth higher than it did. In Lume there's one house with nobody in it, and then there are two.",
	"flood": "On Sedge some very small new voices are already interrupting everyone. Up on the terraces somebody is cutting numbers into a stone, and taking care over each of them.",
	"machine": "On Sedge the river came on the day that it was due. Two cities went down to look at it, and stood a good way apart.",
	"joint": "On Sedge one Korr and one Ilu read the same pole at dawn. They disagree by a quarter of an inch, and they're both delighted.",
	"shared": "On Sedge they've quarrelled over half a gate every morning since you left. Not one of them has missed a morning.",
	"meridian": "On Sedge the river came on the day that it was paid for. A clerk walked down to the bank, and ticked it off.",
}
const OUM := {
	"hood": "In Lowtide the lamps are lit at dusk, under their hoods, and out past the last bench it's properly dark. If you stand in the right place you can hear the lesson and the song both at once.",
	"own": "In Lowtide the council's still sitting about the hoods. They were finished long ago. It's only that everybody's enjoying it so much.",
	"hood_half": "In Lowtide some of the lamps have hoods on, and some of them haven't, and nobody will say whose are whose.",
	"dark": "In Lowtide the pool's bright again. There's a quarter of an hour of lessons each evening, and eleven readers, who are getting very quick.",
	"gift": "In Lowtide something from Earth hums at the edge of the water. Somebody goes out every night to listen to it, in case it stops.",
	"wrong": "In Lowtide they did just what you told them to. Lately somebody has hung a cloth over one of the lamps, to see.",
	"kesh": "In Lowtide half the village has a filter, and a bill for it. The other half walks to the far pool, and says it's for the exercise.",
}
const HALCYON := {
	"duet": "On Halcyon a very old woman goes down to the dock at dusk, and is rude about everybody else's singing, and stays until the end.",
	"bridge": "On Halcyon there are children who talk in their sleep in a language that nobody ever taught them. Their parents have started to answer.",
	"asked": "On Halcyon nothing sings. But somebody goes down to the ladder every evening at dusk, and says good night to it, in case it's listening.",
	"silence": "On Halcyon there are twelve grey buoys in a ring, and every child comes straight home. The old harps have been taken down, since they only gather dust.",
}
const GALA := {
	"rules": "On Gala every ticket booth has a window at the height of your knee. The tall have been seen to kneel down and use them. They say that it's quicker.",
	"own": "On Gala a Nim called Tik has been stopped in the lane by strangers who'd like to shake hands. It takes them a moment to work out how.",
	"champion": "On Gala they've hung your picture in the burrow hall. They had to take the lamp down to make room for your head.",
	"lease": "On Gala there's a tally on the wall of the burrow hall. It has ninety-eight marks to go, and some hundreds of days. The children are taught to subtract from it.",
	"lost": "On Gala every little door has a number over it, in blue. Underneath, where you'd have to be quite small to see, every one of them still has a name.",
}
const VERDANCE := {
	"recognised": "On Verdance somebody knocked at the window of the mess, and somebody inside got up and knocked back.",
	"shaky": "On Verdance nobody in the camp carries a torch any longer. They sit in the dark, and wait to be shown something. They've got rather good at it.",
	"stay": "On Verdance the sign says 'Undetermined'. Underneath it somebody has been leaving flowers, and the camp swears it isn't them.",
	"cleared": "On Verdance, in the middle of a field of red earth, there's one tree, and a heap of stones. Every morning there's one more.",
}
const KILN := {
	"names": "On Kiln a class of children has been reading a field aloud, a row each morning. They're not halfway. They've asked to go on through the holidays.",
	"reading": "On Kiln a man who had shouted 'forgery' in the square walked north by himself one night, with a loaf. He hasn't said why. He has been twice since.",
	"alone": "On Kiln there's a kind house with good blankets, and an old woman in it who sits with her back to the window. She has asked for her beads. They're looking into it.",
	"year": "On Kiln the Speaker has worn a path to the east cliff. It's wide enough for two now.",
	"assembly": "On Kiln a letter from Earth has been framed, and hung up in the hall, as an insult. It's a long letter. Now and then somebody stops and reads it.",
	"exodus": "Somewhere under an open sky a girl called Luma is teaching the word for 'star' to people who are three times her age.",
	"sealed": "On Kiln there's a foundry, with a fence, and a small pile of beads beside it. They're cleared away on Fridays. There's always a pile on Saturday.",
}

static func _pick(d: Dictionary, k: String, other: String) -> String:
	return str(d.get(k, d[other]))

static func hid(s: Dictionary) -> bool:
	return s.get("src_back", false) and str(s.get("reg", "")) == "none" and str(s.get("sedge", "")) in ["dry", "flood"]

static func _line(w: String, s: Dictionary) -> Array:
	var o := str(s.get(w, ""))
	match w:
		"sedge":
			if hid(s):
				return ["Under the snow on Sedge a light goes dim, and steadies, and goes dim. Down in the valley two cities are still wondering what became of their river. One person could have told them.", "sedge_source_c"]
			return [_pick(SEDGE, "joint" if o == "shared" and s.get("sedge_joint", false) else o, "meridian"), "sedge_shared" if o == "shared" else ("sedge_" + o if o in ["dry", "flood"] else "sedge_weir")]
		"oum":
			return [_pick(OUM, o, "kesh"), "woven_light" if o in ["hood", "own"] else ("far_pool" if o == "dark" else "lowtide_night")]
		"halcyon":
			var asked: bool = o == "silence" and str(s.get("h_silence", "")) == "asked"
			return [_pick(HALCYON, "asked" if asked else o, "silence"), "silence_asked" if asked else str({ "duet": "duet", "bridge": "bridge_children" }.get(o, "silence"))]
		"gala":
			return [_pick(GALA, o, "lost"), "ribbons" if o in ["rules", "own"] else ("canyon_doors" if o in ["lost", "lease"] else "burrow_at_night")]
		"verdance":
			return [_pick(VERDANCE, "shaky" if o == "recognised" and s.get("vd_shaky", false) else o, "cleared"), str({ "recognised": "recognised", "stay": "the_garden" }.get(o, "cleared"))]
	return [_pick(KILN, o, "sealed"), "the_names" if o == "names" else ("glass_field" if o in ["reading", "year"] else "sealed")]

# The worlds, two to a card, and then the two things that were promised out loud.
static func cards(s: Dictionary) -> Array:
	var out := []
	var held := 0
	for w in ["sedge", "oum", "kiln", "halcyon", "gala", "verdance"]:
		if not s.get(w + "_done", false):
			continue
		var b := _line(w, s)
		if held == 1 and str(out[-1][1]).length() + str(b[0]).length() < CARD:
			out[-1][1] += " " + str(b[0])
			held = 2
		else:
			out.append(["sys", b[0], b[1]])
			held = 1
	if s.get("ea_over_own", false):
		out.append(["sys", "On Earth Assessor Lindqvist has closed your file. There's a slip of paper clipped inside the cover, where nobody would think of looking for a joke. 'For the avoidance of doubt: I would have signed it.'", "homecoming"])
	match str(s.get("oath", "")):
		"listen":
			out.append(["quill", "You swore to listen before you spoke. I timed it, all year. To begin with it was four seconds. It's a good deal longer now. I've started bringing something to read.", "quill_alcove"])
		"harm":
			out.append(["quill", "You swore to leave no one worse for having met you, and I said that you'd break it, and that the useful question was what you'd do the morning after. I've had a year of mornings to watch. I'd like to withdraw the word 'useful'. I ought to have said 'kind'.", "quill_alcove"])
		"free":
			out.append(["quill", "You swore to leave them freer. I said I'd mention it again, so I'm mentioning it. 'Be sure it's their idea of free, and not yours in their clothes.' I watched you stop and check, more than once, when you thought that nobody was looking. I was looking. It's most of what I do.", "quill_alcove"])
	return out

# The map of the stars says something a little different as the lights go out.
const BIG := ["sedge", "oum", "kiln", "halcyon", "gala", "verdance"]
# After one of these, Quill mentions something lighter, once.
const HEAVY := ["kiln", "verdance", "earth"]

static func star_big(s: Dictionary) -> String:
	var left := 0
	for w in BIG:
		if not s.get(w + "_done", false) and (w != "verdance" or int(s.get("worlds", 0)) >= 2):
			left += 1
	if s.get("tessera_done", false):
		return "The star map. There's nothing on it that has to be done. " + ("A few of the lights are still lit, all the same, and it isn't late." if left > 0 else "It's only a map of places where they know your name.")
	if s.get("earth_done", false):
		return "The star map. The vote is over, and nobody has told the lights. They're still lit." if left > 0 else "The star map. Every light that you were sent to is steady. There's one place on it with no light at all."
	match left:
		0:
			return _all_answered(s)
		1:
			return "The star map. One of the great requests is still pulsing. It seems to do it more quietly than when it had company."
		2:
			return "The star map. Two of the great requests are still pulsing, a little out of step with each other."
		3:
			return "The star map. Three great requests to go. You've begun to know the way by the gaps."
	return "The star map. The lights pulse patiently." if int(s.get("worlds", 0)) == 0 else "The star map. One of the lights is steady now, and the others have closed up round it." if left >= 5 or int(s.get("worlds", 0)) == 1 else "The star map. Two of the lights are steady now. The others go on pulsing, and not one of them is in time."

# With nothing left to answer, it's said once, and then a few other things are, one for each trip.
const ANSWERED := ["The star map. Every one of the great requests has been answered. It ought to look finished. It looks like a street in the evening, with people in.",
	"The star map. Nothing on it is pulsing. You find that you still look for it, the way you'd listen for a clock that somebody had stopped.",
	"The star map. Six steady lights, and all the little ones between. Quill has stopped offering you the list and just asks where you'd like to go.",
	"The star map. No great requests. Your finger goes to one of the lights, all the same, and rests there a moment before you choose."]
static func _all_answered(s: Dictionary) -> String:
	var trips := 0
	for k in s:
		if str(k).ends_with("_done") and s[k] is bool and s[k]:
			trips += 1
	if not s.has("star_full"):
		s["star_full"] = trips
	var since: int = trips - int(s["star_full"])
	return ANSWERED[0 if since <= 0 else 1 + (since - 1) % (ANSWERED.size() - 1)]

const SMALL := ["tycho", "brink", "ember", "quiet", "mags", "exchange", "concord", "reach", "weekend", "clinker", "harbour", "went"]
static func star_small(s: Dictionary) -> String:
	var n := 0
	for w in SMALL:
		if s.get(w + "_done", false):
			n += 1
	if n == 0:
		return "Smaller lights, nearer in. No great requests. Somebody who would like a visitor; somebody with a quarrel; somebody who says they need nothing."
	if n >= SMALL.size():
		return "The smaller lights, nearer in. You've called on every one of them. They're still lit. They've left them on for you."
	if n >= 7:
		return "The smaller lights, nearer in. There aren't many left that you couldn't put a face to."
	return ["The smaller lights, nearer in. Some of them have people under them, now, who'd ask after your mother.", "The smaller lights, nearer in. Nobody down there is in any danger. Somebody has probably put the kettle on.", "The smaller lights, nearer in. None of them would mind if you didn't come. That's generally how you can tell."][n % 3]
