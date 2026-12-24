extends RefCounted















const PLACES := ["earth"]

static func _in(s: Dictionary, k: String, vals: Array) -> bool:
	return str(s.get(k, "")) in vals

static func tally(s: Dictionary) -> void:
	var good := 0
	var harm := 0
	var beat := 0
	var lost := 0
	if _in(s, "sedge", ["shared"]): good += 1
	if _in(s, "sedge", ["dry", "flood"]): harm += 1
	if _in(s, "oum", ["own", "hood"]): good += 1
	if _in(s, "oum", ["gift", "wrong", "dark", "kesh"]): harm += 1
	if _in(s, "kiln", ["names", "reading"]): good += 1
	if _in(s, "kiln", ["alone", "exodus"]): harm += 1
	if _in(s, "halcyon", ["duet", "bridge"]): good += 1
	if _in(s, "halcyon", ["silence"]): harm += 1
	if _in(s, "gala", ["rules", "own"]): good += 1
	if _in(s, "gala", ["lost", "lease"]): harm += 1
	if _in(s, "verdance", ["recognised"]): good += 1
	if _in(s, "verdance", ["cleared"]): harm += 1
	if _in(s, "brink", ["trade"]): good += 1
	if _in(s, "ember", ["share"]): good += 1
	if _in(s, "ember", ["closed"]): harm += 1
	if _in(s, "mags", ["legit"]): good += 1
	if s.get("sedge_done", false) and not _in(s, "sedge", ["meridian"]): beat += 1
	if s.get("oum_done", false) and not _in(s, "oum", ["kesh"]): beat += 1
	if _in(s, "gala", ["rules", "own", "champion"]): beat += 1
	if s.get("verdance_done", false) and not _in(s, "verdance", ["cleared"]): beat += 1
	if s.get("halcyon_done", false) and not _in(s, "halcyon", ["silence"]): beat += 1
	if _in(s, "exchange", ["impound", "marker"]): beat += 1
	for pair in [["sedge", ["meridian"]], ["oum", ["kesh"]], ["gala", ["lost", "lease"]], ["verdance", ["cleared"]], ["halcyon", ["silence"]], ["ember", ["meridian"]], ["exchange", ["sold", "told"]]]:
		if _in(s, pair[0], pair[1]): lost += 1
	var frags := 0
	if s.get("has_relic", false) and not s.get("frag_gone", false): frags += 1
	for k in ["frag_oum", "frag_quiet", "frag_lot"]:
		if s.get(k, false): frags += 1
	var worst := "none"
	if _in(s, "kiln", ["alone"]): worst = "kiln_alone"
	elif _in(s, "kiln", ["sealed"]): worst = "kiln_sealed"
	elif _in(s, "verdance", ["cleared"]): worst = "verdance"
	elif _in(s, "kiln", ["exodus"]): worst = "kiln_exodus"
	elif _in(s, "halcyon", ["silence"]): worst = "halcyon"
	elif _in(s, "oum", ["wrong"]): worst = "oum_wrong"
	elif _in(s, "oum", ["gift"]): worst = "oum_gift"
	elif _in(s, "sedge", ["dry", "flood"]): worst = "sedge"
	elif _in(s, "gala", ["lost", "lease"]): worst = "gala"
	var over := "none"
	if _in(s, "mags", ["legit"]): over = "mags"
	elif s.get("marker_owed", false): over = "marker"
	elif _in(s, "protocol", ["yes"]): over = "protocol"
	elif _in(s, "tycho", ["kept"]): over = "tycho"
	s["ea_good"] = good ; s["ea_harm"] = harm ; s["ea_beat"] = beat ; s["ea_lost"] = lost
	s["ea_frags"] = frags ; s["ea_worst"] = worst ; s["ea_over"] = over

static func vote(s: Dictionary) -> void:
	var good := int(s.get("ea_good", 0))
	var harm := int(s.get("ea_harm", 0))
	var lost := int(s.get("ea_lost", 0))
	var deb := int(s.get("mg_fdebate", 0))
	var p := good - harm + int(s.get("ea_p", 0)) + (1 if deb >= 4 else 0) + (1 if deb >= 7 else 0)
	var rec := str(s.get("ea_rec", ""))
	var out := ""
	if rec == "expand" and (p >= 2 or lost >= 2): out = "expand"
	elif rec == "withdraw" and (p >= 2 or harm >= 3): out = "withdraw"
	elif rec == "guest" and p >= 4: out = "guest"
	elif rec == "protocol" and p >= (3 if s.get("ea_th_stand", false) else 4): out = "protocol"
	s["ea_won"] = out != ""
	if out == "":
		if harm > good and harm >= 2: out = "withdraw"
		elif lost >= 2: out = "expand"
		else: out = "steady"
	s["ea_score"] = p
	s["earth"] = out
	var m := str(s.get("ea_rel_motion", ""))
	if m == "return": s["relic"] = "returned"
	elif m == "keep": s["relic"] = "read"
	elif s.get("ea_truth", false): s["relic"] = "published"
	else: s["relic"] = "unread"

static func missions() -> Dictionary:
	return {
		"ea_m": { "steps": ["ea_heard", "ea_noor", "ea_truth", "ea_met_sato", "ea_sefa_done", "ea_met_mum", "ea_met_dad", "ea_dinner"], "done": "earth_done", "title": "The Recall", "text": "The Assembly votes on the future of the Outreach Service. The Review Board hears you first, in the hearing room, out along the colonnade. Then the Speaker will call you to the floor, through the double doors of the antechamber. The rest of the hill is yours to visit, or not." },
	}

static func journal() -> Dictionary:
	return {
		"ea_w": { "cat": "Worlds", "world": "Earth", "title": "The Recall", "text": "The Assembly of the United Human Coalition, recalled a season early. Two motions: send fifty ambassadors and a fleet, or close the Outreach Service for good. One witness." },
		"ea_p_adeyemi": { "cat": "People", "world": "Earth", "title": "Speaker Adeyemi", "text": "Folake Adeyemi holds the gavel. Gold-trimmed cream, and a voice that reaches the back of the gallery without being raised. Tomas's aunt. She has not said how she would vote, and as Speaker she votes only to break a tie." },
		"ea_p_voss": { "cat": "People", "world": "Earth", "title": "Delegate Voss", "text": "Henrik Voss. Fifty ambassadors and a fleet, to reach every world before the Meridian does. Impatient, persuasive, and not wrong about the arithmetic." },
		"ea_p_tanaka": { "cat": "People", "world": "Earth", "title": "Delegate Tanaka", "text": "Yui Tanaka. Close the Service; stay home. Plain grey, gentle, immovable. Has read every report twice. 'The only help that has never once done harm is the help we did not give.'" },
		"ea_p_ruiz": { "cat": "People", "world": "Earth", "title": "Delegate Ruiz", "text": "Carmen Ruiz, and the nine votes that follow her. Undecided, and tired of lunches. Asks for small true things instead of conclusions." },
		"ea_p_sato": { "cat": "People", "world": "Earth", "title": "Bronagh Sato", "text": "Ambassador, retired, loudly. Thirty years out there; now teaches the ones who come next. A cane, and a scarf from a world she will not name. 'It asked me not to.'" },
		"ea_p_sefa": { "cat": "People", "world": "Earth", "title": "Sefa Tuilagi", "text": "Candidate, twenty-two, your assigned trainee. Top marks, an enormous smile, a uniform a size too small. Has made flash cards of your reports. Froze the first time a people said no." },
		"ea_p_parents": { "cat": "People", "world": "Earth", "title": "The house on Wisteria Row", "text": "Your mother and father took a house on the hill for the week of the Recall, and brought half of home with them. There is soup. Your room was made up the whole year." },
		"ea_r_rim": { "cat": "Records", "world": "Earth", "title": "The rim of the relic", "text": "The relic in the Archive vault is not Asterian. It was left on Asterion for whoever came next. Its rim is writing, and most of the writing is on the fragments the Service broke off for its ambassadors. It begins: WHEN THEY ASK YOU TO GO." },
	}

const LEND := "!sedge_done | !oum_done | !halcyon_done | !quiet_done | !exchange_done | !concord_done"

static func hint(s: Dictionary) -> String:
	if not s.get("ea_heard", false):
		return "The Review Board first, Ambassador. Out through the colonnade, to the hearing room. They have had your reports for a year. They want the parts you left out."
	if not s.get("ea_truth", false):
		return "The Archive vault. Dr Halabi has been in there nine days and has stopped answering messages. I would see what she has found before you stand on that floor."
	if not s.get("ea_sefa_done", false):
		return "The Academy. The Service has assigned you a candidate. I am told he has made flash cards."
	if not s.get("ea_dinner", false):
		return "The house on Wisteria Row. Your parents took it for the week. I am told there is soup, and that it is not optional."
	return "The Speaker is waiting on the floor, through the double doors of the antechamber. Nobody is ever ready, Ambassador. I have watched four of you not be."

