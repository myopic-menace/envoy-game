extends RefCounted

# Going back to the seven older small places (Tycho, the Quiet Moon, Brink,
# Ember, Concord, the Exchange and Mags' Rest). story_after.gd runs the return
# visits and story_again.gd does the four newest places; this file is what is
# said at the rest. State: ro_* = said or done on one of these visits.

const WORLDS := ["tycho", "brink", "ember", "quiet", "mags", "exchange", "concord"]
const OPEN := { "tycho": "tycho_done", "brink": "brink_done", "ember": "ember_done", "quiet": "quiet_done", "mags": "mags_done", "exchange": "exchange_done", "concord": "concord_done" }
const NAMES := { "tycho": "Tycho Relay", "brink": "Brink", "ember": "Ember Dock", "quiet": "The Quiet Moon", "mags": "Mags' Rest", "exchange": "The Meridian Exchange", "concord": "Concord Station" }

const MAPS := {
	"tycho": ["tycho", "relay"],
	"quiet": ["quiet", "vault1", "vault2"],
	"brink": ["brink", "bcommon", "binf"],
	"ember": ["ember", "eoffice", "ecanteen"],
	"concord": ["cdock", "ccorr", "cmarket", "coffice", "cquart", "cobs"],
	"exchange": ["vdock", "vcorr", "vmarket", "voffice", "vquart", "vauct"],
	"mags": ["ddock", "dcorr", "dmarket", "doffice", "dquart", "dbar"],
}

# What is said there now. Anything not named here says what it always did.
const ENT := {
	"relay:halima": ["ro_ha", ""], "relay:slips": ["ro_slips", ""], "relay:earth": ["ro_earth", ""], "relay:console": ["ro_console", ""], "relay:knit": ["ro_knitting", ""],
	"tycho:marker": ["ro_marker", ""], "tycho:rover": ["ro_rover", ""],
	"vault1:niches": ["ro_niches", ""], "vault1:niches2": ["ro_niches", ""], "vault2:seventh": ["ro_sev", ""],
	"bcommon:tobias": ["ro_to", ""], "bcommon:sol": ["ro_so", ""], "bcommon:books": ["ro_books", ""], "bcommon:school": ["ro_school", ""],
	"binf:ravi": ["ro_ra", ""], "binf:cabinet": ["ro_cabinet", ""], "binf:ledger": ["ro_ledger", ""],
	"brink:astrid": ["ro_as", ""], "brink:home": ["ro_home", ""], "brink:green": ["ro_green", ""],
	"eoffice:dolores": ["ro_do", ""], "eoffice:darts": ["ro_dart_go", ""], "eoffice:map": ["ro_emap", ""],
	"ecanteen:lune": ["ro_lu", ""], "ecanteen:kwame": ["ro_kw", ""], "ember:miner": ["ro_miner", ""], "ember:hopper": ["ro_hopper", ""],
	"ecanteen:gerald": ["", "!weekend_done & !reach==tow"], "cdock:lunch": ["", "!weekend_done & !reach==tow"], "ddock:mag": ["", "!weekend_done & !reach==tow"],
	"cdock:petrov": ["ro_pe", ""], "coffice:osei": ["ro_os", ""], "cmarket:anouk": ["ro_an", ""], "cobs:thessaly": ["ro_th", ""], "cobs:view": ["ro_view", ""], "ccorr:blue": ["ro_blue", ""],
	"vdock:ilve": ["ro_il", ""], "voffice:maris": ["ro_mm", ""], "vmarket:kesh": ["ro_ke", ""], "vauct:lectern": ["ro_lectern", ""], "vcorr:bench": ["ro_bench", ""],
	"doffice:mags": ["ro_mg", ""], "ddock:tumm": ["ro_tu", ""], "ddock:crates": ["ro_crates", ""], "dcorr:flea": ["ro_fl", ""], "dcorr:tomato": ["ro_tomato", ""],
	"dmarket:otti": ["ro_ot", ""], "dbar:wynn": ["ro_wy", ""], "dbar:stage": ["ro_stage", ""], "dquart:bunks": ["ro_bunks", ""],
}

const GO := {
	"tycho": ["Tycho Relay. Two days. I've wiped my casing already. I thought that I'd get it done before I was tempted not to.", "tycho_earthrise"],
	"quiet": ["The moon with no name. Eleven days. I've told Noor this time, Ambassador. I told her when it was too late for her to come. I'm not proud of it.", "quiet_moon_vault"],
	"brink": ["Brink. Four days. There's been no message. I find that with Brink one has to look at who isn't saying what.", "brink_aurora"],
	"ember": ["Ember Dock. Five days. I have looked for a sense of humour again. I believe that I may have had one the whole time, and filed it under 'faults'.", "ember_dock"],
	"concord": ["Concord Station. Three days. I'm told that there's a blue ship in the second-best berth, and that nobody aboard it has said what they're waiting for.", "station_coalition"],
	"exchange": ["The Meridian Exchange. Six days. Nothing's being sold that we want, Ambassador. I thought that it might make a pleasant change to go and not want it.", "station_varr"],
	"mags": ["Mags' Rest. Two days, and nobody's running out of air. I looked twice. We might even arrive slowly.", "station_drifter"],
}
const HATCH := {
	"tycho": "The boarding hatch. Suit sealed. Outside: no air, no sound, and Earth. Somebody has put a second mat down.",
	"quiet": "The boarding hatch. Suit sealed. Outside, the only sound there has ever been was you.",
	"brink": "The boarding hatch. Suit sealed. It's two hundred below, and there's a small person on the edge of the landing field, waving with both arms.",
	"ember": "The boarding hatch. Suit sealed. On the suit radio there's a harmonica. It's a different tune. It isn't going any better.",
	"concord": "The boarding hatch. Station air: clean, warm, faintly of basil. A clipboard is already waiting at the yellow line.",
	"exchange": "The boarding hatch. Cool air, a ticking clock, and, very faintly, from the direction of the lift, someone saying 'Sold!' over and over in different voices.",
	"mags": "The boarding hatch. Oil, onions, tomatoes. Somebody's radio, somebody else's radio, and both of them, by some accident, on the same song.",
}
const WALK := {
	"tycho": ["Step outside.", "!warp:tycho,20,25.3,u"],
	"quiet": ["Step outside.", "!warp:quiet,20,27.3,u"],
	"brink": ["Step outside.", "!warp:brink,22,31.3,u"],
	"ember": ["Step outside.", "!warp:ember,22,31.3,u"],
	"concord": ["Step out onto the dock.", "!warp:cdock,12,6.8,d"],
	"exchange": ["Step out onto the dock.", "!warp:vdock,12,6.8,d"],
	"mags": ["Step out onto the dock.", "!warp:ddock,12,6.8,d"],
}

static func journal() -> Dictionary:
	return {
		"ro_r_unless": { "cat": "Records", "world": "The Quiet Moon", "title": "The worn word", "text": "At the end of the writing on the spiral wall there's one more word, rubbed away by a hand. 'We do not come, unless asked.' Whoever carved it stood there afterwards, for a very long time, and kept on touching the place." },
		"ro_r_radio": { "cat": "Records", "world": "Brink", "title": "What Brink heard", "text": "Sol's radio, the bigger aerial, and eleven minutes of wind in some trees. Nobody on Brink under thirty had ever heard it. Everybody over thirty had forgotten. It's played on Sundays now. They argue about what kind of tree it is." },
		"ro_r_darts": { "cat": "Records", "world": "Ember Dock", "title": "Nine darts", "text": "The rules at Ember: nine darts each, highest score wins, and the loser has to say something nice about the winner's shift. The all-time champion is a P. Petrov, who has never been there." },
		"ro_r_tray": { "cat": "Records", "world": "Varr Meridian", "title": "The tray", "text": "A Meridian game for two. Six things on a tray. One of you makes them into two heaps, and the other picks a heap. Children play it for sweets, and envoys for practice. You win it by paying attention to somebody else." },
	}

static func hint(s: Dictionary) -> String:
	match str(s.get("loc", "")):
		"r_tycho":
			if not s.get("ro_letter", false):
				return "The keeper's in the dome. I believe that there's post for you, Ambassador. I didn't read it. I only noticed how carefully it was being held."
			return "We've had tea. We might have some more. I don't think that there's a form to fill in for that."
		"r_quiet":
			if not s.get("qm_open", false):
				return "The door in the cliff. It wanted to be shown something, last time. It's worth turning out your pockets."
			if s.get("quiet", "") in ["unread", "shut"]:
				return "We never went all the way in. The long chamber, then the writing, then whatever comes after it. I'd go slowly."
			if s.get("ns3", false) and not s.get("ro_unless", false):
				return "Noor thinks there's one more word on that wall. I should like to go and look at where it isn't."
			return "Nothing here needs doing. The small round room, at the far end, is a good place to do it."
		"r_brink":
			if not s.get("ro_radio", false):
				return "The child in the long hall has finished the radio, Ambassador, or says so. I don't think you'll be allowed to look at anything else first."
			return "The welder's outside, by the greenhouse, and the founder's in the hall. I would ask each of them about the other."
		"r_ember":
			if not s.get("ro_darts", false):
				return "The foreman's office. There's a dartboard. I've read the injury log, and I shall be watching from behind the desk."
			return "I've minded the hopper. It's become something of a friend. The canteen's open, if you'd like to be told things."
		"r_concord":
			if not s.get("ro_tray", false):
				return "The observation lounge. The lift is at the south end of the corridor. She has a tray with her, and there isn't any tea on it. I'm agog."
			return "The dock officer has a new form, and is hoping that somebody will ask about it. I could tell by the angle of the clipboard."
		"r_exchange":
			if not s.get("ro_il", false):
				return "The clerk in the dock is having a very important day, Ambassador, and hasn't told anybody. I'd stop and ask."
			if not s.get("ro_sale", false):
				return "The auction room, by the lift. It starts when somebody comes. I'd be somebody."
			return "I've been round the lots on view. There's one marked 'robot, antique'. It's a toaster. I was relieved, and then I was rather offended."
		"r_mags":
			if not s.get("ro_wynn", false):
				return "The pilot's in the bar, down the ladder. She's got her coat on. She has had it on since we docked."
			if not s.get("ro_act", false):
				return "There's a chalkboard on the stage in the bar. 'Tonight: whoever turns up.' I looked round, Ambassador, and I'm afraid that it's us."
			return "There's stew. I'm told that one of us has to mend something first."
	return ""

# One line, in the shape the game wants it. Choices are [words, where, what it sets, when].
static func _p(n: Dictionary, id: String, who: String, t, to: String = "", ch: Array = [], sets: Array = [], bg: String = "") -> void:
	var d := { "who": who, "t": t }
	if not sets.is_empty():
		d["set"] = sets
	if bg != "":
		d["bg"] = bg
	if ch.is_empty():
		d["to"] = to
	else:
		var out := []
		for c in ch:
			var e := { "t": c[0], "to": c[1] }
			if c.size() > 2 and not c[2].is_empty():
				e["set"] = c[2]
			if c.size() > 3:
				e["if"] = c[3]
			out.append(e)
		d["ch"] = out
	n[id] = d

