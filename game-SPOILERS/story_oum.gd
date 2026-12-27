extends RefCounted






static func missions() -> Dictionary:
	return {
		"u_m_water": { "title": "Lowtide's request", "text": "'Our water is forgetting how to be water.' Keeper Sennah sits at the ring of council stones in the middle of the village, north of where the Wren came down." },
		"u_m_look": { "done": "u_obsA & u_obsB & u_obsC & u_obs_lamps", "then": "u_m_test", "title": "Three pools", "text": "Lowtide drinks from glowmoss pools. One is failing. Look at all of them, and at whatever is near them: the school pool east of the stones, the weaver's pool to the west, and one far out on the flats to the south-west." },
		"u_m_test": { "steps": ["u_cloth", "u_placed", "u_rested"], "title": "One patch of dark", "text": "A guess is cheap. Change one thing for one patch of moss and nothing else, and give it a night. The Wren has a bunk." },
		"u_m_council": { "steps": ["u_met_tavi"], "done": "oum", "title": "Speak at the stones", "text": "Keeper Sennah can call the council whenever you ask. Lowtide will act on what you tell it." },
		"u_m_mim": { "opt": true, "title": "Mim's slate", "text": "Mim, a night-school student, has written something down and doesn't dare show it to the person it is for. She sits by the school pool." },
		"u_m_shore": { "opt": true, "title": "The Old Shore", "text": "East along the waterline there is a ruin of dark glass, older than the village. Dab says the way under it only opens when the tide is right out." },
	}

static func journal() -> Dictionary:
	return {
		"u_w_oum": { "cat": "Worlds", "world": "Oum", "title": "Oum", "text": "A tidal world of pale salt flats under a violet dusk that lasts most of the day, with a ringed moon. One village, Lowtide, where the flats meet a shallow sea. Four hundred people and no river." },
		"u_sp_oumi": { "cat": "Species", "world": "Oum", "title": "The Oumi", "text": "Small, amphibious, three-eyed, and never seen without a shell hat. Lowtide's Oumi get all their drinking water from glowmoss, which filters the sea. Keepers tend the moss; the role passes down through families." },
		"u_greet": { "cat": "Species", "world": "Oum", "title": "Oumi greeting", "text": "An Oumi greets by closing all three eyes, one at a time, left to right. It means: I trust you enough to stop watching you. You have two eyes. Quill supplies the third by dimming its lens." },
		"u_song": { "cat": "Records", "world": "Oum", "title": "The dusk song", "text": "Keepers sing to the pools at dusk: 'Rest, small lights. The day was long. The dark is your cup. Drink, and be strong.' Sennah does not know what the third line means. Neither did her mother." },
		"u_weave": { "cat": "Species", "world": "Oum", "title": "Shade-weave", "text": "A craft of the Keeper families. Light cannot pass through it; air can. Used for awnings, fish racks, and for keeping lamp-glare out of a weaver's eyes at night." },
		"u_obsA": { "cat": "Records", "world": "Oum", "title": "Observation: school pool", "text": "Beside the night school. Glow about a fifth of normal, and the water tastes of salt. Tissue intact: no parasites, no rot. Salinity normal for this coast." },
		"u_obsA_x": { "cat": "Records", "world": "Oum", "title": "Observation: filter cells", "text": "The school pool's filter cells are all stuck open. Healthy filter-feeders cycle between open and closed. These never close." },
		"u_obsB": { "cat": "Records", "world": "Oum", "title": "Observation: weaver's pool", "text": "Healthy and bright. Salinity normal for this coast. Ishe rolls a mat of shade-weave over it every night to keep the glare off." },
		"u_obsC": { "cat": "Records", "world": "Oum", "title": "Observation: far pool", "text": "Healthy and very bright. Salinity normal for this coast. Untended: no path, no lamps, and nobody sings to it." },
		"u_obs_salt": { "cat": "Records", "world": "Oum", "title": "Observation: salt works", "text": "Lowtide doubled its salt pans last season. The runoff channel is cut north, to the open sea, and the tide carries it away from the pools." },
		"u_obs_lamps": { "cat": "Records", "world": "Oum", "title": "Observation: Varr lamps", "text": "Varr Meridian manufacture. Sealed power cell, broad-spectrum light, no switch. Shining without a break for forty-one nights." },
		"u_eng_hood": { "cat": "Records", "world": "Oum", "title": "Observation: lamp housing", "text": "No switch, by design. But the lamp head would take a hood or a filter easily." },
		"u_obs_test": { "cat": "Records", "world": "Oum", "title": "Observation: the covered patch", "text": "After one night under shade-weave, the covered patch of the school pool glowed twice as bright as the moss beside it." },
		"u_shard": { "cat": "Artifacts", "world": "Oum", "title": "Tide-glass shard", "text": "Centuries older than Lowtide. A carving of a pool under stars. Each tuft of moss is drawn as a small closed eye." },
		"u_manual": { "cat": "Records", "world": "Oum", "title": "The Old Shore", "text": "A chamber of spiral glass under the ruin east of Lowtide. Its carvings show moss with closed eyes under stars, a loom, and four lines of marks in the rhythm of the dusk song. Whoever planted the glowmoss here left the instructions as a lullaby and a weaving pattern, because those outlast everything else." },
		"u_frag": { "cat": "Artifacts", "world": "Oum", "title": "Lowtide fragment", "text": "A thumb-sized piece of dark spiral glass from the dais at the Old Shore. Its carved arc does not match your own fragment. It matches the gap beside it." },
		"u_p_sennah": { "cat": "People", "world": "Oum", "title": "Keeper Sennah", "text": "Eldest Keeper of Lowtide's glowmoss. Believes the pool is failing because the young have stopped coming to the dusk song. Did not ask for the Coalition." },
		"u_p_fear": { "cat": "People", "world": "Oum", "title": "What Sennah fears", "text": "If a machine makes the water, there is nothing left to keep. She is the last Keeper who knows all the pools." },
		"u_p_tavi": { "cat": "People", "world": "Oum", "title": "Tavi", "text": "Teaches the night school under the Varr lamps: eleven Oumi can now read. Wrote the message to the Coalition. Blames salt-works runoff and wants a purifier." },
		"u_p_dab": { "cat": "People", "world": "Oum", "title": "Dab", "text": "A child of Lowtide, in a hat that isn't Dab's. Knows everything that happens in the village and several things that haven't happened yet." },
		"u_p_ishe": { "cat": "People", "world": "Oum", "title": "Ishe", "text": "Lowtide's best weaver. Calls her work useful rather than beautiful, and lends it for the price of a story." },
		"u_p_orrel": { "cat": "People", "world": "Oum", "title": "Orrel", "text": "Works the salt pans all day and sits on the third bench of the night school all evening. Tired of being the reason for things." },
		"u_p_mim": { "cat": "People", "world": "Oum", "title": "Mim", "text": "A night-school student. As a child she stood at the pools every dusk. The first thing she ever wrote without help was the dusk song." },
		"u_p_kesh": { "cat": "People", "world": "Varr Meridian", "title": "Factor Kesh", "text": "A Meridian lamp trader. Gave Lowtide its first dozen lamps and sells the rest. Also sells water filters: the unit is free, the cores are replaced each season. He can answer a call in a day. Earth takes thirty-eight." },
	}

static func hint(s: Dictionary) -> String:
	if not s.get("u_met_sennah", false):
		return "The message was about water, and the Keeper of the water sits at the ring of stones, straight north of the ship. I'd start by being polite to her. Ask a local how."
	var scanned := 0
	for k in ["u_obsA", "u_obsB", "u_obsC"]:
		if s.get(k, false):
			scanned += 1
	if scanned < 3:
		return "One sample is an anecdote. I count three pools: beside the school, east of the stones; beside the weaver's awning, west; and one far out on the flats, south-west, past the last lantern. We've scanned %d." % scanned
	if not s.get("u_obs_lamps", false):
		return "Three pools, the same water, and one of them is sick. So stop looking at the water. What is different around them? I'd look hard at whatever stands next to the sick one."
	if not s.get("u_cloth", false) and not s.get("u_test", false):
		return "A hypothesis is cheap. To test it we'd change one thing, for one patch of moss, and nothing else. The weaver, west of the stones, makes cloth that light can't get through."
	if not s.get("u_placed", false):
		return "The school pool is the sick one. That's where a test would mean something."
	if not s.get("u_test", false):
		if not s.get("u_rested", false):
			return "Results take time, and moss doesn't keep our hours. The ship has a bunk, port side."
		return "It's been a night. I'd look under that cloth."
	if not s.get("u_met_tavi", false):
		return "We have evidence. We haven't yet spoken to everyone who will have to live with what we say. The teacher is in the school pavilion."
	return "I think we know what we know. Sennah can call the council when you're ready. What you tell them is your decision, not mine."

