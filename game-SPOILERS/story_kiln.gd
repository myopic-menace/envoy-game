extends RefCounted






static func missions() -> Dictionary:
	return {
		"k_m_who": { "title": "Who asked?", "text": "'We do not need help. We need a witness.' The Speaker of Anvil did not send that. Someone in this city did, or someone near it. Look around. Listen for who goes quiet." },
		"k_m_cairn": { "title": "After the shift bell", "text": "Brannoc, at the foundry, said: the north gate, in the north-west corner of the city, then the cairn at the edge of the glass." },
		"k_m_keeper": { "done": "k_met_asha", "title": "The east cliff", "text": "Brannoc gave you a name: Asha, the Keeper. The tunnel mouth is in the east cliff of the Glass Field, behind the fallen rock. They know you are coming." },
		"k_m_witness": { "done": "k_w_hall & k_w_house & k_w_glass & k_order", "title": "Witness", "text": "Keeper Asha asks for nothing but that you see. The names, in the Memory Hall. The house under the glass. The glass itself, out on the field. And the paper that ordered it, which the Warden of Anvil keeps behind three seals." },
		"k_m_decide": { "done": "kiln", "title": "What a witness does next", "text": "You have seen. What you do with it is not Asha's to say, though the dead are hers. The history stele in Anvil's square is where this city reads things aloud. Asha, the Speaker and the Warden will each tell you something different." },
		"k_m_pell": { "opt": true, "steps": ["k_bead_read"], "title": "Pell's bead", "text": "A schoolchild found a clay bead in the canal, with a pattern pressed into it. Someone who reads beads might know whose it was." },
		"k_m_luma": { "opt": true, "steps": ["k_met_asha"], "done": "k_luma", "title": "What the sky looks like", "text": "Luma was born in the tunnels and draws suns on the wall from descriptions. Keeper Asha decides who goes near the tunnel mouth." },
		"k_m_dren": { "opt": true, "done": "k_dren", "title": "The canal gate", "text": "Dren means to break the head-gate and send the lava canal across the new foundry before it is poured. He is in the refuge, by the fire." },
	}

static func journal() -> Dictionary:
	return {
		"k_w_kiln": { "cat": "Worlds", "world": "Kiln", "title": "Kiln", "text": "Black basalt, slow rivers of lava, a sky the colour of old brass. The Concord's capital, Anvil, is a terraced city veined with lava canals. North of it lies the Glass Field: a plain of black volcanic glass where the highland towns used to be." },
		"k_sp_vey": { "cat": "Species", "world": "Kiln", "title": "The Vey", "text": "Tall mineral people, basalt-skinned, with seams that glow ember-orange: brighter when warm, fed or moved. Grave, courteous, proud. A Vey's seams dim with cold and hunger. They do not go out." },
		"k_sp_soot": { "cat": "Species", "world": "Kiln", "title": "The Sootwalkers", "text": "Vey of the highlands. They mark their skin with pale ash, each family in its own pattern, and keep their dead as strings of clay beads: one string a person, one bead a thing worth remembering about them. The Concord's history says they chose to leave. A few hundred live in the lava tunnels under the glass." },
		"k_r_request": { "cat": "Records", "world": "Kiln", "title": "The request from Kiln", "text": "'We do not need help. We need a witness.' It was unsigned, and came by a trader's relay. The Concord did not send it.", "more": [["k_met_asha", "Keeper Asha did, with the help of a foundry worker. Nobody in the Concord's hall knows."]] },
		"k_r_history": { "cat": "Records", "world": "Kiln", "title": "The official history", "text": "Cut on the stele in Anvil's square and taught in its school: 'In the Year of the Flow the highland folk, warned of the mountain, chose to depart. The Concord cut the Channel of Safety and Anvil was spared. We honour those who went.'" },
		"k_r_glass": { "cat": "Records", "world": "Kiln", "title": "Observation: the glass", "text": "One pour, cooled in hours. It did not come from the mountain's vent to the north. It came from the west, down a cut channel, and it spread exactly as far as the last street of the last town." },
		"k_r_channel": { "cat": "Records", "world": "Kiln", "title": "Observation: the head-gate", "text": "At the western edge of the Glass Field: the footings of a gate in dressed stone, built to turn a river of lava. The mason's date is the Year of the Flow. It is the same channel that now runs, tamed, down the face of the Speaker's Hall." },
		"k_r_house": { "cat": "Records", "world": "Kiln", "title": "Witnessed: the house under the glass", "text": "A family room, sealed for sixty years. A table laid for four. A loom with the cloth half woven. A toy. Nothing packed, nothing taken. People who choose to leave do not leave in the middle of a meal." },
		"k_r_beads": { "cat": "Records", "world": "Kiln", "title": "Witnessed: the Memory Hall", "text": "Four thousand one hundred and twelve strings. Asha says the names in the order they were lost. It takes most of a day, and she has never had anyone to say them to who did not already know them." },
		"k_r_removal": { "cat": "Records", "world": "Kiln", "title": "Witnessed: Ket's account", "text": "'They came at the evening meal. For our safety, they said, and they were kind about it. Carts for the old. We walked nine days to the low camps. On the third night the sky behind us went the colour of a forge. Nobody said anything. We knew what was under it.'" },
		"k_r_order": { "cat": "Records", "world": "Kiln", "title": "The Removal Order", "text": "Three seals, the Concord's own. 'The highland towns are to be emptied before the mountain speaks. When they are empty, the Channel is to be opened westward, that the matter be closed and no claim remain.' Signed by a council long dead. Carried, at nineteen, by a clerk named Coss." },
		"k_a_bead": { "cat": "Artifacts", "world": "Kiln", "title": "Pell's bead", "text": "A clay bead from the canal bed in Anvil. Pressed into it: three rings and a bar. Pell says that it's writing that isn't writing. Somebody must be able to read it.", "more": [["k_bead_read", "Asha can. It's the weavers of the upper street. One of them lived, came down the hill, washed off the ash, and never said the word again."], ["k_ime_bead", "The Tutor's grandmother had a string of them."]] },
		"k_p_halane": { "cat": "People", "world": "Kiln", "title": "Speaker Halane", "text": "Leader of Anvil, born after the Flow. Capable, sincere, and proud of a city she has every reason to be proud of.", "more": [["k_w_house | k_order | kiln", "She has never doubted the history on the stele. Nobody ever gave her cause."]] },
		"k_p_coss": { "cat": "People", "world": "Kiln", "title": "Warden Coss", "text": "Keeper of Anvil's records, very old. The door behind him has been sealed for sixty years. The key has never left his belt.", "more": [["k_r_order", "He carried the Removal Order when he was nineteen. In all that time he had not once been asked for it."]] },
		"k_p_ime": { "cat": "People", "world": "Kiln", "title": "Tutor Ime", "text": "Teaches the official history to Anvil's children, kindly and well.", "more": [["k_ime | k_ime_bead", "Keeps one string of clay beads on a shelf at home, apart from everything else. They were her grandmother's, who came from 'up the hill'."]] },
		"k_p_pell": { "cat": "People", "world": "Kiln", "title": "Pell", "text": "A schoolchild of Anvil with a satchel and no brake on questions. 'If they chose to go, why is the map blank?'" },
		"k_p_brannoc": { "cat": "People", "world": "Kiln", "title": "Brannoc", "text": "A foundry worker with huge hands and a gentle face. Wanted to know what brings an ambassador to a foundry floor.", "more": [["k_invited", "Carries a sack of bread to the north gate after every shift. His mother came down the hill."]] },
		"k_p_asha": { "cat": "People", "world": "Kiln", "title": "Keeper Asha", "text": "Archivist of the survivors. Makes the beads, keeps the hall, knows every name. Calm as stone. She did not ask the Coalition for rescue, food, or justice. She asked for someone to look." },
		"k_p_dren": { "cat": "People", "world": "Kiln", "title": "Dren", "text": "Born in the tunnels, raised on the names. Furious, and not wrong to be. Carries a miner's pick and a plan." },
		"k_p_luma": { "cat": "People", "world": "Kiln", "title": "Luma", "text": "Six years old. Has never seen the sky. Draws the sun on the cave wall from other people's descriptions, a little differently each time." },
		"k_p_ket": { "cat": "People", "world": "Kiln", "title": "Elder Ket", "text": "One of the last who walked the nine days and remembers the towns. Tells it plainly, once, to people he thinks will carry it." },
	}

static func hint(s: Dictionary) -> String:
	if not s.get("k_brannoc", false):
		return "The Speaker is in the great hall at the north end of the city, across the centre bridge. But she didn't send that message. I'd also try the school, west of the square, the records office, east of it, and the foundry in the north-east. Somebody here is waiting for us."
	if not s.get("k_invited", false):
		return "The north gate is in the north-west corner of Anvil: over the west bridge and up the road. The cairn is at the southern edge of the glass, just inside."
	if not s.get("k_met_asha", false):
		return "The tunnel mouth is in the cliff on the east side of the Glass Field. The Keeper is in the hall at the back of the refuge."
	var left := []
	if not s.get("k_w_hall", false):
		left.append("the bead wall in the Memory Hall")
	if not s.get("k_w_house", false):
		left.append("the house under the glass, which Asha will show you if you ask")
	if not s.get("k_w_glass", false):
		left.append("the glass itself: I can scan one of the mounds on the field")
	if not s.get("k_order", false):
		left.append("the Warden's sealed record in Anvil, east of the square")
	if not left.is_empty() and not s.get("kiln", ""):
		return "We were asked to witness. Still unseen: " + "; ".join(PackedStringArray(left)) + ". None of it is required. All of it is the job."
	return "You've seen it. The stele in the square is where it would be read, if it's read. Asha, the Speaker and the Warden each have something to say first. I have no instrument for this one, Ambassador."