static func _b(n: Dictionary, id: String, rows: Array) -> void:
	n[id] = { "branch": rows }

static func nodes() -> Dictionary:
	var n := { }
	for w in WORLDS:
		_p(n, "rv_go_" + w, "quill", GO[w][0], "", [["Set the course.", "rv_arr_" + w], ["Not now.", ""]])
		_p(n, "rv_hatch_" + w, "sys", HATCH[w], "", [WALK[w], ["Stay aboard.", ""]])
	_tycho(n)
	_quiet(n)
	_brink(n)
	_ember(n)
	_concord(n)
	_exchange(n)
	_mags(n)
	_letters(n)
	return n

# ---------------------------------------------------------------- Tycho Relay

static func _tycho(n: Dictionary) -> void:
	_p(n, "rv_arr_tycho", "sys", "The grey plain, the black sky, and home hanging over it, much too bright. There are two sets of boot-prints by the dome. One is yours, from last time. Nothing here is ever going to smudge it.", "", [], ["loc=r_tycho", "rv_tycho"], "tycho_earthrise")
	_b(n, "ro_ha", [["ro_ha", "ro_ha_hub"], ["tycho==rule", "ro_ha_r"], ["tycho==told", "ro_ha_t"], ["tycho==taught", "ro_ha_b"], ["", "ro_ha_k"]])
	_p(n, "ro_ha_r", "halima", [
		"There you are. Boots on the mat. The box came. It's under the sink. They remembered to send it, and they forgot to send anybody to fetch me, and I haven't liked to bring it up.",
		"It works, your tick-box. I was sure that they'd all want it held. Nine in ten of them have ticked 'tell me at once'. I'd been lying awake for eleven years on behalf of people who'd sooner have known."], "ro_ha_hub", [], ["ro_ha"])
	_p(n, "ro_ha_t", "halima", [
		"There you are. Boots on the mat. They read every one of them, you know, all two hundred and fourteen. Then they wrote to ask if I'd stay on until they'd decided what they thought.",
		"That was some while ago. I believe they've settled on going on deciding. It suits everyone. I've planted more tea."], "ro_ha_hub", [], ["ro_ha"])
	_p(n, "ro_ha_b", "halima", [
		"There you are. Boots on the mat. The box is in. They meant me to go home, and I will, only I don't like to leave it. It's never been wrong yet. It's a good deal better at it than I was.",
		"Last week it held a letter for six days. I went and sat with it. I don't suppose that it minds. I just didn't care to think of it doing that by itself."], "ro_ha_hub", [], ["ro_ha"])
	_p(n, "ro_ha_k", "halima", [
		"There you are. Boots on the mat. It all goes straight through now, the minute it lands. I only stay to keep the kettle company.",
		"I've done one thing. I put a line at the bottom of the bad ones. 'There's a chair at Tycho.' That's all. Nine of them have written back to ask if it's true. Four have come and sat in it."], "ro_ha_hub", [], ["ro_ha"])
	_p(n, "ro_ha_hub", "halima", "Have the chair. I'll take the crate. I've been sitting in that chair for eleven years; I should like to see what I look at.", "", [
		["Is there anything for me?", "ro_let", [], "!ro_letter"],
		["Those forty gaps in the stars. I know who they are.", "ro_count_1", [], "went_done & !ro_count"],
		["How's the cello?", "ro_cello_1", ["ro_cello"], "kc2 & !ro_cello"],
		["Where's all the knitting gone?", "ro_kn_1", [], "!ro_knit"],
		["I only came by.", "ro_ha_bye"]])
	_p(n, "ro_ha_bye", "halima", "I know. That's the best sort. Mind the second mat; it slides.")
	# The letter, given the way that you asked for it.
	_b(n, "ro_let", [["msg_pref==all", "ro_let_a"], ["msg_pref==held", "ro_let_h"], ["", "ro_let_s"]])
	_p(n, "ro_let_a", "halima", "At once, you said. So I've been standing at that window since Tuesday, waiting for you to come into range. Here. It's still warm. That's only from my hand.", "ro_let_2")
	_p(n, "ro_let_h", "halima", "When the work's done, you said. Is it? ...No. I don't suppose that it ever is. But you're sitting down. I'll call that near enough. It's been behind the clock for nine days.", "ro_let_2")
	_p(n, "ro_let_s", "halima", "Whatever the sender asks, you said. Well, your mother has put: 'To be given when there's a chair.' There's a chair.", "ro_let_2")
	_b(n, "ro_let_2", [["earth_done & ea_met_mum", "ro_let_e"], ["", "ro_let_b"]])
	_p(n, "ro_let_b", "sys", [
		"'{name}. Your father has had his sling off. He was told to rest the arm, so he's built a wall. It isn't straight. He says that it was never meant to be. He has left a low place in it, for leaning on. It's about your height.'",
		"Something else slides out of the envelope: a slice of dried fruit, so thin that you can see the light through it. 'From the one he saved you. He cut it up, so that it would keep. This is the last. He's been very strict with the neighbours.'"], "ro_let_ch", [], ["ro_letter"])
	_p(n, "ro_let_e", "sys", [
		"'{name}. You left your scarf. Your father's wearing it. He says that it's to give you a reason to come back. I think he's cold. The wall is finished, and it isn't straight, and he goes out in the evenings to lean on it.'",
		"Something else slides out of the envelope: a slice of dried fruit, so thin that you can see the light through it. 'From the one he saved you. We meant to give it you when you were here. We were too busy looking at you.'"], "ro_let_ch", [], ["ro_letter"])
	_p(n, "ro_let_ch", "sys", "It hardly weighs anything. It has come a very long way to be about as big as your thumb.", "", [
		["Eat it.", "ro_let_eat", ["ro_slice=eaten"]],
		["Keep it.", "ro_let_keep", ["ro_slice=kept"]],
		["Cut it in two, and give Halima half.", "ro_let_half", ["ro_slice=shared"]]])
	_p(n, "ro_let_eat", "sys", "It tastes of a tree you've fallen out of. Then it's gone. Halima has found something extremely interesting to look at, out of the window.")
	_p(n, "ro_let_keep", "sys", "You fold it back into its paper. 'I'll see to a label,' says Quill. It thinks for a moment. 'I shan't put what it is. I'll put who it's from.'")
	_p(n, "ro_let_half", "halima", "Oh, I couldn't. ...Go on, then. ...Well. Eleven years of tinned pears. I'd forgotten that fruit has got OPINIONS.")
	# The Went go by.
	_p(n, "ro_count_1", "halima", "You never do. Eleven springs I've stood here, flashing a dish at them like a fool. Who are they?", "", [
		["They're called the Went. If they answered you, then you'd owe them.", "ro_count_2", ["ro_count"]],
		["I don't think that it's mine to say.", "ro_count_no", ["ro_count"]]])
	_p(n, "ro_count_2", "halima", "...So it wasn't rudeness. It was manners. All that time, they were being careful of me. And I thought that I was the only one out here lying awake over what was kind.", "ro_count_3")
	_b(n, "ro_count_3", [["wn_lit", "ro_count_4"], ["", "ro_count_5"]])
	_p(n, "ro_count_4", "quill", "You may find it a little different this spring, madam. There's a lamp now, in one window. Only the one. They had a long argument about it.", "ro_count_5")
	_p(n, "ro_count_5", "halima", "Then I shan't flash at them any more. I'll just leave the kitchen light on, with the blind up. Nobody could say that was FOR anyone.")
	_p(n, "ro_count_no", "halima", "No. You've gone the same shape as I used to go, over the switch. Then I won't ask. But they're people. You can tell me that much. ...Good. I thought that they were. They do keep in such a nice straight line.")
	_p(n, "ro_cello_1", "halima", "Dreadful. I can do one long note, and I can do it again. But I had the channel open last week, and somebody joined in. A mouth-organ, from out Ember way. He'd got one of the notes wrong. I moved mine over to match.")
	_p(n, "ro_kn_1", "halima", "Sold! A young man came through with a courier ship and took one look at my shelves. He said that he knew of a moon with thirty people on it, all of them freezing, who wouldn't be GIVEN anything. So I've charged them. A penny each. I had thirty pennies back, and a very stiff letter.", "ro_kn_2", [], ["ro_knit"])
	_p(n, "ro_kn_2", "halima", "And at the back of the shelf I found this. It's the other one, look. I must have made it the same night, and never noticed. ...They still won't fit anybody. But now they won't fit anybody PROPERLY.", "", [], ["ro_mitten"])
	_b(n, "ro_slips", [["ty_quill_letter", "ro_sl_done"], ["ty_slips", "ro_sl_ask"], ["", "ety_slips"]])
	_p(n, "ro_sl_done", "sys", "The wall of slips. By the window, under 'AMB. R. CASTELLAN', there's a second slip now, in very upright handwriting. 'Received. Read aloud. Thank you for writing. Q.'")
	_p(n, "ro_sl_ask", "quill", "It's still there, Ambassador, near the window. The one from the sister. We left it where it was, and I thought that was right. I've thought so every day since. I find that I'd like to hear it anyway.", "", [
		["Read it to Quill.", "ty_sl_read", ["ty_quill_letter"]],
		["Not today.", ""]])
	_p(n, "ro_console", "sys", "The relay console. One of the lights is yours, and it's steady. On the shelf below there's a grey box with a slot in the front. It has been given a knitted cover, with a hole left so that it can see out.")
	_b(n, "ro_knitting", [["ro_knit", "ro_kt_1"], ["", "ro_kt_0"]])
	_p(n, "ro_kt_0", "sys", "The shelves are bare. The labels are still there, one for each colour, and in the very last pigeonhole a pair of needles has started on something orange.")
	_p(n, "ro_kt_1", "sys", "The shelves are bare, except for thirty pennies in a jar. The jar has been labelled 'Brink: PAID IN FULL', and turned so that it can be read from the door.")
	_p(n, "ro_earth", "sys", "A round window, full of Earth. You cover it with one hand again. This time you leave the hand there a little longer, and think of a wall that isn't straight.")
	_p(n, "ro_marker", "sys", "The cairn, and the brass plaque. H. DIALLO, a date, and a dash. In the space that she cut for the second date somebody has set a small round pebble. It isn't fixed. It can come out again when it's wanted.")
	_p(n, "ro_rover", "sys", "The rover. The odometer reads forty-four kilometres. It was forty-one, for years. There's a folding chair strapped to the back, and a flask, and a second cup.")

# ---------------------------------------------------------------- The Quiet Moon

