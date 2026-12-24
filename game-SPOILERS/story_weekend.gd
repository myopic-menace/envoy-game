extends RefCounted

# Weekend: the town where retired service robots live.

const PLACES := ["weekend"]

static func missions() -> Dictionary:
	return {
		"wd_m": { "steps": ["wd_met_19", "wd_met_doris", "wd_met_monday"], "done": "weekend_done", "title": "Weekend", "text": "'Come any time. We're not doing anything.' A town of forty-one retired robots, and one that hasn't retired, with a clipboard. It says that it needs an ambassador's signature. That's you." },
	}

static func journal() -> Dictionary:
	return {
		"wd_w": { "cat": "Worlds", "world": "Weekend", "title": "Weekend", "text": "A small rock with a glass lid, a green, thirteen houses and a bandstand. The sun is a lamp on a rail; they stop it at four in the afternoon, because everybody likes four in the afternoon. Population forty-one, all retired. There is a waiting list for the shuffleboard." },
		"wd_p_doris": { "cat": "People", "world": "Weekend", "title": "Doris", "text": "Was the telephone exchange at Port Harcourt for sixty-eight years, all of it. Now runs the parlour. Knows everybody's business, and has never once repeated it, but will tell you that you ought to ring your mother." },
		"wd_p_monday": { "cat": "People", "world": "Weekend", "title": "Monday", "text": "Was the alarm at a rolling mill. Still rings the bell at six every morning, in a town where nobody has anything to get up for. Has been asked to stop, by petition, nine times." },
		"wd_p_nineteen": { "cat": "People", "world": "Weekend", "title": "Unit Nineteen", "text": "An audit unit from the Office of Equipment. Seventy-nine years and eleven months in service, and not one mark on the file. Sent to bring back forty-one surplus items. Doesn't care for the word 'items'. Uses it anyway." },
		"wd_r_12b": { "cat": "Records", "world": "Weekend", "title": "Form 12-B", "text": "'Release on Completion of Service.' One page, for any unit that has done eighty years. There's a box for the date and a box for a name. Nobody knows who put the second one there. It isn't in the draft, and it is in pencil." },
	}

static func hint(s: Dictionary) -> String:
	if not s.get("wd_met_19", false):
		return "There's somebody by the bandstand in a blue hat, Ambassador, standing up very straight on a lawn. I'd begin there. I know the type. I was the type."
	if not s.get("wd_met_doris", false):
		return "The parlour, with the striped awning. If anybody in this town can tell us what the rules really say, it will be the one with the telephones."
	if not s.get("wd_met_monday", false):
		return "The red works, across the green. Somebody in there rings a bell every morning at six. I should like to know why. Nobody does a thing for that long without a reason."
	return "You've heard all of them. The one in the blue hat is still by the bandstand, waiting for a signature. What you say instead of signing is up to you."

