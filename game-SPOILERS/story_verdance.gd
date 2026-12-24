extends RefCounted









static func missions() -> Dictionary:
	return {
		"vd_m_arrive": { "title": "Camp Fern", "text": "The Service asks for a ruling under the Open Worlds Convention: are the Lumen of Verdance people? The station director, Dr Ansah, is in the comms hut at the north end of camp." },
		"vd_m_evidence": { "steps": ["vd_e_garden", "vd_e_lang", "vd_ev>=3", "vd_arch"], "title": "What would count", "text": "Look for yourself. The lab (Okafor and six years of recordings), the quarters (Dr Lindholm), the mess (Bao). East of camp: the observation hide by the ringed garden, the platform tree, a heap of stones at the foot of a great tree, and whatever is in the roots to the north-east. Surveyor Thane is camped across the stream, south of the landing pad. He is waiting for you." },
		"vd_m_rule": { "done": "verdance", "title": "The ruling", "text": "When you are ready, tell Surveyor Thane, in the blue tent south of the landing pad. Once it is sealed it is final, for both the Coalition and the Meridian." },
	}

static func journal() -> Dictionary:
	return {
		"vd_w_verdance": { "cat": "Worlds", "world": "Verdance", "title": "Verdance", "text": "Jungle from pole to pole. Trees like towers, warm mist, flowers that glow at dusk. No cities, no roads, no fires. In six years nobody has claimed the place had people. Nobody has quite managed to say it hasn't." },
		"vd_sp_lumen": { "cat": "Species", "world": "Verdance", "title": "The Lumen", "text": "Tree-dwellers about eighty centimetres tall, moss-furred, amber-eyed, with a patch of light on the chest and the tail-tip that pulses in patterns. No clothes, no buildings, no tools anyone has seen. They tend gardens. They return to certain places. They do things that look very like teaching, joking and mourning. Looks like." },
		"vd_r_convention": { "cat": "Records", "world": "Verdance", "title": "The Open Worlds Convention", "text": "Signed by the Coalition and the Varr Meridian. Article 9: where a world's inhabitants are not persons, its resources are open to any signatory. The finding is made by an accredited ambassador, binds both sides, and is final when sealed. Earth helped write it. It seemed a good idea at the time." },
		"vd_r_camp": { "cat": "Records", "world": "Verdance", "title": "Camp Fern", "text": "A Coalition field station: four scientists, six years, one troop of about forty Lumen. Thirty-one light patterns catalogued. One garden mapped. One director who will not write the word 'people' until it can be defended line by line." },
		"vd_r_patterns": { "cat": "Records", "world": "Verdance", "title": "The light patterns", "text": "From recordings nobody prompted: the Lumen have a pattern for the one who brings fruit, used when Bao is nowhere in sight; a pattern that means 'not here'; and a pattern for one of their own, last used of the living two years ago, still used at the heap of stones." },
		"vd_r_garden": { "cat": "Records", "world": "Verdance", "title": "The ringed garden", "text": "Glowing flowers planted in concentric rings, the soil pressed smooth around each stem. Replanted after every storm, in the same rings. Bowerbirds build; termites farm. A garden is not proof. It is a very good question." },
		"vd_r_cairn": { "cat": "Records", "world": "Verdance", "title": "The heap of stones", "text": "River stones at the foot of a great tree, with flowers laid on top, wilted ones underneath and fresh ones above. There's no river within two kilometres.", "more": [["vd_e_carry", "The stones match the stream bed. They were carried here by hand, one a season, for two years."]] },
		"vd_a_arch": { "cat": "Artifacts", "world": "Verdance", "title": "The arch in the roots", "text": "A curve of dark glass, spiral-carved, almost swallowed by a tree far older than Camp Fern. The same dark glass as your fragment. The rings of the Lumen garden turn the same way as the spiral, and number the same." },
		"vd_p_ansah": { "cat": "People", "world": "Verdance", "title": "Dr Efua Ansah", "text": "Station director. Rigorous, tired, fair. Will not say 'people' without proof, and is frightened of what a careless 'yes' would cost them: 'A ruling that falls on appeal is worse than no ruling. It teaches the Meridian how to win the next one.'" },
		"vd_p_lindholm": { "cat": "People", "world": "Verdance", "title": "Dr Jonas Lindholm", "text": "Sunburnt, bearded, a twist of vine round one wrist. Certain the Lumen are people, and says so to anybody who sits down. He talks to one of them with a torch.", "more": [["vd_t_lind", "He taught that one three of the patterns, with tape for a prize, and calls it conversation."]] },
		"vd_p_okafor": { "cat": "People", "world": "Verdance", "title": "Ngozi Okafor", "text": "Technician. Six years of untouched recordings, time-stamped, nobody in frame. Just wants the data to be clean. 'I don't know if they're people. I know which of my files I'd swear to.'" },
		"vd_p_bao": { "cat": "People", "world": "Verdance", "title": "Bao Linh", "text": "Camp cook and medic. Has left fruit on the mess windowsill for four years, against regulations. 'They don't beg. They knock. Then they wait to be asked. I never taught them that. I wouldn't know how.'" },
		"vd_p_thane": { "cat": "People", "world": "Varr Meridian", "title": "Surveyor Thane", "text": "The Meridian's surveyor on Verdance. Courteous, sceptical, patient. Holds a harvest concession that needs one signature. 'I would rather be told no for a good reason than yes for a bad one. A bad yes gets appealed. Then I have the forest anyway, in five years, with interest.'" },
	}

static func hint(s: Dictionary) -> String:
	if not s.get("vd_met_ansah", false):
		return "The director is in the comms hut: the small one under the dish, at the north end of camp. I'd hear what she thinks would count as proof before we go looking for any."
	if not s.get("vd_e_garden", false):
		return "East of camp there's a path into the trees, and a hide by a garden nobody will admit is a garden. I'd sit in it. Quietly. I am told I hum. I'll stop."
	if not s.get("vd_e_lang", false):
		return "Technician Okafor has six years of recordings in the lab, and a screen full of lights. If there is grammar in it, that would count with anyone."
	if int(s.get("vd_ev", 0)) < 3:
		return "We have some of it. There is a heap of stones east of the garden, a platform up the ladder tree, and the troop itself. The cook says: sit down. Tall things that stand are hunting."
	if not s.get("vd_arch", false):
		return "North-east, past the garden, the roots have grown over something that is not a root. My sensors would like a closer look. So, I think, would you."
	if not s.get("verdance", ""):
		return "I think we know as much as three days allows. Surveyor Thane is in the blue tent, south of the landing pad. Whatever you rule, rule it on something that will still be standing after he has leaned on it."
	return "It's sealed. The ship is waiting."

