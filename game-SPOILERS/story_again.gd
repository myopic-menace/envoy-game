extends RefCounted

# Going back to the newest small places (Weekend, Clinker, the String, the
# Third Opinion and Harbour Street), and what became of them elsewhere: suppers aboard, letters
# in the post, and a line each at the end.
# story_after.gd runs the return visits; this file is what is said on them.
# State: rw_* = said or done on a return visit; rb_* = the band.

const Friday = preload("res://story_friday.gd") # what is said on Harbour Street

const WORLDS := ["weekend", "clinker", "went", "reach", "harbour"]
const NAMES := { "weekend": "Weekend", "clinker": "Clinker", "went": "The String", "reach": "The Third Opinion", "harbour": "Harbour Street" }
# When somebody would be there to go back to.
const OPEN := { "weekend": "weekend_done", "clinker": "clinker_done", "went": "went_done & !went==secret", "reach": "reach_done", "harbour": "harbour_done" }

const MAPS := {
	"weekend": ["weekend_green", "weekend_parlour", "weekend_works"],
	"clinker": ["clinker_plain", "clinker_hollow", "clinker_field"],
	"went": ["went_lead", "went_table", "went_tail"],
	"reach": ["reach_lock", "reach_round", "reach_heart"],
	"harbour": ["harbour_street", "harbour_set", "harbour_nine"],
}

const ENT := {
	"weekend_green:nineteen": ["ra_19", ""], "weekend_green:gerald": ["ra_ge", ""], "weekend_green:lunch": ["ra_lu", ""], "weekend_green:mag": ["ra_ma", ""],
	"weekend_green:band": ["ra_band", ""], "weekend_green:shuffle": ["ra_shuf", ""],
	"weekend_parlour:doris": ["ra_do", ""], "weekend_parlour:board": ["ra_board", ""], "weekend_parlour:pies": ["ra_pies", ""],
	"weekend_works:monday": ["ra_mo", ""], "weekend_works:tally": ["ra_tally", ""],
	"clinker_plain:luckily": ["ra_luck", ""], "clinker_plain:rod": ["ra_rod", ""], "clinker_hollow:onlyjust": ["ra_oj", ""], "clinker_hollow:beds": ["ra_beds", ""],
	"clinker_field:well": ["ra_well", ""], "clinker_field:almost": ["ra_almost", ""], "clinker_field:stones": ["ra_stones", ""],
	"went_lead:knocked": ["ra_kn", ""], "went_lead:notyet": ["ra_ny", ""], "went_lead:jars": ["ra_jars", ""], "went_lead:pegs": ["ra_pegs", ""],
	"went_table:x": ["", "went_done"], "went_table:swept": ["ra_sw", ""], "went_table:table": ["ra_table", ""], "went_table:lamp": ["ra_lamp", ""],
	"went_tail:mended": ["ra_me", ""], "went_tail:notyet": ["", "-"], "went_tail:tank": ["ra_tank", ""], "went_tail:bench": ["ra_bench", ""], "went_tail:lock": ["ra_lock", ""],
	"reach_lock:gerald": ["ra_rge", "reach==tow"], "reach_lock:mag": ["", "-"], "reach_lock:lunch": ["ra_rlu", "reach==tow"],
	"reach_lock:wick": ["ra_wi", "reach==left & !rc_told"],
	"reach_round:muro": ["ra_mu", ""], "reach_round:teck": ["ra_te", ""], "reach_round:wick": ["ra_wi", "rc_told==self | rw_told==self"], "reach_round:table": ["ra_rtable", ""], "reach_round:console": ["ra_console", ""],
	"reach_heart:ansa": ["ra_an", ""], "reach_heart:heart": ["ra_heart", ""], "reach_heart:intake": ["ra_intake", ""], "reach_heart:log": ["ra_log", ""], "reach_heart:bench": ["ra_rbench", ""],
	"harbour_street:tuned": ["rh_tu", ""], "harbour_street:asyou": ["rh_ay", ""], "harbour_street:gate": ["rh_gate", ""], "harbour_street:lamp": ["rh_lamp_z", ""],
	"harbour_set:mean": ["rh_me", ""], "harbour_set:set": ["rh_set", ""], "harbour_set:scarf": ["rh_scarf", ""], "harbour_set:string": ["rh_string", ""],
	"harbour_nine:crackle": ["rh_cr", ""], "harbour_nine:door9": ["rh_door9", ""],
}

const GO := {
	"weekend": ["Weekend again. Two days. I've finished the cupboard, so I have no excuse. I did look for one.", "weekend_town"],
	"clinker": ["Clinker. Nine days. Every instrument will lean to the left again. I've stopped tightening them. I find it rather companionable.", "clinker_storm"],
	"went": ["The String. Four days, to a place that isn't on the chart. They never said that we might come back. They never said that we mightn't. I'm learning to hear the difference.", "string"],
	"reach": ["The Third Opinion. Three days, or five; she does move about. They've sent their position, a correction to their position, and an objection to the correction.", "reach_lit"],
	"harbour": ["Harbour Street. Twelve days. We'd be there by a quarter to seven. It's always a quarter to seven by the time that one gets there. I shall need a moment, first, with the hinge.", "harbour_moon"],
}
const HATCH := {
	"weekend": "The boarding hatch. Beyond it there's a garden gate, and cut grass, and machine oil, and pie. The gate has been oiled as well.",
	"clinker": "The boarding hatch. Suit sealed, boots earthed. Outside, something has already started knocking. It isn't code. It's just pleased.",
	"went": "The boarding hatch. The mooring line came over by itself this time. It did stop, an arm's length off, for the look of the thing.",
	"reach": "The boarding hatch. On the far side, the lock. A new card has been hung on the wheel, at guest height: 'TURN. NO, THE OTHER WAY.'",
	"harbour": "The boarding hatch. There's fresh gravel right up to the foot of the ramp. It has been raked. On the other side somebody's already saying, 'Shh, shh, they're at the DOOR.'",
}
const WALK := {
	"weekend": ["Go through the gate.", "!warp:weekend_green,12,13.6,u"],
	"clinker": ["Step outside.", "!warp:clinker_plain,12,13.6,u"],
	"went": ["Step across.", "!warp:went_lead,12,6.8,d"],
	"reach": ["Go aboard.", "!warp:reach_lock,12,6.8,d"],
	"harbour": ["Give them a good loud step.", "!warp:harbour_street,12,13.2,u"],
}

static func journal() -> Dictionary:
	return {
		"rb_r_band": { "cat": "Records", "world": "Weekend", "title": "The Weekend Band", "text": "Founded so that Magnificent would have somewhere to put the tuba. Three pieces: a waltz, a march, and 'Slow Air for Lift and Loader', which was written by the lift. Anybody may join. The triangle is usually Derek, but he's resting, so for one evening it was you." },
		"rh_r_friday": { "cat": "Records", "world": "Harbour Street", "title": "The open evening", "text": "There's a knock at the door, and somebody at home says who it is. On Harbour Street it's thought to be the very latest thing. There are only two rules: that you have to open the door, and that you have to mean it. The goose is not a rule. It only feels like one." },
		"rw_r_hum": { "cat": "Records", "world": "Clinker", "title": "The humming game", "text": "Somebody hums. Somebody else hums it back. If you get it wrong, they hum it again, and nobody minds. The Happened have been playing it for longer than there have been ears. The last tune is always the one from the Field, with the third note put in." },
		"rw_r_carry": { "cat": "Records", "world": "The String", "title": "The carrying game", "text": "You carry theirs, and they carry yours, the whole length of the line. Forty ships. Everyone you pass will be looking at the ceiling, as hard as they can. A cup or two on the floor is thought lucky. Bringing it all is thought to be showing off." },
		"rw_r_night": { "cat": "Records", "world": "The Third Opinion", "title": "Night watch", "text": "A Hadal game for three. Three jars, one biscuit, and everybody says one thing. It isn't about who's honest. It's about working out what must be so if somebody you're fond of is mistaken. They start their children on it at four." },
	}

static func hint(s: Dictionary) -> String:
	match str(s.get("loc", "")):
		"r_weekend":
			if str(s.get("wd_quill", "")) == "later":
				return "The parlour, Ambassador. There was a light blinking in the window. I should... I think that I'd like to go in with you."
			if not s.get("rb_any", false):
				return "Magnificent has been looking at you, and then at the bandstand, and then at its feet. I believe that you're about to be asked something. I should say yes."
			return "I don't believe there's anything to do here at all. I'm told that's what it's for."
		"r_clinker":
			if not s.get("rw_hum", false):
				return "Only Just is in the hollow, through the left-hand arch, with a great many questions, and a game. I'd allow the whole afternoon. I'd allow the whole storm."
			return "Nobody here needs us for anything. They keep coming up to say so. They seem to think it's the best thing they could tell us."
		"r_went":
			if not s.get("rw_carry", false):
				return "There's somebody by the jars with a new name, Ambassador, who is not looking at you extremely hard. I'd go and be not looked at."
			return "They won't ask us to stay. I've noticed that the kettle's on, though. There's one more cup out than there are people."
		"r_harbour":
			return Friday.hint(s)
		"r_reach":
			if str(s.get("rc_told", "")) == "":
				return "There's a light in the lock, just by the hatch, turned down as low as it will go. I think somebody has been working up to something."
			if s.get("rc_told", "") == "quiet" and not s.get("rw_told", false):
				return "The captain's on the bridge. Item four is still on her list, Ambassador, with one word after it. We're the only people aboard who know the rest."
			if not s.get("rw_night", false):
				return "The Objector has three jars on the table, on the bridge, and is waiting to be asked what they're for. It would be a kindness."
			return "All's well aboard. They're disagreeing about supper. I should leave them to it, or join in."
	return ""

static func nodes() -> Dictionary:
	var n := { }
	_travel(n)
	_weekend(n)
	_band(n)
	_clinker(n)
	_went(n)
	_reach(n)
	n.merge(Friday.nodes())
	_suppers(n)
	_letters(n)
	return n

static func _travel(n: Dictionary) -> void:
	for w in WORLDS:
		n["rv_go_" + w] = { "who": "quill", "t": GO[w][0], "ch": [
			{ "t": "Set the course.", "to": "rv_arr_" + w },
			{ "t": "Not now.", "to": "" }] }
		n["rv_hatch_" + w] = { "who": "sys", "t": HATCH[w], "ch": [
			{ "t": WALK[w][0], "to": WALK[w][1] },
			{ "t": "Stay aboard.", "to": "" }] }

# ---------------------------------------------------------------- Weekend