static func nodes() -> Dictionary:
	var n := { }

	n["k_go"] = { "who": "quill", "t": "Kiln. Nine days. The request is one line: 'We do not need help. We need a witness.' In eighty-one years I have never carried a request that began by refusing us. I don't know what to pack.", "ch": [
		{ "t": "Set the course.", "to": "k_go2" },
		{ "t": "Let me think.", "to": "" }] }
	n["k_go2"] = { "who": "sys", "bg": "space_transit", "set": ["loc=kiln", "j:k_w_kiln", "j:k_r_request", "m:k_m_who"], "t": "Nine days. The Service file calls Kiln 'stable, prosperous, courteous; one government, the Concord; no known disputes'. The request did not come through the Concord's relay. It came through a trader's, unsigned.", "to": "k_go3" }
	n["k_go3"] = { "who": "sys", "bg": "kiln_arrival", "t": [
		"Kiln. A sky like old brass. Below it a city cut in steps from black stone, every terrace edged with a thread of slow fire.",
		"Anvil's harbourmaster clears you to a landing terrace with great politeness and visible surprise. Nobody here sent for an ambassador. They are delighted to have one."], "to": "k_go4" }
	n["k_go4"] = { "who": "quill", "t": [
		"Field suit, Ambassador: it's forty degrees in the shade and the shade is lava. The Vey won't mind. They think we're charmingly fragile.",
		"The Speaker's Hall is straight north. I'd pay our respects. And then I'd find out who in this very contented city wants a witness, and to what."], "to": "" }
	n["k_hatch"] = { "who": "sys", "t": "The boarding hatch. The heat is waiting on the other side of it like a hand.", "ch": [
		{ "t": "Seal the suit and step outside.", "to": "!warp:anvil,32,54.3,d" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["k_helm"] = { "who": "quill", "t": "We don't leave while the request stands, Ambassador. This one more than most.", "to": "" }
	n["k_starmap"] = { "who": "sys", "t": "Kiln fills the map: a dark world laced with orange. North of the city's light there is a wide patch with no light in it at all.", "to": "" }
	n["k_comms"] = { "branch": [["earth==withdraw", "k_comms_w"], ["", "k_comms_1"]] }
	n["k_comms_w"] = { "who": "sys", "t": "The long-range set. Nothing new. You draft a line to the Service, 'Arrived Kiln, all well', and remember that there's nobody at that desk now. You find that you want to send it anyway. You don't want to send the second half yet.", "to": "" }
	n["k_comms_1"] = { "who": "sys", "t": "The long-range set. Nothing new. You draft a line to the Service, 'Arrived Kiln, all well', and find you don't want to send the second half yet.", "to": "" }
	n["k_qs"] = { "branch": [["", "ek_quill"]] }
	n["ek_quill"] = { "who": "quill", "t": "I'm keeping my voice down, Ambassador. It seems to be that sort of visit.", "ch": [
		{ "t": "Where should I look next?", "to": "_hint" },
		{ "t": "What do you make of this?", "to": "k_q_think" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["k_q_think"] = { "branch": [["kiln", "k_q_t5"], ["k_order", "k_q_t4"], ["k_met_asha", "k_q_t3"], ["k_brannoc", "k_q_t2"], ["", "k_q_t1"]] }
	n["k_q_t1"] = { "who": "quill", "t": "A clean, proud, well-run city. I've been in a dozen like it. In about half of them the first odd thing I noticed was something missing, not something there. I'm looking for what's missing.", "to": "" }
	n["k_q_t2"] = { "who": "quill", "t": "A man who makes brass for a living whispered. In my experience people don't whisper about nothing.", "to": "" }
	n["k_q_t3"] = { "who": "quill", "t": [
		"I've logged four thousand one hundred and twelve of something I have no field for. I made a field.",
		"I'll say one thing. She asked us to look. She did not ask us to act. On four worlds out of five that would be a relief."], "to": "" }
	n["k_q_t4"] = { "who": "quill", "t": "You're carrying a piece of paper that can end a city's idea of itself. Earth has one of those too. Ours is one sentence long, and we show it to ambassadors and nobody else. I mention it only because you'll think of it anyway.", "to": "" }
	n["k_q_t5"] = { "who": "quill", "t": "It's done. I've filed the record in three places and in myself. That last one isn't in the regulations.", "to": "" }


	n["ek_halane"] = { "branch": [["kiln", "k_hal_done"], ["k_offer", "k_hal_offer_again"], ["k_order & k_met_halane", "k_hal_order"], ["k_met_asha & k_met_halane & !k_hal_told", "k_hal_tell"], ["k_met_halane", "k_hal_hub"], ["", "k_hal_1"]] }
	n["k_hal_1"] = { "who": "halane", "set": ["k_met_halane", "j:k_p_halane", "j:k_sp_vey"], "t": [
		"Ambassador! Anvil is honoured, and a little confused. I am Halane, Speaker of the Concord. We did not send for you. I wish we had thought of it.",
		"You find us at a good time. In three days we pour the foundation of the new foundry, the largest the Concord has built. Work for two thousand. You must stay for the pouring."], "to": "k_hal_hub" }
	n["k_hal_hub"] = { "who": "halane", "t": "Ask me anything. We have nothing that is not on the stele.", "ch": [
		{ "t": "Where is the new foundry to be built?", "if": "!k_hal_where", "to": "k_hal_where" },
		{ "t": "The plain north of the city. What was there?", "if": "k_hal_where & !k_hal_what", "to": "k_hal_what" },
		{ "t": "Someone on Kiln asked the Coalition for a witness.", "if": "!k_hal_asked", "to": "k_hal_asked" },
		{ "t": "Thank you, Speaker.", "to": "" }] }
	n["k_hal_where"] = { "who": "halane", "set": ["k_hal_where"], "t": "On the Glass Field, north of the city. Empty land, flat, already fused: the best footing on Kiln. It has stood idle since before I was born. It seemed a waste.", "to": "k_hal_hub" }
	n["k_hal_what"] = { "who": "halane", "set": ["k_hal_what", "j:k_r_history"], "t": [
		"The highland towns. You will have seen the stele. The mountain gave warning, the highland folk chose to go over the passes, and the Flow took what they left.",
		"We honour them every year. I lay the wreath myself. I am told they were a proud people, and that it was the right choice."], "to": "k_hal_hub" }
	n["k_hal_asked"] = { "who": "halane", "set": ["k_hal_asked"], "t": "A witness? To what? ...A trader's joke, perhaps. Or one of our poets. Ambassador, look around you. If Anvil had something to hide, it has chosen a strange way to go about it. We carve everything in stone.", "to": "k_hal_hub" }
	n["k_hal_tell"] = { "who": "halane", "set": ["k_hal_told"], "t": "You have been up on the glass. I am told you were gone most of a day. There is nothing up there, Ambassador. What kept you?", "ch": [
		{ "t": "There are people living under it. Sootwalkers. A few hundred.", "to": "k_hal_tell2" },
		{ "t": "I'd rather not say yet.", "to": "k_hal_tell_no" }] }
	n["k_hal_tell_no"] = { "who": "halane", "t": "...As you wish. You are a guest. But I notice you did not say 'nothing'.", "to": "" }
	n["k_hal_tell2"] = { "who": "halane", "t": [
		"That is not possible. They went over the passes. Sixty years ago. It is on the stele; I learned it at the desk you have probably seen.",
		"If there were people in the tunnels, we would feed them. We are not monsters, Ambassador. Why would they hide from us?"], "ch": [
		{ "t": "Because they did not choose to leave.", "to": "k_hal_tell3" },
		{ "t": "My people have a sealed line in their history too.", "set": ["k_tc+1", "k_hal_earth"], "to": "k_hal_earth" }] }
	n["k_hal_tell3"] = { "who": "halane", "t": "You have a story from frightened people in a cave. I have sixty years of record. Bring me something I can hold, Ambassador. I do not say that to dismiss you. I say it because I would need it.", "to": "" }
	n["k_hal_earth"] = { "who": "halane", "t": [
		"...Do you. And does your Speaker know what it says?",
		"I have never had cause to doubt the stele. That is not the same as having checked it. Bring me something I can hold, Ambassador. If it exists, the Warden has it. He will not give it to me. I have never asked."], "to": "" }
	n["k_hal_order"] = { "who": "halane", "t": "You have something in your hand. I can see the seals from here. Those are ours.", "ch": [
		{ "t": "Read it, Speaker.", "to": "k_hal_read" },
		{ "t": "Not yet.", "to": "" }] }
	n["k_hal_read"] = { "who": "sys", "set": ["k_hal_read", "k_tc+1"], "t": [
		"She reads it standing. Then she sits down on the steps of her own dais, which you suspect no Speaker has done before, and reads it again.",
		"Her seams, which have been bright and steady since you met her, gutter like a lamp in a draught."], "to": "k_hal_read2" }
	n["k_hal_read2"] = { "who": "halane", "t": [
		"'That the matter be closed and no claim remain.' I lay a wreath for them. Every year. I have laid a wreath on top of them.",
		"Ambassador. If this is read in the square, Anvil breaks. Half will not believe it and will hunt for whoever forged it. The people in those tunnels will be the first found."], "to": "k_hal_offer" }
	n["k_hal_offer"] = { "who": "halane", "set": ["k_offer", "m:k_m_decide"], "t": [
		"Give me a year. I will stop the pour tomorrow: 'a fault in the footing'. I will send food north, quietly. I will bring this out slowly, in my own voice, so that it holds.",
		"I am asking you to say nothing. I know what I am asking. I would rather be the Speaker who told them than the Speaker who was told."], "to": "" }
	n["k_hal_offer_again"] = { "who": "halane", "t": "A year, Ambassador. That is what I asked. I have not slept, and I have not changed my mind. The decision is yours; I cannot make you silent. I can only tell you what I think happens if you are not.", "to": "" }
	n["k_hal_done"] = { "who": "halane", "t": "Ambassador. I do not know yet whether to thank you. Ask me in a year. I expect you will.", "to": "" }
	n["ek_dais"] = { "who": "sys", "t": "The Speaker's seat, cut from a single block. Behind it, two channels of lava run down behind glass: the Channel of Safety, tamed and brought indoors. Children are brought here to see it.", "to": "" }
	n["ek_banner"] = { "who": "sys", "t": "Banners of office, one for each Speaker since the Flow. The banner from the year of the Flow itself is missing. A brass plate says only: 'In restoration.' The plate is sixty years old.", "to": "" }
	n["ek_gallery"] = { "who": "sys", "t": "The public gallery. Anyone in Anvil may sit here and watch the Concord govern. It is a good custom. The benches are worn.", "to": "" }


	n["ek_ime"] = { "branch": [["kiln", "k_ime_done"], ["k_bead_read & k_met_ime & !k_ime_bead & k_ime==teach", "k_ime_bead2"], ["k_bead_read & k_met_ime & !k_ime_bead", "k_ime_bead"], ["k_ime", "k_ime_after"], ["k_met_asha & k_met_ime", "k_ime_tell"], ["k_met_ime", "k_ime_hub"], ["", "k_ime_1"]] }
	n["k_ime_1"] = { "who": "ime", "set": ["k_met_ime", "j:k_p_ime"], "t": [
		"A visitor! Class, this is an ambassador, from a world with a blue sky. Yes, Pell, blue. No, Pell, I don't know why.",
		"I'm Ime. We're doing the Year of the Flow this week. Every child in Anvil learns it. You're welcome to listen."], "to": "k_ime_hub" }
	n["k_ime_hub"] = { "who": "ime", "t": "What can I tell you?", "ch": [
		{ "t": "Tell me the Year of the Flow, as you teach it.", "if": "!k_ime_lesson", "to": "k_ime_lesson" },
		{ "t": "Why is the top of the map blank?", "if": "k_saw_map & !k_ime_map", "to": "k_ime_map" },
		{ "t": "I'll let you teach.", "to": "" }] }
	n["k_ime_lesson"] = { "who": "ime", "set": ["k_ime_lesson", "j:k_r_history"], "t": [
		"'In the Year of the Flow the highland folk, warned of the mountain, chose to depart. The Concord cut the Channel of Safety, and Anvil was spared. We honour those who went.'",
		"The children like the Channel best. I always liked 'chose'. It's a dignified word. It lets them walk out of the story on their own feet."], "to": "k_ime_hub" }
	n["k_ime_map"] = { "who": "ime", "set": ["k_ime_map"], "t": "The highlands? There's nothing there to draw. It's glass. ...Pell asks me that every week. I give the same answer every week. Lately I hear myself give it.", "to": "k_ime_hub" }
	n["k_ime_tell"] = { "who": "ime", "t": "You've been north. Brannoc said you might. He brings bread to my door on his way to the gate and thinks I don't know where the rest goes.", "ch": [
		{ "t": "They didn't choose, Ime. They were taken at the evening meal.", "set": ["k_ime=told"], "to": "k_ime_told" },
		{ "t": "What did your family call the highlands?", "set": ["k_ime=teach", "k_tc+1"], "to": "k_ime_asked" }] }
	n["k_ime_told"] = { "who": "ime", "t": [
		"...I teach forty children a day that they chose. I have taught it for twenty years. Do you know how many children that is?",
		"I believe you. I think I've believed you since before you landed. I don't know what to do with a thing I've said eight hundred times a year. Give me time. Don't ask me to stand anywhere yet."], "to": "" }
	n["k_ime_asked"] = { "who": "ime", "t": [
		"...'Up the hill.' My grandmother said she came from 'up the hill'. We never said the other word. She had a string of beads. I have it at home, on a shelf, by itself.",
		"I have taught 'chose' for twenty years with those beads on my shelf. Nobody ever asked me that. You asked. I'm going to change the map. I'll start with the map."], "to": "" }
	n["k_ime_bead"] = { "who": "ime", "set": ["k_ime=teach", "k_tc+1", "k_ime_bead", "md:k_m_pell"], "t": [
		"Three rings and a bar. That's... that's the pattern on my grandmother's string. Where did you... Pell found it? In the CANAL?",
		"The weavers of the upper street. Is that what the Keeper called us? Us. I said us. I have never once said us.",
		"I'm going to change the map, Ambassador. And then I'm going to change the word. If you read anything in the square, I'll be standing where the children can see me."], "to": "" }
	# The same scene when she has already made up her mind: the bead still
	# belongs with her, but her change of heart is not counted a second time.
	n["k_ime_bead2"] = { "who": "ime", "set": ["k_ime_bead", "md:k_m_pell"], "t": n["k_ime_bead"]["t"], "to": "" }
	n["k_ime_after"] = { "branch": [["k_ime==teach", "k_ime_a1"], ["", "k_ime_a2"]] }
	n["k_ime_a1"] = { "who": "ime", "t": "I've drawn three streets on the blank. From the beads; they say which street. Pell asked what I was doing. I said: checking.", "to": "" }
	n["k_ime_a2"] = { "who": "ime", "t": "I taught it again this morning. 'Chose.' I heard every child write it down.", "to": "" }
	n["k_ime_done"] = { "who": "ime", "t": "Whatever comes, I know what I'm teaching on the first day of term. That's more than I knew last week.", "to": "" }
	n["ek_pell"] = { "branch": [["k_bead", "k_pell_after"], ["k_met_pell", "k_pell_2"], ["", "k_pell_1"]] }
	n["k_pell_1"] = { "who": "pell", "set": ["k_met_pell", "j:k_p_pell"], "t": [
		"Is it true your sky is BLUE? Is your fire blue? Do you have seams? Can I see? Why not?",
		"I asked Tutor why the top of the map's empty and she said there's nothing to draw. But if people lived there, there were houses. You can draw a house that isn't there any more. I do it all the time."], "to": "k_pell_2" }
	n["k_pell_2"] = { "who": "pell", "t": "I found a thing in the canal. By the bridge, where it's shallow and cool. Tutor says it's a toy. It's not a toy. It's got writing that isn't writing. Do you want it? You're a finder. You found US.", "ch": [
		{ "t": "I'll look after it.", "set": ["k_bead", "j:k_a_bead", "m:k_m_pell"], "to": "k_pell_3" },
		{ "t": "You keep it safe.", "to": "" },
		{ "t": "What's the chalk for?", "if": "!mg_floor & loc==kiln", "to": "k_floor_1" }] }
	n["k_pell_3"] = { "who": "pell", "t": "If you find out whose it is, tell them I didn't steal it. It was just there. Things are just there, sometimes, and nobody says why.", "to": "" }
	n["k_pell_after"] = { "who": "pell", "t": "If the highland people chose to go, why did they leave their beds? Our book has a picture. There are beds in it. You don't leave your bed. I asked. Tutor went quiet for a really long time.", "ch": [
		{ "t": "What's the chalk for?", "if": "!mg_floor & loc==kiln", "to": "k_floor_1" },
		{ "t": "I'd have asked too.", "to": "" }] }
	n["k_floor_1"] = { "who": "pell", "t": "It's for the yard. You throw it down, and then the floor's lava, and you've got to get it back. The floor IS lava, if you go down far enough. That's why it's a good game. Do they have it where you're from?", "ch": [
		{ "t": "We do. Ours is a carpet.", "to": "!mini:floor>k_floor_2" },
		{ "t": "Another time.", "to": "" }] }
	n["k_floor_2"] = { "branch": [["mg_floor>=12", "k_floor_w"], ["", "k_floor_l"]] }
	n["k_floor_w"] = { "who": "pell", "t": "You got ALL of it! Tutor gives us two sticks a season and I've lost nine. Here. That one's yours. It's not a very good bit. It's a good bit if you hold it like this.", "to": "k_floor_q" }
	n["k_floor_l"] = { "who": "pell", "t": "You left some. It's all right, that's where the next game starts. Your feet are really big. Did anybody ever tell you? I thought somebody should.", "to": "k_floor_q" }
	n["k_floor_q"] = { "who": "quill", "t": "I float, Ambassador. I've been waiting for you to notice, since roughly the second hop. I would have been insufferable at it.", "to": "" }
	n["ek_map"] = { "who": "sys", "set": ["k_saw_map"], "t": "The wall map of the Concord. Anvil, the canals, the lowland towns, the passes, all drawn with love. North of the city the parchment is simply bare. Not labelled 'empty'. Not labelled at all.", "to": "" }
	n["ek_books"] = { "who": "sys", "t": "A shelf of identical history books, forty of them, one per desk. Chapter nine: 'The Year of the Flow.' It is two pages long. Chapter eight, on canal law, is thirty.", "to": "" }
	n["ek_drawings"] = { "who": "sys", "t": "Children's drawings. A mountain, a crystal, a creature that may be a goat. Tucked behind the goat, signed PELL in large letters, is another. It shows a row of houses with nobody in them and a big question mark in the sky.", "to": "" }
	n["ek_desks"] = { "who": "sys", "t": "Small stone desks, each with a slate. Today's copy-line, forty times in forty hands: 'The highland folk chose to depart.'", "to": "" }


	n["ek_coss"] = { "branch": [["kiln", "k_coss_done"], ["k_order", "k_coss_after"], ["k_coss_no", "k_coss_shut"], ["k_met_asha & k_met_coss", "k_coss_try"], ["k_met_coss", "k_coss_hub"], ["", "k_coss_1"]] }
	n["k_coss_1"] = { "who": "coss", "set": ["k_met_coss", "j:k_p_coss"], "t": [
		"Warden Coss. Records. You will want the trade tables, the canal surveys and the treaty rolls; visitors do. They are on the open shelves. Help yourself.",
		"The door behind me is sealed. It has been sealed for sixty years. The key has not left my belt in that time, and I do not expect you will be the one to move it."], "to": "" }
	n["k_coss_hub"] = { "who": "coss", "t": "The open shelves are open, Ambassador. The door is not.", "ch": [
		{ "t": "What's behind the door?", "to": "k_coss_what" },
		{ "t": "I'll look at the open shelves.", "to": "" }] }
	n["k_coss_what"] = { "who": "coss", "t": "The Year of the Flow. The council's papers. I was a clerk then. I carried things. ...You are asking idly. Come back if you ever ask otherwise.", "to": "" }
	n["k_coss_try"] = { "who": "coss", "t": "You have ash on your boots. Not our ash. Highland ash; it is paler. I have not seen it in sixty years. Sit down, Ambassador. Tell me what happened in the Year of the Flow. In order. If you have it right, I will not insult you by denying it.", "ch": [
		{ "t": "They were taken first. Then the channel was opened onto empty streets.", "if": "k_w_glass | k_w_house", "to": "k_coss_right" },
		{ "t": "The mountain erupted. The channel was cut too late to save them.", "set": ["k_coss_no"], "to": "k_coss_wrong" },
		{ "t": "They were warned, and they left. The Flow took what they left behind.", "set": ["k_coss_no"], "to": "k_coss_wrong2" },
		{ "t": "I don't know enough yet.", "to": "k_coss_wait" }] }
	n["k_coss_wait"] = { "who": "coss", "t": "Then go and look. Glass keeps a record too, if you know how to read it. I have waited sixty years. I can wait for you to look at a field.", "to": "" }
	n["k_coss_wrong"] = { "who": "coss", "t": "No. That is a kinder story than the stele, even. You are guessing, and you are guessing in our favour. I will not open that door for a guess. Good day, Ambassador.", "to": "" }
	n["k_coss_wrong2"] = { "who": "coss", "t": "That is the stele. I can read the stele from my window. I hoped for a moment you had come to tell me something else. Good day, Ambassador.", "to": "" }
	n["k_coss_shut"] = { "who": "coss", "t": "You came with the wrong account. I am old, and I will not be asked twice by someone who has not looked. ...If the Keeper sent you back with the right one, say it.", "ch": [
		{ "t": "Taken first. Then the channel, onto empty streets. I've stood in a house.", "if": "k_w_house", "to": "k_coss_right" },
		{ "t": "I'll go.", "to": "" }] }
	n["k_coss_right"] = { "who": "coss", "t": [
		"Yes.",
		"The mountain was going to speak. That part was true. It would have taken a field, perhaps two. The council said: empty the towns, for their safety. I carried that order up the hill myself. I was nineteen. I believed it.",
		"Nine days later a second paper came. 'Open the channel westward, that the matter be closed and no claim remain.' I carried that one too. By then I understood what I was carrying."], "to": "k_coss_right2" }
	n["k_coss_right2"] = { "who": "coss", "t": "I have kept both behind three seals ever since. Not to hide them. To keep them. Somebody had to make sure they still existed on the day someone asked. What will you do with them, if I break the seals?", "ch": [
		{ "t": "Witness them. That's all I was asked to do.", "set": ["k_order", "k_w+1", "k_w_order", "j:k_r_order", "k_coss_stand", "k_tc+1"], "to": "k_coss_give_w" },
		{ "t": "Whatever justice requires.", "set": ["k_order", "k_w+1", "k_w_order", "j:k_r_order"], "to": "k_coss_give_j" }] }
	n["k_coss_give_w"] = { "who": "coss", "t": [
		"A witness. Not a judge. ...Then you are who I kept them for.",
		"Take them. And Ambassador: if they are read aloud in the square, I will stand beside the stele and say that the hand that carried them was mine. I am too old to be frightened of that, and too old not to do it."], "to": "k_coss_give2" }
	n["k_coss_give_j"] = { "who": "coss", "t": "Justice. Yes. I expected that word. Take them; I will not stop you. But I carried an order once for people who were very sure what was required. Forgive me if I do not stand next to certainty a second time.", "to": "k_coss_give2" }
	n["k_coss_give2"] = { "who": "sys", "set": ["m:k_m_decide"], "t": "Three seals, broken by the hand that set them. Two sheets of brass-edged paper, sixty years old, as crisp as the day they were signed. They weigh nothing. You notice that.", "to": "" }
	n["k_coss_after"] = { "branch": [["k_coss_stand", "k_coss_a1"], ["", "k_coss_a2"]] }
	n["k_coss_a1"] = { "who": "coss", "t": "The door is open. I have left it open. In sixty years I never noticed how much of this room it was holding shut.", "to": "" }
	n["k_coss_a2"] = { "who": "coss", "t": "You have what you came for. Use it better than we did.", "to": "" }
	n["k_coss_done"] = { "who": "coss", "t": "It is out of my hands, Ambassador. For the first time since I was nineteen. I had forgotten what my hands were like.", "to": "" }
	n["ek_seals"] = { "branch": [["k_order", "k_seals_open"], ["", "k_seals"]] }
	n["k_seals"] = { "who": "sys", "t": "A brass door with three seals, one above another. The wax is sixty years old and unbroken. The floor in front of it is worn, as if someone has stood here often, facing it, and gone away again.", "to": "" }
	n["k_seals_open"] = { "who": "sys", "t": "The door stands open. Behind it: one shelf, one empty case, and a stool. Somebody used to sit in there with it.", "to": "" }
	n["ek_cases"] = { "who": "sys", "t": "Brass document cases, floor to ceiling. Canal surveys, ore tallies, marriage rolls. The Concord writes everything down. The marriage rolls for the highland districts end mid-page, in the Year of the Flow. The next line is ruled and blank.", "to": "" }
	n["ek_cdesk"] = { "who": "sys", "t": "The Warden's desk. One lamp, one ledger, and a ring of keys laid exactly parallel to the edge. A second chair faces it. The second chair is dusty.", "to": "" }


	n["ek_brannoc"] = { "branch": [["k_brannoc", "k_bran_wait"], ["k_met_brannoc", "k_bran_2"], ["", "k_bran_1"]] }
	n["k_bran_1"] = { "who": "brannoc", "set": ["k_met_brannoc", "j:k_p_brannoc"], "t": "Mind the crucible, friend. ...You're the one from the sky. The whole shift's talking. What brings an ambassador to a foundry floor?", "to": "k_bran_2" }
	n["k_bran_2"] = { "who": "brannoc", "t": "Well? We've a pour at the bell.", "ch": [
		{ "t": "'We do not need help. We need a witness.'", "to": "k_bran_line" },
		{ "t": "Just looking around.", "to": "" }] }
	n["k_bran_line"] = { "who": "sys", "t": "The big hands stop moving. He looks at the door, at the foreman's back, at you. His seams have gone very bright.", "to": "k_bran_line2" }
	n["k_bran_line2"] = { "who": "brannoc", "set": ["k_brannoc", "md:k_m_who", "m:k_m_cairn"], "t": [
		"Not here.",
		"She said you'd come. I didn't think... North gate. Top corner of the city, over the west bridge. There's a cairn at the edge of the glass. After the shift bell. Come alone. Well. Bring the little lamp. She'll like the little lamp."], "to": "" }
	n["k_bran_wait"] = { "who": "brannoc", "t": "North gate. The cairn. I can't talk here.", "to": "" }
	n["ek_plan"] = { "who": "sys", "t": "A construction plan, pinned to a board: THE NORTH FOUNDRY. A footprint of forty acres, drawn across a blank plain. Survey heights are pencilled all over the blank. The heights go up and down in rows. Like roofs.", "to": "" }
	n["ek_crucible"] = { "who": "sys", "t": "The great crucible, fed by a branch of the canal. The Vey do not burn fuel. They borrow the mountain. They are very good at telling it where to go.", "to": "" }
	n["ek_bran_c"] = { "branch": [["k_invited", "k_bran_c2"], ["", "k_bran_c1"]] }
	n["k_bran_c1"] = { "who": "brannoc", "t": [
		"You came. Good. This is the cairn. I leave the bread here if I can't get further. Somebody always takes it. I've never seen who.",
		"My mother came down the hill, the year of the Flow. Washed off the ash. Told me on her last day, and told me where the tunnel was. That's all I am in this: a man who carries bread."], "to": "k_bran_c1b" }
	n["k_bran_c1b"] = { "who": "brannoc", "set": ["k_invited", "md:k_m_cairn", "m:k_m_keeper"], "t": "The Keeper's name is Asha. The tunnel mouth's in the east cliff, behind the fallen rock. They know you're coming. Dren won't like it. Dren doesn't like me, and I feed him. Go on.", "to": "" }
	n["k_bran_c2"] = { "who": "brannoc", "t": "East cliff. Behind the rock. I'll stay by the cairn a while. I like to. It's the only place I'm both things at once.", "to": "" }


	n["ek_stele"] = { "branch": [["kiln", "k_stele_done"], ["k_w>=2", "k_decide"], ["", "k_stele_read"]] }
	n["k_stele_read"] = { "who": "sys", "set": ["j:k_r_history"], "t": [
		"The history stele, freshly polished. This is where Anvil reads its past aloud, once a year, to whoever comes.",
		"'In the Year of the Flow the highland folk, warned of the mountain, chose to depart. The Concord cut the Channel of Safety and Anvil was spared. We honour those who went.'"], "to": "" }
	n["k_stele_done"] = { "who": "sys", "t": "The stele. It says what it has always said. Whether it will say it next year is not, now, up to you.", "to": "" }
	n["ek_statue"] = { "who": "sys", "t": "A founder of the Concord, in stone, robed and grave. The plinth reads: 'WE BUILT IN THE FIRE AND WERE NOT BURNED.' Every Vey child can recite it.", "to": "" }
	n["ek_canal"] = { "who": "sys", "t": "A lava canal, walled in dressed stone, flowing as slowly as honey. A brass plate: 'THE CHANNEL OF SAFETY. Cut in the Year of the Flow, by order of the Concord, that Anvil be spared.' It does not say where the flow was sent instead.", "to": "" }
	n["ek_brazier"] = { "who": "sys", "t": "The market brazier. Trays of roasted root, ore-candy, glass beads for children. A vendor presses a warm stone into your gloved hand: 'For the cold-blooded visitor.' It is meant kindly. Everything here is.", "to": "" }
	n["ek_vey_1"] = { "who": "vey", "t": "An ambassador! My daughter says you carry your own weather inside that suit. We're a hospitable people. Have you eaten? You can't, can you. I'll eat one for you.", "to": "" }
	n["ek_vey_2"] = { "who": "vey2", "t": "The North Foundry will be the making of this city. Two thousand places. My son's put his name down. Empty land, doing nothing for sixty years. About time somebody honoured it with some work.", "to": "" }
	n["ek_vey_3"] = { "who": "vey", "t": "I lay a stone at the stele every Flow Day, for the highland folk. My grandmother knew some. Good neighbours, she said. Kept to themselves. I always wondered where over the passes they ended up. Nobody ever wrote.", "to": "" }
	n["ek_vey_4"] = { "who": "vey2", "t": "You've met the Speaker? Best we've had. Honest as a plumb line. If there's a thing wrong in Anvil she'll find it and fix it and apologise for the delay.", "to": "" }
	n["ek_ngate"] = { "who": "sys", "t": "The north gate. It is not locked. Nothing in Anvil is. The road beyond runs up to the Glass Field and stops.", "to": "" }
	n["ek_house"] = { "who": "sys", "t": "A city house: black stone, warm windows, a child's chalk drawing of a canal on the step. Inside, a voice is singing over the cooking. It is a happy street.", "to": "" }
	n["ek_ibeads"] = { "who": "sys", "t": "A shelf. On it, apart from everything else in the room, a single string of clay beads. Each bead is pressed with the same mark: three rings and a bar. It has been dusted more often than anything else here.", "to": "" }
	n["ek_ibooks"] = { "who": "sys", "t": "Exercise books, in stacks. Forty children's handwriting. Ime has corrected every one in red, and at the bottom of each, the same line: 'Well done. Ask me more.'", "to": "" }
	n["ek_ibed"] = { "who": "sys", "t": "A single bed, neatly made. On the wall above it, a child's drawing: houses with nobody in them. Pell's. She kept it.", "to": "" }


	n["ek_mound"] = { "branch": [["k_w_glass", "k_mound_again"], ["", "k_mound_1"]] }
	n["k_mound_1"] = { "who": "sys", "bg": "glass_field", "t": [
		"A low swell in the black glass. You kneel. The surface is clear for a hand's depth, then dark.",
		"Under your glove, a straight line. Then a corner. Then, a little further down, the unmistakable slope of a roof."], "to": "k_mound_2" }
	n["k_mound_2"] = { "who": "quill", "set": ["k_w_glass", "k_w+1", "j:k_r_glass"], "t": [
		"Scanning. One pour. It cooled in hours, not days. No ash layer beneath it, so it did not come from the vent to the north. It came from the west, along a single line.",
		"And it stops, Ambassador. Lava does not stop at a town's last street. This did. Somebody knew exactly how much to let through."], "to": "" }
	n["k_mound_again"] = { "who": "sys", "t": "A roof, under glass. If you shade your visor you can see the next one, and the next, in rows.", "to": "" }
	n["ek_spire"] = { "who": "sys", "t": "The top of a chimney, breaking the surface like a post in a frozen lake. There is still soot inside it. Somebody's cooking fire.", "to": "" }
	n["ek_cairn"] = { "who": "sys", "t": "A small pile of clay beads and grey cloth at the edge of the glass, weighted with a stone. Some of the beads are very old. Some are this week's. There is a heel of fresh bread tucked underneath.", "to": "" }
	n["ek_marker"] = { "who": "sys", "t": "A brass survey stake with a red flag. Stamped on it: NORTH FOUNDRY, FOOTING 14. There are ninety of them, in a great rectangle. The pour is in three days.", "to": "" }
	n["ek_headgate"] = { "branch": [["k_w_gate", "k_gate_again"], ["", "k_gate_1"]] }
	n["k_gate_1"] = { "who": "sys", "t": "At the western edge of the field, where the live canal bends away toward Anvil: footings of dressed stone, half swallowed by glass. Slots for a gate. Tool marks, clean and square.", "to": "k_gate_2" }
	n["k_gate_2"] = { "who": "quill", "set": ["k_w_gate", "j:k_r_channel"], "t": "A head-gate. Built to turn a river of lava one way or the other. The mason's date is the Year of the Flow. This is the 'Channel of Safety', Ambassador. I think I see now what it kept safe.", "to": "" }
	n["k_gate_again"] = { "who": "sys", "t": "The old head-gate. Whoever shuts it sends the canal to Anvil's fountains. Whoever opens it sends it here.", "to": "" }
	n["ek_surveyor"] = { "who": "vey2", "t": "Mind the stakes! Lovely footing, this. Fused solid, flat as a table. There's the odd lump under it, old rock I expect. Two days of blasting will level those. You'll stay for the pour? It's going to be a sight.", "to": "" }
	n["k_tunnel_shut"] = { "who": "sys", "t": "A fall of rock against the east cliff. Behind it, a dark opening. The dust in front of it has been swept. Recently. Whoever lives here does not want to be found by someone who was not invited.", "to": "" }


	n["ek_dren"] = { "branch": [["kiln", "k_dren_done"], ["k_dren", "k_dren_after"], ["k_met_asha & k_met_dren", "k_dren_plan"], ["k_met_dren", "k_dren_again"], ["", "k_dren_1"]] }
	n["k_dren_1"] = { "who": "dren", "set": ["k_met_dren", "j:k_p_dren", "j:k_sp_soot"], "t": [
		"So this is the witness. Tall. Soft. In a bag. Asha's idea, not mine. I said: sixty years of watching hasn't brought one of them back, what's one more pair of eyes?",
		"The Keeper's in the hall. Through the back. Touch nothing. Count if you like. She'll make you count."], "to": "" }
	n["k_dren_again"] = { "who": "dren", "t": "The hall. Back there. Go on. I'm not the one who asked for you.", "to": "" }
	n["k_dren_plan"] = { "who": "dren", "set": ["m:k_m_dren"], "t": [
		"You've counted, then. Good. Now I'll tell you what I'm going to do, since you're collecting things to know.",
		"There's a head-gate at the west of the field. The one they used. Two nights from now I open it. Their canal comes across their foundry before they pour. Nobody in it. I'm not them. But let them see what it looks like."], "ch": [
		{ "t": "You'd be handing them their story: dangerous highlanders.", "set": ["k_dren=calm", "k_ta+1", "md:k_m_dren"], "to": "k_dren_calm" },
		{ "t": "I have to tell Asha.", "set": ["k_dren=told", "md:k_m_dren"], "to": "k_dren_told" },
		{ "t": "I'm a witness. I didn't hear that.", "set": ["k_dren=loose"], "to": "k_dren_loose" }] }
	n["k_dren_calm"] = { "who": "dren", "t": [
		"...Say that again.",
		"Sixty years they've said we chose to go. First time anyone sees a Sootwalker, he's flooding a foundry. That's the picture in the school book the year after. 'They were always dangerous. It was for the best.'",
		"...I hate that you're right. I'll hold. Two nights. Then I'll want to know what you did instead."], "to": "" }
	n["k_dren_told"] = { "who": "dren", "t": "Tell her. She knows. She's known a month. She says: 'Not while there is one of us left who would rather be remembered than avenged.' I'm the one. I'd rather both.", "to": "" }
	n["k_dren_loose"] = { "who": "dren", "t": "Hah. A witness with manners. Two nights, then.", "to": "" }
	n["k_dren_after"] = { "branch": [["k_dren==calm", "k_dren_a1"], ["", "k_dren_a2"]] }
	n["k_dren_a1"] = { "who": "dren", "t": "I'm holding. It's the hardest thing I've done and I've carried water up that tunnel for twenty years. Hurry up.", "to": "" }
	n["k_dren_a2"] = { "who": "dren", "t": "Two nights.", "to": "" }
	n["k_dren_done"] = { "who": "dren", "t": "So. That's what one more pair of eyes was worth. I'll tell you if I was wrong when I've finished finding out.", "to": "" }
	n["ek_luma"] = { "branch": [["k_luma", "k_luma_after"], ["k_met_luma", "k_luma_2"], ["", "k_luma_1"]] }
	n["k_luma_1"] = { "who": "luma", "set": ["k_met_luma", "j:k_p_luma", "m:k_m_luma"], "t": [
		"You're from OUTSIDE. Outside-outside. Past the top. Is it true there's a light up there that you don't have to feed?",
		"I drew it. Three times. Everyone tells it different. Ket says it's round. Dren says it's too bright to look at so how does Ket know. Is it round?"], "to": "k_luma_2" }
	n["k_luma_2"] = { "who": "luma", "t": "What does the sky look like?", "ch": [
		{ "t": "Describe it. Carefully. All of it.", "set": ["k_luma=told", "k_ta+1"], "to": "k_luma_told" },
		{ "t": "I'll ask Asha if you can come to the tunnel mouth tonight, when it's dark.", "if": "k_met_asha", "set": ["k_luma=sky", "k_ta+1", "md:k_m_luma"], "to": "k_luma_sky" },
		{ "t": "Ask me again later.", "to": "" }] }
	n["k_luma_told"] = { "who": "luma", "t": [
		"Brass-coloured. Here. And blue where YOU'RE from. And at night it's black with holes in it and the light comes through the holes.",
		"I'm going to draw the holes. I'm going to need more chalk."], "to": "" }
	n["k_luma_sky"] = { "who": "sys", "t": [
		"Asha says yes, after a long silence, and comes too. At the tunnel mouth, after dark, Luma stands on a rock with one bead on a string round her neck and looks up for the first time in her life.",
		"She does not say anything for so long that you think something is wrong. Then, very quietly: 'There's so MANY. Asha. There's more of them than us.'"], "to": "k_luma_sky2" }
	n["k_luma_sky2"] = { "who": "asha", "t": "Yes, little coal. There always were. I had forgotten to tell you that part.", "to": "" }
	n["k_luma_after"] = { "branch": [["k_luma==sky", "k_luma_a1"], ["", "k_luma_a2"]] }
	n["k_luma_a1"] = { "who": "luma", "t": "I drew it right this time. Everyone says it's wrong. It's not wrong. I was THERE.", "to": "" }
	n["k_luma_a2"] = { "who": "luma", "t": "Holes. With light coming through. I've used all the chalk.", "to": "" }
	n["ek_ket"] = { "branch": [["k_w_ket", "k_ket_after"], ["", "k_ket_1"]] }
	n["k_ket_1"] = { "who": "ket", "set": ["j:k_p_ket"], "t": "Sit, if that bag of yours bends. I am Ket. I walked the nine days. There are six of us left who did. I will tell it once, if you want it, and I will not tell it prettily.", "ch": [
		{ "t": "Tell me. I'll carry it.", "set": ["k_w_ket", "k_w+1", "k_ta+1", "j:k_r_removal"], "to": "k_ket_tell" },
		{ "t": "Not now, Elder.", "to": "" }] }
	n["k_ket_tell"] = { "who": "ket", "t": [
		"They came at the evening meal. For our safety, they said, and they were kind about it. That is the part I cannot forgive: they were kind. Carts for the old. A soldier carried my sister's loom-comb for her.",
		"We walked nine days to the low camps. On the third night the sky behind us went the colour of a forge. Nobody said anything. We all knew what was under it. We had left the tables laid.",
		"In the camps they washed the ash off the children. Gave them Concord names. Most went. A few of us came back up, to the tunnels, to be near. That is all. Carry it carefully. It is heavier than it sounds."], "to": "" }
	n["k_ket_after"] = { "who": "ket", "t": "I have told it. I will not tell it again. You have it now. That is two of us.", "to": "" }
	n["ek_sw"] = { "who": "sw", "t": "We don't want your food. We don't want your ship. Brannoc's bread we take, because his mother was ours. From you, the Keeper wants one thing, and she's told you what. Don't give us more than we asked. People have done that to us before.", "to": "" }
	n["ek_suns"] = { "who": "sys", "t": "Chalk drawings on the cave wall. Suns, and no two alike. They can't agree on how many points it had, or whether they were straight. Drawn by a child who has never seen one, from the accounts of people who have not seen one in sixty years.", "to": "" }
	n["ek_fire"] = { "who": "sys", "t": "A shared fire, very small. The Vey need warmth the way you need food: a cold Vey dims. Everyone here is dim. They have put the children nearest the fire.", "to": "" }
	n["ek_rjars"] = { "who": "sys", "t": "Water jars, carried a mile down the tunnel from a seep. Each is marked in ash with a family's pattern. Several patterns have only one jar. A few jars carry a pattern and nobody comes for them; they are kept filled anyway.", "to": "" }
	n["ek_rtent"] = { "who": "sys", "t": "A shelter of grey wool over a frame. Inside: a bedroll, a bead-string hung where the sleeper can see it, and a child's shoe, kept.", "to": "" }


	n["ek_asha"] = { "branch": [["kiln", "k_asha_done"], ["!k_met_asha", "k_asha_1"], ["", "k_asha_hub"]] }
	n["k_asha_1"] = { "who": "asha", "bg": "memory_hall", "set": ["k_met_asha", "j:k_p_asha", "m:k_m_witness"], "t": [
		"You came. I did not know whether your people did that. I am Asha. I keep this hall.",
		"I will say it plainly, so you do not waste your kindness. We do not need food. We do not need a ship, or a new world, or your Coalition's protection. Each of those has been offered to us before, by the people who put us here.",
		"In three days they pour a foundry over the towns. After that there is nothing to see. We need one person from outside to have seen. That is all the request. Will you look?"], "ch": [
		{ "t": "I'll look at everything you want seen.", "set": ["k_ta+1"], "to": "k_asha_hub" },
		{ "t": "And after I've looked?", "to": "k_asha_then" }] }
	n["k_asha_then"] = { "who": "asha", "t": "After is yours. I will not pretend I have no opinion. But I asked for a witness, and a witness who is told what to do with it is only a messenger. Look first.", "to": "k_asha_hub" }
	n["k_asha_hub"] = { "who": "asha", "t": "What would you see?", "ch": [
		{ "t": "The house under the glass.", "if": "!k_w_house", "to": "k_asha_house" },
		{ "t": "A child found this bead in Anvil's canal.", "if": "k_bead & !k_bead_read", "to": "k_asha_bead" },
		{ "t": "I have the Removal Order. If it's read in the square: will you stand there?", "if": "k_order & !k_asked_asha", "to": "k_asha_ask" },
		{ "t": "I've seen it. I have to decide what to do.", "if": "k_w>=2", "to": "k_asha_decide" },
		{ "t": "Nothing yet.", "to": "" }] }
	n["k_asha_house"] = { "who": "asha", "t": "There is a tunnel that ends at a door. We found it thirty years ago and we have not moved a thing. I go once a year. Come. Walk where I walk, and do not touch.", "to": "k_house_in" }
	n["k_house_in"] = { "who": "sys", "bg": "beneath_the_glass", "t": "A lava tube, then a crack, then a street. A real street, under a ceiling of black glass: doorways, a cart, a hanging sign. No one. Asha stops at the fourth door and puts her hand flat on it before she opens it.", "to": "!warp:buried,12,13.6,u" }
	n["k_asha_bead"] = { "who": "asha", "set": ["k_bead_read", "k_ta+1"], "t": [
		"...Give it here. Three rings and a bar. The weavers of the upper street. I have forty-one strings of theirs on that wall. I thought I had all of them.",
		"In the canal. In ANVIL. Then one of them lived, and came down, and washed, and kept a bead. There is someone in that city with this pattern on a shelf. Find them. Not to shame them. To tell them the rest of the string is here."], "to": "" }
	n["k_asha_ask"] = { "who": "sys", "set": ["k_asked_asha"], "t": "Asha is silent for a long time. Her hand goes to the wall behind her, without looking, and finds a string.", "to": "k_asha_ask2" }
	n["k_asha_ask2"] = { "branch": [["k_w_hall & k_w_house & k_ta>=3", "k_asha_yes"], ["", "k_asha_no"]] }
	n["k_asha_yes"] = { "who": "asha", "set": ["k_asha_yes"], "t": [
		"I asked for a witness, not a voice. I was afraid of a voice. Someone who would say it for us, loudly, and leave.",
		"But you heard the names. You stood in my sister's house and touched nothing. You asked me before you asked the square. Yes. If it is read, I will stand beside you. I have been standing behind things for sixty years."], "to": "" }
	n["k_asha_no"] = { "who": "asha", "t": [
		"No.",
		"Not because you are wrong. Because you have not finished looking, and you already want to speak. Hear the names. See the house. Then ask me again, if I still trust the asking. They are our dead. They are not read out from your mouth alone."], "to": "" }
	n["k_asha_decide"] = { "who": "asha", "set": ["m:k_m_decide"], "t": [
		"Then you have done what I asked, and I thank you. I mean that as the whole of it. If you record what you saw and go, the request is answered.",
		"If you mean to do more: the stele in their square is where that city says things aloud. I will not tell you to. I will not tell you not to. I will tell you that whatever you do there is done to us as well."], "to": "" }
	n["k_asha_done"] = { "who": "asha", "t": "You saw. Whatever else, you saw, and it is written down by someone who was not us. I have a bead to make. It is for a witness. I have never made one of those.", "to": "" }
	n["ek_wall"] = { "branch": [["k_w_hall", "k_wall_again"], ["", "k_wall_1"]] }
	n["k_wall_1"] = { "who": "sys", "t": "The back wall of the tunnel is not rock. It is beads. Thousands of strings of clay beads, floor to roof, wall to wall, each string a different length.", "to": "k_wall_2" }
	n["k_wall_2"] = { "who": "asha", "t": "One string, one person. One bead, one thing worth keeping about them. Four thousand one hundred and twelve. I can say them, in the order we lost them. It takes most of a day. Nobody has ever asked me to.", "ch": [
		{ "t": "Say them. I'll stay for all of it.", "set": ["k_w_hall", "k_w+1", "k_ta+1", "j:k_r_beads"], "to": "k_wall_names" },
		{ "t": "Tell me how many, and I'll record it.", "set": ["k_w_hall", "k_w+1", "j:k_r_beads"], "to": "k_wall_count" },
		{ "t": "Not yet.", "to": "" }] }
	n["k_wall_names"] = { "who": "sys", "bg": "memory_hall", "t": [
		"She says them. Each one with her hand on its string. A name; then a bead: 'kept goats', 'could not sing and did', 'afraid of the dark; we left a lamp'. Then the next.",
		"Somewhere past the two-thousandth you stop being able to hold them and they hold you instead. The refuge has gone silent behind you. They have all come to the door of the hall to hear it said to a stranger.",
		"When she finishes it is another day. Your suit has recorded every word. So, you find, have you."], "to": "k_wall_names2" }
	n["k_wall_names2"] = { "who": "quill", "t": "Four thousand one hundred and twelve. I have them. I will have them when everyone in this room is a bead. That is the one useful thing about being what I am.", "to": "" }
	n["k_wall_count"] = { "who": "asha", "t": "Four thousand one hundred and twelve. Write it down. ...It is a number, to you. I understand. It was a number to them as well. That is how it was possible.", "to": "" }
	n["k_wall_again"] = { "who": "sys", "t": "Four thousand one hundred and twelve strings. Near the door there is a peg with no string on it, and a small pile of unmarked beads beneath, waiting.", "to": "" }
	n["ek_mtable"] = { "who": "sys", "t": "A low stone table. Wet clay, a reed stylus, a lamp. Asha makes the beads here. There is a half-made one on the cloth, with no mark on it yet. She is still deciding what to keep about someone.", "to": "" }


	n["ek_btable"] = { "branch": [["k_w_house", "k_btable_again"], ["", "k_btable_1"]] }
	n["k_btable_1"] = { "who": "sys", "t": [
		"A table, laid for a meal. Four plates. Four cups. Bread, gone to stone. A lamp that burned until it had nothing left. Four stools, one pushed back, as if someone stood up quickly.",
		"Everything is under a fine grey dust. Nothing has been packed. Nothing has been taken. The ceiling is a sheet of black glass."], "to": "k_btable_2" }
	n["k_btable_2"] = { "who": "asha", "set": ["k_w_house", "k_w+1", "j:k_r_house"], "t": "My sister's house. She was a weaver. That is her loom. She would not have left it for a mountain. She left it for a soldier who said 'only for a few days', and carried her comb for her. Look as long as you need. Then we go, and we touch nothing.", "to": "" }
	n["k_btable_again"] = { "who": "sys", "t": "Four plates. One stool pushed back. People who choose to leave do not leave in the middle of a meal.", "to": "" }
	n["ek_asha_b"] = { "who": "asha", "t": "Look as long as you need. I come once a year and stand where you are standing. I have never stayed long enough. I do not think there is a long enough.", "to": "" }
	n["ek_bloom"] = { "who": "sys", "t": "A loom, with the cloth half woven. The pattern is three rings and a bar, over and over, and it stops in the middle of a ring. The shuttle is still in the shed.", "to": "" }
	n["ek_btoy"] = { "who": "sys", "t": "A wooden animal on wheels, with a pull-string. It has been left in the middle of the floor, the way a toy is left by a child who has been told to come NOW and expects to be back.", "to": "" }
	n["ek_bshelf"] = { "who": "sys", "t": "Shelves of books and household things. On the end of one shelf, four bead-strings, hung ready: the family's own, begun but short. Nobody was meant to finish them for decades.", "to": "" }
	n["ek_bglass"] = { "who": "sys", "t": "Where the window was, there is glass: black, a hand thick, fused to the frame. On the sill, in the dust, the print of a small hand. From before.", "to": "" }


	n["k_decide"] = { "who": "sys", "t": "The stele. The square. Anvil going about its evening, cheerful, unhurried, innocent of what is in your pack. Whatever you do next, a city and a cave both live with it.", "ch": [
		{ "t": "Record it, give Asha her copy, and go. That was the request.", "to": "k_o_witness" },
		{ "t": "Read the Removal Order aloud. Here. Now.", "if": "k_order", "to": "k_o_read" },
		{ "t": "Carry it to the Assembly on Earth. Let the Coalition judge.", "to": "k_o_assembly" },
		{ "t": "Offer the survivors passage off Kiln.", "if": "k_met_asha", "to": "k_o_exodus" },
		{ "t": "Give Halane her year. Say nothing.", "if": "k_offer", "to": "k_o_year" },
		{ "t": "Not yet.", "to": "" }] }
	n["k_o_witness"] = { "who": "quill", "t": "For the record, Ambassador: this is exactly what was asked, and nothing more. The foundry will be poured in three days. I'm not arguing. I'm making sure you've said it to yourself.", "ch": [
		{ "t": "Yes. A witness, as asked.", "set": ["kiln=sealed"], "to": "k_o_witness2" },
		{ "t": "Let me think again.", "to": "k_decide" }] }
	n["k_o_witness2"] = { "who": "asha", "bg": "memory_hall", "t": "You looked. You wrote it down. You asked nothing of us and you took nothing. That is what I asked for and I did not believe I would get it. Go well, witness.", "to": "k_end" }
	n["k_o_read"] = { "branch": [["k_asha_yes", "k_o_read_with"], ["", "k_o_read_warn"]] }
	n["k_o_read_warn"] = { "who": "quill", "t": "Ambassador. Asha has not agreed to this. If you read it, four hundred people who are hidden will stop being hidden, tonight, and not by their own choice. I'll say it once.", "ch": [
		{ "t": "Read it anyway. The truth doesn't need permission.", "set": ["kiln=alone"], "to": "k_o_alone" },
		{ "t": "You're right. Not without her.", "to": "k_decide" }] }
	n["k_o_alone"] = { "who": "sys", "bg": "the_reading", "t": [
		"You read it. Your voice, through a suit speaker, in a square full of people who have been kind to you. 'That the matter be closed and no claim remain.'",
		"First they are silent. Then someone shouts that it is a forgery. Then someone shouts: then where ARE they? And a surveyor, pale-seamed, says: there's a swept place by the east cliff."], "to": "k_end" }
	n["k_o_read_with"] = { "who": "sys", "bg": "the_reading", "t": [
		"Asha walks into Anvil. An old woman in grey wool, ash rings on her skin, through a city that taught its children she had gone over the passes. The square goes quiet street by street as she crosses it.",
		"She stands at the stele. You read. Two sheets. 'Emptied, for their safety.' Then: 'that the matter be closed and no claim remain.' Then she begins to say names."], "to": "k_o_read_b" }
	n["k_o_read_b"] = { "branch": [["k_coss_stand", "k_o_n_coss"], ["k_ime==teach", "k_o_n_ime"], ["", "k_o_hard"]] }
	n["k_o_n_coss"] = { "who": "sys", "bg": "the_reading", "set": ["kiln=names"], "t": "Somebody shouts 'forgery'. And a very old man in ceremonial mail walks out of the records office with a ring of keys in his hand, and stands beside the stele, and says: 'No. I carried it. I was nineteen. The hand was mine.'", "to": "k_o_n_ime2" }
	n["k_o_n_ime2"] = { "branch": [["k_ime==teach", "k_o_n_both"], ["", "k_o_names"]] }
	n["k_o_n_both"] = { "who": "ime", "bg": "the_reading", "t": "And I taught it. Twenty years. 'Chose.' To your children, and to you when you were children. My grandmother came down that hill. Her beads are on my shelf. I am saying 'us' in front of all of you. Us.", "to": "k_o_names" }
	n["k_o_n_ime"] = { "who": "sys", "bg": "the_reading", "set": ["kiln=names"], "t": "Somebody shouts 'forgery'. And the schoolteacher steps up on the plinth where forty children can see her, holding a string of clay beads over her head, and says: 'No. I taught you the stele. My grandmother came down that hill. It is true.'", "to": "k_o_names" }
	n["k_o_names"] = { "who": "sys", "bg": "the_reading", "t": "After that nobody shouts. Asha is still saying names. It takes her until morning. Nobody leaves. Near dawn Speaker Halane comes down from the Hall, alone, and stands at the back with everyone else.", "to": "k_end" }
	n["k_o_hard"] = { "who": "sys", "bg": "the_reading", "set": ["kiln=reading"], "t": [
		"Somebody shouts 'forgery'. Nobody of Anvil's own answers. It is an alien and a stranger in ash against sixty years of stone, and the seals could be anyone's.",
		"But she keeps saying names. And somewhere past the hundredth, an old Vey at the edge of the crowd says, quite quietly, 'I knew her,' and sits down on the ground. It is not enough to hold a city. It is enough to split one."], "to": "k_end" }
	n["k_o_assembly"] = { "who": "quill", "t": "Nineteen days there. Deliberation. Nineteen back. The foundry pours in three. Whatever the Assembly decides, it will decide about a place that no longer has anything to show. And Kiln will have been judged by people it never met.", "ch": [
		{ "t": "It's too large for one person. Send it.", "set": ["kiln=assembly"], "to": "k_o_assembly2" },
		{ "t": "Let me think again.", "to": "k_decide" }] }
	n["k_o_assembly2"] = { "who": "asha", "bg": "memory_hall", "t": "Your elders. Far away. Who will send a paper about us to the people who sent a paper about us. ...You saw. I asked only that. What your people do with your eyes is not mine to forbid. I had hoped it would stay with eyes.", "to": "k_end" }
	n["k_o_exodus"] = { "who": "asha", "bg": "memory_hall", "t": [
		"A ship. A new place. Somewhere with a sky the children can stand under.",
		"Do you hear what you are offering? They moved us once, kindly, for our safety. If you carry the last of us off this world, the Removal is finished, and it is you who finished it. ...But I am old, and I do not get to choose for Luma. Ask them. Not me."], "ch": [
		{ "t": "Ask them. Anyone who wants to go, may.", "set": ["kiln=exodus"], "to": "k_o_exodus2" },
		{ "t": "You're right. I withdraw it.", "set": ["k_ta+1"], "to": "k_decide" }] }
	n["k_o_exodus2"] = { "who": "sys", "bg": "memory_hall", "t": "They argue all night, by the small fire. In the morning a little more than half have packed what they have, which is not much. Dren stays. Ket stays: 'I walked nine days once.' Asha stays, with the wall. Luma goes, holding her one bead.", "to": "k_end" }
	n["k_o_year"] = { "who": "quill", "t": "You'd be trusting the word of a Speaker who learned an hour ago that her own stele lies. She may be exactly the person to mend it. Or she may find, in a year, that there was never a good day to say it. We won't be here to see which.", "ch": [
		{ "t": "It's her city. Give her the year.", "set": ["kiln=year"], "to": "k_o_year2" },
		{ "t": "Let me think again.", "to": "k_decide" }] }
	n["k_o_year2"] = { "who": "halane", "t": "Thank you. The pour is stopped as of this hour. I will go north myself, tomorrow, with bread, and I will not take a guard. If they will not see me, I will go the next day. I have a year. I intend to need less.", "to": "k_end" }
	n["k_end"] = { "who": "sys", "t": "You file the record. All of it: the glass, the house, the names, the paper. Whatever else happens on Kiln, it now exists somewhere that cannot be poured over.", "to": "!end:kiln" }
	return n



static func ending(s: Dictionary) -> Dictionary:
	var o := str(s.get("kiln", "sealed"))
	var c: Array = []
	var title := ""
	var scene := "glass_field"
	var dren_loose: bool = str(s.get("k_dren", "")) == "loose"
	match o:
		"names":
			title = "The Names"
			scene = "the_names"
			c = [
				["sys", "The pour does not happen. Nobody orders it stopped. The foundry crews simply do not come to work, and then they come to the Glass Field instead, with chisels.", "glass_field"],
				["sys", "It takes a year. Four thousand one hundred and twelve names, cut into the glass and lit from below by a branch of the canal that was once used for something else. Asha checks every spelling.", scene],
				["sys", "The stele in the square is not torn down. A second one is set beside it, the same height. Children are taught both, and asked which they believe, and why. Tutor Ime wrote the lesson.", scene],
				["halane", "I was the Speaker who was told. I had wanted to be the one who did the telling. I find it matters less than I thought which of us it was. Come back, Ambassador. Come and read them.", scene],
			]
		"reading":
			title = "The Reading"
			c = [
				["sys", "Anvil splits down the middle of streets and families. Half the city walks north with bread. The other half says 'forgery' a little louder each week, because the alternative is their grandparents.", "the_reading"],
				["sys", "The pour is halted 'pending inquiry'. The survivors are found, because they were always going to be found. Some are taken in. Some are spat at. Asha walks through both with the same face.", scene],
				["sys", "It is not peace and it is not a memorial. It is a city that can no longer not know. Whether that is better depends on who you ask, and you will not be there to ask them.", scene],
			]
		"alone":
			title = "Read From Your Mouth Alone"
			scene = "sealed"
			c = [
				["sys", "They find the tunnel before midnight. Not a mob; Anvil is not that kind of city. Constables, with lamps, and blankets, and a wagon. 'For your safety.' Asha hears the words from the mouth of the tunnel and laughs, once.", "glass_field"],
				["sys", "The survivors are brought down to the city, fed, housed, and looked at. The inquiry finds the Order 'of uncertain provenance'. The foundry pour is delayed a season, then proceeds on a smaller footing.", scene],
				["asha", "I asked you to look. You looked, and then you spoke for us, and now we are in their houses again, being cared for. You meant it well. So did they. Write that down too, witness. Write all of it.", scene],
			]
		"year":
			title = "A Year"
			c = [
				["sys", "The pour is stopped: 'a fault in the footing'. The next morning the Speaker of the Concord walks north alone, carrying a sack of bread, and stands at a swept place by the east cliff until someone comes out.", scene],
				["sys", "It is Dren who comes out. Nobody records what is said. She is back the next day. And the next.", scene],
				["sys", "You do not know how it ends. Nobody does yet. You have given a city's conscience to one person and a calendar, and flown away. In a year there will be a second stele in the square, or there will not.", scene],
			]
		"assembly":
			title = "Referred"
			scene = "sealed"
			c = [
				["sys", "The foundry is poured on schedule, with speeches. Halane cuts the ribbon and lays the yearly wreath the same week. She does not know there is anything under either.", scene],
				["sys", "Fifty-one days later a Coalition finding arrives at Anvil's relay: censure, a suspension of exchange, a demand for inquiry. The Concord reads it with astonishment, then with anger. Judged, by strangers, on the word of one visitor, about a field of glass.", scene],
				["sys", "The inquiry is held. There is nothing left to inspect. The survivors are still in the tunnels, a little deeper now, under forty acres of brass.", scene],
			]
		"exodus":
			title = "The Second Removal"
			scene = "kiln_arrival"
			c = [
				["sys", "A Service transport comes in nineteen days. Two hundred and thirty Sootwalkers walk out of the east cliff in daylight, in front of a city that had been told they were gone, and board it. Nobody stops them. Nobody knows what to say.", "glass_field"],
				["sys", "They will have a sky. The children's seams are already brighter. Luma stands at a viewport the whole first day and has to be carried to bed.", scene],
				["sys", "Behind them the foundry is poured. There is no one left on Kiln whose home it was, except an old woman, an old man, and an angry young one, and a wall of beads. The highland folk have, at last, chosen to depart.", "sealed"],
			]
		_:
			title = "Witnessed"
			scene = "sealed"
			c = [
				["sys", "Three days later the foundation is poured. Forty acres of brass and stone over the towns. There are speeches. Speaker Halane is proud, and has no reason not to be.", scene],
				["sys", "Asha has her copy of the record: the scan, the house, the names in a stranger's hand. She puts it in the hall, on the low table, under the lamp. It is the first thing in that room that was not made by them.", "memory_hall"],
				["sys", "Somebody leaves a small pile of beads at the foundry fence. Somebody always will. You did what you were asked. You are discovering how much that is, and how little.", scene],
			]
	if dren_loose and o != "names" and o != "reading":
		c.append(["sys", "Two nights after you leave, the old head-gate is opened. The canal crosses the North Foundry's footings and takes the scaffolds with it. Nobody is hurt. By morning every school in the Concord has a new word for the highland folk, and it is not 'departed'.", "sealed"])
	if str(s.get("k_luma", "")) == "sky":
		c.append(["sys", "On the cave wall in the refuge there is a new drawing, the biggest yet: a black sky, full of holes, with the light coming through. Underneath, in a six-year-old's ash letters: MORE OF THEM THAN US.", "glass_field"])
	c.append(["quill", "Course laid in. I have not put this one under 'answered'. I've put it under 'seen', which is a folder I opened on this world. I expect to need it again.", "space_transit"])
	var lines := []
	lines.append("Kiln: " + title)
	lines.append("Witnessed: %d of 5" % clampi(int(s.get("k_w", 0)), 0, 5))
	lines.append("The Removal Order: " + ("in your hands" if s.get("k_order", false) else "still sealed"))
	lines.append("Dren: " + ("opened the gate" if dren_loose and o != "names" and o != "reading" else { "calm": "held", "told": "held, for Asha" }.get(str(s.get("k_dren", "")), "left by the fire" if s.get("k_met_dren", false) else "never met")))
	lines.append("Ime: " + { "teach": "changing the map", "told": "told, and silent" }.get(str(s.get("k_ime", "")), "still teaching 'chose'"))
	return { "cards": c, "lines": lines, "head": "KILN", "title": title, "scene": scene }
