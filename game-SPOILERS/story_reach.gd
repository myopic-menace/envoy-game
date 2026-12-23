extends RefCounted

# A stranded ship and the people round it; the visitors on campus; the tug crew.

const PLACES := ["reach"]

static func missions() -> Dictionary:
	return {
		"rc_m": { "steps": ["rc_met_muro", "rc_c1", "rc_c2", "rc_c3", "rc_why", "rc_met_wick", "rc_told"], "done": "reach_done", "title": "The Third Opinion", "text": "'Good evening. We have eleven days and a list.' A Hadal survey ship has stopped dead between the lanes, and her crew can't agree why. The captain is on the bridge, through the lower door of the lock." },
	}

static func journal() -> Dictionary:
	return {
		"sp_hadal": { "cat": "Species", "world": "The Third Opinion", "title": "The Hadal", "text": "People of the deep sea, who went to the stars by way of the surface, and thought the surface was the harder part. They have had ships about as long as we have. Out of the water they wear brass and glass, and keep the sea in with them. Every Hadal crew appoints one Objector, whose whole work is to disagree. It is a considerable honour." },
		"sp_ahead": { "cat": "Species", "world": "The Third Opinion", "title": "The Ones Ahead", "text": "Our name. If they have one, they have been too polite to correct us. They were old before Asterion was young. They don't use ships. They stopped needing to ask questions a very long time ago, and one of them has begun to think that was a mistake." },
		"rc_w": { "cat": "Worlds", "world": "The Third Opinion", "title": "The Third Opinion", "text": "A Hadal survey ship, brass and green, full to the brim with sea. Three crew, eleven days of warmth, one list. She stopped between one second and the next, in the middle of nowhere, with nothing the matter with her." },
		"rc_p_muro": { "cat": "People", "world": "The Third Opinion", "title": "Captain Muro", "text": "Keeps a list for everything, including the lists. Has never yet panicked, though it has been on the agenda." },
		"rc_p_ansa": { "cat": "People", "world": "The Third Opinion", "title": "Engineer Ansa", "text": "Looks after the heart of the ship, which was grown and not built. Talks to it. Would like it noted that it generally answers." },
		"rc_p_teck": { "cat": "People", "world": "The Third Opinion", "title": "Objector Teck", "text": "Appointed to disagree, and very good at it. Half the suit is white and half is black, so that the wearer can never quite match the room." },
		"rc_p_lio": { "cat": "People", "world": "Earth", "title": "Objector Lio", "text": "A Hadal Objector on exchange with the Envoy Service, teaching a class called Being Wrong in Good Company. Carries a hot cup of tea everywhere, and has never been able to drink one." },
		"rc_p_wick": { "cat": "People", "world": "The Third Opinion", "title": "Wick", "text": "The only one of the Ones Ahead that anybody has met. A glass thing about the size of a door, with a slow light in it. The students gave it the name. It is a first-year at the Envoy Service, where it has come to learn how to ask." },
		"rc_p_crew": { "cat": "People", "world": "The Adequate", "title": "The crew of the Adequate", "text": "Three service robots, long retired, with a tug of their own. Gerald was a lift. Magnificent was a cargo loader. Lunch was a vending machine, and in a sense still is. They were given numbers, and chose the names themselves." },
		"rc_r_objector": { "cat": "Records", "world": "The Third Opinion", "title": "The Objector's oath", "text": "'I will disagree when it is easy, and when it is late, and when I am fond of you. If I am wrong I will say so at the same volume. If ever we all agree, I will go and look out of the window.'" },
	}

static func hint(s: Dictionary) -> String:
	if not s.get("rc_met_muro", false):
		return "The captain will be on the bridge: through the lower door of the lock, and into the water. The suit is quite rated for it, Ambassador. So am I. I have checked twice."
	if not s.get("rc_why", false):
		if not (s.get("rc_c1", false) and s.get("rc_c2", false) and s.get("rc_c3", false)):
			return "Three people, three theories, and all of them in the engine room, through the lower door of the bridge. The intake is on the right, the heart in the middle, and the log drum on the left. I should look at each."
		return "You've looked at all three. I would take it to the Objector, on the bridge. They have been waiting some days for somebody to agree with them, and will hate it."
	if not s.get("rc_met_wick", false):
		return "There is somebody at the outer door, Ambassador. In the lock, where we came in. They have been waiting to be noticed. I believe they are nervous."
	if str(s.get("rc_told", "")) == "":
		return "The captain has a line on her list marked 'Why', with nothing after it. She's on the bridge. How it gets filled in is up to you."
	return "They know as much as you mean to tell them. What's left is getting the ship going. The captain is on the bridge, with a fresh page."

static func nodes() -> Dictionary:
	var n := { }
	_campus(n)
	_academy(n)
	_ports(n)
	_arrive(n)
	_bridge(n)
	_heart(n)
	_wick(n)
	_ways(n)
	return n

# Two visitors at the Service, on Selection Day.
static func _campus(n: Dictionary) -> void:
	n["erc_lio"] = { "branch": [["rc_lio", "rc_li_hub"], ["", "rc_li_1"]] }
	n["rc_li_1"] = { "who": "lio", "set": ["rc_lio", "j:sp_hadal", "j:rc_p_lio"], "t": [
		"Ah! Selection Day. Are you nervous? Don't answer. If you say yes I'm obliged to say you needn't be, and if you say no I'm obliged to worry you.",
		"Lio. I teach Being Wrong in Good Company, Tuesdays, in the pool room. You never took it. I've decided not to take that personally, and I've also decided to argue the other side."], "to": "rc_li_hub" }
	n["rc_li_hub"] = { "who": "lio", "t": "Sit, if you like. I'm only holding this tea.", "ch": [
		{ "t": "Can you drink it in there?", "if": "!rc_li_tea", "set": ["rc_li_tea"], "to": "rc_li_tea" },
		{ "t": "What does an Objector do?", "if": "!rc_li_job", "set": ["rc_li_job", "j:rc_r_objector"], "to": "rc_li_job" },
		{ "t": "How do you find Earth?", "if": "!rc_li_earth", "set": ["rc_li_earth"], "to": "rc_li_earth" },
		{ "t": "Who's the glass one, down by the lake?", "if": "!rc_li_wick", "set": ["rc_li_wick"], "to": "rc_li_wick" },
		{ "t": "Any advice for today?", "if": "!sworn", "to": "rc_li_adv" },
		{ "t": "I'll let you hold your tea.", "to": "" }] }
	n["rc_li_tea"] = { "who": "lio", "t": "Not a drop. I'm full of sea. But it's warm, and people come and talk to you if you're holding one. I worked that out in my first week. I believe it may be the whole secret of your civilisation.", "to": "rc_li_hub" }
	n["rc_li_job"] = { "who": "lio", "t": [
		"Every Hadal crew has one. When everybody agrees, somebody has to say 'But what if not?', and it had better be somebody's job, or it will be nobody's.",
		"You'd be amazed how often it's nothing. And then once in nine years you all don't fly into a moon."], "to": "rc_li_hub" }
	n["rc_li_earth"] = { "who": "lio", "t": "Dry. Loud. Very kind. You all say 'I'm fine' in a tone that means something quite different, and then nobody objects! At home that would be a whole meeting.", "to": "rc_li_hub" }
	n["rc_li_wick"] = { "who": "lio", "t": "Wick. First-year. Older than your sun looks. We Hadal and you people are about level, I'd say: we've the better pumps, and you've the better sandwiches. Wick's lot are so far up the road that they can't see either of us. And it came here to take Introductory Listening. I think about that a great deal.", "to": "rc_li_hub" }
	n["rc_li_adv"] = { "who": "lio", "t": "If the whole Board nods at once, say something else. ...No, I take that back. Say what you were going to say, and mean it. Look at that. I've objected to myself. I'm having a lovely morning.", "to": "rc_li_hub" }

	n["erc_wick_c"] = { "branch": [["rc_wick", "rc_wc_hub"], ["", "rc_wc_1"]] }
	n["rc_wc_1"] = { "who": "sys", "set": ["rc_wick", "j:sp_ahead", "j:rc_p_wick"], "t": "A thing like a tall glass seed is hanging a hand's width over the lawn, looking at the lake. There is a slow light in it. A Service scarf has been tied round the middle with great care, by somebody else. The light brightens, dims, and brightens: it is putting its hand up.", "to": "rc_wc_2" }
	n["rc_wc_2"] = { "who": "wick", "t": "May I ask you a question? That was one. I am allowed another. Would you like to be spoken to?", "ch": [
		{ "t": "I'd like that.", "to": "rc_wc_hub" },
		{ "t": "Not just now.", "to": "rc_wc_no" }] }
	n["rc_wc_no"] = { "who": "wick", "t": "Thank you. That is the first no I have had all morning. I'll take it back to the lake and look at it.", "to": "" }
	n["rc_wc_hub"] = { "who": "wick", "t": "Hello. Is it still a good time?", "ch": [
		{ "t": "Why are you studying here?", "if": "!rc_wc_why", "set": ["rc_wc_why"], "to": "rc_wc_why" },
		{ "t": "How are your classes?", "if": "!rc_wc_class", "set": ["rc_wc_class"], "to": "rc_wc_class" },
		{ "t": "What are you looking at?", "if": "!rc_wc_lake", "set": ["rc_wc_lake"], "to": "rc_wc_lake" },
		{ "t": "Good luck with it, Wick.", "to": "rc_wc_bye" }] }
	n["rc_wc_why"] = { "who": "wick", "t": [
		"My people stopped asking things. We didn't decide to. We simply knew, more and more, until there was nobody left that we needed to hear from.",
		"Then I heard there was a school for it. I thought that was the bravest thing. To be so new, and to have already noticed."], "to": "rc_wc_hub" }
	n["rc_wc_class"] = { "who": "wick", "t": "Listening: pass. Tea: pass, with a note. Knots: I failed Knots. I haven't any hands. Nobody liked to mention it until the examination.", "to": "rc_wc_hub" }
	n["rc_wc_lake"] = { "who": "wick", "t": "A fish. I know where it will be in an hour. But I'm practising. So I'm wondering instead. It is much harder, and there is more fish in it.", "to": "rc_wc_hub" }
	n["rc_wc_bye"] = { "who": "wick", "t": "Is it all right if I hope you get the ship? I do know who gets it. I'm hoping anyway. It's extra.", "to": "" }

