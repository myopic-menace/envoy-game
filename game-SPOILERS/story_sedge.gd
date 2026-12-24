extends RefCounted




static func missions() -> Dictionary:
	return {
		"s_speaker": { "title": "The Speaker of Lume", "text": "Lume asked first. The Speaker sits in the Tide House, the big round hall at the north end of the boardwalks." },
		"s_hathe": { "title": "Upriver", "text": "Hathe asked too. A ferry leaves from the pier beside the Tide House. The First Measurer sits in the Hall of Measures, on the upper terrace." },
		"s_listen": { "steps": ["met_thond", "ev>=3"], "title": "What the river says", "text": "Both cities have told you what they want. Neither has told you why the river behaves as it does. Walk. Look. Ask the old and the patient." },
		"s_source": { "steps": ["src_open", "src_done"], "title": "The Source", "text": "No natural river keeps time to the day. Kiran's courier is on the landing island in Lume and can reach the snowline." },
		"s_council": { "title": "Speak at the weir", "text": "When you are ready, ask the Speaker or the First Measurer to call both cities to the weir. Once you have spoken, it is spoken." },
		"s_rill": { "opt": true, "title": "Gate three", "text": "Someone jammed gate three of the weir with reed rope. Keeper Dagh is in the gatehouse on Hathe's upper terrace. The knots are a boatwright's." },
		"s_gift": { "opt": true, "steps": ["gift>=2"], "title": "A stone that floats", "text": "Orrin of Hathe has carved something for Sisi of Lume. She is usually underfoot in front of the Tide House." },
		"s_maren": { "opt": true, "title": "The fourth name", "text": "Maren Ostrow, Quill's fourth ambassador, lives in the house with the telescope at the west end of Lume." },
	}

static func journal() -> Dictionary:
	return {
		"w_sedge": { "cat": "Worlds", "world": "Sedge", "title": "Sedge", "text": "One long river from white highlands to a green delta. Two peoples share it: the Korr of Hathe above, the Ilu of Lume below. Breathable air, soft gravity, and no agreement about what 'soon' means." },
		"sp_ilu": { "cat": "Species", "world": "Sedge", "title": "The Ilu", "text": "Amphibious delta people. They live about fifteen years. Their frills flush with what they feel, so lying is mostly a waste of everyone's time. An Ilu promise means: before I die. That is not long." },
		"sp_korr": { "cat": "Species", "world": "Sedge", "title": "The Korr", "text": "Plated highland people. They live about three hundred years and count everything. A Korr promise means: for as long as the stone lasts. They find the Ilu dazzling, dear, and gone before the sentence ends." },
		"sp_varr": { "cat": "Species", "world": "Varr Meridian", "title": "The Varr", "text": "Tall, grey-green, gold-eyed. The Meridian does what the Outreach Service does, faster, and sends a bill. Their factors are courteous, well informed, and never in a hurry they haven't priced." },
		"p_tii": { "cat": "People", "world": "Sedge", "title": "Speaker Tii-Vess", "text": "Speaker of Lume for this season. Nine years old: middle-aged. Brave, impatient, funny. Will not live to see any agreement that takes ten years, and knows it." },
		"p_thond": { "cat": "People", "world": "Sedge", "title": "First Measurer Thond", "text": "Two hundred and forty. Keeps the Long Count. Grave, exact, not unkind. Planted the pines on the upper terrace ninety years ago and still calls them saplings." },
		"p_maren": { "cat": "People", "world": "Sedge", "title": "Maren Ostrow", "text": "Quill's fourth ambassador. Came to Sedge thirty years ago, wrote the Water Accord in a single season, and stayed against regulations. The Ilu call her the Old Tide. 'Still here. Still wrong about the river.'" },
		"p_sael": { "cat": "People", "world": "Varr Meridian", "title": "Factor Sael", "text": "A Meridian trader with a barge at Lume and a contract already drafted. Offers to buy the river's water rights and manage them impartially, for a fee, for ever." },
		"p_rill": { "cat": "People", "world": "Sedge", "title": "Rill", "text": "Boatwright of Lume, six years old: a young adult. Ties very good knots.", "more": [["rill_plan | named_rill", "Some of them are in places they shouldn't be."]] },
		"p_orrin": { "cat": "People", "world": "Sedge", "title": "Orrin", "text": "A Korr child of forty. Wears one string of Ilu shell beads. Each bead was a friend." },
		"p_sisi": { "cat": "People", "world": "Sedge", "title": "Sisi", "text": "An Ilu child, one year old, into everything. Her best friend is a Korr, who is forty and still not grown up.", "more": [["p_orrin", "Her mother was Orrin's best friend too, and her grandmother before that."]] },
		"p_wen": { "cat": "People", "world": "Sedge", "title": "Old Wen", "text": "Sixteen: impossibly old for an Ilu. Fishes the west bank. Knows the whole flood song, which almost nobody has time to learn." },
		"p_baru": { "cat": "People", "world": "Sedge", "title": "Archivist Baru", "text": "Keeper of the Long Archive: thirty-one centuries of flood tallies cut in slate. Kindly, dusty, and unwilling to let you say what the count doesn't." },
		"p_dagh": { "cat": "People", "world": "Sedge", "title": "Keeper Dagh", "text": "Keeper of the sluices. A hundred years old, forty of them spent beside five wheels. Stubborn the way a wall is stubborn." },
		"p_hesk": { "cat": "People", "world": "Sedge", "title": "Elder Hesk", "text": "One of the Korr who signed the Water Accord with Maren Ostrow. All the Ilu who signed it are long dead. Hesk remembers their names." },
		"a_regulator": { "cat": "Artifacts", "world": "Sedge", "title": "The Regulator", "text": "A machine of spiral glass at the river's source, older than either city. It has pulsed the floods every 412 days for at least three thousand years, and it is running down. It has a socket the size of a thumb." },
		"r_accord": { "cat": "Records", "world": "Sedge", "title": "The Water Accord", "text": "Written by Ambassador Ostrow. Hathe may finish its measuring weir; the floods are guaranteed 'for the lifetime of the signers'. The Ilu signers were all dead within twelve years. The Korr signers are all alive. When the weir was finished, five years ago, nothing in the Accord stopped Hathe closing it." },
		"r_count": { "cat": "Records", "world": "Sedge", "title": "The Long Count", "text": "Hathe's flood record. 412 days between floods, without variation, for thirty centuries. Sixty-one years ago it began to wander. The Measurers extended the curve: in about eighty years, no floods at all. They began the weir the next spring." },
		"r_song": { "cat": "Records", "world": "Sedge", "title": "The Flood Song", "text": "'Four hundred sleeps and twelve, the water keeps its word.' An Ilu counting song with a verse for every flood anyone remembers, and many nobody does. It takes most of an afternoon. For an Ilu, that is a real gift of time." },
		"r_sayings": { "cat": "Records", "world": "Sedge", "title": "Sayings of the river", "text": "Ilu: 'Plant reeds for yourself, mangroves for strangers.' 'A long story is a kind of theft.'  Korr: 'Measure twice a century.' 'The young are always right, briefly.'" },
	}

static func hint(s: Dictionary) -> String:
	if str(s.get("here", "")) == "weir" and s.get("met_dagh", false) and str(s.get("sluice", "")) == "":
		if not s.get("wlog", false):
			return "Dagh's log is on the bench by the door. Read it before you answer him."
		return "The log's rule: a gate is unloaded through the wheels that share its header. Which wheels are piped into wheel three?"
	if not s.get("met_tii", false):
		return "The Speaker is in the Tide House: the big round hall at the north end of the boardwalks, straight up the middle of Lume."
	if not s.get("met_thond", false):
		return "Hathe hasn't been heard yet. The ferry is on the pier just east of the Tide House. In Hathe, climb the stair to the upper terrace; the Hall of Measures is on the left."
	if not s.get("third", false):
		if int(s.get("ev", 0)) < 3:
			var open := []
			if not s.get("ev_pole", false):
				open.append("the tide pole inside the Tide House")
			if not s.get("ev_song", false):
				open.append("Old Wen, fishing on the west bank of Lume")
			if not s.get("ev_cores", false):
				open.append("Maren's notebooks, in the house with the telescope")
			if not s.get("ev_tally", false):
				open.append("the Long Archive in Hathe, lower terrace, west side")
			return "Something about this river doesn't add up, and I'd like three independent measurements before I say what. Still unread: " + "; ".join(PackedStringArray(open)) + "."
		return "I have enough measurements to say something uncomfortable. Talk to me."
	if not s.get("src_back", false):
		if str(s.get("loc_map", "")) == "source":
			return "The path runs up through the heather to the building in the snow. Kiran's courier will take us back down when we're done."
		return "Kiran's courier is on the landing island in Lume, beside the Wren. He's the one in the Service jacket trying to buy fish with a joke."
	if not s.get("sedge", ""):
		return "Either the Speaker or the First Measurer can call both cities to the weir. Before you do: Maren may have something to say, if you ask her properly."
	return "It's spoken. The ship is waiting."