static func _quiet(n: Dictionary) -> void:
	_b(n, "rv_arr_quiet", [["quiet==shut & !qm_open", "ro_a_qs"], ["", "ro_a_q"]])
	_p(n, "ro_a_q", "sys", [
		"Black rock, and starlight. A line of boot-prints goes up to the cliff, and another comes back. They're yours. The edges haven't softened. Nothing here is ever going to soften them.",
		"There's a parcel on the console, from Noor. It's seventeen pages of instructions. The first one says: 'POINT THE LAMP LEFT.' The second one says: 'MORE LEFT.'"], "", [], ["loc=r_quiet", "rv_quiet"], "quiet_moon_vault")
	_p(n, "ro_a_qs", "sys", "Black rock, and starlight. A line of boot-prints goes up to the cliff, stops, and comes back. They're yours. The door hasn't opened. It doesn't look as if it had been expecting to.", "", [], ["loc=r_quiet", "rv_quiet"], "quiet_moon_vault")
	_p(n, "ro_niches", "sys", "Niches, row on row, each the size of a hand. Four hundred and twelve, and nothing in any of them.", "ro_niches_2")
	_p(n, "ro_niches_2", "quill", "I put 'empty' in the log last time. I've been back and changed it, Ambassador. One doesn't call a letterbox empty because the letters have gone. I've put 'delivered'.")
	_b(n, "ro_wall", [["!qm_read", "eqm_wall"], ["ro_unless", "ro_wall_3"], ["ns3", "ro_wall_1"], ["", "ro_wall_0"]])
	_p(n, "ro_wall_0", "sys", "'We tended too much. Now we listen. We do not come.' It hasn't changed its mind. At the end of the last line there's a patch where the stone is worn quite smooth. It's at about the height of a hand.")
	_p(n, "ro_wall_1", "sys", "'We do not come.' Noor thinks that there was one more word. You put your glove where it ought to be. The stone is smooth there, and dips. It isn't weather. There isn't any weather. Somebody stood here and touched it, over and over, as you'd touch a gatepost on your way out.", "ro_wall_2")
	_p(n, "ro_wall_2", "quill", "It's worn most on the second stroke, Ambassador, so I can tell what the stroke was. 'UNLESS ASKED.' ...They did leave us a bell to ring. And then I think that somebody stood here for years, with a hand on it, wondering if anyone was going to.", "", [], ["ro_unless", "j:ro_r_unless"])
	_p(n, "ro_wall_3", "sys", "'We do not come, unless asked.' You find that you've put your own hand on the smooth place. It's quite difficult not to.")
	_b(n, "ro_sev", [["ro_back", "ro_sev_bk"], ["quiet==took", "ro_sev_t"], ["quiet==left", "ro_sev_l"], ["", "eqm_seventh"]])
	_p(n, "ro_sev_t", "sys", "Seven pedestals, and nothing on any of them. In the dust on the last one there's a clean place, the size and shape of a leaf.", "", [
		["Put it back.", "ro_sev_p", ["quiet=left", "frag_quiet=0", "ro_back"], "frag_quiet & !ea_set & !tz_out==wait"],
		["Leave it as it is.", ""]])
	_p(n, "ro_sev_p", "sys", "It goes back as easily as it came away. The light in it wavers, and then stands up straight. There are two glove-prints in the dust now, one on each side, as if somebody had been holding it by the shoulders.", "ro_sev_p2")
	_p(n, "ro_sev_p2", "quill", "Logged. I had it under 'acquisitions'. I've had to begin a new heading, Ambassador, as there wasn't one that would do. I've called it 'second thoughts'. I have left plenty of room.")
	_p(n, "ro_sev_bk", "sys", "The seventh fragment, on its pedestal, lit. Two glove-prints in the dust, one on each side.", "", [["Sit for a while.", "ro_sit"], ["Leave it be.", ""]])
	_p(n, "ro_sev_l", "sys", "The seventh fragment, on its pedestal, lit. There's one glove-print beside it. It's still the newest thing on this moon.", "", [["Sit for a while.", "ro_sit"], ["Leave it be.", ""]])
	_p(n, "ro_sit", "sys", "You sit down on the floor, with your back against a pedestal, and put your lamp out. It isn't dark. There's one leaf of light, and no sound at all, and nobody anywhere who wants you for anything.", "ro_sit_2", [], ["ro_sat"])
	_p(n, "ro_sit_2", "quill", "...That was four hundred and twelve breaths, Ambassador. I wasn't counting. I only happened to be there.")

# ---------------------------------------------------------------- Brink

static func _brink(n: Dictionary) -> void:
	_b(n, "rv_arr_brink", [["brink==nothing", "ro_a_b0"], ["", "ro_a_b1"]])
	_p(n, "ro_a_b1", "sys", "Blue ice, the green aurora, and the yellow window. Somebody has swept the landing field, and put a ring of painted stones round it. It's exactly the size of the Wren. They must have measured the marks.", "", [], ["loc=r_brink", "rv_brink"], "brink_aurora")
	_p(n, "ro_a_b0", "sys", "Blue ice, the green aurora, and the yellow window. There's a pole at the edge of the landing field, with a shirt tied to it. It isn't a flag. It's so that somebody could find the place again, if they happened to be looking.", "", [], ["loc=r_brink", "rv_brink"], "brink_aurora")
	_b(n, "ro_to", [["ro_to", "ro_to_hub"], ["brink==trade", "ro_to_t"], ["brink==gift", "ro_to_g"], ["", "ro_to_n"]])
	_p(n, "ro_to_t", "tobias", "You again. I'll have you know that we've had a second order. FIVE HUNDRED plants. I've told them that they'll have to wait until the spring, like anybody else. I've never kept anyone waiting before. It's marvellous.", "ro_to_hub", [], ["ro_to"])
	_p(n, "ro_to_g", "tobias", "You. The pump's sound. I go and check it for an hour, on the first of every month. Nobody has told me that I can stop. ...I'm obliged to you. I shan't say what for, and I'd thank you not to ask.", "ro_to_hub", [], ["ro_to"])
	_p(n, "ro_to_n", "tobias", [
		"You came back. Nobody's ever done that. I had the whole speech ready for the next one, about how we need nothing, and it's no use on you. You've heard it.",
		"We had a bad winter. I said that we'd manage, and we managed. I'd not care to manage like that again. You might have argued with me a little. ...I'd have thrown you out. But you might have."], "ro_to_hub", [], ["ro_to"])
	_p(n, "ro_to_hub", "tobias", "Sit down. Mind the gears.", "", [
		["What did Astrid say, when she got home?", "ro_to_home", [], "bk_astrid==goes & !ro_as_go"],
		["There's a berth for Astrid on the next courier.", "ro_to_berth", ["bk_astrid=goes", "ro_as_go"], "!bk_astrid==goes"],
		["That's a very fine scarf.", "ro_to_scarf", ["ro_scarf"], "ro_knit & !ro_scarf"],
		["Did you hear the trees?", "ro_to_trees", [], "ro_radio"],
		["I'll look round.", ""]])
	_p(n, "ro_to_home", "tobias", "That I was wrong about trees. An hour and a half, she told me. Then she said that I was right to come here, and I'd got the reason wrong, and she went to bed. I've been sitting here ever since. I believe it's the best talk I've ever had with anyone.")
	_p(n, "ro_to_berth", "tobias", "...Is there. Well. The winter's done. I've run out of winter to say it with. She'll go, then. I shall do the welding myself. I'm terrible at it. She'll have to come back and put it right. That's the whole of my plan.")
	_p(n, "ro_to_scarf", "tobias", "A PENNY! For all that work! I wrote and told the woman that she was being robbed. She wrote back that she'd sold it me at a loss, to annoy me. ...I should very much like to meet her.")
	_p(n, "ro_to_trees", "tobias", "I'd got everything else by heart. The queues. The kindness. The menus. I've had thirty years to go over it. And I had clean forgotten that they TALK.")
	# Astrid.
	_b(n, "ro_as", [["ro_as_go", "ro_as_pack"], ["bk_astrid==goes & ro_as", "ro_as_hub"], ["bk_astrid==goes", "ro_as_h"], ["", "ro_as_s"]])
	_p(n, "ro_as_h", "astrid", "I stood under one. It was just THERE, next to a road, and nobody was looking at it. I said to a man, 'Whose is that?' and he said, 'Whose is what?' ...I had to go into a shop and pretend to look at hats.", "ro_as_hub", [], ["ro_as"])
	_p(n, "ro_as_hub", "astrid", "Ask me something. Everyone here's asked me everything twice.", "", [
		["Did you find out what he ran from?", "ro_as_ran"],
		["Why did you come back?", "ro_as_back"],
		["What's that you've got in with the beans?", "ro_as_oak", ["ro_oak"]],
		["Mind the arc.", ""]])
	_p(n, "ro_as_ran", "astrid", "It's lovely there. Everybody's so kind. They kept asking me if I was all right, and I was, and then there was nothing left to do about it. It was like leaning on a door that's open. He didn't run away from anything bad. He just couldn't find the wall.", "ro_as_hub")
	_p(n, "ro_as_back", "astrid", "I wanted to. That's all. But I'd never wanted to before, had I? I was only ever here because I hadn't been anywhere else. It looks just the same. It's got my name on it now.", "ro_as_hub")
	_p(n, "ro_as_oak", "astrid", "It's an oak. An old woman gave me the nut. Off the ground, for nothing! It's no use at all. It'll never fruit, there's no sun for it to keep off, and I'll be ninety before it's up to the roof. Dad comes and stands next to it when he thinks that I'm welding.", "ro_as_hub")
	_p(n, "ro_as_s", "astrid", "Oh. You. The greenhouse is tight, before you ask. It was a long winter to look at a roof. I know what was said. Dad told me what you'd told him, and you'd told him what he'd told you, and I noticed that there was somebody missing out of that.", "", [
		["You're right. So I'm asking you. Do you want to go?", "ro_as_yes", ["bk_astrid=goes", "ro_as_go"]],
		["I'm sorry, Astrid.", "ro_as_sorry"]])
	_p(n, "ro_as_sorry", "astrid", "I don't want sorry. I've got a whole planet of people who'd be sorry. I want somebody to ask me a question and then be QUIET.", "ro_as_s")
	_p(n, "ro_as_yes", "astrid", "...Yes. Yes. When? I'll need a bag. What do people put in a bag? Hah. HAH! Hold this. No, by the other end.")
	_p(n, "ro_as_pack", "astrid", "I've packed. I've got a hammer, and a spare hammer. Sol says that you have to take them a present, so I'm taking them some ice. It's really good ice. Do you think they'll have any?")
	# Ravi.
	_b(n, "ro_ra", [["brink==trade", "ro_ra_t"], ["brink==gift", "ro_ra_g"], ["", "ro_ra_n"]])
	_p(n, "ro_ra_t", "ravi", "Look at that. Every shelf. I still come in at night and open the doors, only to look. I've so little to do that I've started a choir. Nobody asked me to. I believe that I'm turning into one of them.")
	_p(n, "ro_ra_g", "ravi", "He came in last week with a cut thumb. I did it up. He looked at the cabinet, and he looked at me. He said, 'You keep that very tidy.' And then he went back to work. It's the longest conversation we've ever had about it.")
	_p(n, "ro_ra_n", "ravi", [
		"They both pulled through. It was near. He'll tell you that we managed. He won't tell you that he sat up with the little one for six nights and told her the plots of all the books.",
		"On the forty-first day a courier came down with every single thing on my list. 'Misdelivered,' says the pilot, and wouldn't take it back. Somebody, somewhere, had had a word with a timetable."], "ro_ra_n2")
	_p(n, "ro_ra_n2", "quill", "I'm sure that I couldn't say, Doctor. Timetables are very complicated.", "ro_ra_n3")
	_p(n, "ro_ra_n3", "ravi", "Hm. Well, next time somebody tells you that they don't need anything, ask twice. Ask him once, and then come and ask me.")
	_b(n, "ro_cabinet", [["brink==gift", "ro_cab_g"], ["", "ro_cab_1"]])
	_p(n, "ro_cab_g", "sys", "The medicine cabinet. The doors are shut. There's a note on them, in the founder's writing: 'PUMP PARTS'. He knows it isn't. It's so that he can go on walking past.")
	_p(n, "ro_cab_1", "sys", "The medicine cabinet, full, with the doors standing open. It used to be so that nobody could pretend. You think that now it may be showing off.")
	_b(n, "ro_ledger", [["brink==nothing", "ro_led_n"], ["", "ro_led_1"]])
	_p(n, "ro_led_n", "sys", "Ravi's ledger. 'None', 'none', 'none', in that small exact hand, for forty days. And then on the forty-first, right across both columns, in the biggest letters that he has: 'EVERYTHING'.")
	_p(n, "ro_led_1", "sys", "Ravi's ledger. The column for 'given' is busy again. The last line is from this morning. 'Sticking plaster, one. Founder's thumb. Patient states that it doesn't hurt. Patient is a liar.'")
	# Sol's radio.
	_b(n, "ro_so", [["ro_radio", "ro_so_2"], ["", "ro_so_1"]])
	_p(n, "ro_so_1", "sol", "It's LOUD enough! I put the aerial on the turbine, and it's loud enough, only it's all fuzz! There's Earth in there! I've heard a bit of a duck! You've got to help me, you know what it's meant to sound like!", "", [
		["Let me have a go.", "!mini:radio>ro_rad"],
		["In a minute, Sol.", ""]])
	_p(n, "ro_rad", "sys", "Everybody on Brink has come into the hall, and nobody has sat down. It's a wood, at home, early in the morning, with the wind in it. It's only that. It goes on for eleven minutes. The founder's standing by the door with his hat in his hands.", "ro_rad_2", [], ["ro_radio", "j:ro_r_radio"])
	_p(n, "ro_rad_2", "sol", "Is that THEM? Is that what they DO? They just go SHHHH? All day? ...Who's it for?")
	_p(n, "ro_so_2", "sol", "I've got a list of what I've found. Trees. A duck. A man who's very cross about a goal. Somebody's grandma doing the washing-up and singing; that's my favourite. She doesn't know she's on. Shall we do it again?", "", [
		["Go on, then.", "!mini:radio>ro_rad_b"],
		["Later, Sol.", ""]])
	_p(n, "ro_rad_b", "sol", "That's a good one! I'm writing it down. When it's my turn to talk to them I'm going to do the wind. We've got LOADS of wind. I bet they'd like it.")
	_b(n, "ro_books", [["bk_astrid==goes & !ro_as_go", "ro_bks_1"], ["", "ebk_books"]])
	_p(n, "ro_bks_1", "sys", "There are twelve books on the shelf now. The new one's from Earth. It's the same as one of the others: the one that's had its last chapter torn out for thirty years. This one has got it. Nobody has looked. They took a vote.")
	_b(n, "ro_school", [["ro_radio", "ro_sch_1"], ["", "ebk_school"]])
	_p(n, "ro_sch_1", "sys", "Children's schoolwork on the wall. There's a new row of trees. Nobody here has seen one, but they've all heard one now, and it shows. Every tree has got its mouth open.")
	_b(n, "ro_home", [["bk_astrid==goes & !ro_as_go", "ro_home_1"], ["", "ebk_home"]])
	_p(n, "ro_home_1", "sys", "The Kells' dome. Thirty years of height marks, cut into the ice, with ASTRID next to all of them. Low down beside the newest there's another one. It's about as high as a cup. It says OAK.")
	_b(n, "ro_green", [["bk_astrid==goes & !ro_as_go", "ro_grn_1"], ["", "ebk_green"]])
	_p(n, "ro_grn_1", "sys", "The greenhouse, fogged from inside. Rows of something low, dark and stubborn; and at the end, with a good deal of room left round it, one thin stick with four leaves on.")