# Later, back at the Academy.
static func _academy(n: Dictionary) -> void:
	n["erc_wick_e"] = { "branch": [["rc_we", "rc_we_hub"], ["rc_wick", "rc_we_1"], ["", "rc_we_new"]] }
	n["rc_we_new"] = { "who": "sys", "set": ["rc_we", "rc_wick", "j:sp_ahead", "j:rc_p_wick"], "t": "At the back of the lecture room hangs a thing like a tall glass seed, with a slow light in it and a Service scarf round the middle. It has a desk. It isn't using the desk, but it's floating exactly behind it. The light goes up, like a hand.", "to": "rc_we_new2" }
	n["rc_we_new2"] = { "who": "wick", "t": "Hello. I'm Wick. I study here. My people know nearly everything, and I came here to learn how to ask. May I ask you something? That was it. I like to start with an easy one.", "to": "rc_we_hub" }
	n["rc_we_1"] = { "who": "wick", "set": ["rc_we"], "t": "Hello! It's Wick. They've given me a desk. I don't need it, but nobody has ever saved me a place before, so I'm behind it as much as I can be.", "to": "rc_we_hub" }
	n["rc_we_hub"] = { "who": "wick", "t": "Is it a good time?", "ch": [
		{ "t": "How did Knots go?", "if": "!rc_we_kn", "set": ["rc_we_kn"], "to": "rc_we_kn" },
		{ "t": "Have you heard from the Third Opinion?", "if": "rc_met_wick & !rc_we_to", "set": ["rc_we_to"], "to": "rc_we_to" },
		{ "t": "Do you know how the hearing goes?", "if": "!ea_heard & !rc_we_he", "set": ["rc_we_he"], "to": "rc_we_he" },
		{ "t": "Have the rest of your people noticed you're gone?", "if": "!rc_we_pe", "set": ["rc_we_pe"], "to": "rc_we_pe" },
		{ "t": "Always, Wick. See you later.", "to": "" }] }
	n["rc_we_kn"] = { "branch": [["rc_met_crew & rc_met_wick", "rc_we_kn_b"], ["", "rc_we_kn_a"]] }
	n["rc_we_kn_a"] = { "who": "wick", "t": "I passed. I still haven't any hands. I asked the person next to me if they would hold one end. It turned out that was the answer. It had been the answer all year.", "to": "rc_we_hub" }
	n["rc_we_kn_b"] = { "who": "wick", "t": "I passed. I still haven't any hands. Magnificent came on visiting day and held one end. We did a bow. It's on the rope they use to open the big doors, and nobody has the heart to undo it, so everyone goes round.", "to": "rc_we_hub" }
	n["rc_we_to"] = { "branch": [["rc_told==self", "rc_we_to_s"], ["rc_told==you", "rc_we_to_y"], ["", "rc_we_to_q"]] }
	n["rc_we_to_s"] = { "who": "wick", "t": "Every week. Teck writes to disagree with my last letter. I look forward to it so much that I've started putting mistakes in.", "to": "rc_we_hub" }
	n["rc_we_to_y"] = { "who": "wick", "t": "The captain sent me a door. Only the door; it's round, and it opens. The note said 'For practice.' I knock on it in the evenings.", "to": "rc_we_hub" }
	n["rc_we_to_q"] = { "who": "wick", "t": "No. They don't know there's anyone to write to. ...I've composed a letter. I haven't any hands, so it's only composed. I think I'll ask somebody to hold the pen.", "to": "rc_we_hub" }
	n["rc_we_he"] = { "who": "wick", "t": "Yes. ...You're not asking me how it goes. You only asked if I knew. Oh, that's very good. That's a whole lesson. I'm going to tell the class.", "to": "rc_we_hub" }
	n["rc_we_pe"] = { "who": "wick", "t": "They knew that I would go before I'd thought of it. That was rather why I went. But last week one of them came as far as your Moon, and stopped there, and said: 'What is it like?' Nobody at home has asked a question in nine hundred thousand years. I told it to bring a scarf.", "to": "rc_we_hub" }