static func nodes() -> Dictionary:
	var n := { }

	n["starmap_fly"] = { "who": "sys", "t": "{star_big}", "set": ["vd_seen_light"], "ch": [
		{ "t": "SEDGE: 'Two cities share one river.'", "if": "!sedge_done", "to": "sedge_go" },
		{ "t": "OUM: 'Our water is forgetting how to be water.'", "if": "!oum_done", "to": "u_go" },
		{ "t": "KILN: 'We do not need help. We need a witness.'", "if": "!kiln_done", "to": "k_go" },
		{ "t": "HALCYON DEEP: 'Something below us is singing.'", "if": "!halcyon_done", "to": "h_go" },
		{ "t": "GALA: 'Please send someone tall.'", "if": "!gala_done", "to": "g_go" },
		{ "t": "VERDANCE: 'A ruling is required.' (from the Service)", "if": "worlds>=2 & !verdance_done", "to": "vd_go" },
		{ "t": "EARTH: 'The Assembly is recalled. You are summoned.'", "if": "worlds>=3 & !earth_done", "to": "ea_go" },
		{ "t": "TESSERA. (Nobody has asked.)", "if": "earth_done & !tessera_done", "to": "tz_go" },
		{ "t": "The smaller lights. (Short calls.)", "to": "small_fly" },
		{ "t": "Return to a world you know.", "if": "worlds>=1", "to": "rv_fly" },
		{ "t": "Not yet.", "to": "" }] }
	n["starmap_wait"] = { "who": "quill", "t": "Those courses are still being plotted, Ambassador. The lights will keep. (More worlds arrive in a later build.)", "to": "" }
	n["starmap_here"] = { "who": "sys", "t": "Sedge fills the map: one river, drawn like a vein from the white highlands to the green delta. Two small lights on it, one high, one low.", "to": "" }
	n["sedge_go"] = { "who": "quill", "t": "Sedge. Eleven days. Both cities on that river sent the same request, word for word, about each other. I find that either very promising or not promising at all.", "ch": [
		{ "t": "Set the course.", "to": "sedge_go2" },
		{ "t": "Let me think.", "to": "" }] }
	n["sedge_go2"] = { "who": "sys", "bg": "space_transit", "set": ["loc=sedge", "j:w_sedge", "m:s_speaker", "m:s_maren"], "t": [
		"Eleven days. You read everything the Service has on Sedge. It is not much, and most of it was written by one person, thirty years ago.",
		"Her name is on the reports: Ambassador M. Ostrow. Her reports stop mid-year. Quill, asked about this, discovers a sudden need to recalibrate something aft."], "to": "sedge_go3" }
	n["sedge_go3"] = { "who": "sys", "bg": "sedge_arrival", "t": [
		"Sedge. The Wren comes down the river valley at dawn: a stone city stepped into the highlands, a great wall across the water below it, and far downstream a city of reeds on stilts.",
		"You set down on a mud island at the edge of the reed city. By the time the engines stop there are fifty people on the boardwalk, all talking at once, every one of them a different colour."], "to": "sedge_go4" }
	n["sedge_go4"] = { "who": "quill", "t": [
		"Lume. The Ilu. They live fifteen years, Ambassador, so please don't open with a long speech. The hatch is aft.",
		"One more thing. The fourth name on my panel lives here. I would prefer to mention it before she does."], "to": "" }
	n["hatch_sedge"] = { "who": "sys", "t": "The boarding hatch. Outside: reed smoke, river mud, and a great many voices.", "ch": [
		{ "t": "Step outside.", "to": "!warp:lume,51,47.3,d" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["helm_sedge"] = { "who": "quill", "t": "We don't leave while the request stands, Ambassador. That is the whole job. When you've spoken at the weir, the helm is yours.", "to": "" }
	n["comms_sedge"] = { "branch": [["kiran_here", "comms_sedge2"], ["", "comms_sedge1"]] }
	n["comms_sedge1"] = { "who": "sys", "t": "The long-range set. Nineteen days to Earth, nineteen back. Nobody is going to tell you what to do here. One old message from Noor: '{name}: rivers are just slow sentences. Read to the end.'", "to": "" }
	n["comms_sedge2"] = { "who": "sys", "t": "A short-range ping, repeated: 'COURIER KESTREL TO WREN. {name}, I'm on your island. Your robot says you found a clock. Bring boots. K.'", "to": "" }
	n["_hint"] = { "who": "quill", "t": "Ambassador.", "to": "" }
	n["qs_sedge"] = { "branch": [["", "e_quill_sedge"]] }


	n["e_quill_sedge"] = { "branch": [["!sedge_q1", "q_s_first"], ["ev>=3 & met_tii & met_thond & !third", "q_third"], ["", "q_s_hub"]] }
	n["q_s_first"] = { "who": "quill", "set": ["sedge_q1"], "t": [
		"Two things. The Speaker is in the big round hall to the north. The Ilu do not queue, so walk in.",
		"And Ambassador Ostrow's house is at the west end. The one with the telescope. She will pretend not to have seen us land."], "to": "" }
	n["q_s_hub"] = { "who": "quill", "t": "Go ahead, Ambassador. Quickly, if we're in Lume. As slowly as you like, if we're in Hathe.", "ch": [
		{ "t": "Where should I go next?", "to": "_hint" },
		{ "t": "What do you make of all this?", "to": "q_s_think" },
		{ "t": "Help me with Dagh's wheels.", "if": "met_dagh & !sluice", "to": "q_gate" },
		{ "t": "Tell me about Maren Ostrow.", "to": "q_s_maren" },
		{ "t": "Any proverbs for the occasion?", "to": "q_s_prov" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["q_gate"] = { "branch": [["!wlog", "q_gate0"], ["", "q_gate1"]] }
	n["q_gate0"] = { "who": "quill", "t": "Read the keeper's log first. It's on the bench by the door. Dagh's mother didn't write rules for decoration.", "to": "" }
	n["q_gate1"] = { "who": "quill", "t": "The log names the rule: a gate is unloaded through the wheels that share its header. So the only question is which wheels share three's header. The pipes will tell you.", "ch": [
		{ "t": "Plainer, please.", "to": "q_gate2" },
		{ "t": "That's enough. I'll work it out.", "to": "" }] }
	n["q_gate2"] = { "who": "quill", "t": "Wheels two and four are piped straight into three. One and five only feed their own gates. Ease two and four together, watch the needle, and only then the wedge.", "to": "" }
	n["q_s_think"] = { "branch": [["sedge", "q_t_done"], ["src_back", "q_t_back"], ["third", "q_t_third"], ["met_tii & met_thond", "q_t_both"], ["met_tii", "q_t_tii"], ["", "q_t_none"]] }
	n["q_t_none"] = { "who": "quill", "t": "I make nothing of it yet. We've heard no one. I've been wrong on four worlds by having an opinion before the hatch opened.", "to": "" }
	n["q_t_tii"] = { "who": "quill", "t": "I think the Speaker is telling the truth, and that we have heard exactly half of it. The ferry is by the Tide House.", "to": "" }
	n["q_t_both"] = { "who": "quill", "t": [
		"Both of them are right, which is the worst case. A Korr 'soon' is an Ilu 'never'. Neither is lying about the calendar.",
		"But I keep looking at the numbers and thinking the river itself is odd. I'd like measurements. Old ones. From people who don't agree with each other."], "to": "" }
	n["q_t_third"] = { "who": "quill", "t": "I think we are about to find out what this river is. Kiran's courier is on the island. Bring the fragment. Call it a hunch; I don't have those, so it must be something else.", "to": "" }
	n["q_t_back"] = { "who": "quill", "t": [
		"Now you know one thing more than anyone on this river. That has never once made a decision easier.",
		"Ambassador Ostrow knew one thing more than they did, too, thirty years ago. I'd talk to her before the weir."], "to": "q_read" }
	n["q_t_done"] = { "who": "quill", "t": "It's spoken. I'll tell you in thirty years whether it was right. That isn't a joke. I will.", "to": "" }
	n["q_s_maren"] = { "branch": [["met_maren", "q_m_after"], ["", "q_m_before"]] }
	n["q_m_before"] = { "who": "quill", "t": [
		"She was the best of my four. She wrote an accord here in a single season and both cities signed it. Regulations say: then you leave.",
		"She told me to take the ship home without her. I did. I have not found a file for how I felt about it, so it stays in the general folder."], "to": "" }
	n["q_m_after"] = { "who": "quill", "t": "She looks well. Older. I calculated she would be. The calculation was not adequate preparation.", "to": "" }
	n["q_s_prov"] = { "who": "quill", "set": ["j:r_sayings"], "t": [
		"The Ilu say: 'Plant reeds for yourself, mangroves for strangers.' A mangrove takes longer to grow than an Ilu takes to live.",
		"The Korr say: 'The young are always right, briefly.' I've been asked not to repeat that one downriver."], "to": "" }
	n["q_third"] = { "who": "quill", "urgent": true, "set": ["third", "kiran_here", "m:s_source", "md:s_listen"], "t": [
		"Ambassador. I've put the measurements side by side. The pole, the song, the cores, the tallies. Whichever three you like: they agree.",
		"Four hundred and twelve days between floods. Not about four hundred and twelve. Exactly. For three thousand years. Then, sixty-one years ago, it begins to stumble.",
		"Rivers don't keep time to the day. Weather doesn't. Nothing natural does. Something upstream has been keeping this river's appointments, and it is getting tired."], "to": "q_third_k" }
	n["q_third_k"] = { "branch": [["met_friends | p_kiran", "q_third2"], ["", "q_third2n"]] }
	n["q_third2n"] = { "who": "quill", "t": [
		"The source is above the snowline. The Wren is too heavy for the ledge. However: a courier's beacon has been pinging us for an hour, and I recognise the flying. It's showing off.",
		"Kiran Vale is on our island. Your year, Courier Corps, ranked fifth. According to your file, you and he and Noor Halabi were once lost in a hedge together, so I expect he'll say hello.",
		"And bring the fragment from its cradle. I've taken the liberty of putting it in your pocket. It was warm."], "to": "" }
	n["q_third2"] = { "who": "quill", "t": [
		"The source is above the snowline. The Wren is too heavy for the ledge. However: a courier's beacon has been pinging us for an hour, and I recognise the flying. It's showing off.",
		"Kiran Vale is on our island. And bring the fragment from its cradle. I've taken the liberty of putting it in your pocket. It was warm."], "to": "" }


	n["e_tii"] = { "branch": [["sedge", "tii_done"], ["met_tii & met_thond", "tii_ready"], ["met_tii", "tii_again"], ["", "tii_1"]] }
	n["tii_1"] = { "who": "tii", "set": ["met_tii", "j:p_tii", "j:sp_ilu", "md:s_speaker", "m:s_hathe"], "t": [
		"You're the ambassador! You're so TALL. Sit. No, stand, it's quicker. I'm Tii-Vess. I speak for Lume until the reeds turn, and then someone else does.",
		"Here it is, short. The river floods once a year. The flood brings silt for the reeds and it wakes the eggs in the nursery. No flood: no reeds, no hatching.",
		"The Korr built a wall. Four years ago they shut it. Four floods, kept. They say it's for a drought. In EIGHTY years. Go and tell them to open it."], "ch": [
		{ "t": "I can't promise that. I haven't heard Hathe yet.", "set": ["ti+1", "tii_honest"], "to": "tii_honest" },
		{ "t": "I'll get your flood back.", "set": ["tii_promise"], "to": "tii_promise" },
		{ "t": "How long can Lume last without it?", "to": "tii_howlong" }] }
	n["tii_honest"] = { "who": "tii", "t": "Hah! Good. Promises take too long anyway. Go and hear them. Take the ferry, it's by my hall. Then come back and tell me what's TRUE. I can work with true.", "to": "tii_2" }
	n["tii_promise"] = { "who": "tii", "t": "...Everyone's frills go that colour when they say that. The Old Tide promised too. Go on. Hear Hathe. Then come and promise me again, if you still can.", "to": "tii_2" }
	n["tii_howlong"] = { "who": "tii", "t": [
		"The eggs in the nursery are four years old. They sleep in the cool until a flood wakes them. After five years they don't wake.",
		"So: one more year. I'm nine. If I'm lucky I have six. Do not bring me a ten-year plan, ambassador. I will be a story by then, and not a long one."], "ch": [
		{ "t": "I can't promise anything until I've heard Hathe.", "set": ["ti+1", "tii_honest"], "to": "tii_honest" },
		{ "t": "I'll get your flood back.", "set": ["tii_promise"], "to": "tii_promise" }] }
	n["tii_2"] = { "who": "quill", "t": "Noted for the record: she gave us the whole problem in under a minute. I've sat through opening statements longer than her childhood.", "to": "" }
	n["tii_again"] = { "who": "tii", "t": "Still here? The ferry's by my hall! Go, go. I'm not getting younger. Nobody is, but I'm doing it faster than you.", "ch": [
		{ "t": "A boatwright named Rill is planning to break the weir gate.", "if": "rill_plan & !tii_rill & !rill==calm", "to": "tii_rill" },
		{ "t": "On my way.", "to": "" }] }
	n["tii_ready"] = { "branch": [["tii_promise & !tii_again", "tii_prom"], ["", "tii_ready2"]] }
	n["tii_prom"] = { "who": "tii", "t": "You've heard them. So. You said you'd get my flood back, before you'd met a single Korr. I said come and promise me again, if you still can. Can you?", "ch": [
		{ "t": "Yes. I'll get your flood back.", "set": ["tii_again=yes"], "to": "tii_prom_y" },
		{ "t": "No. I said it too soon.", "set": ["tii_again=no", "ti+1"], "to": "tii_prom_n" }] }
	n["tii_prom_y"] = { "who": "tii", "t": "...Huh. Same words, different face. You look like somebody carrying eggs. Good. Carry them.", "to": "tii_ready2" }
	n["tii_prom_n"] = { "who": "tii", "t": "Hah! There it is. That's the best thing anyone's taken back all year. I'm still furious. I'll be done by lunch.", "to": "tii_ready2" }
	n["tii_ready2"] = { "who": "tii", "t": "You've heard them. I can see it, you've gone all slow and careful. Well?", "ch": [
		{ "t": "A boatwright named Rill is planning to break the weir gate.", "if": "rill_plan & !tii_rill & !rill==calm", "to": "tii_rill" },
		{ "t": "I'm ready to speak. Call both cities to the weir.", "to": "council_gate" },
		{ "t": "Not yet. I'm still looking.", "to": "tii_wait" }] }
	n["tii_wait"] = { "who": "tii", "t": "Look fast.", "to": "" }
	n["tii_rill"] = { "who": "tii", "set": ["rill=told", "tii_rill", "md:s_rill"], "t": [
		"...Rill. Of course it's Rill. His mother tied the knots that hold this hall up.",
		"I'll stop him. I'll have to stop him in front of everyone, and they'll hate me for it, and they'll be half right. You were here an afternoon, ambassador. Next time bring it to him first."], "to": "" }
	n["tii_done"] = { "who": "tii", "t": "It's spoken. Go on. Whatever happens next, we're the ones who'll be here for it.", "to": "" }
	n["e_reader"] = { "who": "ilu", "t": "I read the pole. Every dawn, same as my mother did, same as hers. It's a short job lately. The water's wherever the Korr left it.", "to": "" }
	n["e_pole"] = { "branch": [["ev_pole", "pole_again"], ["", "pole_1"]] }
	n["pole_1"] = { "who": "sys", "set": ["ev_pole", "ev+1", "m:s_listen"], "t": [
		"The tide pole. Every flood for two hundred years has left a notch at its high-water line. There are a great many notches.",
		"They are all at the same height. Not nearly. Exactly: you could lay a ruler across two centuries of them. Above the last one, four years of smooth wood."], "to": "pole_2" }
	n["pole_2"] = { "who": "quill", "t": "Hm. Rivers are not usually so punctual about their height. I'd like to know if they've been as punctual about their dates.", "to": "" }
	n["pole_again"] = { "who": "sys", "t": "Two hundred notches in a perfectly straight line. Then nothing.", "to": "" }
	n["e_pole_out"] = { "who": "sys", "t": "A tide pole on the plaza, for anyone who can't be bothered to go inside and check. The waterline is a hand below the lowest mark.", "to": "" }
	n["e_beads"] = { "who": "sys", "t": "Strands of shell beads hang the whole width of the hall: one strand for every Speaker of Lume. A Speaker serves one season. There are thousands of strands. The oldest have worn to thread.", "to": "" }


	n["e_sisi"] = { "branch": [["gift>=2", "sisi_after"], ["gift>=1", "sisi_gift"], ["", "sisi_1"]] }
	n["sisi_v1"] = { "who": "sys", "set": ["sisi_left"], "t": "Sisi is standing next to your bunk. The hatch was shut. She doesn't seem to have thought that it applied to her.", "to": "sisi_v2" }
	n["sisi_v2"] = { "who": "sisi", "t": "I knocked! Then I came in. I RAN. You walk so slowly. Is this your whole house? Where's the rest of it?", "ch": [
		{ "t": "That's all there is.", "to": "sisi_v3a" },
		{ "t": "Did anybody say you could come in?", "to": "sisi_v3b" }] }
	n["sisi_v3a"] = { "who": "sisi", "t": "But you're so BIG. Do you fold?", "to": "sisi_v4" }
	n["sisi_v3b"] = { "who": "sisi", "t": "The floating one did! I said 'Can I come in?' and I came in, and it said 'Good morning'.", "to": "sisi_v3c" }
	n["sisi_v3c"] = { "who": "quill", "t": "I did say 'Good morning'. I've gone over it since, and I can see how it was taken.", "to": "sisi_v4" }
	n["sisi_v4"] = { "who": "sisi", "t": "I've looked at everything. The bed's good. The chair goes round. There's a button that goes BEEP, and then the floating one says 'Please'. What does THIS one do?", "ch": [
		{ "t": "That's the lights.", "to": "sisi_v5a" },
		{ "t": "That records my reports.", "to": "sisi_v5b" }] }
	n["sisi_v5a"] = { "who": "sys", "t": "The lights go off. The lights go on. This continues for longer than you would have thought there was any more to learn from it.", "to": "sisi_v6" }
	n["sisi_v5b"] = { "who": "sys", "t": "She leans right in. 'HELLO. I'm SISI. I'm ONE. The chair goes round.' She lets go of the button. In a few weeks' time it will be on the Director's desk, and it'll be the clearest report that she's had all year.", "to": "sisi_v6" }
	n["sisi_v6"] = { "who": "sisi", "t": "I've got to go now, I've got the whole rest of the day. It's a good house. It's got no smell, though. I'll bring you one.", "to": "sisi_v7" }
	n["sisi_v7"] = { "who": "quill", "t": "She's gone off with a teaspoon, Ambassador, and there's a pebble where it was. I believe that we've traded.", "to": "" }
	n["sisi_1"] = { "who": "sisi", "set": ["j:p_sisi"], "t": [
		"You're the tall slow one! Are you old? You LOOK old. I'm one. I'm going to be Speaker when I'm eight.",
		"My best friend is a Korr. He's forty and he's STILL not grown up. He says when he's big he'll show me the top of the mountain. I'll be so old by then. Like six."], "to": "" }
	n["sisi_gift"] = { "who": "sisi", "set": ["gift=2", "ti+1", "j:p_sisi"], "t": [
		"From ORRIN? Give it give it. It's a stone. It's a stone that FLOATS! He made a stone float! He's so slow and he's so clever.",
		"Wait. Wait there. Take him this. It's my grandmother's bead. She was his friend first. She died when I was little. Last spring.",
		"Tell him it's for his string. Tell him I said he has to come and get the next one himself."], "to": "" }
	n["sisi_after"] = { "who": "sisi", "t": "Did you give him the bead? Did he do the thing where he goes quiet for ages? That means he likes it.", "to": "" }
	n["e_sell_a"] = { "branch": [["loc==sedge & !mg_catch", "sell_a0"], ["loc==sedge & sell_a_told", "sell_a_again"], ["", "sell_a"]] }
	n["sell_a0"] = { "who": "ilu", "t": "Fish! Fresh this morning. That one's from yesterday, I sell it as an antique. You've got two hands. Are you using them?", "ch": [
		{ "t": "Not just now. What do you need?", "to": "sell_a1" },
		{ "t": "I'm afraid so.", "to": "sell_a" }] }
	n["sell_a1"] = { "who": "ilu", "t": "Hold this basket. That's my boat, there, and she's full, and I've got until the sun's over the pole. I'll throw. You catch. If it's got claws, that's Pinch, she's not for sale.", "ch": [
		{ "t": "Ready.", "to": "!mini:catch>sell_a2" },
		{ "t": "Perhaps later.", "to": "" }] }
	n["sell_a2"] = { "branch": [["mg_catch>=80", "sell_a_w"], ["mg_catch>=45", "sell_a_m"], ["", "sell_a_l"]] }
	n["sell_a_w"] = { "who": "ilu", "set": ["sell_a_told"], "t": "The whole boat! I've never sold a whole boat before breakfast. What do I do NOW? I've got the entire rest of the day. I'm going to sit down. I've always wondered about it.", "to": "sell_a_q" }
	n["sell_a_m"] = { "who": "ilu", "set": ["sell_a_told"], "t": "Good hands! Wet, but good. My mother caught for me, and I caught for her mother. You're the first who's been taller than the boat.", "to": "sell_a_q" }
	n["sell_a_l"] = { "who": "ilu", "set": ["sell_a_told"], "t": "Some for the basket and some for the river. That's only fair, it's the river's boat as well. Come back tomorrow! No? Come back in a bit, then!", "to": "sell_a_q" }
	n["sell_a_q"] = { "who": "quill", "t": "You've a fish in your pocket, Ambassador. I'd have said so sooner, but it seemed settled.", "to": "" }
	n["sell_a_again"] = { "who": "ilu", "t": "My catcher! Look, everybody, it's my catcher! ...They're not looking. They've got fish to sell. You want a flood cake? Free. No flood in it. It's just the name now.", "to": "" }
	n["sell_a"] = { "who": "ilu", "t": "Fish! Fresh this morning. That one's from yesterday, I sell it as an antique. You want a flood cake? No flood in it. It's just the name now.", "to": "" }
	n["e_sell_b"] = { "who": "ilu2", "t": "Is it true your people live eighty floods? EIGHTY? What do you do with it all?", "ch": [
		{ "t": "Mostly we put things off.", "to": "sell_b1" },
		{ "t": "We're still working that out.", "to": "sell_b2" }] }
	n["sell_b1"] = { "who": "ilu2", "t": "Hah! The Korr do that too. I had a Korr customer once. He's still deciding. My daughter will have to wrap it for him.", "to": "" }
	n["sell_b2"] = { "who": "ilu2", "t": "Well, hurry up. That's my advice to every species. Free of charge. The fish is not free of charge.", "to": "" }
	n["e_ilu_1"] = { "who": "ilu", "t": "A Korr said 'good morning' to my mother once. She used to say she grew old waiting for the 'morning'. She loved him for it, mind. They make you feel like you'll last.", "to": "" }
	n["e_ilu_2"] = { "who": "ilu2", "t": "You've come to see the Old Tide? She was old when my great-grandmother hatched. She fixed the river once. It's not her fault it didn't stay fixed. Nothing does. We don't.", "to": "" }
	n["e_ilu_3"] = { "who": "ilu", "t": "The trader on the blue barge pays in metal. You can't eat metal. 'Wait,' he says, 'it will be worth more.' WAIT. He says that to an Ilu. To our faces.", "to": "" }
	n["e_herbs"] = { "who": "sys", "t": "Pots of thyme and mint from a planet eleven days away, thriving in river mud. A brass telescope on the roof points not at the sky but upriver, at the weir.", "to": "" }
	n["e_reedhouse"] = { "who": "sys", "t": "Reed houses, rewoven every few years by whoever lives there next. Nothing in Lume is older than a grandmother except the Tide House and the stories.", "to": "" }
	n["e_rack"] = { "who": "sys", "t": "Drying racks. About a third full. The fish are small this year, and were small last year.", "to": "" }
	n["e_nets"] = { "who": "sys", "t": "Nets, mended and mended again. A row of tiny shells is woven into the edge of each. It doesn't catch more fish. It's just nicer.", "to": "" }
	n["e_bargesign"] = { "who": "sys", "t": "A neat enamel plate, in four scripts: 'MERIDIAN FACTORAGE. Fair dealing. Patient terms.' The Ilu version has been scratched to read: 'Patient germs.'", "to": "" }
	n["e_ferry_lume"] = { "branch": [["!met_tii", "ferry_notyet"], ["", "ferry_up"]] }
	n["ferry_notyet"] = { "who": "ilu", "t": "Upriver? Not till you've seen the Speaker. She'll have my frills. Big round hall, right there.", "to": "" }
	n["ferry_up"] = { "who": "ilu", "t": "Hathe? Half a day against the current. I'll sing. You don't have to listen. Everyone listens.", "ch": [
		{ "t": "Take me upriver.", "set": ["been_hathe"], "to": "ferry_up2" },
		{ "t": "Not now.", "to": "" }] }
	n["ferry_up2"] = { "who": "sys", "t": "The reeds give way to stone banks. The air cools. Ahead, the weir closes the valley like a hand across a mouth, and above it a city climbs the mountain in steps.", "to": "!warp:hathe,31,45.3,u" }
	n["e_ferry_hathe"] = { "who": "ilu", "t": "Back down to Lume? It's quicker with the current. Everything's quicker downriver.", "ch": [
		{ "t": "Take me to Lume.", "to": "ferry_down2" },
		{ "t": "Not yet.", "to": "" }] }
	n["ferry_down2"] = { "who": "sys", "t": "The current takes the boat. What little current there is.", "to": "!warp:lume,43.5,11.2,d" }


	n["e_wen"] = { "branch": [["ev_song", "wen_after"], ["met_wen", "wen_ask"], ["", "wen_1"]] }
	n["wen_1"] = { "who": "wen", "set": ["met_wen", "j:p_wen"], "t": [
		"Sit, tall one. The fish aren't coming, so we have time. I'm sixteen. Yes. Sixteen. I've outlived three Speakers who were my grandchildren.",
		"Do you know the flood song? No. Nobody does, now. It has a verse for every flood. It takes till the light goes. Who has an afternoon?"], "to": "wen_ask" }
	n["wen_ask"] = { "who": "wen", "t": "Will you hear it? All of it? I won't start if you're going to leave in the middle. That's worse than not starting.", "ch": [
		{ "t": "I'll stay for all of it.", "set": ["ev_song", "ev+1", "ti+1", "j:r_song", "m:s_listen"], "to": "wen_song" },
		{ "t": "Just tell me how it goes.", "set": ["ev_song", "ev+1", "j:r_song", "m:s_listen"], "to": "wen_short" },
		{ "t": "Another time.", "to": "" }] }
	n["wen_song"] = { "who": "sys", "t": [
		"She sings. It is not beautiful: it is a list. Each verse a flood, a Speaker's name, what the water brought. 'Four hundred sleeps and twelve, the water keeps its word.'",
		"The same line closes every verse. Four hundred and twelve. Four hundred and twelve. The light goes amber, then red. A small crowd has gathered and gone quiet.",
		"When she finishes, an Ilu child is asleep against your boot, and Old Wen looks, briefly, about nine."], "to": "wen_song2" }
	n["wen_song2"] = { "who": "wen", "t": "There. Now two of us know it, and one of us will last. That's all I wanted from today. Four hundred sleeps and twelve. It never once came early. Odd, for water.", "to": "" }
	n["wen_short"] = { "who": "wen", "t": "Hm. In a hurry, at your age. It goes: 'Four hundred sleeps and twelve, the water keeps its word.' Every verse ends so. It never came early, never late. There. That's the short of it.", "to": "" }
	n["wen_after"] = { "who": "wen", "t": "Four hundred sleeps and twelve. You'll be humming it for years. You have years. Lucky.", "to": "" }


	n["e_nolo"] = { "branch": [["seen_nursery", "nolo_after"], ["", "nolo_1"]] }
	n["nolo_1"] = { "who": "ilu2", "t": [
		"Softly, please. They can't hear, but I like to think they can. I'm Nolo. I keep the nursery.",
		"Every pool is a year's eggs. They sleep in the cool water until flood-silt comes through the channels and wakes them. No flood, they sleep on."], "ch": [
		{ "t": "May I look?", "set": ["seen_nursery", "ti+1"], "to": "nolo_2" },
		{ "t": "How long can they sleep?", "to": "nolo_3" }] }
	n["nolo_3"] = { "who": "ilu2", "t": "Five years, the stories say. Nobody's ever had to find out. The far pool is four.", "ch": [
		{ "t": "May I look?", "set": ["seen_nursery", "ti+1"], "to": "nolo_2" },
		{ "t": "Thank you. I'll leave them be.", "set": ["seen_nursery"], "to": "" }] }
	n["nolo_2"] = { "who": "ilu2", "t": [
		"This pool. Look how they glow. That's four hundred children, about. Mine are in there. I've never met them.",
		"I'm seven. If they wake next spring I'll know them for a few years. If they wake the spring after, I won't. That's all. That's the whole of it."], "to": "" }
	n["nolo_after"] = { "who": "ilu2", "t": "Still sleeping. I sing them the short songs. I haven't time for the long ones.", "to": "" }
	n["e_eggs"] = { "who": "sys", "t": "Eggs the size of a fist, each with a slow gold light inside, like a lamp seen through honey. This pool has been waiting four years.", "to": "" }
	n["e_eggs2"] = { "who": "sys", "t": "A pool of sleeping eggs in cool, clear water. Silt channels in the floor run to every pool. They are dry.", "to": "" }


	n["e_rill"] = { "branch": [["sedge", "rill_done"], ["named_rill & !rl_named", "rill_named"], ["rill==calm", "rill_calm2"], ["rill==told", "rill_told2"], ["rill==left", "rill_left2"], ["rill_plan", "rill_decide"], ["", "rill_1"]] }
	n["rill_named"] = { "who": "rill", "set": ["rl_named"], "t": [
		"You gave their keeper my name. Don't say you didn't. He sent a note down on the ferry. I thought, that's it, that's me in their measures until I'm dead.",
		"It says: 'What do you call the second knot?' That's all. That's the whole note. I've been angry with that man since the spring, and now I've got to write him a LETTER."], "to": "e_rill" }
	n["rill_1"] = { "who": "rill", "set": ["met_rill", "j:p_rill"], "t": "Mind the hull. She's wet. ...You're the one from the sky. Come to tell us to be patient?", "ch": [
		{ "t": "That's a beautiful boat.", "to": "rill_boat" },
		{ "t": "Gate three. Reed rope and a hardwood wedge. Your knots?", "if": "saw_jam", "to": "rill_caught" },
		{ "t": "I've come to listen.", "to": "rill_listen" }] }
	n["rill_listen"] = { "who": "rill", "t": "Then listen to this: I'm six. I've built nine boats. None of them has ever been lifted off its stand by a flood, the way my mother's were. I launch them by hand. It isn't the same.", "ch": [
		{ "t": "That's a beautiful boat.", "to": "rill_boat" },
		{ "t": "Gate three. Reed rope and a hardwood wedge. Your knots?", "if": "saw_jam", "to": "rill_caught" }] }
	n["rill_boat"] = { "who": "rill", "t": [
		"...She is, isn't she. Flood-keel. Built to ride the spring water over the bars. Nowhere to ride it.",
		"You're all right. So I'll tell you, and you can do what you like. Some of us went up and stopped a wheel in their wall. Reed rope. My knots."], "to": "rill_plan" }
	n["rill_caught"] = { "who": "rill", "t": "...You've been in their gatehouse. Yes. Mine. Good, aren't they? Forty turns and a wedge. Their keeper's been swearing at it for a month.", "to": "rill_plan" }
	n["rill_plan"] = { "who": "rill", "set": ["rill_plan", "m:s_rill"], "t": "That was to make them listen. They didn't. So in three nights we go back and knock the pin out of gate three. Whole gate drops. Lume gets its flood. All of it. At once.", "to": "rill_decide" }
	n["rill_decide"] = { "who": "rill", "t": "Well? You going to stop me?", "ch": [
		{ "t": "A year of water at once will smash the nursery flat.", "if": "know_surge", "set": ["rill=calm", "ti+1", "md:s_rill"], "to": "rill_calm" },
		{ "t": "Give me three days before you do anything.", "set": ["rill=calm", "md:s_rill"], "to": "rill_wait" },
		{ "t": "I have to tell the Speaker.", "set": ["rill=told"], "to": "rill_told" },
		{ "t": "I didn't hear that.", "set": ["rill=left"], "to": "rill_left" }] }
	n["rill_calm"] = { "who": "rill", "t": [
		"...All at once. I thought of it as a flood. I didn't think of it as a wall of water.",
		"The eggs. My sister's in that pool. Not born yet, and I nearly... All right. All right. I'll pull the others back. You'd better have something better, sky-walker."], "to": "" }
	n["rill_wait"] = { "who": "rill", "t": "Three days. Do you know how long three days is? I was younger three days ago. ...Fine. Three. Because of the boat thing.", "to": "" }
	n["rill_told"] = { "who": "rill", "t": "Then tell her. She'll stop us, and the eggs'll sleep another year, and you'll go home and live eighty floods. Mind the hull on your way out.", "to": "" }
	n["rill_left"] = { "who": "rill", "t": "Hah. Didn't think the sky people had it in them.", "to": "" }
	n["rill_calm2"] = { "who": "rill", "t": "I'm waiting. I'm bad at it. Whatever you're doing, do it faster.", "to": "" }
	n["rill_told2"] = { "branch": [["tii_rill", "rill_told3"], ["", "rill_told4"]] }
	n["rill_told3"] = { "who": "rill", "t": "The Speaker took my ropes. In front of everyone. Don't talk to me.", "to": "" }
	n["rill_told4"] = { "who": "rill", "t": "Well? Go and tell her, then. Big round hall. I'm not going to run. Where would I run to? It's all boardwalk.", "to": "" }
	n["rill_left2"] = { "who": "rill", "t": "Three nights. You didn't hear that either.", "to": "" }
	n["rill_done"] = { "who": "rill", "t": "So that's that. I've a hull to finish, either way.", "to": "" }
	n["e_boat"] = { "who": "sys", "t": "A reed hull on its stand, ribs like a fish. The keel is deep and curved: a boat for fast spring water. The slip below it opens onto a river that hasn't risen in four years.", "to": "" }
	n["e_btools"] = { "who": "sys", "t": "Mallets, awls, coils of reed rope in six thicknesses. The thickest coil is short by about forty turns.", "to": "" }
	n["e_slip"] = { "who": "sys", "t": "The launching slip. A row of old high-water stains on the posts, all at exactly the same height, and well above the water.", "to": "" }


	n["e_maren"] = { "branch": [["sedge", "maren_done"], ["src_back & !maren_asked & met_maren", "maren_back"], ["met_maren", "maren_hub"], ["", "maren_1"]] }
	n["maren_1"] = { "who": "maren", "set": ["met_maren", "j:p_maren", "md:s_maren"], "t": "Q-11. You kept the dent.", "to": "maren_1b" }
	n["maren_1b"] = { "who": "quill", "t": "Ambassador Ostrow. You kept the planet.", "to": "maren_1c" }
	n["maren_1c"] = { "who": "maren", "t": [
		"So they've sent a fifth. Sit. Don't touch the charts, they're wrong, I'm fixing them. I've been fixing them for thirty years.",
		"You'll want to know what to do. I won't tell you. I told them what to do once. Look out of the window."], "to": "maren_1d" }
	n["maren_1d"] = { "branch": [["src_back & !maren_asked", "maren_back"], ["", "maren_hub"]] }
	n["maren_hub"] = { "who": "maren", "t": "Ask, then.", "ch": [
		{ "t": "Tell me about the Water Accord.", "to": "maren_accord" },
		{ "t": "Hesk says you wrote 'the lifetime of the signers'.", "if": "ev_accord & !maren_clause", "to": "maren_clause" },
		{ "t": "Why did you stay?", "to": "maren_stay" },
		{ "t": "You've measured this river for thirty years. May I see?", "if": "!ev_cores", "to": "maren_cores" },
		{ "t": "Quill never talks about you.", "if": "!maren_quill", "to": "maren_quill" },
		{ "t": "I'll leave you to your charts.", "to": "" }] }
	n["maren_accord"] = { "who": "maren", "set": ["j:r_accord"], "t": [
		"When I came, Hathe had thirty years of wall across half the valley. To measure the flow, they said. Lume thought they'd steal the river. There were knives out on the ferry.",
		"I wrote them an accord in one season. Hathe may finish. The floods are guaranteed. Both cities signed. I was so proud I could hardly sleep.",
		"I'd made peace. I, personally. That should have been the warning."], "to": "maren_hub" }
	n["maren_clause"] = { "who": "maren", "set": ["maren_clause"], "t": [
		"...Yes. 'Guaranteed for the lifetime of the signers.' I thought that was generous. A lifetime! I was thinking of my own.",
		"The Ilu signers were dead in twelve years. The Korr signers will outlive this house. The Korr kept every word. They always do. I simply wrote the wrong words.",
		"Nobody lied. Nobody cheated. I measured a promise in human years and handed it to two peoples who aren't."], "to": "maren_hub" }
	n["maren_stay"] = { "who": "maren", "t": [
		"Regulations say you leave when the work's done. I knew by the second year that it wasn't done; it was only quiet.",
		"You don't walk away from something you've broken because a rule says your visit's over. Or perhaps you do. Perhaps that's the better way. I've had thirty years and I still can't tell you."], "to": "maren_hub" }
	n["maren_cores"] = { "who": "maren", "set": ["ev_cores", "ev+1", "m:s_listen"], "t": [
		"Silt cores. I drive a tube into the delta mud and pull up the floods, one layer a year, like tree rings. That shelf is four thousand years.",
		"Every layer the same thickness. Every one. I used to show visitors. 'Look how well behaved our river is.' Thirty years and I never asked why.",
		"Take the notebooks. Find out what I was too pleased with myself to wonder."], "to": "maren_hub" }
	n["maren_quill"] = { "who": "maren", "set": ["maren_quill"], "t": "I ordered it to take the ship home without me. It's the only order of mine it ever resented.", "to": "maren_quill2" }
	n["maren_quill2"] = { "who": "quill", "t": "I did not resent it. I filed it.", "to": "maren_quill3" }
	n["maren_quill3"] = { "who": "maren", "t": "Under what?", "to": "maren_quill4" }
	n["maren_quill4"] = { "who": "quill", "t": "...Under 'resented'. It is a small folder. You are most of it.", "to": "maren_hub" }
	n["maren_back"] = { "branch": [["reg==none", "maren_back_n"], ["", "maren_back_w"]] }
	n["maren_back_n"] = { "who": "maren", "t": [
		"You've been up the mountain. I can see it on you. I got as far as the heather, once. My instruments went strange and I told myself I'd go back in spring.",
		"A machine. All this time. Every layer in my cores, every notch on their pole. A machine keeping an appointment. And you left it alone. Why?"], "ch": [
		{ "t": "It's their river. They should decide what's done to it.", "to": "maren_ask" },
		{ "t": "I wasn't sure I had the right.", "to": "maren_ask" }] }
	n["maren_back_w"] = { "who": "maren", "t": [
		"I felt it. The whole house hummed. The water in my kettle stood up in a ring. You woke something.",
		"A machine. All this time. And you've mended it for them. In an afternoon. Without asking. ...I'm not scolding. I'm recognising."], "to": "maren_ask" }
	n["maren_ask"] = { "who": "maren", "set": ["maren_asked"], "t": "So. You'll go to the weir and speak. What do you want from me, Ambassador?", "ch": [
		{ "t": "Come and tell them. You wrote the Accord. They should hear it from you.", "set": ["maren_speaks"], "to": "maren_yes" },
		{ "t": "Nothing. You've done enough here.", "to": "maren_no" },
		{ "t": "Tell me what to do.", "to": "maren_refuse" }] }
	n["maren_yes"] = { "who": "maren", "t": [
		"...Thirty years I've waited for someone to ask me that instead of asking me to fix it.",
		"Yes. I'll stand up at the weir and say what I got wrong, in front of Korr who signed it and Ilu whose great-grandparents did. Then I'll sit down and shut up. That's the part I never managed."], "to": "" }
	n["maren_no"] = { "who": "maren", "t": "...Yes. I suppose I have. That's fair. It's more than fair. Go on, then.", "to": "" }
	n["maren_refuse"] = { "who": "maren", "t": "No. I'd be right, probably. I was right last time. Ask me something else.", "ch": [
		{ "t": "Come and tell them. You wrote the Accord. They should hear it from you.", "set": ["maren_speaks"], "to": "maren_yes" },
		{ "t": "Nothing, then. You've done enough here.", "to": "maren_no" }] }
	n["maren_done"] = { "who": "maren", "t": "It's spoken. Now comes the long part. I know something about the long part.", "to": "" }
	n["e_charts"] = { "who": "sys", "t": "River charts, layered four and five deep. Each is corrected in a different ink, then corrected again. In one corner, small and old: 'Source? Go back in spring.' The ink has faded to brown.", "to": "" }
	n["e_mdesk"] = { "who": "sys", "t": "Notebooks. Silt depths, flow rates, thirty years of tide readings in a hand that starts confident and upright and slowly begins to lean.", "to": "" }
	n["e_mcomm"] = { "who": "sys", "t": "An Outreach Service comm set, thirty years out of date, dusted more carefully than anything else in the room. One light is still on. It is tuned to a ship's frequency. The Wren's.", "to": "" }
	n["e_mbed"] = { "who": "sys", "t": "A narrow bed with an Ilu blanket. Under the pillow, the corner of a Service-issue tunic, folded very small.", "to": "" }


	n["e_sael"] = { "branch": [["sedge", "sael_done"], ["met_sael", "sael_hub"], ["", "sael_1"]] }
	n["sael_1"] = { "who": "sael", "set": ["met_sael", "j:p_sael", "j:sp_varr"], "t": [
		"Ambassador. Factor Sael, Meridian Factorage. Do sit; the chairs are honest. I wondered when the Coalition would send someone. I see it sent one.",
		"We are in the same trade, you and I. You bring help and ask for nothing. I bring help and ask for something. Only one of us can be relied on to come back."], "to": "sael_hub" }
	n["sael_hub"] = { "who": "sael", "t": "How may I be useful?", "ch": [
		{ "t": "What is the Meridian offering Sedge?", "to": "sael_offer" },
		{ "t": "What does the Meridian get out of it?", "to": "sael_get" },
		{ "t": "What do you know about this river?", "to": "sael_river" },
		{ "t": "Good day, Factor.", "to": "" }] }
	n["sael_offer"] = { "who": "sael", "t": [
		"Simplicity. The Meridian buys the water rights from Hathe, at a price a Korr will respect. We lease a flood to Lume each spring, at a price an Ilu can meet.",
		"We operate the gates. Impartially. For ever. Hathe gets its reservoir, Lume gets its flood, nobody drowns, nobody dries. Everybody pays a little.",
		"You dislike it. I can see that. Do tell me why. 'It isn't beautiful' is not an objection; I've checked."], "ch": [
		{ "t": "They'd never own their own river again.", "to": "sael_own" },
		{ "t": "It would work, though.", "to": "sael_work" }] }
	n["sael_own"] = { "who": "sael", "t": "They don't own it now. They share it, which is the same as fighting over it, only slower. I offer them a landlord. People are rarely grateful, and rarely leave.", "to": "sael_hub" }
	n["sael_work"] = { "who": "sael", "t": "It would. That's the indecent thing about us, Ambassador. We do work. Remember that at the weir, when the shouting starts. I'll be at the back, with a pen.", "to": "sael_hub" }
	n["sael_get"] = { "who": "sael", "t": "The river. Do keep up. A world's only river, under contract, in perpetuity. The Meridian is patient. That's the one thing we share with the Korr, and they do admire it.", "to": "sael_hub" }
	n["sael_river"] = { "who": "sael", "t": [
		"That it keeps better time than my own clerks. We noticed in our first season. A river that punctual isn't a river; it's an asset somebody installed.",
		"We haven't gone looking for the somebody. We find it's cheaper to own a clock than to understand one. You, I suspect, will go and understand it. Do mind your step."], "to": "sael_hub" }
	n["sael_done"] = { "who": "sael", "t": "Ambassador. A pleasure to have worked the same river. We shall, I think, meet on others.", "to": "" }
	n["e_sshelves"] = { "who": "sys", "t": "Trade goods from a dozen worlds, each with a small card: origin, cost, 'patient value'. One shelf holds a child's reed boat. Its card reads: 'Lume. Gift. Not for sale.'", "to": "" }
	n["e_sstill"] = { "who": "sys", "t": "A water analyser, quietly working. The readout is a column of silt figures going back years. Every figure is the same until four years ago. The sameness is ringed in gold ink.", "to": "" }
	n["e_sledger"] = { "who": "sys", "t": "A contract, open on the desk, already drafted in three scripts. The space for Hathe's seal is blank. So is the space for Lume's. The space for a witness says: 'UHC Ambassador (optional)'.", "to": "" }


	n["e_korr_1"] = { "who": "korr", "set": ["j:sp_korr"], "t": [
		"...",
		"Good. Morning. You arrived recently? Ah. Within the decade. Welcome. I'm told you people hurry. I should like to see that some time, if I'm facing the right way."], "to": "" }
	n["e_korr_2"] = { "who": "korr", "t": "I had an Ilu friend. Several. Consecutively. One learns not to say 'see you next year' in a careless tone.", "to": "" }
	n["e_korr_3"] = { "who": "korr", "t": "Sixty years of stone. My grandfather cut the first block; I set the last. It is the finest thing we have built. I find I don't like to stand on the downstream side of it.", "to": "" }
	n["e_korr_4"] = { "who": "korr", "t": "The ferry-child tells me the same joke every year. Every few years it is a different child. The joke is improving. I expect to laugh within the century.", "to": "" }
	n["e_clock"] = { "who": "sys", "t": "A water clock four times your height. Each bowl fills and tips into the next. The lowest bowl tips once a year, on Flood Day. It has not tipped in four years; a Korr with a ladle fills it by hand, embarrassed.", "to": "" }
	n["e_mstatue"] = { "who": "sys", "t": "The First of the Measurers, in stone, with a measuring staff. The plinth reads: 'COUNT. THEN COUNT AGAIN. THEN SPEAK.' Someone small has hung a string of Ilu shells on the staff. Nobody has taken it down.", "to": "" }
	n["e_weir_look"] = { "who": "sys", "t": "The weir. Five gates of green copper in a wall of fitted stone. Behind it the river stands still, deep and wide, a lake that was not here five years ago. Below it: a trickle.", "to": "" }
	n["e_basin"] = { "who": "sys", "t": "A copper basin fed by a channel from the reservoir. The water arrives one drop at a time. Children are told a wish made here comes true within three hundred years. Most of them wait to see.", "to": "" }
	n["e_tally_stone"] = { "who": "sys", "t": "A tally stone. One cut for every year of the city, in ranks of five. Nine hundred and some. The newest cuts are sharp. The oldest have been re-cut so many times the stone is hollow there.", "to": "" }
	n["e_tally_stone2"] = { "who": "sys", "t": "A tally stone for the dead of Hathe. It is not very full. Beside it, a second, smaller stone, added later: 'FRIENDS DOWNRIVER.' That one has been replaced eleven times for lack of room.", "to": "" }
	n["e_korr_door"] = { "who": "sys", "t": "You knock. Inside, footsteps begin. At this pace the door will open in about four minutes.", "ch": [
		{ "t": "Wait.", "to": "korr_door2" },
		{ "t": "Tiptoe away.", "to": "" }] }
	n["korr_door2"] = { "who": "korr", "t": "Yes? ...Just visiting. How nice. Do come again. Within the century, if you can manage it.", "to": "" }
	n["e_korr_door2"] = { "who": "sys", "t": "A carved lintel: three generations of one family's names. There is room below for nine more. The Korr build doorways the way other people plant orchards.", "to": "" }


	n["e_orrin"] = { "branch": [["gift>=3", "orrin_after"], ["gift>=2", "orrin_bead"], ["gift>=1", "orrin_wait"], ["", "orrin_1"]] }
	n["orrin_1"] = { "who": "orrin", "set": ["j:p_orrin"], "t": [
		"You came up on the ferry! Did you see Sisi? Small, blue, loud? She's my best friend. I'm Orrin. I'm forty. That's still little, here.",
		"These beads are Ilu. This one was Sisi's mother's. This one her grandmother's. They keep being my best friend and then they... I keep having to start again."], "ch": [
		{ "t": "That sounds hard.", "to": "orrin_2" },
		{ "t": "Why not go down and see her?", "to": "orrin_3" }] }
	n["orrin_2"] = { "who": "orrin", "t": "The elders say I'll get used to it. I don't want to get used to it. I think getting used to it is what's wrong with the elders.", "to": "orrin_4" }
	n["orrin_3"] = { "who": "orrin", "t": "I'm not allowed on the ferry since the gate was jammed. 'Tensions.' I asked how long. They said 'not long'. Sisi could be GROWN by then.", "to": "orrin_4" }
	n["orrin_4"] = { "who": "orrin", "t": "Will you take her something? I carved it. It's pumice, from up the mountain. It's a stone that floats. For her net. So it doesn't sink when she forgets it. She always forgets it.", "ch": [
		{ "t": "I'll carry it down.", "set": ["gift=1", "tk+1", "m:s_gift"], "to": "orrin_5" },
		{ "t": "I can't promise I'll see her.", "to": "orrin_6" }] }
	n["orrin_5"] = { "who": "orrin", "t": "Thank you. Tell her... no. She won't wait for a long message. Just give it to her.", "to": "" }
	n["orrin_6"] = { "who": "orrin", "t": "Oh. That's all right. I'm good at waiting. Ask me again if you change your mind. I'll be here. I'm always here.", "to": "" }
	n["orrin_wait"] = { "who": "orrin", "t": "Did she get it? Not yet? That's all right. I'll count.", "to": "" }
	n["orrin_bead"] = { "who": "orrin", "set": ["gift=3", "tk+1", "md:s_gift"], "t": [
		"...",
		"This was her grandmother's. She gave me my first bead, when I was thirty. She said the same thing. 'Come and get the next one yourself.'",
		"I don't want any more beads. I want the same friend twice. Is that a thing an ambassador can ask for?"], "to": "" }
	n["orrin_after"] = { "who": "orrin", "t": "I put it on the string. Then I took the whole string off and hung it on the Measurer's staff, where everyone has to look at it.", "to": "" }


	n["e_thond"] = { "branch": [["sedge", "thond_done"], ["met_tii & met_thond", "thond_ready"], ["met_thond", "thond_again"], ["", "thond_1"]] }
	n["thond_1"] = { "who": "thond", "set": ["met_thond", "j:p_thond", "md:s_hathe", "m:s_listen"], "t": [
		"Ambassador. I am Thond, First Measurer. You have come from Lume, so you have been told we are thieves. Sit. This will take the time it takes.",
		"We keep a count of the floods. Thirty-one centuries of it. Sixty-one years ago the count began to falter. We extended the curve. In eighty years the floods stop. We have found no year in which they begin again.",
		"A full reservoir buys us forty years to learn another way to live. Without it, the terraces die. Sixty thousand Korr. Most of them are alive today. Some are in this room. So we built a wall, and we are filling it."], "ch": [
		{ "t": "May I see the Count for myself?", "set": ["tk+1"], "to": "thond_count" },
		{ "t": "And the Ilu who go hungry in the meantime?", "to": "thond_ilu" },
		{ "t": "Eighty years is a long way off.", "to": "thond_soon" }] }
	n["thond_count"] = { "who": "thond", "t": "You may. That is the first sensible thing an outsider has asked me in thirty years. The Long Archive, lower terrace, west side. Tell Baru I said: everything.", "to": "thond_2" }
	n["thond_ilu"] = { "who": "thond", "t": [
		"Are hungry. I know it. We send grain down the river every month. They send it back with jokes written on the sacks. Some are very good.",
		"The Ilu who suffer for this are suffering now. The Korr who will die without it are not hypothetical either. I will not pretend one of these is easy to weigh against the other."], "to": "thond_2" }
	n["thond_soon"] = { "who": "thond", "t": "I planted the pines on the upper terrace. They are saplings. That was ninety years ago. Eighty years is the day after tomorrow, Ambassador. I will be here for it.", "to": "thond_2" }
	n["thond_2"] = { "who": "thond", "t": [
		"There is a gate in our weir that has been jammed with reed rope for a month. If a gate fails under load, it does not give Lume a flood. It gives Lume a wave.",
		"Tell them to stop. Not for us. The Archive is on the lower terrace. The gatehouse is beside this hall. Look at whatever you like. We have nothing that is not written down."], "to": "" }
	n["thond_again"] = { "who": "thond", "t": "Look at whatever you like, Ambassador. The Archive. The gatehouse. Count, then count again, then speak.", "to": "" }
	n["thond_ready"] = { "who": "thond", "t": "You have heard both cities. You have the look of someone who has finished counting.", "ch": [
		{ "t": "I'm ready to speak. Call both cities to the weir.", "to": "council_gate" },
		{ "t": "Not yet. I want to count again.", "to": "thond_wait" }] }
	n["thond_wait"] = { "who": "thond", "t": "Good. That is what the second count is for.", "to": "" }
	n["thond_done"] = { "who": "thond", "t": "It is spoken. We shall see what the count makes of it. I will be here.", "to": "" }
	n["e_clerk"] = { "who": "korr", "t": "I am the Second Measurer's third clerk. I have held the post for seventy years. One hopes for advancement. One does not hurry it.", "to": "" }
	n["e_tallywall"] = { "who": "sys", "t": "A wall of tallies: days since the last flood. The Measurers add a cut each dawn. The ranks run on, and on, past where any earlier count has ever needed to go. Seventeen hundred and some.", "to": "" }
	n["e_cascade"] = { "who": "sys", "t": "A model of the river in copper pipe: snowline to delta, falling pool by pool. At the top, where the river should begin, the pipe simply comes out of the wall.", "to": "" }
	n["e_seat"] = { "who": "sys", "t": "A stone seat, worn into the shape of a Korr by one Korr. A second, shallower hollow sits inside the first: their predecessor.", "to": "" }


	n["e_baru"] = { "branch": [["ev_tally", "baru_after"], ["tal1 & tal2 & tal3 & met_baru", "baru_ask"], ["met_baru", "baru_again"], ["tal1 & tal2 & tal3", "baru_late"], ["", "baru_1"]] }
	n["baru_1"] = { "who": "baru", "set": ["met_baru", "j:p_baru"], "t": [
		"A reader! From off the world, no less. I am Baru. I keep the Count. Thirty-one centuries of floods, one slate each. Touch anything. Slate forgives.",
		"Oldest tallies along the back wall. The middle centuries to your left. The last sixty years to your right. Read all three. Then tell me what the Count says. Not what you'd like it to."], "to": "" }
	n["baru_late"] = { "who": "baru", "set": ["met_baru", "j:p_baru"], "t": "A reader! From off the world, no less. I am Baru. I keep the Count. Thirty-one centuries of floods, one slate each. I was going to tell you where to begin, and here you are at the end.", "to": "baru_ask" }
	n["baru_again"] = { "who": "baru", "t": "Back wall, left wall, right wall. All three, guest. The Count is not a thing you can read a third of.", "to": "" }
	n["baru_ask"] = { "who": "baru", "t": "You have read all three walls. So. What does the Count say?", "ch": [
		{ "t": "The floods began to wander before the weir was built.", "to": "baru_right" },
		{ "t": "The weir disturbed the floods.", "set": ["baru_miss"], "to": "baru_wrong1" },
		{ "t": "The drought has already begun.", "set": ["baru_miss"], "to": "baru_wrong2" }] }
	n["baru_wrong1"] = { "who": "baru", "t": "Hm. That is what Lume says. Read the dates on the right-hand wall again, and the date on the weir's first stone. Which is older? Take your time. I have plenty.", "to": "" }
	n["baru_wrong2"] = { "who": "baru", "t": "Not yet, and the Count does not say so. But you are warmer than you know. When did the numbers first change? And what stood across the river on that day?", "to": "" }
	n["baru_right"] = { "branch": [["baru_miss", "baru_right_b"], ["", "baru_right_a"]] }
	n["baru_right_a"] = { "who": "baru", "set": ["tk+1"], "t": "Yes. First time. You read like a Korr. I mean that kindly; I'm told it can be taken otherwise.", "to": "baru_right2" }
	n["baru_right_b"] = { "who": "baru", "t": "Yes. There. You see it now.", "to": "baru_right2" }
	n["baru_right2"] = { "who": "baru", "set": ["ev_tally", "ev+1", "j:r_count", "m:s_listen"], "t": [
		"Sixty-one years ago the Count stumbled. We built the weir BECAUSE it stumbled. Lume believes the wall broke the river. The river was already breaking.",
		"And before that, look. Four hundred and twelve. Thirty centuries of it. I've always thought: what a blessing, a river so steady."], "ch": [
		{ "t": "Or a clock.", "to": "baru_clock" },
		{ "t": "Has anyone measured above the snowline?", "to": "baru_snow" }] }
	n["baru_clock"] = { "who": "baru", "t": [
		"...",
		"...",
		"I have kept this Count for a hundred and ten years, and nobody has ever said a thing in here that made me want to sit down. I am going to sit down."], "to": "" }
	n["baru_snow"] = { "who": "baru", "t": "The Measurers of old walked up, once a century. They built a cairn each time and came home. The last one wrote: 'Here the count is perfect. We need not know why.' I have always found that a lazy sentence.", "to": "" }
	n["baru_after"] = { "who": "baru", "t": "A clock. I keep looking at the back wall. Thirty centuries of ticks. We thought we were counting a river.", "to": "" }
	n["e_tal_old"] = { "who": "sys", "set": ["tal1"], "t": "The oldest slates. A flood, then a number of days, cut by ninety different hands over thirty centuries. The number is always the same. 412. 412. 412. 412.", "to": "" }
	n["e_tal_mid"] = { "who": "sys", "set": ["tal2"], "t": "The middle shelves. 412. 412. 412. Then, sixty-one years ago: 409. Then 416. Then 411. Whoever cut the 409 pressed hard enough to crack the slate. A year later: 'First stone of the weir laid.'", "to": "" }
	n["e_tal_new"] = { "who": "sys", "set": ["tal3"], "t": "The newest slates. 418. 403. 421. 398. Worse every decade. Then four slates that carry no number at all, only one word in a careful hand: HELD.", "to": "" }
	n["e_relief"] = { "who": "sys", "t": "A relief map of the whole river in carved stone, delta to peaks. Every bend is measured. At the very top, above the snowline, the carving stops and the stone is left rough. A small label: 'UNMEASURED.'", "to": "" }


	n["e_dagh"] = { "branch": [["sluice==fixed", "dagh_after"], ["sluice==wrong", "dagh_wrong2"], ["w3 & wlog & w24 & met_dagh", "dagh_puzzle"], ["w3 & wlog & met_dagh", "dagh_feed"], ["met_dagh", "dagh_again"], ["w3 & wlog", "dagh_late"], ["", "dagh_1"]] }
	n["dagh_1"] = { "who": "dagh", "set": ["met_dagh", "j:p_dagh", "saw_jam", "know_surge", "m:s_rill"], "t": [
		"Don't touch the wheels. I'm Dagh. I keep the gates. I've kept them forty years and my mother kept the survey lines before there were gates.",
		"Gate three. Look at it. Reed rope, forty turns, and a wedge driven in the gear. Jammed a quarter open, under full head. Somebody small did that, at night, and thought it was clever.",
		"If that pin lets go, the gate drops and a year of river goes down the valley in one piece. On top of their own nursery. I can't free it alone. Two-keeper job. The other keeper's a hundred miles off."], "ch": [
		{ "t": "Let me look. I might be a second pair of hands.", "to": "dagh_look" },
		{ "t": "I'll leave it to you.", "to": "" }] }
	# Everything in the room read and looked at, before a word to the man who keeps it.
	n["dagh_late"] = { "who": "dagh", "set": ["met_dagh", "j:p_dagh", "saw_jam", "know_surge", "m:s_rill"], "t": [
		"You read my log. And you've stood in front of gate three with your hands behind your back. Hm. I'm Dagh. I keep the gates. I've kept them forty years and my mother kept the survey lines before there were gates.",
		"So you've seen it. Reed rope, forty turns, and a wedge driven in the gear. Jammed a quarter open, under full head. Somebody small did that, at night, and thought it was clever.",
		"If that pin lets go, the gate drops and a year of river goes down the valley in one piece. On top of their own nursery. I can't free it alone. Two-keeper job. The other keeper's a hundred miles off. You'll have to do."], "to": "dagh_late2" }
	n["dagh_late2"] = { "branch": [["w24", "dagh_puzzle"], ["", "dagh_feed"]] }
	n["dagh_look"] = { "who": "dagh", "t": "Hmph. Look, then. Five wheels, one to a gate: wheel three works gate three. Look at it, look at what feeds it, and read my log on the bench. Read before you reach. Then tell me what you'd do, and I'll tell you if you've just drowned a city.", "to": "" }
	n["dagh_again"] = { "who": "dagh", "t": "Wheel three, and whatever feeds it. The log on the bench. Read before you reach.", "to": "" }
	n["dagh_feed"] = { "who": "dagh", "t": "You've read the log and you've stared at three. You haven't looked at what feeds it. Look, then talk.", "to": "" }
	n["dagh_puzzle"] = { "branch": [["gate_miss", "dagh_puzzle2"], ["", "dagh_puzzle1"]] }
	n["dagh_puzzle1"] = { "who": "dagh", "t": "Well? You've looked. What do we do?", "ch": [
		{ "t": "Ease two and four a quarter turn together, then pull the wedge.", "set": ["sluice=fixed", "tk+1"], "last": false, "to": "dagh_right" },
		{ "t": "Pull the wedge. The wedge is the problem.", "set": ["gate_miss"], "to": "dagh_catch_a" },
		{ "t": "Ease wheels one and five to take the pressure off.", "set": ["gate_miss"], "to": "dagh_catch_b" },
		{ "t": "Let me look again first.", "to": "dagh_wait" }] }
	n["dagh_puzzle2"] = { "who": "dagh", "t": "Again, then. Slowly. This time I won't be quick enough to catch you.", "ch": [
		{ "t": "Ease two and four a quarter turn together, then pull the wedge.", "set": ["sluice=fixed", "tk+1"], "to": "dagh_right" },
		{ "t": "Pull the wedge. The wedge is the problem.", "set": ["sluice=wrong"], "to": "dagh_wrong_a" },
		{ "t": "Ease wheels one and five to take the pressure off.", "set": ["sluice=wrong"], "to": "dagh_wrong_b" },
		{ "t": "Let me look again first.", "to": "dagh_wait" }] }
	n["dagh_wait"] = { "who": "dagh", "t": "Good. Nobody ever drowned a city by reading twice.", "to": "" }
	n["dagh_catch_a"] = { "who": "dagh", "t": [
		"Dagh's hand closes on your wrist before you touch the wedge. 'NO. Hand off. Nine on the needle and you'd pull the only thing holding it? The gate drops, the lake follows, and their eggs are in the sea by morning.'",
		"He taps the log on the bench. Twice. 'Read the rule again. All of it. Then tell me again.'"], "to": "" }
	n["dagh_catch_b"] = { "who": "dagh", "t": [
		"Dagh catches your sleeve. 'One and five don't share three's header. Look where their pipes go. You'd have emptied two gates for nothing and then pulled a wedge at full load.'",
		"He taps the log on the bench. Twice. 'Read the rule again. All of it. Then tell me again.'"], "to": "" }
	n["dagh_right"] = { "who": "sys", "t": [
		"Dagh takes wheel two. You take wheel four. A quarter turn each, together, on his count. The needle on gate three sinks from nine, to seven, to five.",
		"He knocks the wedge out with one blow. The gate settles shut with a sound like a door closing in a very large, very old house."], "to": "dagh_right2" }
	n["dagh_right2"] = { "who": "dagh", "t": "...Hm. You read the log. Nobody reads the log. Who tied that rope, sky-walker? You've been downriver. You know.", "ch": [
		{ "t": "It's being dealt with. It won't happen again.", "if": "rill==calm | tii_rill", "set": ["tk+1"], "to": "dagh_dealt" },
		{ "t": "A boatwright named Rill.", "if": "met_rill", "set": ["named_rill", "tk+1"], "to": "dagh_named" },
		{ "t": "I can't tell you that.", "to": "dagh_wont" }] }
	n["dagh_dealt"] = { "who": "dagh", "t": "Dealt with by their own? Good. Better than by me. I'd have had to be angry, and at their age that's a tenth of a life spent being shouted at.", "to": "" }
	n["dagh_named"] = { "who": "dagh", "t": "Rill. I'll remember the name. I'll remember it longer than he'll carry it. ...That's not a threat. That's just what remembering is, here.", "to": "" }
	n["dagh_wont"] = { "who": "dagh", "t": "Can't, or won't. Fine. Good knots, whoever it was. Tell them that. Tell them next time to tie them on something that isn't holding back a lake.", "to": "" }
	n["dagh_wrong_a"] = { "who": "dagh", "t": [
		"NO. Hand off. I told you once. Nine on the needle and you'd still pull the only thing holding it?",
		"Out of my gatehouse. I'll send for the second keeper. It'll take a month. It was always going to take a month."], "to": "" }
	n["dagh_wrong_b"] = { "who": "dagh", "t": [
		"One and five don't share three's header. I showed you their pipes. It's in the log.",
		"Out of my gatehouse. I'll send for the second keeper. It'll take a month. It was always going to take a month."], "to": "" }
	n["dagh_wrong2"] = { "who": "dagh", "t": "The second keeper's coming. A month. Don't touch the wheels.", "to": "" }
	n["dagh_after"] = { "who": "dagh", "t": "Gate three's sound. First quiet night I've had in a month. Don't tell anyone I said thank you.", "to": "" }
	n["e_wheel1"] = { "who": "sys", "t": "Wheel one works gate one. Gauge: 2. Turns freely. Its pipe runs along the wall into gate one's own header, and nowhere else.", "to": "" }
	n["e_wheel2"] = { "branch": [["sluice==fixed", "e_wheel2_ok"], ["", "e_wheel2_1"]] }
	n["e_wheel2_ok"] = { "who": "sys", "t": "Wheel two works gate two. Gauge: 5. It's been eased a quarter turn, and somebody has chalked the hour on the spoke.", "to": "" }
	n["e_wheel2_1"] = { "who": "sys", "set": ["w24"], "t": "Wheel two works gate two. Gauge: 7. A thick header pipe runs from its housing straight into the housing of wheel three.", "to": "" }
	n["e_wheel3"] = { "branch": [["sluice==fixed", "e_wheel3_ok"], ["", "e_wheel3_1"]] }
	n["e_wheel3_ok"] = { "who": "sys", "t": "Wheel three works gate three. Gauge: 4, and steady. The rope is off the spokes. It hasn't been thrown away. It's hanging by the bench, coiled, with one of the knots left in it.", "to": "" }
	n["e_wheel3_1"] = { "who": "sys", "set": ["w3", "saw_jam"], "t": "Wheel three works gate three. Gauge: 9, the needle trembling. Forty turns of reed rope bind the spokes, and a hardwood wedge is driven into the gear. The knots are beautiful. The wedge is the only thing holding the gate.", "to": "" }
	n["e_wheel4"] = { "branch": [["sluice==fixed", "e_wheel4_ok"], ["", "e_wheel4_1"]] }
	n["e_wheel4_ok"] = { "who": "sys", "t": "Wheel four works gate four. Gauge: 5. Your quarter turn is still on it. Dagh has checked it since. He'd check it whoever had done it.", "to": "" }
	n["e_wheel4_1"] = { "who": "sys", "set": ["w24"], "t": "Wheel four works gate four. Gauge: 7. Like wheel two, a header pipe joins it directly to the housing of wheel three.", "to": "" }
	n["e_wheel5"] = { "who": "sys", "t": "Wheel five works gate five. Gauge: 2. Turns freely. Its pipe runs into gate five's own header, and nowhere else.", "to": "" }
	n["e_wlog"] = { "who": "sys", "set": ["wlog"], "t": [
		"The keeper's log. Forty years of entries, all short. Inside the cover, in an older hand: 'RULE OF THE GATE. Never free a gate under load. A gate is unloaded through the wheels that share its header.'",
		"'Ease each of those wheels a quarter turn, together. When the needle falls below six, free the gate. Not before. Not ever before.'"], "to": "" }


	n["e_hesk"] = { "branch": [["ev_accord", "hesk_after"], ["", "hesk_1"]] }
	n["hesk_1"] = { "who": "hesk", "set": ["met_hesk", "j:p_hesk"], "t": [
		"Come in. Slowly is fine. You are the second human I have met. The first one sat where you are standing and wrote us a peace.",
		"I signed it. I am one of the nine Korr who did. There were nine Ilu. Shall I tell you their names? Nobody in Lume can any more."], "ch": [
		{ "t": "Tell me their names.", "set": ["tk+1"], "to": "hesk_names" },
		{ "t": "Tell me what the Accord said.", "to": "hesk_accord" }] }
	n["hesk_names"] = { "who": "hesk", "t": "Vess-Ola. Tii-Marn. Sisi-Tor, who laughed all through the signing. Wen-Ara, whose great-granddaughter fishes the west bank and is called old. Five more. I say them on Flood Day. I said them four times to an empty river.", "to": "hesk_accord" }
	n["hesk_accord"] = { "who": "hesk", "set": ["ev_accord", "j:r_accord"], "t": [
		"The Accord said: Hathe may finish its weir. The floods are guaranteed for the lifetime of the signers. The human wrote that. We asked: all the signers? She said: of course.",
		"The last Ilu signer died eighteen years ago. The weir was finished five years ago. We waited one more season, to be correct. Then we closed the gates. We kept every word."], "ch": [
		{ "t": "Did you know what those words would mean?", "to": "hesk_knew" },
		{ "t": "And nobody thought to ask the Ilu again?", "to": "hesk_wen" }] }
	n["hesk_knew"] = { "who": "hesk", "t": [
		"Yes.",
		"We thought she did, too. She was so certain. It is hard to tell, with short-lived people, whether they have thought of a thing and accepted it or simply not thought of it. We did not ask. That part is ours."], "to": "" }
	n["hesk_wen"] = { "who": "hesk", "t": [
		"Ask whom? By the time we thought of it, the Ilu we knew were gone. Their great-grandchildren were strangers who had signed nothing. We checked. We were very careful.",
		"I hear myself say that. 'We were very careful.' I have had five years to hear myself say it. It does not improve."], "to": "" }
	n["hesk_after"] = { "who": "hesk", "t": "We kept every word. I should like, before I die, to keep something better than words. I have a hundred years. It may be enough.", "to": "" }
	n["e_pond"] = { "who": "sys", "t": "An indoor pond, moss, a boulder brought down from the snowline. In the water, one small reed boat, the kind Ilu children make. It has been repaired many times by very large, very careful hands.", "to": "" }
	n["e_cup"] = { "who": "sys", "t": "One cup on a stone table. The stone is marked with the rings of seven others.", "to": "" }
	n["e_halcove"] = { "who": "sys", "t": "A sleeping alcove cut into the rock. Korr sleep a season at a time. The blanket is Ilu weaving, faded almost white.", "to": "" }


	n["e_kiran_lume"] = { "who": "kiran", "t": [
		"There you are! {name}! Ambassador. Your Excellency. Look at you, you've got mud on the sash. I was three systems over on a mail run. Quill pinged. Said you'd found a river that tells time.",
		"The Kestrel can put down on a ledge the size of a dinner table. Your Wren would roll off like a dropped egg. Want to go and see what's upstream?"], "ch": [
		{ "t": "Let's go. I'll fly.", "to": "kiran_fly" },
		{ "t": "Let's go. You fly.", "to": "kiran_hefly" },
		{ "t": "Give me a moment.", "to": "" }] }
	n["kiran_fly"] = { "who": "kiran", "t": "You? In MY ship? ...Fine. She pulls left in thin air. Arrive slowly. If you scratch her I'm telling Noor you cried at the oath.", "to": "!mini:land>src_arrive" }
	n["kiran_hefly"] = { "who": "kiran", "t": "Wise. Strap in. Quill, you're ballast. Try to look aerodynamic.", "to": "src_arrive2" }
	n["src_arrive"] = { "branch": [["mg_land>=1", "src_arrive_ok"], ["", "src_arrive_no"]] }
	n["src_arrive_ok"] = { "who": "kiran", "t": "Not bad. I only closed my eyes twice. She likes you. Don't let it go to your head; she likes anyone who brakes early.", "to": "src_arrive2" }
	n["src_arrive_no"] = { "who": "kiran", "t": "I'll take her from here. No, no, you were doing great. You were doing something. It was definitely happening.", "to": "src_arrive2" }
	n["src_arrive2"] = { "who": "sys", "bg": "sedge_source", "set": ["loc_map=source"], "t": [
		"The river narrows to a thread, then to a seam of white water between boulders. The heather gives way to snow. The Kestrel settles on a ledge without a bump.",
		"Above you, half buried in the snowfield, something that is not a rock. Curved glass. Pale stone. A doorway. The river comes out from under it."], "to": "!warp:source,20.5,44.5,u" }
	n["e_kiran_src"] = { "who": "kiran", "t": "Thin air. Purple hills. A mysterious glass building. This is the best mail run I've ever been on. Go on up, I'm right behind you. I'm just... admiring the ledge.", "to": "" }
	n["e_kiran_src2"] = { "who": "kiran", "t": "It opened for the rock in your pocket. It OPENED for your POCKET. I carry parcels for a living and I've never once had a door do that.", "to": "" }
	n["e_kiran_ch"] = { "branch": [["src_done", "kiran_ch_after"], ["", "kiran_ch_1"]] }
	n["kiran_ch_1"] = { "who": "kiran", "t": "I'm not touching anything. I want that noted. Whatever happens in here, the courier touched nothing.", "to": "" }
	n["kiran_ch_after"] = { "branch": [["reg==none", "kiran_ch_n"], ["", "kiran_ch_w"]] }
	n["kiran_ch_n"] = { "who": "kiran", "t": "You could've fixed it, {name}. Right there. One push. And you didn't. ...I think that's the bravest thing I've seen you do, and I watched you eat the refectory curry.", "to": "" }
	n["kiran_ch_w"] = { "who": "kiran", "t": "You just changed a planet's weather with a pocket rock, and nobody down there got a vote. I'm not saying it was wrong. I'm saying I'm glad it wasn't me.", "to": "" }
	n["e_kiran_after"] = { "who": "kiran", "t": "I'll stay till you've spoken at the weir. Mail's late anyway. Mail's always late; that's what makes it mail. Go and see the old ambassador first. She watched us come in.", "to": "" }
	n["e_courier"] = { "branch": [["src_done & reg==none", "courier_go_n"], ["src_done", "courier_go"], ["", "courier_wait"]] }
	n["courier_go_n"] = { "who": "quill", "t": "Before we go. Once we're down, we won't be coming back up here on our own. If the fragment goes into that socket after today, it will be because the river asked for it.", "to": "courier_go" }
	n["courier_wait"] = { "who": "sys", "t": "The Kestrel, ticking as she cools. You didn't come all this way to sit in her.", "to": "" }
	n["courier_go"] = { "who": "sys", "t": "The Kestrel. The hatch is open; Kiran has already started the pre-flight and is whistling.", "ch": [
		{ "t": "Back down to Lume.", "to": "courier_go2" },
		{ "t": "Not yet.", "to": "" }] }
	n["courier_go2"] = { "who": "sys", "bg": "space_transit", "set": ["src_back", "loc_map=lume", "md:s_source", "m:s_council"], "t": "The snow falls away. The river widens under you: stone city, still water, the long wall, the thin stream below it, the reeds. Nobody down there knows yet. You do.", "to": "!warp:lume,56.2,48.2,l" }


	n["e_tent"] = { "who": "sys", "t": [
		"A survey tent, Service issue, thirty years in the weather. Inside: a rusted flow meter, a tin mug, a notebook swollen with damp.",
		"The last page: 'Instruments unreliable above this point. Compass turning. Will return in spring with better kit. M.O.' There is no later entry."], "to": "" }
	n["e_cairn1"] = { "who": "sys", "t": "A Korr cairn. Cut into the top stone: a measurer's mark and a date. Eight hundred years old. 'COUNT: 412. CORRECT.'", "to": "" }
	n["e_cairn2"] = { "who": "sys", "t": "Another cairn, a century younger than the last. 'COUNT: 412. CORRECT.' Someone walked nine days up, and nine days home, to write that.", "to": "" }
	n["e_cairn3"] = { "who": "sys", "t": "A third cairn. 'COUNT: 412. CORRECT. The glass above us sings in the cold. It is not our business.'", "to": "" }
	n["e_cairn4"] = { "who": "sys", "t": "The last cairn, within sight of the doorway. 'Here the count is perfect. We need not know why.' Below it, scratched lightly by a different hand, long after: 'COWARD.'", "to": "" }
	n["e_spire"] = { "who": "sys", "t": "A spire of dark glass, taller than you, growing out of the snow like a frozen flame. Its surface carries a carved line: a short arc of spiral, cut off at both ends. You have seen that line before. It's in your pocket.", "to": "" }
	n["e_stream"] = { "who": "sys", "t": "The river, four strides across, coming out from under the building. It is perfectly clear. Every few seconds it gives a small, even pulse, like something breathing in its sleep.", "to": "" }
	n["src_door"] = { "who": "sys", "t": [
		"A doorway of pale stone and dark glass, sealed. No handle, no seam. Snow has drifted against it for centuries.",
		"The fragment in your pocket is hot. Not warm: hot. Through the cloth you can see it glowing."], "ch": [
		{ "t": "Hold the fragment to the door.", "to": "src_door2" },
		{ "t": "Step back.", "to": "" }] }
	n["src_door2"] = { "who": "sys", "set": ["src_open", "j:a_regulator"], "t": [
		"The carved arc on the fragment lights. An arc on the door lights to meet it: the next piece of the same spiral, as if the line had only been waiting to continue.",
		"The glass parts without a sound. Warm air comes out, and a slow pulse you feel in your teeth."], "to": "src_door3" }
	n["src_door3"] = { "who": "quill", "t": "Four ambassadors carried pieces of that glass. None of them ever found a door. I should like it recorded that I am, for once, not unsettled. I am something else. I'll find the word.", "to": "" }
	n["e_glass"] = { "who": "sys", "t": "The walls are dark glass, and inside the glass something moves: a line of light, branching, pooling. It is the river. All of it, source to sea, drawn in light and kept up to date.", "to": "" }
	n["e_dais"] = { "branch": [["src_done", "dais_after"], ["", "dais_1"]] }
	n["dais_1"] = { "who": "sys", "t": [
		"A low dais of spiral-cut stone. At its centre, a ring of light, pulsing, and inside the ring a small empty socket. Thumb-sized.",
		"The pulse is uneven. Strong, strong, weak. A pause a little too long. Strong."], "to": "dais_2" }
	n["dais_2"] = { "who": "quill", "t": [
		"It's a regulator. It meters the snowmelt and the deep water and releases a flood every four hundred and twelve days. It has done it for longer than either city has had a word for 'year'.",
		"And it's failing. I can read the remainder: eighty years of worse and worse pulses, then none. The Korr count was right about everything except the cause.",
		"The socket is the size of our fragment. I'd say that was a coincidence, but I've stopped using the word on this trip."], "to": "dais_ch" }
	n["dais_ch"] = { "who": "sys", "t": "The socket waits. The fragment is almost too hot to hold.", "ch": [
		{ "t": "Set the fragment in the socket.", "to": "dais_wake" },
		{ "t": "No. Not without the people who live on this river.", "set": ["reg=none", "src_done"], "last": false, "to": "dais_none" },
		{ "t": "Kiran. What would you do?", "to": "dais_kiran" }] }
	n["dais_kiran"] = { "who": "kiran", "t": [
		"Me? I'd fix it. Obviously. There are eggs. You told me about the eggs. I'd fix it and fly home and feel great for about a week.",
		"Then I'd start wondering what else I'd just decided for a whole river of people I never met. Which is why they gave you the sash and me the mailbag."], "to": "dais_ch" }
	n["dais_none"] = { "who": "quill", "t": [
		"Noted. The regulator continues to fail on schedule. Nothing down there is better than it was this morning, except that now there is someone who can tell them why, with the key in their pocket.",
		"For what it's worth: one of my four would have pushed it in before lunch. I'm not saying which one."], "to": "" }
	n["dais_wake"] = { "who": "sys", "t": [
		"The fragment drops into the socket as if it had been made for nothing else. The ring of light steadies. Strong. Strong. Strong.",
		"In the glass walls the river brightens from the top down, pool by pool, all the way to the sea. Under your feet, a very long way down, water begins to move.",
		"The pulse evens out. The fragment sits in its socket, glowing, at home. It would come out again if you pulled."], "ch": [
		{ "t": "Leave the fragment where it belongs.", "set": ["reg=left", "frag_gone", "src_done"], "to": "dais_left" },
		{ "t": "Take the fragment back.", "set": ["reg=primed", "src_done"], "to": "dais_primed" }] }
	n["dais_left"] = { "who": "quill", "t": [
		"Regulator at full function. Four hundred and twelve days, to the day, for as long as that glass lasts. Which on the evidence is a very long time."], "to": "dais_left2" }
	n["dais_left2"] = { "branch": [["ea_lent", "dais_left_l"], ["tz_cutting", "dais_left_c"], ["", "dais_left_1"]] }
	n["dais_left_l"] = { "who": "quill", "t": "The cradle on the Wren will be empty. That was Noor's loan, Ambassador, and now it's keeping a river on time. I'll write and tell her. I expect she'll want to know everything about it. I expect she'll ask in capitals.", "to": "" }
	n["dais_left_c"] = { "who": "quill", "t": "The cradle on the Wren will be empty. That was cut for us in a garden, Ambassador, by somebody who came up to your knee. Now it's keeping a river on time. I think that they'd approve. They like a thing to be looked after.", "to": "" }
	n["dais_left_1"] = { "who": "quill", "t": [
		"The cradle on the Wren will be empty. I'll note that the fifth ambassador gave away the Service's only piece of the puzzle to keep a river on time. I'll note it without comment. The comment is: hm."], "to": "" }
	n["dais_primed"] = { "who": "quill", "t": [
		"It keeps a charge. The pulse is holding without the fragment. I estimate decades before it falters again. Two or three Ilu lifetimes. One Korr afternoon.",
		"So: we've wound the clock, and kept the key. Someone will have to come back. I'll put it in the diary. I am, as you know, usually still around."], "to": "" }
	n["dais_after"] = { "branch": [["reg==left", "dais_a_left"], ["reg==primed", "dais_a_primed"], ["", "dais_a_none"]] }
	n["dais_a_left"] = { "who": "sys", "t": "The fragment glows in its socket. The pulse is even and strong. It does not look like something that was ever missing.", "to": "" }
	n["dais_a_primed"] = { "who": "sys", "t": "The socket is empty again, but the ring of light holds steady. For now.", "to": "" }
	n["dais_a_none"] = { "who": "sys", "t": "Strong, strong, weak. The empty socket. You could still change your mind.", "ch": [
		{ "t": "Set the fragment in the socket.", "to": "dais_wake" },
		{ "t": "Leave it.", "to": "" }] }


	n["q_read_0"] = { "who": "quill", "t": ["As for how they see you: Lume would follow you into the river, and Hathe has decided you can read, which from the Korr is close to love. Something hard, told now, would come from someone they trust.", "And Ambassador Ostrow will speak first. That counts for more than you'd think."], "to": "" }
	n["q_read_1"] = { "who": "quill", "t": ["As for how they see you: Lume would follow you into the river, and Hathe has decided you can read, which from the Korr is close to love. Something hard, told now, would come from someone they trust.", "And Ambassador Ostrow hasn't said she'll speak at the weir. She might, if somebody asked her properly."], "to": "" }
	n["q_read_2"] = { "who": "quill", "t": ["As for how they see you: Lume would follow you into the river. Hathe is still counting you, and hasn't finished. Something hard, told now, would land in Lume and bounce off Hathe.", "And Ambassador Ostrow will speak first. That counts for more than you'd think."], "to": "" }
	n["q_read_3"] = { "who": "quill", "t": ["As for how they see you: Lume would follow you into the river. Hathe is still counting you, and hasn't finished. Something hard, told now, would land in Lume and bounce off Hathe.", "And Ambassador Ostrow hasn't said she'll speak at the weir. She might, if somebody asked her properly."], "to": "" }
	n["q_read_4"] = { "who": "quill", "t": ["As for how they see you: Hathe has decided you can read, which from the Korr is close to love. Lume hasn't made up its mind about you, and in Lume that is a long time. Something hard, told now, would land in Hathe and drown in Lume.", "And Ambassador Ostrow will speak first. That counts for more than you'd think."], "to": "" }
	n["q_read_5"] = { "who": "quill", "t": ["As for how they see you: Hathe has decided you can read, which from the Korr is close to love. Lume hasn't made up its mind about you, and in Lume that is a long time. Something hard, told now, would land in Hathe and drown in Lume.", "And Ambassador Ostrow hasn't said she'll speak at the weir. She might, if somebody asked her properly."], "to": "" }
	n["q_read_6"] = { "who": "quill", "t": ["As for how they see you: neither city knows you well yet. Something hard, told now, would come from a stranger. If there's time, I'd spend it with them.", "And Ambassador Ostrow will speak first. That counts for more than you'd think."], "to": "" }
	n["q_read_7"] = { "who": "quill", "t": ["As for how they see you: neither city knows you well yet. Something hard, told now, would come from a stranger. If there's time, I'd spend it with them.", "And Ambassador Ostrow hasn't said she'll speak at the weir. She might, if somebody asked her properly."], "to": "" }
	n["q_read"] = { "branch": [["ti>=3 & tk>=3 & maren_speaks", "q_read_0"], ["ti>=3 & tk>=3", "q_read_1"], ["ti>=3 & maren_speaks", "q_read_2"], ["ti>=3", "q_read_3"], ["tk>=3 & maren_speaks", "q_read_4"], ["tk>=3", "q_read_5"], ["maren_speaks", "q_read_6"], ["", "q_read_7"]] }
	n["q_gread_0"] = { "who": "quill", "t": ["As for how they see you: Lume would follow you into the river, and Hathe has decided you can read, which from the Korr is close to love. Something hard, told now, would come from someone they trust.", "And Ambassador Ostrow will speak first. That counts for more than you'd think."], "to": "council_gate2" }
	n["q_gread_1"] = { "who": "quill", "t": ["As for how they see you: Lume would follow you into the river, and Hathe has decided you can read, which from the Korr is close to love. Something hard, told now, would come from someone they trust.", "And Ambassador Ostrow hasn't said she'll speak at the weir. She might, if somebody asked her properly."], "to": "council_gate2" }
	n["q_gread_2"] = { "who": "quill", "t": ["As for how they see you: Lume would follow you into the river. Hathe is still counting you, and hasn't finished. Something hard, told now, would land in Lume and bounce off Hathe.", "And Ambassador Ostrow will speak first. That counts for more than you'd think."], "to": "council_gate2" }
	n["q_gread_3"] = { "who": "quill", "t": ["As for how they see you: Lume would follow you into the river. Hathe is still counting you, and hasn't finished. Something hard, told now, would land in Lume and bounce off Hathe.", "And Ambassador Ostrow hasn't said she'll speak at the weir. She might, if somebody asked her properly."], "to": "council_gate2" }
	n["q_gread_4"] = { "who": "quill", "t": ["As for how they see you: Hathe has decided you can read, which from the Korr is close to love. Lume hasn't made up its mind about you, and in Lume that is a long time. Something hard, told now, would land in Hathe and drown in Lume.", "And Ambassador Ostrow will speak first. That counts for more than you'd think."], "to": "council_gate2" }
	n["q_gread_5"] = { "who": "quill", "t": ["As for how they see you: Hathe has decided you can read, which from the Korr is close to love. Lume hasn't made up its mind about you, and in Lume that is a long time. Something hard, told now, would land in Hathe and drown in Lume.", "And Ambassador Ostrow hasn't said she'll speak at the weir. She might, if somebody asked her properly."], "to": "council_gate2" }
	n["q_gread_6"] = { "who": "quill", "t": ["As for how they see you: neither city knows you well yet. Something hard, told now, would come from a stranger. If there's time, I'd spend it with them.", "And Ambassador Ostrow will speak first. That counts for more than you'd think."], "to": "council_gate2" }
	n["q_gread_7"] = { "who": "quill", "t": ["As for how they see you: neither city knows you well yet. Something hard, told now, would come from a stranger. If there's time, I'd spend it with them.", "And Ambassador Ostrow hasn't said she'll speak at the weir. She might, if somebody asked her properly."], "to": "council_gate2" }
	n["q_gread"] = { "branch": [["ti>=3 & tk>=3 & maren_speaks", "q_gread_0"], ["ti>=3 & tk>=3", "q_gread_1"], ["ti>=3 & maren_speaks", "q_gread_2"], ["ti>=3", "q_gread_3"], ["tk>=3 & maren_speaks", "q_gread_4"], ["tk>=3", "q_gread_5"], ["maren_speaks", "q_gread_6"], ["", "q_gread_7"]] }
	n["council_gate2"] = { "who": "quill", "t": "So. Shall I tell them you're ready?", "ch": [
		{ "t": "I'm ready. Call them.", "to": "council_1" },
		{ "t": "Not yet.", "to": "" }] }
	n["council_gate"] = { "who": "quill", "t": "Ambassador. Once you speak at the weir, it's spoken. Both cities will act on it, and we will leave. If there's anything you still mean to look at, or anyone you mean to ask, now is when.", "ch": [
		{ "t": "I'm ready. Call them.", "to": "council_1" },
		{ "t": "Quill. How do they see me?", "if": "src_back", "to": "q_gread" },
		{ "t": "Not yet.", "to": "" }] }
	n["council_1"] = { "who": "sys", "bg": "sedge_council", "set": ["md:s_council", "md:s_listen", "loc_map=council"], "t": [
		"They meet on the stone below the weir, at dusk, because it is the only place both cities think of as theirs. Hathe arrives early and stands in ranks. Lume arrives all at once, late, by boat.",
		"Thond speaks for a long time and says: we are not thieves; we are afraid, and we can show our working. Tii-Vess speaks for less than a minute and says: so are we, and we haven't the time."], "to": "council_m" }
	n["council_m"] = { "branch": [["maren_speaks", "council_maren"], ["", "council_2"]] }
	n["council_maren"] = { "who": "maren", "bg": "sedge_council", "t": [
		"Before the ambassador speaks. I wrote your Accord. I wrote 'the lifetime of the signers' and I was thinking of mine. I measured your peace in human years.",
		"Hathe kept every word. Lume paid for every word. The fault was in the words, and the words were mine. I fixed your river for you. I'm sorry. I should have helped you fix it yourselves.",
		"That's all. I'm going to sit down now. It's the hardest thing I've done in thirty years."], "to": "council_2" }
	n["council_2"] = { "who": "sys", "bg": "sedge_council", "t": "Then both cities turn and look at you. Forty thousand years of combined patience and four hundred people who cannot spare an afternoon. It is very quiet. The weir drips.", "ch": [
		{ "t": "The river is a machine. I'll tell you all of it. Then it's yours to decide.", "if": "src_back & reg==none", "to": "c_truth" },
		{ "t": "The floods are coming back. I found the river's clock, and I mended it.", "if": "src_back & !reg==none", "last": true, "to": "c_machine" },
		{ "t": "Hathe is right. The weir stays shut.", "if": "!src_back | reg==none", "last": "!src_back | !reg==none", "to": "c_say_dry" },
		{ "t": "Lume is right. Open the weir.", "if": "!src_back | reg==none", "last": "!src_back | !reg==none", "to": "c_say_flood" },
		{ "t": "Neither city can hold this river. Let the Meridian manage it.", "if": "met_sael", "last": true, "to": "c_meridian" }] }
	# Knowing about the machine and leaving it out is allowed. It isn't allowed to pass unnoticed.
	for o in ["dry", "flood"]:
		n["c_say_" + o] = { "branch": [["src_back & reg==none", "c_hid_" + o], ["", "c_" + o]] }
		n["c_hid_" + o] = { "who": "quill", "bg": "sedge_council", "t": "Ambassador. Quietly, while they're all looking at each other. You haven't told them about the door in the snow. Nobody else here knows there's anything to ask.", "ch": [
			{ "t": "You're right. They should hear it.", "to": "c_truth" },
			{ "t": "I know. Leave it out.", "set": ["sedge_hid"], "last": true, "to": "c_" + o }] }
	n["c_dry"] = { "who": "sys", "bg": "sedge_council", "set": ["sedge=dry"], "t": [
		"You say it. The reservoir must fill. The drought is real, and sixty thousand lives outweigh a harvest. You say it as kindly as it can be said.",
		"The Korr do not cheer. Thond bows his head as if you had handed him something heavy. The Ilu go grey: every frill on the stone, all at once, the colour draining like a tide."], "to": "c_dry_p" }
	n["c_dry_p"] = { "branch": [["tii_again==yes", "c_dry_p2"], ["tii_promise", "c_dry_p1"], ["", "c_dry2"]] }
	n["c_dry_p1"] = { "who": "tii", "bg": "sedge_council", "t": "You said 'I'll get your flood back.' First thing you ever said to me that I wrote down. It's still on the wall.", "to": "c_dry2" }
	n["c_dry_p2"] = { "who": "tii", "bg": "sedge_council", "t": "You said it twice. I asked if you still could, and you looked right at me, and you said it again. I told the nursery.", "to": "c_dry2" }
	n["c_dry2"] = { "who": "tii", "bg": "sedge_council", "t": "So we're the ones who can be spared. Because we were going anyway. ...Go home, ambassador. You have such a long way to go, and so long to do it in.", "to": "c_maren" }
	n["c_flood"] = { "who": "sys", "bg": "sedge_council", "set": ["sedge=flood"], "t": [
		"You say it. Open the gates. The living come before the unborn; a drought in eighty years can be planned for, and a child who never hatches cannot.",
		"The Ilu go up like a field of flowers, every colour at once. Tii-Vess is laughing and crying and already giving orders. The Korr stand very still."], "to": "c_flood2" }
	n["c_flood2"] = { "who": "thond", "bg": "sedge_council", "t": "We will open them. You asked, and we said we would hear you. In eighty years, Ambassador, remember us. You will be the only one on this stone tonight who can. Except for me.", "to": "c_maren" }
	n["c_meridian"] = { "who": "sys", "bg": "sedge_council", "set": ["sedge=meridian"], "t": [
		"You say it. Neither city trusts the other with the gates, and neither should have to. Let someone with no stake hold them.",
		"From the back, Factor Sael comes forward with a folder and a pen, unhurried, as if he had been told the time. Hathe seals it by lamplight. Lume seals it before the ink is dry."], "to": "c_mer2" }
	n["c_mer2"] = { "who": "sael", "bg": "sedge_council", "t": "Thank you, Ambassador. A witness from the Coalition. I'd left the line optional. The first flood will be released in spring, on receipt of the first payment. Everyone lives. Do sleep well.", "to": "c_mer_why" }
	n["c_machine"] = { "who": "sys", "bg": "sedge_council", "set": ["sedge=machine"], "t": [
		"You tell them. A machine at the source, older than both cities, keeping the floods. Failing. And this morning, mended: the floods return in spring, and every spring after.",
		"The Ilu hear 'the floods return' and nothing else: the stone erupts in colour. The Korr hear 'a machine' and nothing else. Thond's lips are moving. He is recounting three thousand years."], "to": "c_machine2" }
	n["c_machine2"] = { "who": "thond", "bg": "sedge_council", "t": "A clock. We counted a clock for thirty-one centuries and called it wisdom. ...The weir stays, Ambassador. Open, but it stays. I find I should like to keep one thing we made ourselves.", "to": "c_machine3" }
	n["c_machine3"] = { "branch": [["maren_speaks", "c_machine_m"], ["", "c_maren"]] }
	n["c_machine_m"] = { "who": "maren", "bg": "sedge_council", "t": "You fixed it for them. In a day. They're happy; look at them. I was here for that part, too. I hope yours lasts longer than mine did. I truly do.", "to": "c_maren" }
	n["c_truth"] = { "who": "sys", "bg": "sedge_council", "t": [
		"You tell them all of it. The pole, the song, the cores, the Count. The cairns. The glass under the snow. A machine that has kept their river for them since before either city had a name, and is dying.",
		"You tell them about the socket, and the fragment that fits it, and that you could have set it there yourself and didn't, because it is their river. Then you take it out of your pocket, warm as a hand, and put it down on the stone between the two cities, and step back."], "to": "c_truth_b" }
	n["c_truth_b"] = { "branch": [["ti>=3 & tk>=3 & maren_speaks", "c_heard"], ["", "c_split"]] }
	n["c_heard"] = { "who": "tii", "bg": "sedge_council", "t": [
		"...So nobody stole it. And nobody's owed it. It was a present. From strangers. And it's breaking, and it's nobody's fault. Huh.",
		"And that. The thing the door opened for. You carried it all the way back down the mountain and put it on the ground in front of us. Why?"], "ch": [
		{ "t": "It's yours to decide. If you want it in, carry it up and leave it there.", "set": ["offer=gift"], "to": "c_offer" },
		{ "t": "Because it's yours to decide. Borrow it: wind your clock, then give it back.", "set": ["offer=loan"], "to": "c_offer" },
		{ "t": "I don't think it should be the answer. Learn the machine yourselves.", "last": true, "to": "c_shared" }] }
	n["c_offer"] = { "who": "thond", "bg": "sedge_council", "t": [
		"A key, from a stranger. Thirty years ago a stranger gave us words, and we kept every one of them, and look where they brought us.",
		"...But this one you have not turned for us. You have put it down and stepped away from it. That is a different thing. I should like to count how different, and I find I do not need to. Speaker?"], "to": "c_offer2" }
	n["c_offer2"] = { "who": "tii", "bg": "sedge_council", "t": "I'm not counting. I'm GOING. Both of us, Thond, together, or it's just another stranger's fix with our names on it. How do we get up there?", "ch": [
		{ "t": "Kiran's courier can take you both. Tonight, if you like.", "set": ["sedge_up=fly"], "to": "c_fly" },
		{ "t": "Walk it up. One of each city. The mountain is yours too.", "set": ["sedge_up=walk"], "to": "c_walk" }] }
	n["c_fly"] = { "who": "thond", "bg": "sedge_council", "t": [
		"Korr do not fly.",
		"...No Korr has been asked. Very well. One Korr. Me. If I am unwell in your friend's small ship, Ambassador, you will not mention it for a century."], "to": "c_up" }
	n["c_walk"] = { "who": "tii", "bg": "sedge_council", "t": [
		"Walking takes nine days. I get about six thousand days, total. ...Fine. FINE. We walk. I'm riding on your shoulders, Thond, and I'm complaining the whole way.",
		"And Thond says: the Measurers walked up once a century, built a cairn, and came home. It is time one of us walked up and went in."], "to": "c_up" }
	n["c_up"] = { "branch": [["sedge_up==walk", "c_up_walk"], ["", "c_up_fly"]] }
	n["c_up_fly"] = { "who": "sys", "bg": "sedge_source_c", "t": [
		"Kiran makes the trip twice before dawn. The second time, Thond keeps his eyes open the whole way. At the door, Tii-Vess holds up the fragment, and the door opens for a nine-year-old Ilu exactly as it opened for you.",
		"At the dais they argue for most of an hour about who should do it. In the end two hands do it together, one small and mottled, one broad and plated. The ring of light steadies. Strong. Strong. Strong."], "to": "c_placed" }
	n["c_up_walk"] = { "who": "sys", "bg": "sedge_source_c", "t": [
		"Nine days up the valley: forty Ilu, nine Korr, three ferries of rope. Kiran flies you up on the last morning to meet them. At the door, Tii-Vess holds up the fragment from Thond's shoulders, and the door opens for her exactly as it opened for you.",
		"At the dais they argue for most of an hour about who should do it. In the end two hands do it together, one small and mottled, one broad and plated. The ring of light steadies. Strong. Strong. Strong."], "to": "c_placed" }
	n["c_placed"] = { "branch": [["offer==loan", "c_placed_loan"], ["", "c_placed_gift"]] }
	n["c_placed_gift"] = { "who": "thond", "bg": "sedge_source_c", "set": ["sedge=shared", "sedge_joint", "reg=left", "frag_gone", "src_done"], "t": [
		"We will leave it where it belongs. And we will keep a count of it, every dawn, one Korr and one Ilu at the same pole, until we know what it is counting.",
		"The weir stays, Ambassador. Open, but it stays. I should like to keep the thing we got wrong, so that we remember we did."], "to": "c_shared3" }
	n["c_placed_loan"] = { "who": "tii", "bg": "sedge_source_c", "set": ["sedge=shared", "sedge_joint", "reg=primed", "src_done"], "t": [
		"The robot says decades. So.",
		"She works the fragment out of the socket with both thumbs, and the ring of light holds. She puts it in your hand. 'Your loan. I won't see it falter. My grandchildren will. They'll know which mountain, and which door, and who to write to.'"], "to": "c_shared3" }
	n["c_shared"] = { "who": "tii", "bg": "sedge_council", "set": ["sedge=shared"], "t": [
		"Keep it, then. Your pocket, your rock. We'll knock.",
		"Thond. THOND. Stop counting. Half a gate. Open me half a gate for the eggs, this spring, and I'll send you every Ilu who can carry a stone, and we go up that mountain TOGETHER and look at the thing."], "to": "c_shared2" }
	n["c_shared2"] = { "who": "thond", "bg": "sedge_council", "t": [
		"...",
		"Half a gate. And a joint count: one Korr, one Ilu, the same pole, every dawn. We will not understand the machine in your lifetime, Speaker.",
		"No. But you will have begun it. In two hundred and forty years I have never been offered a thing to begin by someone who knew they would not see it end. Half a gate. Yes."], "to": "c_shared3" }
	n["c_shared3"] = { "branch": [["gift>=2", "c_shared_kids"], ["", "c_maren"]] }
	n["c_shared_kids"] = { "who": "sys", "bg": "sedge_shared", "t": "At the edge of the stone, a small blue Ilu has climbed onto the shoulders of a Korr child, and is pointing up the mountain and talking without drawing breath. He is listening. He has, after all, the time.", "to": "c_maren" }
	n["c_split"] = { "who": "sys", "bg": "sedge_council", "t": [
		"Then everyone speaks at once. Hathe: the outsider admits the drought is real. Lume: the outsider admits the weir was built on a mistake. Each city has heard its own half.",
		"Nobody looks at the fragment on the stone. Then everybody does."], "ch": [
		{ "t": "Then I'll ask you plainly. Do you want it put in?", "to": "c_ask" },
		{ "t": "Say nothing. It's theirs to argue out.", "last": true, "to": "c_collapse" }] }
	n["c_ask"] = { "who": "tii", "bg": "sedge_council", "t": [
		"WANT it? Floods! Eggs! Yes! Obviously yes!",
		"...But not by you on your own. Not again. Not one more stranger with a pen who knows best."], "to": "c_ask2" }
	n["c_ask2"] = { "who": "thond", "bg": "sedge_council", "t": "On that, the Speaker and I agree, which is new. Neither of us will let the other carry it. So you will carry it, Ambassador, and one of ours and one of theirs will stand either side of you and watch your hands.", "to": "c_asked" }
	n["c_asked"] = { "who": "sys", "bg": "sedge_source_c", "t": [
		"Kiran flies three passengers up before dawn: you, a Korr clerk with a slate, and an Ilu boat-girl who has never been higher than a roof. They stand either side of the dais and watch your hands.",
		"The fragment drops into the socket. The ring of light steadies. Strong. Strong. Strong. The clerk writes it down. The girl cries, and pretends she didn't. It would come out again if you pulled."], "ch": [
		{ "t": "Leave the fragment where it belongs.", "set": ["sedge=machine", "sedge_asked", "reg=left", "frag_gone", "src_done"], "to": "c_asked_why" },
		{ "t": "Take it back, and tell them it will need winding again.", "set": ["sedge=machine", "sedge_asked", "reg=primed", "src_done"], "to": "c_asked_why" }] }
	n["c_asked_why"] = { "who": "quill", "bg": "sedge_weir", "t": [
		"They didn't trust you enough, or each other, to carry it themselves. They trusted you enough to watch. That is more than this river had this morning.",
		"The floods come back in spring. It's mended, and it was asked for, by both of them. It is still a stranger's mending."], "to": "c_maren" }
	n["c_collapse"] = { "who": "sys", "bg": "sedge_council", "set": ["sedge=meridian", "collapse"], "t": [
		"You have told the truth to two peoples who had no reason yet to trust you with it, or each other. By full dark there are Ilu boats ramming the lower gate and Korr with poles pushing them off. The fragment sits on the stone, and nobody will touch it first.",
		"It is Factor Sael who restores order, from the back, by raising one hand with a pen in it."], "to": "c_mer2" }
	n["c_mer_why"] = { "branch": [["collapse & ti>=3 & tk>=3", "c_why_m"], ["collapse & ti>=3", "c_why_k"], ["collapse & tk>=3", "c_why_i"], ["collapse", "c_why_n"], ["", "c_maren"]] }
	n["c_why_m"] = { "who": "quill", "bg": "sedge_weir", "t": ["Both cities had come to trust you. That was the part you could do. The hardest half of the truth was Ambassador Ostrow's to tell, and she never stood up to tell it. From a stranger, it only sounded like blame.", "The Meridian holds the gates now and runs the floods from the reservoir. The machine under the snow goes on failing, and the fragment comes home with us. Everyone will live, and the river is no longer theirs."], "to": "c_maren" }
	n["c_why_k"] = { "who": "quill", "bg": "sedge_weir", "t": ["Lume had come to trust you. Hathe hadn't, not yet. To the Korr, it sounded like an outsider taking the Ilu's side, so they heard only their own half, and so did everyone else.", "The Meridian holds the gates now and runs the floods from the reservoir. The machine under the snow goes on failing, and the fragment comes home with us. Everyone will live, and the river is no longer theirs."], "to": "c_maren" }
	n["c_why_i"] = { "who": "quill", "bg": "sedge_weir", "t": ["Hathe had come to trust you. Lume hadn't, not yet. To the Ilu, it sounded like an outsider taking the Korr's side, so they heard only their own half, and so did everyone else.", "The Meridian holds the gates now and runs the floods from the reservoir. The machine under the snow goes on failing, and the fragment comes home with us. Everyone will live, and the river is no longer theirs."], "to": "c_maren" }
	n["c_why_n"] = { "who": "quill", "bg": "sedge_weir", "t": ["Neither city knew you well enough yet. A hard truth from a stranger only sounds like a side being taken, and each of them heard you take the other's.", "The Meridian holds the gates now and runs the floods from the reservoir. The machine under the snow goes on failing, and the fragment comes home with us. Everyone will live, and the river is no longer theirs."], "to": "c_maren" }
	n["c_maren"] = { "branch": [["sedge==shared", "c_maren_shared"], ["", "c_maren_ask"]] }
	n["c_maren_ask"] = { "who": "maren", "bg": "sedge_weir", "t": "So, {name}. You'll be going. That's the regulation. It's a good regulation; I've had thirty years to check. ...Is there room on the Wren, Ambassador? I'm only asking. I haven't decided to want it.", "ch": [
		{ "t": "Come home, Maren. Thirty years is enough.", "set": ["maren=home"], "to": "c_maren_home" },
		{ "t": "I think you're still needed here.", "set": ["maren=stays"], "to": "c_maren_stay" }] }
	n["c_maren_home"] = { "who": "maren", "bg": "sedge_weir", "t": "...Yes. All right. I'll want an hour to say goodbye, which in Lume is a state funeral. Q-11. Is my bunk still the one that rattles?", "to": "c_maren_home2" }
	n["c_maren_home2"] = { "who": "quill", "bg": "sedge_weir", "t": "It rattles. I never fixed it. Thirty years of maintenance crews have offered, and I told every one of them it couldn't be done. Welcome aboard, Ambassador Ostrow.", "to": "!end:sedge" }
	n["c_maren_stay"] = { "who": "maren", "bg": "sedge_weir", "t": "Hah. Yes. I thought you'd say that; I'd have said it. Somebody ought to be here when it goes wrong who remembers how it started. Q-11. Keep the dent.", "to": "c_maren_stay2" }
	n["c_maren_stay2"] = { "who": "quill", "bg": "sedge_weir", "t": "I intend to. You are still on my panel, Ambassador. I have decided that is not the same as being in the past.", "to": "!end:sedge" }
	n["c_maren_shared"] = { "who": "maren", "bg": "sedge_shared", "set": ["maren=stays"], "t": [
		"Don't ask me to come home. Not now. For the first time in thirty years I'm not the one holding it up. I'd like to sit on my step and watch somebody else do it badly.",
		"Q-11. Look after this one. This one asks."], "to": "c_maren_shared2" }
	n["c_maren_shared2"] = { "who": "quill", "bg": "sedge_shared", "t": "I've noticed. It's very inconvenient. Goodbye, Maren. I'm moving you to a different folder.", "to": "!end:sedge" }
	return n



static func ending(s: Dictionary) -> Dictionary:
	var o := str(s.get("sedge", ""))
	var c: Array = []
	if o == "dry":
		c = [["sys", "Hathe's reservoir fills. In eighty years, when the floods fail, sixty thousand Korr will live through it, and some will remember who told them to hold on.", "sedge_dry"],
			["sys", "In Lume the far pool does not wake. The reeds thin. Families take their boats downriver to the coast, a few each season. Tii-Vess is Speaker to the end of a short term, and nobody stands for the next.", "sedge_dry"]]
	elif o == "flood":
		c = [["sys", "The gates open on the first day of spring. The river comes down brown and loud. In the nursery, four years of eggs wake within an hour of each other. Nolo meets her children.", "sedge_flood"],
			["sys", "In Hathe the Measurers begin a new count: days of water remaining. They cut it small. They have eighty years to think of something, and they are good at thinking slowly. They do not ask the Coalition again.", "sedge_flood"]]
	elif o == "machine":
		c = [["sys", "The flood comes on the four hundred and twelfth day, to the hour. The eggs wake. The weir stands open, a monument to a fear that turned out to have an owner.", "sedge_flood"],
			["sys", ("Under the snow the fragment glows in its socket, and the river keeps its appointments, and nobody on Sedge knows how. They only know it was mended once, by a stranger, " + ("while one of each of them watched." if s.get("sedge_asked", false) else "in a day.") if str(s.get("reg", "")) == "left" else "Under the snow the regulator runs on a borrowed charge. Two Ilu lifetimes, perhaps. The key is in a cradle on a ship eleven days away, and getting further."), "sedge_source_c"]]
	elif o == "shared" and s.get("sedge_joint", false):
		c = [["sys", "The flood comes on the four hundred and twelfth day. Both cities are on the weir to see it: the Korr early, in ranks, the Ilu late and all at once. In the nursery, four years of eggs wake within an hour of each other.", "sedge_flood"],
			["sys", ("Under the snow the fragment glows in its socket. Every dawn one Korr and one Ilu read the same pole and cut the same number. They are not counting a river any more. They are learning a machine, slowly, together." if str(s.get("reg", "")) == "left" else "Under the snow the regulator runs on a charge two peoples wound together. The key is in a cradle on the Wren. On the stone below the weir, a new tally has begun: days until it falters, and whose turn it will be to climb."), "sedge_source_c"]]
	elif o == "shared":
		c = [["sys", "Half a gate. It is not enough water, and it is not a full reservoir, and both cities complain about it constantly, to each other, in person, which they had not done for thirty years.", "sedge_shared"],
			["sys", "In the autumn a party goes up the mountain: nine Korr, forty Ilu, three ferries of rope. They stand in front of a door that will not open for them. They sit down in the snow, together, and start to argue about why.", "sedge_source_c"]]
	else:
		if s.get("collapse", false):
			c.append(["sys", "The council broke apart on the stone. By morning both cities had signed the gates over to the Meridian, because it was the only thing left that neither of them had to trust.", "sedge_weir"])
		c += [["sys", "The Meridian's engineers arrive within the month. New seals on the gates. The first flood is released in spring, exactly as contracted. The eggs wake. The reservoir fills on schedule.", "sedge_weir"],
			["sys", "Everyone lives. Every spring a Varr clerk walks the boardwalks of Lume with a ledger, and climbs the terraces of Hathe with the same ledger. The river is very well run. It is nobody's.", "sedge_weir"]]
	var loose: bool = str(s.get("rill", "")) == "left" or (str(s.get("rill", "")) == "told" and not s.get("tii_rill", false))
	if loose and o != "flood":
		c.append(["sys", "Three nights after you left, someone knocked the pin out of gate three. The wave reached Lume before dawn. The Tide House stood. The nursery's far wall did not.", "sedge_weir"])
	if s.get("sedge_hid", false):
		c.append(["quill", "I've written that there's a machine under the snow, and I've written that we didn't mention it. I've left a space in between the two, Ambassador, in case you should ever want to put something there.", "sedge_source_c"])
	c.append(["quill", "Course laid in. One request answered. I've stopped saying 'solved'; Ambassador Ostrow cured me of that. The map still has lights on it." if str(s.get("maren", "")) != "home" else "Course laid in. One request answered, one ambassador recovered. She's already complaining about the kettle. The map still has lights on it.", "space_transit"])
	var lines := []
	var ok := o if o != "meridian" or not s.get("collapse", false) else "collapse"
	if o == "shared" and s.get("sedge_joint", false):
		ok = "joint"
	var primed := str(s.get("reg", "")) != "left"
	lines.append("The river: " + { "dry": "the weir stays shut, and Hathe keeps the water", "flood": "the weir opens for the spring flood", "machine": (("you set the key while both cities watched" if s.get("sedge_asked", false) else "the old regulator runs again, for a few decades") if primed else ("you set the key while both cities watched" if s.get("sedge_asked", false) else "the old regulator runs again, and keeps time")), "shared": "the gates are shared, half open, counted together", "joint": "both cities carried the key up and set it in together", "meridian": "the Meridian runs the weir, for a fee", "collapse": "the council broke down, and the Meridian took the gates" }.get(ok, "undecided"))
	lines.append("Lume, the Ilu: " + { "dry": "the far pool stays dry; families leave", "flood": "the eggs wake; the nursery lives", "machine": "the floods come on time; the eggs wake", "shared": "some water, and a voice at the gate", "joint": "the floods come on time; the eggs wake", "meridian": "the eggs wake, on contract", "collapse": "the eggs wake, on contract" }.get(ok, "waiting"))
	lines.append("Hathe, the Korr: " + { "dry": "ready for the long drought", "flood": "their reserve spent; the drought is theirs to face", "machine": "the drought they feared will not come", "shared": "a smaller reserve, and neighbours", "joint": "the drought will not come; they count it together", "meridian": "the reservoir fills, on contract", "collapse": "the reservoir fills, on contract" }.get(ok, "waiting"))
	var rg := str(s.get("reg", ""))
	if not s.get("src_back", false) and rg == "":
		lines.append("The regulator: never found; the fragment is aboard")
	elif rg == "left":
		lines.append("The regulator: running; the fragment stays in it")
	elif rg == "primed":
		lines.append("The regulator: running on a charge; the fragment is aboard")
	else:
		lines.append("The regulator: still failing; the fragment is aboard")
	lines.append("Maren Ostrow: " + ("coming home" if str(s.get("maren", "")) == "home" else "still on Sedge"))
	lines.append("Rill: " + ("not stopped" if loose else { "calm": "talked down", "told": "stopped by his Speaker" }.get(str(s.get("rill", "")), "never met")))
	lines.append("Orrin and Sisi: " + ("a bead and a floating stone" if int(s.get("gift", 0)) >= 2 else "still apart"))
	return { "cards": c, "lines": lines, "head": "SEDGE", "title": "Whose Time Counts", "scene": "sedge_weir" if o != "shared" else "sedge_shared" }