static func nodes() -> Dictionary:
	var n := { }

	n["ea_go"] = { "who": "quill", "t": [
		"Earth. Nineteen days. The Assembly has been recalled a season early. One motion to send fifty of you. One to send none. They want the only ambassador they have to stand in the middle and be asked.",
		"I should say this plainly. When they vote, the year is over. Any light still pulsing on this map will stay lit, and we can go to it afterwards. But they'll judge you on what's in the log by then, and not on what you were about to do."], "ch": [
		{ "t": "Set the course for home.", "to": "ea_go2" },
		{ "t": "Not yet. There are lights still pulsing.", "to": "" }] }
	n["ea_go2"] = { "who": "sys", "bg": "homecoming", "set": ["loc=earth", "tally:earth", "j:ea_w", "m:ea_m", "mus:earth"], "t": [
		"Earth. Blue, then green, then the glass dome of the Assembly catching the evening light. The landing field is full. You had forgotten there were this many people.",
		"Nobody cheers. They watch you come down the ramp the way you would watch a letter being opened."], "to": "" }
	n["ea_hatch"] = { "who": "sys", "t": "The boarding hatch. Evening air: cut grass, wisteria, somebody's cooking. Home, or the place you left from.", "ch": [
		{ "t": "Step outside, and walk up the hill.", "to": "!warp:ante,12,13.6,u" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["ea_helm"] = { "who": "quill", "t": "We don't leave before the vote, Ambassador. I looked into it. It would be noticed.", "to": "" }
	n["ea_starmap"] = { "who": "sys", "t": "The star map, at rest. From here, every light you answered is only a light again. You know what is under each of them now. That is most of what the year was for.", "to": "" }
	n["ea_comms"] = { "who": "sys", "t": "The long-range set, for once with no lag at all. The Service: 'Order of business. The Review Board hears you first. Then the floor. Eat something.'", "to": "" }
	n["ea_qs"] = { "who": "quill", "t": "Here, Ambassador. A child asked whether I was the famous one. I said no. I pointed at you. It was a near thing.", "ch": [
		{ "t": "Where should I go next?", "to": "_hint" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["ea_out"] = { "who": "sys", "t": "The colonnade outside the Assembly. Everything on the hill is a short walk from here.", "ch": [
		{ "t": "The hearing room. (The Review Board.)", "to": "!warp:hearing,12,14.2,u" },
		{ "t": "The Archive vault.", "to": "!warp:avault,12,13.4,u" },
		{ "t": "The Academy.", "to": "!warp:aclass,12,14.2,u" },
		{ "t": "The house on Wisteria Row.", "to": "!warp:home,12,14.2,u" },
		{ "t": "The landing field. (The Wren.)", "to": "!warp:ship,12,12.2,u" },
		{ "t": "Stay here.", "to": "" }] }
	n["ea_doors"] = { "who": "sys", "t": "The great double doors of the chamber. Two ushers, very polite, entirely in the way. 'The Board first, Ambassador. Then the floor. The Speaker was firm.'", "to": "" }


	n["eea_clerk"] = { "branch": [["ea_heard", "ea_cl_go"], ["ea_met_clerk", "ea_cl_wait"], ["", "ea_cl_1"]] }
	n["ea_cl_1"] = { "who": "clerk", "set": ["ea_met_clerk"], "t": [
		"Ambassador! Oh, thank goodness. Clerk of the Assembly. I have your order paper. Somewhere. Here. No. That's the fisheries bill.",
		"Review Board first: the hearing room, out through the colonnade. Then the floor, through those doors. The Speaker won't start without you. She has said so twice. Loudly."], "to": "ea_cl_k" }
	n["ea_cl_k"] = { "branch": [["kiln==assembly", "ea_cl_kiln"], ["", ""]] }
	n["ea_cl_kiln"] = { "who": "clerk", "t": "Also, item four: 'The Kiln record, laid before the Assembly at the Ambassador's request.' Eleven delegates have asked not to be seated near it. I have seated them near it.", "to": "" }
	n["ea_cl_wait"] = { "who": "clerk", "t": "The hearing room. Out, and along the colonnade. I'd take you, but if I put these down I will never find the fisheries bill again.", "to": "" }
	n["ea_cl_go"] = { "who": "clerk", "t": "The Board has finished with you? Then it's the doors, whenever you're ready. Nobody ever is. I've worked here six years.", "to": "" }
	n["eea_press"] = { "branch": [["ea_quote", "ea_pr_again"], ["", "ea_pr_1"]] }
	n["ea_pr_1"] = { "who": "press", "t": "Imogen Reyes, the Rift Courier. One sentence for the evening edition, Ambassador, before they get at you. Did we do good out there?", "ch": [
		{ "t": "Some. Less than we meant to.", "set": ["ea_quote=some", "ea_p+1"], "to": "ea_pr_some" },
		{ "t": "Ask the people we visited. It's theirs to say.", "set": ["ea_quote=theirs"], "to": "ea_pr_theirs" },
		{ "t": "Yes.", "set": ["ea_quote=yes"], "to": "ea_pr_yes" },
		{ "t": "No comment.", "set": ["ea_quote=none"], "to": "ea_pr_none" }] }
	n["ea_pr_some"] = { "who": "press", "t": "'Some. Less than we meant to.' ...I've done this twenty years. Nobody has ever given me a sentence I didn't have to trim. Thank you.", "to": "" }
	n["ea_pr_theirs"] = { "who": "press", "t": "They're nineteen days away and don't take my calls. But I'll print it. It's a better answer than the one I came for.", "to": "" }
	n["ea_pr_yes"] = { "who": "press", "t": "'Yes.' Short. They'll like it at the desk. Whether they still like it by morning depends on what you say in there.", "to": "" }
	n["ea_pr_none"] = { "who": "press", "t": "'No comment' from the only person who was there. I'll print that too, you know. It reads worse than you'd think.", "to": "" }
	n["ea_pr_again"] = { "who": "press", "t": "I have my sentence. I'll be in the gallery, second row, with this. It's very small. It hears everything.", "to": "" }
	n["eea_voss"] = { "branch": [["ea_met_voss", "ea_vo_again"], ["", "ea_vo_1"]] }
	n["ea_vo_1"] = { "who": "voss", "set": ["ea_met_voss", "j:ea_p_voss"], "t": "Henrik Voss. I'll be brief; I always am. Fifty ambassadors. A fleet. The Meridian reaches every world a season before us and sends a bill. You have seen it with your own eyes.", "to": "ea_vo_2" }
	n["ea_vo_2"] = { "branch": [["ea_lost>=2", "ea_vo_lost"], ["ea_beat>=2", "ea_vo_beat"], ["", "ea_vo_ch"]] }
	n["ea_vo_lost"] = { "who": "voss", "t": "And you lost ground to them. More than once. One ship, alone, a year late to everything. That is not your failure. It is ours, and I mean to end it tonight.", "to": "ea_vo_ch" }
	n["ea_vo_beat"] = { "who": "voss", "t": "And you beat them. Alone, in a ship older than I am. Imagine fifty of you. I do. I think about very little else.", "to": "ea_vo_ch" }
	n["ea_vo_ch"] = { "who": "voss", "t": "Well?", "ch": [
		{ "t": "Fifty of me would be fifty times the mistakes.", "to": "ea_vo_a" },
		{ "t": "At least every world would be met by someone.", "to": "ea_vo_b" },
		{ "t": "I'll say my piece on the floor.", "to": "" }] }
	n["ea_vo_a"] = { "who": "voss", "t": "And fifty times the good. You don't get to count only one column, Ambassador. Tanaka does that. It is how she sleeps.", "to": "" }
	n["ea_vo_b"] = { "who": "voss", "t": "Exactly. Say that in there. Say it just like that, and look at Ruiz when you do.", "to": "" }
	n["ea_vo_again"] = { "who": "voss", "t": "Fifty. Remember the number. It is the only one in this building that isn't a compromise.", "to": "" }
	n["eea_tanaka"] = { "branch": [["ea_met_tanaka", "ea_ta_again"], ["", "ea_ta_1"]] }
	n["ea_ta_1"] = { "who": "tanaka", "set": ["ea_met_tanaka", "j:ea_p_tanaka"], "t": [
		"Yui Tanaka. Sit a moment. You look tired, and I am old enough to say so.",
		"Two hundred years ago we went to Asterion to help. They told you the sealed line when you were sworn; I know, because I voted to keep it sealed. I have read your reports. All of them. Twice."], "to": "ea_ta_2" }
	n["ea_ta_2"] = { "branch": [["ea_harm>=2", "ea_ta_harm"], ["ea_good>=3", "ea_ta_good"], ["", "ea_ta_ch"]] }
	n["ea_ta_harm"] = { "who": "tanaka", "t": "You are careful, and you are kind. And still there are places that are worse for your having come. If you could not do it without harm, who could?", "to": "ea_ta_ch" }
	n["ea_ta_good"] = { "who": "tanaka", "t": "You did well. Better than I feared. That is what frightens me. The next one will be told that it can be done.", "to": "ea_ta_ch" }
	n["ea_ta_ch"] = { "who": "tanaka", "t": "I would close the Service today. I think you know why.", "ch": [
		{ "t": "And if we stay home, the Meridian goes alone.", "to": "ea_ta_a" },
		{ "t": "You may be right. I've wondered.", "to": "ea_ta_b" },
		{ "t": "I'll say my piece on the floor.", "to": "" }] }
	n["ea_ta_a"] = { "who": "tanaka", "t": "Yes. That is the strongest thing anyone has said against me, and Voss has never once thought to say it. He only wants to win a race.", "to": "" }
	n["ea_ta_b"] = { "who": "tanaka", "t": "Then we have more in common than the order paper suggests. Wonder aloud, in there. They are not used to it.", "to": "" }
	n["ea_ta_again"] = { "who": "tanaka", "t": "Whatever you say in there, say what happened. Not what it meant. They will supply the meaning themselves; they always do.", "to": "" }
	n["eea_ruiz"] = { "branch": [["ea_met_ruiz", "ea_ru_again"], ["", "ea_ru_1"]] }
	n["ea_ru_1"] = { "who": "ruiz", "set": ["ea_met_ruiz", "j:ea_p_ruiz"], "t": [
		"Carmen Ruiz. I'm the vote they both want, so I have had a great many lunches.",
		"I don't want your conclusion; I'll hear that on the floor. Tell me one thing you got wrong out there. A small one. I find the small ones are true."], "ch": [
		{ "t": "I spoke first, somewhere I should have listened.", "set": ["ea_p+1", "ea_ruiz"], "to": "ea_ru_yes" },
		{ "t": "I left a place before I knew what I'd done to it.", "set": ["ea_p+1", "ea_ruiz"], "to": "ea_ru_yes" },
		{ "t": "Nothing comes to mind.", "to": "ea_ru_no" }] }
	n["ea_ru_yes"] = { "who": "ruiz", "t": "Thank you. Voss can't answer that question at all. Tanaka can only answer it about other people.", "to": "" }
	n["ea_ru_no"] = { "who": "ruiz", "t": "Then you weren't out there long enough, or you weren't looking. Good evening, Ambassador.", "to": "" }
	n["ea_ru_again"] = { "who": "ruiz", "t": "Nine delegates vote the way I do. I've never asked them to. It is a ridiculous amount of power to have by accident.", "to": "" }
	n["eea_kiran"] = { "branch": [["ea_met_kiran", "ea_ki_again"], ["", "ea_ki_1"]] }
	n["ea_ki_1"] = { "who": "kiran", "set": ["ea_met_kiran"], "t": [
		"There you are. They've had me flying delegates in all week. Thirty-six flights. Tanaka knits. Voss asked whether I could go faster.",
		"Whatever they decide in there. I carried your mail all year; I read the outsides. A lot of worlds write to you now. That isn't nothing. That's all. Go on."], "to": "" }
	n["ea_ki_again"] = { "who": "kiran", "t": "I'll be on the field after. Whichever way it goes, somebody will need flying somewhere.", "to": "" }
	n["eea_thessaly"] = { "branch": [["ea_th_done", "ea_th_again"], ["protocol==yes", "ea_th_yes"], ["protocol==later", "ea_th_ask"], ["protocol==no", "ea_th_reopen"], ["", "ea_th_first"]] }
	n["ea_th_yes"] = { "who": "thessaly", "t": [
		"Ambassador. I asked to observe. Your Speaker gave me a seat in the gallery, and a guard who is pretending to be an usher.",
		"Our arrangement. If you mean to put it to them, I will stand beside you when you do. It will cost me at home. I have decided that I can afford it."], "ch": [
		{ "t": "Stand with me.", "set": ["ea_th_done", "ea_th_stand"], "to": "ea_th_stand" },
		{ "t": "No. It has to be Earth's own choice.", "set": ["ea_th_done"], "to": "ea_th_alone" }] }
	n["ea_th_ask"] = { "who": "thessaly", "t": [
		"Ambassador. I asked to observe. Your Speaker gave me a seat in the gallery, and a guard who is pretending to be an usher.",
		"I said that I would ask again. Wherever one of us is called, the other is told. I am asking in the one building where your answer could become law."], "ch": [
		{ "t": "Yes. And I'll put it to them. Stand with me.", "set": ["ea_th_done", "ea_th_stand", "protocol=yes"], "to": "ea_th_stand" },
		{ "t": "Still no.", "set": ["ea_th_done"], "to": "ea_th_no" }] }
	n["ea_th_reopen"] = { "who": "thessaly", "t": [
		"You said no, Ambassador. I took you at your word. I would not have raised it again in another port.",
		"But this is the one building where your answer could become law. Wherever one of us is called, the other is told. Would you put that to them?"], "ch": [
		{ "t": "Yes. And I'll put it to them. Stand with me.", "set": ["ea_th_done", "ea_th_stand", "protocol=yes"], "to": "ea_th_stand" },
		{ "t": "Still no.", "set": ["ea_th_done"], "to": "ea_th_no" }] }
	n["ea_th_first"] = { "who": "thessaly", "t": [
		"I have a proposal, Ambassador. Wherever one of us is called, the other is told.",
		"I am asking here because this is the one building where your answer could become law."], "ch": [
		{ "t": "Yes. I'll put it to them. Stand with me.", "set": ["ea_th_done", "ea_th_stand", "protocol=yes"], "to": "ea_th_stand" },
		{ "t": "No.", "set": ["ea_th_done"], "to": "ea_th_no" }] }
	n["ea_th_stand"] = { "who": "thessaly", "t": "Then I shall be at the rail. I have never stood up in another people's parliament. I find I am looking forward to it. Do not tell your Speaker.", "to": "" }
	n["ea_th_alone"] = { "who": "thessaly", "t": "That is correct, and I should have seen it. I will sit very still, and be a foreigner in the gallery. It is what I am.", "to": "" }
	n["ea_th_no"] = { "who": "thessaly", "t": "Then I shall watch your people decide what you are, and write it down, and go home. I am good at waiting. Until the next one, Ambassador.", "to": "" }
	n["ea_th_again"] = { "who": "thessaly", "t": "I am being very still. Your guard is being very polite. It is, all told, the most Varr room in the building.", "to": "" }
	n["eea_window"] = { "who": "sys", "t": "The long window onto the Assembly gardens. A gazebo, a fountain, wisteria. You have stood under a good many skies this year, and none of them had this exact green.", "to": "" }
	n["eea_table"] = { "who": "sys", "t": "The refreshment table. Lemon water, fruit, small cakes. Every delegate who passes takes one cake and looks at you while eating it.", "to": "" }


	n["eea_board"] = { "branch": [["ea_creed==guest", "ea_hear_d_g"], ["ea_creed==guardian", "ea_hear_d_h"], ["ea_creed==bridge", "ea_hear_d_b"], ["ea_heard", "ea_hear_done"], ["", "ea_hear_1"]] }
	n["ea_hear_d_g"] = { "who": "sys", "t": "The Director is humming. The Proctor has asked twice, politely, whether she could hum somewhere else.", "to": "ea_hear_done" }
	n["ea_hear_d_h"] = { "who": "sys", "t": "The Proctor and the Director are still arguing, in low voices, about a dam. Neither of them looks as though they'd like it to stop.", "to": "ea_hear_done" }
	n["ea_hear_d_b"] = { "who": "sys", "t": "The Proctor has found a pen. The Director is holding a chair steady for him, and they're both looking at the wall.", "to": "ea_hear_done" }
	n["ea_hear_done"] = { "who": "lind", "t": "We have what we need, Ambassador. The Speaker will call you. Go and eat something that isn't a small cake.", "to": "" }
	n["ea_hear_1"] = { "who": "lind", "t": [
		"Ambassador {name}. The Review Board of the Outreach Service. You know all three of us. This is not a trial. I say that at every one of these, and nobody has yet believed me.",
		"We have your reports. Nineteen days late, each of them. We want only what was not in them."], "to": "ea_hear_q1" }
	n["ea_hear_q1"] = { "branch": [["ea_worst==kiln_alone", "ea_q1_ka"], ["ea_worst==kiln_sealed", "ea_q1_ks"], ["ea_worst==verdance", "ea_q1_vd"], ["ea_worst==kiln_exodus", "ea_q1_ke"], ["ea_worst==halcyon", "ea_q1_h"], ["ea_worst==oum_wrong", "ea_q1_uw"], ["ea_worst==oum_gift", "ea_q1_ug"], ["ea_worst==sedge", "ea_q1_s"], ["ea_worst==gala", "ea_q1_g"], ["", "ea_q1_none"]] }
	n["ea_q1_ka"] = { "who": "ok", "t": "Kiln. Keeper Asha told you the record was hers to give. You read it to that city without her yes, and they went and fetched her people out of the ground. How did you decide?", "to": "ea_q1_ch" }
	n["ea_q1_ks"] = { "who": "hale", "t": "Kiln. You were asked to witness, and you did. Then they poured a foundry over what you had seen, and you let them. Why?", "to": "ea_q1_ch" }
	n["ea_q1_vd"] = { "who": "ok", "t": "Verdance. You ruled that the Lumen were not people. The harvest has begun. Do you still think so?", "to": "ea_q1_ch" }
	n["ea_q1_ke"] = { "who": "ok", "t": "Kiln. You helped the last Sootwalkers leave their own country. The removal their neighbours began, you finished. Kindly. Did you see that at the time?", "to": "ea_q1_ch" }
	n["ea_q1_h"] = { "who": "hale", "t": "Halcyon Deep. Something greeted those children, and you helped their parents shut the door on it. Were you protecting the children, or the adults?", "to": "ea_q1_ch" }
	n["ea_q1_uw"] = { "who": "ok", "t": "Lowtide. You told a village the wrong cause for a dying pool, and they acted on it. How did that happen?", "to": "ea_q1_ch" }
	n["ea_q1_ug"] = { "who": "ok", "t": "Lowtide. You gave them a purifier. They cannot build one, or mend one, or make its parts. What happens to that village when it breaks?", "to": "ea_q1_ch" }
	n["ea_q1_s"] = { "who": "hale", "t": "Sedge. One city has its river. The other has what was left over. You chose which. I am not saying I would have done better. I am asking how you chose.", "to": "ea_q1_ch" }
	n["ea_q1_g"] = { "who": "hale", "t": "Gala. A people sixty centimetres tall asked you to stand up for them, and a Meridian factor now holds their canyon. What went wrong?", "to": "ea_q1_ch" }
	n["ea_q1_none"] = { "who": "lind", "t": "We looked for your worst decision, Ambassador. We always do. We could not agree on one. I find that more worrying than if we had. So: you tell us which it was.", "to": "ea_q1_ch" }
	n["ea_q1_ch"] = { "who": "sys", "t": "Three people who trained you, waiting. The chair is exactly as uncomfortable as it looks.", "ch": [
		{ "t": "It was wrong. I knew less than I thought I did.", "set": ["ea_own", "ea_p+1"], "to": "ea_q1_own" },
		{ "t": "It was the least bad choice I could see from there.", "to": "ea_q1_least" },
		{ "t": "I would do the same again.", "set": ["ea_firm"], "to": "ea_q1_firm" }] }
	n["ea_q1_own"] = { "who": "ok", "t": "Thank you. That goes into the record exactly as you said it. I will not let anyone tidy it.", "to": "ea_hear_q2" }
	n["ea_q1_least"] = { "who": "hale", "t": "'From there.' Yes. It is always from there. That is the trouble with sending one person, and the whole reason for it.", "to": "ea_hear_q2" }
	n["ea_q1_firm"] = { "who": "hale", "t": "Then we have learned something about you, at least. I have said that sentence myself. I said it about a dam.", "to": "ea_hear_q2" }
	n["ea_hear_q2"] = { "branch": [["ea_over==mags", "ea_q2_mags"], ["ea_over==marker", "ea_q2_marker"], ["ea_over==protocol", "ea_q2_prot"], ["ea_over==tycho", "ea_q2_tycho"], ["", "ea_hear_q3"]] }
	n["ea_q2_mags"] = { "who": "lind", "t": "Mags' Rest. You recognised a polity. On your own authority, in a corridor, to a child holding a toolbox. No ambassador has the power to do that.", "to": "ea_q2_ch" }
	n["ea_q2_marker"] = { "who": "lind", "t": "The Meridian Exchange holds a paper with your name on it. 'One favour, unspecified.' Whose favour is that, Ambassador? Yours? Or Earth's?", "to": "ea_q2_ch" }
	n["ea_q2_prot"] = { "who": "lind", "t": "We understand that you have an arrangement with the Meridian's envoy. Unsigned. Unreported. Until this morning, when she told the Speaker herself.", "to": "ea_q2_ch" }
	n["ea_q2_tycho"] = { "who": "lind", "t": "Tycho Relay. The keeper had been reading private messages for eleven years. You knew. We did not, until now.", "to": "ea_q2_ch" }
	n["ea_q2_ch"] = { "who": "lind", "t": "Well?", "ch": [
		{ "t": "I exceeded my authority. I knew it when I did it.", "set": ["ea_over_own"], "to": "ea_q2_own" },
		{ "t": "There was nobody else there to ask.", "to": "ea_q2_alone" },
		{ "t": "Then give ambassadors the authority. We need it.", "to": "ea_q2_auth" }] }
	n["ea_q2_own"] = { "who": "lind", "t": "Noted. And, not for the record: I have read what came of it. I would have signed it. Next.", "to": "ea_hear_q3" }
	n["ea_q2_alone"] = { "who": "lind", "t": "No. There never is. Nineteen days each way. We built it like that, and then we act surprised.", "to": "ea_hear_q3" }
	n["ea_q2_auth"] = { "who": "lind", "t": "That is a motion, not an answer, and you may find the floor less friendly to it than I am. Next.", "to": "ea_hear_q3" }
	n["ea_hear_q3"] = { "who": "hale", "t": "Last question. It is mine and the Director's, and we have argued it for twenty years. A people ask you to leave. You can see that leaving will hurt them. Do you go?", "ch": [
		{ "t": "I go. It's their world.", "set": ["ea_creed=guest"], "to": "ea_q3_guest" },
		{ "t": "I stay until the harm is past. Then I go.", "set": ["ea_creed=guardian"], "to": "ea_q3_guard" },
		{ "t": "I go. I leave the door open, and I tell them so.", "set": ["ea_creed=bridge"], "to": "ea_q3_bridge" }] }
	n["ea_q3_guest"] = { "who": "ok", "t": "Twenty years, Proctor. I shall be unbearable at dinner.", "to": "ea_q3_then" }
	n["ea_q3_guard"] = { "who": "hale", "t": "Thank you. I lost a city by being patient about a dam. I have never been certain where the line was. Now there are two of us.", "to": "ea_q3_then" }
	n["ea_q3_bridge"] = { "who": "ok", "t": "...Neither of us thought of that. In twenty years. Write it down, Assessor. Not in the record. On the wall.", "to": "ea_q3_then" }
	# They asked nearly the same thing on Selection Day.
	n["ea_q3_then"] = { "branch": [["creed==bridge & ea_creed==bridge", "ea_q3_wrote"], ["creed==guest & ea_creed==guest", "ea_q3_same"], ["creed==guardian & ea_creed==guardian", "ea_q3_same"], ["creed", "ea_q3_turned"], ["", "ea_hear_end"]] }
	n["ea_q3_wrote"] = { "who": "hale", "t": "You said as much in the Great Hall, a year ago. 'I tell the people it's going to fall on.' I asked you to write and tell me if it worked. You never did. I looked, every post. ...I see. You were bringing it by hand.", "to": "ea_hear_end" }
	n["ea_q3_same"] = { "who": "lind", "t": "For the record, that is what the Ambassador told this Board on Selection Day, almost to the word. I had assumed that a year would change it. I have been an assessor for a long time, and I do like to be wrong now and then. It keeps the wrists supple.", "to": "ea_hear_end" }
	n["ea_q3_turned"] = { "who": "ok", "t": "That isn't what you told us on Selection Day. I have the note here, in my own hand. No, don't explain it. The Proctor and I have been waiting for twenty years to see one of us do that.", "to": "ea_hear_end" }
	n["ea_hear_end"] = { "who": "lind", "set": ["ea_heard"], "t": "That is all. The Speaker will call you when the floor is ready. For what it is worth, and it is not in the record: welcome home.", "to": "" }
	n["eea_bench"] = { "who": "sys", "t": "The public bench. Empty. The Board sits in private. A folded paper star has been left on it all the same, the kind children make.", "to": "" }


	n["eea_guard"] = { "branch": [["ea_met_guard", "ea_gu_again"], ["", "ea_gu_1"]] }
	n["ea_gu_1"] = { "who": "vguard", "set": ["ea_met_guard"], "t": [
		"Good evening, Ambassador. Twenty-six years on this door. You are the first to come back and ask to see it. They mostly can't bear to.",
		"Dr Halabi is inside. She has been inside for nine days. I bring her soup. She thanks me in languages."], "to": "" }
	n["ea_gu_again"] = { "who": "vguard", "t": "I never knew what it was. I only knew it was ours to mind. I've been wondering this week whether those are the same thing.", "to": "" }
	n["eea_noor"] = { "branch": [["ea_truth", "ea_no_after"], ["ea_noor", "ea_no_wait"], ["", "ea_no_1"]] }
	n["ea_no_1"] = { "who": "noor", "set": ["ea_noor", "j:ea_r_rim"], "t": [
		"{name}! Don't hug me, I've been in here nine days. Look. LOOK. They finally let me at it. The rim. It's writing. It was always writing.",
		"It isn't Asterian. We took it from Asterion; that's all. It was left there, for whoever came next. That was us. And we put it under a bell and bowed to it.",
		"I can read the start. 'WHEN THEY ASK YOU TO GO'. Then it stops. The rest is on the pieces your Service snapped off as keepsakes for two hundred years. One per ambassador."], "to": "ea_no_2" }
	n["ea_no_2"] = { "branch": [["ines==self", "ea_no_ines"], ["", ""]] }
	n["ea_no_ines"] = { "who": "noor", "t": "Ines sends rubbings. Seven worlds so far. She says to tell you that she was right, and that she isn't sorry.", "to": "" }
	n["ea_no_wait"] = { "who": "noor", "t": "The bell's off. Go and look at it properly. I'll stand here and not breathe.", "to": "" }
	n["ea_no_after"] = { "who": "noor", "t": "I'm staying down here. I've started copying the rim again, from the beginning, now that I know what it says. Go on up. They only have to listen to you today.", "to": "" }
	n["eea_relic"] = { "branch": [["ea_truth", "ea_rel_done"], ["!ea_noor", "ea_rel_look"], ["ea_frags>=1", "ea_rel_ask"], ["", "ea_rel_none"]] }
	n["ea_rel_look"] = { "who": "sys", "t": "Under a glass bell: a disc of dark glass the size of a dinner plate. A spiral, closing into an eye. Its edge is bitten: thumb-sized gaps, dozens of them. Somebody is talking, very fast, on the far side of the plinth.", "to": "" }
	n["ea_rel_ask"] = { "who": "sys", "bg": "the_relic", "t": "Noor lifts the bell off. Your hand is flat on the glass before you have decided to put it there. It is warm. One gap in the rim is the exact shape of something you have carried all year.", "ch": [
		{ "t": "Set what I carry back into the rim.", "set": ["ea_set"], "to": "ea_rel_set" },
		{ "t": "Keep it. It was given to me.", "to": "ea_rel_kept" },
		{ "t": "Not yet.", "to": "" }] }
	n["ea_rel_set"] = { "who": "sys", "bg": "the_relic", "t": "It goes in without a sound. It does not click. It was never broken off; it was only ever away. The rim lights from the gap outward, one more word's worth.", "to": "ea_rel_l1" }
	n["ea_rel_l1"] = { "who": "noor", "bg": "the_relic", "set": ["ea_truth", "ea_lvl=1"], "t": "'WHEN THEY ASK YOU TO GO, GO.' ...That's all it says. Two hundred years, under a bell, telling us that. In the ninth year the Asterians asked us to go.", "to": "ea_rel_b2" }
	n["ea_rel_b2"] = { "branch": [["ea_frags>=2", "ea_rel_l2"], ["", "ea_rel_lend"]] }
	n["ea_rel_l2"] = { "who": "noor", "bg": "the_relic", "set": ["ea_lvl=2"], "t": "Wait. The second piece. There's more. 'WE DID NOT.' {name}. It isn't a commandment. It's a confession. Whoever made this stayed somewhere too long, and left the apology where the next ones would find it.", "to": "ea_rel_b3" }
	n["ea_rel_b3"] = { "branch": [["ea_frags>=3", "ea_rel_l3"], ["", "ea_rel_lend"]] }
	n["ea_rel_l3"] = { "who": "sys", "bg": "the_relic", "set": ["ea_lvl=3"], "t": [
		"The third piece closes its gap, and a mark none of you has seen wakes at the centre of the eye: three peaks, under a ringed sun.",
		"Noor reads it twice before she says it. 'SEE WHAT IS LEFT.' And a place. 'It's a map. They're telling us where it happened.'"], "to": "ea_rel_b4" }
	n["ea_rel_b4"] = { "branch": [["tessera", "ea_rel_tess"], ["", "ea_rel_lend"]] }
	n["ea_rel_tess"] = { "who": "quill", "bg": "the_relic", "t": "Tessera, Ambassador. The gardens with nobody in them. Still weeded. I have been hoping, ever since we heard of it, that I was wrong about what 'tended too much' meant.", "to": "ea_rel_lend" }
	# There are doors and hollows out there that still want something warm in your pocket,
	# so one piece is lent back while any of them is unanswered.
	n["ea_rel_lend"] = { "branch": [["ea_set & !ea_lent & " + LEND, "ea_rel_lend1"], ["", "ea_rel_end"]] }
	n["ea_rel_lend1"] = { "who": "noor", "bg": "the_relic", "set": ["ea_lent"], "t": "Hold out your hand. There. It's a loan. The rim's stayed lit, look; it's said what it had to say. But you've calls left to make, and I've read your reports. Things out there open for one of these. They've waited two hundred years for it. The rim can wait until you're done.", "to": "ea_rel_end" }
	n["ea_rel_end"] = { "who": "noor", "t": "Somebody has to tell the Assembly what is under their bell. I'm a linguist; they'll ask for my sources. You, they have to listen to. Today, anyway.", "to": "" }
	n["ea_rel_kept"] = { "who": "noor", "set": ["ea_truth", "ea_lvl=0", "ea_kept"], "t": "...All right. They gave it to you; it's yours. I would have put it back. But I'm not the one who carried it. We still have the start. 'WHEN THEY ASK YOU TO GO'. I can guess the next word. So can you.", "to": "" }
	n["ea_rel_none"] = { "who": "noor", "bg": "the_relic", "set": ["ea_truth", "ea_lvl=0"], "t": [
		"You've nothing to put back? ...The river. On Sedge. You left it doing what it was made for. Then that one is home already. Don't you dare feel bad.",
		"So all we have is the start. 'WHEN THEY ASK YOU TO GO'. I can guess the next word. So can you. So could anyone, in two hundred years, if they had wanted to."], "to": "" }
	n["ea_rel_done"] = { "branch": [["ea_lvl>=1", "ea_rel_d1"], ["", "ea_rel_d0"]] }
	n["ea_rel_d1"] = { "who": "sys", "t": "The relic, with the bell off. Where your pieces went in, the rim is lit, steady as a pilot light. The rest of the gaps are still dark. There are a great many.", "to": "" }
	n["ea_rel_d0"] = { "who": "sys", "t": "The relic, with the bell off. Its rim is dark except for the few words it always had. The gaps go all the way round.", "to": "" }
	n["eea_shelves"] = { "who": "sys", "t": "The Archive's sealed shelves, behind glass. Two hundred years of ambassadors' reports. The newest box has your name on it, and room left in it.", "to": "" }


	n["eea_sato"] = { "branch": [["ea_sefa_done", "ea_sa_after"], ["ea_met_sato", "ea_sa_again"], ["", "ea_sa_1"]] }
	n["ea_sa_1"] = { "who": "sato", "set": ["ea_met_sato", "j:ea_p_sato"], "t": [
		"SIT DOWN. ...Oh. It's you. Class, this is what one looks like after a year. Note the eyes.",
		"Bronagh Sato. I did thirty years out there before your Director could walk. Now I teach the ones who come next. If there is a next. They vote tonight on whether I have a job.",
		"That one at the back is yours. Tuilagi. Top marks, and frozen solid. The Service gives every returning ambassador a candidate. Go and thaw him."], "to": "" }
	n["ea_sa_again"] = { "who": "sato", "t": "At the back. The large one, trying to be small. Go on.", "to": "" }
	n["ea_sa_after"] = { "branch": [["sefa==listen", "ea_sa_listen"], ["sefa==fix", "ea_sa_fix"], ["sefa==book", "ea_sa_book"], ["", "ea_sa_neutral"]] }
	n["ea_sa_listen"] = { "who": "sato", "t": "I watched. You let him hear their answer for himself. You'd be surprised how few of them can manage that. I couldn't, till I was sixty.", "to": "" }
	n["ea_sa_fix"] = { "who": "sato", "t": "I watched. He got as far as the irrigation. A useful thing, irrigation. So is asking before you dig.", "to": "" }
	n["ea_sa_book"] = { "who": "sato", "t": "I watched. Full credit. He did exactly as the book says. We still don't know what they wanted.", "to": "" }
	n["ea_sa_neutral"] = { "who": "sato", "t": "I watched. The second time through is always the one I learn something from.", "to": "" }
	n["eea_sefa"] = { "branch": [["ea_for==people", "ea_se_a_p"], ["ea_for==unknown", "ea_se_a_u"], ["ea_for==next", "ea_se_a_n"], ["ea_sefa_done", "ea_se_after"], ["ea_met_sato", "ea_se_1"], ["", "ea_se_early"]] }
	n["ea_se_early"] = { "who": "sefa", "t": "Oh! Ambassador. I'm not supposed to talk during... she's looking. She's looking at both of us. Please speak to Dame Sato first. Please.", "to": "" }
	n["ea_se_1"] = { "who": "sefa", "set": ["j:ea_p_sefa"], "t": [
		"Ambassador! Sefa Tuilagi. Candidate. I've read all your reports. I mean all of them. I made flash cards.",
		"We have an exercise. Mock first contact. Dame Sato plays the people. I bring a gift, and she says no. And then I... there's nothing in the book for no.",
		"I offered it again. Slower. Then I explained what it was for. She said no again. Then the bell went. What should I have done?"], "ch": [
		{ "t": "Put the gift down. Ask what they do want.", "set": ["sefa=listen"], "to": "ea_se_listen" },
		{ "t": "Find out what's wrong and fix it. Then offer again.", "set": ["sefa=fix"], "to": "ea_se_fix" },
		{ "t": "The book says withdraw and report. So do that.", "set": ["sefa=book"], "to": "ea_se_book" }] }
	n["ea_se_listen"] = { "who": "sys", "t": "Sato runs it again. Sefa puts the box on the floor, sits down beside it, and asks. Sato, playing an entire civilisation, looks at him for a long time. 'Tell us why you came,' she says. He does. It takes four minutes. Nobody moves.", "to": "ea_se_q" }
	n["ea_se_fix"] = { "who": "sys", "t": "Sato runs it again. Sefa finds out what is wrong. There are nine things wrong, and by the fourth he is rebuilding their irrigation. She lets him reach the seventh. 'And when did they ask you for any of this?' she says, quite gently.", "to": "ea_se_q" }
	n["ea_se_book"] = { "who": "sys", "t": "Sato runs it again. Sefa withdraws and reports. It is flawless. She marks it full credit, and writes underneath: 'And what did they want? You will never know now. Neither will they.'", "to": "ea_se_q" }
	n["ea_se_q"] = { "who": "sefa", "t": "Can I ask something that isn't in the book? If they close the Service tonight. Your year. All of it. What was it for?", "ch": [
		{ "t": "For the people in it. That already happened.", "set": ["ea_sefa_done", "ea_for=people"], "to": "ea_se_end" },
		{ "t": "I don't know yet. Ask me in ten years.", "set": ["ea_sefa_done", "ea_for=unknown"], "to": "ea_se_end" },
		{ "t": "So that you would do it better.", "set": ["ea_sefa_done", "ea_for=next"], "to": "ea_se_end" }] }
	n["ea_se_end"] = { "who": "sefa", "t": "...I'm writing that down. Not on a flash card. On something I'll keep.", "to": "" }
	n["ea_se_a_p"] = { "who": "sefa", "t": "'That already happened.' I've read it back about nine times. I came in here to learn how to make things turn out. I think I've been studying for the wrong exam.", "to": "ea_se_after" }
	n["ea_se_a_u"] = { "who": "sefa", "t": "I've put it in my diary. Ten years from today. 'Ask the Ambassador.' I had to buy a longer diary.", "to": "ea_se_after" }
	n["ea_se_a_n"] = { "who": "sefa", "t": "Better than you. Right. I've made a list. It's quite a short list, and most of it is 'sit down'.", "to": "ea_se_after" }
	n["ea_se_after"] = { "who": "sefa", "t": "I'll be in the gallery tonight. Back row. I'm told I block the view.", "to": "" }
	n["eea_globe"] = { "who": "sys", "t": "The teaching globe: Earth, turning in blue light. A paper flag is stuck in it for each world that has written to the Service. One of the flags is in your handwriting. You don't remember doing that.", "to": "" }
	n["eea_photos"] = { "who": "sys", "t": "Class photographs, two hundred years of them. Yours is the newest. Twelve candidates; one of them is looking at the sky instead of the camera.", "to": "" }


	n["eea_mum"] = { "branch": [["home==stay", "ea_mu_stay"], ["home==go", "ea_mu_go"], ["ea_dinner", "ea_mu_after"], ["ea_met_mum", "ea_mu_again"], ["", "ea_mu_1"]] }
	n["ea_mu_1"] = { "who": "mum", "set": ["ea_met_mum"], "t": [
		"There you are. Let me look at you. You're thin. Your father said you'd be thin. I said taller. Somehow we were both right.",
		"We took the house for the week. Your father has brought half the old place with him; I counted the boxes. There's soup. There is always soup. I have decided."], "to": "" }
	n["ea_mu_again"] = { "who": "mum", "t": "The table's laid. It has been laid since Tuesday. Sit down when you're ready, and not before; I can tell the difference.", "to": "" }
	n["ea_mu_stay"] = { "who": "mum", "t": "I've moved my sewing out of your room. I haven't moved it far. You're allowed to change your mind, and I'm allowed to be ready.", "to": "ea_mu_after" }
	n["ea_mu_go"] = { "who": "mum", "t": "There are four jars of soup in your bag. Lift it from underneath. I've labelled them for the robot, since it's the one who'll read the labels.", "to": "ea_mu_after" }
	n["ea_mu_after"] = { "who": "mum", "t": "Go on up the hill. We'll be in the gallery. Your father has a clean shirt on. I mention it because it won't last.", "to": "" }
	n["eea_dad"] = { "branch": [["ea_met_dad", "ea_da_again"], ["", "ea_da_1"]] }
	n["ea_da_1"] = { "who": "dad", "set": ["ea_met_dad"], "t": [
		"I've read every report. They publish them, you know. Nineteen days late. I read them at the table and your mother pretends she isn't listening.",
		"I only ever wanted to ask one thing. Not the politics. Out there. Were you lonely?"], "ch": [
		{ "t": "Yes. More than I wrote.", "to": "ea_da_yes" },
		{ "t": "Less than I expected. I had Quill.", "to": "ea_da_quill" },
		{ "t": "I was too busy to notice.", "to": "ea_da_busy" }] }
	n["ea_da_yes"] = { "who": "dad", "t": "Thought so. You write like me when you're lonely. Short. I kept them all. The short ones on top.", "to": "" }
	n["ea_da_quill"] = { "who": "dad", "t": "The robot. Good. I wrote to it, you know. Twice. It wrote back. Very formal. It said you were eating. I chose to believe it.", "to": "" }
	n["ea_da_busy"] = { "who": "dad", "t": "Ah. That's the other way to be lonely. Your mother does that one. Stir this. No, the other way.", "to": "" }
	n["ea_da_again"] = { "who": "dad", "t": "It needs ten more minutes. It has needed ten more minutes for an hour. That's how you know it's nearly right.", "to": "" }
	n["eea_dinner"] = { "branch": [["ea_dinner", "ea_di_done"], ["ea_met_mum & ea_met_dad", "ea_di_1"], ["", "ea_di_early"]] }
	n["ea_di_early"] = { "who": "sys", "t": "The good tablecloth. Candles. Three places laid. It would be wrong to sit down before you have said hello to both of them.", "to": "" }
	n["ea_di_1"] = { "who": "sys", "bg": "family_table", "t": [
		"Dinner. Your father laughs at his own story before the end of it. Your mother watches you eat as though it were a performance she had paid for.",
		"Nobody mentions the vote until the tea."], "to": "ea_di_2" }
	n["ea_di_2"] = { "who": "mum", "bg": "family_table", "t": "So. After today. Whatever they decide under that dome. Are you coming home?", "ch": [
		{ "t": "Yes. I've done my year.", "set": ["home=stay", "ea_dinner", "j:ea_p_parents"], "to": "ea_di_stay" },
		{ "t": "No. I'm going back out, if they'll let me.", "set": ["home=go", "ea_dinner", "j:ea_p_parents"], "to": "ea_di_go" },
		{ "t": "I don't know. I thought I'd know by now.", "set": ["home=unsure", "ea_dinner", "j:ea_p_parents"], "to": "ea_di_unsure" }] }
	n["ea_di_stay"] = { "who": "dad", "bg": "family_table", "t": "Good. She'll tell you she hasn't told the neighbours. She told the neighbours in the spring.", "to": "" }
	n["ea_di_go"] = { "who": "mum", "bg": "family_table", "t": "I know. I knew when you came down that ramp looking at the sky instead of at us. Then you'll write. Longer. And you'll take soup.", "to": "" }
	n["ea_di_unsure"] = { "who": "dad", "bg": "family_table", "t": "Then stay till you do. The room's made up. It has been made up since the day you left. Don't tell her I told you.", "to": "" }
	n["ea_di_done"] = { "who": "sys", "t": "The table, cleared. One candle still going. Your mother has left your cup where it was, in case.", "to": "" }
	n["eea_cat"] = { "who": "sys", "t": "A ginger cat, asleep in the good chair. It opens one eye, establishes that you are not food, and closes it. It did exactly this on the day you left.", "to": "" }
	n["eea_pictures"] = { "who": "sys", "t": "Photographs. You at six, in a cardboard helmet. You at the Academy gate. Then a gap on the wall a year wide, with the nail already in.", "to": "" }


	n["eea_speaker"] = { "branch": [["ea_met_speaker", "ea_sp_ready"], ["", "ea_sp_1"]] }
	n["ea_sp_1"] = { "who": "speaker", "set": ["ea_met_speaker", "j:ea_p_adeyemi"], "t": "Ambassador {name}. Folake Adeyemi. I hold the gavel. You knew my nephew at the Academy. Tomas. He grows things.", "to": "ea_sp_t" }
	n["ea_sp_t"] = { "branch": [["tomas==self", "ea_sp_t_self"], ["tomas==given", "ea_sp_t_given"], ["", "ea_sp_ready"]] }
	n["ea_sp_t_self"] = { "who": "speaker", "t": "He says you let him find his own mistake. He has been insufferable about it ever since. Thank you.", "to": "ea_sp_ready" }
	n["ea_sp_t_given"] = { "who": "speaker", "t": "He says you told him the answer. He passed. He has not forgotten that he did not find it himself. Nor, I think, should you.", "to": "ea_sp_ready" }
	n["ea_sp_ready"] = { "who": "speaker", "t": "The chamber is empty; they are all in the lobbies, being certain. When I strike this, four hundred people come through those doors, and your year is over. Is there anything left undone?", "ch": [
		{ "t": "Strike it.", "to": "ea_fl_1" },
		{ "t": "Not yet.", "to": "" }] }
	n["eea_circle"] = { "who": "sys", "t": "The gold circle in the floor of the Assembly. Witnesses stand here. There is nothing to lean on. That is deliberate.", "to": "" }
	n["ea_fl_1"] = { "who": "sys", "bg": "assembly_in_session", "set": ["mus:assembly"], "t": "The gavel. Four hundred delegates. The gallery full to the rail. You are standing in the middle of a gold circle, where there is nothing to hold on to.", "to": "ea_fl_1b" }
	n["ea_fl_1b"] = { "who": "speaker", "bg": "assembly_in_session", "t": "The Assembly is recalled to decide one question: what becomes of the Outreach Service. Delegate Voss moves that it be enlarged. Delegate Tanaka moves that it be closed. First we hear the only person here who has done the work.", "to": "ea_fl_k" }
	n["ea_fl_k"] = { "branch": [["kiln==assembly", "ea_fl_kiln"], ["", "ea_fl_2"]] }
	n["ea_fl_kiln"] = { "who": "speaker", "bg": "assembly_in_session", "t": "Before that: the Kiln record, laid before us at the Ambassador's request, from Keeper Asha of the Sootwalkers. It is long. It is not easy. What does the Ambassador ask of us?", "ch": [
		{ "t": "Only that it be read into the record. All of it.", "set": ["kiln_heard=read", "ea_p+1"], "to": "ea_fl_k_read" },
		{ "t": "Sanctions on Anvil until it is acknowledged.", "set": ["kiln_heard=sanction"], "to": "ea_fl_k_sanc" },
		{ "t": "Nothing. It was theirs to tell. I shouldn't have brought it.", "set": ["kiln_heard=withdrawn"], "to": "ea_fl_k_with" }] }
	n["ea_fl_k_read"] = { "who": "sys", "bg": "assembly_in_session", "t": "It takes two hours. Nobody leaves. When it is done, Tanaka is the first to stand, and the others follow. Nobody claps. It is not that kind of standing.", "to": "ea_fl_2" }
	n["ea_fl_k_sanc"] = { "who": "speaker", "bg": "assembly_in_session", "t": "Noted, and referred to committee. Delegate Tanaka will say that this is exactly what she warned of. She will be right. So, I think, will you.", "to": "ea_fl_2" }
	n["ea_fl_k_with"] = { "who": "speaker", "bg": "assembly_in_session", "t": "Then it stays sealed, here as there. The Assembly thanks Keeper Asha, who will not hear of this for nineteen days.", "to": "ea_fl_2" }
	n["ea_fl_2"] = { "who": "speaker", "bg": "assembly_in_session", "t": "Delegates may question the witness. Delegate Voss and Delegate Tanaka have each asked for two minutes. Neither has ever in their life taken two minutes.", "ch": [
		{ "t": "I'll take their questions.", "to": "!mini:fdebate>ea_fl_3" },
		{ "t": "I'll say what I came to say. Then let them vote.", "to": "ea_fl_3" }] }
	n["ea_fl_3"] = { "branch": [["ea_truth", "ea_fl_relic"], ["", "ea_fl_rec"]] }
	n["ea_fl_relic"] = { "who": "speaker", "bg": "assembly_in_session", "t": "The witness has asked to say something that is not on the order paper. I am told it concerns the relic. I am told I will not like it. Proceed.", "ch": [
		{ "t": "Tell them what the rim says. All of it.", "set": ["ea_told", "ea_p+1"], "to": "ea_fl_told" },
		{ "t": "Say nothing. Let Noor publish it properly.", "to": "ea_fl_rec" }] }
	n["ea_fl_told"] = { "who": "sys", "bg": "assembly_in_session", "t": [
		"You tell them. That it is not Asterian. That it was a warning, left for whoever came next; that we were next; that we carried it home unread and then did the very thing it warned of.",
		"The silence in the chamber is not shock. It is four hundred people doing the same sum."], "ch": [
		{ "t": "Move that it be taken back to Asterion.", "set": ["ea_rel_motion=return"], "to": "ea_fl_rec" },
		{ "t": "Move that the bell come off, and it be read aloud.", "set": ["ea_rel_motion=keep"], "to": "ea_fl_rec" },
		{ "t": "Move nothing. They needed to know. That's all.", "to": "ea_fl_rec" }] }
	n["ea_fl_rec"] = { "who": "speaker", "bg": "assembly_in_session", "t": "And the question itself, Ambassador. You have heard both motions, and you have been where they point. What do you ask this Assembly to do?", "ch": [
		{ "t": "Carry Voss's motion. Send fifty. Meet every world.", "set": ["ea_rec=expand"], "to": "ea_fl_vote" },
		{ "t": "Carry Tanaka's motion. Close it. We are not ready.", "set": ["ea_rec=withdraw"], "to": "ea_fl_vote" },
		{ "t": "Neither. Stay small. Go when asked; leave when asked.", "set": ["ea_rec=guest"], "to": "ea_fl_vote" },
		{ "t": "Neither. Go with the Meridian beside us, or not at all.", "if": "protocol==yes", "set": ["ea_rec=protocol"], "to": "ea_fl_vote" }] }
	n["ea_fl_vote"] = { "who": "sys", "bg": "the_vote", "set": ["tally:vote"], "t": "The Speaker puts the question. Four hundred lights come on above the dais, one at a time. You find that you cannot watch. You watch.", "to": "ea_fl_res" }
	n["ea_fl_res"] = { "branch": [["earth==expand & ea_won", "ea_r_exp_w"], ["earth==expand", "ea_r_exp_l"], ["earth==withdraw & ea_won", "ea_r_wd_w"], ["earth==withdraw", "ea_r_wd_l"], ["earth==guest", "ea_r_guest"], ["earth==protocol", "ea_r_prot"], ["", "ea_r_steady"]] }
	n["ea_r_exp_w"] = { "who": "speaker", "bg": "the_vote", "t": "The ayes have it. Delegate Voss's motion is carried. Fifty ships. The Ambassador is thanked, and warned: the Assembly will expect to see the Ambassador's name on the training roster.", "to": "ea_fl_rel" }
	n["ea_r_exp_l"] = { "who": "speaker", "bg": "the_vote", "t": "Delegate Voss's motion is carried, against the witness's advice. This Assembly heard what the Meridian took this year, and it was afraid. Fear is also a vote. Fifty ships.", "to": "ea_fl_rel" }
	n["ea_r_wd_w"] = { "who": "speaker", "bg": "the_vote", "t": "Delegate Tanaka's motion is carried. The Outreach Service is closed. The Ambassador is thanked by this Assembly. There will not be another.", "to": "ea_fl_rel" }
	n["ea_r_wd_l"] = { "who": "speaker", "bg": "the_vote", "t": "Delegate Tanaka's motion is carried, against the witness's advice. This Assembly read your year, Ambassador, and counted what it cost. The Outreach Service is closed.", "to": "ea_fl_rel" }
	n["ea_r_guest"] = { "who": "speaker", "bg": "the_vote", "t": "Both motions fall. The witness's own is carried, by nine votes: one small Service, which goes when it is asked and leaves when it is asked. Delegate Ruiz's nine.", "to": "ea_fl_rel" }
	n["ea_r_prot"] = { "who": "speaker", "bg": "the_vote", "t": "Both motions fall. This Assembly resolves, by four votes, that no world shall meet only one of us. The Meridian's envoy is in the gallery. She is, I observe, no longer sitting still.", "to": "ea_fl_rel" }
	n["ea_r_steady"] = { "who": "speaker", "bg": "the_vote", "t": "Neither motion is carried. Nor is the witness's. This Assembly is tied, and the chair votes for what exists. One ship. One ambassador. One more year.", "to": "ea_fl_rel" }
	n["ea_fl_rel"] = { "branch": [["relic==returned", "ea_fl_rel_ret"], ["relic==read", "ea_fl_rel_read"], ["", "ea_fl_end"]] }
	n["ea_fl_end"] = { "who": "sys", "bg": "the_vote", "t": "The gavel, once. It is over. Four hundred people are standing up, and somebody in the back row of the gallery is blocking the view.", "to": "!end:earth" }
	n["ea_fl_rel_ret"] = { "who": "speaker", "bg": "the_vote", "t": "And on the relic. Carried, without a count. It was never ours to keep. The Ambassador brought the news; the Ambassador will take it back. Asterion is nineteen days away. We are two hundred years late.", "to": "ea_fl_end" }
	n["ea_fl_rel_read"] = { "who": "speaker", "bg": "the_vote", "t": "And on the relic. Carried. The bell comes off. It will be read aloud in this chamber once a year, by the youngest delegate, for as long as there is a chamber.", "to": "ea_fl_end" }


	n["e_decks0"] = { "who": "quill", "t": "The other rooms are down there, Ambassador. They're shut up for take-off, and I've tied down whatever was going to roll. I'll open them as soon as we're away.", "to": "" }
	n["e_decks"] = { "branch": [["!launched", "e_decks0"], ["ladder_seen", "e_decks2"], ["", "e_decks1"]] }
	n["e_decks1"] = { "who": "sys", "set": ["ladder_seen"], "t": "A ladder-well in the deck plates, aft of the hatch. The Wren has more rooms than she admits to.", "ch": [
		{ "t": "The garden.", "to": "!warp:wgarden,12,14.2,u" },
		{ "t": "The gallery.", "to": "!warp:wgallery,12,14.2,u" },
		{ "t": "The galley.", "to": "!warp:wgalley,12,14.2,u" },
		{ "t": "The observation blister.", "to": "!warp:wobs,12,14.2,u" },
		{ "t": "Stay here.", "to": "" }] }
	n["e_decks2"] = { "who": "sys", "t": "The ladder-well. Which room?", "ch": [
		{ "t": "The garden.", "to": "!warp:wgarden,12,14.2,u" },
		{ "t": "The gallery.", "to": "!warp:wgallery,12,14.2,u" },
		{ "t": "The galley.", "to": "!warp:wgalley,12,14.2,u" },
		{ "t": "The observation blister.", "to": "!warp:wobs,12,14.2,u" },
		{ "t": "Stay here.", "to": "" }] }
	n["e_ladder_wgarden"] = { "who": "sys", "t": "The ladder. Which room?", "ch": [
		{ "t": "The gallery.", "to": "!warp:wgallery,12,14.2,u" },
		{ "t": "The galley.", "to": "!warp:wgalley,12,14.2,u" },
		{ "t": "The observation blister.", "to": "!warp:wobs,12,14.2,u" },
		{ "t": "Up to the main deck.", "to": "!warp:ship,7.0,13.2,d" },
		{ "t": "Stay here.", "to": "" }] }
	n["e_ladder_wgallery"] = { "who": "sys", "t": "The ladder. Which room?", "ch": [
		{ "t": "The garden.", "to": "!warp:wgarden,12,14.2,u" },
		{ "t": "The galley.", "to": "!warp:wgalley,12,14.2,u" },
		{ "t": "The observation blister.", "to": "!warp:wobs,12,14.2,u" },
		{ "t": "Up to the main deck.", "to": "!warp:ship,7.0,13.2,d" },
		{ "t": "Stay here.", "to": "" }] }
	n["e_ladder_wgalley"] = { "who": "sys", "t": "The ladder. Which room?", "ch": [
		{ "t": "The garden.", "to": "!warp:wgarden,12,14.2,u" },
		{ "t": "The gallery.", "to": "!warp:wgallery,12,14.2,u" },
		{ "t": "The observation blister.", "to": "!warp:wobs,12,14.2,u" },
		{ "t": "Up to the main deck.", "to": "!warp:ship,7.0,13.2,d" },
		{ "t": "Stay here.", "to": "" }] }
	n["e_ladder_wobs"] = { "who": "sys", "t": "The ladder. Which room?", "ch": [
		{ "t": "The garden.", "to": "!warp:wgarden,12,14.2,u" },
		{ "t": "The gallery.", "to": "!warp:wgallery,12,14.2,u" },
		{ "t": "The galley.", "to": "!warp:wgalley,12,14.2,u" },
		{ "t": "Up to the main deck.", "to": "!warp:ship,7.0,13.2,d" },
		{ "t": "Stay here.", "to": "" }] }
	n["ewr_planters"] = { "who": "sys", "t": "Lettuce, beans, tomatoes, chard. The Wren has fed five ambassadors from these trays. The tomato vine is, strictly speaking, older than you are.", "to": "" }
	n["ewr_bench"] = { "who": "sys", "t": "The potting bench. A trowel, a can, a row of empty pots. A card in an old hand: 'One from each place. Ask first.'", "to": "" }
	n["ewr_pl_a"] = { "who": "sys", "t": "Glowmoss from Lowtide, in a pot with a hood on it. Instructions, in a child's hand: 'DARK. Then MORE dark.'", "to": "" }
	n["ewr_pl_b"] = { "who": "sys", "t": "An ember-leaf from Kiln. It only grows in ash. Quill has been burning the drafts of old reports for it.", "to": "" }
	n["ewr_pl_c"] = { "who": "sys", "t": "A ribbon of kelp from Halcyon Deep, in a jar. When the engines change pitch, it leans towards the sound.", "to": "" }
	n["ewr_pl_d"] = { "who": "sys", "t": "A canyon cactus from Gala, wearing a very small rosette. 'Best in Show (Small).' It was the only entry. It has not been told.", "to": "" }
	n["ewr_pl_e"] = { "who": "sys", "t": "The seed that was put in your hand on Verdance, grown. It glows at dusk, ship's time. It has never once done it while you were looking straight at it.", "to": "" }
	n["ewr_pl_f"] = { "who": "sys", "t": "A river fern from Sedge. It droops if it is given water from the wrong city. Quill has stopped telling it which is which.", "to": "" }
	n["ewr_gallery"] = { "who": "sys", "t": "The gallery. Twelve niches, each with its own lamp. The last ambassador left them all empty, on purpose. The log says only: 'Yours.'", "to": "" }
	n["ewr_k_reedknot"] = { "who": "sys", "t": "A reed knot from Sedge. Two cords, two cities, one knot. It can be untied. So far, nobody has.", "to": "" }
	n["ewr_k_shellhat"] = { "who": "sys", "t": "A shell from Lowtide on a cord, painted with a spiral by somebody small. It still smells, faintly, of low tide.", "to": "" }
	n["ewr_k_tally"] = { "who": "sys", "t": "A tally slate from Kiln. Five strokes. You were not told what was being counted, and you did not ask twice.", "to": "" }
	n["ewr_k_feather"] = { "who": "sys", "t": "A feather from Halcyon Deep: white, tipped with coral. Shed, not plucked. The giver was very clear about that.", "to": "" }
	n["ewr_k_rosette"] = { "who": "sys", "t": "A rosette from the Thousand-Stall Fair. Quill's says BEST ROBOT. This one says PARTICIPANT.", "to": "" }
	n["ewr_k_glowseed"] = { "branch": [["cs_seed", "ewr_k_seed_c"], ["", "ewr_k_seed_g"]] }
	n["ewr_k_seed_c"] = { "who": "sys", "t": "The husk of the seed from Verdance. What was inside it is in a pot on Concord Station, being written about at length.", "to": "" }
	n["ewr_k_seed_g"] = { "who": "sys", "t": "The husk of the seed from Verdance. What was inside it is in the garden, one deck along.", "to": "" }
	n["ewr_k_knitting"] = { "who": "sys", "t": "One small mitten from Tycho Relay. They are knitted one at a time. 'The other is for when you come back.'", "to": "" }
	n["ewr_k_icechip"] = { "who": "sys", "t": "A chip of Brink's ice in a stoppered bottle. It has not melted. It was not a gift. It was, you were told firmly, 'a sample'.", "to": "" }
	n["ewr_k_harmonica"] = { "who": "sys", "t": "A harmonica from Ember Dock. It plays in one key. So, its owner said, did he.", "to": "" }
	n["ewr_k_cup"] = { "who": "sys", "t": "A clay cup, chipped at the rim. Thessaly's. Quill keeps turning it so that the chip shows.", "to": "" }
	n["ewr_k_chart"] = { "who": "sys", "t": "Flea's chart. Three mountains, a sun with a hoop. In capitals: DONT GO. OR GO AND TELL ME.", "to": "" }
	n["ewr_k_medal"] = { "who": "sys", "t": "The Assembly's medal. They give one to every ambassador who comes home. Quill has the other four names by heart.", "to": "" }
	n["ewr_kettle"] = { "who": "sys", "t": "The kettle. Its label says KETTLE, in a previous ambassador's hand, as if there had once been a dispute.", "to": "" }
	n["ewr_jars"] = { "who": "sys", "t": "Spice jars: eighty years of them, labelled in five different hands. The newest label is yours. It says '?'.", "to": "" }
	n["ewr_table"] = { "who": "sys", "t": "The galley table seats four. It has only ever needed to seat one, and a robot who says it does not sit.", "to": "" }
	n["ewr_scope"] = { "who": "sys", "t": "The telescope. Brass, older than the ship. Through it the nearest light is only a light. You know better than that now.", "to": "" }
	n["ewr_lounger"] = { "who": "sys", "t": "Two loungers. One has a dent in it the exact shape of a survey unit that says it does not sit.", "to": "" }
	return n



static func ending(_w: String, s: Dictionary) -> Dictionary:
	var c: Array = []
	var o := str(s.get("earth", "steady"))
	var won: bool = s.get("ea_won", false)
	var title: String = str({ "expand": "Fifty Ships", "withdraw": "The Last Ambassador", "guest": "Go When Asked", "protocol": "Both of Us", "steady": "One More Year" }.get(o, "One More Year"))
	if o == "expand":
		c.append(["sys", "Within the year there are fifty ships on the field where there was one. They are cream and gold and new, and not one of them pulls to starboard. " + ("You teach the first class yourself. You begin with the chair in the hearing room." if won else "You are asked to bless the launch. You go, and say again what you said on the floor, to people who are already looking up."), "envoys_fleet"])
	elif o == "withdraw":
		c.append(["sys", "The Wren is flown to the Academy lawn and bolted down. Children climb on her. " + ("You asked for this. On some evenings you are sure that you were right." if won else "You did not ask for this.") + " In a museum case, the star map's lights go on pulsing. Nobody has worked out how to turn them off.", "homecoming"])
	elif o == "guest":
		c.append(["sys", "One Service, small on purpose. A second line is cut over the Academy gate, under the old one: GO WHEN ASKED. LEAVE WHEN ASKED. The masons charged by the letter. Okonkwo paid without a word, and Hale paid half.", "the_vote"])
	elif o == "protocol":
		c.append(["sys", "No world meets only one of us. The first joint landing is a disaster: two envoys, two gifts, one very confused people, who choose neither. Thessaly sends you the report with one line added. 'They looked at both of us. It worked.'", "two_envoys"])
	else:
		c.append(["sys", "One ship. One ambassador. One more year. The Assembly could not decide what humanity is for; so, for now, it is for this. One small ship that pulls slightly to starboard when she is happy.", "the_vote"])
	var rel := str(s.get("relic", "unread"))
	if rel == "returned":
		c.append(["sys", ("The disc travels in the Wren's cradle, with one gap in its rim that isn't dark any more." if s.get("ea_set", false) and not s.get("ea_lent", false) else "The disc travels in the Wren's cradle, beside the thumb of glass that started all this." if s.get("has_relic", false) and not s.get("frag_gone", false) else "The disc travels in the Wren's cradle, where a thumb of glass used to.") + " On Asterion there is a plinth, two hundred years empty, that the Asterians never took down. Nobody on Earth knew. They had kept its place.", "the_relic"])
	elif rel == "read":
		c.append(["sys", "The bell comes off for good. Once a year the youngest delegate reads the rim aloud, as far as it goes. WHEN THEY ASK YOU TO GO, GO. Some years there is a new word. Somebody, somewhere, has brought a piece home.", "the_relic"])
	elif rel == "published":
		c.append(["sys", "Noor publishes in the spring. Sixty pages, nine of them footnotes. The Assembly reads it the way it read your reports: late, and carefully, and in private.", "the_relic"])
	else:
		c.append(["sys", "Under its bell in the Archive, the relic keeps its own counsel. One gap in its rim is the exact shape of something you carried all year, and never brought to look.", "quiet_wall"])
	if int(s.get("ea_lvl", 0)) >= 3 or s.get("tessera", false):
		c.append(["quill", "Three peaks under a ringed sun. It is on the map now, Ambassador. Nobody has asked us to go there. I have noticed that this has never yet stopped you looking at a light.", "space_transit"])
	if s.get("ea_sefa_done", false):
		var sf := str(s.get("sefa", "listen"))
		var first: String = str({ "listen": "His first report home is one line: 'I asked. They're still telling me.'", "fix": "His first report runs to fifty-two pages and nine repairs. You write back two words: 'Who asked?' The second report is shorter.", "book": "His first report is flawless. You write back: 'And what did they want?' The second report is better." }.get(sf, ""))
		if o == "withdraw":
			c.append(["sys", "Sefa Tuilagi graduates into a Service that no longer exists. He goes anyway: a teacher's post on Brink, at his own request and his own expense. " + first, "campus_dawn"])
		else:
			c.append(["sys", "Candidate Tuilagi is sworn in the spring, in a uniform that finally fits. " + first, "campus_dawn"])
	if s.get("ea_dinner", false):
		var h := str(s.get("home", "unsure"))
		if h == "stay":
			c.append(["sys", "You sleep for fourteen hours in a room that was made up the whole year. Your mother has told the neighbours. Your father reads you your own reports at breakfast, doing the voices.", "family_table"])
		elif h == "go":
			c.append(["sys", "Your mother packs soup that will not survive transit. Your father walks you down to the field and says nothing sincere, at length. You write longer letters, after that.", "family_table"])
		else:
			c.append(["sys", "You stay until you know. It takes a season. Nobody asks. The room was made up the whole time.", "family_table"])
	c.append(["quill", "There are five names on the panel by my alcove now, Ambassador. I had yours cut while you were on the floor. I did not want to wait for the result. I have logged the year. I have logged that I would do it again.", "space_transit"])
	var rec := str(s.get("ea_rec", ""))
	var recs: String = str({ "expand": "send fifty", "withdraw": "close the Service", "guest": "go when asked", "protocol": "go together" }.get(rec, "none"))
	var lines := [
		"You asked them to: " + recs + (" (carried)" if won else " (not carried)"),
		"The relic: " + str({ "returned": "going home to Asterion", "read": "read aloud", "published": "published by Noor", "unread": "under its bell" }.get(rel, "under its bell")),
		"The rim: " + ("%d of 3 lines read" % int(s.get("ea_lvl", 0)) if s.get("ea_truth", false) else "not seen"),
		"Sefa Tuilagi: " + (str({ "listen": "asks first", "fix": "fixes first", "book": "by the book" }.get(str(s.get("sefa", "")), "met")) if s.get("ea_sefa_done", false) else "not met"),
		"Home: " + (str({ "stay": "staying", "go": "going back out", "unsure": "undecided" }.get(str(s.get("home", "")), "")) if s.get("ea_dinner", false) else "no dinner"),
	]
	var out_lines := []
	for l in lines:
		out_lines.append(str(l))
	return { "cards": c, "lines": out_lines, "head": "EARTH: THE RECALL", "title": title, "scene": "the_vote" }