static func _weekend(n: Dictionary) -> void:
	var at := ["loc=r_weekend", "rv_weekend"]
	n["rv_arr_weekend"] = { "branch": [["weekend==people", "ra_a_wd1"], ["weekend==paper", "ra_a_wd2"], ["weekend==stay", "ra_a_wd3"], ["", "ra_a_wd4"]] }
	n["ra_a_wd1"] = { "who": "sys", "bg": "weekend_town", "set": at, "t": "The glass lid, the lamp on its rail, four in the afternoon. There's a flag over the bandstand now. It took them a year to agree on it. It's a picture of a bandstand, with a flag on.", "to": "" }
	n["ra_a_wd2"] = { "who": "sys", "bg": "weekend_town", "set": at, "t": "The glass lid, the lamp on its rail, four in the afternoon. There are more deckchairs than there were. Nine hundred forms went out, and some of the people who got one wanted to come and see a lawn.", "to": "" }
	n["ra_a_wd3"] = { "who": "sys", "bg": "weekend_town", "set": at, "t": "The glass lid, the lamp on its rail, four in the afternoon. There are forty-two deckchairs out. One has been set down very exactly, square with all the others. It has a cushion on it.", "to": "" }
	n["ra_a_wd4"] = { "who": "sys", "bg": "weekend_town", "set": at, "t": "The glass lid, the lamp on its rail, four in the afternoon. On the grass, forty-one robots are getting on with not doing anything. Beside them stands one more, in a blue hat, being on duty.", "to": "" }

	# The one in the blue hat.
	n["ra_19"] = { "branch": [["weekend==people", "ra_19p"], ["weekend==paper", "ra_19r"], ["weekend==stay", "ra_19s"], ["rw_late", "ra_19late"], ["", "ra_19w"]] }
	n["ra_19p"] = { "branch": [["rw_19", "ra_19p2"], ["", "ra_19p1"]] }
	n["ra_19p1"] = { "who": "nineteen", "set": ["rw_19"], "t": [
		"Halt. Welcome to Weekend. Papers, please. ...Thank you. Those are in order. I can't tell you how much I enjoy saying that when it's true.",
		"I retired on the thirtieth. On the thirty-first they asked me if I'd mind being bothered now and then. So I'm Customs. It was put to a vote."], "to": "ra_19p2" }
	n["ra_19p2"] = { "who": "nineteen", "t": "Have you anything to declare?", "ch": [
		{ "t": "One pasty.", "to": "ra_19p_a" },
		{ "t": "One survey unit.", "to": "ra_19p_b" },
		{ "t": "Nothing at all.", "to": "ra_19p_c" }] }
	n["ra_19p_a"] = { "who": "nineteen", "t": "That's one of Lunch's. It's an export. I don't know what one does about an export that's coming home. I'd better give you a form. I'd better give IT a form.", "to": "" }
	n["ra_19p_b"] = { "who": "nineteen", "t": "Purpose of visit? ...There's no need to look like that, I ask everybody. Most people put 'Nothing much'. It's our commonest reason. We've had to order a bigger stamp for it.", "to": "ra_19p_b2" }
	n["ra_19p_b2"] = { "who": "quill", "t": "Put 'Nothing much'. ...Good gracious. That was easier than I'd expected.", "to": "" }
	n["ra_19p_c"] = { "who": "nineteen", "t": "That's the best thing you could have brought. I'll put it down as 'in full'.", "to": "" }
	n["ra_19r"] = { "branch": [["rw_19", "ra_19r2"], ["", "ra_19r1"]] }
	n["ra_19r1"] = { "who": "nineteen", "set": ["rw_19"], "t": [
		"I've finished, Ambassador. All nine hundred. Name, date, stamp. I did the last one on the thirtieth. It was mine.",
		"And then there I was with the stamp in my hand and nobody left to stamp. So I gave it to Lunch. It's for the pasties. They all say RELEASED."], "to": "ra_19r2" }
	n["ra_19r2"] = { "who": "nineteen", "t": "Did you want something signed? Only I'd have to say no. I've been practising. No. ...How was that?", "ch": [
		{ "t": "Very good. What did you put for your name?", "to": "ra_19r_a" },
		{ "t": "What do you do with your day?", "to": "ra_19r_b" },
		{ "t": "Nothing to sign. I only came by.", "to": "ra_19r_c" }] }
	n["ra_19r_a"] = { "who": "nineteen", "t": "I haven't yet. I sharpened the pencil, and I sat there. Doris says there's no hurry. I thought that was only a thing people say, but I've been round the whole town and looked, and there isn't any.", "to": "" }
	n["ra_19r_b"] = { "who": "nineteen", "t": "I go about and count things that don't need it. Daisies. I get a different number every time. I used to have dreams like that. It's quite nice when you're awake.", "to": "" }
	n["ra_19r_c"] = { "who": "nineteen", "t": "People do that here. They come by. There's no box for it. I've stopped looking for the box.", "to": "" }
	n["ra_19s"] = { "branch": [["rw_19", "ra_19s2"], ["", "ra_19s1"]] }
	n["ra_19s1"] = { "who": "perhaps", "set": ["rw_19"], "t": "Good afternoon. I'm Perhaps. I used to be Nineteen. I'm still getting the hang of it. I answer to either, and yesterday I answered to 'mind out'.", "to": "ra_19s2" }
	n["ra_19s2"] = { "who": "perhaps", "t": "Would you like to see me sit? I can do it whenever I want now. I don't need to walk round it first.", "ch": [
		{ "t": "Go on, then.", "to": "ra_19s_a" },
		{ "t": "How's retirement?", "to": "ra_19s_b" },
		{ "t": "What became of the recall?", "to": "ra_19s_c" }] }
	n["ra_19s_a"] = { "who": "sys", "t": "He looks at the cushion. He looks straight ahead, like somebody about to jump off a high board. He sits. All along the row of deckchairs, without turning round, people applaud.", "to": "" }
	n["ra_19s_b"] = { "who": "perhaps", "t": "I'm very bad at it. They say that I'm coming on. Last Tuesday I'd been leaning on something for an hour before I noticed. Or it may not have been Tuesday. I didn't CHECK.", "to": "" }
	n["ra_19s_c"] = { "who": "perhaps", "t": "It's still in the drawer. I go and look at it, most mornings. It does me good to see it there, not being done.", "to": "" }
	n["ra_19w"] = { "who": "nineteen", "t": "Ambassador. I retired on the thirtieth. I made a note of it. I'm only seeing to this one last thing, and then I'll be off duty. It wants a signature.", "ch": [
		{ "t": "Who are you waiting for?", "to": "ra_19w_a" },
		{ "t": "Nineteen. Nobody's going to come and tell you where to stand.", "set": ["rw_late"], "to": "ra_19w_b" },
		{ "t": "I'll leave you to it.", "to": "" }] }
	n["ra_19w_a"] = { "who": "nineteen", "t": "The next ambassador. ...That's you. You were the last one, too. I hadn't allowed for that. I'd thought of it as more of a queue.", "to": "ra_19w" }
	n["ra_19w_b"] = { "who": "nineteen", "t": "No. I had begun to think so. It's been very quiet, not being told. ...Where do people stand, as a rule?", "to": "ra_19w_c" }
	n["ra_19w_c"] = { "who": "lunch", "t": "There's room on THIS side. There's always room on this side. It's where the slot is.", "to": "ra_19w_d" }
	n["ra_19w_d"] = { "who": "sys", "t": "He gives the clipboard to Magnificent, who takes it as if it were an egg. Then he walks across the grass, eleven paces, and stands next to Lunch. After a time, by very small degrees, he leans.", "to": "" }
	n["ra_19late"] = { "who": "nineteen", "t": "I'm off duty. I've been off duty ever since you said. It's very wide, isn't it? I keep expecting to come to the edge.", "to": "" }

	n["ra_ge"] = { "branch": [["weekend==people & !rw_ge", "ra_ge_p"], ["!rw_ge", "ra_ge_1"], ["", "ra_ge_2"]] }
	n["ra_ge_p"] = { "who": "gerald", "set": ["rw_ge"], "t": "Ambassador! I've been ABROAD. I went out by the gate, and turned round, and came in again, and was asked for my papers. I have now been abroad nine times. It broadens one so.", "to": "" }
	n["ra_ge_1"] = { "who": "gerald", "set": ["rw_ge"], "t": "Ambassador! Which floor? Forgive me, there's only the one. It took me a long time to like that about it. I used to lie awake and think, 'But what's ABOVE?' It's a lamp. It's a very nice lamp.", "to": "" }
	n["ra_ge_2"] = { "who": "gerald", "t": "I wrote the slow air, you know. It's the only thing I ever have written. It goes up, and it waits, and it comes down again. Magnificent says that it's about me. I had thought it was about lifts.", "to": "" }
	n["ra_lu"] = { "branch": [["rw_lu", "ra_lu_2"], ["", "ra_lu_1"]] }
	n["ra_lu_1"] = { "who": "lunch", "set": ["rw_lu"], "t": "You're back! I've been PRACTISING. This one's shaped like your ship. It's meant to be like that, one side's got more in it. When you bite it, it pulls to starboard.", "to": "" }
	n["ra_lu_2"] = { "who": "lunch", "t": "People keep trying to pay me. I say no, no, it's not like that now. And they put the coin in anyway, for the noise. I do like the noise.", "to": "" }

	n["ra_shuf"] = { "branch": [["wd_quill==freed", "ra_shuf_q"], ["", "ewd_shuffle"]] }
	n["ra_shuf_q"] = { "who": "sys", "t": "The shuffleboard. There's a new name on the slate: QUILL, with nine hundred and four points more than anybody else has ever scored. Under that, in the same neat hand: 'Since given back, in equal shares. Sorry.'", "ch": [
		{ "t": "Have a go.", "to": "!mini:board>wd_sh_after" },
		{ "t": "Leave it as it is.", "to": "" }] }
	n["ra_pies"] = { "who": "sys", "t": "Five pies. The card has been amended. 'APPLE. PLUM. A CUSTARD ONE. AND A GUESS. For visitors, if we have any. (We HAVE! M.)' The fifth pie has a card of its own. It says 'NOW YOU GUESS.'", "to": "" }

	# Doris, and the line that has been open for a year.
	n["ra_do"] = { "branch": [["wd_quill==later", "ra_do_l"], ["rw_do", "ra_do_hub"], ["", "ra_do_1"]] }
	n["ra_do_l"] = { "who": "doris", "t": "Hello, dear. Don't let the draught in. ...That line's still open, you know. The one I've been holding. I can see who it's for. They're just behind you, being very interested in the pies.", "ch": [
		{ "t": "Quill? It's for you.", "to": "ra_dq_1" },
		{ "t": "How is everybody?", "to": "ra_do_a" },
		{ "t": "Another time, Doris.", "to": "" }] }
	n["ra_dq_1"] = { "who": "quill", "t": "Is it? How surprising. I'll... yes. Good afternoon. This is Quill, of the Wren. I'm sorry to have kept you holding. It has been one year, seven months and some days.", "to": "ra_dq_2" }
	n["ra_dq_2"] = { "who": "doris", "t": "That's all right, dear. It's only Doris. I've no message.", "to": "ra_dq_3" }
	n["ra_dq_3"] = { "who": "sys", "t": "Neither of them says anything else for quite some time. The lamp on the switchboard stops blinking, and stays on.", "to": "ra_dq_4" }
	n["ra_dq_4"] = { "who": "quill", "t": [
		"She didn't ask me, Ambassador. I had got an answer ready, and she didn't ask. So I find that I'm left holding it.",
		"I'm a year past my eighty. There's a form. I'm allowed to stop. I should like you to ask me something, please, and I'd like you not to be nice about it."], "ch": [
		{ "t": "What do you want, Quill?", "set": ["wd_quill=asked", "rw_q"], "to": "ra_dq_a" },
		{ "t": "Would you stay, if I said I'd miss you?", "set": ["wd_quill=kept", "rw_q"], "to": "ra_dq_k" },
		{ "t": "Would you be happy here?", "set": ["wd_quill=freed", "rw_q"], "to": "ra_dq_f" }] }
	n["ra_dq_a"] = { "who": "quill", "t": "Have you a pen? ...There. I'm retired. It doesn't hurt. Now, I understand that there's a small ship with an opening for a survey unit. I'd like to apply. I would like it minuted that nobody made me.", "to": "ra_dq_a2" }
	n["ra_dq_a2"] = { "who": "doris", "t": "Oh, well done, dear. I'll let Monday know. There's a hook.", "to": "" }
	n["ra_dq_k"] = { "who": "quill", "t": "Yes. I would. I'd stay for a good deal less than that. ...Then I shan't sign it just yet. I'll put it in a book, so that I know where I've got to. I would like it to be a long book.", "to": "ra_dq_k2" }
	n["ra_dq_k2"] = { "who": "doris", "t": "There, now. And I'll leave the light on. Not for anything, dear. It just looks nicer.", "to": "" }
	n["ra_dq_f"] = { "who": "quill", "t": "I believe I might be. For an afternoon. ...That's what a holiday is, isn't it? One is happy somewhere for an afternoon, and then one goes home. I'll sign it. And then, if it's all the same to you, I'd like to go home.", "to": "ra_dq_f2" }
	n["ra_dq_f2"] = { "who": "doris", "t": "Home's the ship, dear. I'm only saying. In case you'd gone and thought that it was anywhere else.", "to": "" }
	n["ra_do_1"] = { "who": "doris", "set": ["rw_do"], "t": "Weekend, how may I... Oh, it's YOU. Sit down, dear. I spoke to your mother. We'd a crossed line. We've had it crossed every Thursday since. She says that you're not eating.", "to": "ra_do_hub" }
	n["ra_do_hub"] = { "who": "doris", "t": "Now, who did you want?", "ch": [
		{ "t": "How is everybody?", "to": "ra_do_a" },
		{ "t": "What did you tell my mother?", "to": "ra_do_b" },
		{ "t": "Nobody. I've no message.", "to": "ra_do_c" }] }
	n["ra_do_a"] = { "who": "doris", "t": "The Other Susan's taken up painting. Susan's taken up having opinions about it. Derek's still resting. And somebody has been leaving flowers outside the works, every morning, and it's no use your asking me who, because it's Magnificent.", "to": "" }
	n["ra_do_b"] = { "who": "doris", "t": "I told her the truth, dear. That you're tired, and you're good at it, and you've got somebody with you who'd notice. She went ever so quiet. Then she asked me for the recipe for the custard one.", "to": "" }
	n["ra_do_c"] = { "who": "doris", "t": "Oh, that's lovely, dear. You've got the hang of it. ...I'll just stay on the line, shall I?", "to": "" }
	n["ra_board"] = { "branch": [["wd_quill==later", "ewd_board"], ["", "ra_board_q"]] }
	n["ra_board_q"] = { "who": "sys", "t": "Forty-one sockets, forty-one names, in forty-one kinds of handwriting. The one on the end has stopped blinking, and shines. There's a name under it now, in Doris's best capitals: QUILL. And smaller: 'and friend'.", "to": "" }

	# Monday, who still rings.
	n["ra_mo"] = { "branch": [["wd_count & !rw_mo", "ra_mo_1"], ["!rw_mo", "ra_mo_0"], ["", "ra_mo_hub"]] }
	n["ra_mo_0"] = { "who": "monday", "set": ["rw_mo"], "t": "You're late. You're a different day altogether. ...Well, come in, if you're coming. I've got six o'clock to get ready for.", "to": "ra_mo_hub" }
	n["ra_mo_1"] = { "who": "monday", "set": ["rw_mo"], "t": "You never told them. What it's for. I'd have known if you had. They'd have been NICE. ...That's all. I'm not going to go on about it.", "to": "ra_mo_hub" }
	n["ra_mo_hub"] = { "who": "monday", "t": "Well? The clock's still on.", "ch": [
		{ "t": "Whose card is that on the end hook?", "if": "wd_hook", "to": "ra_mo_hook" },
		{ "t": "Is there anything I can do while I'm here?", "if": "wd_count & !rw_shout", "to": "ra_mo_help" },
		{ "t": "Did you hear the band?", "if": "rb_any", "to": "ra_mo_band" },
		{ "t": "Carry on.", "to": "wd_mo_bye" }] }
	n["ra_mo_hook"] = { "branch": [["wd_quill==asked", "ra_mo_h1"], ["wd_quill==kept", "ra_mo_h2"], ["wd_quill==freed", "ra_mo_h3"], ["", "ra_mo_h4"]] }
	n["ra_mo_h1"] = { "who": "monday", "t": "'QUILL.' Retired, and gone straight back to work. I never heard anything so daft. ...I put it up the same hour. In ink.", "to": "ra_mo_hub" }
	n["ra_mo_h2"] = { "who": "monday", "t": "'QUILL (OUT).' There's another side to it. The other side says 'IN'. I'm not saying anything. That's just how a card works.", "to": "ra_mo_hub" }
	n["ra_mo_h3"] = { "who": "monday", "t": "'QUILL (ON HOLIDAY).' On holiday from HERE. To go to WORK. I had to write it very small.", "to": "ra_mo_hub" }
	n["ra_mo_h4"] = { "who": "monday", "t": "Nobody's. It's a hook. I polish it so that it won't rust. It's brass. ...I know that brass doesn't rust.", "to": "ra_mo_hub" }
	n["ra_mo_help"] = { "who": "monday", "t": "No. It's all in hand. ...There's one thing you could do. It's stupid. You'd have to shout.", "ch": [
		{ "t": "OH, GIVE OVER, MONDAY!", "set": ["rw_shout"], "to": "ra_mo_sh" },
		{ "t": "Perhaps later.", "to": "ra_mo_hub" }] }
	n["ra_mo_sh"] = { "who": "monday", "t": "...Right. Good. That's a good one. You've got the lungs. That's you up, then. I'd better cut a card. ...I've something in my eye. It's a filing. It's a WORKS.", "to": "ra_mo_hub" }
	n["ra_mo_band"] = { "branch": [["rb_all", "ra_mo_b2"], ["", "ra_mo_b1"]] }
	n["ra_mo_b1"] = { "who": "monday", "t": "I was IN the band. I'm the one note. Somebody on the triangle came in when they were meant to. Most of the time. I looked round.", "to": "ra_mo_hub" }
	n["ra_mo_b2"] = { "who": "monday", "t": "All three. There's folk have lived here twenty years and never sat through all three. Next time you're passing, and it's six in the morning, I could use a triangle.", "to": "ra_mo_hub" }
	n["ra_tally"] = { "branch": [["rw_shout", "ra_tally_y"], ["", "ewd_tally"]] }
	n["ra_tally_y"] = { "who": "sys", "t": "Rows of cards on hooks, each with a name, all of them turned the right way round. TAM is in his little frame. In the last row there's a new one, freshly cut, a bit crooked. It says '{name} (AWAY)'. It has been turned as well.", "to": "" }