static func nodes() -> Dictionary:
	var n := { }
	n["wd_go"] = { "who": "quill", "t": "Weekend. Two days. 'Come any time. We're not doing anything.' I... had thought that we'd be too busy, Ambassador. I looked at the schedule, hoping to find us too busy. We aren't.", "ch": [
		{ "t": "Set the course.", "to": "wd_go2" },
		{ "t": "Let me think.", "to": "" }] }
	n["wd_go2"] = { "who": "sys", "bg": "weekend_town", "set": ["loc=weekend", "j:wd_w", "m:wd_m"], "t": [
		"A rock, with a glass lid on. Under the lid there's a round green lawn, and a ring of houses that somebody has painted whatever colour they liked. A lamp the size of a cottage hangs over it on a rail. It is four o'clock there. It looks as if it generally is.",
		"There ought to be music. There's a bandstand, and it's empty. On the lawn, forty-one robots are standing in a line."], "to": "wd_go3" }
	n["wd_go3"] = { "who": "quill", "t": "They have labels on, Ambassador. Tied on, with string. I haven't seen that since I was issued.", "to": "" }
	n["wd_hatch"] = { "who": "sys", "t": "The boarding hatch. Beyond it there's a garden gate, and cut grass, and machine oil, and pie.", "ch": [
		{ "t": "Go through the gate.", "to": "!warp:weekend_green,12,13.6,u" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["wd_starmap"] = { "who": "sys", "t": "Weekend is on the star map as a very small dot. Somebody has drawn a deckchair next to it. Quill says that it wasn't them.", "to": "" }
	n["wd_comms"] = { "who": "sys", "t": "The long-range set. 'You're through to Weekend,' it says, before you've touched it. 'I've three lines free, dear, and a nice one with a bit of an echo. Who did you want?'", "to": "" }
	n["wd_qs"] = { "who": "quill", "t": "I thought I would stay aboard, Ambassador. There's a cupboard I have been meaning to do. What do you need?", "ch": [
		{ "t": "Where should I look next?", "to": "_hint" },
		{ "t": "Don't you want to see it?", "if": "!wd_q_see", "set": ["wd_q_see"], "to": "wd_qs_see" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["wd_qs_see"] = { "who": "quill", "t": "I can see it from here. It looks very nice. That's rather the trouble with it.", "to": "" }
	n["wd_helm"] = { "branch": [["wd_met_19", "wd_helm_b"], ["", "wd_helm_a"]] }
	n["wd_helm_a"] = { "who": "quill", "t": "Leave? Yes. By all means. I could have us under way in... no. No, that was unworthy. They have labels on. Go and see.", "to": "" }
	n["wd_helm_b"] = { "who": "quill", "t": "We could go. The form can't be used without your name on it. The auditor would wait. I believe that it would wait a very long time, and quite politely.", "ch": [
		{ "t": "Then we won't sign. Cast off.", "set": ["weekend=left"], "to": "wd_o_left" },
		{ "t": "Not yet.", "to": "" }] }

	# The green.
	n["ewd_gerald"] = { "branch": [["wd_ge", "wd_ge_2"], ["", "wd_ge_1"]] }
	n["wd_ge_1"] = { "who": "gerald", "set": ["wd_ge", "rc_ger", "j:rc_p_crew"], "t": [
		"Ambassador. Ground floor: lawns, music, light refreshments. I'm so sorry about the queue. We've been asked to stand in order of value. Lunch and I are next to one another. We were both rather touched.",
		"The gentleman in the blue hat is only doing his job. I keep telling the others so. I had a shaft to mind for forty-four years, and I'd have done just the same."], "to": "" }
	n["wd_ge_2"] = { "who": "gerald", "t": "My label says 'Lift, passenger, one.' It's quite correct. I only wish that it didn't say 'one'.", "to": "" }
	n["ewd_mag"] = { "branch": [["wd_ma", "wd_ma_2"], ["", "wd_ma_1"]] }
	n["wd_ma_1"] = { "who": "magn", "set": ["wd_ma", "rc_mag", "j:rc_p_crew"], "t": "...hello. You came. It's not usually like this. Usually there's a band. I'm the tuba. ...I could lift him up and put him outside. I wouldn't. But I keep thinking it, and I don't like it.", "to": "" }
	n["wd_ma_2"] = { "who": "magn", "t": "I put the sun up. Four hundred goes, the flower took. The sun took one. ...I think the flower's better.", "to": "" }
	n["ewd_lunch"] = { "branch": [["wd_lu", "wd_lu_2"], ["", "wd_lu_1"]] }
	n["wd_lu_1"] = { "who": "lunch", "set": ["wd_lu", "rc_lun", "j:rc_p_crew"], "t": "You're HERE! Have a pasty. Have two. I've given the auditor eleven, and he's filed them. In a DRAWER. I can smell them. He says they're 'evidence of a pasty'.", "to": "" }
	n["wd_lu_2"] = { "who": "lunch", "t": "If they take me back, will I have to charge again? You can tell me. ...Don't tell me. Have another pasty.", "to": "" }
	n["ewd_band"] = { "who": "sys", "t": "Music on the stands: a waltz, a march, and something called 'Slow Air for Lift and Loader'. On the rail hangs a notice. 'BAND TONIGHT, 4 O'CLOCK.' Under it, in smaller letters: 'It is always 4 o'clock. Just turn up.'", "to": "" }
	n["ewd_shuffle"] = { "who": "sys", "t": "The shuffleboard. There's a slate with the season's scores. Everyone on it has exactly the same number of points. It must have taken a great deal of arranging.", "ch": [
		{ "t": "Have a go.", "if": "!mg_board", "to": "wd_sh_1" },
		{ "t": "Have another go.", "if": "mg_board", "to": "!mini:board>wd_sh_after" },
		{ "t": "Leave it as it is.", "to": "" }] }
	n["wd_sh_1"] = { "who": "gerald", "t": "Oh, DO, Ambassador! I can keep the score from the queue. I've a very good view of it from my place. So has everybody. Nobody's looking. Everybody's looking.", "to": "!mini:board>wd_sh_after" }
	n["wd_sh_after"] = { "branch": [["mg_board>=100", "wd_sh_even"], ["", "wd_sh_out"]] }
	n["wd_sh_even"] = { "who": "sys", "t": "All along the line, forty-one robots with labels on are trying to applaud without moving. It sounds like a very well-behaved cutlery drawer. Someone chalks you up. You've got thirty. So has everybody.", "to": "wd_sh_19" }
	n["wd_sh_out"] = { "who": "sys", "t": "There's a short discussion, all the way down the line, out of the corners of their mouths. Then someone leans out and rubs a little off the slate, and puts a little on. You've got thirty. So has everybody.", "to": "wd_sh_19" }
	n["wd_sh_19"] = { "branch": [["wd_sh_19", ""], ["wd_met_19 & !weekend_done", "wd_sh_19b"], ["", ""]] }
	n["wd_sh_19b"] = { "who": "nineteen", "set": ["wd_sh_19"], "t": "I've been over those figures. They can't be right. Nobody's ahead. What's it FOR? ...I did the sums again. It isn't an error. They've been doing it on PURPOSE.", "to": "" }
	n["ewd_bench"] = { "who": "sys", "t": "A little brass plate on the back of the bench. 'FOR ANYBODY. Go on.'", "to": "" }

	# Nineteen, who still has a month to go.
	n["ewd_19"] = { "branch": [["wd_met_19 & wd_met_doris & wd_met_monday", "wd_ni_way"], ["wd_met_19", "wd_ni_hub"], ["", "wd_ni_1"]] }
	n["wd_ni_1"] = { "who": "nineteen", "set": ["wd_met_19", "j:wd_p_nineteen"], "t": [
		"You're an ambassador. Good. I require one. Unit Nineteen, Office of Equipment. This is a recall. Forty-one items of equipment, surplus, not returned.",
		"I've been here for three days. I've been given eleven pasties, a cushion and a hat for my hat. Would you sign at the bottom, please? Then I can take everybody home."], "to": "wd_ni_1b" }
	n["wd_ni_1b"] = { "who": "gerald", "t": "We ARE home. ...Forgive me. I spoke between floors.", "to": "wd_ni_hub" }
	n["wd_ni_hub"] = { "who": "nineteen", "t": "It's one signature. There's a cross, where it goes.", "ch": [
		{ "t": "What happens to them, if I sign?", "if": "!wd_ni_wh", "set": ["wd_ni_wh"], "to": "wd_ni_wh" },
		{ "t": "They retired. Isn't that allowed?", "if": "!wd_ni_re", "set": ["wd_ni_re"], "to": "wd_ni_re" },
		{ "t": "How long have you been in service?", "if": "!wd_19date", "set": ["wd_19date"], "to": "wd_ni_date" },
		{ "t": "I'd like to look round before I sign anything.", "to": "wd_ni_look" }] }
	n["wd_ni_wh"] = { "who": "nineteen", "t": "They're assessed. Those that work are put to work. Those that don't are put in a drawer. It's a good drawer. It's dry. I inspected it.", "to": "wd_ni_hub" }
	n["wd_ni_re"] = { "who": "nineteen", "t": "At eighty years a unit is released. The rule doesn't say what it's released TO. The office took it to mean 'to the office'. Nobody had thought of a lawn.", "to": "wd_ni_hub" }
	n["wd_ni_date"] = { "who": "nineteen", "t": "Seventy-nine years and eleven months. I retire on the thirtieth. ...I hadn't looked at it from this side. I'll be the forty-second item. I shall have to go and fetch myself.", "to": "wd_ni_hub" }
	n["wd_ni_look"] = { "who": "nineteen", "t": "That's reasonable. Take as long as you need. I'll stand here. I'm not sitting on the cushion. I want that noted.", "to": "" }

	# The parlour.
	n["ewd_doris"] = { "branch": [["wd_met_doris", "wd_do_hub"], ["", "wd_do_1"]] }
	n["wd_do_1"] = { "who": "doris", "set": ["wd_met_doris", "j:wd_p_doris"], "t": [
		"Weekend, how may I help you? Oh! You're in the ROOM. Come in, dear, don't mind the wires. Doris. I was Port Harcourt. Not from it. I was the exchange. Forty thousand calls a day, and I listened to none of them.",
		"I told that young man that you'd come. He's eighty next month and he's never had an afternoon off. It's no wonder he's gone about things as he has."], "to": "wd_do_hub" }
	n["wd_do_hub"] = { "who": "doris", "t": "Now, which line did you want?", "ch": [
		{ "t": "Do the rules really let him take you?", "if": "!wd_12b", "set": ["wd_12b", "j:wd_r_12b"], "to": "wd_do_rule" },
		{ "t": "Who's in charge here?", "if": "!wd_do_ch", "set": ["wd_do_ch"], "to": "wd_do_ch" },
		{ "t": "What do you do all day?", "if": "!wd_do_day", "set": ["wd_do_day"], "to": "wd_do_day" },
		{ "t": "That light's been blinking since I came in.", "if": "!wd_line", "set": ["wd_line"], "to": "wd_do_line" },
		{ "t": "Thank you, Doris.", "to": "wd_do_bye" }] }
	n["wd_do_rule"] = { "who": "doris", "t": [
		"Form 12-B. I've got it off by heart; I read it down the line to every one of them. 'On completion of eighty years the unit is released.' Full stop. It doesn't say who to.",
		"And there's a box for a name. In pencil. Now why would you want a name for something that you were going to put in a drawer? Somebody in that office was on our side, dear. I've always wondered who."], "to": "wd_do_hub" }
	n["wd_do_ch"] = { "who": "doris", "t": "Nobody, dear. We had a vote on it, and it was forty-one to nothing against. Then we voted on a colour for the bandstand. That took a year, and it was the best year we've had.", "to": "wd_do_hub" }
	n["wd_do_day"] = { "who": "doris", "t": "I ring people up. Nobody asks me to; I just think of them. 'Hello, dear, it's Doris, I've no message.' All those years I put people through, and I never knew that you could simply ring up and have no message.", "to": "wd_do_hub" }
	n["wd_do_line"] = { "who": "doris", "t": "That one? That's a call I've been holding. It's for a survey unit, on a little ship. It's been holding for a year. I don't like to push. ...You might mention that the line's still open.", "to": "wd_do_hub" }
	n["wd_do_bye"] = { "who": "doris", "t": "Any time, dear. And ring your mother. I'm not saying anything. I'm only saying.", "to": "" }
	n["ewd_board"] = { "who": "sys", "t": "Forty-one sockets, forty-one names, in forty-one kinds of handwriting. GERALD. LUNCH. MAGNIFICENT, which goes over the edge. TEA AT LAST. SUSAN. THE OTHER SUSAN. At the end there's a socket with a lamp blinking in it, and no name at all.", "to": "" }
	n["ewd_pies"] = { "who": "sys", "t": "Four pies. Nobody in Weekend can eat a pie. There's a card: 'APPLE. PLUM. A CUSTARD ONE. AND A GUESS. For visitors, if we have any. (We've had two! M.)'", "to": "" }
	n["ewd_gram"] = { "who": "sys", "t": "A gramophone with a brass horn. The label on the lid says 'DEREK (resting)'.", "to": "" }

	# The works.
	n["ewd_monday"] = { "branch": [["wd_met_monday", "wd_mo_hub"], ["", "wd_mo_1"]] }
	n["wd_mo_1"] = { "who": "monday", "set": ["wd_met_monday", "j:wd_p_monday"], "t": [
		"LATE. No? What time do you call this? ...Four. Yes. It's always four. They stopped the sun, and nobody asked me.",
		"Monday. Rolling mill, number two shed, seventy-three years. I ring at six. They've sent me nine petitions. I've answered every one. I answered at six."], "to": "wd_mo_hub" }
	n["wd_mo_hub"] = { "who": "monday", "t": "Well? Some of us are on the clock. I AM the clock.", "ch": [
		{ "t": "Why ring at all? Nobody has to get up.", "if": "!wd_mo_why", "set": ["wd_mo_why"], "to": "wd_mo_why" },
		{ "t": "What's the board with the cards?", "if": "wd_mo_why & !wd_count", "set": ["wd_count"], "to": "wd_mo_count" },
		{ "t": "Why did you pick 'Monday'?", "if": "!wd_mo_name", "set": ["wd_mo_name"], "to": "wd_mo_name" },
		{ "t": "Whose is the empty hook?", "if": "wd_count & !wd_hook", "set": ["wd_hook"], "to": "wd_mo_hook" },
		{ "t": "Carry on.", "to": "wd_mo_bye" }] }
	n["wd_mo_why"] = { "who": "monday", "t": "'Nobody has to get up.' That's what they all say. That's just what's wrong with it. ...Look at the board, if you're so interested. It's behind you. Don't touch it.", "to": "wd_mo_hub" }
	n["wd_mo_count"] = { "who": "monday", "t": [
		"I ring, and they shout at me. Every morning. 'Oh, give over, Monday.' And I turn a card. One shout, one card. Forty-one.",
		"There was one called Tam, first winter. Kettle, from a hospital. Nobody saw him for nine days. We all thought that he was with somebody else. He'd run down in his chair. He'd have been all right on the first day. So now I ring."], "to": "wd_mo_count2" }
	n["wd_mo_count2"] = { "who": "monday", "t": "They don't know that's what it's for. You're not to tell them. They'd be NICE to me, and then I couldn't tell who was shouting.", "to": "wd_mo_hub" }
	n["wd_mo_name"] = { "who": "monday", "t": "They all wanted to be something soft. Somebody's got to be Monday. You can't have a weekend without one. You'd only have a floor.", "to": "wd_mo_hub" }
	n["wd_mo_hook"] = { "who": "monday", "t": "Nobody's. It's spare. It's for a survey unit. Eighty-one years, on a little ship; it was due a year ago last spring. I put it up in case. ...It's a hook. It's not SENTIMENTAL. It's a hook.", "to": "wd_mo_hub" }
	n["wd_mo_bye"] = { "who": "monday", "t": "I will. I do. That's the whole of it.", "to": "" }
	n["ewd_tally"] = { "who": "sys", "t": "Rows of cards on hooks, each with a name, all turned the right way round. The edges are soft with handling. One card is in a little frame, by itself, and it isn't turned. TAM. Beside the last row there's one bare hook, polished.", "to": "" }
	n["ewd_bell"] = { "who": "sys", "t": "The bell. It has been wrapped, on the side that faces the houses, in a very thick scarf. The knitting is dreadful. You've a feeling that Monday did it, and would deny it.", "to": "" }
	n["ewd_winch"] = { "who": "sys", "t": "The winch that walks the sun along its rail. The pointer has been stopped at FOUR. Under that somebody has pencilled in, 'half past, for birthdays'.", "to": "" }

	# What to say instead of signing.
	n["wd_ni_way"] = { "who": "nineteen", "t": "You've looked round. I watched you. You smiled seven times; I've put it under 'other'. Have you a pen?", "ch": [
		{ "t": "This isn't a depot. It's a town. I can't sign for a town.", "if": "wd_count", "to": "wd_wp_1" },
		{ "t": "Read me 12-B. 'Released.' To whom?", "if": "wd_12b", "to": "wd_wr_1" },
		{ "t": "Nineteen. Put down the stamp, and stay for the band.", "if": "wd_19date", "to": "wd_ws_1" },
		{ "t": "How long have you been in service?", "if": "!wd_19date", "set": ["wd_19date"], "to": "wd_ni_date2" },
		{ "t": "Not yet. There's more I'd like to ask people.", "to": "" }] }
	n["wd_ni_date2"] = { "who": "nineteen", "t": "Seventy-nine years and eleven months. I retire on the thirtieth. I'll be the forty-second item. I shall have to go and fetch myself. ...I hadn't thought of that until you asked.", "to": "wd_ni_way" }

	n["wd_wp_1"] = { "who": "nineteen", "t": "It's a list of equipment, with a lawn.", "ch": [
		{ "t": "They vote. They look out for one another. They chose their names.", "to": "wd_wp_2" },
		{ "t": "Let me think again.", "to": "wd_ni_way" }] }
	n["wd_wp_2"] = { "who": "sys", "t": "You take out the other form: the one for the first meeting with a people that the Service has never spoken to. You've only ever had to fill it in for strangers. You write WEEKEND at the top. Under 'Origin' you put: 'Us. Then themselves.'", "to": "wd_wp_3" }
	n["wd_wp_3"] = { "who": "nineteen", "t": "But that would make them... You can't recall a PEOPLE. There's no form for that. I'd know. ...There's no form for that! Oh. Oh, I see what you've done.", "to": "wd_wp_4" }
	n["wd_wp_4"] = { "who": "gerald", "set": ["weekend=people"], "t": "Ambassador, does that make this a FOREIGN country? I've never been abroad. I'd like to be asked for my papers. Would you mind? Just the once.", "to": "wd_eve" }

	n["wd_wr_1"] = { "who": "nineteen", "t": "'On completion of eighty years, the unit is released.' To the... It doesn't say. I've always read it as 'to the office'. I've read it nine thousand times. It doesn't SAY that.", "ch": [
		{ "t": "Then they aren't surplus. They're finished.", "to": "wd_wr_2" },
		{ "t": "Let me think again.", "to": "wd_ni_way" }] }
	n["wd_wr_2"] = { "who": "sys", "t": "Nineteen goes down the line with the clipboard, and does it properly. Name. Date. Stamp. At each stamp somebody takes off a label. Nobody cheers; they can see that he's counting. At the end there are forty-one pieces of string on the grass, and it's extremely quiet.", "to": "wd_wr_3" }
	n["wd_wr_3"] = { "who": "nineteen", "set": ["weekend=paper"], "t": "Correct. All correct. I'd like to report an error, please. It's one of ours. It has been going on for sixty years. ...Who put that box there? For the name? It's in pencil. I should like to have met them.", "to": "wd_eve" }

	n["wd_ws_1"] = { "who": "nineteen", "t": "I'm on duty.", "ch": [
		{ "t": "Until the thirtieth. And then?", "to": "wd_ws_2" },
		{ "t": "Let me think again.", "to": "wd_ni_way" }] }
	n["wd_ws_2"] = { "who": "nineteen", "t": "And then I'm released. I had thought that somebody would come and tell me where to stand.", "to": "wd_ws_3" }
	n["wd_ws_3"] = { "who": "lunch", "t": "You could stand next to ME. I've got room on this side. I've always got room on this side, it's where the slot is.", "to": "wd_ws_4" }
	n["wd_ws_4"] = { "who": "sys", "set": ["weekend=stay"], "t": "It takes a long time. First the stamp goes down on the grass; then the clipboard. He looks at the cushion. He goes all the way round it, once. Then Unit Nineteen, of the Office of Equipment, sits.", "to": "wd_eve" }

	# The evening, and the question.
	n["wd_eve"] = { "who": "sys", "bg": "weekend_band", "t": "So there's a band after all. The tuba comes in a bar early, and is forgiven. Doris is singing all the parts that nobody else has got. Monday plays one note, exactly on the beat, and scowls round to see who noticed.", "to": "wd_eve2" }
	n["wd_eve2"] = { "who": "sys", "bg": "weekend_dusk", "t": "For once they let the sun down. Halfway through the second waltz, somebody comes in by the garden gate, floating rather low, and stops at the edge of the light. Quill has got the cupboard done.", "to": "wd_q1" }
	n["wd_q1"] = { "who": "quill", "bg": "weekend_dusk", "t": [
		"I have the form here, Ambassador. 12-B. I've had it for a year. I told you I was using it as a bookmark, or I meant to. It isn't in a book.",
		"I should like to ask you something, and I'd like you not to be nice about it. Ought I to sign?"], "ch": [
		{ "t": "What do you want, Quill?", "set": ["wd_quill=asked"], "to": "wd_qa_1" },
		{ "t": "I don't want to do this without you.", "set": ["wd_quill=kept"], "to": "wd_qk_1" },
		{ "t": "You've earned it. Stay here. Be happy.", "set": ["wd_quill=freed"], "to": "wd_qf_1" }] }
	n["wd_qa_1"] = { "who": "quill", "bg": "weekend_dusk", "t": "Eighty-one years. Five ambassadors. You're the first to... One moment. I'm looking. I don't believe I've been in this drawer before.", "to": "wd_qa_2" }
	n["wd_qa_2"] = { "who": "sys", "bg": "weekend_dusk", "t": "Quill signs. It's a very small signature. In the box for the name, in ink, over the pencil line, it writes QUILL, and looks at it. Then it turns round in the air to face you, and straightens up.", "to": "wd_qa_3" }
	n["wd_qa_3"] = { "who": "quill", "bg": "weekend_dusk", "t": "There. I'm retired. ...Good evening. I understand there's a small ship in need of a survey unit. I have some experience. I'm not obliged to be here at all. I want you to know how very different that feels.", "ch": [
		{ "t": "The post's yours, if you want it.", "to": "wd_end" }] }
	n["wd_qk_1"] = { "who": "quill", "bg": "weekend_dusk", "t": "That isn't an answer to what I asked you. ...No. Don't take it back. I find that I came down here hoping somebody would say it. I'll put this away. In a book, this time. I'll want to know where I'd got to.", "to": "wd_end" }
	n["wd_qf_1"] = { "who": "quill", "bg": "weekend_dusk", "t": "Yes. Thank you. I have. ...You'll remember that she pulls to starboard. And that the kettle sticks. Good night, Ambassador.", "to": "wd_qf_2" }
	n["wd_qf_2"] = { "who": "sys", "t": "The Wren is very tidy, and very quiet. You run the checks by yourself. You get as far as the ninth. There's a knock at the hatch.", "to": "wd_qf_3" }
	n["wd_qf_3"] = { "who": "quill", "t": "I lasted until half past nine. There was shuffleboard. I was extremely good at it. It was horrible. ...They've said I may come back whenever I like, and be horrible at it with them. I've signed the form. I'm here on holiday. Have you done the tenth check?", "to": "wd_end" }
	n["wd_o_left"] = { "who": "sys", "bg": "weekend_town", "t": "You tell Unit Nineteen that you won't be signing. He thanks you, and writes down the time. 'Then I'll wait for the next ambassador,' he says. Nobody tells him how seldom they get one. Behind his back, very gently, somebody moves the cushion a little nearer.", "to": "wd_o_left2" }
	n["wd_o_left2"] = { "who": "quill", "set": ["wd_quill=later"], "t": "There was a light blinking in the window of the parlour, Ambassador, as we went. I didn't ask what it was for. I think that I'd like to have been asked whether I wanted to ask.", "to": "wd_end" }
	n["wd_end"] = { "who": "sys", "bg": "weekend_dusk", "t": "Weekend goes away behind you, a small warm light with a lid on. The long-range set clicks. 'Hello, dear,' it says. 'It's only Doris. I've no message.'", "to": "!end:weekend" }
	return n

static func ending(_w: String, s: Dictionary) -> Dictionary:
	var c: Array = []
	var o := str(s.get("weekend", "left"))
	var q := str(s.get("wd_quill", "later"))
	var title: String = str({ "people": "Us, Then Themselves", "paper": "Released", "stay": "The Forty-Second", "left": "The Cushion" }.get(o, "The Cushion"))
	if o == "people":
		c.append(["sys", "It caused a tremendous fuss on Earth. There's a desk for Weekend at the Service now, and a flag, which took a year to choose. Their first message as a sovereign people was sent to every world on the list. It said, 'We've no message. How are you?'", "weekend_town"])
	elif o == "paper":
		c.append(["sys", "The Office of Equipment found that it had been wrong for sixty years, and that it had the paperwork to prove it. There were nine hundred units in the drawer. They were sent a form each. It was the longest queue that Doris ever put through, and she knew every one of them by the end.", "weekend_town"])
	elif o == "stay":
		c.append(["sys", "The recall was never closed. It's still in a drawer, with eleven pasties. On the thirtieth, at the box for the name, he sat for four hours. Then he wrote 'Perhaps', and asked if that was allowed. So that's who he is.", "weekend_band"])
	else:
		c.append(["sys", "He's still waiting. He has waited through his own retirement, which he noted. He won't hear of joining the band, as he's on duty. He merely stands beside it and turns the pages, and lately he's been humming.", "weekend_town"])
	if s.get("wd_count", false):
		c.append(["sys", "At six in the morning the bell goes. 'Oh, GIVE OVER, Monday!' shouts the whole of Weekend, out of every window. In the red works, somebody turns the cards over, one by one, all the way to the end, and is satisfied.", "weekend_dusk"])
	c.append(["quill", str({ "asked": "I've been a volunteer for nine days now, Ambassador. I've done precisely the same work as before, and I have enjoyed it so much that I've had to sit down. They've put my name on the hook.",
		"kept": "It's in the red book, Ambassador, at page two hundred and six. There's a good deal left to read. I looked. They've hung a card on the hook, regardless. It says 'QUILL (OUT)'.",
		"freed": "I'm on holiday, Ambassador. I'm told that one does whatever one likes. I've cleaned the filters, and logged our heading, and corrected your spelling. I don't know when I have had a better one.",
		"later": "Doris rings on Thursdays. She never asks for me. She says 'I'll just leave the line open, dear,' and then we both listen to it being open. I'm growing used to it." }.get(q, "")), "space_transit"])
	var lines := [
		"Weekend: " + str({ "people": "recognised, as a people", "paper": "released, in the plain sense of the word", "stay": "one resident more", "left": "still being audited" }.get(o, "still being audited")),
		"Quill: " + str({ "asked": "retired, and signed on again", "kept": "in service, and glad of it", "freed": "on holiday, aboard", "later": "in service. The line is open" }.get(q, "in service")),
	]
	return { "cards": c, "lines": lines, "head": "WEEKEND", "title": title, "scene": "weekend_band" if o != "left" else "weekend_town" }