# ---------------------------------------------------------------- Ember Dock

static func _ember(n: Dictionary) -> void:
	_b(n, "rv_arr_ember", [["ember==share", "ro_a_es"], ["ember==closed", "ro_a_ec"], ["", "ro_a_e"]])
	_p(n, "ro_a_es", "sys", "The rust-red moon under its banded giant. The landing plate has been repainted. 'WELCOME AMBASSADOR'. And beneath it: 'BY ORDER OF THE BOARD (ALL 40 OF US)'. And beneath that: 'MIND THE HOPPER'.", "", [], ["loc=r_ember", "rv_ember"], "ember_dock")
	_p(n, "ro_a_ec", "sys", "The rust-red moon under its banded giant. There's only the one flag now. The landing plate still says 'WELCOME AMBASSADOR'. Somebody has painted a question mark after it. They've taken some trouble over it. It's quite a friendly one.", "", [], ["loc=r_ember", "rv_ember"], "ember_dock")
	_p(n, "ro_a_e", "sys", "The rust-red moon under its banded giant. 'WELCOME AMBASSADOR', says the landing plate. 'MIND THE HOPPER' has been underlined twice since you were last here. There's a new dent in the hopper. It's the shape of a different hopper.", "", [], ["loc=r_ember", "rv_ember"], "ember_dock")
	_b(n, "ro_do", [["ro_do", "ro_do_hub"], ["ember==share", "ro_do_s"], ["ember==meridian", "ro_do_m"], ["ember==closed", "ro_do_c"], ["", "ro_do_e"]])
	_p(n, "ro_do_s", "dolores", "HA! It's you! This is your doing! I put in for a new kettle this morning, and I was voted DOWN! In my own MINE! Nineteen to twenty-one! I've never been so proud of anyone in my life. I'm going to GET that kettle.", "ro_do_hub", [], ["ro_do"])
	_p(n, "ro_do_m", "dolores", "HA! They paid it! Not one word, just the cable. And now when I write to them, they answer the same DAY. They're terrified of me. I sent them a limerick, to see. They've 'actioned' it.", "ro_do_hub", [], ["ro_do"])
	_p(n, "ro_do_e", "dolores", "HA! Come and see it! It's a beautiful cable, I've given it a name. ...There's only one thing. The Meridian have sent us a card to say well done, and who's paying for the pumps? Lune says it's a precedent. I said it's a CABLE.", "", [
		["The pumps are theirs. I'll put it in writing.", "ro_do_e2", ["ro_prec"]],
		["Let me think about that.", "ro_do_hub"]], ["ro_do"])
	_p(n, "ro_do_e2", "dolores", "Would you? Put 'THIS MEANS YOU' at the bottom. It works on the hopper. ...HA! Look at that. An ambassador's seal. I'm going to have it done in enamel.", "ro_do_hub")
	_p(n, "ro_do_c", "dolores", "Oh. It's you. You'll not have come about the licence; we haven't got one. ...Well, sit. Go on, sit. I can't be cross with a person who's standing up. It makes me feel like a teacher.", "", [
		["I was wrong. You weren't mine to send home.", "ro_do_c1", ["ro_sorry"]],
		["How have you been?", "ro_do_c3"]], ["ro_do"])
	_p(n, "ro_do_c1", "dolores", "...Say that again. No, don't, I heard you. I've had two governors in that chair, and a bishop, and not one of them ever. HA! Come here! You're a terrible ambassador, and you can have a drink.", "ro_do_c2")
	_p(n, "ro_do_c2", "dolores", "It's good scrip, mind. It's a good cable. It's only that there's nobody to write to. You don't know how you'll miss an argument until you've won it. ...You could write to me. You could disagree with me about something. I'd be ever so grateful.", "ro_do_hub")
	_p(n, "ro_do_c3", "dolores", "Paid. Fed. Bored. I wrote six months of letters about that lift, and I swore every night, and I'd give my hat for one of them now.", "ro_do_hub")
	_p(n, "ro_do_hub", "dolores", "What'll it be?", "", [
		["Darts.", "ro_dart_go"],
		["Who IS Petrov?", "ro_do_pe", ["ro_petrov"], "!ro_petrov"],
		["How are the potatoes?", "ro_do_po", [], "kc1"],
		["I'll look round.", ""]])
	_p(n, "ro_do_pe", "dolores", "Nobody KNOWS! Concord sent us a staff list six years ago, and there was a Petrov on it, and I'd already done the rota. He's never turned up. Not once. He's been employee of the month nine times. He's the only one of us who's never hit the hopper.", "ro_do_hub")
	_p(n, "ro_do_po", "dolores", "ELEVEN! From one boot! They're not for eating, are you mad? There's one in here, and one in the canteen, and the other nine are on PLINTHS. We go and look at them. Kwame plays to them. I've told him that it's cruelty.", "ro_do_hub")
	_p(n, "ro_dart_go", "sys", "The dartboard. There's a chalk line on the floor, and a wide clear space all round it. The slate next to it says 'ALL-TIME BEST: P. PETROV'. Everybody in the office has quietly picked up their drink.", "", [
		["Nine darts against Dolores.", "!mini:darts>ro_dart"],
		["Another time.", ""]])
	_b(n, "ro_dart", [["mg_darts>=100", "ro_dart_1"], ["mg_darts>=50", "ro_dart_2"], ["", "ro_dart_3"]])
	_p(n, "ro_dart_1", "dolores", "HA! Beaten! In my own office! Right. Rules are rules, I've to say something nice about your shift. ...You ask people things, and then you wait. It's a rotten way to run a mine. I wish that I'd thought of it.", "ro_dart_4", [], ["ro_darts", "ro_dwin", "j:ro_r_darts"])
	_p(n, "ro_dart_2", "dolores", "Close! CLOSE! I felt that one go past! Rules are rules, Ambassador: you've to say something nice about my shift. ...'Loud.' HA! I'll take it! Somebody write it down!", "ro_dart_4", [], ["ro_darts", "j:ro_r_darts"])
	_p(n, "ro_dart_3", "dolores", "HA! Never mind! Nobody's hurt! ...Nobody's BADLY hurt. You've got a lovely follow-through. It's what it follows through FROM. Have another go. Petrov, mind yourself! ...HA!", "ro_dart_4", [], ["ro_darts", "j:ro_r_darts"])
	_p(n, "ro_dart_4", "sys", "You go to fetch the darts. There are ten in the board. You count them again. The tenth one is dusty, and has a cobweb on it, and nobody will say how long it's been there or whose it was.")
	_p(n, "ro_emap", "sys", "The map of the tunnels. The newest one is called the Ambassador's Shaft. It doesn't go to anything. It seems that the place was chosen with a dart. It's marked 'UNSAFE', and then, in a different hand, 'BUT LUCKY'.")
	_b(n, "ro_miner", [["ember==closed", "ro_min_c"], ["", "ro_min_1"]])
	_p(n, "ro_min_1", "miner", "That's the new cable. There's no tags on it. I look up now, when I'm going down. I'm not sure that I like it. It's a very long way up.")
	_p(n, "ro_min_c", "miner", "That's the new cable. It's all right. It's better than the old one. There's a thread gone at the eleventh metre. I'd have told somebody. I've not found out who yet.")
	_p(n, "ro_hopper", "sys", "The ore hopper. MIND THE HOPPER. THIS MEANS YOU, PETROV. I DON'T EVEN WORK HERE. And, brand new, at the bottom: THEN WHO SIGNED FOR YOUR BONUS?")
	_b(n, "ro_lu", [["ember==share", "ro_lu_s"], ["ember==meridian", "ro_lu_m"], ["ember==closed", "ro_lu_c"], ["ro_prec", "ro_lu_e2"], ["", "ro_lu_e"]])
	_p(n, "ro_lu_s", "lune", "Ambassador. My factors have written to ask how forty miners came to own part of a mine. I have replied that it is a rounding error. It is the finest lie I ever told. It has the advantage that it's true.")
	_p(n, "ro_lu_m", "lune", "Flag ten. I have it framed; it's there, above the hatch. Nobody ever read the other nine. I look at it when I am low. It says 'Resolved'. I don't believe that I had ever written that word before. I had to look up the spelling.")
	_p(n, "ro_lu_e", "lune", "I was told to enter it as a precedent, and I did. 'Borne by Coalition.' It's a very neat entry. I have been looking at it. I'm ashamed of how neat it is. If an ambassador were to write to me and say otherwise, I'd be obliged to rub it out.")
	_p(n, "ro_lu_e2", "lune", "I have your letter about the pumps. I took out the ledger in order to correct it. And then I spilled my drink. It is Dolores's recipe, you know. There isn't an entry there any more, Ambassador. There is a hole. One can see the table.")
	_b(n, "ro_lu_c", [["ro_sorry", "ro_lu_c2"], ["", "ro_lu_c1"]])
	_p(n, "ro_lu_c1", "lune", "They are ours now, altogether. My factors are delighted. I've nobody to be reasonable at. I have begun writing the Coalition's letters myself, so as to have something to answer. I'm afraid that they've been getting rather rude.")
	_p(n, "ro_lu_c2", "lune", "She told me what you said to her. She has told everybody. There's a queue. I said, 'It costs nothing to say such a thing.' And she said, 'Then why's it so rare?' I have been to look for the answer. It isn't in the ledger.")
	_p(n, "ro_kw", "kwame", "Oh! Ambassador! I've got four tunes now! Two of them are wrong. I'm getting worse faster than I'm getting better, but there's more OF it.", "", [
		["How's the chair, Mr Chairman?", "ro_kw_c", [], "ember==share"],
		["Would you like your harmonica back?", "ro_kw_h", [], "ember==share"],
		["Do you know 'Slow Air for Lift and Loader'?", "ro_kw_l", ["ro_kwair"], "rb_any"],
		["Somebody on Tycho has been playing along with you.", "ro_kw_t", [], "ro_cello"],
		["Play me the best one.", "ro_kw_p"],
		["Carry on, Kwame.", ""]])
	_p(n, "ro_kw_c", "kwame", "I've got a hammer! They passed a motion that I'm not to play during the meetings. It was forty to nothing. I voted for it as well. You've got to think of the company.", "ro_kw")
	_p(n, "ro_kw_h", "kwame", "No, no, you keep that. This is a new one. I bought it. With WAGES. ...Is it all right? The old one? Do you play it? You don't have to say. It does like to be played.", "ro_kw")
	_p(n, "ro_kw_l", "sys", "He's never heard of it, so you hum it to him. He has it by the second time through. He has got one note wrong, just at the top, so that it never quite comes down again. All round the canteen people have stopped eating. Someone's looking out towards the lift.", "ro_kw")
	_p(n, "ro_kw_t", "kwame", "That's a PERSON? I thought it was the pipes! I've been doing duets with the pipes for a month! ...She's good. She's got one of the notes wrong. I moved mine over, so she wouldn't feel bad.", "ro_kw")
	_p(n, "ro_kw_p", "sys", "He plays it. It's quite short. It's about somebody coming up out of the ground at the end of a shift and finding that it isn't dark yet. You didn't know that a harmonica could do that. Neither, by his face, did he.", "ro_kw")