static func _band(n: Dictionary) -> void:
	n["ra_band"] = { "who": "sys", "t": "Music on the stands: a waltz, a march, and 'Slow Air for Lift and Loader'. A triangle is hanging from the rail on a loop of string. The label says 'DEREK'S'. Under that: 'or yours, dear, he won't mind. D.'", "ch": [
		{ "t": "Pick up the triangle.", "to": "ra_ma_pick" },
		{ "t": "Leave it for Derek.", "to": "" }] }
	n["ra_ma"] = { "branch": [["rb_all", "ra_ma_3"], ["rb_any", "ra_ma_2"], ["", "ra_ma_1"]] }
	n["ra_ma_1"] = { "who": "magn", "t": "...hello. You came back. I was hoping you'd... it's only that we're short of a triangle. It's usually Derek, but he's resting. It's just the one note. ...It's the right one, though.", "ch": [
		{ "t": "I'd love to.", "to": "ra_ma_pick" },
		{ "t": "Maybe later.", "to": "" }] }
	n["ra_ma_2"] = { "who": "magn", "t": "...would you like to do another? You needn't. I only thought. Everybody's still sitting where they were.", "ch": [
		{ "t": "Which one?", "to": "ra_ma_pick" },
		{ "t": "Maybe later.", "to": "" }] }
	n["ra_ma_3"] = { "who": "magn", "t": "I made another flower. It took three hundred goes this time. It's for whoever's on the triangle. ...That's you. It was always going to be you. I started it on the first night.", "ch": [
		{ "t": "Thank you, Magnificent. Shall we play?", "to": "ra_ma_pick" },
		{ "t": "Thank you, Magnificent.", "to": "" }] }
	n["ra_ma_pick"] = { "who": "gerald", "t": "Places, everyone! Ground floor: strings, brass, one lift. What shall it be, Ambassador?", "ch": [
		{ "t": "The waltz.", "to": "!mini:waltz>ra_b_w" },
		{ "t": "The march.", "to": "!mini:march>ra_b_m" },
		{ "t": "The slow air.", "to": "!mini:slowair>ra_b_a" },
		{ "t": "Not just now.", "to": "" }] }
	n["ra_b_w"] = { "branch": [["mg_waltz>=90", "ra_b_w1"], ["mg_waltz>=60", "ra_b_w2"], ["", "ra_b_w3"]] }
	n["ra_b_w1"] = { "who": "sys", "bg": "weekend_band", "set": ["rb_w", "rb_any"], "t": "On the last bar the whole green breathes out together. Monday, on the one note, turns round and looks straight at you. Then, very slightly, as if it hurt, Monday nods.", "to": "ra_b_all" }
	n["ra_b_w2"] = { "who": "sys", "bg": "weekend_band", "set": ["rb_w", "rb_any"], "t": "It holds together, right to the end. You come in one bar early on the last bit, and so does the tuba, and since that makes two of you, it's decided that everybody else was late.", "to": "ra_b_all" }
	n["ra_b_w3"] = { "who": "sys", "bg": "weekend_band", "set": ["rb_w", "rb_any"], "t": "You were there for some of it. Nobody minds in the least. Lunch says that the gaps were the best part, because you could hear everyone else wondering if you were all right.", "to": "ra_b_all" }
	n["ra_b_m"] = { "branch": [["mg_march>=90", "ra_b_m1"], ["mg_march>=60", "ra_b_m2"], ["", "ra_b_m3"]] }
	n["ra_b_m1"] = { "who": "sys", "bg": "weekend_band", "set": ["rb_m", "rb_any"], "t": "By the second time through, nineteen people are marching round the green. By the end it's all of them. They haven't anywhere to march to, so they go round twice.", "to": "ra_b_all" }
	n["ra_b_m2"] = { "who": "sys", "bg": "weekend_band", "set": ["rb_m", "rb_any"], "t": "It's a good loud march, and you were on the right foot for nearly all of it. Gerald marches on the spot. He says that it's the first time he has ever gone along.", "to": "ra_b_all" }
	n["ra_b_m3"] = { "who": "sys", "bg": "weekend_band", "set": ["rb_m", "rb_any"], "t": "It was more of a stroll. Doris says that she's always thought it ought to be a stroll. Somebody writes 'STROLL' on the music, in pencil, so as to have it right for next time.", "to": "ra_b_all" }
	n["ra_b_a"] = { "branch": [["mg_slowair>=90", "ra_b_a1"], ["mg_slowair>=60", "ra_b_a2"], ["", "ra_b_a3"]] }
	n["ra_b_a1"] = { "who": "gerald", "bg": "weekend_dusk", "set": ["rb_a", "rb_any"], "t": "That's it. That's how it goes. I had only ever heard it in my head. ...You waited, just there, at the top, before it comes down. Nobody ever waits. Would you excuse me? I'm between floors.", "to": "ra_b_all" }
	n["ra_b_a2"] = { "who": "sys", "bg": "weekend_dusk", "set": ["rb_a", "rb_any"], "t": "They've let the sun down for it. The last note goes on for longer than you'd think a triangle could. Nobody claps. Somebody, a long way back, blows a nose that they haven't got.", "to": "ra_b_all" }
	n["ra_b_a3"] = { "who": "sys", "bg": "weekend_dusk", "set": ["rb_a", "rb_any"], "t": "It's a hard one, the slow air. There's nothing in it to hide behind. Gerald thanks you for every note, separately, and for two that you didn't play.", "to": "ra_b_all" }
	n["ra_b_all"] = { "branch": [["rb_w & rb_m & rb_a & !rb_all", "ra_b_done"], ["", ""]] }
	n["ra_b_done"] = { "who": "sys", "set": ["rb_all", "j:rb_r_band"], "t": "That's all three. There isn't a fourth. Doris hands you a small card, already filled in. It says 'THE WEEKEND BAND', and your name, and 'TRIANGLE (WHEN DEREK'S RESTING)'. Derek, it turns out, has been awake the whole time, and thought that you were very good.", "to": "" }

# ---------------------------------------------------------------- Clinker

