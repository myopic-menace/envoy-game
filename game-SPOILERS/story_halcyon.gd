extends RefCounted






static func missions() -> Dictionary:
	return {
		"h_m_council": { "title": "The raft council", "text": "'Something below us is singing. Our children have started singing back.' Matron Ovessa sits in the pearl dome at the centre of Halcyon, north across the bridges from the landing raft." },
		"h_m_listen": { "title": "Who hears it", "text": "Talk to the people this is happening to. A father in the sail loft, south of the dome. The harbourmaster on the west raft. An old scholar of the wind-harps, by the dome. And the children, who are at the Singing Dock on the east side, where they are not supposed to be." },
		"h_m_song": { "title": "What it says", "text": "Noor is at the Singing Dock with her recorders. The song rises at dusk. Somebody should find out what it says before anybody decides what to do about it." },
		"h_m_matron": { "done": "h_bell_ok", "title": "What the Matron should hear", "text": "Noor has the first phrase, and it is a greeting. Matron Ovessa should hear that before anyone decides anything: the pearl dome, at the centre of Halcyon." },
		"h_m_dive": { "steps": ["h_bell_key"], "title": "Below", "text": "The diving bell hangs at the east end of the Singing Dock. Harbourmaster Tuck has the key and Matron Ovessa has the say." },
		"h_m_decide": { "done": "halcyon", "title": "Speak to the council", "text": "You know what the song says and who is singing it. Matron Ovessa will call the council when you ask." },
		"h_m_stone": { "opt": true, "done": "h_qu_stone", "title": "The tied stone", "text": "On the sea floor west of the bell line there is a carved stone with rope on it. The knots are a sailmaker's." },
	}

static func journal() -> Dictionary:
	return {
		"h_w_halcyon": { "cat": "Worlds", "world": "Halcyon Deep", "title": "Halcyon Deep", "text": "An ocean with no land. One city, Halcyon: a few hundred linked rafts of sailcloth, pearl-shell and driftwood that drift with the currents. Beneath it, a forest of giant kelp, and beneath that, deep water full of light." },
		"h_sp_auren": { "cat": "Species", "world": "Halcyon Deep", "title": "The Auren", "text": "Bird-people who cannot fly and cannot swim. Brisk, proud, loving, anxious, hung with small brass bells so a parent can always hear where a child is. They live on the sea and are afraid of it. Their oldest story is called the Fall." },
		"h_sp_choir": { "cat": "Species", "world": "Halcyon Deep", "title": "The Choir", "text": "Not one creature: a slow drifting community of vast translucent beings, part whale, part reef, threaded with light. It thinks in song, over hours. It is far older than Halcyon. It is not hostile. It has been saying the same thing every dusk for a season." },
		"h_r_fall": { "cat": "Records", "world": "Halcyon Deep", "title": "The Fall", "text": "The Auren say they flew once, and fell, and the sea took half of them. Scholar Quillon thinks it was a storm, eleven generations ago, that took the diving families. After it, the city stopped going into the water, and then forgot it ever had." },
		"h_r_song1": { "cat": "Records", "world": "Halcyon Deep", "title": "The dusk song, translated", "text": "'We hear the small ones above. We hear the small ones sing. Are the small ones above afraid?' Repeated, with variations, every dusk. It is a greeting, and a question, and nobody had answered it." },
		"h_r_song2": { "cat": "Records", "world": "Halcyon Deep", "title": "What the Choir said", "text": "'The gardeners taught us to sing. The gardeners are quiet. The gardeners do not come.' And then, to you: 'The large ones above are afraid. We do not want fear. Shall we be quiet?'" },
		"h_r_gardeners": { "cat": "Records", "world": "Halcyon Deep", "title": "The gardeners who stopped", "text": "The Choir remembers the builders of the spiral glass. They sang with it and taught it the first song. Then they said: 'We have helped too much. We will listen now.' They took the bright piece from the tied stone, and went quiet, and have been quiet ever since. The Choir does not know why. It kept the place." },
		"h_a_stone": { "cat": "Artifacts", "world": "Halcyon Deep", "title": "The old anchor stone", "text": "Dark glass and pale rock on the sea floor under Halcyon, spiral-carved, with a thumb-sized hollow at its centre. Kelp rope is tied to it in storm-hitches, the sailmakers' knot, rotted and retied over many generations. The Auren used to come down here." },
		"h_p_ovessa": { "cat": "People", "world": "Halcyon Deep", "title": "Matron Ovessa", "text": "Head of the raft council, a grandmother, hung with more bells than anyone in the city. Formidable and frightened, and honest about both." },
		"h_p_corrin": { "cat": "People", "world": "Halcyon Deep", "title": "Corrin", "text": "A sailmaker. Pipit's father. Has not slept properly in a season. On his table, half made: a child's harness with a safety line." },
		"h_p_pipit": { "cat": "People", "world": "Halcyon Deep", "title": "Pipit", "text": "Seven, fluffy, humming. Completely unafraid. 'They say hello. Over and over. Nobody says it back properly.'" },
		"h_p_sorrel": { "cat": "People", "world": "Halcyon Deep", "title": "Sorrel", "text": "Fourteen. Went down the ladder and stayed below a whole night. Came back calm, wearing a strand of glowing kelp, and no longer afraid of the water. That is the part the city cannot forgive." },
		"h_p_tuck": { "cat": "People", "world": "Halcyon Deep", "title": "Harbourmaster Tuck", "text": "Stout, practical, weather-beaten. Keeps a rack of confiscated children's dive masks and the only key to the diving bell. 'Children don't drown of songs. They drown of ladders.'" },
		"h_p_quillon": { "cat": "People", "world": "Halcyon Deep", "title": "Scholar Quillon", "text": "Keeper of the wind-harps, spectacled, ink-stained, delighted by everything. Has noticed that the oldest harps in the city are tuned to intervals no Auren song uses." },
		"h_p_orlo": { "cat": "People", "world": "Varr Meridian", "title": "Factor Orlo", "text": "A young Meridian trader, eager, talkative, new to the route. Sells sound-baffles: a ring of them on buoys and no song reaches the city again. He would honestly rather sell something nicer." },
	}

static func hint(s: Dictionary) -> String:
	if not s.get("h_met_ovessa", false) and not s.get("h_noor", false) and not s.has("halcyon"):
		return "The council sits in the pearl dome at the middle of the city: north from the landing raft, over two bridges."
	if not s.get("h_noor", false):
		return "I'd like someone here who can hear structure in a song. The old scholar by the wind-harps, on the council raft, has been listening to this one for years. Start with him."
	if not s.get("h_tr1", false):
		return "Noor is at the Singing Dock, on the east raft. The song comes at dusk. She has the recorders and no patience."
	if not s.get("h_bell_key", false):
		return "The bell is locked. Matron Ovessa, in the pearl dome at the middle of the city, decides who goes below, and Harbourmaster Tuck, on the west raft, holds the key. I'd ask her first and him second."
	if not s.get("h_tr2", false):
		if str(s.get("h_where", "")) == "deep":
			return "North, through the gap in the kelp, there's a clearing. Beyond it the water opens out. Whatever is singing is that way. I am not frightened. I mention it because it's unusual."
		return "The diving bell is at the east end of the Singing Dock. The hatch in its floor is the way down."
	if not s.get("halcyon", ""):
		return "We know what it says and what it's offering. Ovessa can call the council. The father, the harbourmaster and the children each have a stake in what you tell it."
	return "It's spoken. The ship is waiting."