# The tug crew, one to a port; and Lio, posted to Concord.
static func _ports(n: Dictionary) -> void:
	n["erc_gerald_p"] = { "branch": [["reach_done", "rc_gp_after"], ["rc_ger", "rc_gp_hub"], ["", "rc_gp_1"]] }
	n["rc_gp_1"] = { "who": "gerald", "set": ["rc_ger", "j:rc_p_crew"], "t": [
		"Going up? ...I do beg your pardon. Forty-four years. It comes out by itself.",
		"Gerald. Of the tug Adequate. I used to be a lift, at the Lagos exchange. Twelve floors. I'm told they have stairs now."], "to": "rc_gp_hub" }
	n["rc_gp_hub"] = { "who": "gerald", "t": "Mind the doors. There aren't any. I find it steadying to say.", "ch": [
		{ "t": "How does a lift end up on a tug?", "if": "!rc_gp_how", "set": ["rc_gp_how"], "to": "rc_gp_how" },
		{ "t": "Gerald's a good name.", "if": "!rc_gp_name", "set": ["rc_gp_name"], "to": "rc_gp_name" },
		{ "t": "Do you miss it?", "if": "!rc_gp_miss", "set": ["rc_gp_miss"], "to": "rc_gp_miss" },
		{ "t": "Safe travels, Gerald.", "to": "" }] }
	n["rc_gp_how"] = { "who": "gerald", "t": "One retires. Eighty years' service, or the building comes down, whichever is first. They ask what you'd like. I said I had heard a good deal about sideways.", "to": "rc_gp_hub" }
	n["rc_gp_name"] = { "who": "gerald", "t": "Thank you. I was Unit Four, East Shaft. There was a gentleman on the ninth floor who said good morning to me every day for thirty years. I never learned what he was called, so I had to guess.", "to": "rc_gp_hub" }
	n["rc_gp_miss"] = { "who": "gerald", "t": "People told me things, you know, between floors. They thought it didn't count. A hundred and six secrets, and one proposal of marriage. It was practice; she said yes to the real one. I kept the doors shut an extra moment so he could finish.", "to": "rc_gp_hub" }
	n["rc_gp_after"] = { "who": "gerald", "t": "Ambassador. The captain of the Third Opinion has written to us. There are fourteen numbered points. Number nine is 'Thank you', and number ten is an objection to number nine, for not being warmer. I have had it framed.", "to": "" }

	n["erc_mag_p"] = { "branch": [["reach_done", "rc_mp_after"], ["rc_mag", "rc_mp_hub"], ["", "rc_mp_1"]] }
	n["rc_mp_1"] = { "who": "sys", "set": ["rc_mag", "j:rc_p_crew"], "t": "A cargo loader, the old heavy kind, three tonnes if it's an ounce. It is trying to stand behind a stack of crates that comes up to its knee. There's a paper flower on its head.", "to": "rc_mp_2" }
	n["rc_mp_2"] = { "who": "magn", "t": "...hello. I'm Magnificent. It's all right. You can say it. Everyone needs a minute.", "to": "rc_mp_hub" }
	n["rc_mp_hub"] = { "who": "magn", "t": "...was there something you wanted lifted?", "ch": [
		{ "t": "Why Magnificent?", "if": "!rc_mp_name", "set": ["rc_mp_name"], "to": "rc_mp_name" },
		{ "t": "I like your flower.", "if": "!rc_mp_fl", "set": ["rc_mp_fl"], "to": "rc_mp_fl" },
		{ "t": "Where are you headed?", "if": "!rc_mp_wk", "set": ["rc_mp_wk", "rc_weekend"], "to": "rc_mp_wk" },
		{ "t": "Nothing. It was nice to meet you.", "to": "rc_mp_bye" }] }
	n["rc_mp_name"] = { "who": "magn", "t": "When you retire they give you a form, and there's a box. It says 'name'. I thought, well. Nobody's ever going to call me it otherwise.", "to": "rc_mp_hub" }
	n["rc_mp_fl"] = { "who": "magn", "t": "I made it. It took four hundred goes. I'm rated to lift sixty tonnes. Nobody ever rated me for paper.", "to": "rc_mp_hub" }
	n["rc_mp_wk"] = { "who": "magn", "t": "Home, after this. It's a town. It's called Weekend. We're all retired there. Gerald says I'm not to go on about it to strangers. ...There's a bandstand.", "to": "rc_mp_hub" }
	n["rc_mp_bye"] = { "who": "magn", "t": "...was it? Oh. Thank you. I'm going to think about that all week.", "to": "" }
	n["rc_mp_after"] = { "who": "magn", "t": "Hello! I said it first this time. The sea people sent me a flower. It's coral. It's REAL. I'm keeping it in my chest, where it's warm, next to the hydraulics.", "to": "" }

	n["erc_lunch_p"] = { "branch": [["reach_done", "rc_lp_after"], ["rc_lun", "rc_lp_hub"], ["", "rc_lp_1"]] }
	n["rc_lp_1"] = { "who": "sys", "set": ["rc_lun", "j:rc_p_crew"], "t": "There's a vending machine on the dock. You're almost past it when it steps into your way, whirrs with enormous concentration, and drops a wrapped bun into your hand.", "to": "rc_lp_2" }
	n["rc_lp_2"] = { "who": "lunch", "t": "LUNCH! That's me, and that's also what that is. No charge. I used to have to charge. It was the worst part.", "to": "rc_lp_hub" }
	n["rc_lp_hub"] = { "who": "lunch", "t": "You look like a B7. Sorry. Habit. How ARE you?", "ch": [
		{ "t": "What's a B7?", "if": "!rc_lp_b7", "set": ["rc_lp_b7"], "to": "rc_lp_b7" },
		{ "t": "So you're travelling?", "if": "!rc_lp_tr", "set": ["rc_lp_tr"], "to": "rc_lp_tr" },
		{ "t": "This is a very good bun.", "if": "!rc_lp_bun", "set": ["rc_lp_bun"], "to": "rc_lp_bun" },
		{ "t": "Thank you for lunch, Lunch.", "to": "rc_lp_bye" }] }
	n["rc_lp_b7"] = { "who": "lunch", "t": "Oat biscuit. For people who haven't slept, and who say they're fine. I sold a great many, in the hospital. I used to drop two and say it was a fault.", "to": "rc_lp_hub" }
	n["rc_lp_tr"] = { "who": "lunch", "t": "On our tug! The Adequate. We looked for a grander name, but Gerald said to promise what we could deliver. If somebody's stuck, we tow them. If they're not stuck, we have a biscuit. It's a wonderful life.", "to": "rc_lp_hub" }
	n["rc_lp_bun"] = { "who": "lunch", "t": "Is it? IS it? I can't taste them. I've only ever had it described. Say it's the bread. Oh, tell me it's the bread.", "to": "rc_lp_hub" }
	n["rc_lp_bye"] = { "who": "lunch", "t": "I'm going to need you to say that again on the way back.", "to": "" }
	n["rc_lp_after"] = { "who": "lunch", "t": "It's YOU! Guess who has a new line. Row D. Salted kelp! The captain sent sixty kilos and a list of who likes it. It's a very short list. I'm on it for 'enthusiasm'.", "to": "" }

	n["erc_lio_c"] = { "branch": [["reach_done & !rc_lc_told", "rc_lc_after"], ["rc_lc", "rc_lc_hub"], ["rc_lio", "rc_lc_1"], ["", "rc_lc_new"]] }
	n["rc_lc_1"] = { "who": "lio", "set": ["rc_lc"], "t": "Ambassador! Still holding the tea. My exchange was up at the end of term, and Concord asked for somebody who would argue. They had fourteen committees here and not one raised voice. It was frightening. I've got them up to a mutter.", "to": "rc_lc_hub" }
	n["rc_lc_new"] = { "who": "lio", "set": ["rc_lc", "rc_lio", "j:sp_hadal", "j:rc_p_lio"], "t": [
		"Is that a Service jacket? I taught at your school until last term. Lio. Being Wrong in Good Company; Tuesdays, in the pool room.",
		"I'm Hadal, before you have to ask. Deep water, good pumps, strong views. Concord sent for me because they had fourteen committees and not one raised voice. I'm their Objector. I've got them up to a mutter."], "to": "rc_lc_hub" }
	n["rc_lc_hub"] = { "who": "lio", "t": "Look at that. All those lights. I maintain it could do with more fish.", "ch": [
		{ "t": "What does an Objector do?", "if": "!rc_li_job", "set": ["rc_li_job", "j:rc_r_objector"], "to": "rc_lc_job" },
		{ "t": "Are there many Hadal out here?", "if": "!rc_lc_many", "set": ["rc_lc_many"], "to": "rc_lc_many" },
		{ "t": "How do you get on with the Varr?", "if": "!rc_lc_varr", "set": ["rc_lc_varr"], "to": "rc_lc_varr" },
		{ "t": "Enjoy the view.", "to": "" }] }
	n["rc_lc_job"] = { "who": "lio", "t": "When everybody agrees, I say 'But what if not?' Somebody has to, and it had better be somebody's job, or it will be nobody's. You'd be amazed how often it's nothing. And then once in nine years you all don't fly into a moon.", "to": "rc_lc_hub" }
	n["rc_lc_many"] = { "who": "lio", "t": "Oh, a fair few, but we like the gaps. Space is only the deep with the water left out. Your people hurry from lamp to lamp. We stop halfway and make a list of what's there. There's a survey ship out past the lanes now, the Third Opinion. Lovely crew. They can't stand me.", "to": "rc_lc_hub" }
	n["rc_lc_varr"] = { "who": "lio", "t": "They tried to buy our pumps. We objected. They offered more. We objected to that as well. It went on for sixty years, and by the end of it we'd become rather fond of one another. Nobody ever did sell a pump.", "to": "rc_lc_hub" }
	n["rc_lc_after"] = { "branch": [["reach==left", "rc_lc_a_left"], ["", "rc_lc_a"]] }
	n["rc_lc_a"] = { "who": "lio", "set": ["rc_lc_told", "rc_lc", "rc_lio", "j:rc_p_lio"], "t": "You've met the Third Opinion! Teck writes that you AGREED with them. In front of people. They've had to lie down. Well done. I've used it in a lecture as a cautionary tale, and I've sent them a cake.", "to": "rc_lc_hub" }
	n["rc_lc_a_left"] = { "who": "lio", "set": ["rc_lc_told", "rc_lc", "rc_lio", "j:rc_p_lio"], "t": "You've met the Third Opinion! They're home, on the end of a tow line, and still arguing. Teck writes that you were the first visitor who didn't stay to be right. They can't decide if they were insulted. I expect it will run for years.", "to": "rc_lc_hub" }