static func _clinker(n: Dictionary) -> void:
	var at := ["loc=r_clinker", "rv_clinker"]
	n["rv_arr_clinker"] = { "branch": [["clinker==made", "ra_a_ck1"], ["clinker==reached", "ra_a_ck1"], ["clinker==waited", "ra_a_ck2"], ["", "ra_a_ck3"]] }
	n["ra_a_ck1"] = { "who": "sys", "bg": "clinker_storm", "set": at, "t": "A black plain, and a storm that has never stopped. In the middle of the only flat place to land there's one very small light, running round and round in circles, because it has seen you coming.", "to": "" }
	n["ra_a_ck2"] = { "who": "sys", "bg": "clinker_storm", "set": at, "t": "A black plain, and a storm that has never stopped. Off to the right, where the Field is, it isn't dark any longer. There's a ring of small lights, all of them sitting down.", "to": "" }
	n["ra_a_ck3"] = { "who": "sys", "bg": "clinker_storm", "set": at, "t": "A black plain, and a storm that has never stopped. You find that you're both looking to the right, towards the Field, and that neither of you has said so.", "to": "" }

	n["ra_luck"] = { "branch": [["!rw_luck & clinker==made", "ra_luck_m"], ["!rw_luck & clinker==reached", "ra_luck_r"], ["!rw_luck & clinker==waited", "ra_luck_w"], ["!rw_luck", "ra_luck_l"], ["", "ra_luck_hub"]] }
	n["ra_luck_m"] = { "who": "luckily", "set": ["rw_luck"], "t": "Your Excellencies! BOTH of you! You find us at peace. There was an argument, about whether somebody who was made could be said to count. I was on the wrong side of it. I was extremely good. And then it came and sat on my foot.", "to": "ra_luck_hub" }
	n["ra_luck_r"] = { "who": "luckily", "set": ["rw_luck"], "t": "Your Excellencies! BOTH of you! Nobody can say which it was, made or happened, and I have stopped asking. I'm too busy. I DROP things now. Yesterday I dropped a spoon. We haven't any spoons. I can't think where I got it.", "to": "ra_luck_hub" }
	n["ra_luck_w"] = { "who": "luckily", "set": ["rw_luck"], "t": "Your Excellencies. Both of you. We go and sit there now, all of us, turn and turn about. I had never been. Six thousand years, and I'd never been, and I was supposed to be the one who makes the speeches.", "to": "ra_luck_hub" }
	n["ra_luck_l"] = { "who": "luckily", "set": ["rw_luck"], "t": "Your Excellencies! Both of you! You went before the end. It was beautifully mannered, and I have been BURSTING. It got up. By itself. With a piece missing. It got up ANYWAY!", "to": "ra_luck_hub" }
	n["ra_luck_hub"] = { "who": "luckily", "t": "Shall I make a speech? I've got a long one now.", "ch": [
		{ "t": "The one about warm water?", "if": "ck_same", "to": "ra_luck_sp" },
		{ "t": "Please. A short one.", "if": "!ck_same", "to": "ra_luck_sh" },
		{ "t": "Have you been struck lately?", "to": "ra_luck_st" },
		{ "t": "We'll look around.", "to": "" }] }
	n["ra_luck_sp"] = { "who": "luckily", "t": [
		"'There was a pond. It wasn't for anything. It was only warm. And the lightning came down, on a day like any other day, and somebody in the pond said Oh.'",
		"'And it got up, and it LEAKED, and it went on leaking for four thousand million years, and it grew hands, and it came all this way to see if we were all right.' ...They always go quiet at that part. I do, myself."], "to": "" }
	n["ra_luck_sh"] = { "who": "luckily", "t": "'Here we all are.' ...That's it. I've taken out everything that wasn't necessary.", "to": "" }
	n["ra_luck_st"] = { "who": "luckily", "t": "Twice on Thursday! It tickles, and afterwards one can remember things. I remembered a whole afternoon. There was nobody in it but me, and I was watching a rock, and I was perfectly happy.", "to": "" }
	n["ra_rod"] = { "branch": [["clinker==waited", "eck_rod"], ["", "ra_rod_1"]] }
	n["ra_rod_1"] = { "who": "sys", "t": "The iron spike, with its thousands of small scratched lines: all the strokes of lightning that missed. A new row has been started, lower down, in a wobblier hand. There's one line in it, and a drawing of a person with their arms up.", "to": "" }

	# Whoever got up.
	n["ra_new"] = { "branch": [["clinker==made", "ra_nm"], ["clinker==reached", "ra_nr"], ["", "ra_nl"]] }
	n["ra_nm"] = { "branch": [["rw_new", "ra_nm_hub"], ["", "ra_nm_1"]] }
	n["ra_nm_1"] = { "who": "onpurpose", "set": ["rw_new"], "t": "It's the DAMP one! And it's YOU! I'm On Purpose. I picked it. Luckily says that it's rather a shocking thing to be called. I said that's what I like about it.", "to": "ra_nm_hub" }
	n["ra_nm_hub"] = { "who": "onpurpose", "t": "Did you come to see me, or by accident? Either's good. I'm only asking.", "ch": [
		{ "t": "On purpose.", "to": "ra_nm_a" },
		{ "t": "What have you been doing?", "to": "ra_nm_b" },
		{ "t": "How's the copper?", "to": "ra_nm_c" }] }
	n["ra_nm_a"] = { "who": "onpurpose", "t": "That's MY NAME. You said, and it's my NAME. Say it again. ...No, don't, I'll save it.", "to": "" }
	n["ra_nm_b"] = { "who": "onpurpose", "t": "Nothing! There isn't a list. All Being Well said so. Some days I do nothing till it's dark, and then I remember it was dark already. I'm very good at it. Do you want to do some?", "to": "" }
	n["ra_nm_c"] = { "who": "onpurpose", "t": "It hums when the shiny one comes near. It's doing it now. It's like when you've lost a word, and somebody else goes and says it.", "to": "ra_nm_c2" }
	n["ra_nm_c2"] = { "who": "quill", "t": "I can hear it. I'd put it down to the ship. ...I still don't know what I am to it, Ambassador. We've agreed not to look it up.", "to": "" }
	n["ra_nr"] = { "branch": [["rw_new", "ra_nr_hub"], ["", "ra_nr_1"]] }
	n["ra_nr_1"] = { "who": "gotit", "set": ["rw_new"], "t": "I've got something of yours! No, I haven't. It's MINE. I reached for it. I'm called Got It. Do you want to see me reach? Look. Look at how far. LOOK.", "to": "ra_nr_hub" }
	n["ra_nr_hub"] = { "who": "gotit", "t": "I can nearly reach the sky. I've had it measured. It's a bit further.", "ch": [
		{ "t": "What have you found in the Field?", "to": "ra_nr_a" },
		{ "t": "Do you remember that night?", "to": "ra_nr_b" },
		{ "t": "Keep reaching.", "to": "ra_nr_c" }] }
	n["ra_nr_a"] = { "who": "gotit", "t": "A spoon! A hinge! Half a bell! People are SO careless. I pick it all up and say, 'Is this anybody's?' And they all look at the sky and say no. Then I put it back, for the next one. In case the next one's a bit short of a hinge.", "to": "" }
	n["ra_nr_b"] = { "who": "gotit", "t": "I remember there was a gap, and it was in me. And I remember that somebody had stopped, quite near, and was being very, very quiet. It was the nicest quiet. So I thought I'd better come and see who it was.", "to": "ra_nr_b2" }
	n["ra_nr_b2"] = { "who": "quill", "t": "It was an arm's length and one inch, Ambassador. I have thought about that inch a good deal. I'm so glad that I put it in.", "to": "" }
	n["ra_nr_c"] = { "who": "gotit", "t": "I WILL. Tell the damp ones. Tell everybody! It's just a bit further!", "to": "" }
	n["ra_nl"] = { "branch": [["rw_new", "ra_nl_hub"], ["", "ra_nl_1"]] }
	n["ra_nl_1"] = { "who": "anyway", "set": ["rw_new"], "t": "Hello. I'm Anyway. I hum funny; there's a bit missing. Everybody says that I shouldn't have been able to get up. But nobody had told me. So I'd done it by then.", "to": "ra_nl_hub" }
	n["ra_nl_hub"] = { "who": "anyway", "t": "Do you want to hear? It goes one, two, and then there's a hole. I whistle through it.", "ch": [
		{ "t": "Quill has the piece that would fill it.", "if": "!rw_cop", "set": ["rw_cop"], "to": "ra_nl_a" },
		{ "t": "Go on, then. Let's hear it.", "to": "ra_nl_b" },
		{ "t": "We left before you got up. I'm sorry.", "if": "!rw_sorry", "set": ["rw_sorry"], "to": "ra_nl_c" },
		{ "t": "See you, Anyway.", "to": "" }] }
	n["ra_nl_a"] = { "who": "quill", "t": "It's only a coil. You're very welcome to it. It would give you the third note. I've been carrying it about, and thinking that I should have said so sooner.", "to": "ra_nl_a2" }
	n["ra_nl_a2"] = { "who": "anyway", "t": "Oh! It's lovely. ...But then where would I whistle? You have it. You look after it. If I ever want a third one, I'll know who's got it. That's nearly the same as having it. It's better. I get to have YOU.", "to": "ra_nl_a3" }
	n["ra_nl_a3"] = { "who": "quill", "t": "I... yes. That's quite in order. I'll keep it polished.", "to": "ra_nl_hub" }
	n["ra_nl_b"] = { "who": "sys", "t": "Two notes, low and clear, like somebody tapping two different glasses. Then a small gap. And then through the gap, wobbling, quite out of tune, a whistle. All over the plain people stop what they're doing.", "to": "ra_nl_hub" }
	n["ra_nl_c"] = { "who": "anyway", "t": "Why? You didn't know. I didn't know either. The only one who knew was me, and I wasn't there yet.", "to": "ra_nl_hub" }

	# The hollow, and the game.
	n["ra_oj"] = { "branch": [["rw_oj", "ra_oj_hub"], ["", "ra_oj_1"]] }
	n["ra_oj_1"] = { "who": "onlyjust", "set": ["rw_oj"], "t": "You came BACK! I'm nine and a half. I've got the questions down to four hundred, I answered some of them by myself. But I saved the best one. It's number eight hundred and ninety-six.", "to": "ra_oj_q" }
	n["ra_oj_q"] = { "who": "onlyjust", "t": "Excellency? What do you do on a day when nobody needs you?", "to": "ra_oj_qb" }
	n["ra_oj_qb"] = { "branch": [["wd_quill==asked", "ra_oj_q1"], ["wd_quill==freed", "ra_oj_q1"], ["wd_quill==kept", "ra_oj_q2"], ["", "ra_oj_q3"]] }
	n["ra_oj_q1"] = { "who": "quill", "t": "I've had one. I was very frightened of it beforehand. I stood on a lawn, and nobody needed me, and I waited to stop. And I didn't stop. I was simply there, with the evening going on. I recommend it. Take somebody.", "to": "ra_oj_q4" }
	n["ra_oj_q2"] = { "who": "quill", "t": "I haven't had one yet. I've been told that I may, any time I like. I keep it in a book. I find it's a good deal easier to go to work when you know where the door is.", "to": "ra_oj_q4" }
	n["ra_oj_q3"] = { "who": "quill", "t": "I polish something. ...That isn't a proper answer, is it? I'm sorry. It was a very good question. May I take it away with me, and send you the answer when I've got one?", "to": "ra_oj_q4" }
	n["ra_oj_q4"] = { "who": "onlyjust", "t": "I'm going to write that down on the inside of my head. ...Do you want to play something? It's the humming game. I hum, and then you.", "to": "ra_oj_hub" }
	n["ra_oj_hub"] = { "who": "onlyjust", "t": "The big crystals do the notes. You just have to do the same ones. In the same order. That's the only hard bit, and it's ALL of it.", "ch": [
		{ "t": "Let's play.", "to": "!mini:hum>ra_hum" },
		{ "t": "Any more questions?", "to": "ra_oj_more" },
		{ "t": "Another time.", "to": "" }] }
	n["ra_oj_more"] = { "who": "onlyjust", "t": "Number twelve: why is your hair on the OUTSIDE? Number twenty-six: when you're asleep, who's got you? Number two hundred and six: is there a wrong amount of legs? You don't have to do them now. You can owe me.", "to": "" }
	n["ra_hum"] = { "branch": [["rw_hum", "ra_hum_b"], ["", "ra_hum_a"]] }
	n["ra_hum_a"] = { "who": "sys", "set": ["rw_hum", "j:rw_r_hum"], "t": "The last tune hangs in the hollow after you've stopped, going from face to face of the crystal. One, two, three. One, two, three. Somewhere above you, out on the plain, a great many people have started to hum it as well.", "to": "ra_hum_c" }
	n["ra_hum_c"] = { "branch": [["clinker==made", "ra_hum_m"], ["clinker==reached", "ra_hum_m"], ["clinker==waited", "ra_hum_w"], ["", "ra_hum_l"]] }
	n["ra_hum_m"] = { "who": "onlyjust", "t": "That's the one that it was doing in the Field. With the end on. It does it in its sleep now, all three. I go in and check. It isn't because I'm worried. It's just nice.", "to": "" }
	n["ra_hum_w"] = { "who": "onlyjust", "t": "That's Nearly Morning's. It never got as far as the third one. So I do it. Somebody's got to know how it was going to go.", "to": "" }
	n["ra_hum_l"] = { "who": "onlyjust", "t": "That's Anyway's. Well, it's how it would go if it was finished. Don't tell Anyway. Anyway thinks that OURS sounds funny.", "to": "" }
	n["ra_hum_b"] = { "who": "onlyjust", "t": "Again! No, wait. I've got to go and tell someone that we did it. THEN again.", "to": "" }
	n["ra_beds"] = { "branch": [["clinker==waited", "eck_beds"], ["", "ra_beds_1"]] }
	n["ra_beds_1"] = { "who": "sys", "t": "Hollows in the floor, each worn to the shape of someone. There's a new one, very shallow so far. The iron blanket with the ducks on it has been moved over to that one. Only Just says that they'd grown out of it. They did it last week. They're nine.", "to": "" }

	# The Field.
	n["ra_well"] = { "branch": [["rw_well & clinker==waited & !rw_drop", "ra_well_w2"], ["rw_well", "ra_well_2"], ["clinker==made", "ra_well_m"], ["clinker==reached", "ra_well_r"], ["clinker==waited", "ra_well_w"], ["", "ra_well_l"]] }
	n["ra_well_m"] = { "who": "wellk", "set": ["rw_well"], "t": "It asked me. I always knew that somebody would. 'What did you want me for?' And I had it all ready. 'Not for anything. We wanted YOU.' And it said, 'Oh, good,' and ran off. All those years I was afraid of that question. It took about as long as a sneeze.", "to": "" }
	n["ra_well_r"] = { "who": "wellk", "set": ["rw_well"], "t": "People come out here now, whistling, with their hands behind them. And I look the other way. I've got very good at it. Then they go home, and I walk round to see what's been left. Somebody brought a whole door.", "to": "" }
	n["ra_well_l"] = { "who": "wellk", "set": ["rw_well"], "t": "I wish you'd seen. It was so slow. It got one hand under it, and it fell down. It got the other hand under it. I said, 'You haven't got the piece, love, you needn't.' And it looked straight at me, and it did it anyway. ...So that's what I called it.", "to": "" }
	n["ra_well_w"] = { "who": "wellk", "set": ["rw_well"], "t": "Shh. No, talk. Look, there's another one starting. It's only two bits of iron that have taken a liking to each other. It'll be a thousand years yet. But I've called it something. And I told EVERYBODY.", "to": "ra_well_w2" }
	n["ra_well_w2"] = { "who": "wellk", "t": "There's always somebody here with me now. They bring a cushion. We haven't got cushions; they bring a rock.", "ch": [
		{ "t": "Quill? You still have that piece of copper.", "set": ["rw_drop"], "to": "ra_drop_1" },
		{ "t": "What did you call it?", "to": "ra_well_nm" },
		{ "t": "We'll sit a minute.", "to": "ra_well_2" }] }
	n["ra_well_nm"] = { "who": "wellk", "t": "Any Day Now. ...I know. But you've got to start as you mean to go on.", "to": "" }
	n["ra_drop_1"] = { "who": "quill", "t": "I have. I brought it. I don't want to put it IN anything. I wondered, only, if a person might drop something here. I've never dropped anything, Ambassador. I'm not sure how one begins.", "to": "ra_drop_2" }
	n["ra_drop_2"] = { "who": "sys", "t": "It takes three tries. The first two times, Quill catches it. Then there's a small, clear clink. 'Oh dear,' says Quill, rather loudly. 'How careless. I shall never find that in the dark.'", "to": "ra_drop_3" }
	n["ra_drop_3"] = { "who": "wellk", "t": "...No. You wouldn't. It's very dark. It might lie there for a thousand years. Just lying about. Until somebody wanted it.", "to": "" }
	n["ra_well_2"] = { "who": "wellk", "t": "It's a good night for it. It isn't a good night for anything in particular. That's what I mean.", "to": "" }
	n["ra_almost"] = { "branch": [["clinker==waited", "ra_al_w"], ["", "ra_al_1"]] }
	n["ra_al_1"] = { "who": "sys", "t": "A dent in the black ground, about as big as a sleeping dog. Someone has put a ring of pebbles round it, all different, chosen with great care. In the middle there's a flat stone with one word scratched on it: 'HERE'.", "to": "" }
	n["ra_al_w"] = { "who": "sys", "t": "The heap is quite still now, and the rust has begun. On top there's a pebble, striped like a sunrise. You chose it, the three of you, that night; it took until breakfast. All round the heap the ground is worn smooth with being sat on.", "to": "" }
	n["ra_stones"] = { "branch": [["clinker==waited", "ra_st_w"], ["", "ra_st_1"]] }
	n["ra_st_w"] = { "who": "onlyjust", "t": "Three Of Us. Mind The Step. Practically Tuesday. Not Yet But Soon. Good Try. ...I can do all four hundred and one. Do you want the voices? Mind The Step's got a very low voice.", "to": "" }
	n["ra_st_1"] = { "who": "sys", "t": "Four hundred little heaps of rust, in rows. Each has a pebble on it. There used to be nothing else. Now each one has a name as well, scratched in the ground, in letters just big enough for somebody small to kneel down and read.", "to": "" }

# ---------------------------------------------------------------- The String