# ---------------------------------------------------------------- Concord Station

static func _concord(n: Dictionary) -> void:
	_p(n, "rv_arr_concord", "sys", "The cream-and-gold wheel, turning above its blue-green world. In the next berth along sits a ship of deep blue and gold. It's in the second-best mooring this time. You're told that she asked for it. The best one is yours.", "", [], ["loc=r_concord", "rv_concord"], "station_coalition")
	_p(n, "ro_pe", "petrov", "Vessel: Wren. Crew: one ambassador; one robot, which I've been asked to enter as 'Quill'. That took three forms. Anything to declare?", "", [
		["One pair of mittens.", "ro_pe_m", ["ro_pe_m"], "ro_mitten & !ro_pe_m"],
		["Have you ever been to Ember Dock?", "ro_pe_e", [], "ro_petrov"],
		["What became of the forty crates?", "ro_pe_c", [], "mags==reported"],
		["Is that a new form?", "ro_pe_f"],
		["Nothing at all.", "ro_pe_n"]])
	_p(n, "ro_pe_m", "petrov", "'Mittens, knitted, very small, PAIR of.' ...I've had 'incomplete set' on my books ever since you were last here. You can't have any idea what that has been like. I'm going to go and sit down for a minute. Thank you.")
	_p(n, "ro_pe_e", "petrov", "Never. I've had nine bonuses from it. I send them back. They come with a card, signed by forty people, hoping that my knee's better. ...I've started to feel that I'm letting them down.")
	_p(n, "ro_pe_c", "petrov", "'Cause of loss: need.' They sent it back to me four times. The fifth time they'd put a new box on the form, with that word next to it. It isn't a very big box. I ruled it myself.")
	_p(n, "ro_pe_f", "petrov", "It is. 'Declaration of Things That Are Not Things.' You wouldn't believe what people bring in. A grudge. A tune. One gentleman had a promise with him, and he'd kept it so long that it had gone off. I'm not a hard man. I just like to know what's in the building.")
	_p(n, "ro_pe_n", "petrov", "'Declined.' I see. That's two lists you're on, still. I've put them in the same folder, so that you won't be lonely.")
	_b(n, "ro_os", [["ro_tray", "ro_os_2"], ["", "ro_os_1"]])
	_p(n, "ro_os_1", "osei", "Ambassador. You've slept. It suits you. She's here again. She didn't ask for the lounge, or the best berth. She only asked if you'd liked the view. ...I count ninety-seven spoons now, instead of ninety-six, and it doesn't trouble me in the least. That's new.")
	_p(n, "ro_os_2", "osei", "I'm told that the two of you sat up there for an hour, dividing a tray of rubbish into heaps, in perfect silence. I've put it in the log as 'talks'. I'm told that they're going well.")
	_b(n, "ro_an", [["cs_seed", "ro_an_s"], ["vd_e_gift", "cs_an_seed"], ["", "ro_an_1"]])
	_p(n, "ro_an_s", "anouk", "It's up to my SHOULDER. People come down here on their breaks and don't look at it. There's a whole row of them, not looking. The Chief comes on Thursdays. Did you get to the end of my letter? The eleventh page is the good one.")
	_p(n, "ro_an_1", "anouk", "You're back! The pot's still ready. No, don't look like that, I wasn't hoping. I water it. It's only soil, I know. But you'd be surprised what turns up in soil, if somebody's been nice to it.")
	_p(n, "ro_blue", "sys", "Through the corridor window: the Meridian ship in its berth. There's a scuff on it now, low down, next to the lock. The Varr in the plain coat is standing there looking at it. As you watch, they put the polishing cloth back in their pocket.")
	_p(n, "ro_view", "sys", "The long window. Stars, and the limb of the world below. There are two chairs in front of it now, side by side, and nobody has their back to anything.")
	# Thessaly, and the tray.
	_b(n, "ro_th", [["ro_th", "ro_th_hub"], ["protocol==yes", "ro_th_y"], ["protocol==no", "ro_th_n"], ["", "ro_th_l"]])
	_p(n, "ro_th_y", "thessaly", [
		"Colleague. I knew four days ago that you were coming, because you told me. I've been enjoying it. So few people know what it is to be expected by someone who isn't selling anything.",
		"It works, our arrangement. It has been a catastrophe. Neither of us has won a thing since the spring. Do sit down. I've brought a game."], "ro_th_hub", [], ["ro_th"])
	_p(n, "ro_th_n", "thessaly", [
		"Ambassador. 'We go on as we are,' I believe we said, and I have gone on. I've come second, with prices, to a dozen worlds. At nine of them you had been and gone. They speak of you very kindly. It is most irritating.",
		"Do you know, one begins to miss being argued with? Do sit down. I've brought a game."], "ro_th_hub", [], ["ro_th"])
	_p(n, "ro_th_l", "thessaly", [
		"Ambassador. 'Ask me again when I know you.' That was what you said. So I considered how two people like us might get to know one another. Conversation is no use. We are both much too good at it.",
		"Do sit down. I've brought a game."], "ro_th_hub", [], ["ro_th"])
	_p(n, "ro_th_hub", "thessaly", "The view's better from that chair. I have had them both tried.", "", [
		["What's on the tray?", "ro_tr_1"],
		["About what you asked me. I've thought again. Yes.", "ro_th_prot", ["protocol=yes"], "!protocol==yes & !earth_done"],
		["How did you find our parliament?", "ro_th_parl", [], "earth_done & ea_th_stand"],
		["How did the cup get chipped?", "ro_th_cup"],
		["Until the next one.", "ro_th_bye"]])
	_p(n, "ro_th_prot", "thessaly", "...You came three days out of your way to say that. You could have sent a line. I should have, in your place. I'd have got the wording exactly right, and it wouldn't have been worth half so much. Then we are agreed. Neither of us has any authority. Shake hands. I'm told that one does.", "ro_th_hub")
	_p(n, "ro_th_parl", "thessaly", "Loud. Nobody was in charge of it, and everyone kept interrupting to say so. I stood up. I hadn't known that I was going to do it until I saw how tall I was. I've not sat down in quite the same way since.", "ro_th_hub")
	_p(n, "ro_th_cup", "thessaly", "I was twenty-six, and I'd been sent to price a well. There was a woman there, drawing water, and she gave me some, in that cup. So I gave her a coin. She looked at the coin. She looked at me. And I saw that I'd said something dreadful, and I dropped the cup. I have never put that in a report.", "ro_th_hub")
	_p(n, "ro_th_bye", "thessaly", "There's always a next one. It used to sound like a warning when I said that. I must look into it.")
	_p(n, "ro_tr_1", "thessaly", "Six things, of no importance. You make them into two heaps. I choose a heap, and you have the other. That's all. Children play it for sweets. I'm not permitted to tell you what I'd like. You're permitted to notice.", "", [
		["Let's play.", "!mini:tray>ro_tr"],
		["Another time.", ""]])
	_b(n, "ro_tr", [["mg_tray>=85", "ro_tr_a"], ["mg_tray>=60", "ro_tr_b"], ["", "ro_tr_c"]])
	_p(n, "ro_tr_a", "thessaly", "I couldn't choose. Do you understand how rare that is? I sat here and wanted them both, and I knew that you'd be glad of whichever one I left. There are treaties with a hundred clauses that never got so far. I'd like to stop there, if you don't mind, and go on looking at it.", "", [], ["ro_tray", "j:ro_r_tray"])
	_p(n, "ro_tr_b", "thessaly", "That was fairly done. You watched me when you thought that I wasn't looking. I was looking. It's a very odd sensation, to be paid attention to by the other side. I could become used to it.", "", [], ["ro_tray", "j:ro_r_tray"])
	_p(n, "ro_tr_c", "thessaly", "You have given me nearly everything I wanted, and kept a piece of string. I don't call that generous, Ambassador. You weren't looking at either of us. We'll play again. I want to see you get something that you like.", "", [], ["ro_tray", "j:ro_r_tray"])