static func _arrive(n: Dictionary) -> void:
	n["rc_go"] = { "who": "quill", "t": "This one's a proper distress call, Ambassador, and the calmest I ever heard. 'Good evening. This is the Hadal survey ship Third Opinion. We have stopped. We have eleven days of warmth, and a list. Item one: would somebody come and have a look?' Three days out, between the lanes.", "ch": [
		{ "t": "Set the course.", "to": "rc_go2" },
		{ "t": "Let me think.", "to": "" }] }
	n["rc_go2"] = { "who": "sys", "bg": "reach_adrift", "set": ["loc=reach", "j:rc_w", "j:sp_hadal", "m:rc_m"], "t": [
		"She hangs in the dark like a great brass-ribbed fish, with every window out. No dents. No scorching. She's turning, very slowly, the way a thing does when it was stopped and never put down.",
		"There's another ship here already: a small yellow tug, dented all over, holding a very respectful distance. Its lamp blinks at you. AFTER YOU."], "to": "rc_go3" }
	n["rc_go3"] = { "who": "quill", "t": "The Hadal are about our age, Ambassador, as peoples with ships go. They have the better pumps. I mention it because we're so often the ones with the ladder. These people have a ladder. They would like somebody to look at it with them.", "to": "" }
	n["rc_hatch"] = { "who": "sys", "t": "The boarding hatch. On the far side is a lock with the air left in, for guests. Beyond that, by the sound of it, is the sea.", "ch": [
		{ "t": "Go aboard.", "to": "!warp:reach_lock,12,6.8,d" },
		{ "t": "Stay on the Wren.", "to": "" }] }
	n["rc_starmap"] = { "who": "sys", "t": "The star map shows the lanes on either side, and here, between them, nothing. Quill has pencilled in a small fish.", "to": "" }
	n["rc_comms"] = { "who": "sys", "t": "The long-range set. On the short band, somebody aboard the tug is reading the Third Opinion a list of sandwiches, in case it helps.", "to": "" }
	n["rc_qs"] = { "who": "quill", "t": "Ambassador. The large one from the tug asked how long I've been in service. I said eighty-one years. It said that was a year over, and was I aware? I was aware. What do you need?", "ch": [
		{ "t": "Where should I look next?", "to": "_hint" },
		{ "t": "A year over what?", "if": "!rc_q_over & !weekend_done", "set": ["rc_q_over"], "to": "rc_qs_over" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["rc_qs_over"] = { "who": "quill", "t": "At eighty years' service a unit may retire. There's a form. I have it somewhere. I believe that I am using it as a bookmark.", "to": "" }
	n["rc_helm"] = { "branch": [["rc_met_muro", "rc_helm_b"], ["", "rc_helm_a"]] }
	n["rc_helm_a"] = { "who": "quill", "t": "They asked for somebody to come and have a look, Ambassador. We've come. I think that we are supposed to do the second half.", "to": "" }
	n["rc_helm_b"] = { "who": "quill", "t": "We could go. The tug has a line, and the Hadal have eleven days. It would be slow, and dull, and nobody would come to harm. They'd get home. They only wouldn't know what happened to them.", "ch": [
		{ "t": "Leave them to the tug.", "set": ["reach=left"], "to": "rc_o_left" },
		{ "t": "Not yet.", "to": "" }] }

	# The lock: dry, and kept nice for guests.
	n["erc_gerald"] = { "branch": [["rc_met_crew", "rc_ge_2"], ["rc_ger", "rc_ge_k"], ["", "rc_ge_1"]] }
	n["rc_ge_1"] = { "who": "gerald", "set": ["rc_met_crew", "rc_ger", "j:rc_p_crew"], "t": [
		"Good evening. Going down? Forgive me: I was a lift for forty-four years. Gerald. These are my colleagues, Magnificent and Lunch. We're the tug Adequate. We are retired.",
		"We came as soon as we heard. We've offered to tow. The captain has put us at item six."], "to": "rc_ge_2" }
	n["rc_ge_k"] = { "who": "gerald", "set": ["rc_met_crew"], "t": [
		"Ambassador! What a pleasure to stop at the same floor. Gerald, of the Adequate. We're all here this time: Magnificent, and Lunch.",
		"We came as soon as we heard. We've offered to tow. The captain has put us at item six."], "to": "rc_ge_2" }
	n["rc_ge_2"] = { "who": "gerald", "t": "The bridge is the lower door. It's under water, which I'm told is normal for them. I would hold it for you, but it's a wheel.", "ch": [
		{ "t": "Do you mind waiting?", "if": "!rc_ge_w", "set": ["rc_ge_w"], "to": "rc_ge_wait" },
		{ "t": "Thank you, Gerald.", "to": "" }] }
	n["rc_ge_wait"] = { "who": "gerald", "t": "Waiting is most of it, in my old line. Anybody can go up and down. The skill is in being there when they press the button.", "to": "" }
	n["erc_mag"] = { "branch": [["rc_mag", "rc_ma_2"], ["", "rc_ma_1"]] }
	n["rc_ma_1"] = { "who": "sys", "set": ["rc_mag", "j:rc_p_crew"], "t": "A cargo loader, the old heavy kind, with its arms tucked in and a paper flower on its head. It's standing on the edge of the rug so as not to be standing on the rug.", "to": "rc_ma_1b" }
	n["rc_ma_1b"] = { "who": "magn", "t": "...hello. I'm Magnificent. I could tow them. I didn't like to say. I could tow them with one hand.", "to": "" }
	n["rc_ma_2"] = { "who": "magn", "t": "...I went to look through their window, to wave. Only I'm a bit big, and it went dark in there. I heard someone say, 'Item seven'.", "to": "" }
	n["erc_lunch"] = { "branch": [["rc_lun", "rc_lu_2"], ["", "rc_lu_1"]] }
	n["rc_lu_1"] = { "who": "lunch", "set": ["rc_lun", "j:rc_p_crew"], "t": "Hello! You've come a long way. Biscuit? I'm Lunch. I was a vending machine. I still am, but now it's because I WANT to. The captain can't have biscuits. They go to soup in there. So I've been describing them.", "to": "" }
	n["rc_lu_2"] = { "who": "lunch", "t": "Somebody's been standing outside the window. A sort of glass somebody. I waved a cheese roll. It went bright, and then it went and hid behind our tug. I don't think it's had a cheese roll before.", "to": "" }
	n["erc_corner"] = { "who": "sys", "t": "An armchair, a lamp, a kettle, a striped rug. Everything is a hand's width too far from everything else. A card on the table: 'GUEST CORNER. Built from a photograph. Please say if chairs are not like this.'", "to": "erc_corner2" }
	n["erc_corner2"] = { "who": "sys", "t": "Underneath, in another hand: 'I say they are not.' And under that: 'Teck has never seen a chair.'", "to": "" }
	n["erc_suits"] = { "who": "sys", "t": "Three walking suits on a stand, brass and glass, with the sea already in them. Somebody has pinned a note inside each collar, facing in. The nearest one says: 'YOU ARE OUTSIDE. BE BRIEF.'", "to": "" }
	n["erc_hose"] = { "who": "sys", "t": "The hose that fills the suits, coiled as neatly as a drawing. The tag reads: 'North Trench, our own. DO NOT TOP UP FROM TAP. (Remember Port Lisbon.)'", "to": "" }

# The bridge, which the Hadal call the round.
static func _bridge(n: Dictionary) -> void:
	n["erc_muro"] = { "branch": [["!rc_met_muro", "rc_mu_1"], ["rc_told", "rc_way"], ["rc_met_wick", "rc_mu_tell"], ["rc_why", "rc_mu_why"], ["", "rc_mu_hub"]] }
	n["rc_mu_1"] = { "who": "muro", "set": ["rc_met_muro", "j:rc_p_muro"], "t": [
		"Good evening. You're four minutes early. Excellent. Captain Muro. Welcome to the round. Item one, visitors: done.",
		"Forgive the suits; we've turned the heating down, and they're lined. Item two. At nine-fourteen on Thursday this ship stopped. Not slowed. Stopped. My tea carried on without me. We had eleven days of heat, and now have eight. We had three theories, and now have three."], "to": "rc_mu_1b" }
	n["rc_mu_1b"] = { "who": "muro", "t": "I say ice in the intake. My engineer says a cracked heart. My Objector says that nothing is broken at all, which I'd call unhelpful if it weren't their job. We aren't asking to be rescued, Ambassador. We're asking for a fourth opinion.", "to": "rc_mu_hub" }
	n["rc_mu_hub"] = { "who": "muro", "t": "Item three, questions. Go on.", "ch": [
		{ "t": "Why ice?", "if": "!rc_mu_ice", "set": ["rc_mu_ice"], "to": "rc_mu_ice" },
		{ "t": "Why is she called the Third Opinion?", "if": "!rc_mu_ship", "set": ["rc_mu_ship"], "to": "rc_mu_ship" },
		{ "t": "You're very calm.", "if": "!rc_mu_calm", "set": ["rc_mu_calm"], "to": "rc_mu_calm" },
		{ "t": "Item six could tow you.", "if": "rc_met_crew & !rc_mu_tow", "set": ["rc_mu_tow"], "to": "rc_mu_tow" },
		{ "t": "I'll have a look round.", "to": "rc_mu_look" }] }
	n["rc_mu_ice"] = { "who": "muro", "t": "It's always ice. It was ice at Tern, and it was ice at the Narrows. It wasn't ice at Pellow; it was a sort of duck. But it is nearly always ice.", "to": "rc_mu_hub" }
	n["rc_mu_ship"] = { "who": "muro", "t": "Because two opinions is a quarrel. With three, somebody has to listen. My mother had the Second Opinion. She never got out of harbour.", "to": "rc_mu_hub" }
	n["rc_mu_calm"] = { "who": "muro", "t": "Thank you. It's on the list. Panic is item eleven, and we've been so busy.", "to": "rc_mu_hub" }
	n["rc_mu_tow"] = { "who": "muro", "t": "It could, and that's kind of it. But if a ship stops and nobody knows why, then it can stop again; and next time I might be pouring something hot. First why. Then home.", "to": "rc_mu_hub" }
	n["rc_mu_look"] = { "who": "muro", "t": "Lower door, for the heart. Intake on the right, and Ansa in the middle. The log's on the left, and it has never told a lie in its life. Touch what you like. Put it back facing the same way.", "to": "" }
	n["rc_mu_why"] = { "who": "muro", "t": "Teck tells me you agreed with them. I've had to sit down, and I haven't a chair. So. Not ice. ...Not ICE. Then something is out there, and I suppose it will want to come in by the lock, like anybody else.", "to": "" }

	n["erc_teck"] = { "branch": [["rc_told", "rc_te_after"], ["rc_why", "rc_te_w"], ["rc_c1 & rc_c2 & rc_c3", "rc_te_solve"], ["rc_met_teck", "rc_te_hub"], ["", "rc_te_1"]] }
	n["rc_te_1"] = { "who": "teck", "set": ["rc_met_teck", "j:rc_p_teck", "j:rc_r_objector"], "t": [
		"I object. ...Not to you in particular. It's how I say hello. Teck. I'm this ship's Objector.",
		"The captain says ice. Ansa says the heart. I say there's nothing wrong with this ship at all. I'm paid to say so. But I've been paid to say things for nineteen years, and this one kept me awake."], "to": "rc_te_hub" }
	n["rc_te_hub"] = { "who": "teck", "t": "Well? Disagree with me. Somebody ought to.", "ch": [
		{ "t": "What makes you think nothing's broken?", "if": "!rc_te_why", "set": ["rc_te_why"], "to": "rc_te_why" },
		{ "t": "Isn't it lonely, always disagreeing?", "if": "!rc_te_lone", "set": ["rc_te_lone"], "to": "rc_te_lone" },
		{ "t": "Have you ever agreed with the captain?", "if": "!rc_te_ag", "set": ["rc_te_ag"], "to": "rc_te_ag" },
		{ "t": "I'll go and look for myself.", "to": "rc_te_go" }] }
	n["rc_te_why"] = { "who": "teck", "t": "Broken things make a noise first. They cough, they get warm, they put it off. This just stopped, all at once, as gently as you'd take a cup from a child. Nothing breaks like that.", "to": "rc_te_hub" }
	n["rc_te_lone"] = { "who": "teck", "t": "It would be, if they minded. They save me the good seat. On a Hadal ship you object to the people you would be sorry to lose. If a Hadal is ever polite to you all evening, go home and check your air.", "to": "rc_te_hub" }
	n["rc_te_ag"] = { "who": "teck", "t": "Once. We were on fire.", "to": "rc_te_hub" }
	n["rc_te_go"] = { "who": "teck", "t": "Good. Look at all three. If you only look at two you'll like one of them, and then you're no use to anybody.", "to": "" }
	n["rc_te_solve"] = { "who": "teck", "set": ["rc_met_teck", "j:rc_p_teck"], "t": "You've looked at all three. I can tell, you're standing differently. Go on, then. What stopped us?", "ch": [
		{ "t": "Ice. It was the captain's ice.", "to": "rc_te_no_ice" },
		{ "t": "The crack in the heart.", "to": "rc_te_no_crack" },
		{ "t": "Nothing on this ship. Somebody stopped you.", "set": ["rc_why"], "to": "rc_te_yes" }] }
	n["rc_te_no_ice"] = { "who": "teck", "t": "Objection. If it were ice, the ice would have come first. Go and see where it's lying. It isn't in the pipe. It's round it.", "to": "" }
	n["rc_te_no_crack"] = { "who": "teck", "t": "Objection. How old is it? You did look, didn't you? There are things growing in it.", "to": "" }
	n["rc_te_yes"] = { "who": "teck", "t": [
		"I obj... ...",
		"No. Do you know, I don't. I agree with you. How perfectly horrible. Give me a moment. Captain! Captain, the visitor and I AGREE, and I'm going to look out of the window."], "to": "rc_te_yes2" }
	n["rc_te_yes2"] = { "who": "quill", "t": "Ambassador. There has been something just outside the lock since we arrived. I took it for a reflection. It has now flashed at me three times, and each time gone a little pinker. I think that somebody is trying to knock.", "to": "" }
	n["rc_te_w"] = { "who": "teck", "t": "It's by the lock. It was at the window a moment ago. I waved an arm at it. It counted my arms, and then it apologised. I couldn't tell you how. Go on, one of us has to, and I'm still getting over agreeing.", "to": "" }
	n["rc_te_after"] = { "branch": [["rc_told==quiet", "rc_te_q"], ["", "rc_te_a"]] }
	n["rc_te_a"] = { "who": "teck", "t": "It saved our lives and spoiled our week. I've told it so, in that order and then in the other. It asked me which was the right order. I said that I'd let it know.", "to": "" }
	n["rc_te_q"] = { "who": "teck", "t": "You left something out, when you spoke to the captain. I'm not asking what. I would only like it noted that there's a hole in the minutes, and it's shaped like you being kind.", "to": "" }
	n["erc_table"] = { "who": "sys", "t": "The round table has three places and no head. Under the glass is a chart of drifting lights. A green line runs across it, quite straight, and simply ends. Somebody has written beside the end of it, 'RUDE.'", "to": "" }
	n["erc_coral"] = { "who": "sys", "t": "Coral, tied to a rail with ribbon so that it won't drift. There's a label: 'BASIL.' On closer inspection it isn't the plant's kind. It's the plant's name.", "to": "" }
	n["erc_console"] = { "who": "sys", "t": "Everything on the console is asleep but one small lamp. The label says 'KETTLE'. It has been wired straight to the reserve, and nobody seems to have thought that needed a discussion.", "to": "" }

# The heart, which was grown.
static func _heart(n: Dictionary) -> void:
	n["erc_ansa"] = { "branch": [["rc_met_ansa", "rc_an_hub"], ["", "rc_an_1"]] }
	n["rc_an_1"] = { "who": "ansa", "set": ["rc_met_ansa", "j:rc_p_ansa"], "t": [
		"Shh. Not you, the captain. She's thinking about ice again, I can hear it through the floor.",
		"Ansa. This is the heart. We don't build them, we grow them. She's thirty. She stopped on Thursday, and I've been sitting with her since. There's a crack, there, on the left side. I should've seen to it. I kept meaning to."], "to": "rc_an_hub" }
	n["rc_an_hub"] = { "who": "ansa", "t": "She's still warm. That's something, isn't it? She's still warm.", "ch": [
		{ "t": "When did you first see the crack?", "if": "!rc_an_crack", "set": ["rc_an_crack"], "to": "rc_an_crack" },
		{ "t": "Do you talk to her?", "if": "!rc_an_talk", "set": ["rc_an_talk"], "to": "rc_an_talk" },
		{ "t": "It wasn't your crack, Ansa.", "if": "rc_why & !rc_an_ok", "set": ["rc_an_ok"], "to": "rc_an_ok" },
		{ "t": "I'll look round.", "to": "" }] }
	n["rc_an_crack"] = { "who": "ansa", "t": "Oh, she's had it for years. Since the Narrows. She's never minded it. ...That's what I keep saying, and then I look at her, and I think, well, you would say that, Ansa.", "to": "rc_an_hub" }
	n["rc_an_talk"] = { "who": "ansa", "t": "All day. Teck objects to it. Then on Friday night I came in, and Teck was sitting just there in the dark, reading her the shipping news.", "to": "rc_an_hub" }
	n["rc_an_ok"] = { "who": "ansa", "t": "It... wasn't? You're sure? You've looked? Oh. Oh, I've been apologising to her for six days. I'd better tell her I take it back. No. I'll leave it. She was enjoying it.", "to": "rc_an_hub" }
	n["erc_intake"] = { "who": "sys", "set": ["rc_c1"], "t": "The intake. There's ice, right enough: a great white collar of it. But it's all on the outside. You put your arm down the pipe as far as it will go, and the pipe is clean. The ice came afterwards, when the pipe was already cold.", "to": "rc_cl" }
	n["erc_heart"] = { "who": "sys", "set": ["rc_c2"], "t": "The heart: big as a carriage, rosy, grown in one piece. The crack runs down the left side. You look closer. It's furred with tiny pale barnacles, in rings, like a tree. You count six rings. Nothing that happened on Thursday has barnacles.", "to": "rc_cl" }
	n["erc_log"] = { "who": "sys", "set": ["rc_c3"], "t": "The log drum. A pen has drawn the heartbeat of the ship in red, up and down, for a year and a half. On Thursday, at nine-fourteen, the line goes flat. It doesn't flutter first or sink. It only stops, very gently, as if somebody had laid a hand on it.", "to": "rc_cl" }
	n["rc_cl"] = { "branch": [["rc_why", ""], ["rc_c1 & rc_c2 & rc_c3", "rc_cl_all"], ["", ""]] }
	n["rc_cl_all"] = { "who": "quill", "t": "That's all three, Ambassador. The ice is too late and the crack is too old. I have been a survey unit for eighty-one years, and I should like very much not to say what I am thinking until you have said it to the Objector.", "to": "" }
	n["erc_bench"] = { "who": "sys", "t": "Tools, each in a sleeve of soft weed so that it won't knock against its neighbour. One sleeve is empty. The label says 'Teck borrowed this. Teck denies it.'", "to": "" }

# The one who stopped the ship.
static func _wick(n: Dictionary) -> void:
	n["erc_wick"] = { "branch": [["rc_told", "rc_wi_after"], ["rc_met_wick", "rc_wi_hub"], ["rc_wick", "rc_wi_k"], ["", "rc_wi_1"]] }
	n["rc_wi_1"] = { "who": "sys", "set": ["rc_met_wick", "rc_wick", "j:sp_ahead", "j:rc_p_wick"], "t": "It's hanging in the corner of the lock with the lamp off, as if that would help: a tall glass seed the size of a door, with a slow light turning in it. There's a scarf round its middle. It is a Service scarf. It is a first-year's.", "to": "rc_wi_1b" }
	n["rc_wi_1b"] = { "who": "wick", "t": "Hello. My name is Wick. The others in my year chose it. I'm at your school. I'm supposed to be on a weekend. May I tell you something, and will you tell me if it was the wrong one?", "to": "rc_wi_2" }
	n["rc_wi_k"] = { "who": "sys", "set": ["rc_met_wick", "j:sp_ahead", "j:rc_p_wick"], "t": "It's hanging in the corner of the lock with the lamp off, as if that would help: a tall glass seed with a slow light in it, and a first-year's scarf round its middle. You would know that scarf anywhere.", "to": "rc_wi_kb" }
	n["rc_wi_kb"] = { "who": "wick", "t": "Hello. It's Wick. From the school. I'm supposed to be on a weekend. May I tell you something, and will you tell me if it was the wrong one?", "to": "rc_wi_2" }
	n["rc_wi_2"] = { "who": "wick", "bg": "reach_way", "t": [
		"There was a tear across their road. Your word would be 'storm', but it's thinner, and it doesn't move. They couldn't see it. In nine minutes they would have reached it, and then there wouldn't have been any of them.",
		"So I put out my hand, and I stopped their heart. Only a little. I held it as gently as I know how. I've mended the tear since. It took two days. It's quite safe now."], "to": "rc_wi_3" }
	n["rc_wi_3"] = { "who": "wick", "bg": "reach_way", "t": "And then they were frightened, and it was me. I was going to say so. I got as far as the window. They were all so busy being wrong. ...I didn't ask them. It's the first thing we're taught. I had nine minutes, and I didn't ask.", "to": "rc_wi_hub" }
	n["rc_wi_hub"] = { "who": "wick", "t": "Was it the wrong one?", "ch": [
		{ "t": "No. You saved three lives.", "if": "!rc_wv", "set": ["rc_wv=no"], "to": "rc_wi_no" },
		{ "t": "You had nine minutes. You could have called.", "if": "!rc_wv", "set": ["rc_wv=yes"], "to": "rc_wi_yes" },
		{ "t": "Not the stopping. The six days after.", "if": "!rc_wv", "set": ["rc_wv=days"], "to": "rc_wi_days" },
		{ "t": "Can't you just start it again?", "if": "!rc_wi_st", "set": ["rc_wi_st"], "to": "rc_wi_st" },
		{ "t": "Do your people do this often?", "if": "!rc_wi_of", "set": ["rc_wi_of"], "to": "rc_wi_of" },
		{ "t": "I'll talk to the captain.", "to": "rc_wi_go" }] }
	n["rc_wi_no"] = { "who": "wick", "t": "That's what I would have said. It's what we always say. I was hoping it would sound different in somebody else.", "to": "rc_wi_hub" }
	n["rc_wi_yes"] = { "who": "wick", "t": "Yes. I thought, 'They'll argue.' And they would have. I've watched them. I think they'd have had it settled in seven.", "to": "rc_wi_hub" }
	n["rc_wi_days"] = { "who": "wick", "t": "Oh. ...Yes. The stopping was nine minutes, and the not saying was six days, and I've only been worrying about the short one. That's very useful. May I write it down? I can't write. Would you remember it for me?", "to": "rc_wi_hub" }
	n["rc_wi_st"] = { "who": "wick", "t": "Yes. It would take less than a blink. But it's their heart. I've already touched it once without asking. I thought I'd better not make it twice.", "to": "rc_wi_hub" }
	n["rc_wi_of"] = { "who": "wick", "t": "Oh, all the time. A rock that misses. A fever that turns. You'd never know. That is thought to be the polite way. I used to think so too. Then I went to a tea party, and somebody said, 'Can I get you anything?' I've never got over it.", "to": "rc_wi_hub" }
	n["rc_wi_go"] = { "who": "wick", "t": "Will you tell them it was me? Or shall I? Or is it kinder not to? I know how the stars go, and I honestly do not know that.", "to": "" }
	n["rc_wi_after"] = { "branch": [["rc_told==quiet", "rc_wi_aq"], ["rc_told==self", "rc_wi_as"], ["", "rc_wi_ay"]] }
	n["rc_wi_as"] = { "who": "wick", "t": "I said it. All of it. My light went out twice. Then the one in two colours shouted at me for some time, and then asked if I was warm enough. Is that normal?", "ch": [
		{ "t": "For them, I think it's a compliment.", "to": "" }, { "t": "It's normal for people who like you.", "to": "" }] }
	n["rc_wi_ay"] = { "who": "wick", "t": "You told them for me. Thank you. The captain has sent me a list. It's headed 'Next Time'. There's only one thing on it, and it's 'KNOCK'.", "to": "" }
	n["rc_wi_aq"] = { "who": "wick", "t": "So they won't know. That's how we'd have done it. ...I thought I'd feel cleverer.", "to": "" }

# What to tell them, and how to get them moving.
static func _ways(n: Dictionary) -> void:
	n["rc_mu_tell"] = { "who": "muro", "t": "You've been out to the lock, and you've come back with a face. Item four on the list is 'Why'. I've left plenty of room.", "ch": [
		{ "t": "There's somebody at your door who'd like to say it themselves.", "set": ["rc_told=self"], "to": "rc_ts_1" },
		{ "t": "Somebody stopped you, to save your lives. I'll explain.", "set": ["rc_told=you"], "to": "rc_ty_1" },
		{ "t": "Your Objector was right. Nothing's broken. Leave it at that.", "set": ["rc_told=quiet"], "to": "rc_tq_1" },
		{ "t": "Give me a moment.", "to": "" }] }
	n["rc_ts_1"] = { "who": "sys", "t": "It comes in through the lower door very slowly, with its light as small as it will go. It has never been under water before. It tells them all of it: the tear, the nine minutes, the hand. When it gets to the six days it goes dark, and has to start again.", "to": "rc_ts_2" }
	n["rc_ts_2"] = { "who": "teck", "t": "SIX DAYS! I didn't sleep! I agreed with someone! Ansa's been in there begging that poor heart's pardon, and you were at the WINDOW? ...You're trembling. Is it cold? Is it too cold for it in here? Captain, it's cold.", "to": "rc_ts_3" }
	n["rc_ts_3"] = { "who": "muro", "t": "Item four, why: 'Somebody was kind to us, and did it badly.' Good. That's clear. I can sail on that. I've done it myself. Wick, is it? You will stay to supper. Now then, Ambassador. Item five. How do we get home?", "to": "rc_way" }
	n["rc_ty_1"] = { "who": "muro", "t": [
		"I see. A tear in the road, nine minutes off. And a stranger who put out a hand.",
		"I'm grateful. Write that down, Teck. I'm also extremely cross. Write that down as well, the same size."], "to": "rc_ty_2" }
	n["rc_ty_2"] = { "who": "teck", "t": "I object to one thing. It's stood outside for six days, and it's sent you in to say it. Tell it that we've a door, and it's round, and it opens. We'd have shouted. Then we would have had supper.", "to": "rc_ty_3" }
	n["rc_ty_3"] = { "who": "muro", "t": "Quite. Item four: done. Item five. How do we get home?", "to": "rc_way" }
	n["rc_tq_1"] = { "who": "muro", "t": "Nothing broken. And no reason. ...Very well. I've sailed with worse. I'll write 'Unknown', and I shall listen for it every night for the rest of my life. Item five, then. How do we get home?", "to": "rc_way" }

	n["rc_way"] = { "who": "muro", "t": "The heart's sound, but she's cold. She wants a start. I'm open to suggestions, and Teck is closed to them, so we should get somewhere.", "ch": [
		{ "t": "A push. The tug tows, and the heart catches.", "set": ["rc_plan=tow"], "to": "rc_w_tow" },
		{ "t": "Take our spare coil. It'll start her.", "set": ["rc_plan=coil"], "to": "rc_w_coil" },
		{ "t": "Wick could do it. If it asks you first.", "if": "rc_told==self | rc_told==you", "set": ["rc_plan=ask"], "to": "rc_w_ask" },
		{ "t": "Let me think about it.", "to": "" }] }
	n["rc_w_tow"] = { "who": "muro", "t": "You want to push-start my ship. ...Like a cart. Item six! Somebody fetch me item six!", "to": "rc_w_tow2" }
	n["rc_w_tow2"] = { "who": "gerald", "t": "Madam, we are at your disposal. Magnificent has the line. Lunch will do the countdown. We should be so glad if the Ambassador would steer; I'm afraid that between the three of us we have only ever gone up, forward, and out of stock.", "ch": [
		{ "t": "Take the tug's wheel.", "to": "!mini:shoals>rc_o_tow" },
		{ "t": "Let Gerald steer. Talk him through it.", "to": "rc_w_tow3" },
		{ "t": "Hold on a moment.", "to": "" }] }
	n["rc_w_tow3"] = { "who": "sys", "t": "'Left,' you say. 'I have never been left,' says Gerald, with real emotion, and goes left. It takes an hour. Nobody hits anything that matters.", "to": "rc_o_tow" }
	n["rc_w_coil"] = { "who": "quill", "t": "Ambassador, that's our only spare. We'd be going home gently, and if we lose another then we should be the ones reading out a list. ...I've already got it out of the locker. I only wanted to have said so.", "ch": [
		{ "t": "Give it to Ansa.", "to": "rc_o_coil" },
		{ "t": "Hold on a moment.", "to": "" }] }
	n["rc_w_ask"] = { "who": "sys", "t": "Wick rises as far as the ceiling, comes down again, and puts its light up, like a hand.", "to": "rc_w_ask2" }
	n["rc_w_ask2"] = { "who": "wick", "t": "Captain Muro. I would like to start your heart. The ship's. I stopped it. It won't hurt. You can say no. If you say no, I'll go and stand over there. Would... would you like some help?", "to": "rc_w_ask3" }
	n["rc_w_ask3"] = { "who": "teck", "t": "I object! It could move the stars about, and it's asking US? It ought to know better! ...No. Wait. I withdraw that. I think that might be the only thing it didn't know.", "to": "rc_w_ask4" }
	n["rc_w_ask4"] = { "who": "muro", "t": "Then it's down to me. Ansa? It's your patient.", "to": "rc_w_ask5" }
	n["rc_w_ask5"] = { "who": "ansa", "t": "She'd like to be told first. What's going to happen, and who by. I would, if it was me.", "ch": [
		{ "t": "Let Wick tell her.", "to": "rc_o_ask" },
		{ "t": "Hold on a moment.", "to": "" }] }

	# How it ends.
	n["rc_o_tow"] = { "who": "sys", "bg": "reach_tow", "set": ["reach=tow"], "t": [
		"The line goes tight. For a long moment nothing happens at all. Then the Third Opinion starts to move, with a groan like a very old door, and somewhere inside her something goes thump.",
		"Thump. Thump-thump. And every window on the ship lights up at once."], "to": "rc_o_tow2" }
	n["rc_o_tow2"] = { "who": "magn", "bg": "reach_tow", "t": "...I did that. With one hand. Lunch. LUNCH. Did you see?", "to": "rc_o_tow3" }
	n["rc_o_tow3"] = { "who": "muro", "bg": "reach_tow", "t": "Item five: done. Item six: extremely done. Tell the big one that I've a new item seven, and it's 'Magnificent'. I'd like that spelled correctly.", "to": "rc_end" }
	n["rc_o_coil"] = { "who": "sys", "bg": "reach_lit", "set": ["reach=coil"], "t": [
		"Ansa warms your coil in two hands before she fits it, and tells the heart whose it is. There's a spark, and a shiver goes through the water from one end of the ship to the other.",
		"Thump. Thump-thump. All down her side the windows come on, one after another, like a street in the evening."], "to": "rc_o_coil2" }
	n["rc_o_coil2"] = { "who": "ansa", "bg": "reach_lit", "t": "That was your spare. You'll be out there without one. Here. It isn't a coil. It's a cutting from her. Keep it wet, and tell it things. In thirty years you'll have a ship.", "to": "rc_end" }
	n["rc_o_ask"] = { "who": "sys", "bg": "reach_way", "set": ["reach=asked"], "t": [
		"It goes down to the heart, and explains. It takes rather a long time, because it's trying to get it right. It says what it did, and what it means to do, and that it's sorry, and that it's called Wick. Ansa nods. It puts its light against the crack.",
		"Thump. ...Thump-thump. The windows come on, all down her side. Nobody speaks. Then Teck says, very quietly, 'Well, I can't fault that,' and is appalled."], "to": "rc_o_ask2" }
	n["rc_o_ask2"] = { "who": "wick", "bg": "reach_way", "t": "They said yes. I asked, and I didn't know, and they said YES. Is it always like that? How do you people ever get anything done?", "to": "rc_end" }
	n["rc_o_left"] = { "who": "sys", "bg": "reach_adrift", "set": ["reach=left"], "t": "You tell the captain that she's in good hands, and she is; there are six of them, and one pair can lift sixty tonnes. The tug takes the strain. The last thing you hear on the short band is a small, delighted voice reading out sandwiches.", "to": "rc_o_left2" }
	n["rc_o_left2"] = { "branch": [["rc_met_wick", "rc_end"], ["", "rc_o_left3"]] }
	n["rc_o_left3"] = { "who": "quill", "t": "There was something behind the tug, Ambassador, as we turned. A light. It flashed at us three times, like someone who had finally got up the nerve. Then we were past it.", "to": "rc_end" }
	n["rc_end"] = { "who": "sys", "t": "The Wren turns for the lane. Behind you there's a green light and a yellow one, side by side, getting smaller, and both of them are blinking. It takes Quill a minute to work it out. AFTER YOU. NO, AFTER YOU.", "to": "!end:reach" }

static func ending(_w: String, s: Dictionary) -> Dictionary:
	var c: Array = []
	var o := str(s.get("reach", "left"))
	var told := str(s.get("rc_told", ""))
	var title: String = str({ "tow": "Item Six", "coil": "The Only Spare", "asked": "Would You Like Some Help?", "left": "In Good Hands" }.get(o, "In Good Hands"))
	if o == "tow":
		c.append(["sys", "The Third Opinion made harbour nine days later, under her own heart, with a yellow tug alongside that nobody had the courage to send away. The harbourmaster asked what the arrangement was. Captain Muro said that it was item six.", "reach_tow"])
	elif o == "coil":
		c.append(["sys", "The Third Opinion made harbour nine days later, on a borrowed coil. It came back to you by courier, polished, in a box of wet weed. The label says 'YOURS. RETURNED WITH THANKS. I object to the word thanks. It isn't enough. T.'", "reach_lit"])
	elif o == "asked":
		c.append(["sys", "The Third Opinion made harbour nine days later. Her heart has a pale line down the left side now, where the crack was, and at night it gives a little light. Ansa says that it's the best repair she ever saw, and that the best of it was the bit before.", "reach_way"])
	else:
		c.append(["sys", "It took the Adequate eight days to bring them in. Nobody was hurt, and nobody was cold. In the captain's log, item four still says 'Why', and there is still nothing after it.", "reach_adrift"])
	if told == "self":
		c.append(["wick", "I had supper. I can't eat. They gave me a plate and argued about where I should float. The one in two colours has asked me to write. I said I couldn't, and they said they objected to that. So Lunch holds the pen, and I do the thinking.", "reach_way"])
	elif told == "you":
		c.append(["wick", "I keep the captain's list where I can see it. 'KNOCK.' Last week there was a rock, a long way off, that was going to land on somebody. I knocked. They were very surprised. They moved the goats.", "reach_way"])
	elif told == "quiet":
		c.append(["sys", "Every night at nine-fourteen, Captain Muro puts down whatever she's holding and listens. There's never anything to hear. A long way off, somebody who could tell her why has got as far as 'Dear Captain'.", "reach_way"])
	if not s.get("weekend_done", false):
		c.append(["quill", "The tug's crew have sent me a leaflet, Ambassador. It has a bandstand on the front. I haven't read it. I have only noticed that it's very well folded.", "space_transit"])
	var lines := [
		"The Third Opinion: " + str({ "tow": "push-started, by a tug", "coil": "started, on your only spare", "asked": "started, by someone who asked", "left": "towed home" }.get(o, "towed home")),
		"Item four, 'Why': " + str({ "self": "Wick told them", "you": "you told them", "quiet": "'Unknown'" }.get(told, "left blank")),
	]
	if s.get("rc_met_crew", false):
		lines.append("The crew of the Adequate: very pleased to have been asked")
	return { "cards": c, "lines": lines, "head": "THE THIRD OPINION", "title": title, "scene": { "tow": "reach_tow", "left": "reach_adrift" }.get(o, "reach_lit") }