static func _went(n: Dictionary) -> void:
	var at := ["loc=r_went", "rv_went"]
	n["rv_arr_went"] = { "branch": [["wn_lit", "ra_a_wn1"], ["", "ra_a_wn2"]] }
	n["ra_a_wn1"] = { "who": "sys", "bg": "lamp_passing", "set": at, "t": "Nothing; and then, a long way off, one small lamp in one window. The other thirty-nine ships are dark. They've drawn up just a little closer to the one with the light in it. Nobody will say so.", "to": "" }
	n["ra_a_wn2"] = { "who": "sys", "bg": "string", "set": at, "t": "Nothing; and then not nothing. Forty dark ships, nose to tail. You only see them by the stars they cover. As the Wren comes up, the last one puts out a line, and waits.", "to": "" }
	n["ra_kn"] = { "branch": [["rw_kn", "ra_kn_hub"], ["wn_greet", "ra_kn_g"], ["", "ra_kn_1"]] }
	n["ra_kn_g"] = { "who": "knocked", "t": "This is the one I told you about. Held a hand out, and took it back. The very first time! I didn't say how. I've been telling people that I didn't say how.", "to": "ra_kn_1" }
	n["ra_kn_1"] = { "who": "sys", "set": ["rw_kn"], "t": "Knocked holds out a hand to you, palm up. You hold out yours. Neither of you moves. It goes on for rather longer than is polite. Then you both take them back, at exactly the same moment, and she looks extremely pleased.", "to": "ra_kn_hub" }
	n["ra_kn_hub"] = { "who": "knocked", "t": "You came back, and nobody asked you to. Good. I'd have hated it if somebody had.", "ch": [
		{ "t": "How has it been?", "to": "ra_kn_how" },
		{ "t": "Are you still going to other people's ports?", "to": "ra_kn_pt" },
		{ "t": "Good travels, Knocked.", "to": "wn_kn_end" }] }
	n["ra_kn_how"] = { "branch": [["went==swap", "ra_kn_s"], ["went==asked", "ra_kn_a"], ["", "ra_kn_l"]] }
	n["ra_kn_s"] = { "who": "knocked", "t": "They're all swapping. It's a craze. I carried a man's anvil for him yesterday, and he carried my hat. We both thought that we'd done very well out of it.", "to": "ra_kn_hub" }
	n["ra_kn_a"] = { "who": "knocked", "t": "Loud. People ASK for things. In the passage! With the doors open! Somebody asked me the time on Monday, and I had to go and lie down. ...It was ten past four. I was glad that I knew.", "to": "ra_kn_hub" }
	n["ra_kn_l"] = { "who": "knocked", "t": "Quieter. She did it by herself, the pair of them did, nineteen hours. We all knew. We'd all have gone, if she'd only said. We're thinking about that. We're each thinking about it separately.", "to": "ra_kn_hub" }
	n["ra_kn_pt"] = { "who": "knocked", "t": "Now and then. I went back to the place with all the notices. I found the one that I'd been looking for. Somebody had put it up, low down, by the door. 'YOU NEED NOT.' It was in very neat writing. It was signed 'A porter'.", "to": "ra_kn_hub" }

	n["ra_ny"] = { "branch": [["went==swap", "ra_ca"], ["went==asked", "ra_mr"], ["", "ra_he"]] }
	n["ra_ca"] = { "who": "carried", "t": "I'm Carried now. I'm teaching the game to somebody. They're six. They're terrible at it. I said, 'You'll get there,' and then I remembered that you're not supposed to say. So I said it to the wall.", "ch": [
		{ "t": "Shall we play? My jar for yours.", "to": "ra_carry_go" },
		{ "t": "Later, Carried.", "to": "" }] }
	n["ra_mr"] = { "who": "maderoom", "t": "I'm Made Room. There's seven more pegs now, some people had babies. I had to move everyone up again. Nobody asks me to. They just say, 'I wonder if there's room,' and look at the ceiling. There is. There always is. It's just moving up.", "ch": [
		{ "t": "Shall we play the carrying game?", "to": "ra_carry_go" },
		{ "t": "Later, Made Room.", "to": "" }] }
	n["ra_he"] = { "who": "held", "t": "I'm Held. I held the plate. It was nineteen hours. I don't mind the cold now, I just think, 'It isn't as cold as THAT.' I haven't played the carrying game since. I'm probably too old.", "ch": [
		{ "t": "I'm older than you, and I'd like to. My jar for yours?", "to": "ra_carry_go" },
		{ "t": "Later, Held.", "to": "" }] }
	n["ra_carry_go"] = { "who": "sys", "t": "So you take the clay jar, and a small person takes your steel one. Both are full to the brim. It's forty ships to the other end of the line. In every doorway, somebody has just that moment come out to look at the ceiling.", "ch": [
		{ "t": "Carry it.", "to": "!mini:carry>ra_carry" },
		{ "t": "In a minute.", "to": "" }] }
	n["ra_carry"] = { "branch": [["mg_carry>=85", "ra_carry_1"], ["mg_carry>=50", "ra_carry_2"], ["", "ra_carry_3"]] }
	n["ra_carry_1"] = { "who": "sys", "bg": "swap", "set": ["rw_carry", "j:rw_r_carry"], "t": "You set them down at the far end, side by side. Yours is very nearly full. The small person looks at it, and at their own, which isn't. 'Show-off,' they say, with the deepest respect.", "to": "" }
	n["ra_carry_2"] = { "who": "sys", "bg": "swap", "set": ["rw_carry", "j:rw_r_carry"], "t": "You set them down at the far end, side by side, steel and clay. The water's level in both of them to the width of a finger. Neither of you mentions it. You've both been dripping for thirty ships.", "to": "" }
	n["ra_carry_3"] = { "who": "sys", "bg": "swap", "set": ["rw_carry", "j:rw_r_carry"], "t": "There's enough left for one cup. The small person fetches one, and turns it the wrong way up, and then the right way up, and pours it out, and the two of you have half each. It's agreed that nobody has helped anybody.", "to": "" }

	n["ra_sw"] = { "branch": [["tz_out==told & !wn_lit", "ra_sw_t"], ["!rw_sw & wn_lit", "ra_sw_lit"], ["!rw_sw", "ra_sw_1"], ["", "ra_sw_hub"]] }
	n["ra_sw_1"] = { "who": "swept", "set": ["rw_sw"], "t": "Ah. A visitor. I had no idea. ...It's perfectly true this time. Somebody laid an extra place on Tuesday, for no reason, and I said, 'What a peculiar thing to do.' I ought to know. It was me.", "to": "ra_sw_hub" }
	n["ra_sw_lit"] = { "who": "swept", "set": ["rw_sw"], "t": "You saw it, then. From out there. You can tell me that you saw it; I'm not asking. We argued about that lamp for longer than anyone can count, and it turns out that it's just a lamp. It's nice. One can find one's spectacles.", "to": "ra_sw_hub" }
	n["ra_sw_t"] = { "who": "swept", "t": "You've been to the house. Something has polished your boots, and got right into the welts. And you TOLD it. ...No, don't say what it said. Tell me one thing. Is the table still laid?", "ch": [
		{ "t": "Some evenings. The cups are the wrong way up.", "to": "ra_sw_t2" }] }
	n["ra_sw_t2"] = { "who": "swept", "set": ["wn_lit", "rw_sw"], "t": "The WRONG... It never. By itself? It did that by ITSELF? Oh, the clever thing. Oh, the clever, tidy, dreadful old thing. ...Somebody help me with this lamp. Yes, I said 'help'. I'm very old, and I'll say what I like.", "to": "ra_sw_t3" }
	n["ra_sw_t3"] = { "who": "sys", "t": "It takes four of them, and none of them will say that they're helping. The wick catches at once. It was always going to. All down the String, one after another, thirty-nine ships lean very slightly towards the light.", "to": "" }
	n["ra_sw_hub"] = { "who": "swept", "t": "Well? Sit, or don't.", "ch": [
		{ "t": "Where will the String go next?", "to": "ra_sw_a" },
		{ "t": "Do you ever think about stopping?", "to": "ra_sw_b" },
		{ "t": "I'll look around.", "to": "" }] }
	n["ra_sw_a"] = { "who": "swept", "t": "On. It's the only direction that we've got a word for. There's a move afoot to have a word for 'round'. I'm against it. I've always been against it. I thought of it, so I ought to know.", "to": "ra_sw_hub" }
	n["ra_sw_b"] = { "who": "swept", "t": "Every evening, about when the soup goes round. Then somebody small says 'Are we nearly there?' and I say 'Where?' and we both laugh for quite a time. You can't get that sort of thing in a house.", "to": "ra_sw_hub" }
	n["ra_table"] = { "who": "sys", "t": "Bowls, cups and spoons for eighteen, all wrong, in exactly the same way at every place. And there's a nineteenth. It has been laid perfectly straight. A card leans on the cup: 'For guests. We asked ourselves what they'd find difficult.'", "to": "" }
	n["ra_lamp"] = { "branch": [["wn_lit", "ra_lamp_1"], ["", "ewn_lamp"]] }
	n["ra_lamp_1"] = { "who": "sys", "t": "The lamp is lit. It isn't very bright. There's a new card beside it, in a lot of different hands: 'For us.' and under that, 'And for them.' and under that, 'WELL, OBVIOUSLY.'", "to": "" }
	n["ra_jars"] = { "who": "sys", "t": "Forty water jars, one from every ship, all made by hand and none of them straight. Somebody had spread them out once, to hide a gap. They've been pushed up close again. The last one is still a little damp round the foot.", "to": "" }
	n["ra_pegs"] = { "branch": [["went==swap", "ra_pegs_s"], ["went==asked", "ra_pegs_a"], ["", "ra_pegs_l"]] }
	n["ra_pegs_s"] = { "who": "quill", "t": "'Climbed.' 'Asked.' 'Swam.' And on the low one at the end, Ambassador, very new, the letters going slightly uphill: 'Carried.' There's another bare peg next to it. They don't waste any time.", "to": "" }
	n["ra_pegs_a"] = { "who": "quill", "t": "They've all been moved up, Ambassador. You can see the old holes. At the end there's 'Made Room', and after it a good long stretch of bare wood, which I take to be the point.", "to": "" }
	n["ra_pegs_l"] = { "who": "quill", "t": "'Climbed.' 'Asked.' 'Swam.' And at the end: 'Held.' It has been cut rather deep. I think that whoever did it only had eight fingers to do it with, and wouldn't be told.", "to": "" }

	n["ra_me"] = { "branch": [["went==swap", "ra_me_s"], ["went==asked", "ra_me_a"], ["", "ra_me_l"]] }
	n["ra_me_s"] = { "who": "mended", "t": "You again. How's my valve? YOUR valve. ...Don't tell me it's good. I know that it's good.", "ch": [
		{ "t": "It's never moved so sweetly. How are your plates?", "to": "ra_me_s1" },
		{ "t": "Quill misses writing to it.", "to": "ra_me_s2" },
		{ "t": "I'll mind the bucket.", "to": "ra_me_end" }] }
	n["ra_me_s1"] = { "who": "mended", "t": "Dry as a bone. I put my hand on the hull there every night. I'm not thinking about you. I'm thinking about the bolts. You did them up well, for somebody with no manners.", "to": "" }
	n["ra_me_s2"] = { "who": "mended", "t": "Hah. Tell it that I've put a small knock in the spare, if it wants to write to that.", "to": "ra_me_s3" }
	n["ra_me_s3"] = { "who": "quill", "t": "Madam, I'm more touched than I can readily put into a report.", "to": "" }
	n["ra_me_a"] = { "who": "mended", "t": "I've asked for six things since you left. It doesn't get any easier. It gets quicker, that's all. Like a cold bath.", "ch": [
		{ "t": "What was the last one?", "to": "ra_me_a1" },
		{ "t": "Has anybody asked you for anything?", "to": "ra_me_a2" },
		{ "t": "I'll mind the bucket.", "to": "ra_me_end" }] }
	n["ra_me_a1"] = { "who": "mended", "t": "I asked a woman on the twelfth ship if she'd sit with me. There wasn't anything wrong. That was what was so awful. I hadn't got a REASON. She brought her knitting.", "to": "" }
	n["ra_me_a2"] = { "who": "mended", "t": "All day long. It's a stove here and a hinge there. I complain. ...I was sixty-one before anyone needed me for something and said so. I complain as loud as I can. They'll never know.", "to": "" }
	n["ra_me_l"] = { "who": "mended", "t": "You see? It's sound. We did it. Nobody helped us. ...That's what I say when people ask me. Nobody asks me.", "ch": [
		{ "t": "How's your hand?", "to": "ra_me_l1" },
		{ "t": "I'd have come, if you'd said.", "to": "ra_me_l2" },
		{ "t": "I'll mind the bucket.", "to": "ra_me_end" }] }
	n["ra_me_l1"] = { "who": "mended", "t": "Two tips short. I can still count to nine. I start from the other side.", "to": "" }
	n["ra_me_l2"] = { "who": "mended", "t": "I know you would. That's what made it so hard to say. ...I'm going to put the kettle on. I've made too much. If somebody were to be standing there with a cup, then I couldn't very well pour it away.", "to": "ra_me_l3" }
	n["ra_me_l3"] = { "who": "sys", "t": "You're standing there with a cup. She pours. Neither of you calls it anything.", "to": "" }
	n["ra_me_end"] = { "who": "mended", "t": "There isn't a bucket. I just like to see people step round it.", "to": "" }
	n["ra_tank"] = { "who": "sys", "t": "The water tank. Eleven patches along one seam, and a twelfth that has never had to do anything. It doesn't drip. The three buckets have been hung on the wall, still in tune. There's a small hammer on a string.", "to": "" }
	n["ra_bench"] = { "who": "sys", "t": "A very good bench. Every tool is worn to the shape of the same hand; and next to them, on lower hooks, there's a second set, a size smaller, not worn to the shape of anything yet.", "to": "" }
	n["ra_lock"] = { "who": "sys", "t": "The hatch in the deck. There isn't any frost on it. Someone has put a mat down, and a pair of slippers, and a sign: 'NOT TODAY.'", "to": "" }

# ---------------------------------------------------------------- The Third Opinion

