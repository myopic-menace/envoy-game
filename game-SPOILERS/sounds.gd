extends RefCounted

# What a place sounds like when nobody is talking: one long quiet recording that goes
# round (audio/amb_*.ogg), and small sounds that happen in it now and then, somewhere off
# to one side (audio/far_*.wav). How they were made: art/results/place-sounds-SPOILERS.

const BED := {
	"campus": "air", "dorm": "room", "refectory": "crowd", "library": "room", "greenhouse": "room", "hall": "room", "sim": "hum",
	"ante": "room", "afloor": "crowd", "hearing": "room", "aclass": "room", "avault": "room", "home": "room",
	"lume": "water", "r_sedge": "water", "tide": "water", "maren_home": "water", "boatshop": "water", "nursery": "water",
	"measures": "room", "archive": "room", "weir": "water", "elder": "fire", "chamber": "water",
	"lowtide": "sea", "r_oum": "sea", "keeper": "room", "school": "room", "weaver": "room", "dabhome": "room", "saltshed": "sea", "oldshore": "sea",
	"anvil": "lava", "r_kiln": "lava", "glass": "lava", "foundry": "lava", "refuge": "fire", "memhall": "room", "buried": "room",
	"halcyon": "sea", "r_halcyon": "sea", "ahome": "sea", "hschool": "sea", "loft": "sea", "hoffice": "sea", "dome": "room",
	"deep": "deep", "bell": "deep", "kelpcath": "deep", "choirhall": "deep",
	"fair": "crowd", "r_gala": "crowd", "arena": "crowd", "parlour": "crowd", "kitchen": "fire", "burrows": "wind", "burrowhall": "crowd",
	"fern": "night", "r_verdance": "night", "wild": "night", "hide": "night", "canopy": "night", "comms": "hum", "vtent": "night",
	"brink": "wind", "bcommon": "fire", "binf": "wind", "ecanteen": "crowd", "quiet": "room", "vault1": "deep", "vault2": "deep",
	"cmarket": "crowd", "vmarket": "crowd", "vauct": "crowd", "dmarket": "crowd", "dbar": "crowd", "cobs": "room", "wobs": "room",
	"tessera": "air", "theart": "deep", "weekend_green": "air", "weekend_parlour": "room",
	"clinker_plain": "wind", "clinker_hollow": "room", "clinker_field": "room",
}

const FAR := {
	"campus": ["bird_a", "bird_b", "bird_a"], "greenhouse": ["drip", "drip", "creak"], "library": ["creak"], "refectory": ["crockery"], "home": ["crockery", "creak"],
	"lume": ["frog", "bird_c", "creak"], "r_sedge": ["frog", "bird_c"], "tide": ["creak", "drip"], "maren_home": ["creak"], "boatshop": ["creak"], "nursery": ["creak"],
	"hathe": ["bird_c", "drip"], "source": ["bird_c", "drip"], "weir": ["drip", "clank", "drip"], "chamber": ["drip"], "elder": ["creak"],
	"lowtide": ["bubbles", "chime", "creak"], "r_oum": ["bubbles", "creak"], "saltshed": ["creak"], "oldshore": ["drip"],
	"anvil": ["clank", "steam"], "r_kiln": ["clank", "steam"], "glass": ["ice"], "foundry": ["clank", "steam", "clank"],
	"halcyon": ["gull", "creak", "bell_far", "gull"], "r_halcyon": ["gull", "bell_far"], "ahome": ["creak"], "hschool": ["creak", "gull"], "loft": ["creak", "gull"], "hoffice": ["creak", "bell_far"],
	"deep": ["bubbles"], "bell": ["bubbles", "creak"], "kelpcath": ["bubbles"],
	"fair": ["chime", "crockery"], "r_gala": ["chime"], "parlour": ["crockery"], "kitchen": ["crockery"], "garage": ["clank"], "burrows": ["chirr", "chime"], "burrowhall": ["crockery"], "workshop": ["clank"],
	"fern": ["frog", "chirr", "bird_c"], "r_verdance": ["frog", "chirr"], "wild": ["frog", "chirr", "bird_c", "drip"], "hide": ["frog", "chirr"], "canopy": ["bird_c", "chirr", "creak"],
	"brink": ["ice", "ice", "creak"], "bcommon": ["crockery", "creak"], "binf": ["creak"], "ecanteen": ["crockery", "clank"], "ember": ["blip"], "tycho": ["blip"], "relay": ["blip"], "comms": ["blip"],
	"cdock": ["clank", "steam"], "vdock": ["clank", "steam"], "ddock": ["clank", "steam", "clank"], "dcorr": ["steam", "clank"], "ccorr": ["blip"], "vcorr": ["blip"],
	"cmarket": ["crockery"], "dmarket": ["clank"], "dbar": ["crockery"],
	"ship": ["blip"], "sim": ["blip"], "barge": ["blip"], "wgarden": ["drip"], "wgalley": ["crockery", "steam"],
	"tessera": ["chime"], "weekend_green": ["chime", "creak"], "weekend_works": ["clank", "steam", "clank"],
	"went_lead": ["creak", "clank"], "went_table": ["crockery", "creak"], "went_tail": ["creak"], "reach_lock": ["steam"], "reach_round": ["blip"],
	"clinker_plain": ["ice"], "clinker_hollow": ["chime", "ice"],
}
# Seconds between one small sound and the next, at least and at most.
const GAP := Vector2(9.0, 24.0)

var main
var out: AudioStreamPlayer2D
var wait := 6.0
var last := ""
var here := ""

func setup(m) -> void:
	main = m
	out = AudioStreamPlayer2D.new()
	# Off to one side, but no quieter for it.
	out.attenuation = 0.0001
	out.max_distance = 100000.0
	out.panning_strength = 1.6
	main.add_child(out)

func bed(map: String, otherwise: String) -> String:
	return "amb_" + BED[map] if BED.has(map) else otherwise

func tick(d: float, on: bool, db: float) -> void:
	if here != main.map_id:
		here = main.map_id
		wait = randf_range(4.0, 11.0)
		out.stop()
	if not on or not FAR.has(here):
		return
	wait -= d
	if wait > 0.0 or out.playing:
		return
	wait = randf_range(GAP.x, GAP.y)
	var from: Array = FAR[here].filter(func(n): return n != last)
	last = (from if not from.is_empty() else FAR[here]).pick_random()
	var s = main._stream("far_" + last, "wav")
	if s == null:
		return
	out.stream = s
	out.position = Vector2(320.0 + [-1.0, 1.0].pick_random() * randf_range(90.0, 460.0), 200.0)
	out.pitch_scale = randf_range(0.92, 1.08)
	out.volume_db = db - randf_range(0.0, 6.0)
	out.play()