static func nodes() -> Dictionary:
	var n := { }

	n["u_go"] = { "who": "quill", "t": "Oum. Four days. One village, and a one-line request: 'Our water is forgetting how to be water.' I have read it thirty times. It does not get less odd.", "ch": [
		{ "t": "Set the course.", "to": "u_go2" },
		{ "t": "Let me think.", "to": "" }] }
	n["u_go2"] = { "who": "sys", "bg": "space_transit", "set": ["loc=oum", "j:u_w_oum", "m:u_m_water"], "t": "Four days. The Service file on Oum is one page long. It says: tidal, breathable, one settlement, no prior contact. Pencilled in the margin: 'They asked for us by name. How did they know the name?'", "to": "u_go3" }
	n["u_go3"] = { "who": "sys", "bg": "oum_arrival", "t": [
		"Oum. Salt flats to every horizon, pale as paper, under a violet dusk and a thin new moon. You set the Wren down where the flats meet a shallow sea.",
		"A little way north: domes made of enormous shells, amber lanterns, and a few small round people who have stopped what they were doing to stare."], "to": "u_go4" }
	n["u_go4"] = { "branch": [["maren==home", "u_go_maren"], ["", "u_go5"]] }
	n["u_go_maren"] = { "who": "maren", "t": "I'll stay with the kettle, {name}. One world's worth of fixing was all I had in me. Go and listen. You're better at it than I was.", "to": "u_go5" }
	n["u_go5"] = { "who": "quill", "t": [
		"Lowtide. Four hundred Oumi, one industry, no prior contact with the Coalition. I'm a survey unit, so I suggest we survey.",
		"Talk to people. Look at things. I'll scan whatever you point me at. Press {Y} if you want my read on where to look next, though I reserve the right to be unhelpful."], "to": "" }
	n["u_hatch"] = { "who": "sys", "t": "The boarding hatch. Outside: salt air, lantern light, and the sound of a very small person failing to whisper.", "ch": [
		{ "t": "Step outside.", "to": "!warp:lowtide,32,50.3,d" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["u_helm"] = { "who": "quill", "t": "We don't leave while the request stands, Ambassador. Speak at the stones first. Then the helm is yours.", "to": "" }
	n["u_starmap"] = { "who": "sys", "t": "Oum fills the map: a pale world with one small amber light on it, right at the edge of the sea.", "to": "" }
	n["u_comms"] = { "who": "sys", "t": "The long-range set. One message, nineteen days old, from Noor: 'Survey has NOTHING on Oum. Bring me back something old. I don't mean a souvenir. I mean OLD.'", "to": "" }
	n["u_bunk"] = { "branch": [["u_placed & !u_rested", "u_bunk_rest"], ["", "u_bunk_no"]] }
	n["u_bunk_no"] = { "who": "sys", "t": "Your bunk. Outside it is dusk, as it has been since you landed and will be for hours yet. You've done nothing so far worth sleeping on.", "to": "" }
	n["u_bunk_rest"] = { "who": "sys", "t": "Your bunk. The cloth is on the pool. There's nothing to do now but give it a night.", "ch": [
		{ "t": "Sleep until tomorrow's dusk.", "to": "u_bunk_rest2" },
		{ "t": "Not yet.", "to": "" }] }
	n["u_bunk_rest2"] = { "who": "sys", "bg": "lowtide_night", "set": ["u_rested", "m:u_m_shore"], "t": [
		"You sleep. Lowtide doesn't, quite: through the port you can see the school's lamps burning white over the benches all night, and nobody sitting on them.",
		"When you wake, the tide has gone out further than you have seen it. East along the shore, something dark and curved is standing clear of the water."], "to": "" }
	n["u_qs"] = { "branch": [["", "eu_quill"]] }


	n["eu_quill"] = { "who": "quill", "t": "Ready when you are, Ambassador. I have salt in my hover vents and a great many questions.", "ch": [
		{ "t": "Where should I look next?", "to": "_hint" },
		{ "t": "What do you make of Lowtide?", "to": "u_q_think" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["u_q_think"] = { "branch": [["oum", "u_q_t5"], ["u_shore", "u_q_t4"], ["u_test", "u_q_t3"], ["u_met_sennah & u_met_tavi", "u_q_t2"], ["", "u_q_t1"]] }
	n["u_q_t1"] = { "who": "quill", "t": "I make a village with one problem and, I suspect, two explanations for it. There are always two. They are usually both about the other half of the village.", "to": "" }
	n["u_q_t2"] = { "who": "quill", "t": "The Keeper blames the school. The teacher blames the salt. Each has picked the cause that would prove them right about the other. I'd like a third opinion. Preferably the moss's.", "to": "" }
	n["u_q_t3"] = { "who": "quill", "t": "We know the cause. I'd point out that knowing the cause and knowing what to do are different instruments, and I am only the first one.", "to": "" }
	n["u_q_t4"] = { "who": "quill", "t": "Somebody stood on this shore before the Oumi could count, and left them a plant, a cloth and a song. And then left. I keep arriving at that last part.", "to": "" }
	n["u_q_t5"] = { "who": "quill", "t": "It's spoken. I'd like to come back in a year and taste the water. That is not a figure of speech; I have a sensor for it.", "to": "" }


	n["eu_dab"] = { "branch": [["!u_met_dab", "u_dab_1"], ["u_rested & !u_dab_shore", "u_dab_shore"], ["u_greeted", "u_dab_proud"], ["u_met_sennah", "u_dab_oops"], ["", "u_dab_again"]] }
	n["u_dab_1"] = { "who": "dab", "set": ["u_met_dab", "j:u_p_dab", "j:u_sp_oumi"], "t": [
		"You came out of the sky-shell! I saw! I saw the whole thing!",
		"You've only got TWO eyes. What happened to the middle one?"], "ch": [
		{ "t": "I never had one.", "to": "u_dab_never" },
		{ "t": "I keep it somewhere safe.", "to": "u_dab_safe" }] }
	n["u_dab_never"] = { "who": "dab", "t": "Never? ...That's so sad. How do you know what's right in front of you?", "to": "u_dab_greet" }
	n["u_dab_safe"] = { "who": "sys", "t": "Dab goes very still.", "to": "u_dab_safe2" }
	n["u_dab_safe2"] = { "who": "dab", "t": "...Is it in the floating one? Is the floating one your EYE? That's the best thing I've ever heard.", "to": "u_dab_greet" }
	n["u_dab_greet"] = { "who": "dab", "t": "You have to do the greeting, or Keeper Sennah will think you're rude. You close your eyes one at a time. Like this.", "to": "u_dab_greet2" }
	n["u_dab_greet2"] = { "who": "sys", "t": "Dab closes three eyes in sequence, left to right, then pops them all open at once.", "to": "u_dab_greet3" }
	n["u_dab_greet3"] = { "who": "dab", "t": "It means 'I trust you enough to stop watching you.' But you've only got the two...", "to": "u_dab_greet4" }
	n["u_dab_greet4"] = { "who": "quill", "set": ["j:u_greet"], "t": "Close the left. Close the right. Then I'll dim my lens. Between us we have three. I've been part of worse diplomatic compromises.", "to": "" }
	n["u_dab_again"] = { "who": "dab", "t": "Keeper Sennah is at the council stones. Straight up the path. Don't forget the eyes!", "to": "" }
	n["u_dab_proud"] = { "who": "dab", "t": "Everyone's saying the sky person has manners! I taught you that. Tell them I taught you.", "ch": [
		{ "t": "Why have you got so many hats?", "if": "!mg_hats & loc==oum", "to": "u_hats_1" },
		{ "t": "I'll tell them.", "to": "" }] }
	n["u_hats_1"] = { "who": "dab", "t": "They're not mine! They're everybody's! You can fit a whole person in one. I go under, and then we all run about, and you've got to say which is me. NOBODY ever gets it. Do you want to not get it?", "ch": [
		{ "t": "I'd love to not get it.", "to": "!mini:hats>u_hats_2" },
		{ "t": "Not just now.", "to": "" }] }
	n["u_hats_2"] = { "branch": [["mg_hats>=4", "u_hats_w"], ["", "u_hats_l"]] }
	n["u_hats_w"] = { "who": "dab", "t": "You're really good at it. Is it because there's only two of them? Do they get the bits that the other one would've had? ...I'm going to try it with one shut.", "to": "u_hats_q" }
	n["u_hats_l"] = { "who": "dab", "t": "It's all right. Grown-ups can't do it. My parent can't do it, and I'm IN there going 'I'm in here'.", "to": "u_hats_q" }
	n["u_hats_q"] = { "who": "quill", "t": "One of those hats had nobody in it, Ambassador. I counted the feet. I'm not going to mention it to the Keeper. I only wanted somebody else to know.", "to": "" }
	n["u_dab_oops"] = { "who": "dab", "t": "You didn't do the eyes, did you. She told everybody you tried to sell her your arm.", "ch": [
		{ "t": "What are all those hats for?", "if": "!mg_hats & loc==oum", "to": "u_hats_1" },
		{ "t": "I'll do better.", "to": "" }] }
	n["u_dab_shore"] = { "who": "dab", "set": ["u_dab_shore"], "t": [
		"The tide's right out! Did you see? You can get UNDER the Old Shore when it's like this. East, along the water, where the rock goes dark.",
		"We're not allowed. I go all the time. There's a room. It hums. Don't tell my parent. Don't tell Keeper Sennah. Don't tell anyone, I've told everyone."], "to": "" }


	n["eu_sennah"] = { "branch": [["oum", "u_sen_done"], ["!u_met_sennah", "u_sen_1"], ["", "u_sen_hub"]] }
	n["u_sen_1"] = { "who": "sys", "set": ["u_met_sennah", "j:u_p_sennah"], "t": "An elder Oumi, her shell hat worn smooth with age, watches you approach. She says nothing. She is waiting for something.", "ch": [
		{ "t": "Bow.", "to": "u_sen_bow" },
		{ "t": "Offer your hand.", "to": "u_sen_hand" },
		{ "t": "Close one eye, then the other. Quill dims its lens.", "if": "u_greet", "to": "u_sen_greet" }] }
	n["u_sen_bow"] = { "who": "sennah", "t": "You are folding yourself. Are you unwell?", "to": "u_sen_2" }
	n["u_sen_hand"] = { "who": "sennah", "t": "You are showing me an empty limb. I have nothing to put in it, and I do not wish to buy it.", "to": "u_sen_2" }
	n["u_sen_greet"] = { "who": "sys", "set": ["u_greeted", "u_tk+1"], "t": "Sennah's three eyes widen. Then they close, one by one.", "to": "u_sen_greet2" }
	n["u_sen_greet2"] = { "who": "sennah", "t": "Someone taught the sky person to stop watching. And the little lamp too. Good. Then we can talk.", "to": "u_sen_2" }
	n["u_sen_2"] = { "who": "sennah", "set": ["md:u_m_water", "m:u_m_look"], "t": [
		"I am Sennah. I keep the glowmoss, as my mother's mother kept it. The moss drinks the sea and gives us water. It is all the water Lowtide has ever had.",
		"Since the last double-tide, the pool by the school has been going dim. The water from it tastes of the sea again.",
		"The young ones stopped coming to the dusk song. I think the moss has noticed."], "to": "u_sen_hub" }
	n["u_sen_hub"] = { "who": "sennah", "t": "Speak, then.", "ch": [
		{ "t": "Would you sing the dusk song for me?", "if": "!u_song", "to": "u_sen_song" },
		{ "t": "What do you want from the Coalition?", "if": "!u_asked_want", "to": "u_sen_want" },
		{ "t": "What are you afraid of losing?", "if": "bg==med & !u_p_fear", "to": "u_sen_fear" },
		{ "t": "I've been under the Old Shore. Your song is written on the wall.", "if": "u_shore & u_song & !u_told_shore", "to": "u_sen_shore" },
		{ "t": "Call the council. I'm ready to speak.", "to": "u_council_confirm" },
		{ "t": "Nothing for now.", "to": "" }] }
	n["u_sen_song"] = { "who": "sys", "t": "She sings, low, in a voice like water over stones. Quill renders the words a beat behind.", "to": "u_sen_song2" }
	n["u_sen_song2"] = { "who": "sennah", "set": ["j:u_song"], "t": "'Rest, small lights. The day was long. The dark is your cup. Drink, and be strong.'", "ch": [
		{ "t": "Say nothing until the last note has faded.", "set": ["u_tk+1"], "to": "u_sen_song_quiet" },
		{ "t": "What does 'the dark is your cup' mean?", "to": "u_sen_song_ask" }] }
	n["u_sen_song_quiet"] = { "who": "sennah", "t": "You listen like a Keeper. Most visitors listen like traders.", "to": "u_sen_hub" }
	n["u_sen_song_ask"] = { "who": "sennah", "t": [
		"It is the song. It means what it has always meant.",
		"...I do not know. My mother did not know either."], "to": "u_sen_hub" }
	n["u_sen_want"] = { "who": "sennah", "set": ["u_asked_want"], "t": [
		"I did not ask you here. Tavi did. Tavi wants a machine. I want my pools back.",
		"But I will hear anyone who listens first."], "to": "u_sen_hub" }
	n["u_sen_fear"] = { "who": "sennah", "set": ["j:u_p_fear", "u_tk+1"], "t": [
		"...No one has asked me that.",
		"If a machine makes the water, there is nothing to keep. I am the last Keeper who knows all the pools.",
		"I would be an old woman who sings to puddles."], "to": "u_sen_hub" }
	n["u_sen_shore"] = { "who": "sennah", "set": ["u_told_shore", "u_tk+1"], "t": [
		"The Old Shore is not a place we go. My mother said the glass remembers things, and that it is rude to make it.",
		"...Four lines. In marks. In the song's own step. And the moss drawn asleep under stars.",
		"Then it was never a prayer. It was instructions. Somebody told us how, and we kept the tune and lost the meaning. A hundred Keepers. And me."], "to": "u_sen_shore2" }
	n["u_sen_shore2"] = { "who": "sennah", "t": "I am not ashamed. Do not think it. A thing sung for a thousand years by people who did not understand it, and it still arrived. That is what Keepers are for.", "to": "u_sen_hub" }
	n["u_sen_done"] = { "who": "sennah", "t": "It is spoken, sky person. Go well. Close your eyes at the next shore before you open your mouth.", "to": "" }
	n["u_council_confirm"] = { "branch": [["!u_obs_lamps", "u_council_warn"], ["", "u_council_confirm2"]] }
	n["u_council_warn"] = { "who": "quill", "t": "For the record, Ambassador: I don't think we know enough yet. But it's your call.", "to": "u_council_confirm2" }
	n["u_council_confirm2"] = { "who": "sennah", "t": "I will call Tavi and the others to the stones. Once you speak there, Lowtide will act on what you say. Are you ready?", "ch": [
		{ "t": "I'm ready.", "to": "u_council_0" },
		{ "t": "Not yet.", "to": "" }] }
	n["eu_hats"] = { "who": "sys", "t": "A row of very old shell hats on pegs: every Keeper of Lowtide, back past counting. The last peg is empty. It has been dusted.", "to": "" }
	n["eu_kpool"] = { "who": "sys", "t": "A small indoor pool of glowmoss, bright and well. Sennah's own. A square of shade-weave is folded on the rim; she covers it when she lights her lantern, 'because it likes to sleep'. She has never wondered why.", "to": "" }
	n["eu_kshelf"] = { "who": "sys", "t": "Jars of dried moss, each labelled with a knot instead of a word: one knot per pool, per year. It is a library. It simply isn't written.", "to": "" }
	n["eu_knook"] = { "who": "sys", "t": "A sleeping nook curtained in shade-weave. Keepers sleep in the dark. It is considered good manners toward the moss.", "to": "" }
	n["eu_jars"] = { "who": "sys", "t": "Clay jars of drinking water, lids tied down. The ones from the school pool have been set apart and marked with a strip of red cloth.", "to": "" }


	n["eu_tavi"] = { "branch": [["oum", "u_tavi_done"], ["!u_met_tavi", "u_tavi_1"], ["", "u_tavi_hub"]] }
	n["u_tavi_1"] = { "who": "tavi", "set": ["u_met_tavi", "j:u_p_tavi"], "t": [
		"You're the Coalition ambassador! I wrote the message. A trader told me your people's name. I wasn't sure anyone would come.",
		"I'm Tavi. I teach, after the salt pans close. Before the lamps there was no 'after'. You worked until dark, and then it was dark.",
		"Now eleven of us can read. Twelve, if Dab ever sits still."], "ch": [
		{ "t": "Show me a lesson.", "to": "u_tavi_lesson" },
		{ "t": "What do you think is wrong with the water?", "to": "u_tavi_theory" }] }
	n["u_tavi_lesson"] = { "who": "sys", "set": ["u_saw_lesson", "u_tt+1"], "t": "Tavi holds up a slate. In careful marks it reads: THE SEA IS BIG. I AM SMALL. I AM NOT AFRAID. Three students read it aloud, badly, and with enormous pride.", "to": "u_tavi_lesson2" }
	n["u_tavi_lesson2"] = { "who": "tavi", "t": "We wrote that one ourselves.", "to": "u_tavi_gate" }
	n["u_tavi_gate"] = { "branch": [["u_heard_theory", "u_tavi_hub"], ["", "u_tavi_theory"]] }
	n["u_tavi_theory"] = { "who": "tavi", "set": ["u_heard_theory"], "t": [
		"It's the salt works. We doubled the pans last season, and now the pool nearest the village is sick. It's runoff. It has to be.",
		"Sennah says it's because we skip her song. We skip it because we're in class.",
		"Your Coalition has machines that make water clean. One of those, and it wouldn't matter what the moss does."], "ch": [
		{ "t": "I'll look into it before I promise anything.", "to": "u_tavi_fair" },
		{ "t": "Whatever I recommend, I'll hear you out first.", "set": ["u_promised", "u_tt+1"], "to": "u_tavi_promise" }] }
	n["u_tavi_fair"] = { "who": "tavi", "t": "That's fair. Just... don't let them take the lamps. Whatever else happens.", "to": "" }
	n["u_tavi_promise"] = { "who": "tavi", "t": "Then you're already better than I feared.", "to": "" }
	n["u_tavi_hub"] = { "who": "tavi", "t": "Ambassador. Class is between slates. What do you need?", "ch": [
		{ "t": "Show me a lesson.", "if": "!u_saw_lesson", "to": "u_tavi_lesson" },
		{ "t": "What would you do without the lamps?", "to": "u_tavi_nolamps" },
		{ "t": "Why did you want to read so badly?", "if": "!u_tavi_why", "to": "u_tavi_why" },
		{ "t": "Nothing for now.", "to": "" }] }
	n["u_tavi_nolamps"] = { "who": "tavi", "t": "Stop. That's all. Class ends when the light does.", "to": "" }
	n["u_tavi_why"] = { "who": "tavi", "set": ["u_tavi_why"], "t": [
		"A trader came when I was small. Not Kesh; before Kesh. He wrote our salt price on a slate and we all nodded, because none of us could tell what it said.",
		"My parent put a thumb-mark under it. It said half what he'd promised aloud. Nobody in Lowtide is ever going to nod at a slate again. That's all. That's the whole school."], "to": "" }
	n["u_tavi_done"] = { "who": "tavi", "t": "It's spoken. Whatever comes of it, twelve of us will be able to read about it afterwards.", "to": "" }
	n["eu_slate"] = { "who": "sys", "t": "The big slate. Today's lesson, in Tavi's hand: 'WATER. SALT. LAMP. SONG.' Underneath, smaller, in someone else's: 'which one is the hard word'.", "to": "" }
	n["eu_frontbench"] = { "who": "sys", "t": "One child-sized bench, right at the front, where the teacher can see it. Scratched into it: DAB WAS HERE. The spelling is perfect. Dab claims not to be able to read.", "to": "" }
	n["eu_benches"] = { "who": "sys", "t": "School benches, worn smooth already. Someone has scratched THE SEA IS BIG into the end of one, and someone else has corrected the spelling.", "to": "" }
	n["eu_books"] = { "who": "sys", "t": "Lowtide's entire library: nine books, all copied out by hand from one that a trader left behind. It was a lamp manual. They have made eight other things out of it since.", "to": "" }


	n["eu_mim"] = { "branch": [["oum", "u_mim_done"], ["u_mim", "u_mim_after"], ["u_met_mim", "u_mim_ask"], ["", "u_mim_1"]] }
	n["u_mim_1"] = { "who": "mim", "set": ["u_met_mim", "j:u_p_mim", "m:u_m_mim"], "t": [
		"Oh! You're... yes. Sorry. I'm Mim. Second bench. I'm not skipping class, it's between slates.",
		"I used to stand here every dusk when I was little. With Keeper Sennah. I knew the whole song before I knew my own name's letters.",
		"I wrote it down. The song. It's the first thing I ever wrote with nobody helping. I want to show her. I can't. She'll think I put it in a cage."], "to": "u_mim_ask" }
	n["u_mim_ask"] = { "who": "mim", "t": "Do you think she'd be angry?", "ch": [
		{ "t": "Take it to her yourself. It should come from you.", "set": ["u_mim=self", "u_tk+1", "u_tt+1", "md:u_m_mim"], "to": "u_mim_self" },
		{ "t": "Give me the slate. I'll show her for you.", "set": ["u_mim=carried", "u_tt+1", "md:u_m_mim"], "to": "u_mim_carry" },
		{ "t": "Maybe wait until things are calmer.", "set": ["u_mim=wait", "md:u_m_mim"], "to": "u_mim_wait" },
		{ "t": "I don't know yet.", "to": "" }] }
	n["u_mim_self"] = { "who": "sys", "t": [
		"Mim goes. You watch from the benches. At the stones, a small figure holds up a slate to a smaller, older one, who cannot read it.",
		"A long pause. Then Sennah's hand comes up and touches the marks, one line at a time, while Mim says them. They are both singing by the third line."], "to": "u_mim_self2" }
	n["u_mim_self2"] = { "who": "mim", "t": "She said: 'So that is what it looks like.' Then she said: 'Teach me the first mark.' Keeper Sennah. Asked ME. I have to sit down.", "to": "" }
	n["u_mim_carry"] = { "who": "sys", "t": "You carry the slate to the stones. Sennah looks at it for a long time, upside down, then the right way up.", "to": "u_mim_carry2" }
	n["u_mim_carry2"] = { "who": "sennah", "t": "I cannot read it. You know that. Whose hand is it? ...Mim. She stood at my pools for six years. Tell her the song is not a thing that fits in a cage. Tell her to bring it herself next time.", "to": "" }
	n["u_mim_wait"] = { "who": "mim", "t": "Calmer. Yes. You're right. It's been 'until things are calmer' since the lamps came. I'll keep it under the bench.", "to": "" }
	n["u_mim_after"] = { "branch": [["u_mim==self", "u_mim_a1"], ["u_mim==carried", "u_mim_a2"], ["", "u_mim_a3"]] }
	n["u_mim_a1"] = { "who": "mim", "t": "She learned three marks. She's terrible at it. She says I was terrible at the song for a whole year and she never once said so. She said so quite a lot, actually.", "to": "" }
	n["u_mim_a2"] = { "who": "mim", "t": "She said to bring it myself? ...She remembered it was six years. I'll go. Not today. Soon.", "to": "" }
	n["u_mim_a3"] = { "who": "mim", "t": "Still under the bench. It's a good song. It'll keep.", "to": "" }
	n["u_mim_done"] = { "who": "mim", "t": "Thank you for coming all that way. I looked up how far, in the lamp manual. It didn't say.", "to": "" }


	n["eu_ishe"] = { "branch": [["oum", "u_ishe_done"], ["!u_met_ishe", "u_ishe_1"], ["u_test & !u_told_ishe", "u_ishe_story"], ["!u_cloth", "u_ishe_hub"], ["", "u_ishe_wait"]] }
	n["u_ishe_1"] = { "who": "ishe", "set": ["u_met_ishe", "j:u_weave", "j:u_p_ishe"], "t": [
		"Mind the mats, sky person. That one's still drying.",
		"Shade-weave. Keeps the sun off the fish racks and the rain off my head. Light can't get through it, and air can. It took my grandmother a lifetime to get the knot right, and me another to get it fast."], "ch": [
		{ "t": "Could I borrow a small piece?", "to": "u_ishe_borrow" },
		{ "t": "It's beautiful work.", "to": "u_ishe_beautiful" }] }
	n["u_ishe_beautiful"] = { "who": "ishe", "t": "It's useful work. Beautiful is what people call a thing when they don't need it yet.", "to": "" }
	n["u_ishe_hub"] = { "who": "ishe", "t": "Back again. The mats haven't got any more interesting.", "ch": [
		{ "t": "Could I borrow a small piece of shade-weave?", "to": "u_ishe_borrow" },
		{ "t": "Why do you cover your pool at night?", "to": "u_ishe_cover" },
		{ "t": "Just passing.", "to": "" }] }
	n["u_ishe_cover"] = { "who": "ishe", "t": "Because that trader's lamp shines straight in my door and bounces off the water into my eyes. I roll a mat over the pool and I sleep. That's all. Why, is that interesting?", "to": "" }
	n["u_ishe_borrow"] = { "who": "ishe", "t": "Borrow. Hm. Bring it back with a story attached and we're even.", "to": "u_ishe_borrow2" }
	n["u_ishe_borrow2"] = { "who": "sys", "set": ["u_cloth", "m:u_m_test"], "t": "Ishe hands you a square of shade-weave. It weighs almost nothing.", "to": "" }
	n["u_ishe_wait"] = { "who": "ishe", "t": "Got my story yet? No? Then I've got fish to dry.", "to": "" }
	n["u_ishe_story"] = { "who": "ishe", "set": ["u_told_ishe"], "t": [
		"The moss wants shade. Ha!",
		"All this time I've been sitting on the answer and drying fish with it."], "to": "" }
	n["u_ishe_done"] = { "who": "ishe", "t": "Good story, in the end. I'll tell it better than it happened. That's the price of the cloth.", "to": "" }
	n["eu_loom"] = { "who": "sys", "t": "A loom with a half-finished mat on it. The pattern repeats every four rows: long, long, short, long. It has the beat of something sung to a child.", "to": "" }
	n["eu_mats"] = { "who": "sys", "t": "Rolled mats, ready for the fish racks. Hold one up to the lantern and nothing comes through. Breathe on it and you feel your breath on the other side.", "to": "" }
	n["eu_dye"] = { "who": "sys", "t": "Baskets of dyed fibre: purple from a snail, gold from a flower, rose from something Ishe will not name. 'Trade secret. Also it's disgusting.'", "to": "" }


	n["eu_kesh"] = { "branch": [["oum", "u_kesh_done"], ["!u_met_kesh & exchange_done", "u_kesh_1x"], ["!u_met_kesh", "u_kesh_1"], ["", "u_kesh_hub"]] }
	n["u_kesh_1x"] = { "who": "kesh", "set": ["u_met_kesh", "j:sp_varr"], "t": [
		"Ah. We have met, over a paddle. This is what I do when nobody needs me to raise one. Factor Kesh, of the Varr Meridian: lamps.",
		"Don't look at me like that, Ambassador. The lamps are good. Ask the teacher."], "to": "u_kesh_menu" }
	n["u_kesh_1"] = { "who": "kesh", "set": ["u_met_kesh", "j:sp_varr"], "t": [
		"Ah. The Coalition has sent its one person. I am Factor Kesh, of the Varr Meridian. We tend to send rather more than one.",
		"Don't look at me like that, Ambassador. I sell lamps. The lamps are good. Ask the teacher."], "to": "u_kesh_menu" }
	n["u_kesh_hub"] = { "who": "kesh", "t": "Still here, Ambassador. So am I. One of us will be here next season, too.", "to": "u_kesh_menu" }
	n["u_kesh_menu"] = { "who": "kesh", "t": "Was there something?", "ch": [
		{ "t": "Why lamps?", "if": "!u_kesh_why", "to": "u_kesh_why" },
		{ "t": "What else are you selling?", "if": "!u_p_kesh", "to": "u_kesh_filters" },
		{ "t": "Do the lamps ever switch off?", "if": "u_obs_lamps & !u_kesh_asked", "to": "u_kesh_switch" },
		{ "t": "I met a Factor Sael, on Sedge.", "if": "met_sael & !u_kesh_sael", "to": "u_kesh_sael" },
		{ "t": "Nothing.", "to": "" }] }
	n["u_kesh_why"] = { "who": "kesh", "set": ["u_kesh_why"], "t": [
		"Because they had none. That is the whole art of trade: find the dark, and sell the light.",
		"The first dozen were a gift. The Meridian is always generous at the beginning."], "to": "u_kesh_menu" }
	n["u_kesh_filters"] = { "who": "kesh", "set": ["j:u_p_kesh"], "t": [
		"Water filters, as it happens. A happy coincidence. The unit is free. The cores are replaced each season, at a fair price.",
		"Your Coalition will give them a machine and a speech, and then you will leave. When it breaks, a message takes nineteen days to reach your Earth. I am here in one.",
		"I don't say this to wound you. I say it because it is true, and I'm told you people like true things."], "to": "u_kesh_menu" }
	n["u_kesh_switch"] = { "who": "kesh", "set": ["u_kesh_asked"], "t": [
		"Why would anyone buy a light that goes out?",
		"...That is a strange question. I shall remember that you asked it."], "to": "u_kesh_menu" }
	n["u_kesh_sael"] = { "who": "kesh", "set": ["u_kesh_sael"], "t": "Sael! Rivers. Sael thinks in rivers. I am a small trader, Ambassador; I think in lamps. But we file our reports to the same desk, and yours is a name that desk now knows.", "to": "u_kesh_menu" }
	n["u_kesh_done"] = { "who": "kesh", "t": "Ambassador. No hard feelings, whichever of us they chose. I have a stall on a station two jumps from here. Do drop in. I shall give you the price I give friends, which is the same price.", "to": "" }
	n["eu_kfilter"] = { "branch": [["bg==eng", "u_kfilter_eng"], ["", "u_kfilter"]] }
	n["u_kfilter"] = { "who": "sys", "t": "A water filter on a stand, humming, a flask of perfectly clear water beneath it. A card: 'UNIT: A GIFT. Cores: enquire.'", "to": "" }
	n["u_kfilter_eng"] = { "who": "sys", "t": "A water filter on a stand. You know the type. The core is sealed with a Meridian key-thread: it cannot be cleaned, copied or refilled. It can only be bought again.", "to": "" }
	n["eu_kcrates"] = { "who": "sys", "t": "Crates of lamps, each nested in straw, each already lit. They are shipped lit. They are stored lit. Nobody at the factory, apparently, has ever wanted one to stop.", "to": "" }
	n["eu_kledger"] = { "who": "sys", "t": "A ledger, open. Lowtide's page: twelve lamps, GIFT. Twenty-six lamps, salt. One line in a different ink: 'Water filters: not yet. Soon.' It is dated forty-one nights ago.", "to": "" }
	n["eu_ktea"] = { "who": "sys", "t": "A low table set for tea, two cups. The second cup is always out. Kesh has not had a guest in Lowtide yet. He sets it anyway.", "to": "" }


	n["eu_orrel"] = { "branch": [["oum", "u_orrel_done"], ["u_met_orrel", "u_orrel_2"], ["", "u_orrel_1"]] }
	n["u_orrel_1"] = { "who": "orrel", "set": ["u_met_orrel", "j:u_p_orrel"], "t": [
		"You'll be here about the pans. Everyone is. Tavi says my pans poisoned the pool. Tavi's my teacher. Third bench. I can write my name and the word 'salt', and lately that's the two things I am.",
		"Look for yourself. Runoff channel's cut north, to the sea. I dug it. I know which way I dug it."], "to": "" }
	n["u_orrel_2"] = { "who": "orrel", "t": "My little one drinks from the red-cloth jars now. Everyone takes a turn. Somebody has to drink the bad water, and it's my pans getting blamed, so we take two turns.", "ch": [
		{ "t": "That isn't fair to you.", "to": "u_orrel_fair" },
		{ "t": "If it isn't the pans, what do you think it is?", "to": "u_orrel_think" }] }
	n["u_orrel_fair"] = { "who": "orrel", "t": "Fair's for people who aren't tired. I'd settle for someone looking at my channel before they open their mouth. You're the first.", "to": "" }
	n["u_orrel_think"] = { "who": "orrel", "t": "Me? I rake salt. But I'll tell you what I see walking home after class: that pool never gets a night. I get a night. I'd be in a state too.", "to": "" }
	n["u_orrel_done"] = { "who": "orrel", "t": "Nobody's said sorry about the pans. Somebody left a fish on my step, though. In Lowtide that's the same thing.", "to": "" }
	n["eu_salt"] = { "branch": [["!u_obs_salt", "u_salt_1"], ["", "u_salt_again"]] }
	n["u_salt_1"] = { "who": "sys", "t": "The runoff channel: a ditch of grey brine cut from the salt works north across the wet flats. It runs straight out into the open sea.", "to": "u_salt_2" }
	n["u_salt_2"] = { "who": "quill", "set": ["j:u_obs_salt"], "t": "And the tide carries it away from the pools, not toward them. I checked twice. The salt-worker dug his ditch the right way.", "to": "" }
	n["u_salt_again"] = { "who": "sys", "t": "Brine, running north, out to sea. Salt crystals tick as they dry.", "to": "" }
	n["eu_scale"] = { "who": "sys", "t": "The salt scale. One pan is worn bright and one is dull: salt goes on the bright one. The dull one is where the trader's weights go, and nobody in Lowtide ever touched it.", "to": "" }
	n["eu_tally"] = { "who": "sys", "t": "Tally marks chalked on the wall: sacks sold, season by season. This season's row is twice as long. Beside it, in a careful beginner's hand: SALT. And under that: ORREL.", "to": "" }
	n["eu_drain"] = { "who": "sys", "t": "A drain channel in the floor, running to a small door in the north wall. North. Toward the sea.", "to": "" }


	n["eu_parent"] = { "branch": [["u_parent", "u_parent_2"], ["", "u_parent_1"]] }
	n["u_parent_1"] = { "who": "dabp", "t": "Have you seen a child? Yellow. Loud. Wearing my good hat. I've stopped asking where. I only ask whether.", "ch": [
		{ "t": "By my ship, asking what everything is called.", "if": "u_met_dab", "set": ["u_parent"], "to": "u_parent_told" },
		{ "t": "I'm sworn to secrecy.", "if": "u_met_dab", "set": ["u_parent"], "to": "u_parent_secret" },
		{ "t": "Not yet.", "to": "" }] }
	n["u_parent_told"] = { "who": "dabp", "t": "Your SHIP. Of course. If that child is inside it when you leave, bring it back. I mean that warmly. But bring it back.", "to": "" }
	n["u_parent_secret"] = { "who": "dabp", "t": "Sworn. To a child. In my hat. ...Good. Somebody should take that one seriously. I can't afford to; I'd never stop.", "to": "" }
	n["u_parent_2"] = { "who": "dabp", "t": "Three beds. Five bowls. One child who is never in either. I'm told it's a phase. I'm told that by people whose children sit still.", "to": "" }
	n["eu_dbeds"] = { "who": "sys", "t": "Three small beds. Two are made. The third has a slate under the pillow, covered in letters, and a ration-bar wrapper that could only have come from one ship.", "to": "" }
	n["eu_dbowls"] = { "who": "sys", "t": "A table set with five bowls. One has a chip in it, mended with a line of gold-coloured resin. Somebody decided the mend should be the nicest part.", "to": "" }
	n["eu_dtoys"] = { "who": "sys", "t": "Toys: a shell on wheels, some blocks, and a careful model of the Wren made from a fish bone and a lamp crate. It is quite accurate. It has only been one day.", "to": "" }
	n["eu_dhearth"] = { "who": "sys", "t": "A cooking hearth. Something with seaweed in it is going very slowly. It smells better than it has any right to.", "to": "" }


	n["eu_oumi_1"] = { "who": "oumi", "t": "You're taller than the trader. He said nobody was taller than the trader. I'm going to enjoy telling him.", "to": "" }
	n["eu_oumi_2"] = { "who": "oumi2", "t": "I'm for the Keeper. My neighbour's for the teacher. We've shared a fish rack for twenty years and now we dry our fish at opposite ends of it. Silly. I miss the middle.", "to": "" }
	n["eu_oumi_3"] = { "who": "oumi", "t": "Fishing's the same as ever. Fish don't care about lamps. Well. They come to the lamps. That's cheating, and I do it every night.", "to": "" }
	n["eu_lamp"] = { "branch": [["!u_obs_lamps", "u_lamp_1"], ["", "u_lamp_again"]] }
	n["u_lamp_1"] = { "who": "sys", "t": "A lamp on a pole of grey alloy. This is not Oumi work.", "to": "u_lamp_2" }
	n["u_lamp_2"] = { "who": "quill", "set": ["j:u_obs_lamps"], "t": [
		"Varr Meridian manufacture. Sealed power cell, broad-spectrum output. There's no switch.",
		"According to the install mark, it has been shining without a break for forty-one nights."], "to": "u_lamp_bg" }
	n["u_lamp_bg"] = { "branch": [["bg==eng", "u_lamp_eng"], ["", ""]] }
	n["u_lamp_eng"] = { "who": "sys", "set": ["j:u_eng_hood"], "t": "You run a thumb around the housing. No switch, by design. But the head would take a hood or a filter easily enough.", "to": "" }
	n["u_lamp_again"] = { "who": "sys", "t": "The lamp shines on, steady and white. It has no opinion.", "to": "" }
	n["eu_shard"] = { "branch": [["u_shard", "u_shard_again"], ["", "u_shard_1"]] }
	n["u_shard_1"] = { "who": "sys", "t": [
		"Half-buried in the salt crust: a shard of tide-glass, old enough that its edges have gone soft.",
		"There is a carving on it. A pool, under a sky of stars. Each tuft of moss is drawn as a small closed eye."], "to": "u_shard_2" }
	n["u_shard_2"] = { "who": "quill", "set": ["j:u_shard"], "t": "From the weathering, it's centuries older than the village. Someone on this shore knew the moss a long time ago.", "to": "" }
	n["u_shard_again"] = { "who": "sys", "t": "The place where the shard was. The salt is already closing over it.", "to": "" }
	n["eu_tide"] = { "who": "sys", "t": "A tide marker hung with shells. The highest shell is a double-tide. Someone has tied a strip of red cloth just below it: the tide when the school pool began to fail. It is also, give or take a night, when the lamps went up.", "to": "" }
	n["eu_rackl"] = { "who": "sys", "t": "Fish drying under a strip of shade-weave. One rack, two families: the fish have been hung at opposite ends, with a careful gap in the middle.", "to": "" }
	n["eu_hut"] = { "who": "sys", "t": "A family dome. Through the round door: lantern light, an argument about lamps, and somebody saying 'not at the table'.", "to": "" }
	n["eu_hut2"] = { "who": "sys", "t": "A family dome with a slate propped by the door. On it, in three different hands, each better than the last: HOME.", "to": "" }
	n["eu_boat"] = { "who": "sys", "t": "A boat turned over and made into a shelter for mending nets. An Oumi boat is never thrown away. It becomes a roof, and then a bench, and then a story.", "to": "" }
	n["eu_stones"] = { "who": "sys", "t": "The council stones: twelve seats in a ring, worn into shallow bowls by generations of sitting. There is a gap at the south. It is for whoever arrives.", "to": "" }


	n["eu_poolA"] = { "branch": [["u_rested & u_placed & !u_test", "u_poolA_result"], ["!u_obsA", "u_poolA_scan"], ["u_cloth & !u_placed", "u_poolA_cloth"], ["u_placed & !u_test", "u_poolA_waiting"], ["", "u_poolA_again"]] }
	n["u_poolA_scan"] = { "who": "quill", "set": ["j:u_obsA"], "t": [
		"Scanning. Glow output is about a fifth of what healthy glowmoss should manage.",
		"The tissue is intact. No parasites, no rot. Salinity is normal for this coast. It isn't dying of anything. It's just... spent."], "to": "u_poolA_scan_bg" }
	n["u_poolA_scan_bg"] = { "branch": [["bg==xeno", "u_poolA_xeno"], ["u_cloth", "u_poolA_cloth"], ["", ""]] }
	n["u_poolA_xeno"] = { "who": "sys", "set": ["j:u_obsA_x"], "t": "Your training catches something Quill's summary skipped. The filter cells are all open. Every one. Healthy filter-feeders cycle: open, closed, open. These never close.", "to": "" }
	n["u_poolA_cloth"] = { "who": "sys", "t": "You could lay Ishe's shade-weave over one corner of the pool.", "ch": [
		{ "t": "Cover a patch of the moss.", "set": ["u_placed"], "to": "u_poolA_placed" },
		{ "t": "Not now.", "to": "" }] }
	n["u_poolA_placed"] = { "who": "quill", "t": "One patch covered, the rest left exactly as it is. A fair comparison. Now we wait. The ship has a bunk.", "to": "" }
	n["u_poolA_waiting"] = { "who": "sys", "t": "The shade-weave lies over its corner of the pool. Nothing to see yet.", "to": "" }
	n["u_poolA_result"] = { "who": "quill", "t": "Ambassador. Look under the cloth.", "to": "u_poolA_result2" }
	n["u_poolA_result2"] = { "who": "sys", "t": "The covered patch is glowing. Not strongly, but twice as bright as the moss a hand's width away.", "to": "u_poolA_result3" }
	n["u_poolA_result3"] = { "who": "quill", "set": ["j:u_obs_test", "u_test", "md:u_m_test", "m:u_m_council"], "t": "One night of dark, and it started filtering again. That is not a coincidence I can argue with.", "to": "" }
	n["u_poolA_again"] = { "who": "sys", "t": "The moss glimmers weakly. From the pavilion behind you comes the sound of students reading aloud.", "to": "" }
	n["eu_poolB"] = { "branch": [["!u_obsB", "u_poolB_scan"], ["", "u_poolB_again"]] }
	n["u_poolB_scan1"] = { "who": "quill", "set": ["j:u_obsB"], "t": [
		"This one is healthy. Bright, dense, filtering hard.",
		"Same water as the school pool. The salinity matches to the decimal. There's a rolled mat on the rim. I'd ask the weaver what it's for."], "to": "" }
	n["u_poolB_scan"] = { "branch": [["u_obsA", "u_poolB_scan1"], ["", "u_poolB_scan0"]] }
	n["u_poolB_scan0"] = { "who": "quill", "set": ["j:u_obsB"], "t": [
		"This one is healthy. Bright, dense, filtering hard.",
		"Salinity normal for this coast. There's a rolled mat on the rim. I'd ask the weaver what it's for."], "to": "" }
	n["u_poolB_again"] = { "who": "sys", "t": "The moss shines steadily beside Ishe's awning, a rolled mat waiting on the rim.", "to": "" }
	n["eu_poolC"] = { "branch": [["!u_obsC", "u_poolC_scan"], ["", "u_poolC_again"]] }
	n["u_poolC_scan3"] = { "who": "quill", "set": ["j:u_obsC"], "t": [
		"Healthy. Possibly the healthiest of the three. Same salinity again.",
		"Nobody tends this one. It's too far out. No path, no lamps, no one singing to it."], "to": "" }
	n["u_poolC_scan"] = { "branch": [["u_obsA & u_obsB", "u_poolC_scan3"], ["u_obsA | u_obsB", "u_poolC_scan2"], ["", "u_poolC_scan1"]] }
	n["u_poolC_scan2"] = { "who": "quill", "set": ["j:u_obsC"], "t": [
		"Healthy. Brighter than the other pool we scanned. Same salinity, too.",
		"Nobody tends this one. It's too far out. No path, no lamps, no one singing to it."], "to": "" }
	n["u_poolC_scan1"] = { "who": "quill", "set": ["j:u_obsC"], "t": [
		"Healthy. Very bright. Salinity normal for this coast.",
		"Nobody tends this one. It's too far out. No path, no lamps, no one singing to it."], "to": "" }
	n["u_poolC_again"] = { "who": "sys", "t": "The far pool glows like a second sky. There is no other light out here at all.", "to": "" }


	n["u_arch_wet"] = { "who": "sys", "bg": "old_shore", "t": "A ruin of dark glass and pale stone, half sunk in the shore. Under the arch a stair goes down, and the sea goes down it too. Not at this tide. It goes out a long way overnight, they say.", "to": "" }
	n["eu_arch"] = { "who": "sys", "bg": "old_shore", "t": "The arch is carved with a spiral that runs up one side, breaks where the glass has fallen, and comes down the other. Nothing in Lowtide is built like this. Nothing in Lowtide is this old.", "to": "" }
	n["eu_os_wall"] = { "branch": [["u_shore", "u_os_wall2"], ["", "u_os_1"]] }
	n["u_os_1"] = { "who": "sys", "set": ["u_shore", "j:u_manual", "md:u_m_shore"], "t": [
		"A round chamber of dark glass, ankle-deep in clear water. Pale spirals are inlaid in every wall. They are not decoration. They are a picture, and it goes all the way round.",
		"A pool, under stars. Moss in it, each tuft drawn as a closed eye. A loom, with cloth coming off it and going over the pool. Small round figures in hats, standing at the edge with their mouths open.",
		"And under the figures, four lines of marks: long, long, short, long. You don't need Quill to count the beats. They rock, the way you would rock somebody to sleep."], "to": "u_os_2" }
	n["u_os_2"] = { "who": "quill", "t": [
		"It's a manual. Plant this. Cover it at night. And, in case you forget why: a song, because a song will outlast a wall.",
		"Somebody gave the Oumi their water and then wrote the care instructions as a lullaby and a weaving pattern. Those are the two things no people ever loses. Whoever it was understood that."], "to": "u_os_3" }
	n["u_os_3"] = { "branch": [["src_open", "u_os_sedge"], ["", ""]] }
	n["u_os_sedge"] = { "who": "quill", "t": "Same hand as the Source on Sedge. There they left a machine that needed nobody. Here they left a plant that needs a village. I should like to know which they thought was the better gift.", "to": "" }
	n["u_os_wall2"] = { "who": "sys", "t": "Moss asleep under stars. A loom. Small figures singing. Long, long, short, long.", "to": "" }
	n["eu_os_dais"] = { "branch": [["frag_oum | u_frag_left", "u_dais_after"], ["", "u_dais_1"]] }
	n["u_dais_1"] = { "who": "sys", "t": [
		"A low dais, carved with a pool and stars. In the middle, water, glowing faintly. And resting in a hollow among the carved stars: a thumb-sized piece of dark spiral glass.",
		"It is the same glass as the fragment the Service gave you. The same size. A different piece of the same curve."], "to": "u_dais_2" }
	n["u_dais_2"] = { "branch": [["frag_gone", "u_dais_2b"], ["", "u_dais_2a"]] }
	n["u_dais_2a"] = { "who": "quill", "t": "Yours is warm again. They know each other. I have no better way to put it, and I've tried four.", "to": "u_dais_ch" }
	n["u_dais_2b"] = { "who": "quill", "t": "The same glass as the one we left under the snow on Sedge. So there are more of them. Of course there are more of them.", "to": "u_dais_ch" }
	n["u_dais_ch"] = { "who": "sys", "t": "It would lift out. Nobody would know. Possibly nobody alive knows it's here.", "ch": [
		{ "t": "Take it. This is what the Service has been looking for.", "set": ["frag_oum", "u_frag_took", "j:u_frag"], "to": "u_dais_tq" },
		{ "t": "Leave it. It was left with Lowtide, not with me.", "set": ["u_frag_left"], "to": "u_dais_left" }] }
	n["u_dais_tq"] = { "branch": [["frag_quiet | frag_lot", "u_dais_took3"], ["frag_gone", "u_dais_took1"], ["", "u_dais_took"]] }
	n["u_dais_took3"] = { "who": "quill", "t": "Another. The Service had one kind for two hundred years and never found a second, and I'm running out of socks to keep them in. Noor asked for something old. I'll note for the record that we didn't ask anyone here.", "to": "" }
	n["u_dais_took1"] = { "who": "quill", "t": "The Service had one kind for two hundred years and never found a second. You gave the first one back, and here's the second. Noor asked for something old. I'll note for the record that we didn't ask anyone here.", "to": "" }
	n["u_dais_took"] = { "who": "quill", "t": "Two fragments. The Service has had one kind for two hundred years and never found a second. Noor asked for something old. I'll note for the record that we didn't ask anyone here.", "to": "" }
	n["u_dais_left"] = { "who": "quill", "t": "Noted. The Service would have liked that very much. I'll log its position, and that the fifth ambassador thought it had an owner.", "to": "" }
	n["u_dais_after"] = { "branch": [["frag_oum", "u_dais_a1"], ["", "u_dais_a2"]] }
	n["u_dais_a1"] = { "who": "sys", "t": "The hollow among the carved stars is empty. The water still glows.", "to": "" }
	n["u_dais_a2"] = { "who": "sys", "t": "The fragment rests among the carved stars, where it has rested since before Lowtide had a name.", "to": "" }
	n["eu_os_table"] = { "who": "sys", "t": "A stone table with vessels of tide-glass, crusted with salt. A Keeper's test kit, generations old: someone once came down here to measure the pools properly. The knowledge went. The song stayed.", "to": "" }
	n["eu_os_loom"] = { "who": "sys", "t": "A loom of glass and stone, far too old to work. The pattern cut into its frame repeats every four rows. Ishe's grandmother did not invent the knot. She remembered it.", "to": "" }


	n["u_council_0"] = { "who": "sys", "bg": "oum_council", "set": ["u_in_council"], "t": "The council stones fill. Sennah on one side with the Keepers, Tavi on the other with the students, and everyone else in between, which in Lowtide is most people.", "to": "u_council_1" }
	n["u_council_1"] = { "who": "sennah", "bg": "oum_council", "t": [
		"The sky person has walked our shore and wishes to speak. We will hear it.",
		"Ambassador. We have all heard our own voices. Now we would hear yours."], "to": "u_council_q" }
	n["u_council_q"] = { "who": "sennah", "bg": "oum_council", "t": "What is making our water forget itself?", "ch": [
		{ "t": "The lamps. The moss can't rest in constant light.", "if": "u_obs_lamps", "to": "u_c_lamps" },
		{ "t": "Runoff from the salt works.", "if": "u_heard_theory | u_obs_salt", "last": "!u_test & !u_obs_lamps & !u_obs_salt", "to": "u_c_salt" },
		{ "t": "The dusk song has been neglected.", "last": "!u_test & !u_obs_lamps & !u_obsC", "to": "u_c_song" },
		{ "t": "A sickness in the moss itself.", "if": "u_obsA", "to": "u_c_sick" },
		{ "t": "I don't know yet. I need more time.", "to": "u_c_leave" }] }
	n["u_c_leave"] = { "who": "sennah", "t": "Then we wait. That is an honest answer, and I have heard few of those lately.", "to": "" }
	n["u_c_retract"] = { "who": "sennah", "bg": "oum_council", "t": "Then speak again.", "to": "u_council_q" }
	n["u_c_salt"] = { "branch": [["u_obs_salt", "u_c_salt_q"], ["u_test", "u_c_salt_t"], ["u_obs_lamps", "u_c_salt_l"], ["", "u_c_salt_wrong"]] }
	for w in ["salt", "song"]:
		var stand := [
			{ "t": "You're right. I withdraw that.", "to": "u_c_retract" },
			{ "t": "I stand by it.", "last": true, "to": "u_c_%s_wrong" % w }]
		n["u_c_%s_t" % w] = { "who": "quill", "bg": "oum_council", "t": "Ambassador. We hung a cloth over one of those lamps for a night, and in the morning the moss underneath was shining. I'd thought that was going to be the answer. I'd rather it were said now than on the way home.", "ch": stand }
		n["u_c_%s_l" % w] = { "who": "quill", "bg": "oum_council", "t": "Ambassador, before that's written down. You stood under those lamps, and counted how long they've been lit. We haven't told anybody here about it. I think that they'd want to know.", "ch": stand }
	n["u_c_salt_q"] = { "who": "quill", "bg": "oum_council", "t": "Ambassador, a correction before this goes further. Our own readings show the runoff flows seaward. The data doesn't support that.", "ch": [
		{ "t": "You're right. I withdraw that.", "to": "u_c_retract" },
		{ "t": "I stand by it.", "last": true, "to": "u_c_salt_wrong" }] }
	n["u_c_salt_wrong"] = { "who": "tavi", "bg": "oum_council", "set": ["u_wrong=salt"], "t": "I knew it.", "to": "u_c_salt_wrong2" }
	n["u_c_salt_wrong2"] = { "who": "sennah", "bg": "oum_council", "set": ["oum=wrong"], "t": "Then the new pans are closed. Tonight.", "to": "u_end" }
	n["u_c_song"] = { "branch": [["u_obsC", "u_c_song_q"], ["u_test", "u_c_song_t"], ["u_obs_lamps", "u_c_song_l"], ["", "u_c_song_wrong"]] }
	n["u_c_song_q"] = { "who": "quill", "bg": "oum_council", "t": "Ambassador. The far pool is the brightest in Lowtide, and no one sings to it at all.", "ch": [
		{ "t": "You're right. I withdraw that.", "to": "u_c_retract" },
		{ "t": "I stand by it.", "last": true, "to": "u_c_song_wrong" }] }
	n["u_c_song_wrong"] = { "who": "sennah", "bg": "oum_council", "set": ["u_wrong=song", "oum=wrong"], "t": "Then every child of Lowtide will stand at the pools at dusk. The school can wait.", "to": "u_end" }
	n["u_c_sick"] = { "who": "quill", "bg": "oum_council", "t": "Our scan found no pathogen, no parasite, and no rot. I'd be misreporting if I let that stand.", "ch": [
		{ "t": "You're right. I withdraw that.", "to": "u_c_retract" },
		{ "t": "I stand by it.", "last": true, "to": "u_c_sick_wrong" }] }
	n["u_c_sick_wrong"] = { "who": "sennah", "bg": "oum_council", "set": ["u_wrong=sick", "oum=wrong"], "t": "Then we will cut the sickness out, and plant the pool again from the far shore.", "to": "u_end" }
	n["u_c_lamps"] = { "who": "tavi", "bg": "oum_council", "t": "The lamps? Of course you'd say the lamps. That's Keeper talk in a Coalition coat.", "to": "u_c_lamps2" }
	n["u_c_lamps2"] = { "who": "sennah", "bg": "oum_council", "t": "Hm. I blamed the children, not their lights. Show us why.", "ch": [
		{ "t": "Lay out everything you've found.", "to": "u_c_ev" },
		{ "t": "I can't prove it. I'm asking you to trust me.", "set": ["u_ev=0"], "to": "u_c_ev0" }] }
	n["u_c_ev"] = { "branch": [["u_test", "u_c_ev2"], ["u_obsB & u_obsC", "u_c_ev1"], ["", "u_c_ev0b"]] }
	n["u_c_ev2"] = { "who": "sys", "bg": "oum_council", "set": ["u_ev=2"], "t": "The whole council walks to the school pool. Ishe lifts the cloth herself. The moss beneath it shines.", "to": "u_c_ev2b" }
	n["u_c_ev2b"] = { "who": "tavi", "t": "...One night. That's all it took.", "to": "u_c_ev2c" }
	n["u_c_ev2c"] = { "branch": [["u_told_shore", "u_c_ev2_shore"], ["u_song", "u_c_ev2_song"], ["", "u_c_what"]] }
	n["u_c_ev2_song"] = { "who": "sennah", "t": "'The dark is your cup.' We have been singing the answer at it all my life, and all my mother's.", "to": "u_c_what" }
	n["u_c_ev2_shore"] = { "who": "sennah", "t": "'The dark is your cup.' It is on the wall of the Old Shore, with a loom beside it. We were told. We were told before we were Lowtide. Tavi, your students can read. Go down and read it.", "to": "u_c_what" }
	n["u_c_ev1"] = { "who": "sys", "bg": "oum_council", "set": ["u_ev=1"], "t": "You lay it out. The far pool, bright and unlit. Ishe's pool, bright under its mat, with a lamp ten paces away.", "to": "u_c_ev1b" }
	n["u_c_ev1b"] = { "who": "tavi", "bg": "oum_council", "t": "That's a pattern. It isn't proof.", "to": "u_c_ev1c" }
	n["u_c_ev1c"] = { "who": "sennah", "bg": "oum_council", "t": "It is more than either of us had.", "to": "u_c_what" }
	n["u_c_ev0b"] = { "who": "sys", "bg": "oum_council", "set": ["u_ev=0"], "t": "You lay out what you have. It is not much: a lamp with no switch, and a feeling.", "to": "u_c_ev0" }
	n["u_c_ev0"] = { "who": "tavi", "bg": "oum_council", "t": "So it's your word.", "to": "u_c_ev0c" }
	n["u_c_ev0c"] = { "who": "sennah", "bg": "oum_council", "t": "A stranger's word, however kindly meant.", "to": "u_c_what" }
	n["u_c_what"] = { "who": "sennah", "bg": "oum_council", "t": "Then say what you would have Lowtide do.", "ch": [
		{ "t": "Take the lamps down.", "last": true, "to": "u_o_dark" },
		{ "t": "Keep the lamps. The Coalition will give you a purifier.", "last": "!bg==eng", "to": "u_o_gift" },
		{ "t": "Hood the lamps with shade-weave. Light for class, dark for the pools.", "if": "u_weave", "last": true, "to": "u_o_hood" },
		{ "t": "I've told you what I found. It's your village. You decide.", "last": true, "to": "u_o_own" }] }
	n["u_o_dark"] = { "branch": [["u_ev>=1 & u_promised", "u_o_dark_p"], ["u_ev>=1", "u_o_dark_go"], ["", "u_o_split"]] }
	n["u_o_dark_p"] = { "who": "tavi", "bg": "oum_council", "t": "You said you would hear us first.", "to": "u_o_dark_go" }
	n["u_o_dark_go"] = { "who": "sennah", "bg": "oum_council", "set": ["oum=dark"], "t": "Then they come down tonight.", "to": "u_end" }
	n["u_o_gift"] = { "branch": [["bg==eng", "u_o_gift_eng"], ["", "u_o_gift_go"]] }
	n["u_o_gift_eng"] = { "who": "sys", "bg": "oum_council", "t": "You know this model of purifier. Its cores wear out within a year, and only Earth makes them.", "ch": [
		{ "t": "Tell the council about the cores.", "set": ["u_told_cores"], "to": "u_o_gift_told" },
		{ "t": "Say nothing. They need water now.", "last": true, "to": "u_o_gift_go" }] }
	n["u_o_gift_told"] = { "who": "sennah", "bg": "oum_council", "t": "So we would drink at Earth's pleasure.", "to": "u_o_gift_told2" }
	n["u_o_gift_told2"] = { "who": "tavi", "bg": "oum_council", "t": "Earth's or the Meridian's. At least Earth isn't selling.", "to": "u_o_gift_go" }
	n["u_o_gift_go"] = { "who": "tavi", "bg": "oum_council", "set": ["oum=gift"], "t": "Then we take it. Sennah, we take it. No one in Lowtide goes thirsty to make a point.", "to": "u_end" }
	n["u_o_hood"] = { "branch": [["u_ev>=1 & u_tk>=1 & u_tt>=1", "u_o_hood_yes"], ["u_ev>=1", "u_o_hood_half"], ["", "u_o_split"]] }
	n["u_o_hood_yes"] = { "who": "tavi", "bg": "oum_council", "t": "...Keeper weave. On our lamps.", "to": "u_o_hood_yes2" }
	n["u_o_hood_yes2"] = { "who": "sennah", "bg": "oum_council", "set": ["oum=hood"], "t": "Our lamps, now, it seems. Ishe. How many knots in a hood?", "to": "u_end" }
	n["u_o_hood_half"] = { "who": "sennah", "bg": "oum_council", "set": ["oum=hood_half"], "t": "The council will order it done. Whether hands will do it gladly is another matter.", "to": "u_end" }
	n["u_o_own"] = { "branch": [["u_ev>=2 & u_tk>=1 & u_tt>=1", "u_o_own_yes"], ["", "u_o_split"]] }
	n["u_o_own_yes"] = { "who": "sennah", "bg": "oum_council", "set": ["oum=own"], "t": "You came all this way to tell us that the choice is ours. Hm. Sit, then. This may take a while.", "to": "u_end" }
	n["u_o_split"] = { "who": "sys", "bg": "oum_council", "set": ["oum=kesh"], "t": "Voices rise on both sides of the stones. No one is listening to anyone, and the council breaks before it decides.", "to": "u_o_why" }
	n["u_o_why"] = { "branch": [["u_ev>=2 & u_tk>=1", "u_o_why_t"], ["u_ev>=2 & u_tt>=1", "u_o_why_k"], ["u_ev>=2", "u_o_why_n"], ["u_ev>=1", "u_o_why_e1"], ["", "u_o_why_e0"]] }
	n["u_o_why_e0"] = { "who": "quill", "bg": "oum_council", "t": "They had only our word for it. A village can't act together on a stranger's word, so each half heard the half it already believed.", "to": "u_end" }
	n["u_o_why_e1"] = { "who": "quill", "bg": "oum_council", "t": "We showed them a pattern, not proof. Enough to argue over. Not enough to agree on, and we asked them to agree.", "to": "u_end" }
	n["u_o_why_k"] = { "who": "quill", "bg": "oum_council", "t": "The proof was good. But the Keepers didn't trust us yet. To them it sounded like the Coalition siding with the school, so they stopped listening, and the school stopped waiting for them.", "to": "u_end" }
	n["u_o_why_t"] = { "who": "quill", "bg": "oum_council", "t": "The proof was good. But Tavi's side didn't trust us yet. To them it sounded like the Coalition siding with the Keepers, and nobody wanted to be the half that gave way.", "to": "u_end" }
	n["u_o_why_n"] = { "who": "quill", "bg": "oum_council", "t": "The proof was good. Neither side knew us well enough to take it from us, and each heard us take the other's part.", "to": "u_end" }

	n["u_end"] = { "branch": [["u_frag_left & oum==hood", "u_end_frag"], ["u_frag_left & oum==own", "u_end_frag"], ["", "u_end2"]] }
	n["u_end_frag"] = { "who": "sennah", "bg": "woven_light", "set": ["frag_oum", "u_frag_given", "j:u_frag"], "t": [
		"Sky person. Dab went under the Old Shore this morning. Do not look surprised; nobody is. Dab says there is a piece of the glass that you looked at and did not take.",
		"It was left with us, and we did not know we had it. I think it was left for whoever came and asked properly. Carry it to where it belongs. If you find out where that is, send word. We can read it now."], "to": "u_end2" }
	n["u_end2"] = { "who": "sys", "t": "The stones empty. The tide is coming in.", "to": "!end:oum" }
	return n



static func ending(s: Dictionary) -> Dictionary:
	var e := str(s.get("oum", "kesh"))
	var title := ""
	var scene := "lowtide_night"
	var c: Array = []
	match e:
		"hood":
			title = "Woven Light"
			scene = "woven_light"
			c = [
				["sys", "By the next dusk, Ishe has every weaver in Lowtide knotting hoods. Tavi's students hang them: badly at first, and then well.", scene],
				["sys", "Under the hoods the lamps throw their light down onto the slates and nowhere else. Past the last row of benches, the pool goes properly dark for the first time in forty-one nights.", scene],
				["sys", "Sennah sings the dusk song. This time a few students slip out between lessons to stand at the water. They have read the words now. It turns out that changes how you sing them.", scene],
				["quill", "A purifier would have fixed the water in an afternoon. This took a village three days and an argument.", scene],
				["quill", "...The water is fixed. So, I think, is something I don't have a sensor for. I am updating some priors.", scene],
			]
		"own":
			title = "Their Own Hands"
			scene = "woven_light"
			c = [
				["sys", "The council argues until the lamps are the only light left, which someone eventually points out is the problem.", "oum_council"],
				["sys", "It is Tavi who says 'shade-weave' first, and Ishe who says 'obviously', and Sennah who says the Keepers will do the knotting if the students do the climbing.", "oum_council"],
				["sys", "Nobody thanks you for the idea, because it wasn't yours. You stand at the back and watch a village solve its own problem with what it already owned.", scene],
				["sennah", "You could have told us what to do. I think you knew. That you did not: that is what I will tell the other shores about your Coalition.", scene],
				["quill", "You had the answer and you withheld it. I logged that as an error. I have since moved it to a different column.", scene],
			]
		"dark":
			title = "Dark Again"
			scene = "far_pool"
			c = [
				["sys", "The lamps are lit once more, so that people can see to take them down. Factor Kesh watches the first of the poles go with the calm of a man who has already been paid.", "lowtide_night"],
				["sys", "The pool recovers within the week. The water tastes of nothing again, which is how water should taste.", scene],
				["sys", "The night school meets at dusk now, for as long as the light lasts: a quarter of an hour, at midsummer. Tavi still teaches. There are still eleven readers. There will be eleven for some time.", scene],
			]
			if s.get("u_promised", false):
				c.append(["tavi", "You said you would hear us first. I'm not angry. I only want to be sure you carry it.", scene])
			c.append(["quill", "Root cause removed. Efficient. I note that the root cause was also a school.", scene])
		"gift":
			title = "The Gift"
			c = [
				["sys", "The purifier comes down from the Wren's hold in a single crate. By morning Lowtide has more clean water than it has ever had, and the lamps burn on.", scene],
				["sys", "The school pool goes dark for good within the month. The other two will follow, as the village grows toward them. Nobody decides this. It simply stops mattering.", scene],
				["sys", "Sennah still sings at dusk. People come, the way people come to anything old and kind. She keeps a pool the way one keeps a garden.", scene],
				["quill", "Potable water in six hours. This is what we are for.", scene],
			]
			if s.get("u_told_cores", false):
				c.append(["quill", "Replacement cores ship from Earth each year. They know that, because you told them. They chose it with their eyes open. All three.", scene])
			else:
				c.append(["quill", "Replacement cores ship from Earth each year. I have added Lowtide to the manifest. There is no end date on the form.", scene])
		"hood_half":
			title = "Loose Knots"
			c = [
				["sys", "The hoods get made, because the council said so. They do not get made well, because half the people making them think the other half caused the trouble.", scene],
				["sys", "Some slip. Some are 'forgotten'. The pool comes back to about half its glow and stays there, like an argument nobody is willing to finish.", scene],
				["sys", "The water is drinkable. It is not peace. You gave Lowtide the right answer before it had a reason to trust the hands it would take.", scene],
				["quill", "Technically a success. I find I want to file it under a different heading, and I don't have one.", scene],
			]
		"wrong":
			title = "The Wrong Answer"
			var w := str(s.get("u_wrong", "salt"))
			if w == "salt":
				c.append(["sys", "Lowtide closes its new salt pans that night: a third of everything it has to trade. Orrel rakes the last of them out himself, and does not come to class.", scene])
			elif w == "song":
				c.append(["sys", "Every child in Lowtide stands at the pools at dusk. The night school's benches sit empty under their lamps.", scene])
			else:
				c.append(["sys", "The Keepers dredge the 'sick' moss and replant from the far pool, basket by careful basket.", scene])
			c.append_array([
				["sys", "The pool keeps dimming. Within a month it is as spent as it ever was.", scene],
				["sys", "They did exactly what you said. They did it because the Coalition said it. When the Meridian's filters arrive, no one argues.", scene],
				["kesh", "No hard feelings, Ambassador. You brought them an answer. It simply wasn't the right one. Mine at least comes with a warranty.", scene],
				["quill", "We guessed. They trusted the guess because of whose it was. I will remember the weight of that, and I suggest you do too.", scene],
			])
		_:
			title = "The Meridian's Season"
			c = [
				["sys", "The council breaks up without deciding. That is a decision too, and Factor Kesh is the first to understand it.", scene],
				["sys", "Within a season, Tavi's half of the village drinks from Meridian filters. The lamps stay. The cores arrive on schedule, each a little dearer than the last.", scene],
				["sys", "Sennah keeps the far pool, alone. Lowtide had to choose, and you had not given it enough to choose well.", "far_pool"],
				["kesh", "No hard feelings, Ambassador. You brought them a question. I brought them an answer. People do so prefer answers.", scene],
				["quill", "We were not wrong. We were not enough. I am not certain which is worse.", scene],
			]
	var good: bool = e == "hood" or e == "own"
	if str(s.get("u_mim", "")) == "self" and good:
		c.append(["sys", "On the big slate in the school, in two hands, one sure and one very shaky: REST, SMALL LIGHTS. The shaky hand is seventy years old and has been writing for four days.", "woven_light"])
	if s.get("u_met_dab", false):
		c.append(["sys", "Pre-flight check finds an anomaly in cargo locker three. The anomaly has three eyes, a hat that isn't its own, and has eaten most of a ration bar.", "quill_alcove"])
		c.append(["dab", "I wanted to see where the two-eyes come from.", "quill_alcove"])
		c.append(["sys", "You walk Dab home. It takes some time, because Dab would like to know what every single part of the ship is called." + (" Dab's parent is waiting at the door, and says only: 'Warmly. I did say warmly.'" if s.get("u_parent", false) else ""), "far_pool"])
	c.append(["quill", "Report filed. Transit time to Earth: nineteen days. By the time anyone reads it, we will be somewhere else." + (" I have listed the fragment from Lowtide under 'cargo', and under 'questions'." if s.get("frag_oum", false) else ""), "space_transit"])
	var lines := []
	lines.append("Lowtide: " + title)
	lines.append("Evidence shown: " + ["your word", "a pattern", "proof, under the cloth"][clampi(int(s.get("u_ev", 0)), 0, 2)])
	lines.append("The Old Shore: " + ("read, and told to its Keeper" if s.get("u_told_shore", false) else ("read" if s.get("u_shore", false) else "not visited")))
	lines.append("Second fragment: " + ("given to you" if s.get("u_frag_given", false) else ("taken" if s.get("u_frag_took", false) else ("left where it lay" if s.get("u_frag_left", false) else "not found"))))
	lines.append("Mim's slate: " + { "self": "she showed it herself", "carried": "you carried it", "wait": "still under the bench" }.get(str(s.get("u_mim", "")), "never heard about it"))
	return { "cards": c, "lines": lines, "head": "OUM", "title": title, "scene": scene }