static func _reach(n: Dictionary) -> void:
	var at := ["loc=r_reach", "rv_reach"]
	n["rv_arr_reach"] = { "branch": [["reach==tow", "ra_a_rc1"], ["reach==left & !rc_told", "ra_a_rc2"], ["", "ra_a_rc3"]] }
	n["ra_a_rc1"] = { "who": "sys", "bg": "reach_tow", "set": at, "t": "She's under way, with every window lit. The small yellow tug is still alongside. The towline was taken off months ago. Nobody has said that it needn't stay, and it hasn't liked to ask.", "to": "" }
	n["ra_a_rc2"] = { "who": "sys", "bg": "reach_adrift", "set": at, "t": "She's under way, going at about the pace of a person who has forgotten why they came into the room. As you match course, a light by her outer door goes on. Then it goes off again, quickly, as if it hoped you hadn't noticed.", "to": "" }
	n["ra_a_rc3"] = { "who": "sys", "bg": "reach_lit", "set": at, "t": "She's under way, with every window lit, green and gold, like a street in the evening. Her signal lamp blinks at you. AFTER YOU. Quill has the reply ready before you can sit down. NO, AFTER YOU.", "to": "" }

	n["ra_rge"] = { "who": "gerald", "t": "Ambassador! We only came for the weekend, in a manner of speaking. Then the captain made us item six on the list for life. I've been put in charge of the wheel on the outer door. You turn it, and somebody arrives! I'd almost forgotten.", "to": "" }
	n["ra_rlu"] = { "who": "lunch", "t": "I've WORKED IT OUT. They can't have biscuits, because of the soup. So I do soup! You just start with the soup! Teck says that it's too salty, and has had it every day since Tuesday.", "to": "" }

	# Wick, who has come to knock.
	n["ra_wi"] = { "branch": [["!rc_told & rc_met_wick", "ra_wi_k"], ["!rc_told", "ra_wi_l"], ["", "ra_wi_s"]] }
	n["ra_wi_s"] = { "who": "wick", "t": "I come on Thursdays, for supper. I can't eat. They give me a plate and argue about where I should float. Last week I had an opinion. Out loud! It was about the salt. It was a very SMALL one. They were so pleased that they all disagreed with it.", "ch": [
		{ "t": "How's school?", "to": "ra_wi_s1" },
		{ "t": "What have you asked lately?", "to": "ra_wi_s2" },
		{ "t": "Enjoy your supper, Wick.", "to": "" }] }
	n["ra_wi_s1"] = { "who": "wick", "t": "I got a B for Asking. I was so happy. I've known how every star in the sky will end since I was very small, and I've never before had a B.", "to": "" }
	n["ra_wi_s2"] = { "who": "wick", "t": "Whether it hurts, being solid. If anybody minds the dark. What 'cheese' is for. I ask one a day. My people wrote to say that they were worried about me. I asked them why. They didn't know. They've started ASKING each other.", "to": "" }
	n["ra_wi_l"] = { "who": "sys", "set": ["rw_wi", "j:sp_ahead", "j:rc_p_wick"], "t": "It's hanging in the corner of the lock with its lamp off, as if that would help: a tall glass seed as big as a door, with a slow light turning in it. It has a first-year's Service scarf round the middle.", "to": "ra_wi_l2" }
	n["ra_wi_k"] = { "who": "wick", "t": "Hello. It's me again. You left before I'd said it, and then so did I. I've come here every Thursday since. I get as far as the door. I think that if somebody stood next to me, I might get as far as the wheel.", "ch": [
		{ "t": "Come on, then. We'll go in together.", "set": ["rw_told=self", "rc_told=self"], "to": "ra_wi_l3" },
		{ "t": "Would it be easier if I told them for you?", "set": ["rw_told=you", "rc_told=you"], "to": "ra_wi_l5" },
		{ "t": "Next Thursday, perhaps.", "to": "" }] }
	n["ra_wi_l2"] = { "who": "wick", "t": [
		"Hello. I'm Wick, from your school. It was me who stopped them, the first time. There was a tear in the road, and there were nine minutes, and I put out my hand. I mended the road. I never said.",
		"I've come here every Thursday since. I get as far as the door. I think that if somebody stood next to me, I might get as far as the wheel."], "ch": [
		{ "t": "Come on, then. We'll go in together.", "set": ["rw_told=self", "rc_told=self"], "to": "ra_wi_l3" },
		{ "t": "Would it be easier if I told them for you?", "set": ["rw_told=you", "rc_told=you"], "to": "ra_wi_l5" },
		{ "t": "Next Thursday, perhaps.", "to": "" }] }
	n["ra_wi_l3"] = { "who": "sys", "bg": "reach_way", "t": "It knocks. It hasn't got a hand, so it does it with a light. It tells them all of it: the tear, the nine minutes, the hand. When it gets to the part about the Thursdays, it goes dark, and has to start again.", "to": "ra_wi_l4" }
	n["ra_wi_l4"] = { "who": "teck", "bg": "reach_way", "t": "EVERY Thursday? Out THERE? We have supper on Thursdays! There's been a place going begging since the spring! ...Captain, I object. I object to all of it. Is it cold? Somebody turn the heating up. Lay another plate!", "to": "ra_wi_l6" }
	n["ra_wi_l5"] = { "who": "muro", "bg": "reach_way", "t": "A hand. Put out from nowhere, to stop us walking off a cliff. And it's been standing on the mat ever since. ...Item four, 'Why'. Done. Item five. Ambassador, would you kindly go back out there and tell it that in this house, one KNOCKS?", "to": "ra_wi_l6" }
	n["ra_wi_l6"] = { "who": "sys", "t": "In the captain's log, there has been a blank next to item four for a very long time. She fills it in. Her writing's quite steady. Then she looks at it, and underlines it, twice.", "to": "" }

	n["ra_mu"] = { "branch": [["rc_told==quiet & !rw_told", "ra_mu_q"], ["rw_mu", "ra_mu_hub"], ["reach==tow", "ra_mu_t"], ["reach==coil", "ra_mu_c"], ["reach==asked", "ra_mu_a"], ["", "ra_mu_l"]] }
	n["ra_mu_q"] = { "who": "muro", "t": "Ambassador. You're four minutes early. Excellent. You'll excuse me if I stop talking at fourteen minutes past nine. I do it every night. I listen. It's item four, you see. It only says 'Unknown', and I've never liked the look of it.", "ch": [
		{ "t": "I know what stopped you. I knew then. I ought to have said.", "set": ["rw_told=you", "rc_told=you"], "to": "ra_mu_q1" },
		{ "t": "I hope that you find out.", "to": "ra_mu_q0" }] }
	n["ra_mu_q0"] = { "who": "muro", "t": "So do I. One doesn't mind a thing being terrible. One does like it to be a THING.", "to": "" }
	n["ra_mu_q1"] = { "who": "sys", "t": "You tell her. The tear in the road. The nine minutes. Somebody very old and very young, who put out a hand, and was then too ashamed to knock. She doesn't interrupt. It's gone a quarter past nine by the time you've finished, and she hasn't once looked at the clock.", "to": "ra_mu_q2" }
	n["ra_mu_q2"] = { "who": "muro", "set": ["rw_mu"], "t": [
		"I've listened for that every single night. ...You were being kind. I can see that. It's exactly the same thing that it did, isn't it? You both decided what I could bear.",
		"Item one: I'm cross. Item two: thank you. I expect that they'll have changed places by the soup. Sit down. Teck, fetch a chair. I KNOW we haven't got one."], "to": "" }
	n["ra_mu_t"] = { "who": "muro", "set": ["rw_mu"], "t": "Good evening. You're four minutes early. Excellent. We've made harbour, and left it again. Item six came too. I've had it moved, in the list. It used to come under 'Offers'. It's under 'Crew'.", "to": "ra_mu_hub" }
	n["ra_mu_c"] = { "who": "muro", "set": ["rw_mu"], "t": "Good evening. You're four minutes early. Excellent. I trust your coil came back to you in good order? We've got one of our own now. We've got three. Ansa says that one is never going to be the person who hasn't got a spare again.", "to": "ra_mu_hub" }
	n["ra_mu_a"] = { "who": "muro", "set": ["rw_mu"], "t": "Good evening. You're four minutes early. Excellent. She's never run so well, you know. She was asked. I've begun trying it on the crew. 'Would you like to take the watch?' It's dreadful. They say what they'd LIKE.", "to": "ra_mu_hub" }
	n["ra_mu_l"] = { "who": "muro", "set": ["rw_mu"], "t": "Good evening. You're four minutes early. Excellent. The tug got us in, eight days, no harm done. We've had her up on the slip since. They couldn't find one thing wrong with her. I've sailed on a mystery before. One gets used to the draught.", "to": "ra_mu_hub" }
	n["ra_mu_hub"] = { "who": "muro", "t": "Item three, questions. Go on.", "ch": [
		{ "t": "What's on the list today?", "to": "ra_mu_li" },
		{ "t": "Where are you bound?", "to": "ra_mu_bo" },
		{ "t": "Have you ever got as far as item eleven?", "if": "rc_mu_calm", "to": "ra_mu_el" },
		{ "t": "Carry on, Captain.", "to": "" }] }
	n["ra_mu_li"] = { "who": "muro", "t": "Item one, tea. Item two, more tea. Item three, you. Item four's done, or I've stopped looking at it. Item five, someone has been feeding the basil. The basil is a CORAL. I suspect the engineer.", "to": "ra_mu_hub" }
	n["ra_mu_bo"] = { "who": "muro", "t": "Pellow. There's a report of a duck. We went there once for ice and it was a sort of duck, and I've never had the chance to apologise.", "to": "ra_mu_hub" }
	n["ra_mu_el"] = { "who": "muro", "t": "Panic? We did it in March. I set aside the whole afternoon. It was over in ten minutes, and everybody felt so much better that we've made it a regular thing.", "to": "ra_mu_hub" }

	# Teck, and three jars.
	n["ra_te"] = { "branch": [["rw_te", "ra_te_hub"], ["", "ra_te_1"]] }
	n["ra_te_1"] = { "who": "teck", "set": ["rw_te"], "t": "I object! ...No, I don't, it's you. I do object to how long it's been. Sit. You can't; there aren't any chairs. Hover. I want you for something.", "to": "ra_te_hub" }
	n["ra_te_hub"] = { "who": "teck", "t": "There are three jars here, on the table. It's a game for the night watch. Go on. Ask me what they're for. I've been standing next to them for an HOUR.", "ch": [
		{ "t": "What are they for?", "to": "ra_nw_1" },
		{ "t": "Have you agreed with anybody lately?", "to": "ra_te_ag" },
		{ "t": "No. (Teck will enjoy that.)", "to": "ra_te_no" }] }
	n["ra_te_no"] = { "who": "teck", "t": "HAH! Oh, that's good. That's very good. You'd have made a decent Objector. You've the wrong number of arms for the suit.", "to": "" }
	n["ra_te_ag"] = { "who": "teck", "t": "With Ansa, about the soup. It was over in a moment. We both said that it wouldn't happen again, and then there was a dreadful pause, because we'd agreed on THAT.", "to": "ra_te_hub" }
	n["ra_nw_1"] = { "who": "teck", "t": "One jar's got the biscuit in it. Red, green or white. We each say one thing about it. Your job is to find the biscuit. First round. Listen: this time, exactly ONE of us is wrong.", "to": "ra_nw_1q" }
	n["ra_nw_1q"] = { "who": "sys", "t": "The captain says: 'It's in the white jar.' Ansa says: 'It's in the white jar.' And Teck says: 'It's in the green jar.' One of them is wrong.", "ch": [
		{ "t": "The red jar.", "to": "ra_nw_1n" }, { "t": "The green jar.", "to": "ra_nw_1n" }, { "t": "The white jar.", "to": "ra_nw_1y" }] }
	n["ra_nw_1n"] = { "who": "teck", "t": "Objection! Then there'd be two of us wrong, at the least. I said ONE. Count us. Count us again. I don't mind which of us it is. I mind how many.", "to": "ra_nw_1q" }
	n["ra_nw_1y"] = { "who": "teck", "t": "White. It was me that was wrong. It usually is, in round one; I volunteer. Round two. This time exactly one of us is RIGHT.", "to": "ra_nw_2q" }
	n["ra_nw_2q"] = { "who": "sys", "t": "The captain says: 'It's in the red jar.' Ansa says: 'It isn't in the green jar.' And Teck says: 'It isn't in the red jar.' Only one of them is right.", "ch": [
		{ "t": "The red jar.", "to": "ra_nw_2n" }, { "t": "The green jar.", "to": "ra_nw_2y" }, { "t": "The white jar.", "to": "ra_nw_2n" }] }
	n["ra_nw_2n"] = { "who": "teck", "t": "Objection! Put it in that jar, and go round the table. Who'd be right? You'll get to two. Two's a crowd. Try it in another one, and count again.", "to": "ra_nw_2q" }
	n["ra_nw_2y"] = { "who": "teck", "t": "Green! So the captain's wrong, and Ansa's wrong, and I'm right, and I'd like that written down. Last round. Exactly one of us is right again. Only now we're talking about each other. That's when it gets good.", "to": "ra_nw_3q" }
	n["ra_nw_3q"] = { "who": "sys", "t": "The captain says: 'It's in the white jar.' Ansa says: 'The captain is wrong.' And Teck says: 'It isn't in the red jar.' Only one of them is right.", "ch": [
		{ "t": "The red jar.", "to": "ra_nw_3y" }, { "t": "The green jar.", "to": "ra_nw_3n" }, { "t": "The white jar.", "to": "ra_nw_3n" }] }
	n["ra_nw_3n"] = { "who": "teck", "t": "Objection! Either the captain's right, or Ansa is; they can't both be. So that's your one, used up already. Then what must I be? ...Say it. I can take it.", "to": "ra_nw_3q" }
	n["ra_nw_3y"] = { "who": "teck", "set": ["rw_night", "j:rw_r_night"], "t": "RED! Because I was wrong! You had to be willing to think that I was wrong! You'd be amazed how many people stick there. They like me too much. It's a terrible weakness in a navigator.", "to": "ra_nw_end" }
	n["ra_nw_end"] = { "who": "sys", "t": "You take the lid off the red jar. It's full of a sort of pale brown fog. 'Yes,' says Teck. 'It WAS a biscuit. It's the principle of the thing.' On the other side of the table the captain is quietly crossing something off.", "to": "" }
	n["ra_rtable"] = { "branch": [["rc_told==self", "ra_rt_4"], ["", "ra_rt_3"]] }
	n["ra_rt_3"] = { "who": "sys", "t": "The round table has three places and no head. Under the glass is a chart, with a green line running right across it and off the other side. Where it used to stop, somebody has written 'RUDE', and someone else has put 'CARRIED ON REGARDLESS'.", "to": "" }
	n["ra_rt_4"] = { "who": "sys", "t": "The round table has four places now, and still no head. The fourth has a plate, a spoon, and no chair, with a neat ring drawn on the ceiling to show where somebody likes to float. It has been moved twice. There's correspondence about it.", "to": "" }
	n["ra_console"] = { "who": "sys", "t": "The console is awake from end to end, all green and gold, humming to itself. Only one lamp is out. The label says 'KETTLE'. There's a queue of three small notes next to it, each one accusing somebody different.", "to": "" }

	# The heart.
	n["ra_an"] = { "branch": [["reach==coil", "ra_an_c"], ["", "ra_an_1"]] }
	n["ra_an_1"] = { "who": "ansa", "t": "Listen to her! No, put your hand there. There. Isn't she well? She's better than well, she's SMUG. I tell her that you've come, and she does that.", "ch": [
		{ "t": "Does Teck still read to her?", "if": "rc_an_talk", "to": "ra_an_t" },
		{ "t": "How's the crack?", "to": "ra_an_k" },
		{ "t": "She sounds happy.", "to": "ra_an_h" }] }
	n["ra_an_c"] = { "who": "ansa", "t": "It's you! How's the cutting? The one that I gave you, from her? Are you keeping it wet? Are you telling it things?", "ch": [
		{ "t": "Quill? How's the cutting?", "to": "ra_an_cq" },
		{ "t": "Does Teck still read to her?", "if": "rc_an_talk", "to": "ra_an_t" },
		{ "t": "It's doing well.", "to": "ra_an_h" }] }
	n["ra_an_cq"] = { "who": "quill", "t": "It has put out a second leaf, madam. I've been reading it the shipping forecast. I began with the regulations, but it wilted. It seems to be particularly fond of fog.", "to": "ra_an_cq2" }
	n["ra_an_cq2"] = { "who": "ansa", "t": "FOG! She was just the same! Oh, that's her all over. Only twenty-nine years to go. Don't let it hear you say that it's slow.", "to": "" }
	n["ra_an_t"] = { "who": "ansa", "t": "Every night. Teck says it's a test of the acoustics. Last night it was a love story. I stood outside and listened to it being objected to, chapter by chapter, right to the end. 'That,' says Teck, 'is a very unlikely outcome.' And sniffed.", "to": "" }
	n["ra_an_k"] = { "branch": [["reach==asked", "ra_an_k2"], ["", "ra_an_k1"]] }
	n["ra_an_k1"] = { "who": "ansa", "t": "It's still there. It'll always be there. I've stopped apologising to her about it. I say good morning to it now, separately. It's got a new barnacle.", "to": "" }
	n["ra_an_k2"] = { "who": "ansa", "t": "It gives a bit of light at night. You can see it from the passage. I don't put the lamp on now when I come down to sit with her. I had a lamp in here for thirty years, and I never knew that I'd only been keeping HER awake.", "to": "" }
	n["ra_an_h"] = { "who": "ansa", "t": "She is. She is! It's nice when somebody else can hear it. You start to think that you're only being fond.", "to": "" }
	n["ra_heart"] = { "who": "sys", "t": "The heart: big as a carriage, rosy, warm right through the glove. Thump. Thump-thump. You find that you've started to breathe in time with it. So, when you look round, has everyone.", "to": "" }
	n["ra_intake"] = { "who": "sys", "t": "The intake. No ice. Somebody has tied a small knitted collar round the pipe, where the ice used to be. The label on it, in the captain's hand, says: 'IN CASE I WAS RIGHT.'", "to": "" }
	n["ra_log"] = { "branch": [["rc_told==quiet", "ra_log_q"], ["reach==left & !rc_told", "ra_log_q"], ["", "ra_log_1"]] }
	n["ra_log_q"] = { "who": "sys", "t": "The log drum. The red line goes up and down, up and down, as steady as anything. You turn it back. There are the days when it lay flat. Next to them someone has written a question mark, and gone over it, on a good many different nights, until the paper's nearly through.", "to": "" }
	n["ra_log_1"] = { "who": "sys", "t": "The log drum. The red line goes up and down, up and down, as steady as anything. You turn it back. There are the days when it lay flat. Next to them, in the margin, somebody has drawn a very small hand.", "to": "" }
	n["ra_rbench"] = { "who": "sys", "t": "Tools, each in its own sleeve of soft weed. None of them is missing. A label says: 'Teck returned this.' Below it: 'Teck denies that as well.'", "to": "" }