static func nodes() -> Dictionary:
	var n := { }

	n["h_go"] = { "who": "quill", "t": "Halcyon Deep. Six days. 'Something below us is singing. Our children have started singing back.' I have sensors for most things, Ambassador. I'm told what I have for music is 'an opinion'.", "ch": [
		{ "t": "Set the course.", "to": "h_go2" },
		{ "t": "Let me think.", "to": "" }] }
	n["h_go2"] = { "who": "sys", "bg": "space_transit", "set": ["loc=halcyon", "j:h_w_halcyon", "m:h_m_council"], "t": "Six days. The Service file is thin: an ocean world, one drifting city, a careful and courteous people. Under 'hazards' someone has written, and then crossed out, and then written again: 'None known.'", "to": "h_go3" }
	n["h_go3"] = { "who": "sys", "bg": "halcyon_arrival", "t": [
		"Halcyon Deep. Blue to every horizon. Then, like a handful of white petals on the water: sails, flags, pearl domes, a whole city riding the swell.",
		"You set the Wren down on a landing raft that dips, steadies, and is at once surrounded by small feathered people ringing with bells, all trying to look as if they had not run."], "to": "h_go4" }
	n["h_go4"] = { "who": "quill", "t": [
		"The Auren. They can't fly and they can't swim, and they have built their whole civilisation on top of the one thing they're afraid of. I find that either very foolish or very brave.",
		"The council is in the big dome, north over the bridges. And Ambassador: listen. Under the bells. There's a hum in the deck. It's coming up through my casing."], "to": "" }
	n["h_hatch"] = { "who": "sys", "t": "The boarding hatch. Salt wind, bells, wire-song from the harps, and the slow lift and fall of a city that is never quite still.", "ch": [
		{ "t": "Step outside.", "to": "!warp:halcyon,32,49.3,u" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["h_helm"] = { "who": "quill", "t": "We don't leave while the request stands, Ambassador. Besides, I'm recording. I've never had a planet hum at me before.", "to": "" }
	n["h_starmap"] = { "who": "sys", "t": "Halcyon Deep fills the map: all one colour. Somewhere on it, too small to draw, a city is drifting.", "to": "" }
	n["h_comms"] = { "branch": [["h_noor", "h_comms2"], ["", "h_comms1"]] }
	n["h_comms1"] = { "who": "sys", "t": "The long-range set. A note from Noor, four days old: '{name}. Survey has me two systems from Halcyon doing tide tables. TIDE TABLES. If anything there so much as squeaks, call me.'", "to": "" }
	n["h_comms2"] = { "who": "sys", "t": "The long-range set. Noor's skiff is moored off the Singing Dock; its beacon reads: 'SURVEY VESSEL TERN. DO NOT TOUCH THE RECORDERS. THIS MEANS YOU, QUILL.'", "to": "" }
	n["h_qs"] = { "branch": [["", "eh_quill"]] }
	n["eh_quill"] = { "who": "quill", "t": "Yes, Ambassador? I was counting beats. I can stop. I'd rather not.", "ch": [
		{ "t": "Where should I look next?", "to": "_hint" },
		{ "t": "What do you make of it?", "to": "h_q_think" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["h_q_think"] = { "branch": [["halcyon", "h_q_t5"], ["h_tr2", "h_q_t4"], ["h_tr1", "h_q_t3"], ["h_met_ovessa", "h_q_t2"], ["", "h_q_t1"]] }
	n["h_q_t1"] = { "who": "quill", "t": "I make a hum at forty hertz with structure in it. That's all I'll say until someone better at this than me has listened.", "to": "" }
	n["h_q_t2"] = { "who": "quill", "t": "The adults hear a threat. The children hear a voice. They are standing on the same deck listening to the same sound. I've stopped thinking the sound is the interesting part.", "to": "" }
	n["h_q_t3"] = { "who": "quill", "t": "'Are the small ones afraid?' It has been asking that for a season. Politely. Every evening. And the only people who answered were seven years old. I find I'd like to meet it.", "to": "" }
	n["h_q_t4"] = { "who": "quill", "t": [
		"It offered to stop. Something that old, that large, offered to go silent for ever rather than frighten a city of people who have never spoken to it.",
		"And it knew the gardeners. They stopped too. 'We have helped too much.' Ambassador, that is very nearly the sealed line. Somebody else got there first."], "to": "" }
	n["h_q_t5"] = { "who": "quill", "t": "It's spoken. I've kept the recordings. I play them in the alcove when you're asleep. I'm told that's sentimental. I've decided to allow it.", "to": "" }


	n["eh_ovessa"] = { "branch": [["halcyon", "h_ov_done"], ["h_tr2 & h_met_ovessa", "h_ov_ready"], ["h_tr1 & !h_bell_ok & h_met_ovessa", "h_ov_bell"], ["h_met_ovessa", "h_ov_hub"], ["h_tr1", "h_ov_late"], ["", "h_ov_1"]] }
	n["h_ov_1"] = { "who": "ovessa", "set": ["h_met_ovessa", "j:h_p_ovessa", "j:h_sp_auren", "md:h_m_council", "m:h_m_listen"], "t": [
		"Ambassador. I am Ovessa, Matron of the rafts. Forgive the bells; I have eleven grandchildren and I like to know where each of them is.",
		"Since the kelp turned, something sings under us at dusk. We feel it in the decks. The children hear words in it. They gather at the old dock and they sing back. Three have gone down the ladder.",
		"One was below a whole night. She came back unharmed, and unafraid, and I do not know which frightens me more. We asked you here to tell us what it is, and to help us make it stop."], "to": "h_ov_hub" }
	# Somebody who has heard the song before they've come to see her.
	n["h_ov_late"] = { "who": "ovessa", "set": ["h_met_ovessa", "j:h_p_ovessa", "j:h_sp_auren", "md:h_m_council"], "t": [
		"Ambassador. I am Ovessa, Matron of the rafts. Forgive the bells; I have eleven grandchildren and I like to know where each of them is.",
		"You have been to the old dock already. Good. Then I need not tell you that something sings under us, or that the children sing back. Three have gone down the ladder. One was below a whole night, and she came back unharmed, and unafraid.",
		"I do not know which frightens me more. We asked you here to tell us what it is, and to help us make it stop."], "to": "h_ov_late2" }
	n["h_ov_late2"] = { "branch": [["h_tr2", "h_ov_ready"], ["!h_bell_ok", "h_ov_bell"], ["", "h_ov_hub"]] }
	n["h_ov_hub"] = { "who": "ovessa", "t": "Ask.", "ch": [
		{ "t": "Why are the Auren so afraid of the water?", "if": "!h_ov_fall", "to": "h_ov_fall" },
		{ "t": "What does the council intend to do?", "if": "!h_ov_plan", "to": "h_ov_plan" },
		{ "t": "Call the council. I'm ready to speak.", "if": "h_tr1", "to": "h_council_gate" },
		{ "t": "I'll go and listen for myself.", "to": "" }] }
	n["h_ov_fall"] = { "who": "ovessa", "set": ["h_ov_fall", "h_ta+1", "j:h_r_fall"], "t": [
		"Because we fell. That is our first story. We flew, once, and we fell into the sea, and it took half of us. Every child is told it before they can stand.",
		"I do not know if it is true. I know that I have buried two of my own who went over a rail in weather. I know what the water is. Do not tell me it sings."], "to": "h_ov_hub" }
	n["h_ov_plan"] = { "who": "ovessa", "set": ["h_ov_plan"], "t": "A Varr trader is moored off the east raft. He sells a thing: buoys, in a ring, that eat sound. He says the song would never reach us again. Half my council wants them tonight. I told them: when the ambassador has spoken. So speak soon.", "to": "h_ov_hub" }
	n["h_ov_bell"] = { "who": "ovessa", "t": "You know what it says. I can see it on you. Well?", "ch": [
		{ "t": "It's a greeting. It's asking if the children are afraid.", "set": ["h_ta+1"], "to": "h_ov_bell2" },
		{ "t": "I need to go down and meet whatever is singing.", "to": "h_ov_bell2" }] }
	n["h_ov_bell2"] = { "who": "ovessa", "set": ["h_bell_ok", "m:h_m_dive"], "t": [
		"...A greeting. From down there. To my grandchildren.",
		"You may take the bell. YOU. Not a child, not one feather of one. Tell Tuck I said so; he will want to hear it from someone who is not me, so that he can blame them. And Ambassador. Come back up. I am too old to learn a new thing to be afraid of."], "to": "" }
	n["h_ov_ready"] = { "who": "ovessa", "t": "You have been below. You are dripping on my floor and you are smiling, and I do not like either. Am I to call the council?", "ch": [
		{ "t": "Call them. I'm ready to speak.", "to": "h_council_gate" },
		{ "t": "Not yet.", "to": "" }] }
	n["h_ov_done"] = { "who": "ovessa", "t": "It is spoken. I have eleven grandchildren and I know where each of them is. For the first time, that includes the direction 'down'.", "to": "" }
	n["eh_bowl"] = { "who": "sys", "t": "A brass bowl of seawater at the centre of the council ring. Its surface is shivering in neat rings, though nobody has touched it. The council has stopped looking at it during meetings.", "to": "" }
	n["eh_perch"] = { "who": "sys", "t": "Council perches, not chairs: an Auren who sits down has stopped paying attention. Each has a brass bell-hook. Eleven hooks hold bells. The twelfth is bare.", "to": "" }
	n["eh_dharps"] = { "who": "sys", "t": "Wind-harps along the back wall, very old, strung with wire gone green. They are humming. There is no wind in here.", "to": "" }


	n["eh_quillon"] = { "branch": [["halcyon", "h_qu_done"], ["h_stone & !h_qu_stone", "h_qu_stone"], ["h_noor", "h_qu_after"], ["h_met_quillon", "h_qu_2"], ["", "h_qu_1"]] }
	n["h_qu_1"] = { "who": "quillon", "set": ["h_met_quillon", "j:h_p_quillon"], "t": [
		"Oh! A human! With TEETH. Marvellous. Quillon, keeper of the harps. Do stand still, I'd like to draw your ears later.",
		"You've come about the song. Good. Nobody will discuss it with me. Listen to this harp. It is three hundred years old. Hear that interval? No Auren song uses it. None. I checked all of them. Twice. For fun."], "to": "h_qu_2" }
	n["h_qu_2"] = { "who": "quillon", "t": "Every old harp on Halcyon is tuned to answer something. I've said so for twenty years and been told I am an elderly bird with wire in his head. And now the something is singing! I'm insufferable about it.", "ch": [
		{ "t": "Can you tell what it's saying?", "to": "h_qu_ask" },
		{ "t": "Who built the Singing Dock?", "to": "h_qu_dock" }] }
	n["h_qu_dock"] = { "who": "quillon", "t": "Nobody knows! It's the oldest deck in the city. A hole in the middle and a ladder going down, on a raft full of people who can't swim. And it's CALLED the Singing Dock. I asked my grandmother why. She said 'it just is'. That's not an answer, that's a lid.", "to": "h_qu_2" }
	n["h_qu_ask"] = { "who": "quillon", "set": ["h_noor", "md:h_m_listen", "m:h_m_song"], "t": [
		"Say? I can tell you its intervals, its periods, that it repeats with small changes like a child practising. I can't tell you what it MEANS. I'd need someone who does languages nobody has.",
		"...There's a Survey skiff been hailing the harbour since noon, as it happens. A Halabi. Says to tell 'the tall one in the sash' that they owe her something old. Tuck's letting her moor at the dock. Is she the sort who does languages nobody has?"], "to": "" }
	n["h_qu_after"] = { "who": "quillon", "t": "Your friend took one look at my harp tables and said a word I didn't know and then hugged me. I think we're colleagues. She's at the dock with her machines.", "to": "" }
	n["h_qu_stone"] = { "who": "quillon", "set": ["h_qu_stone", "h_ta+1", "j:h_r_fall"], "t": [
		"Storm-hitches. On a stone. On the sea FLOOR. Generations of them, retied. Then we went down. We went down all the time. We tied our city to a singing rock and kept the knots fresh!",
		"The Fall isn't about flying. It's a storm. Eleven generations back the rolls lose forty families in one season, all from the east rafts. The diving families.",
		"After that nobody goes below, and in three generations nobody remembers we did. Oh, I am going to be UNBEARABLE at council."], "to": "" }
	n["h_qu_done"] = { "who": "quillon", "t": "I've retuned the big harp to answer properly. First time in eleven generations. It's flat. I don't care. I wept on it.", "to": "" }
	n["eh_harp"] = { "who": "sys", "t": "A wind-harp, taller than you, strung with wire. In the breeze it sings the way all of Halcyon sings: a bright, busy shimmer. Underneath that, with your hand on the frame, a slow note that is not the wind's.", "to": "" }


	n["eh_pipit"] = { "branch": [["halcyon", "h_pi_done"], ["h_met_pipit & h_tr2 & !h_pipit_asked", "h_pi_ask"], ["h_met_pipit", "h_pi_2"], ["", "h_pi_1"]] }
	n["h_pi_1"] = { "who": "pipit", "set": ["h_met_pipit", "j:h_p_pipit"], "t": [
		"Mmm-mm-MMM-mm. Oh! You're the sky one. You're very big. Are you allowed here? I'm not allowed here.",
		"I'm listening. It's not time yet, but you can hear it getting ready. It says hello. Over and over. And then a thing that goes up at the end, like when Da says 'Pipit?' from the other raft."], "to": "h_pi_2" }
	n["h_pi_2"] = { "who": "pipit", "t": "Nobody says it back properly. The big ones don't say anything. We say it back but we do it wrong, I think. It keeps asking.", "ch": [
		{ "t": "Teach me how it goes.", "if": "!h_pi_hum", "set": ["h_pi_hum", "h_tk+1"], "to": "h_pi_hum" },
		{ "t": "Aren't you afraid of the water?", "to": "h_pi_afraid" },
		{ "t": "I'll let you listen.", "to": "" }] }
	n["h_pi_hum"] = { "who": "sys", "t": "Pipit hums it for you: four notes, a gap, two more that rise. You hum it back. You get it wrong. Pipit corrects you with enormous patience, three times, and then pronounces you 'nearly'.", "to": "" }
	n["h_pi_afraid"] = { "who": "pipit", "t": "Of the WATER? No. Of falling in the water when nobody's there. That's different. Da doesn't know it's different. Down the ladder there's always somebody there. It's just a big somebody.", "to": "" }
	n["h_pi_ask"] = { "who": "pipit", "set": ["h_pipit_asked"], "t": "You went DOWN. In the bell. Did you see? Is it big? Is it as big as the dome? Did you say hello back properly?", "ch": [
		{ "t": "It's bigger than the dome. Will you tell the council what you hear?", "set": ["h_pipit_speaks", "h_tk+1"], "to": "h_pi_yes" },
		{ "t": "It's bigger than the dome. And it's kind.", "to": "h_pi_kind" }] }
	n["h_pi_yes"] = { "who": "pipit", "t": "Me? In the DOME? With the bells and Gran Ovessa? ...Can I hum it? I can't say it. I can only hum it. All right. I'll hum it at them. They can't send a hum to bed.", "to": "" }
	n["h_pi_kind"] = { "who": "pipit", "t": "I KNOW it's kind. I told everyone. Nobody asks me things. You asked me a thing before. That was good.", "to": "" }
	n["h_pi_done"] = { "who": "pipit", "t": "Mmm-mm-MMM-mm. That's 'hello'. You can have that one. It's the easy one.", "to": "" }
	n["eh_sorrel"] = { "branch": [["halcyon", "h_so_done"], ["h_met_sorrel", "h_so_2"], ["", "h_so_1"]] }
	n["h_so_1"] = { "who": "sorrel", "set": ["h_met_sorrel", "j:h_p_sorrel"], "t": "You're going to ask what happened to me. Everyone asks what happened to me. Like I came back with something missing.", "ch": [
		{ "t": "What did it ask you?", "set": ["h_tk+1", "h_so_asked"], "to": "h_so_asked" },
		{ "t": "What happened to you down there?", "to": "h_so_what" }] }
	n["h_so_asked"] = { "who": "sorrel", "t": [
		"...Nobody's said it that way round. Yes. It asked. I couldn't answer; I don't have the words, I only have the feeling of the words.",
		"I went down the ladder because I was angry. I stayed because it showed me how big the sea is. All of it. And I was in it, and I was all right. I'm not afraid of the water any more. They think it took something from me. It only took that."], "to": "h_so_2" }
	n["h_so_what"] = { "who": "sorrel", "t": "Nothing happened TO me. I went. I listened. I came back. The council has asked me that six times and written 'calm' in the roll each time, as if it were a symptom.", "to": "h_so_2" }
	n["h_so_2"] = { "who": "sorrel", "t": "The little ones will keep going down whatever the council says. You know that. I'd rather someone went with them who knows the ladder. I know the ladder. Nobody's asked me that either.", "ch": [
		{ "t": "Would you take them, if it were allowed?", "set": ["h_sorrel_guide"], "to": "h_so_guide" },
		{ "t": "I'll remember that.", "to": "" }] }
	n["h_so_guide"] = { "who": "sorrel", "t": "With a line on each of them and a bell at the top? Yes. I'd count them down and I'd count them up. I'm fourteen. On the rafts that's old enough to mend sail in a storm. It's old enough for this.", "to": "" }
	n["h_so_done"] = { "who": "sorrel", "t": "I'm still calm. They've stopped writing it down.", "to": "" }
	n["eh_ladder"] = { "who": "sys", "t": "A round opening in the middle of the oldest deck in the city, and a ladder going down into bright water. The rungs are worn hollow. Small feet wore the top ones recently. Something wore the lower ones long ago.", "to": "" }


	n["eh_corrin"] = { "branch": [["halcyon", "h_co_done"], ["h_met_corrin & h_tr2 & !h_co_asked", "h_co_ask"], ["h_met_corrin", "h_co_2"], ["", "h_co_1"]] }
	n["h_co_1"] = { "who": "corrin", "set": ["h_met_corrin", "j:h_p_corrin"], "t": [
		"Mind the canvas. Sorry. Corrin. Sailmaker. I'm Pipit's. You'll have met her; everyone's met her; she's at that dock when she should be asleep and she's asleep when she should be at lessons.",
		"She hums it in her sleep. I sit up and listen to my daughter answering something under the house. I've not slept through since the kelp turned."], "to": "h_co_2" }
	n["h_co_2"] = { "who": "corrin", "t": "Her mother went over a rail in the autumn gales, four years gone. Pipit was three. I can't lose the other one to the same water. I can't.", "ch": [
		{ "t": "What's the harness on your table?", "if": "!h_co_harness_seen", "set": ["h_co_harness_seen", "h_ta+1"], "to": "h_co_harness" },
		{ "t": "I'm sorry, Corrin.", "to": "" }] }
	n["h_co_harness"] = { "who": "corrin", "t": "That. I started it the night she first went to the dock. Child's size. Safety line, quick-release, a bell on the shoulder. I tell myself it's to tie her to the bed. It isn't made like a thing to tie someone to a bed. I don't know what I'm making. I keep making it.", "to": "" }
	n["h_co_ask"] = { "who": "corrin", "set": ["h_co_asked"], "t": "They say you went down in the bell. And came up. Tell me what's under my house, Ambassador. Plainly. I'm a sailmaker.", "ch": [
		{ "t": "It asked if the children are afraid. It offered to go silent if you want.", "set": ["h_ta+1"], "to": "h_co_told" },
		{ "t": "Something kind. Finish the harness, Corrin.", "set": ["h_harness", "h_ta+1"], "to": "h_co_finish" }] }
	n["h_co_told"] = { "who": "corrin", "t": "It offered. To stop. For us. ...A thing that would stop if you asked isn't the thing I've been lying awake over. I don't know what to do with that. I'd got used to the other.", "ch": [
		{ "t": "Finish the harness. For if the council says yes.", "set": ["h_harness"], "to": "h_co_finish" },
		{ "t": "Think about it.", "to": "" }] }
	n["h_co_finish"] = { "who": "corrin", "t": "...I know what I've been making. I've known for a month. If she's going down a ladder, she's going down it in something her father sewed, on a line her father's holding. I can make twenty by the new moon. Don't tell the Matron I said that until I've said it to her.", "to": "" }
	n["h_co_done"] = { "who": "corrin", "t": "I slept. All night. First time since the kelp turned. I'd forgotten what the ceiling looks like in the morning.", "to": "" }
	n["eh_harness"] = { "who": "sys", "t": "On the cutting table: a child's harness in sailcloth, with a safety line, a quick-release, and one small brass bell on the shoulder. It is the most careful sewing in the room.", "to": "" }
	n["eh_bells"] = { "who": "sys", "t": "A rack of bells, each a different note. Auren parents tune a bell to each child. The top row is Corrin's own. The third of them has a ribbon tied round the clapper, so that it can't ring.", "to": "" }
	n["eh_tuck"] = { "branch": [["halcyon", "h_tu_done"], ["h_met_tuck & h_bell_ok & !h_bell_key", "h_tu_key"], ["h_met_tuck", "h_tu_2"], ["", "h_tu_1"]] }
	n["h_tu_1"] = { "who": "tuck", "set": ["h_met_tuck", "j:h_p_tuck"], "t": [
		"Harbourmaster Tuck. If it floats, moors, drifts or sinks, it's mine. You're the one who parked a sky-boat on my landing raft. It's fine. It's listing my raft two degrees. It's fine.",
		"You'll want my view. Children don't drown of songs. They drown of ladders. I've taken fourteen masks off them this season and I've nailed that hatch twice. They un-nail it. Little beaks are good at nails."], "to": "h_tu_2" }
	n["h_tu_2"] = { "who": "tuck", "t": "The bell's locked and it stays locked. I don't care what's down there. I care what's up here, and whether it's all still up here at roll-call.", "ch": [
		{ "t": "That's the right thing to care about.", "set": ["h_ta+1", "h_tu_ok"], "if": "!h_tu_ok", "to": "h_tu_right" },
		{ "t": "I may need that key.", "if": "!h_bell_key", "to": "h_tu_need" },
		{ "t": "Carry on, Harbourmaster.", "to": "" }] }
	n["h_tu_right"] = { "who": "tuck", "t": "Hm. First visitor who hasn't told me it's 'more complicated than that'. It is more complicated than that. But roll-call isn't.", "to": "" }
	n["h_tu_need"] = { "branch": [["h_bell_ok", "h_tu_key"], ["", "h_tu_need1"]] }
	n["h_tu_need1"] = { "who": "tuck", "t": "Then you'll need the Matron's word first. I don't hand a hole in the sea to anyone on their own say-so. Not even tall ones.", "to": "" }
	n["h_tu_key"] = { "who": "tuck", "set": ["h_bell_key"], "t": [
		"The Matron said. Of course she did; so now when you don't come up it's my bell and her idea. Here. Key. The bell's at the east end of the Singing Dock.",
		"Rules. You go down on the line and you come up on the line. You take no child. If you see a mask down there with a blue strap, that's the fifteenth, and I'd like it back."], "to": "" }
	n["h_tu_done"] = { "who": "tuck", "t": "Roll-call's the same length as ever. That's all I ask of a season.", "to": "" }
	n["eh_masks"] = { "who": "sys", "t": "A rack of confiscated children's dive masks. Fourteen. Each is labelled in Tuck's square hand with a name and a date. Each has been cleaned, and the straps mended, before being hung up where its owner can't reach it.", "to": "" }
	n["eh_charts"] = { "who": "sys", "t": "Charts of the currents. Halcyon's drift is drawn as a long slow loop, the same loop every year. Someone long ago drew a second, fainter loop underneath it in different ink, exactly in step, and did not label it.", "to": "" }
	n["eh_log"] = { "who": "sys", "t": "The harbour log. Tonight's entry is already ruled: 'Dusk. Song. Duration ___. Children at dock: ___.' He has been filling in both numbers every night for a season. The second number has never been zero.", "to": "" }
	n["eh_orlo"] = { "branch": [["halcyon", "h_or_done"], ["h_met_orlo", "h_or_2"], ["", "h_or_1"]] }
	n["h_or_1"] = { "who": "orlo", "set": ["h_met_orlo", "j:h_p_orlo", "j:sp_varr"], "t": [
		"Ambassador! Orlo, Meridian Factorage, junior grade, first route. I've read about you. Well. About your sort. Factor Sael says I talk too much and should stand like this. I can't keep it up.",
		"I sell sound-baffles. Ring of twelve on buoys, tuned to the low registers. Nothing from below reaches the decks again. The council asked for quiet. I sell quiet. It's honest work."], "to": "h_or_2" }
	n["h_or_2"] = { "who": "orlo", "t": "Between us? I'd rather sell them something nicer. But it's what they asked for.", "ch": [
		{ "t": "What happens to whatever's singing?", "to": "h_or_what" },
		{ "t": "Would the Meridian trade with it instead?", "to": "h_or_trade" },
		{ "t": "Good day, Factor.", "to": "" }] }
	n["h_or_what"] = { "who": "orlo", "t": "Nothing! It's not a weapon. It just... wouldn't be heard. Up here. Ever. ...When I say it out loud it sounds worse than it does on the order form.", "to": "" }
	n["h_or_trade"] = { "who": "orlo", "t": "With a SONG? What would it want? What would it PAY in? ...I don't know. I'd like to find out. That's not in my brief. Nothing interesting is in my brief. Don't tell Factor Sael I said that.", "to": "" }
	n["h_or_done"] = { "who": "orlo", "t": "Ambassador. Whichever way it went, I learned more on this mooring than in two years of forms. I'm putting that in my report. I'll probably be told to take it out.", "to": "" }
	n["eh_baffles"] = { "who": "sys", "t": "Crates on the Varr cutter's deck, stencilled in four scripts: ACOUSTIC BAFFLE, MARINE, x12. And smaller: 'Effective radius: total.'", "to": "" }
	n["eh_auren_1"] = { "who": "auren", "t": "My two were at that dock again last night. I rang their bells till my wing ached. They came back humming and asked why I was crying. I said I wasn't. I'm a terrible liar; none of us can do it; it's the crest.", "to": "" }
	n["eh_auren_2"] = { "who": "auren2", "t": "My grandmother used to say the old dock was for 'paying respects'. To what, I asked. She said 'don't be cheeky'. I think she didn't know either. I think nobody's known for a long time.", "to": "" }
	n["eh_auren_3"] = { "who": "auren", "t": "You want to know the truth? It's a lovely sound. I stand at my rail at dusk and it's the loveliest thing I've ever heard and I'm frightened out of my feathers. Both. At once. Every night.", "to": "" }
	n["eh_planter"] = { "who": "sys", "t": "An old boat, filled with soil, planted with flowers. There is no land on this world. Every handful of that soil was traded for, or made, over generations. The Auren grow flowers in it rather than food, on purpose.", "to": "" }
	n["eh_mast"] = { "who": "sys", "t": "A signal mast. Today's flags, by Quill's reading: 'ALL WELL. VISITOR ABOARD. CHILDREN, COME IN BY DUSK.' The last flag is faded. It has been flying a long time.", "to": "" }
	n["eh_ahome"] = { "who": "sys", "t": "A nest-bed, with a toy boat in it. Through the open window: the sea, and the corner of the Singing Dock. The bed has been turned so that it faces away from the window. It has been turned back.", "to": "" }
	n["eh_asail"] = { "who": "sys", "t": "A sail across the table, half mended, the needle left in it mid-stitch. He got up in a hurry. He gets up in a hurry most nights.", "to": "" }
	n["eh_paint"] = { "who": "sys", "t": "A wall of children's paintings. Every one is the same subject, in thirty different hands: big soft shapes of light, under water, looking up. In several, small figures with crests are standing on the big shapes. Everybody in the paintings is smiling. Including the shapes.", "to": "" }
	n["eh_slate"] = { "who": "sys", "t": "The teacher's slate. Under the day's sums, in chalk, someone small has drawn four dashes, a gap, and two more dashes rising. The teacher has not rubbed it out. The teacher has written beneath it: 'again?'", "to": "" }


	n["eh_noor"] = { "branch": [["halcyon", "h_no_done"], ["h_tr2 & tessera_done", "h_no_after2t"], ["h_tr2", "h_no_after2"], ["h_tr1", "h_no_after1"], ["h_met_noor", "h_no_ready"], ["", "h_no_1"]] }
	n["h_no_1"] = { "who": "noor", "set": ["h_met_noor"], "t": [
		"{name}! There you are. Two systems of tide tables and then your robot pings me a forty-hertz hum with GRAMMAR in it. I broke three speed regulations. I've filed for all three. It was worth it.",
		"The old harp-keeper's tables are extraordinary. He's been transcribing half a conversation for twenty years. I've got hydrophones down the ladder hole. It sings at dusk. Sit with me and we'll take it apart."], "to": "h_no_frag" }
	n["h_no_frag"] = { "branch": [["frag_oum", "h_no_frag2"], ["quiet_done", "h_no_moon"], ["", "h_no_ready"]] }
	n["h_no_frag2"] = { "who": "noor", "t": "And QUILL tells me you found a SECOND fragment, on Oum, and it's in a LOCKER. I asked you for something old. I didn't think you'd take it personally. We are talking about that later. At length.", "to": "h_no_frag3" }
	n["h_no_frag3"] = { "branch": [["quiet_done", "h_no_moon"], ["", "h_no_ready"]] }
	n["h_no_moon"] = { "who": "noor", "t": "And I'm still not speaking to you about that moon. I've written my questions down instead. There are sixty-one. You can answer them on paper, on the way home, and I shall read it with my back turned.", "to": "h_no_ready" }
	n["h_no_ready"] = { "who": "noor", "t": "Dusk in a few minutes. Ready to listen?", "ch": [
		{ "t": "Let's take it apart.", "to": "h_song_1" },
		{ "t": "You do it. Tell me what you find.", "to": "h_song_skip" },
		{ "t": "Not yet.", "to": "" }] }
	n["h_song_1"] = { "who": "sys", "bg": "singing_dock", "t": "Dusk. The children are there before you, of course, in a ring around the opening, heads tilted. Light comes up out of the water first. Then the sound: not loud, but in everything, the deck, your ribs, the bells. Noor's pen is already moving.", "to": "!mini:song1>h_song_after" }
	n["h_song_skip"] = { "who": "sys", "bg": "singing_dock", "t": "Dusk. Light comes up out of the water, then the sound. Noor works for two hours without looking up, muttering, crossing out. The children hum along. One of them corrects her, and is right.", "to": "h_song_done" }
	n["h_song_after"] = { "branch": [["mg_song1>=1", "h_song_good"], ["", "h_song_done"]] }
	n["h_song_good"] = { "who": "noor", "t": "You've got an ear. You always did; you hid it behind the ethics marks. That's the grammar. Now the whole phrase.", "to": "h_song_done" }
	n["h_song_done"] = { "who": "noor", "bg": "singing_dock", "set": ["h_tr1", "j:h_r_song1", "md:h_m_song", "m:h_m_matron"], "t": [
		"There. 'We hear the small ones above. We hear the small ones sing. Are the small ones above afraid?' And again. And again. Every night for a season.",
		"It's not a lure, {name}. It's 'hello, are you all right?' And the only ones who've answered are seven. Somebody enormous has been knocking very politely on the bottom of this city, and the grown-ups have been hiding behind the furniture."], "to": "h_song_done2" }
	n["h_song_done2"] = { "who": "quill", "t": "I'd like it noted that I identified structure first. I'd also like it noted that I couldn't have done the rest. The Matron should hear this. And then, I think, we should go and say hello properly.", "to": "" }
	n["h_no_after1"] = { "who": "noor", "t": "I'm coming down in the bell with you. Don't argue. I've packed. If something down there has a second sentence, I want to be there when it uses it.", "to": "" }
	n["h_no_after2t"] = { "who": "noor", "t": "'We have helped too much. We will listen now.' You've met them. That's what I can't get over. One of them, anyway, with a table laid. I'd wondered what it would sound like if they'd ever learned to stop. {name}, I think it sounds like this. I'm not going to sleep for a week.", "to": "" }
	n["h_no_after2"] = { "who": "noor", "t": "'We have helped too much. We will listen now.' I keep writing it down as if it'll change. {name}, that's somebody's sealed line. Somebody who got there before us and made the other choice. I'm not going to sleep for a week.", "to": "" }
	n["h_no_done"] = { "who": "noor", "t": "I'm staying a month. Survey can have its tide tables when I've finished learning to say 'thank you' in whale. Go on. I'll write. Nineteen days. You'll be sick of me.", "to": "" }


	n["h_bell_locked"] = { "branch": [["h_bell_ok", "h_bell_lk2"], ["", "h_bell_lk1"]] }
	n["h_bell_lk1"] = { "who": "sys", "t": "A brass diving bell on a crane, door shut, a harbourmaster's padlock on the hasp. The padlock is new. The scratches round the hasp are newer. Nobody goes down without the Matron's say, and the harbourmaster's key.", "to": "" }
	n["h_bell_lk2"] = { "who": "sys", "t": "A brass diving bell on a crane, door shut, a harbourmaster's padlock on the hasp. The padlock is new. The scratches round the hasp are newer. The Matron has said yes. The key is still on Harbourmaster Tuck's belt.", "to": "" }
	n["eh_hatch"] = { "who": "sys", "t": "The hatch in the floor of the bell. Beyond the porthole: deep blue, and far below, lights that are not lanterns.", "ch": [
		{ "t": "Go down. I'll steer the suit myself.", "to": "h_dive_mini" },
		{ "t": "Go down on the bell's line.", "to": "h_dive_line" },
		{ "t": "Not yet.", "to": "" }] }
	n["h_dive_mini"] = { "who": "noor", "t": "Suit jets, short puffs. I've dropped three of Quillon's recorders on lines on the way down; grab their readings as you pass. And {name}: don't hurry. It doesn't.", "to": "!mini:dive>h_dive_down" }
	n["h_dive_line"] = { "who": "sys", "t": "The hatch opens on water that does not come in. You clip to the line and go down hand over hand, Quill a small lamp beside you, Noor's breathing loud in your ear.", "to": "h_dive_down" }
	n["h_dive_down"] = { "who": "sys", "bg": "first_descent", "set": ["h_where=deep"], "t": [
		"Kelp. A forest of it, taller than the dome, lit from inside like stained glass. You sink through it for a long time. The song is not louder down here. It is closer.",
		"Your boots touch sand. Above you the city is a scatter of dark shapes on a ceiling of light. Down here it is not dark at all."], "to": "!warp:deep,24,35.4,u" }
	n["eh_noor_bell"] = { "who": "noor", "t": "I've sat in worse. The porthole's the best seat on the planet. Whenever you're ready. I'm ready. I've been ready since I was nine.", "to": "" }
	n["eh_port"] = { "who": "sys", "t": "A porthole of thick glass. Deep water, slow motes of light, and now and then something very large moving past, far off, the way a cloud moves.", "to": "" }
	n["eh_line"] = { "who": "sys", "t": "The bell's line, running up into the light.", "ch": [
		{ "t": "Go back up.", "set": ["h_where=up"], "to": "!warp:bell,12,12.4,u" },
		{ "t": "Stay below.", "to": "" }] }


	n["eh_kelp"] = { "who": "sys", "t": "Giant kelp, rising out of sight. Each frond is lit from within, pulsing slowly, in time. It takes you a moment to realise what it is in time with.", "to": "" }
	n["eh_jelly"] = { "who": "sys", "t": "A drift of small glowing creatures, each the size of a hand. They part around you, close again, and go on. Several are following Quill. Quill is pretending not to notice.", "to": "" }
	n["eh_mask"] = { "branch": [["h_mask", "h_mask_again"], ["", "h_mask_1"]] }
	n["h_mask_1"] = { "who": "sys", "set": ["h_mask"], "t": "On the sand at the foot of a kelp stem: a child's dive mask with a blue strap. Someone has set it down carefully, the right way up, and put a shell on top so the current wouldn't take it. The fifteenth.", "to": "" }
	n["h_mask_again"] = { "who": "sys", "t": "The place where the mask was. A shell, left behind.", "to": "" }
	n["eh_stone"] = { "branch": [["h_stone", "h_stone_again"], ["", "h_stone_1"]] }
	n["h_stone_1"] = { "who": "sys", "t": [
		"A stone the size of a house, dark glass and pale rock, cut all over with a spiral. You know the spiral. You have seen it on every piece of old glass the Service owns.",
		"Kelp rope is tied round it: a dozen lines, each ending in a neat complicated knot. Some are rotted to threads. Some are newer. None is new."], "to": "h_stone_2" }
	n["h_stone_2"] = { "who": "noor", "set": ["h_stone", "j:h_a_stone", "m:h_m_stone"], "t": [
		"Those are storm-hitches. I've seen Corrin tie one this morning. {name}. The Auren tied these. Generations of them. They used to COME down here.",
		"And look at the middle. There's a hollow. Thumb-sized. Empty. Something sat in that and somebody took it out."], "to": "h_stone_3" }
	n["h_stone_3"] = { "branch": [["frag_gone & !frag_oum & !frag_lot & !frag_quiet", "h_stone_nofrag"], ["", "h_stone_ch"]] }
	n["h_stone_nofrag"] = { "who": "quill", "t": "The same size as the fragment we left on Sedge. I'm beginning to think there's a hollow like this on every world we've been asked to. I'd like that not to be true. I think it's true.", "to": "" }
	n["h_stone_ch"] = { "who": "sys", "t": "The fragment in your pocket has gone warm. It would fit. It is almost pulling toward the hollow.", "ch": [
		{ "t": "Set it in the hollow. Just to see.", "to": "h_stone_set" },
		{ "t": "Leave the stone as it is.", "to": "h_stone_leave" }] }
	n["h_stone_set"] = { "who": "sys", "set": ["h_first"], "t": [
		"It seats with a click you feel rather than hear. The spiral lights from the centre outward. Every kelp stem in sight brightens at once. And the song, which had been asking a question, changes.",
		"It is older. Simpler. Two voices in it where there was one. Up through three hundred feet of water you can hear, faintly, every wind-harp in Halcyon ringing in answer.",
		"The fragment comes away in your hand when you take it, warm, as if it had only been lent. The older song goes on a little while without it. Then it fades back to the question."], "to": "h_stone_set2" }
	n["h_stone_set2"] = { "who": "noor", "t": "That was a duet. That stone is half an instrument. The other half is the CITY. They built Halcyon on top of a... {name}, they're not living over something that sings. They're the other part.", "to": "" }
	n["h_stone_leave"] = { "who": "quill", "t": "Noted. It has waited this long. I've logged the hollow, the knots, and the fact that the fifth ambassador does not put things in holes merely because they fit. That's rarer than you'd think.", "to": "" }
	n["h_stone_again"] = { "who": "sys", "t": "The old anchor stone, wearing its rotted ropes like a string of beads. The hollow at its centre is empty.", "to": "" }
	n["eh_limb"] = { "who": "sys", "t": "At the edge of sight: a long curve of something translucent, threaded with moving light, rising out of the dark and going back into it. You look for where it ends. You do not find where it ends.", "to": "" }
	n["eh_toys"] = { "who": "sys", "t": "A clearing in the kelp, like a hall with green pillars. On the sand: a ring of shells, a toy boat weighted with a stone, three brass bells laid in a row. The children have been bringing it presents.", "to": "" }
	n["eh_light"] = { "who": "sys", "t": "Light falls in shafts through the kelp from the city above. In one shaft, turning slowly, hangs a single white feather. It has been there a while. Nothing here has disturbed it.", "to": "" }


	n["eh_choir"] = { "branch": [["h_tr2", "h_ch_again"], ["", "h_ch_1"]] }
	n["h_ch_1"] = { "who": "sys", "bg": "the_choir", "t": [
		"The kelp ends. The water opens. You step out onto a disc of pale stone, and the dark in front of you turns out not to be dark. It is someone.",
		"It is too large to see. You see the part that has turned toward you: a slope of soft light, a slow drift of colour, and in it something that is, unmistakably, looking. Kind. Unreadable. Very, very old."], "to": "h_ch_2" }
	n["h_ch_2"] = { "who": "noor", "t": "Oh. Oh, hello. {name}, it's slowing down for us. It's shortening its phrases. It's talking to us the way you'd talk to a child. Get the slate. We're going to do this properly.", "ch": [
		{ "t": "Listen. Work it out together.", "to": "!mini:song2>h_ch_after" },
		{ "t": "You translate. I'll watch it.", "to": "h_ch_3" }] }
	n["h_ch_after"] = { "branch": [["mg_song2>=1", "h_ch_good"], ["", "h_ch_3"]] }
	n["h_ch_good"] = { "who": "noor", "t": "Yes. That's it. You heard the turn before I did.", "to": "h_ch_3" }
	n["h_ch_3"] = { "who": "choir", "bg": "the_choir", "set": ["j:h_sp_choir"], "t": [
		"THE GARDENERS TAUGHT US TO SING.   THE GARDENERS ARE QUIET.   THE GARDENERS DO NOT COME.",
		"ARE YOU THE GARDENERS?"], "ch": [
		{ "t": "No. We're new. We came because the small ones' parents asked.", "to": "h_ch_4" },
		{ "t": "Who were the gardeners?", "to": "h_ch_gard" }] }
	n["h_ch_gard"] = { "who": "choir", "bg": "the_choir", "set": ["j:h_r_gardeners", "h_gard"], "t": [
		"THEY CAME WHEN WE WERE FEW.   THEY TIED THE STONE.   THEY SANG, AND WE LEARNED.   THEY BROUGHT THE SMALL BRIGHT ONES TO LIVE ABOVE, AND TAUGHT THEM TO SING DOWN.",
		"THEN THEY SAID: WE HAVE HELPED TOO MUCH.   WE WILL LISTEN NOW.   THEY TOOK THE BRIGHT PIECE FROM THE STONE.   THEY ARE QUIET.   WE KEPT THE PLACE."], "to": "h_ch_4" }
	n["h_ch_4"] = { "who": "choir", "bg": "the_choir", "set": ["h_tr2", "h_quiet_offer", "j:h_r_song2", "md:h_m_dive", "m:h_m_decide"], "t": [
		"THE SMALL ONES COME.   THE SMALL ONES ARE NOT AFRAID.   WE WOULD TEACH THEM THE WATER.",
		"THE LARGE ONES ABOVE ARE AFRAID.   WE DO NOT WANT FEAR.",
		"SHALL WE BE QUIET?"], "ch": [
		{ "t": "Not yet. Let me ask them. It's theirs to answer.", "set": ["h_tk+1"], "to": "h_ch_wait" },
		{ "t": "Keep singing. I'll make them understand.", "to": "h_ch_keep" },
		{ "t": "Yes. Be quiet. They're too frightened.", "set": ["h_asked_quiet"], "to": "h_ch_quiet" }] }
	n["h_ch_wait"] = { "who": "choir", "bg": "the_choir", "t": "WE WILL WAIT.   WE ARE GOOD AT WAITING.   THE GARDENERS ALSO SAID 'ASK THEM'.   THEN THEY DID NOT.", "to": "h_ch_5" }
	n["h_ch_keep"] = { "who": "choir", "bg": "the_choir", "t": "YOU WILL MAKE THEM.   THE GARDENERS SAID THAT ONCE, OF US.   IT IS WHY THEY STOPPED.   WE WILL SING.   WE HOPE YOU ARE GENTLER THAN YOU SOUND.", "to": "h_ch_5" }
	n["h_ch_quiet"] = { "who": "choir", "bg": "the_choir", "t": "THEN WE WILL BE QUIET AT THE NEXT DARK.   TELL THE SMALL ONES IT WAS NOT THEIR FAULT.   TELL THEM WE HEARD.", "to": "h_ch_5" }
	n["h_ch_5"] = { "who": "noor", "t": "I've got all of it. {name}. It asked permission. It asked US for permission, on behalf of people it's never spoken to, because the last ones who were this size didn't ask. Let's go up. Somebody up there needs to hear what manners look like.", "to": "" }
	n["h_ch_again"] = { "who": "sys", "t": "It is still there. Still turned toward you. Waiting, the way a tide waits.", "to": "" }
	n["eh_noor_ch"] = { "branch": [["h_tr2", "h_no_ch2"], ["", "h_no_ch1"]] }
	n["h_no_ch1"] = { "who": "noor", "t": "Step onto the stone. Face it. Don't wave. I waved. It was embarrassing for everyone.", "to": "" }
	n["h_no_ch2"] = { "who": "noor", "t": "I've stopped shaking. Mostly. Go on up. I'll follow. I just want to stand here another minute and be the size I am.", "to": "" }


	n["h_council_gate"] = { "who": "quill", "t": "Once you've spoken in the dome, Ambassador, it's spoken. If you still mean to talk to the father, the harbourmaster or the children, or to look at that stone again, do it first.", "ch": [
		{ "t": "I'm ready.", "to": "h_council_1" },
		{ "t": "Not yet.", "to": "" }] }
	n["h_council_1"] = { "who": "sys", "set": ["h_in_council"], "t": [
		"The dome fills. Eleven councillors on eleven perches, every bell still. The bowl of seawater in the middle is shivering. It is nearly dusk.",
		"Ovessa says: the ambassador will speak. Noor reads the translation aloud, twice, because the first time nobody breathes."], "to": "h_council_p" }
	n["h_council_p"] = { "branch": [["h_pipit_speaks", "h_council_pipit"], ["", "h_council_q"]] }
	n["h_council_pipit"] = { "who": "sys", "t": "Then a very small person walks into the middle of the ring, in front of her grandmother and all the bells, and hums. Four notes, a gap, two rising. She does it properly. The bowl answers her. Every councillor sees it answer.", "to": "h_council_q" }
	n["h_council_q"] = { "who": "ovessa", "t": "So. It greets us. It asks after our children. Ambassador: what do you say we should do?", "ch": [
		{ "t": "Sing back. All of you, from the dock, tonight. Grown-ups first.", "last": true, "to": "h_c_duet" },
		{ "t": "Let the children go down: harnessed, taught, and counted.", "if": "h_tr2", "last": true, "to": "h_c_bridge" },
		{ "t": "It's your city and your children. You know what it said. You decide.", "last": true, "to": "h_c_own" },
		{ "t": "Ask it to be quiet. It offered. Nobody need be afraid.", "if": "h_quiet_offer", "last": true, "to": "h_c_asked" },
		{ "t": "Buy the baffles. End it tonight.", "if": "h_met_orlo", "last": true, "to": "h_c_baffle" }] }
	n["h_c_duet"] = { "branch": [["h_ta>=3", "h_c_duet_yes"], ["h_first & h_ta>=2", "h_c_duet_yes"], ["", "h_c_refuse"]] }
	n["h_c_duet_yes"] = { "who": "ovessa", "set": ["halcyon=duet"], "t": [
		"...Sing. Down a hole. At the sea. I have spent seventy years teaching children to stand back from that rail.",
		"Quillon, stop bouncing. Tuck: lines on the dock rail, every adult clipped. Corrin, bring the big bell. We will go and say good evening to our neighbour, like a civilised people.",
		"I will go first. I am the Matron. If it eats anyone it can start with something tough."], "to": "h_end" }
	n["h_c_bridge"] = { "branch": [["h_ta>=3 & h_tk>=2 & h_harness", "h_c_bridge_yes"], ["h_ta>=3", "h_c_bridge_part"], ["", "h_c_refuse"]] }
	n["h_c_bridge_yes"] = { "who": "corrin", "set": ["halcyon=bridge"], "t": [
		"Matron. I've twenty harnesses cut. Line, quick-release, a bell on the shoulder. I've been making them for a month and telling myself they were for something else.",
		"If my daughter is going down that ladder, and she is, she's going in something I sewed, on a line I'm holding, with Sorrel counting them down and Tuck counting them up. I'd rather be frightened at the top of a rope than outside a locked door."], "to": "h_c_bridge_yes2" }
	n["h_c_bridge_yes2"] = { "who": "ovessa", "t": "...Eleven grandchildren. I will hold eleven lines myself if I have to. Tuck. Unlock the dock. And somebody teach me that tune; I will not have my own grandchildren speaking a language behind my back.", "to": "h_end" }
	n["h_c_bridge_part"] = { "who": "ovessa", "set": ["halcyon=duet", "h_part"], "t": [
		"The children? Down there? No. Not yet. I hear you, Ambassador, and I am not saying never.",
		"I will go to that dock myself first, with every adult on these rafts, and sing at it, and see what sings back. Ask me about the children when I have met their friend."], "to": "h_end" }
	n["h_c_own"] = { "branch": [["h_ta>=3", "h_c_own_yes"], ["", "h_c_refuse"]] }
	n["h_c_own_yes"] = { "who": "ovessa", "set": ["halcyon=duet", "h_own"], "t": [
		"You came all this way, and went down into the thing I am most afraid of, and came back up to tell me it is my decision. Hm.",
		"Then here it is. We do not buy silence from a stranger to avoid saying good evening to a neighbour. That is not who built these rafts. Quillon: the old harps. Tuck: lines. We go to the dock. All of us. Tonight."], "to": "h_end" }
	n["h_c_refuse"] = { "who": "ovessa", "set": ["halcyon=silence", "h_silence=baffles", "h_fail"], "t": [
		"No. I am sorry. You are asking a city that buries its dead in that water to lean over the rail and sing to it, on the word of someone who has been here three days.",
		"I believe you that it is gentle. I do not know you well enough to stake a child on it, and neither does anyone on these perches. Factor Orlo's buoys go out at dawn. I wish you had given us more reason, Ambassador. I think there was more."], "to": "h_end" }
	n["h_c_asked"] = { "who": "ovessa", "set": ["halcyon=silence", "h_silence=asked"], "t": [
		"It would stop. Because we asked. ...That is a kinder thing than I expected to find under my floor.",
		"Then ask it, Ambassador, and thank it, and tell it the fault is ours and not our children's. We are not ready. Perhaps our grandchildren's grandchildren. I will have it written in the roll that it offered. Somebody should know that it offered."], "to": "h_end" }
	n["h_c_baffle"] = { "who": "ovessa", "set": ["halcyon=silence", "h_silence=baffles"], "t": "Then it is done. Factor Orlo's buoys go out at dawn. There will be quiet. I have wanted quiet for a season. I did not expect it to sit so badly in the dome when I got it.", "to": "h_end" }
	n["h_end"] = { "who": "sys", "t": "The council rises. Outside, it is dusk. The light is coming up out of the water, as it does.", "to": "!end:halcyon" }
	return n



static func ending(s: Dictionary) -> Dictionary:
	var o := str(s.get("halcyon", "silence"))
	var c: Array = []
	var title := ""
	var scene := "duet"
	match o:
		"duet":
			title = "Duet"
			c = [
				["sys", ("You go down first, alone, and take back what you asked for. The Choir does not ask why. It says: GOOD. Then they come to the dock at dusk, the whole city, clipped to the rail like washing. The song comes up." if s.get("h_asked_quiet", false) else "They go to the dock at dusk, the whole city, clipped to the rail like washing. The song comes up.") + " Nobody runs. Ovessa, who has never sung a note outside a lullaby, clears her throat like a judge and sings four notes, a gap, and two rising.", "singing_dock"],
				["sys", "There is a silence under the sea you could walk on. Then every wind-harp in Halcyon rings at once, and the water under the city turns from blue to gold.", scene],
				["sys", "The children are not allowed down the ladder. Not yet. They are allowed on the dock, with a bell on, at dusk, with a grown-up. Half the grown-ups turn out to have been wanting an excuse." + (" Ovessa has said 'not yet' about the ladder four times. Each time it is a little shorter." if s.get("h_part", false) else ""), scene],
			]
			if s.get("h_own", false):
				c.append(["ovessa", "You did not tell us what to do. I noticed. I shall tell the next ambassador that the last one had manners. It is the highest thing I say about anyone.", scene])
		"bridge":
			title = "The Bridge Children"
			scene = "bridge_children"
			c = [
				["sys", ("You go down first, alone, and take back what you asked for. The Choir does not ask why. It says: GOOD. " if s.get("h_asked_quiet", false) else "") + "The first morning, twenty children go down the ladder in twenty sailcloth harnesses, each on a line, each line in a parent's hands. Sorrel counts them down. Tuck counts them up. The numbers match. He checks twice.", "singing_dock"],
				["sys", "By the new moon they are diving from the rail. By the year's turn the older ones are teaching the younger the water-words, and bringing phrases up for Quillon like fish.", scene],
				["sys", "The elders watch from the rail, anxious and proud, holding lines they no longer strictly need to hold. Nobody suggests they stop holding them. Corrin sleeps through the night. Pipit has been made, by acclamation, the city's first Speaker Below.", scene],
			]
		_:
			scene = "silence"
			if str(s.get("h_silence", "")) == "asked":
				title = "The Quiet That Was Offered"
				scene = "silence_asked"
				c = [
					["sys", "You go down once more and say it. The Choir listens. It does not argue. At the next dusk the light comes up out of the water as always. And then, for the first time in a season, nothing else does.", "the_choir"],
					["sys", "The children wait at the dock for nine nights. On the tenth, Pipit hums the greeting down the ladder hole by herself, and listens, and goes home without being called.", scene],
					["sys", "It is written in the roll, in Ovessa's hand: 'It offered. We asked. It kept its word.' Under the city, very far down, something enormous is being quiet on purpose. It is good at waiting.", scene],
				]
			else:
				title = "Silence"
				c = [
					["sys", "The buoys go out at dawn: twelve grey shapes in a ring. Factor Orlo switches them on himself and stands a long time at his rail afterwards, not selling anything.", scene],
					["sys", "At dusk the light comes up out of the water. Nothing comes with it. The decks do not hum. The old harps hang still. Parents ring their bells, and for the first time in a season every child comes straight home.", scene],
					["sys", ("Below the ring there is no song left to stop. It had been asked for quiet already, and had already given it. Nobody thought to tell the council. " if s.get("h_asked_quiet", false) else "Below the ring, the song goes on for eleven more nights, asking. Then it stops asking. ") + "Halcyon drifts on its loop. The second, fainter loop on the harbourmaster's chart is no longer exactly in step.", scene],
				]
				if s.get("h_fail", false):
					c.append(["quill", "We had the translation. We did not have their trust, and we asked them for something that needed it. I've filed that under my own name as well as yours.", scene])
	if s.get("h_first", false) and o != "silence":
		c.append(["sys", "Quillon's report to the council runs to ninety pages and one sentence that matters: 'The city is the other half of the instrument.' He has asked for the hollow in the old stone to be left empty, 'until whoever took the piece brings it back and explains themselves.'", "duet"])
	if s.get("h_mask", false):
		c.append(["sys", "On the harbourmaster's rack there are fifteen masks now. The fifteenth has a blue strap, and a shell tied to it. Tuck has not asked how the shell got there. He has mended the strap.", "halcyon_arrival"])
	c.append(["noor", "{name}. I'm staying a month. Maybe two. Tell Kiran he owes me a mail run. And tell them at home what it said about the gardeners, exactly as it said it. Don't tidy it. They'll want to tidy it.", "halcyon_arrival"])
	c.append(["quill", "Course laid in. 'We have helped too much. We will listen now.' I've put that next to our own sealed line, Ambassador. " + ("I thought of the one with the table. It had forty thousand years to find those words, and I don't believe that it knew somebody else had." if s.get("tessera_done", false) else "They are not the same sentence. I'd like to know which of us was right before I run out of ambassadors."), "space_transit"])
	var lines := []
	lines.append("Halcyon: " + title)
	lines.append("The dusk song: " + ("translated" if s.get("h_tr1", false) else "never translated"))
	lines.append("The Choir: " + ("met; it knew the gardeners" if s.get("h_gard", false) else ("met" if s.get("h_tr2", false) else "never met")))
	lines.append("The anchor stone: " + ("woke the first song" if s.get("h_first", false) else ("read, and left alone" if s.get("h_stone", false) else "not found")))
	lines.append("Pipit: " + ("hummed at the council" if s.get("h_pipit_speaks", false) else "not asked"))
	return { "cards": c, "lines": lines, "head": "HALCYON DEEP", "title": title, "scene": scene }