static func nodes() -> Dictionary:
	var n := { }

	n["vd_go"] = { "who": "quill", "t": "Verdance. Nine days. This one isn't from a world, Ambassador. It's from the Service. 'A ruling is required under Article 9: are the inhabitants persons?' That's the whole message. I have read shorter death sentences. Not many.", "ch": [
		{ "t": "Set the course.", "to": "vd_go2" },
		{ "t": "Let me think.", "to": "" }] }
	n["vd_go2"] = { "who": "sys", "bg": "space_transit", "set": ["loc=verdance", "j:vd_w_verdance", "j:vd_r_convention", "m:vd_m_arrive"], "t": "Nine days. You read the Open Worlds Convention twice. Earth helped write it. Article 9 is one sentence long, and at the end of it there is a line for a signature. It is the same size as any other line.", "to": "vd_go3" }
	n["vd_go3"] = { "who": "sys", "bg": "verdance_arrival", "t": [
		"Verdance. Green to every horizon, under mist. You come down through it onto a clearing the size of a courtyard: three white modules on stilts, a dish, a square of decking.",
		"Somebody below is waving both arms. Further off, at the tree line, something that is not somebody, or is, sits very still and watches you land."], "to": "vd_go4" }
	n["vd_go4"] = { "who": "quill", "t": [
		"Camp Fern. Four people, six years. And across the stream to the south, a blue tent: the Meridian's surveyor. If you rule that nobody lives here, he may start cutting.",
		"I'd like it noted that I have an opinion already, and that I formed it in four seconds from one glance out of the canopy. I mention it because that is exactly the problem."], "to": "vd_go5" }
	n["vd_go5"] = { "branch": [["earth==withdraw", "vd_go5_w"], ["", ""]] }
	n["vd_go5_w"] = { "who": "quill", "t": "And yes, the Service that asked for this ruling has since been closed. I looked it up. Article 9 doesn't say who has to want it. It only says that an ambassador signs. You're an ambassador.", "to": "" }
	n["vd_hatch"] = { "who": "sys", "t": "The boarding hatch. Warm wet air, dripping, a hundred kinds of small noise. Under it all, at the edge of seeing, slow pulses of light in the leaves.", "ch": [
		{ "t": "Step outside.", "to": "!warp:fern,30,41.3,u" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["vd_helm"] = { "who": "quill", "t": "There's a ruling outstanding, Ambassador, and a surveyor counting days. We don't leave before it's made. I'd rather we didn't leave straight after, either.", "to": "" }
	n["vd_starmap"] = { "who": "sys", "t": "Verdance on the map: green, unbroken. The Service has marked it with the sign for 'unclaimed'. Somebody will have to change that sign, one way or the other.", "to": "" }
	n["vd_comms"] = { "who": "sys", "t": "The long-range set. A note from Director Okonkwo, sixteen days old: 'We wrote Article 9 before we had met anyone it might apply to. I'm sorry it falls to you. Rule as if you'll have to explain it to them.'", "to": "" }
	n["vd_qs"] = { "branch": [["", "evd_quill"]] }
	n["evd_quill"] = { "who": "quill", "t": "Whispering, Ambassador. Something with good ears is two branches up, and I'd like to be thought well of.", "ch": [
		{ "t": "Where should I look next?", "to": "_hint" },
		{ "t": "What do you make of it?", "to": "vd_q_think" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["vd_q_think"] = { "branch": [["verdance", "vd_q_t5"], ["vd_arch & h_gard", "vd_q_t4"], ["vd_arch", "vd_q_t4b"], ["vd_e_lang", "vd_q_t3"], ["vd_met_ansah", "vd_q_t2"], ["", "vd_q_t1"]] }
	n["vd_q_t1"] = { "who": "quill", "t": "I make it a forest with eyes in it. That's all I'll say until we've looked properly.", "to": "" }
	n["vd_q_t2"] = { "who": "quill", "t": "Four scientists, and not one of them disagrees about what the Lumen do. They disagree about what they're allowed to call it. I've some sympathy. I was a 'unit' for my first year.", "to": "" }
	n["vd_q_t3"] = { "who": "quill", "t": "They have a way of saying someone isn't here. I've thought about that all afternoon. You can't point at an absence. You have to carry the person about in your head to notice the gap.", "to": "" }
	n["vd_q_t4"] = { "who": "quill", "t": "So the gardeners were here too. And if they taught the Lumen to garden: does that make it less theirs? Somebody taught you to read, Ambassador. Nobody thinks your letters are forgeries.", "to": "" }
	n["vd_q_t4b"] = { "who": "quill", "t": "So the makers of the glass were here too. And if they taught the Lumen to garden: does that make it less theirs? Somebody taught you to read, Ambassador. Nobody thinks your letters are forgeries.", "to": "" }
	n["vd_q_t5"] = { "who": "quill", "t": "It's sealed. I've read it back four times. It is still the same size as any other line.", "to": "" }


	n["evd_ansah"] = { "branch": [["verdance", "vd_an_done"], ["vd_met_ansah", "vd_an_hub"], ["", "vd_an_1"]] }
	n["vd_an_1"] = { "who": "ansah", "set": ["vd_met_ansah", "j:vd_p_ansah", "j:vd_r_camp", "j:vd_sp_lumen", "md:vd_m_arrive", "m:vd_m_evidence"], "t": [
		"Ambassador. Efua Ansah; I direct this station. Sit, if you can find the chair. You'll want my answer, so here it is: I don't know.",
		"Six years. I have watched them garden, and teach, and sit by their dead. I have also watched bowerbirds build, and elephants stand over bones. I won't write 'people' on a hunch. Not because I doubt them.",
		"Because the surveyor will appeal anything soft, and a ruling that falls on appeal is worse than none. It teaches the Meridian how to win the next one. So: find me something that will stand."], "to": "vd_an_hub" }
	n["vd_an_hub"] = { "who": "ansah", "t": "Yes?", "ch": [
		{ "t": "What would count, for you?", "if": "!vd_an_count", "set": ["vd_an_count", "vd_ansah+1"], "to": "vd_an_count" },
		{ "t": "Tell me about your staff.", "if": "!vd_an_staff", "set": ["vd_an_staff"], "to": "vd_an_staff" },
		{ "t": "Dr Lindholm has been prompting them. With a torch.", "if": "vd_t_lind & !vd_an_told", "set": ["vd_an_told", "vd_ansah+1"], "to": "vd_an_told" },
		{ "t": "Okafor's recordings. They have a way to say 'not here'.", "if": "vd_e_lang & !vd_an_lang", "set": ["vd_an_lang", "vd_ansah+1"], "to": "vd_an_lang" },
		{ "t": "If I can't be sure, would you back a stay?", "if": "!vd_stay_ok", "to": "vd_an_stay" },
		{ "t": "I'll keep looking.", "to": "" }] }
	n["vd_an_count"] = { "who": "ansah", "t": [
		"Thank you for asking that before asking what I believe. Three things, any of them: talk about what isn't in front of them. Teaching that is more than copying. Care for the dead that feeds nobody.",
		"And all of it unprompted. Nobody of ours in the frame, nothing offered, nothing taught. If we put it there ourselves, it tells us about us."], "to": "" }
	n["vd_an_staff"] = { "who": "ansah", "t": "Okafor: the best record-keeper I've had, in the lab. Bao: feeds them, against my written instruction, in the mess; I've stopped writing. Jonas Lindholm, in quarters: brilliant, certain, and no longer careful. Certainty is how good people ruin good cases.", "to": "" }
	n["vd_an_told"] = { "who": "ansah", "t": [
		"...Ah. I wondered about the bracelet. Thank you for bringing it to me and not to the surveyor.",
		"Then nothing from his sessions goes near the ruling. Not one frame. I'd rather stand in front of Thane with three clean things than thirty of Jonas's."], "to": "" }
	n["vd_an_lang"] = { "who": "ansah", "t": "Absent reference. From the untouched files? ...Let me see the time-stamps. Yes. Yes, that will stand. Six years, and it was sitting in the archive waiting for somebody to ask it the right way round.", "to": "" }
	n["vd_an_stay"] = { "branch": [["vd_ansah>=2", "vd_an_stay_yes"], ["", "vd_an_stay_no"]] }
	n["vd_an_stay_yes"] = { "who": "ansah", "set": ["vd_stay_ok"], "t": "A stay isn't in the Convention. But a director's finding of 'serious unresolved indication' is, in the annexes; I've never dared invoke it alone. With an ambassador beside me who has been careful? Yes. I'd sign that. Ten years.", "to": "" }
	n["vd_an_stay_no"] = { "who": "ansah", "t": "I'd have to put my name beside yours on it, Ambassador, in front of a Meridian surveyor. I don't know yet how careful you are. Ask me again when I do.", "to": "" }
	n["vd_an_done"] = { "branch": [["verdance==cleared", "vd_an_d_c"], ["", "vd_an_d_ok"]] }
	n["vd_an_d_c"] = { "who": "ansah", "t": "We have ninety days to strike camp. I shall spend them recording. Somebody should be able to say, afterwards, exactly what was here.", "to": "" }
	n["vd_an_d_ok"] = { "who": "ansah", "t": "I've written the word, Ambassador. In the station log, in ink. It looked odd for about a minute.", "to": "" }
	n["evd_msg"] = { "who": "sys", "t": "A red light blinks over the console. NEW MESSAGE, three days old: 'OUTREACH SERVICE TO CAMP FERN. AMBASSADOR EN ROUTE. THE MERIDIAN HAS FILED. RULING DUE WITHIN THREE DAYS OF ARRIVAL.' Nobody has had the heart to switch the light off.", "to": "" }
	n["evd_chart"] = { "who": "sys", "t": "A star chart. Verdance is circled. Beside it, in Ansah's hand, a list of worlds headed 'Article 9 findings to date'. There are eleven. Every one says 'not persons'. Nobody ever went back to check.", "to": "" }
	n["evd_cot"] = { "who": "sys", "t": "A cot beside the console, slept in. The director has been sleeping next to the message light.", "to": "" }


	n["evd_okafor"] = { "branch": [["verdance", "vd_ok_done"], ["vd_met_okafor", "vd_ok_hub"], ["", "vd_ok_1"]] }
	n["vd_ok_1"] = { "who": "okafor", "set": ["vd_met_okafor", "j:vd_p_okafor"], "t": [
		"Ngozi Okafor. Recordings, sensors, anything with a time-stamp. Mind the mugs; one of them is an experiment.",
		"You'll get four opinions in this camp. I haven't got one. I've got six years of files with nobody of ours in frame and nothing on offer. Thirty-one light patterns. I'd swear to every one. I just can't read them."], "to": "vd_ok_hub" }
	n["vd_ok_hub"] = { "who": "okafor", "t": "What do you need?", "ch": [
		{ "t": "Let's try to read them. Together.", "if": "!vd_e_lang", "to": "vd_lang_1" },
		{ "t": "You read them. Tell me what you find.", "if": "!vd_e_lang", "to": "vd_lang_skip" },
		{ "t": "The heap of stones. What do you know about it?", "if": "!vd_ok_stone", "set": ["vd_ok_stone"], "to": "vd_ok_stone" },
		{ "t": "I won't take a stone. Can you scan it where it lies?", "if": "vd_cairn & !vd_stone & !vd_e_carry", "to": "vd_ok_scan" },
		{ "t": "Here's the stone.", "if": "vd_stone & !vd_e_carry", "to": "vd_ok_gave" },
		{ "t": "Carry on.", "to": "" }] }
	n["vd_lang_1"] = { "who": "okafor", "t": "Right. Big screen. I've pulled every clip where one pattern turns up in two different situations. If it means something, the situation changes and the meaning doesn't.", "to": "!mini:lumen>vd_lang_after" }
	n["vd_lang_skip"] = { "who": "sys", "t": "Okafor works through the night with the big screen and a cold mug. You wake in a chair to find her standing very still in front of three clips, playing them over and over.", "to": "vd_lang_done" }
	n["vd_lang_after"] = { "branch": [["mg_lumen>=2", "vd_lang_good"], ["", "vd_lang_done"]] }
	n["vd_lang_good"] = { "who": "okafor", "t": "You saw it before I did. Six years I've had these files.", "to": "vd_lang_done" }
	n["vd_lang_done"] = { "who": "okafor", "set": ["vd_e_lang", "vd_ev+1", "j:vd_r_patterns"], "t": [
		"So. A pattern for Bao, used at the window when Bao is across camp. A pattern for 'not here'. And one for one of their own: used two years ago of someone alive, and since then only at the stones, with 'not here' after it.",
		"They're talking about someone who's gone. In files nobody touched. I don't have opinions, Ambassador. I think I've just got one."], "to": "" }
	n["vd_ok_stone"] = { "who": "okafor", "t": "River stones. Under a tree. No river for two kilometres. If I could date one and match it to the stream bed, that's physical proof they carried them. Clean, hard data. I'd need a stone. Just one, off the top.", "to": "" }
	n["vd_ok_scan"] = { "who": "okafor", "set": ["vd_e_carry", "vd_ev+1"], "t": [
		"...In place. It's a day's work to haul the scanner out there, and I'll be eaten alive. Fine. You're right. If it is what it looks like, I don't want to be the one who took a piece of it.",
		"Done, and matched: stream bed, two kilometres east, one stone a season for two years. Carried by hand. Nothing moved, nothing missing."], "to": "" }
	n["vd_ok_gave"] = { "who": "okafor", "set": ["vd_e_carry", "vd_ev+1"], "t": "Matched. Stream bed, two kilometres east. Carried by hand, one a season. That's clean. ...It's also the top stone, isn't it. The newest one. I asked for it. I didn't think about which one I was asking for.", "to": "" }
	n["vd_ok_done"] = { "who": "okafor", "t": "I've backed everything up three times and sent a copy to the Service. Whatever anybody says later, the files say what they say.", "to": "" }
	n["evd_screen"] = { "who": "sys", "t": "A wall screen: a grid of blinking lights, row on row. Each row is one Lumen, one evening. Looked at for long enough, it stops being data and becomes a crowd of people all talking at once in the next room.", "to": "" }
	n["evd_fridge"] = { "who": "sys", "t": "Sample fridges: leaves, soil, flowers, each bagged and numbered. One shelf holds seeds from the ringed garden. They are sorted by colour. Nobody at Camp Fern sorted them.", "to": "" }
	n["evd_notes"] = { "who": "sys", "t": "The lab table: field notebooks and one mug, shared. Two hands in the margins. One writes 'Subject 008 observed at ring 3.' The other has crossed out '008' every time and written 'Grey'.", "to": "" }


	n["evd_lindholm"] = { "branch": [["verdance", "vd_li_done"], ["vd_met_lind", "vd_li_hub"], ["", "vd_li_1"]] }
	n["vd_li_1"] = { "who": "lindholm", "set": ["vd_met_lind", "j:vd_p_lindholm"], "t": [
		"Jonas Lindholm. You're the one who decides. Good. Then I'll save you three days: they're people. I have known it since my second month. Efua knows it too; she just won't say it.",
		"I talk to one of them. Bright. With a torch. It answers. And it made me this. Look: vine, knotted, by hand. You don't get a bracelet from an animal."], "to": "vd_li_hub" }
	n["vd_li_hub"] = { "who": "lindholm", "t": "Ask me anything. I've got recordings of all of it.", "ch": [
		{ "t": "How did the talking start?", "if": "!vd_t_lind", "to": "vd_li_how" },
		{ "t": "That isn't a conversation. You wrote both halves.", "if": "vd_t_lind & !vd_li_faced", "set": ["vd_li_faced"], "to": "vd_li_faced" },
		{ "t": "Why 'Grey'? The others have numbers.", "if": "!vd_li_grey", "set": ["vd_li_grey"], "to": "vd_li_grey" },
		{ "t": "Later.", "to": "" }] }
	n["vd_li_how"] = { "who": "lindholm", "set": ["vd_t_lind"], "t": [
		"I flashed a pattern at Bright. One of theirs: long, short, long. Bright flashed it back. So I gave it tape, a strip of blue tape, every time it got one right. It learned three in a week!",
		"Then one morning the bracelet was on my hammock. A gift. You see? Exchange. Reciprocity. It's all on file. Use it."], "to": "" }
	n["vd_li_faced"] = { "who": "lindholm", "t": "...It ANSWERED me. I didn't imagine that.", "ch": [
		{ "t": "It did. And Thane will say you trained it. He'll be right.", "to": "vd_li_right" },
		{ "t": "I believe you. It still can't go in the ruling.", "to": "vd_li_right" }] }
	n["vd_li_right"] = { "who": "lindholm", "set": ["vd_lind_clean"], "t": [
		"...Tape. I paid it in tape. God. If a student brought me that I'd fail them.",
		"I was so sure, I stopped checking how I was sure. Pull my sessions. All of them. I'd rather lose my best year's work than hand that surveyor the knife. But the bracelet I never asked for. Nobody paid for that."], "to": "" }
	n["vd_li_grey"] = { "who": "lindholm", "t": "Because 008 is not a name, and that one has a face. The old one. The rest watch it. When it moves, they move. Efua says naming them prejudges the question. I say numbering them does.", "to": "" }
	n["vd_li_done"] = { "branch": [["verdance==cleared", "vd_li_d_c"], ["", "vd_li_d_ok"]] }
	n["vd_li_d_c"] = { "who": "lindholm", "t": "I'm not leaving. They can strike the camp round me. Somebody has to be standing there when the cutters come, even if all he does is stand.", "to": "" }
	n["vd_li_d_ok"] = { "who": "lindholm", "t": "I've started again, from nothing. Hands in my pockets. No torch. It is the hardest science I've ever done. Bright sits and watches me not talk.", "to": "" }
	n["evd_photos"] = { "who": "sys", "t": "A wall of photographs: nine light-patterns, each one a Lumen's own, like a signature. Eight are numbered. On the ninth the number has been crossed out, and written over, in capitals: LUMEN GREY.", "to": "" }
	n["evd_lockers"] = { "who": "sys", "t": "Four lockers. On the shelf beside them, a jar: bottle caps, a lens, a pen, a strip of blue tape. A label in Okafor's hand: 'RETURNED BY SUBJECTS. Do not ask me how they knew whose.'", "to": "" }


	n["evd_bao"] = { "branch": [["verdance", "vd_ba_done"], ["vd_met_bao", "vd_ba_hub"], ["", "vd_ba_1"]] }
	n["vd_ba_1"] = { "who": "bao", "set": ["vd_met_bao", "j:vd_p_bao"], "t": [
		"Sit. Eat. You've come nine days to decide something on an empty stomach, and that's how bad decisions get made. I'm Bao. I cook, I stitch, I mind my own business. Mostly.",
		"Four years I've put fruit on that sill. Against the rules. They come at dusk. They don't beg. They knock. Then they wait to be asked. I never taught them that. I wouldn't know how."], "to": "vd_ba_hub" }
	n["vd_ba_hub"] = { "who": "bao", "set": ["vd_t_bao"], "t": "More? There's always more.", "ch": [
		{ "t": "How do I get near them?", "if": "!vd_ba_tip", "set": ["vd_ba_tip"], "to": "vd_ba_tip" },
		{ "t": "Do you think they're people?", "if": "!vd_ba_think", "set": ["vd_ba_think"], "to": "vd_ba_think" },
		{ "t": "May I take some fruit, to bring them close?", "if": "!vd_fruit", "to": "vd_ba_fruit" },
		{ "t": "Thank you, Bao.", "to": "" }] }
	n["vd_ba_tip"] = { "who": "bao", "t": "Sit down. On the ground. Tall things that stand up are hunting; everything in this forest knows that. And don't stare. Look at your hands. Let them look at you. It's only manners.", "to": "" }
	n["vd_ba_think"] = { "who": "bao", "t": "I think when my husband died, one of them left a flower on that sill. I hadn't told anybody here. I was only quieter. Efua says that isn't data. She's right. I've stopped needing it to be.", "to": "" }
	n["vd_ba_fruit"] = { "who": "bao", "t": "Take it. But I'll tell you what I told Jonas: feed a thing and you'll learn what it does for food. You won't learn what it does.", "ch": [
		{ "t": "Take a piece of fruit.", "set": ["vd_fruit"], "to": "vd_ba_took" },
		{ "t": "Leave the bowl.", "to": "" }] }
	n["vd_ba_took"] = { "who": "sys", "t": "You choose one that's only a little bruised. Bao turns the bowl round, so that the gap doesn't show, and nods at the forest.", "to": "" }
	n["vd_ba_done"] = { "branch": [["verdance==cleared", "vd_ba_d_c"], ["", "vd_ba_d_ok"]] }
	n["vd_ba_d_c"] = { "who": "bao", "t": "I'm still putting it out. Every dusk till they make me stop. I don't know what else to say to them. I only ever had the one word, and it was fruit.", "to": "" }
	n["vd_ba_d_ok"] = { "who": "bao", "t": "Eat. You look like someone who's signed something. It takes it out of you. There was a knock at the sill last night. I said come in. First time I've said it out loud.", "to": "" }
	n["evd_sill"] = { "who": "sys", "t": "A bowl of fruit on the windowsill. In the dust beside it, small handprints: long fingers, a thumb. Pairs of them, side by side, the way you'd rest your hands while you waited.", "to": "" }
	n["evd_stove"] = { "who": "sys", "t": "Bao's stove. Pinned above it, a list in four hands: 'DO NOT FEED THE SUBJECTS (Ansah).' 'Define feed (Lindholm).' 'Define subjects (Bao).' 'Please stop writing on the regulations (Okafor).'", "to": "" }


	n["evd_station"] = { "who": "sys", "t": "A weather and sample post. One of its cups has been filled with small red berries. The instruments record rainfall, humidity, and, as of this morning, a gift.", "to": "" }
	n["evd_petal"] = { "who": "sys", "t": "A solar collector shaped like an opening flower. The camp has six. The Lumen have planted a ring of real ones round the base of this one. Nobody has decided what to call that.", "to": "" }
	n["evd_store"] = { "who": "sys", "t": "The store module. Crates under a tarp: six years of supplies, a year of them unopened. Stencilled on every crate: CAMP FERN (TEMPORARY).", "to": "" }


	n["evd_thane"] = { "branch": [["verdance", "vd_th_done"], ["vd_met_thane", "vd_th_hub"], ["", "vd_th_1"]] }
	n["vd_th_1"] = { "who": "thane", "set": ["vd_met_thane", "j:vd_p_thane", "j:sp_varr"], "t": [
		"Ambassador. Thane, Surveyor to the Meridian. I've a kettle on. You'll have been told I am waiting to cut down a forest. That is accurate. I'd add that I have waited four months, politely.",
		"I am not a factor. I measure things. I have measured this troop: no tools, no fire, no shelter, thirty-odd signals. I've seen as much from a clever flock. If I'm wrong, show me. I mean that."], "to": "vd_th_s" }
	n["vd_th_s"] = { "branch": [["gala_done", "vd_th_gala"], ["", "vd_th_hub"]] }
	n["vd_th_gala"] = { "who": "thane", "t": "I've read Factor Vesh's report from Gala. It is short, and rather pained. So I'll say this plainly: I haven't hidden a rule from you. There is only the one, and you've read it.", "to": "vd_th_hub" }
	n["vd_th_hub"] = { "who": "thane", "t": "Tea? It's a local leaf. I asked the cook which one wouldn't kill me.", "ch": [
		{ "t": "What would change your mind?", "if": "!vd_th_mind", "set": ["vd_th_mind"], "to": "vd_th_mind" },
		{ "t": "What does the Meridian want here?", "if": "!vd_th_want", "set": ["vd_th_want"], "to": "vd_th_want" },
		{ "t": "I'm ready to rule.", "if": "vd_met_ansah", "to": "vd_gate" },
		{ "t": "Not yet, Surveyor.", "to": "" }] }
	n["vd_th_mind"] = { "who": "thane", "t": "Something nobody put there. Not the Swede's torch games; I've watched those through a glass, and I could get the same from a bird and a bag of seed. Give me one thing they do for no reward, about something that isn't in front of them.", "to": "" }
	n["vd_th_want"] = { "who": "thane", "t": "The sap of the great trees. It holds light. Four worlds would pay for it. The harvest takes the canopy, plot by plot; I shan't pretend it doesn't. If nobody lives here, that's forestry. If somebody does, it's something else, and I want no part of it.", "to": "" }
	n["vd_th_done"] = { "branch": [["verdance==cleared", "vd_th_d_c"], ["vd_shaky", "vd_th_d_sh"], ["", "vd_th_d_ok"]] }
	n["vd_th_d_c"] = { "who": "thane", "t": "The cutters arrive in ninety days. I've asked to be reassigned before then. I measure things, Ambassador. I'd rather not measure that.", "to": "" }
	n["vd_th_d_sh"] = { "who": "thane", "t": "I have to file the appeal. You know I do; the ground you gave me won't bear weight, and my factors can read. Use the five years. Find the thing nobody put there. I'd honestly prefer to lose.", "to": "" }
	n["vd_th_d_ok"] = { "who": "thane", "t": "I've struck the concession from my own ledger, in my own hand. I am told that isn't done. I measured wrong for four months. The least I can do is write the correction legibly.", "to": "" }
	n["evd_plots"] = { "who": "sys", "t": "A map table: the jungle divided into twelve numbered plots. The troop's whole range, garden, stones and all, falls inside plot seven. A small brass weight sits on seven. It is the first to be cut.", "to": "" }
	n["evd_deed"] = { "who": "sys", "t": "On the folding desk: the concession, in two scripts. Every line is filled in but one. Above the empty line it says: 'FINDING OF THE ACCREDITED AMBASSADOR'. The pen has been laid ready beside it, parallel to the edge.", "to": "" }
	n["evd_cases"] = { "who": "sys", "t": "Sample cases under glass: leaves, bark, seeds, a vial of sap that glows faintly. And, kept apart on its own square of cloth, a single wilted flower. The tag says: 'Left on my camp stool. Origin unknown. T.'", "to": "" }


	n["evd_window"] = { "branch": [["vd_hide_done", "vd_hi_again"], ["", "vd_hi_1"]] }
	n["vd_hi_1"] = { "who": "sys", "bg": "the_garden", "set": ["vd_e_garden", "vd_ev+1", "j:vd_r_garden"], "t": [
		"Through the slit: a clearing. Flowers in rings, glowing as the light goes, the soil pressed smooth round every stem. Nothing in a forest grows in rings.",
		"Small long-tailed shapes are moving among them. One stops at a stem that storm-rain has knocked flat, stands it up, and presses the soil round it with both hands. Then it moves to the next."], "ch": [
		{ "t": "Stay in the hide. Keep still. Watch.", "set": ["vd_hide_done", "vd_tl+1"], "to": "vd_hi_wait" },
		{ "t": "Go out to them, slowly.", "set": ["vd_hide_done"], "to": "vd_hi_out" }] }
	n["vd_hi_wait"] = { "who": "sys", "bg": "the_lesson", "set": ["vd_e_lesson", "vd_ev+1"], "t": [
		"An hour. Your legs go numb. Then an old one, silver at the muzzle, leads a small one to an empty place in the third ring, and sets a seedling in its hands.",
		"The small one presses the soil. Too hard; the stem bends. The old one does not do it for it. It lifts the small hands away, waits, and lets it try again. Three times. The third time, it holds.",
		"You find you have put a hand over your own mouth."], "to": "vd_hi_wait2" }
	n["vd_hi_wait2"] = { "who": "quill", "t": "It didn't correct the stem. It corrected the pupil. I've logged the whole of it, time-stamped. Nobody of ours in frame. Nothing offered. Dr Ansah will want to sit down.", "to": "" }
	n["vd_hi_out"] = { "who": "sys", "bg": "the_garden", "t": "You step out, slowly. Every light in the clearing goes dark at once. When your eyes adjust, the garden is empty. The flattened stems have been left where they lay. You have the rings, and nothing else, and it will be the same tomorrow.", "to": "" }
	n["vd_hi_again"] = { "who": "sys", "t": "The slit window. The rings glow in the clearing. Whoever tends them is not there just now, or is, and is better at keeping still than you are.", "to": "" }
	n["evd_hidebook"] = { "who": "sys", "t": "The hide's logbook. Six years of entries in four hands. The first page says: 'Day 1. Ring structure probably natural.' Someone has gone back, much later, and added a single question mark. Then, later still, a second.", "to": "" }


	n["evd_bright"] = { "branch": [["vd_bright", "vd_br_again"], ["", "vd_br_1"]] }
	n["vd_br_1"] = { "who": "sys", "bg": "first_sight", "t": "One of them is on the path ahead of you. Young, vivid, sitting up on its haunches. Its chest-light goes: long, short, long. It waits. It is, unmistakably, waiting for you to do something.", "ch": [
		{ "t": "Sit down on the ground. Look at your hands.", "set": ["vd_bright", "vd_tl+1"], "to": "vd_br_sit" },
		{ "t": "Flash your hand-lamp back: long, short, long.", "set": ["vd_bright"], "to": "vd_br_flash" },
		{ "t": "Hold out the fruit.", "if": "vd_fruit", "set": ["vd_bright", "vd_lured"], "to": "vd_br_fruit" }] }
	n["vd_br_sit"] = { "who": "sys", "t": "You sit. You look at your hands. After a while there is a small weight against your boot. It is examining the laces. It unties one, considers the principle, and ties it again. Not the way you tie it. Better.", "to": "" }
	n["vd_br_flash"] = { "who": "sys", "t": "It answers at once: long, short, long. Then it looks at your pockets. Then at your lamp. Then, with what you would swear is disappointment, at you. It has met this game before, and it knows what the game pays.", "to": "" }
	n["vd_br_fruit"] = { "who": "sys", "t": "It comes straight to you, takes the fruit, and is gone up a trunk before you've breathed out. You've learned that a Lumen likes fruit. Bao could have told you that. Bao did.", "to": "" }
	n["vd_br_again"] = { "who": "sys", "t": "The bright one. It follows you along the branches for a while, keeping level, the way you might walk a guest to the gate.", "to": "" }
	n["evd_infant"] = { "branch": [["vd_infant", "vd_in_again"], ["", "vd_in_1"]] }
	n["vd_in_1"] = { "who": "sys", "t": "An adult with an infant on its back. The infant has seen itself in your visor and is climbing down to investigate, tail-light blinking fast. The adult's light gives one short, sharp pulse.", "ch": [
		{ "t": "Keep perfectly still.", "set": ["vd_infant", "vd_tl+1"], "to": "vd_in_still" },
		{ "t": "Reach out a hand to it.", "set": ["vd_infant"], "to": "vd_in_reach" }] }
	n["vd_in_still"] = { "who": "sys", "t": "The infant stops, looks back, and is told something you can't read. Then it comes on, slowly now, and touches the visor with one finger. Behind it the adult has not moved. It let it. It was deciding about you, and it has decided.", "to": "" }
	n["vd_in_reach"] = { "who": "sys", "t": "The adult is between you before your hand is half-way. It doesn't threaten. It simply stands there, exactly as large as it is, until you lower your arm. Then it gathers the infant and goes. You'd have done the same.", "to": "" }
	n["vd_in_again"] = { "who": "sys", "t": "The infant, riding high, blinks its tail-light at you as they pass. The adult's light answers it: one soft pulse. You're fairly sure that one was 'yes, I see it too'.", "to": "" }
	n["evd_other"] = { "who": "sys", "t": "A Lumen on a low branch, turning something over in its hands: a seed-pod. It splits it, eats half, and wedges the other half in a fork of the tree. For later, or for somebody.", "to": "" }
	n["evd_other2"] = { "who": "sys", "t": "Two of them, side by side, lights pulsing in turn. One finishes. The other's whole body shakes, silently, for some time. You have just watched a joke. You'll never be able to prove it.", "to": "" }
	n["evd_grey"] = { "branch": [["vd_e_gift", "vd_gr_again"], ["vd_tl>=3", "vd_gr_gift"], ["", "vd_gr_1"]] }
	n["vd_gr_1"] = { "who": "sys", "t": "The old one. Silver at the muzzle, one ear scarred, its light steady and dim. It looks at you for exactly as long as it wants to. Then it goes back to what it was doing. You have been noted. That's all, for now.", "to": "" }
	n["vd_gr_gift"] = { "who": "sys", "bg": "recognised", "set": ["vd_e_gift", "vd_ev+1"], "t": [
		"The old one comes down to you. Not quickly. It sits, close, and looks at your hands; so you look at its hands. Long fingers. Soil under the nails. A gardener's.",
		"It takes your wrist, turns your palm up, and sets something in it: a seed, faintly amber. Then it closes your fingers over it, one at a time, and presses, the way you'd press soil round a stem.",
		"Nobody asked it to. Nothing was offered. Quill's lamp, beside you, has gone very dim. It's recording. It's trying not to be in the way."], "to": "" }
	n["vd_gr_again"] = { "who": "sys", "t": "The old one looks at your closed hand, and then at you, and its light pulses once. You don't have that pattern in the catalogue. You think you know it anyway.", "to": "" }


	n["evd_cairn"] = { "branch": [["vd_e_vigil", "vd_ca_after"], ["vd_cairn & vd_stone", "vd_ca_gap"], ["vd_cairn", "vd_ca_dusk"], ["", "vd_ca_1"]] }
	n["vd_ca_1"] = { "who": "sys", "set": ["vd_cairn", "j:vd_r_cairn"], "t": "At the foot of a great tree: a small heap of smooth river stones, and on top, flowers. Wilted ones underneath. Fresh ones above. The newest stone is still dark from being carried in a wet hand.", "ch": [
		{ "t": "Take the top stone, for Okafor to date.", "if": "vd_ok_stone", "set": ["vd_stone"], "to": "vd_ca_take" },
		{ "t": "Pick a flower. Lay it with the others.", "set": ["vd_tl+1"], "to": "vd_ca_flower" },
		{ "t": "Touch nothing.", "to": "" }] }
	n["vd_ca_take"] = { "who": "sys", "t": "It's lighter than you expected. Where it lay there is a paler, stone-shaped place. All round you, in the leaves, the small lights go out, one after another, like a street when somebody has died.", "to": "" }
	n["vd_ca_flower"] = { "who": "sys", "t": "You find one growing nearby and lay it on the heap. It looks wrong; you've put it down like a visitor. Above you, something shifts on a branch, comes down a little way, and stays.", "to": "" }
	n["vd_ca_dusk"] = { "who": "sys", "t": "The heap of stones. The light is going.", "ch": [
		{ "t": "Sit down, a little way off, and wait for dusk.", "to": "vd_ca_vigil" },
		{ "t": "Leave them to it.", "to": "" }] }
	n["vd_ca_vigil"] = { "who": "sys", "bg": "the_vigil", "set": ["vd_e_vigil", "vd_ev+1"], "t": [
		"They come down at dusk. Seven, nine, a dozen. They sit in a ring round the stones. Nobody eats. Nobody grooms. One lays a fresh flower.",
		"Then their lights begin: slow, all together, the same pattern over and over. You know it from Okafor's screen, or you will. It is somebody's. And after it, each time: the one that means 'not here'."], "to": "" }
	n["vd_ca_gap"] = { "who": "sys", "t": "The heap of stones, and the pale place on top where one was. You wait until full dark. Nobody comes down. In the morning the gap has been filled with a flower, laid very exactly, and the troop has moved its sleeping-trees further off.", "to": "" }
	n["vd_ca_after"] = { "who": "sys", "t": "The stones. One more than there were, you think. You didn't see who brought it.", "to": "" }


	n["evd_scope"] = { "who": "sys", "t": "A telescope, trained on a fork in a tree across the gap: a woven platform of leaves, and round its rim, a row of small bright things. A bottle cap. A lens. Blue tape. Sorted, left to right, from dull to shining.", "to": "" }
	n["evd_fieldnotes"] = { "branch": [["vd_t_lind", "vd_fn_again"], ["", "vd_fn_1"]] }
	n["vd_fn_1"] = { "who": "sys", "set": ["vd_t_lind"], "t": "Lindholm's field notes, open on the table. 'Session 14: B. reproduces pattern 3 for tape reward, 9 of 10 trials!' 'Session 20: B. now initiates pattern 3 on seeing the torch.' 'Session 31: CONVERSATION.' The handwriting gets larger as it goes.", "to": "" }
	n["vd_fn_again"] = { "who": "sys", "t": "Lindholm's field notes. Thirty-one sessions, a torch, a roll of blue tape. He has written the word 'conversation' and underlined it twice.", "to": "" }
	n["evd_hammock"] = { "who": "sys", "t": "A hammock chair, high in the canopy. On its arm, pressed flat and dry, a ring of small flowers. Whoever sits here to watch has, at some point, been watched back, and left something.", "to": "" }
	n["evd_nest"] = { "who": "sys", "t": "A sleeping platform woven in a low fork, soft with leaves. Round its edge small objects have been arranged: a shell, a red seed, a bottle cap, a pen. The pen is Dr Lindholm's. It has been put with the best things.", "to": "" }


	n["evd_arch"] = { "branch": [["vd_arch", "vd_ar_again"], ["!vd_e_garden", "vd_ar_pre"], ["", "vd_ar_1"]] }
	n["vd_ar_pre"] = { "who": "sys", "t": [
		"The roots here have grown over something that is not a root. A curve of dark glass, taller than you, spiral-carved, half swallowed by a tree that was old before Camp Fern's grandparents were born.",
		"You count the spiral's turns: nine, all winding the same way. Somebody wanted that number remembered."], "to": "vd_ar_pre2" }
	n["vd_ar_pre2"] = { "who": "quill", "t": "The same dark glass as your fragment. I'd like to come back to this once we know the Lumen better. I suspect it will mean more then.", "to": "" }
	n["vd_ar_1"] = { "who": "sys", "set": ["vd_arch", "j:vd_a_arch"], "t": [
		"The roots here have grown over something that is not a root. A curve of dark glass, taller than you, spiral-carved, half swallowed by a tree that was old before Camp Fern's grandparents were born.",
		"You know the spiral. You count its turns: nine. You think of the garden, glowing in its clearing, and count again from memory. Nine rings. Turning the same way."], "to": "vd_ar_2" }
	n["vd_ar_2"] = { "branch": [["h_gard & src_open", "vd_ar_gard"], ["h_gard", "vd_ar_gard2"], ["", "vd_ar_plain"]] }
	n["vd_ar_gard2"] = { "who": "quill", "t": [
		"'The gardeners.' That's what the Choir called them. I thought it was a figure of speech. Ambassador, I think it was a job description.",
		"They left Halcyon a song. Here they left a garden, and somebody to keep it. Or they found somebody already keeping one, and stopped to admire it. I can't tell which. I don't think it changes what the Lumen are."], "to": "" }
	n["vd_ar_gard"] = { "who": "quill", "t": [
		"'The gardeners.' That's what the Choir called them. I thought it was a figure of speech. Ambassador, I think it was a job description.",
		"They left Sedge a machine and Halcyon a song. Here they left a garden, and somebody to keep it. Or they found somebody already keeping one, and stopped to admire it. I can't tell which. I don't think it changes what the Lumen are."], "to": "" }
	n["vd_ar_plain"] = { "who": "quill", "t": [
		"The same makers as the glass on Earth. They were here. And the Lumen plant in their pattern, nine rings, every season, long after whoever drew it went quiet.",
		"Either someone taught them, or someone copied them. I can't tell which. I don't think it changes what the Lumen are. Whoever taught you to read, Ambassador, your letters are still yours."], "to": "" }
	n["vd_ar_again"] = { "who": "sys", "t": "The arch in the roots. Nine turns. On the moss at its foot, where no one from Camp Fern has ever walked, someone has pressed the soil smooth round a single glowing flower.", "to": "" }
	n["evd_stream"] = { "who": "sys", "t": "A little cascade over black rock. On a flat stone at the edge, a row of river pebbles has been set out to dry. Chosen ones: all smooth, all nearly the same size.", "to": "" }


	n["vd_gate"] = { "who": "quill", "t": "Once it's sealed, Ambassador, it is final for both sides. If there is anywhere you haven't sat, anyone you haven't asked, or anything you took that you'd rather had been left, see to it first.", "ch": [
		{ "t": "I'm ready.", "to": "vd_ru_1" },
		{ "t": "Not yet.", "to": "" }] }
	n["vd_ru_1"] = { "who": "sys", "set": ["md:vd_m_evidence", "m:vd_m_rule"], "t": [
		"They all come. Ansah, upright in the folding chair. Okafor with a drive in her fist. Lindholm, who can't sit. Bao, who has brought tea for the surveyor without being asked.",
		"Thane lays the concession on the desk, squares it, and sets the pen beside the empty line."], "to": "vd_ru_2" }
	n["vd_ru_2"] = { "who": "thane", "t": "Ambassador. Under Article 9 of the Open Worlds Convention: are the inhabitants of Verdance persons?", "ch": [
		{ "t": "They are people.", "to": "vd_ru_yes" },
		{ "t": "I can't be sure. I find a serious unresolved indication.", "last": "vd_stay_ok", "to": "vd_ru_stay" },
		{ "t": "On the evidence, I can't find that they are.", "to": "vd_ru_no" }] }
	n["vd_ru_yes"] = { "who": "thane", "t": "Then I must ask what any appeal will ask. On what ground, principally?", "ch": [
		{ "t": "They speak of the absent. Untouched recordings.", "if": "vd_e_lang", "last": true, "to": "vd_ru_clean" },
		{ "t": "They teach. I watched an old one correct a pupil.", "if": "vd_e_lesson", "last": true, "to": "vd_ru_clean" },
		{ "t": "They mourn. Carried stones; a vigil at dusk.", "if": "vd_e_vigil", "last": true, "to": "vd_ru_clean" },
		{ "t": "Dr Lindholm's conversations with one of them.", "if": "vd_t_lind & !vd_lind_clean", "last": true, "to": "vd_ru_taint_l" },
		{ "t": "They knock at the mess window, and wait to be asked.", "if": "vd_t_bao", "last": true, "to": "vd_ru_taint_b" },
		{ "t": "I've seen them. I know what I saw.", "last": true, "to": "vd_ru_hunch" }] }
	n["vd_ru_clean"] = { "branch": [["vd_ev>=3", "vd_ru_solid"], ["", "vd_ru_thin"]] }
	n["vd_ru_solid"] = { "who": "thane", "set": ["verdance=recognised"], "t": [
		"Unprompted. Unrewarded. Recorded, and corroborated by two things more. ...Yes. I've looked for the gap in that for the length of this sentence, and I can't find one.",
		"I measured for four months and found a flock. You looked for three days and found a people. I should like to know what I was doing wrong. I suspect I was standing up."], "to": "vd_ru_seal" }
	n["vd_ru_thin"] = { "who": "thane", "set": ["verdance=recognised", "vd_shaky"], "t": "A good ground. One good ground. Ambassador, I believe you; but my factors will say one observation is an anecdote, and the Convention lets them say it. I shall have to file. You have until the appeal is heard. Find it some company.", "to": "vd_ru_seal" }
	n["vd_ru_taint_l"] = { "who": "thane", "set": ["verdance=recognised", "vd_shaky"], "t": [
		"The torch sessions. Thirty-one of them, each paid for in blue tape. I've watched them through a glass, Ambassador. I could get as much from a bird and a bag of seed.",
		"You've signed, so it stands; for now. But I must file an appeal, and on that ground I'll win it. I take no pleasure in telling you so."], "to": "vd_ru_seal" }
	n["vd_ru_taint_b"] = { "who": "thane", "set": ["verdance=recognised", "vd_shaky"], "t": "Four years of fruit on a sill. They come where the food is, and they've learned which noise opens the window. I'm sorry. So does my cat. It stands, since you've signed. I must file an appeal; and on that ground it won't stand long.", "to": "vd_ru_seal" }
	n["vd_ru_hunch"] = { "who": "thane", "set": ["verdance=recognised", "vd_shaky"], "t": "I believe that you believe it. So did I, about several things, before I measured them. You've signed; it stands. The appeal will take perhaps five years. I'd use them, Ambassador. 'I know what I saw' has never yet survived a tribunal.", "to": "vd_ru_seal" }
	n["vd_ru_stay"] = { "branch": [["vd_stay_ok", "vd_ru_stay_yes"], ["", "vd_ru_stay_no"]] }
	n["vd_ru_stay_yes"] = { "who": "ansah", "set": ["verdance=stay"], "t": [
		"And the station director concurs, under Annex C: serious unresolved indication of personhood. Ten years' stay of all concessions. I've the form here. I filled it in last night, in case the ambassador turned out to be careful.",
		"Surveyor: you may appeal a finding. You may not appeal a doubt jointly certified. I checked."], "to": "vd_ru_stay2" }
	n["vd_ru_stay2"] = { "who": "thane", "t": "...Annex C. Nobody reads the annexes. Ten years. Very well. I shall tell my factors the forest will keep; it's been keeping for some time. And, Director: if in ten years you still aren't sure, I think that will be an answer too.", "to": "vd_ru_seal" }
	n["vd_ru_stay_no"] = { "who": "thane", "t": "The Convention has no such finding, Ambassador. Not from you alone. I am sorry. It asks a question with two answers, and it was written by your people as much as mine. Persons, or not?", "ch": [
		{ "t": "They are people.", "to": "vd_ru_yes" },
		{ "t": "On the evidence, I can't find that they are.", "to": "vd_ru_no" }] }
	n["vd_ru_no"] = { "who": "sys", "t": "Nobody in the tent moves. Bao sets the teapot down very carefully, as if it were the only thing in the room that might break.", "ch": [
		{ "t": "Sign it.", "set": ["verdance=cleared"], "to": "vd_ru_no2" },
		{ "t": "Wait. Ask me the question again.", "to": "vd_ru_2" }] }
	n["vd_ru_no2"] = { "who": "thane", "t": "Then the finding is: not persons. The concession is open. ...I'll say one thing, off the record, since there is about to be no record but this. I had hoped you would find something. I looked. I don't think I knew how.", "to": "vd_ru_seal" }
	n["vd_ru_seal"] = { "who": "sys", "t": "You sign. It is the same size as any other line.", "to": "!end:verdance" }
	return n



static func ending(s: Dictionary) -> Dictionary:
	var o := str(s.get("verdance", "cleared"))
	var c: Array = []
	var title := ""
	var scene := "recognised"
	if o == "recognised" and not s.get("vd_shaky", false):
		title = "Recognised"
		c = [
			["sys", "The sign on the star charts is changed. Verdance: inhabited. It takes a clerk on Earth four seconds. It took the Lumen rather longer.", "verdance_arrival"],
			["sys", "Camp Fern stays, by invitation, though nobody is sure yet how the invitation was given. Dr Ansah sits on a log most evenings with the old silver one. Each looks at the other's hands.", scene],
			["sys", "Okafor's catalogue stands at thirty-four patterns. The newest was not recorded from the Lumen. It is one they made up, and use only when Ansah walks into the clearing. She's stopped pretending it isn't her name.", scene],
		]
	elif o == "recognised":
		title = "Recognised, Under Appeal"
		c = [
			["sys", "The sign on the star charts is changed. Verdance: inhabited (finding under appeal). The Meridian's cutters stay in orbit. They don't leave.", "verdance_arrival"],
			["sys", "Camp Fern has five years, perhaps, to find what you couldn't: something nobody put there. Ansah has taken away every torch on the station. Okafor has gone back to the first file and started again.", "the_garden"],
			["quill", "You said the right word, Ambassador. I don't think you'd finished earning it. That's not the same as being wrong. But it's the difference the tribunal will be looking for.", "the_garden"],
		]
	elif o == "stay":
		title = "Ten Years"
		scene = "the_garden"
		c = [
			["sys", "The sign on the star charts is not changed. A second sign is added beside it: one that nobody had used before, and that the clerks have to look up. 'Undetermined. Do not disturb.'", "verdance_arrival"],
			["sys", "The blue tent comes down. Thane leaves his sample cases with Okafor, 'on loan', and one wilted flower on its square of cloth, which he takes with him.", scene],
			["sys", "Ten years. The garden is replanted after every storm, in the same nine rings. Nobody at Camp Fern has said the word yet. Nobody has cut anything, either. Bao says that's a start, and that most things are.", scene],
		]
	else:
		title = "Cleared"
		scene = "cleared"
		c = [
			["sys", "Camp Fern is struck in ninety days. The modules lift out one at a time. On the last evening there is a knock at a windowsill with no window behind it.", "verdance_arrival"],
			["sys", "A year later, plot seven is a grid of red earth and blue flags. One tree has been left standing: the surveyors' rule, for a datum. At its foot there is a small heap of river stones. It has grown by a good many.", scene],
			["quill", "Eleven findings before this one, Ambassador, all 'not persons'. Nobody went back to check. I have added a note to the twelfth. It says that somebody should.", scene],
		]
	if s.get("vd_e_gift", false):
		c.append(["sys", "In your pocket, with the fragment: a seed that glows faintly amber. You've no soil aboard. You find you keep closing your hand over it anyway, one finger at a time.", "space_transit"])
	if s.get("vd_stone", false) and o != "cleared":
		c.append(["sys", "Okafor carried the stone back herself and set it on the heap. The troop watched her do it. It was a season before they came down to that tree again. They did come.", "the_vigil"])
	if s.get("vd_lind_clean", false) and o != "cleared":
		c.append(["lindholm", "I've nothing to show for this year but one bracelet I never asked for. It's the only result I've ever had that I didn't pay for. I'm keeping it out of the files. Some things aren't data. Don't tell Efua I said so.", "recognised"])
	c.append(["quill", "Course laid in. I was a 'unit' once, Ambassador, for a year. Then somebody wrote my name on a form, and the next morning I was exactly the same and everything was different. I thought about that a good deal, down there.", "space_transit"])
	var lines := []
	lines.append("Verdance: " + title)
	lines.append("Clean evidence found: %d of 6" % int(s.get("vd_ev", 0)))
	lines.append("The troop: " + ("gave you a seed" if s.get("vd_e_gift", false) else ("let you near" if int(s.get("vd_tl", 0)) >= 2 else "kept its distance")))
	lines.append("The stones: " + ("one taken" if s.get("vd_stone", false) else ("kept vigil" if s.get("vd_e_vigil", false) else ("left alone" if s.get("vd_cairn", false) else "not found"))))
	lines.append("The arch in the roots: " + ("found" if s.get("vd_arch", false) else "not found"))
	return { "cards": c, "lines": lines, "head": "VERDANCE", "title": title, "scene": scene }