# ---------------------------------------------------------------- The Meridian Exchange

static func _exchange(n: Dictionary) -> void:
	_p(n, "rv_arr_exchange", "sys", "The star of blue glass and gold, lit from within, every ship parked at the same angle. The silver tray is waiting at the lock. 'The Ambassador is not expected,' says the card. 'The Ambassador is, however, welcome.' It has been written by hand. There's a blot on it.", "", [], ["loc=r_exchange", "rv_exchange"], "station_varr")
	_b(n, "ro_il", [["ro_sale", "ro_il_3"], ["ro_il", "ro_il_2"], ["", "ro_il_1"]])
	_p(n, "ro_il_1", "ilve", "Ambassador! I've put the ledgers DOWN! I've got to. It's my sale today. My first. It's only the last lot of the quarter, the box of things that nobody's claimed, and nobody ever comes, but I'm to have the gavel. I've been practising in the lift.", "", [
		["I'd like to come.", "ro_il_y", ["ro_il"]],
		["Good luck, Ilve.", "ro_il_gl", ["ro_il"]]])
	_p(n, "ro_il_y", "ilve", "To mine? You'd sit in a chair? A chair that's near the FRONT? ...I've got to go and tell the gavel.")
	_p(n, "ro_il_gl", "ilve", "Thank you. It's all right that nobody comes. I'll sell it to the wall. The wall's very steady. ...It's in the auction room. By the lift. I'm only saying where it is.")
	_p(n, "ro_il_2", "ilve", "I'll be there directly. I'm just going over the ending. 'Sold.' 'SOLD.' 'Sold?' ...It's the only word in it that matters, and it keeps coming out as a question.")
	_p(n, "ro_il_3", "ilve", "It made a BANG! Did you hear it? I've been asked to do the next one. There's a list. I've put you down for a chair. You needn't sit in it. I'd just like there to be a chair with your name on.")
	_b(n, "ro_lectern", [["ro_sale", "ro_lec_2"], ["ro_il", "ro_sale_1"], ["", "emx_lectern"]])
	_p(n, "ro_lec_2", "sys", "The lectern, the gavel, and the velvet pad, worn through in one spot. Next to it there's a second pad, smaller, and brand new. It has one dent in it. It's quite a long way from the middle.")
	_p(n, "ro_sale_1", "sys", "Forty seats, ranked, all empty; and one clerk, up on the dais, holding the gavel in both hands as if it might go off. You sit down at the front. After a moment, so does Factor Kesh. After another moment, right at the back, so does the Auctioneer.", "ro_sale_2")
	_p(n, "ro_sale_2", "ilve", "Lot the last! One box! Contents: a glove. Some string. A clock, going. A pair of spectacles, very small. No reserve. What am I... I'm sorry. What am I bid?", "", [
		["An undertaking. One postcard, from the next place I go.", "ro_sale_card", ["ro_sale=card"]],
		["An undertaking. I'll come to your next sale.", "ro_sale_next", ["ro_sale=next"]],
		["I haven't any money, Ilve. What would you like for it?", "ro_sale_ask", ["ro_sale=ask"]]])
	_p(n, "ro_sale_card", "ilve", "An undertaking... SPECIFIED? One postcard? With a picture on? Does the room... would the room like to... Nobody can bid against that! Nobody's ever been sent one! Going! Gone! SOLD!", "ro_sale_3")
	_p(n, "ro_sale_next", "ilve", "My next... There'd have to BE a next. ...Going! It's going! I'm not waiting for anybody else! SOLD!", "ro_sale_3")
	_p(n, "ro_sale_ask", "ilve", "What would I LIKE? ...There isn't a form for that. I'd like somebody to ask me that again tomorrow. Is that a bid? I'm taking it as a bid! Going! Gone! SOLD!", "ro_sale_3")
	_p(n, "ro_sale_3", "sys", "The gavel comes down. It misses the pad, and leaves a dent in the lectern that will be there for as long as the lectern is. It's a tremendous noise. Three people clap, and one of them is the Auctioneer of the Meridian Exchange.", "ro_sale_4")
	_p(n, "ro_sale_4", "quill", "The spectacles belong to a child of about nine, Ambassador. There's an address inside the case. I've looked it up. We go quite near it, if one is prepared to be flexible about 'near'.")
	_b(n, "ro_mm", [["ro_mm", "ro_mm_hub"], ["exchange==marker & mf==kept", "ro_mm_k"], ["exchange==marker & mf==refused", "ro_mm_r"], ["exchange==marker & mf==objected", "ro_mm_o"], ["exchange==marker", "ro_mm_m"], ["exchange==impound", "ro_mm_i"], ["exchange==told", "ro_mm_t"], ["", "ro_mm_s"]])
	_p(n, "ro_mm_m", "maris", "Ambassador. You passed your undertaking, on the way in. I had the lamp changed; the old one was a little yellow. I still haven't decided what to ask for. I'm getting on in years, you know. I have begun to wonder if I was only ever going to look at it.", "ro_mm_hub", [], ["ro_mm"])
	_p(n, "ro_mm_k", "maris", "Ambassador. The plinth by the door is empty. I tore the thing up; you kept your word; it's all in order. I find that I walk round it. I had one instrument in this building that nobody could price, and I spent it on sap.", "ro_mm_hub", [], ["ro_mm"])
	_p(n, "ro_mm_r", "maris", "Ambassador. 'Subject to review.' I have reviewed it, and I've put your paper back on the plinth. It's worth a good deal more than it was. Anybody's promise can say yes. It's most unusual to own one that can say no.", "ro_mm_hub", [], ["ro_mm"])
	_p(n, "ro_mm_o", "maris", "Ambassador. I'm obliged to inform you that your word is void in this building. Now that's done, do have the chair. It's no use to me with you in it, as you can't agree to anything. I've never seen anyone just SIT in it before. Is it comfortable?", "ro_mm_hub", [], ["ro_mm"])
	_p(n, "ro_mm_i", "maris", "Ambassador. They still come and stand outside that door, you know. On their lunch hour. To be near a thing that nobody's allowed to have. I did consider charging. I got as far as the ticket. I found that I'd gone to stand there myself.", "ro_mm_hub", [], ["ro_mm"])
	_p(n, "ro_mm_t", "maris", "Ambassador. It's in the vault, and I'm told that it's gone dark. We have had nine experts in. The ninth suggested that it might be lonely. He has been moved to another department. ...He's quite right, of course. That's why he was moved.", "ro_mm_hub", [], ["ro_mm"])
	_p(n, "ro_mm_s", "maris", "Ambassador. You came for Lot 9, and you let it go, and you said nothing. I have thought about it. It's an expensive thing, a silence. I could never tell if you knew what you'd spent. You might have a word with Factor Kesh.", "ro_mm_hub", [], ["ro_mm"])
	_p(n, "ro_mm_hub", "maris", "How may the Exchange assist? I ask from habit. You needn't want anything.", "", [
		["Somebody asked the price of my robot.", "ro_mm_q"],
		["You came to Ilve's sale.", "ro_mm_il", [], "ro_sale"],
		["I'll take the air, thank you.", ""]])
	_p(n, "ro_mm_q", "maris", "Three parties. They each wrote to me for a valuation. I sent them all the same reply. 'Ask it.' None of them has written back. I don't think it had crossed their minds that it would be in.", "ro_mm_hub")
	_b(n, "ro_mm_il", [["ro_sale==card", "ro_mm_il1"], ["", "ro_mm_il2"]])
	_p(n, "ro_mm_il1", "maris", "Forty years I have dealt in 'unspecified'. It had simply never occurred to me that you could say what you meant. One postcard! If it were to catch on, I'd be ruined. ...What sort of picture, do you suppose?", "ro_mm_hub")
	_p(n, "ro_mm_il2", "maris", "I sat at the back, so as not to be a nuisance. The child brought it down six inches wide of the pad. I did just the same, my first time. I turned the lectern round, and I've never told a soul. It's on the side that faces the wall.", "ro_mm_hub")
	_b(n, "ro_ke", [["exchange==sold & !ro_lot", "ro_ke_1"], ["ro_lot", "ro_ke_4"], ["kc3", "ro_ke_k"], ["", "emx_kesh"]])
	_p(n, "ro_ke_1", "kesh2", [
		"Ambassador. A word. My client has returned Lot 9. It was to be dusted weekly, you'll recall. The maid always said that it was warm. So one day my client put her own hand on it, to prove that it wasn't.",
		"She rang me in tears. She said, 'Kesh, I think it's somebody's.' ...I am not permitted to give things away. But I am getting old. I'm permitted to be careless with a parcel."], "", [
		["How careless?", "ro_ke_2", ["frag_lot", "ro_lot=taken"]],
		["Keep hold of it. You've understood it better than I did.", "ro_ke_3q", ["ro_lot=kept"]]])
	_p(n, "ro_ke_2", "kesh2", "Exactly this careless. There. I have mislaid it. How very annoying. ...It's got a little brighter, look, now that it's in your hand. It never did that for the geode.")
	_b(n, "ro_ke_3q", [["oum_done", "ro_ke_3"], ["", "ro_ke_3n"]])
	_p(n, "ro_ke_3n", "kesh2", "I? ...I sold lamps for fifty years. I shouldn't have said that I was the one who understood things. But I'll keep it by the bed. If somebody comes and asks for it, then I shall know what to do. I've been practising: 'Yes. Of course. I'm so sorry.'")
	_p(n, "ro_ke_3", "kesh2", "I? ...I sold lamps to people who loved the dark. I shouldn't have said that I was the one who understood things. But I'll keep it by the bed. If somebody comes and asks for it, then I shall know what to do. I've been practising: 'Yes. Of course. I'm so sorry.'")
	_b(n, "ro_ke_4", [["ro_lot==taken", "ro_ke_4a"], ["", "ro_ke_4b"]])
	_p(n, "ro_ke_4a", "kesh2", "I've filed a loss. 'One parcel, small. Mislaid by an old fool.' They were very decent about it. They asked me if I'd like some time off.")
	_p(n, "ro_ke_4b", "kesh2", "It's by the bed. It's very faint. I find that I say good night to it. I was in lamps for fifty years, and I never once said good night to a lamp.")
	_p(n, "ro_ke_k", "kesh2", "I'm supposed to have retired. I only come in for the chairs. I stood on the salt at Oum, thanks to you, and I asked that pilot what I owed him. 'Nothing,' he said. I had him write it down. I look at it most mornings. It's the only debt I've ever enjoyed.")
	_p(n, "ro_bench", "sys", "The bench in the exact centre of the corridor. It's still perfect. Nobody's sitting on it. But there's a crumb, just at one end, and you're so pleased to see it that you walk all the way round so as not to disturb it.")