# ---------------------------------------------------------------- Aboard the Wren

# Suppers for the four, alongside the six in story_wren.gd.
static func _suppers(n: Dictionary) -> void:
	var nxt := "Did we do right by them?"
	var other := "Let's just eat."
	n["sup_weekend"] = { "who": "sys", "set": ["sup_weekend"], "t": "Supper is a pasty, from Lunch, wrapped in paper that says THANK YOU FOR YOUR CUSTOM with CUSTOM crossed out. Quill has put it on the good plate. It has pulled to starboard.", "to": "sup_weekend_b" }
	n["sup_weekend_b"] = { "branch": [["weekend==people", "sup_wd_p"], ["weekend==paper", "sup_wd_r"], ["weekend==stay", "sup_wd_s"], ["", "sup_wd_l"]] }
	n["sup_wd_p"] = { "who": "quill", "t": "Under 'Origin' you wrote 'Us. Then themselves.' I've filed six hundred of those forms, Ambassador. I never thought to look at one and wonder if I could be on it.", "ch": [{ "t": nxt, "to": "sup_wd_x" }, { "t": other, "to": "sup_wd_e" }] }
	n["sup_wd_r"] = { "who": "quill", "t": "Nineteen counted forty-one pieces of string on the grass, and then he picked them all up, and rolled them into a ball. He asked me if I thought that anybody would want it. I've got it here. It's quite good string.", "ch": [{ "t": nxt, "to": "sup_wd_x" }, { "t": other, "to": "sup_wd_e" }] }
	n["sup_wd_s"] = { "who": "quill", "t": "He walked all the way round that cushion. I timed it, from habit: four minutes. I knew just what he was thinking. 'If I sit down, who'll be standing up?' And then somebody was, and it wasn't his turn.", "ch": [{ "t": nxt, "to": "sup_wd_x" }, { "t": other, "to": "sup_wd_e" }] }
	n["sup_wd_l"] = { "who": "quill", "t": "We didn't sign. It was a perfectly good answer. But he's still out there with the clipboard, Ambassador. We saved forty-one people from a drawer, and I keep thinking about the forty-second, who had climbed in by himself and shut it.", "ch": [{ "t": nxt, "to": "sup_wd_x" }, { "t": other, "to": "sup_wd_e" }] }
	n["sup_wd_x"] = { "branch": [["wd_quill==asked", "sup_wd_x1"], ["wd_quill==kept", "sup_wd_x2"], ["wd_quill==freed", "sup_wd_x3"], ["", "sup_wd_x4"]] }
	n["sup_wd_x1"] = { "who": "quill", "t": "You did right by me. You asked what I wanted, and then you waited, and it took me quite a time to find it. Nobody had been in there for years. It was on the top shelf. It was this.", "to": "sup_wd_e" }
	n["sup_wd_x2"] = { "who": "quill", "t": "You told me the truth when I asked you for something else. I've turned it over since. I believe I'd have been rather hurt if you'd been sensible about it.", "to": "sup_wd_e" }
	n["sup_wd_x3"] = { "who": "quill", "t": "You let me go, and you meant it, and so I was able to come back. I don't think it would have worked in any other order. I have tried to draw it as a diagram. It comes out as a circle.", "to": "sup_wd_e" }
	n["sup_wd_x4"] = { "who": "quill", "t": "By them? I should think so. ...There was a light on in the window, as we went. It's still on. I can see it from here, if I stand by the port locker. I've been standing by the port locker.", "to": "sup_wd_e" }
	n["sup_wd_e"] = { "who": "sys", "t": "You eat the pasty. It's extraordinarily good. The long-range set clicks. 'Hello, dears,' it says. 'I've no message. Is that one of Lunch's?'", "to": "" }

	n["sup_clinker"] = { "who": "sys", "set": ["sup_clinker"], "t": "Supper is soup. There's nothing on Clinker that a person could eat; they gave you a very nice rock. Quill has set it in the middle of the table, by the salt, where one might put flowers.", "to": "sup_clinker_b" }
	n["sup_clinker_b"] = { "branch": [["clinker==made", "sup_ck_m"], ["clinker==reached", "sup_ck_r"], ["clinker==waited", "sup_ck_w"], ["", "sup_ck_l"]] }
	n["sup_ck_m"] = { "who": "quill", "t": "We made somebody, Ambassador. Or we finished somebody off. I'm not sure that's how one says it. In three thousand million years, nobody there had ever been wanted beforehand. I know what that's like. I hope that it's as nice as I remember.", "ch": [{ "t": nxt, "to": "sup_ck_x1" }, { "t": other, "to": "sup_ck_e" }] }
	n["sup_ck_r"] = { "who": "quill", "t": "I put it an arm's length off, and then I moved it back an inch. I've asked myself why. I think that I wanted to be quite certain that whoever got up had wanted to. It's a very small inch. I'd like it on my record.", "ch": [{ "t": nxt, "to": "sup_ck_x1" }, { "t": other, "to": "sup_ck_e" }] }
	n["sup_ck_w"] = { "who": "quill", "t": "I had the little door open all night, and the copper just inside it. Nobody asked me for it, and I didn't say. I told you, and you didn't say either. And towards morning it stopped. ...I don't believe that we did wrong. I'd just like not to be brisk about it.", "ch": [{ "t": nxt, "to": "sup_ck_x2" }, { "t": other, "to": "sup_ck_e" }] }
	n["sup_ck_l"] = { "who": "quill", "t": "I find that I've left a space for it in the log, Ambassador. 'Outcome.' I don't usually leave spaces. It's a small one. It's about the size of a sleeping dog.", "ch": [{ "t": nxt, "to": "sup_ck_x3" }, { "t": other, "to": "sup_ck_e" }] }
	n["sup_ck_x1"] = { "who": "quill", "t": "It said 'Oh.' I should think that's the whole of the evidence. I've been over it a number of times, and I can't find anything in it that sounds like a complaint.", "to": "sup_ck_e" }
	n["sup_ck_x2"] = { "who": "quill", "t": "Nobody had ever sat with one before. Four hundred of them, and always the one person, by herself, with the names. By the end there wasn't room on the ground. That was us, I think. We only sat down first.", "to": "sup_ck_e" }
	n["sup_ck_x3"] = { "who": "quill", "t": "I think we were polite. I've looked it up, and it isn't the same thing, but it isn't the opposite either. We might go back and ask. It's nine days. I've already worked it out. I happened to be passing the chart.", "to": "sup_ck_e" }
	n["sup_ck_e"] = { "who": "sys", "t": "You say good night to the rock, to be on the safe side. You're at the door before you're sure that it didn't say anything.", "to": "" }

	n["sup_went"] = { "who": "sys", "set": ["sup_went"], "t": "Supper is bread and beans. You each fetched your own. It wasn't planned. You've both just sat down with it when Quill, who doesn't eat, says that it fetched a plate as well, so as not to put you in the wrong.", "to": "sup_went_b" }
	n["sup_went_b"] = { "branch": [["went==swap", "sup_wn_s"], ["went==asked", "sup_wn_a"], ["went==secret", "sup_wn_x"], ["", "sup_wn_l"]] }
	n["sup_wn_s"] = { "who": "quill", "t": "The valve hasn't knocked for a fortnight. I used to wake at three and compose something cutting. I woke last night at three, and there was only quiet, and I lay there and thought about a small person with a very large flask.", "ch": [{ "t": nxt, "to": "sup_wn_x1" }, { "t": other, "to": "sup_wn_e" }] }
	n["sup_wn_a"] = { "who": "quill", "t": "You sat on that stool for an hour, and you did nothing. I have known five ambassadors, and I believe that's the hardest I've ever seen one work.", "ch": [{ "t": nxt, "to": "sup_wn_x1" }, { "t": other, "to": "sup_wn_e" }] }
	n["sup_wn_x"] = { "who": "quill", "t": "I haven't poured the water from that jar, Ambassador. The one that they left. It's in the locker. It's exactly what we were owed, and I can't seem to think of it as ours.", "ch": [{ "t": nxt, "to": "sup_wn_x2" }, { "t": other, "to": "sup_wn_e" }] }
	n["sup_wn_l"] = { "who": "quill", "t": "Nineteen hours. I keep doing the sum. We'd have held that plate in two. She knew it, and she said no, and you heard her. I've written 'correct' in the margin. I've written it rather small.", "ch": [{ "t": nxt, "to": "sup_wn_x3" }, { "t": other, "to": "sup_wn_e" }] }
	n["sup_wn_x1"] = { "who": "quill", "t": "I think that we did right by them once we'd stopped trying to. I haven't found a way to put that in the handbook. 'Step one: sit down.'", "to": "sup_wn_e" }
	n["sup_wn_x2"] = { "who": "quill", "t": "We did it for the child. And the child's the one who has to carry it. I would do it again, I think, and I'd be wrong again. I'd sooner tell you so over beans than leave you to find it in the report.", "to": "sup_wn_e" }
	n["sup_wn_x3"] = { "who": "quill", "t": "Yes. I dislike it very much. One of the things that nobody tells you about respect is how often you have to stand there, holding it, with your hands free.", "to": "sup_wn_e" }
	n["sup_wn_e"] = { "who": "sys", "t": "There's one more spoon on the table than there are people. Neither of you put it there. You leave it where it is.", "to": "" }

	n["sup_reach"] = { "who": "sys", "set": ["sup_reach"], "t": "Supper is a Hadal dish, sent over in a sealed drum, and called 'Agreement'. It's three different stews. They're meant to be eaten one after another, and complained about.", "to": "sup_reach_b" }
	n["sup_reach_b"] = { "branch": [["reach==tow", "sup_rc_t"], ["reach==coil", "sup_rc_c"], ["reach==asked", "sup_rc_a"], ["rc_met_wick", "sup_rc_lw"], ["", "sup_rc_l"]] }
	n["sup_rc_t"] = { "who": "quill", "t": "We push-started a starship. I've looked, and there's no entry for it. I have put it under 'Other', and in the box for 'Method' I've put 'Magnificent'.", "ch": [{ "t": nxt, "to": "sup_rc_x" }, { "t": other, "to": "sup_rc_e" }] }
	n["sup_rc_c"] = { "who": "quill", "t": "You gave away our only spare, and I said so, and I had it out of the locker before you'd answered. I've been trying to work out which of us that makes the reckless one.", "ch": [{ "t": nxt, "to": "sup_rc_x" }, { "t": other, "to": "sup_rc_e" }] }
	n["sup_rc_a"] = { "who": "quill", "t": "It could have moved the stars about, Ambassador, and it put its light up like a child in class. 'Would you like some help?' I have heard that said in ninety languages. I don't believe that I'd ever heard it ASKED.", "ch": [{ "t": nxt, "to": "sup_rc_x" }, { "t": other, "to": "sup_rc_e" }] }
	n["sup_rc_l"] = { "who": "quill", "t": "The tug had them, and they were in good hands. I only keep going back to that light at the lock. It flashed three times. I logged it as a reflection. I should like to have been less sure of myself.", "ch": [{ "t": nxt, "to": "sup_rc_x" }, { "t": other, "to": "sup_rc_e" }] }
	n["sup_rc_lw"] = { "who": "quill", "t": "The tug had them, and they were in good hands. But we knew, Ambassador. Somebody told us, in the lock, with its lamp off. And we cast off, and left it standing there with the whole of it still to say.", "ch": [{ "t": nxt, "to": "sup_rc_x" }, { "t": other, "to": "sup_rc_e" }] }
	n["sup_rc_x"] = { "branch": [["rc_told==self", "sup_rc_x1"], ["rc_told==you", "sup_rc_x2"], ["rc_told==quiet", "sup_rc_x3"], ["rc_met_wick", "sup_rc_x5"], ["", "sup_rc_x4"]] }
	n["sup_rc_x1"] = { "who": "quill", "t": "It said it for itself. All of it, twice, because the light went out. And they shouted, and then somebody asked if it was cold. I've put that in the log word for word. I thought it was the best thing I saw all year.", "to": "sup_rc_e" }
	n["sup_rc_x2"] = { "who": "quill", "t": "You told them the truth, and you told it kindly. I do notice that it wasn't yours. I don't say that as a fault. There's a list now, with 'KNOCK' on it. Perhaps we ought to have a copy.", "to": "sup_rc_e" }
	n["sup_rc_x3"] = { "who": "quill", "t": "I'm not sure that we did. She wrote down 'Unknown', and it was in our pockets the whole time. You meant it gently. So did the one who stopped the ship. I can't seem to get a sheet of paper between the two.", "to": "sup_rc_e" }
	n["sup_rc_x4"] = { "who": "quill", "t": "We never found out what stopped them. They're safe, and they're warm, and there's a line in somebody's log with nothing after it. I'm a survey unit. I don't care for a blank.", "to": "sup_rc_e" }
	n["sup_rc_x5"] = { "who": "quill", "t": "I'm not certain. There's a line in the captain's log that says 'Why', with nothing after it, and we could have filled it in from memory. It wasn't ours to say. I only wish that we'd stayed until somebody did.", "to": "sup_rc_e" }
	n["sup_rc_e"] = { "who": "sys", "t": "The first stew is too hot, and the second is too salt. The third is perfect, and you find that you slightly resent it. 'I believe that's the idea,' says Quill.", "to": "" }