# ---------------------------------------------------------------- Mags' Rest

static func _mags(n: Dictionary) -> void:
	_p(n, "rv_arr_mags", "sys", "The station built out of other stations, with its string of coloured lights. A third of them used to be out. You count. It's a quarter now. Somebody has been up there with a ladder. The docking arm is cranked across at a stroll, by someone who's eating a sandwich.", "", [], ["loc=r_mags", "rv_mags"], "station_drifter")
	_b(n, "ro_mg", [["ro_mg", "ro_mg_hub"], ["mags==legit", "ro_mg_l"], ["mags==reported", "ro_mg_r"], ["", "ro_mg_q"]])
	_p(n, "ro_mg_l", "mags", "There you are. We're a POLITY. Flea's done us a flag. It's got a tomato on it. Then somebody wrote and wanted to know what our anthem was, so I sent them a recording of the drain pump. It's got a good beat. They've PLAYED it, at a DINNER.", "ro_mg_hub", [], ["ro_mg"])
	_p(n, "ro_mg_q", "mags", "There you are. Six people, you saw, last time. How many d'you see now? ...That's right. And we ran short again in the spring, and Wynn had to go out. I'll not tell you where. You'd only have to not see it.", "ro_mg_hub", [], ["ro_mg"])
	_p(n, "ro_mg_r", "mags", "There you are. That man of yours came back. The one with the clipboard. On his HOLIDAY. He'd brought nine crates. He had filled in a form to say that he'd lost them. Then he sat in my kitchen for an hour, and he told Flea she'd got lovely handwriting.", "ro_mg_hub", [], ["ro_mg"])
	_p(n, "ro_mg_hub", "mags", "Well? There's a box you can sit on. It's empty. You can look.", "", [
		["Let me put you on the list, Mags. In writing, with my name on.", "ro_mg_list", ["mags=legit", "ro_mglist"], "!mags==legit"],
		["Have you ever thought of leaving?", "ro_mg_lv"],
		["I'll see who's about.", ""]])
	_p(n, "ro_mg_list", "mags", "...I'd stopped waiting for that. I'd put the box away. Eleven letters, and then you, and then nothing; I thought, 'Well, that's that, then.' And you've come back, with a PEN. ...Flea! FLEA! Get the box out! No, I'm not crying! It's the onions!", "ro_mg_hub")
	_p(n, "ro_mg_lv", "mags", "Leave? I've been trying to for thirty years. I get as far as the lock. And then somebody says, 'Mags, the heating,' and I think, I'll just do that first. That's all that a home is. It's somewhere you've not quite got away from.", "ro_mg_hub")
	_p(n, "ro_tu", "tumm", "Hah! Two-hands! Nothing's broken! I've been round twice! I've had to start mending things that WORK! I did the lights, and I did the crank, and I've given the cat's stew-pot a little window. Go and see Wynn. She's got her coat on. She's had it on for a WEEK.")
	_b(n, "ro_crates", [["mags==legit", "ro_cr_l"], ["", "ro_cr_1"]])
	_p(n, "ro_cr_l", "sys", "Crates and trunks, no two alike. Right on top, where nobody could miss it, there's one with a gold seal. It's empty. They've kept it for the seal. It has been polished.")
	_p(n, "ro_cr_1", "sys", "Crates and trunks, no two alike. They've been restacked, very neatly, so that there's a gap at the back. It's just the size of something that isn't there.")
	# Flea.
	_b(n, "ro_fl", [["tessera_done & chart_tessera & !ro_flea", "ro_fl_t"], ["ro_fl", "ro_fl_2"], ["mags==legit", "ro_fl_l"], ["", "ro_fl_1"]])
	_p(n, "ro_fl_t", "flea", "You WENT. Didn't you? You've got a look. It was my chart! What's it LIKE? Is there really, really nobody?", "", [
		["There's one. It's very tall. It lays the table every night.", "ro_fl_t1", ["ro_flea"], "!tz_out==rest & !tz_out==stay"],
		["Gardens. Lamps. Somebody swept my boots.", "ro_fl_t2", ["ro_flea"]]])
	_p(n, "ro_fl_t1", "flea", "For who? ...EVERY night? And they don't come? ...Does it know about us? There's hundreds of us, and we've only got the two tables. We have to eat in turns. You should've SAID.")
	_p(n, "ro_fl_t2", "flea", "While you were IN them? ...I'd have let it. I'd have said thank you. I bet that nobody said thank you. I'm going to draw it a picture, and you've got to take it. It's all right, I know you won't go for ages. I'll do it properly.")
	_p(n, "ro_fl_l", "flea", "P, O, L, I, T, Y. It means there's a flag. I did the flag. I'm not in charge of just the corridor now, I'm Minister of the Corridor. It's the same, but I'm allowed to say 'walk, don't run'. I run.", "", [], ["ro_fl"])
	_p(n, "ro_fl_1", "flea", "Star charts! Genuine! This one's of HERE. It's new. Look, that's the dock, and that's Mags, and that's all of us. That's you. You're the little one, coming in. I left you on when you'd gone. It looked funny without.", "", [], ["ro_fl"])
	_b(n, "ro_fl_2", [["ro_wynn", "ro_fl_3"], ["", "ro_fl_4"]])
	_p(n, "ro_fl_3", "flea", "Wynn let me sit in the CHAIR. She says I brake too LATE. She says between the two of us we'd make one good pilot.")
	_p(n, "ro_fl_4", "flea", "You buying? ...I'll let you off. You can owe me a world.")
	_p(n, "ro_tomato", "sys", "Tomatoes, in ration tins, under the string of lights. They're ripe. The tag says 'FLEA'S. YOU CAN PICK ONE. ONE. I KNOW HOW MANY THERE ARE.'")
	_b(n, "ro_ot", [["ro_ot", "ro_ot_2"], ["", "ro_ot_1"]])
	_p(n, "ro_ot_1", "otti", "Sit. No! Wait. You were paid up until spring, and it's been spring. That's how it works. You eat, and you fix something. The third stool from the end's got a wobble. I've been saving it for you.", "", [
		["Fix the stool.", "ro_ot_f", ["ro_ot"]],
		["I'll come back hungry.", ""]])
	_p(n, "ro_ot_f", "sys", "It takes an hour, and a folded ration label, and advice from nine separate people. When you've done, it wobbles a bit less, the other way. Otti sits down on it, and thinks, and puts a bowl in front of you. It's the best stew that you've ever earned.")
	_p(n, "ro_ot_2", "otti", "You're all right till autumn. Eat. There's somebody in the bar wants to talk to you, and she won't come and say so; she'll just sit there with her coat on.")
	# Wynn.
	_b(n, "ro_wy", [["ro_wynn", "ro_wy_3"], ["tessera_done & mr_wy_told & !ro_wyt", "ro_wy_tb"], ["tessera_done & !ro_wyt", "ro_wy_t"], ["ro_wyt", "ro_wy_go"], ["", "ro_wy_1"]])
	_p(n, "ro_wy_1", "wynn", "You. I still hear it, you know, the water. It's got quieter. I've been taking the Marigold out as far as the near marker, by myself, with the cat. I get there, and I sit, and I come back. I've not told anyone. They've all been very careful to be looking the other way.", "ro_wy_go")
	_p(n, "ro_wy_t", "wynn", "You've been there. I can tell. You've gone quiet in the same place that I have. ...Go on. I've wanted to know for a year. What was it all FOR?", "", [
		["Somebody's still there, listening for them. With the glass.", "ro_wy_t1", ["ro_wyt"], "!tz_out==rest & !tz_out==stay"],
		["It was built by people who didn't know how to stop helping.", "ro_wy_t2", ["ro_wyt"]]])
	_p(n, "ro_wy_tb", "wynn", "You said there was somebody in, and I said not today. Well. It's today. I'm sitting still. Look, I've put both hands on the bar. ...Go on. What was it all FOR?", "", [
		["Somebody's still there, listening for them. With the glass.", "ro_wy_t1", ["ro_wyt"], "!tz_out==rest & !tz_out==stay"],
		["It was built by people who didn't know how to stop helping.", "ro_wy_t2", ["ro_wyt"]]])
	_p(n, "ro_wy_t1", "wynn", "With the... Oh. Oh, no. I thought that it was a decoration. That was its EAR.", "ro_wy_t3")
	_p(n, "ro_wy_t2", "wynn", "...That's all? I've been lying awake for a year, over somebody being too KIND? ...No. I see. No, that's worse. And I sawed a piece out of the middle of it.", "ro_wy_t3")
	_b(n, "ro_wy_t3", [["tz_out==wait", "ro_wy_w"], ["tz_out==told", "ro_wy_k"], ["", "ro_wy_e"]])
	_p(n, "ro_wy_w", "quill", "We put a piece back, madam. It can hear again. It heard somebody on a moon, humming. It seemed to think that was quite enough to be going on with.", "ro_wy_f")
	_p(n, "ro_wy_k", "quill", "It's had word of them, madam. They're alive, and they carry their own water. It asked if the water was heavy. We said that it was. I've never seen anything so pleased.", "ro_wy_f")
	_p(n, "ro_wy_e", "quill", "It asked after you, madam. In a way. It said that somebody had come with a saw. It wasn't angry. I believe it was glad that it was somebody.", "ro_wy_f")
	_p(n, "ro_wy_f", "wynn", "...Six hundred people are warm because of that. I'd do it again. And I'd leave a note. I never thought of leaving a NOTE. ...Right. That's the water stopped. It's just gone. Listen.", "ro_wy_go")
	_p(n, "ro_wy_go", "wynn", "I'll tell you what I'd like. I'd like to go through the Shoals for no reason. Nobody adrift. Nobody running out of anything. You fly. I'll sit next to you and be unbearable.", "", [
		["Get in, then.", "!mini:shoals>ro_wy_fly"],
		["Not today.", ""]])
	_b(n, "ro_wy_fly", [["mg_shoals>=30", "ro_wy_f1"], ["", "ro_wy_f2"]])
	_p(n, "ro_wy_f1", "wynn", "You STILL brake too early. You brake like somebody's grandmother. That was lovely. Budge over. No, I mean it. That's my chair.", "ro_wy_f3", [], [], "asteroid_run")
	_p(n, "ro_wy_f2", "wynn", "You hit every single one! There were some that I'd forgotten about, and you FOUND them! Oh, I needed that. Budge over. No, I mean it. That's my chair.", "ro_wy_f3", [], [], "asteroid_run")
	_p(n, "ro_wy_f3", "sys", "She takes the Wren back through the Shoals as if the ice had been put there to be polite to her. She goes under the big slab, upside down, humming. When you come out at the far side, neither of you says anything about it.", "", [], ["ro_wynn"], "asteroid_run")
	_p(n, "ro_wy_3", "wynn", "I'm on the rota. Tuesdays and Fridays. Mags wrote it up without a word, and then she went and stood in the store cupboard for a bit. ...Fancy another go? No reason.", "", [
		["No reason at all.", "!mini:shoals>ro_wy_fly"],
		["Not today, Wynn.", ""]])
	# Whoever turns up.
	_b(n, "ro_stage", [["ro_act", "ro_st_2"], ["", "ro_st_1"]])
	_p(n, "ro_st_1", "sys", "The red curtain, the one microphone. Someone has switched it on. The chalkboard says 'TONIGHT: whoever turns up'. You look behind you. Fourteen people and a cat have pulled their chairs round, and are watching you with a sort of dreadful hope.", "", [
		["Play them Kwame's harmonica.", "ro_st_h", ["ro_act"], "ember==share"],
		["Do the triangle part from the Weekend Waltz.", "ro_st_w", ["ro_act"], "rb_any"],
		["Tell them about rain.", "ro_st_r", ["ro_act"]],
		["Quill? They're looking at you.", "ro_st_q", ["ro_act"]],
		["Get down, quickly.", ""]])
	_p(n, "ro_st_h", "sys", "You know one tune, and it's the wrong one. By the second time round, somebody has found the notes that go under it. By the fourth, it isn't wrong any more. It's just how it goes here. They'll be playing it at weddings.", "ro_st_e")
	_p(n, "ro_st_w", "sys", "Ting. A long silence. Ting. Another. Ting, ting. You bow. Nobody has the least idea what they've heard. An old man at the back is weeping. 'It's what they left OUT,' he says.", "ro_st_e")
	_p(n, "ro_st_r", "sys", "You tell them that water falls out of the sky, on nobody in particular. You tell them how it smells beforehand. Half of them were born here. No one so much as coughs. When you stop there's a pause, and then a small voice from under a table says, 'Do it AGAIN.'", "ro_st_e")
	_p(n, "ro_st_q", "quill", "Oh. I see. Good evening. I know one thing by heart. ...'Dogger. Fisher. German Bight. Southwest five to seven, veering west. Rain at times. Good.' ...Shall I go on? ...They want me to go ON, Ambassador.", "ro_st_q2")
	_p(n, "ro_st_q2", "sys", "It does the whole of it, every sea there is, in the dark, very gently. There's not a sound until 'occasionally poor'. Then they stand on the chairs. It's made to do the Hebrides twice.", "ro_st_e")
	_p(n, "ro_st_e", "sys", "Somebody has already rubbed out the chalkboard. 'LAST NIGHT: the Wren,' it says. 'It was very good.' And under that, after some thought: 'People came.'")
	_p(n, "ro_st_2", "sys", "The stage, the red curtain, the microphone. The chalkboard says: 'LAST NIGHT: the Wren. It was very good. People came.' Nobody has liked to rub it out.")
	_p(n, "ro_bunks", "sys", "The bunks. The blankets have been turned down on two of them, and there's a card. 'FOR WHOEVER.' The cat's in one. It opens an eye, and looks at the card, and looks at you.")

# ---------------------------------------------------------------- The post

static func _letters(n: Dictionary) -> void:
	_p(n, "lt_tycho", "sys", "A parcel from Tycho. It's a scarf, for Quill, in Service blue. There's a label pinned to it. 'I know that it hasn't got a neck. I've allowed for that. H.D.' Quill has put it on, and gone to look at itself in the kettle.", "lt_more", [], ["lt_tycho"])
	_b(n, "lt_brink", [["bk_astrid==goes", "lt_bk_a"], ["", "lt_bk_s"]])
	_p(n, "lt_bk_a", "sys", "A picture postcard of a duck pond. 'I've seen a crowd. I didn't like it. I'd like to see it again. It RAINED, and I stood in it till somebody came out with an umbrella and was kind at me. Found the tree. I'm not telling you about the tree. A. Kell.'", "lt_more", [], ["lt_brink"])
	_p(n, "lt_bk_s", "sys", "A recording, mostly fuzz. 'HELLO SHIP THIS IS SOL. IT'S A BIGGER AERIAL. GRANDAD SAYS WE DON'T NEED ANYTHING. HE SAYS IT EVERY DAY. OVER. ...How do you make it stop? Is it over when you say over? OVER.'", "lt_more", [], ["lt_brink"])
	_b(n, "lt_ember", [["ember==share", "lt_em_s"], ["ember==closed", "lt_em_c"], ["", "lt_em_1"]])
	_p(n, "lt_em_s", "sys", "'EMBER DOCK LIFT COMPANY. Minutes, seventh meeting. Motion 31: that the Ambassador be sent a present. Carried. Motion 32: what sort. Adjourned after three hours.' There's a present. It's a very small nut and bolt, done up tight, with a ribbon on.", "lt_more", [], ["lt_ember"])
	_p(n, "lt_em_c", "sys", "A flat package from Ember, with no note. It's a sign, enamelled, very well made, of the sort that you screw to a wall. 'MIND THE AMBASSADOR.' Quill turns it over. On the back, small: 'No hard feelings. Well. One. D.R.'", "lt_more", [], ["lt_ember"])
	_p(n, "lt_em_1", "sys", "An invoice, from Ember Dock. 'To one (1) hopper, minding of, by visiting robot: twice. Rate: standard. Less tax.' There's a coin stuck to it with tape. It's the first money that Quill has ever been paid. It has asked for a box to keep it in.", "lt_more", [], ["lt_ember"])
	_p(n, "lt_quiet", "sys", "From Noor. Fourteen pages, single-spaced, about dust. The last line has been written by hand. 'I'm speaking to you again. I'd like you to know that it wasn't easy. If you go back, touch the wall for me. N.'", "lt_more", [], ["lt_quiet"])
	_p(n, "lt_mags", "sys", "A folded chart, with writing on the back. 'TO THE AMBASADOR. MAGS SAYS IF I WANT TO PRACTISE I SHOULD WRITE TO SOMEONE WHO WRITES BACK. SO YOU HAVE TO. HOW ARE YOU. I AM WELL. THE CAT IS WELL. WHAT IS RAIN FOR. FLEA.'", "", [
		["Write back.", "lt_mg_w", ["ro_wrote"]],
		["Later.", "lt_more"]], ["lt_mags"])
	_p(n, "lt_mg_w", "sys", "You write back. It takes you most of the evening. 'Dear Flea. I'm well. I've been thinking about your question. It isn't for anything. It's just what the sky does when it's full.' Quill finds a stamp. It's eighty years old, and it has a picture of rain on.", "lt_more")
	_b(n, "lt_exchange", [["ro_sale==card", "lt_ex_c"], ["", "lt_ex_1"]])
	_p(n, "lt_ex_c", "sys", "A receipt, from the Exchange, in a very careful hand. 'Received: one postcard. Undertaking discharged in full.' And beneath it, less carefully: 'It's got a PICTURE on. I've put it up at my desk. People come from first desk to look. Ilve.'", "lt_more", [], ["lt_exchange"])
	_p(n, "lt_ex_1", "sys", "From the Exchange, on very good paper: an itemised bill. 'To the Ambassador's silence, thirty-five minutes. To the use of one chair. To being looked at by a robot.' Every line has been crossed out, and at the bottom it says 'With compliments'.", "lt_more", [], ["lt_exchange"])
	_b(n, "lt_concord", [["protocol==yes", "lt_cs_y"], ["", "lt_cs_1"]])
	_p(n, "lt_cs_y", "sys", "No heading, and no official channel. A place, a date, and three lines. 'I am called here. Now you are told. They keep something like bees. I was stung. I have never been so happy to have nothing to declare. T.'", "lt_more", [], ["lt_concord"])
	_p(n, "lt_cs_1", "sys", "A stiff cream card, from the Station Chief. 'Ambassador. For your information: ninety-seven spoons. I've been to look at the odd one. It has been engraved, very small, on the back of the handle. It says: STILL COUNTING? Yours, A. Osei.'", "lt_more", [], ["lt_concord"])

# Which letters are waiting. Brink's was posted before the visit, or not at all.
static func post() -> Array:
	var b := []
	for w in WORLDS:
		b.append([w + "_done & !lt_" + w + (" & !rv_brink" if w == "brink" else ""), "lt_" + w])
	return b

static func weave(n: Dictionary) -> void:
	var fly: Array = n["rv_fly"]["ch"] # a chart, not a list: there is room
	for w in WORLDS:
		fly.insert(fly.size() - 1, { "t": NAMES[w] + ".", "if": OPEN[w], "to": "rv_go_" + w })
	var hub: Array = n["lt_hub"]["branch"]
	var more: Array = n["lt_more"]["branch"]
	for r in post():
		hub.insert(hub.size() - 1, r)
		more.insert(more.size() - 1, [r[0], "lt_more_q"])
	for c in n["ms_hub"]["ch"]:
		if c["to"] == "lt_hub":
			c["if"] += " | " + " | ".join(WORLDS.map(func(w): return w + "_done"))