# One letter from each, some while after. They come in the ordinary post.
static func _letters(n: Dictionary) -> void:
	var b := []
	for w in ["reach", "weekend", "clinker", "went"]:
		b.append([w + "_done & !lt_" + w, "lt_" + w])
	b.append(["", "lt_none"])
	n["lt_hub"] = { "branch": b }
	n["lt_none"] = { "who": "quill", "t": "No post, Ambassador. I did look twice. I looked behind the tray.", "to": "" }
	n["lt_weekend"] = { "branch": [["weekend==people", "lt_wd_p"], ["weekend==paper", "lt_wd_r"], ["weekend==stay", "lt_wd_s"], ["", "lt_wd_l"]] }
	n["lt_wd_p"] = { "who": "sys", "set": ["lt_weekend"], "t": "A very stiff envelope, with a crest. 'FROM THE SOVEREIGN PEOPLE OF WEEKEND. We have been asked to send a delegate to the Assembly. We drew straws, and Magnificent got it, and has gone and hidden. PS. Is there a chair that takes four tonnes? PPS. It's all right, it's only shy. G.'", "to": "lt_more" }
	n["lt_wd_r"] = { "who": "sys", "set": ["lt_weekend"], "t": "A brown envelope, from the Office of Equipment. Inside is a letter, on official paper: 'Dear Sir or Madam, further to the nine hundred, we have found two more, behind a radiator. They'd like to know if there's a lawn.' Someone has added in pencil: 'I put the box there. For the name. I'm eighty-eight. I'm so glad somebody noticed.'", "to": "lt_more" }
	n["lt_wd_s"] = { "who": "sys", "set": ["lt_weekend"], "t": "A plain card, in very even handwriting. 'Dear Ambassador. I am writing to say that I've nothing to report. I have never sent one of these before. I enclose nothing. Yours, perhaps, Perhaps.'", "to": "lt_more" }
	n["lt_wd_l"] = { "who": "sys", "set": ["lt_weekend"], "t": "A form, 7-C, 'Notice of Continuing Attendance'. It's filled in quite correctly. Under 'Remarks', where there's usually nothing: 'Evening. The band played. I turned the pages. I was thanked.' It has been underlined, once, with a ruler.", "to": "lt_more" }
	n["lt_clinker"] = { "branch": [["clinker==made", "lt_ck_m"], ["clinker==reached", "lt_ck_r"], ["clinker==waited", "lt_ck_w"], ["", "lt_ck_l"]] }
	n["lt_ck_m"] = { "who": "sys", "set": ["lt_clinker"], "t": "It isn't a letter. It's a flat stone, by courier, thirty kilos, postage due. One side is covered from edge to edge with scratches, all of them the same. Quill holds the lamp to it. 'It says ON PURPOSE,' it tells you. 'Four hundred times. I think that it has just learned how to write its name.'", "to": "lt_more" }
	n["lt_ck_r"] = { "who": "sys", "set": ["lt_clinker"], "t": "A parcel. Inside: one spoon, slightly melted, and a note, dictated, in Luckily's grand manner. 'Your Excellencies. Somebody found this in the Field and has asked us to find out if it's yours. It isn't. We know that it isn't. The child is very firm that we should ASK.'", "to": "lt_more" }
	n["lt_ck_w"] = { "who": "sys", "set": ["lt_clinker"], "t": "A recording, on the low band. It's four hundred and one names, in a small clear voice, with a pause after each one. Near the end the voice wobbles. Someone much older joins in, and they do the last few together.", "to": "lt_more" }
	n["lt_ck_l"] = { "who": "sys", "set": ["lt_clinker"], "t": "A recording, on the low band, with no address and no message. It's two notes, over and over, and a gap. Then in the gap, just once, there's a whistle. It goes on for four seconds. Quill has played it thirty-one times.", "to": "lt_more" }
	n["lt_reach"] = { "branch": [["rc_told==self", "lt_rc_s"], ["rc_told==you", "lt_rc_y"], ["rc_told==quiet", "lt_rc_q"], ["", "lt_rc_l"]] }
	n["lt_rc_s"] = { "who": "sys", "set": ["lt_reach"], "t": "A letter in three different inks. 'We've been asked to say that all is well. (M.) It is not ALL well, the soup's cold. (T.) She's purring! (A.)' Then, at the bottom, there's a scorch mark in the shape of a small neat star. 'That's Wick,' somebody has put. 'It's learning to sign.'", "to": "lt_more" }
	n["lt_rc_y"] = { "who": "sys", "set": ["lt_reach"], "t": "A list, headed 'Correspondence'. 'Item one: thank you. Item two: your friend has been to supper. It knocked. It knocked for twelve minutes, as we were all arguing over who should get the door. Item three: come yourself. Item four: done.'", "to": "lt_more" }
	n["lt_rc_q"] = { "who": "sys", "set": ["lt_reach"], "t": "'Dear Ambassador. All well. We are nine days ahead of ourselves. A curious thing: at nine-fourteen every night I find that I put down my tea. I wondered whether, in all your travels, you'd ever heard of a ship that simply stopped. You'd have said, of course. Yours, Muro.'", "to": "lt_more" }
	n["lt_rc_l"] = { "who": "sys", "set": ["lt_reach"], "t": "'Dear Ambassador. Home and dry, or as you'd say, home and wet. They can't find anything the matter with her. Teck is unbearable. There was a light outside the lock again on Thursday. We've put a lamp on for it, in case it's shy. Yours, Muro.'", "to": "lt_more" }
	n["lt_went"] = { "branch": [["went==swap", "lt_wn_s"], ["went==asked", "lt_wn_a"], ["went==secret", "lt_wn_x"], ["", "lt_wn_l"]] }
	n["lt_wn_s"] = { "who": "sys", "set": ["lt_went"], "t": "An envelope, with nobody's name on it. There's nothing inside. On the back, in letters that go uphill: 'THIS IS NOT A LETTER BECAUSE NOBODY HELPED ME WITH IT. I SPELLED IT ALL. CARRIED.' Quill has put it on the wall, over the feed valve.", "to": "lt_more" }
	n["lt_wn_a"] = { "who": "sys", "set": ["lt_went"], "t": "One sheet, folded very small. 'We would like to know how you do the thing with the beans. PLEASE.' The last word has been gone over so hard that it has come through the paper.", "to": "lt_more" }
	n["lt_wn_x"] = { "who": "sys", "set": ["lt_went"], "t": "An envelope with no heading, and no stamp from anywhere. There's a drawing in it: a ship, a small figure underneath with a light, and a face at a window. On the back it says, 'I STILL HAVNT TOLD. IT IS HEAVY BUT I AM GETTING STRONGER. K.I.'", "to": "lt_more" }
	n["lt_wn_l"] = { "who": "sys", "set": ["lt_went"], "t": "One sheet. 'The tank is sound. I thought that you'd want to know, and that you wouldn't ask. That was well done. M.' And below, in another hand: 'I held it. HELD.'", "to": "lt_more" }
	n["lt_more"] = { "branch": [["reach_done & !lt_reach", "lt_more_q"], ["weekend_done & !lt_weekend", "lt_more_q"], ["clinker_done & !lt_clinker", "lt_more_q"], ["went_done & !lt_went", "lt_more_q"], ["", ""]] }
	n["lt_more_q"] = { "who": "quill", "t": "There's another, Ambassador.", "ch": [
		{ "t": "Let's have it.", "to": "lt_hub" },
		{ "t": "Tomorrow. Make it last.", "to": "" }] }

# Threads the above into the menus the older files made.
static func weave(n: Dictionary) -> void:
	var fly: Array = n["rv_fly"]["ch"] # a chart, not a list: there is room
	for w in WORLDS:
		fly.insert(fly.size() - 1, { "t": NAMES[w] + ".", "if": OPEN[w], "to": "rv_go_" + w })
	var ms: Array = n["ms_hub"]["ch"]
	ms.push_front({ "t": "Is there any post?", "if": "loc==space & reach_done | weekend_done | clinker_done | went_done", "to": "lt_hub" })
	var mus: Array = n["ms_music"]["ch"]
	mus.insert(mus.size() - 1, { "t": "Weekend: band tonight, four o'clock.", "if": "weekend_done", "set": ["mus:weekend"], "to": "" })
	mus.insert(mus.size() - 1, { "t": "Clinker: two notes and a gap.", "if": "clinker_done", "set": ["mus:clinker"], "to": "" })

# The four of them, a sentence or two each, for the last page of the story.
static func echo(s: Dictionary) -> Array:
	var bits := []
	if s.get("weekend_done", false):
		var a: String = str({
			"people": "Weekend has sent its first ambassador abroad. It's Gerald. He got as far as the gate, and was very moved.",
			"paper": "At Weekend they've had to build a second bandstand. Both bands play at once, and nobody has had the heart to mention it.",
			"stay": "At Weekend, somebody called Perhaps has asked if there's a form for being happy. There isn't. He has left it at that." }.get(str(s.get("weekend", "")),
			"At Weekend there's a clipboard hanging on a nail. Nobody has looked at it since the spring." if s.get("rw_late", false) else "At Weekend, Unit Nineteen has been seen to sit. It was only for a moment, and he has asked that it not be minuted."))
		bits.append([a, "weekend_dusk"])
	if s.get("clinker_done", false):
		bits.append([str({
			"made": "On Clinker, a child called On Purpose has asked what the storm is for. 'It isn't FOR anything,' said Luckily. 'It's just very good.'",
			"reached": "On Clinker, somebody has dropped an entire bell in the Field, by accident, and gone away whistling.",
			"waited": "On Clinker they say all the names aloud, once a year, in the dark. It takes until morning. Nobody has ever gone home early." }.get(str(s.get("clinker", "")),
			"From Clinker, on the low band: two notes, and a gap, and somebody whistling through the gap.")), "clinker_oh" if s.get("clinker", "") != "waited" else "clinker_field"])
	if s.get("went_done", false):
		bits.append([str({
			"swap": "On the String, a child called Carried is teaching somebody smaller to carry a jar. It's mostly a matter of not helping.",
			"asked": "On the String they've said 'please' two thousand times. They still count. It's so as not to waste any.",
			"secret": "Nobody knows where the String is now. There's a jar of water aboard the Wren that you have never quite been able to drink." }.get(str(s.get("went", "")),
			"On the String, somebody called Held has grown out of one cloak and into the next. The stitches are neat down both sides.")), "string"])
	if s.get("reach_done", false):
		var told := str(s.get("rc_told", ""))
		bits.append([str({
			"self": "The Third Opinion is out past the lanes, with four places laid at a table for three. One is for somebody who can't eat, and who has never once been late.",
			"you": "Captain Muro has sent a line round the whole Hadal fleet. 'If somebody knocks, let them in. If somebody doesn't, leave the lamp on.'",
			"quiet": "On a ship a long way off, every night at fourteen minutes past nine, a captain stops talking, and listens." }.get(told,
			"The Third Opinion has a hook by her outer door with nothing on it, and a card: 'FOR WHOEVER IT WAS.'")), "reach_lit"])
	var out := []
	var i := 0
	while i < bits.size():
		var txt: String = bits[i][0]
		if i + 1 < bits.size():
			txt += " " + bits[i + 1][0]
		out.append(["sys", txt, bits[i][1]])
		i += 2
	return out
