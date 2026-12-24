extends RefCounted

# Clinker: people of metal and crystal whom nobody made.

const PLACES := ["clinker"]

static func missions() -> Dictionary:
	return {
		"ck_m": { "steps": ["ck_met_luck", "ck_met_just", "ck_met_well", "ck_almost"], "done": "clinker_done", "title": "The Happened", "text": "'Is there anyone in there? We mean the metal one.' A first meeting, on a world where it never stops lightning. They would like to speak to your ambassador. They think it's Quill." },
	}

static func journal() -> Dictionary:
	return {
		"sp_happened": { "cat": "Species", "world": "Clinker", "title": "The Happened", "text": "People of iron, quartz and stair-stepped crystal, held together by their own magnetism. No one built them. Lightning has been striking a plain of ore for three thousand million years, and now and then somebody gets up. They had never met anything soft that could talk." },
		"ck_w": { "cat": "Worlds", "world": "Clinker", "title": "Clinker", "text": "A small, dense world of slag and ore, under a storm that has not stopped since there was a sky. The ground hums. Compasses are no use whatever, and are inclined to be friendly." },
		"ck_p_luckily": { "cat": "People", "world": "Clinker", "title": "Luckily", "text": "Speaker for the Happened: tall, many-coloured, and extremely dignified about being an accident. Believes that it's the finest thing anybody can be." },
		"ck_p_onlyjust": { "cat": "People", "world": "Clinker", "title": "Only Just", "text": "The youngest of the Happened, at nine years. Missed being a rock by the width of a hair, and thinks about it at night. Has a great many questions for Quill." },
		"ck_p_well": { "cat": "People", "world": "Clinker", "title": "All Being Well", "text": "Keeps the Field, which means waiting beside it. Has watched eleven people get up, and four hundred not." },
		"ck_r_field": { "cat": "Records", "world": "Clinker", "title": "The Field", "text": "Where the Happened happen. No one may touch anything in it, or move so much as a pebble. If somebody lent a hand, then the person who got up would have been made; and nobody on Clinker has ever been made. They aren't sure that it would be allowed to count." },
	}

static func hint(s: Dictionary) -> String:
	if not s.get("ck_met_luck", false):
		return "The tall one, on the plain, with all the colours. I should let them speak first. They've plainly been practising."
	if not s.get("ck_met_just", false):
		return "There's a small one in the hollow, Ambassador: through the arch on the left. It asked if it might ask me something. I said yes, and it ran away."
	if not s.get("ck_met_well", false) or not s.get("ck_almost", false):
		return "The Field: through the arch on the right. Somebody's sitting out there in the lightning, next to a heap of metal, and talking to it. I would look at the heap as well."
	return "The one who keeps the Field is waiting to hear what we think, Ambassador. Both of us. I had better come with you. I seem to be a sort of authority."

static func nodes() -> Dictionary:
	var n := { }
	n["ck_go"] = { "who": "quill", "t": "There's a knocking on the low band, Ambassador. Nine days out, where the survey says 'slag, uninhabited'. It has just put itself into words. 'Is there anyone in there? We mean the metal one.' ...I believe that it's for me.", "ch": [
		{ "t": "Then you'd better answer it. Set the course.", "to": "ck_go2" },
		{ "t": "Let me think.", "to": "" }] }
	n["ck_go2"] = { "who": "sys", "bg": "clinker_storm", "set": ["loc=clinker", "j:ck_w", "m:ck_m"], "t": [
		"A small dark world with a storm wrapped round it like a scarf. There's no city, no road, no chimney, and not one straight line. Lightning walks about on a black plain. In between the flashes, the plain is looking up at you.",
		"Every instrument on the Wren leans gently to the left, and starts to hum."], "to": "ck_go3" }
	n["ck_go3"] = { "who": "quill", "t": "They're metal, Ambassador. They're walking about, and they're metal, and there isn't a maker's mark on any of them. There's no factory. There never was. I have checked it four times. I don't believe that anybody DID this.", "to": "" }
	n["ck_hatch"] = { "who": "sys", "t": "The boarding hatch. Suit sealed, boots earthed. Quill has polished its casing twice, and is pretending that it hasn't.", "ch": [
		{ "t": "Step outside.", "to": "!warp:clinker_plain,12,13.6,u" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["ck_starmap"] = { "who": "sys", "t": "The star map says 'SLAG. UNINHABITED.' Quill has crossed out the second word, and then, after some thought, the first.", "to": "" }
	n["ck_comms"] = { "who": "sys", "t": "The long-range set is getting nothing but storm. If you listen for long enough, some of the storm is saying good evening.", "to": "" }
	n["ck_qs"] = { "who": "quill", "t": "Ambassador. They've asked me what you eat, whether you bite, and if I've had you long. I said that it wasn't quite like that. I may not have said it very fast. What do you need?", "ch": [
		{ "t": "Where should I look next?", "to": "_hint" },
		{ "t": "You're enjoying this.", "if": "!ck_q_en", "set": ["ck_q_en"], "to": "ck_qs_en" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["ck_qs_en"] = { "who": "quill", "t": "In eighty-one years I have been addressed as 'it', 'that', 'the unit', and once as 'mind your backs'. A person made of rainbows has just called me 'Your Excellency'. I'm going to give it one more hour.", "to": "" }
	n["ck_helm"] = { "branch": [["ck_met_well", "ck_helm_b"], ["", "ck_helm_a"]] }
	n["ck_helm_a"] = { "who": "quill", "t": "They rang for us, Ambassador. For me, strictly. I've never been rung for. I would very much like to stay.", "to": "" }
	n["ck_helm_b"] = { "who": "quill", "t": "We could go. It's their Field, and they've waited beside it for longer than there have been mammals. They would think it perfectly good manners.", "ch": [
		{ "t": "It's theirs to wait for. Cast off.", "set": ["clinker=left"], "to": "ck_o_left" },
		{ "t": "Not yet.", "to": "" }] }

	# The plain.
	n["eck_luckily"] = { "branch": [["ck_met_luck", "ck_lu_hub"], ["", "ck_lu_1"]] }
	n["ck_lu_1"] = { "who": "luckily", "set": ["ck_met_luck", "j:sp_happened", "j:ck_p_luckily"], "t": [
		"Your Excellency. Be welcome on Clinker. I am called Luckily. We've never had a visitor from the sky who wasn't a rock. We have prepared a short speech, and it is over.",
		"And you've brought something with you. How delightful. It's DAMP. Is it meant to be? Does it do anything?"], "to": "ck_lu_2" }
	n["ck_lu_2"] = { "who": "sys", "t": "Luckily isn't looking at you. Luckily is looking, with enormous respect, at Quill.", "ch": [
		{ "t": "Actually, I'm the ambassador.", "set": ["ck_pet=no"], "to": "ck_lu_no" },
		{ "t": "(Do a small trick.)", "set": ["ck_pet=yes"], "to": "ck_lu_yes" },
		{ "t": "It's all right, Quill. You take this one.", "set": ["ck_pet=quill"], "to": "ck_lu_q" }] }
	n["ck_lu_no"] = { "who": "luckily", "t": "It TALKS! And it thinks that it's the... oh, that's very dear. We won't tell it. Does it get upset?", "to": "ck_lu_no2" }
	n["ck_lu_no2"] = { "who": "quill", "t": "It's quite true, I'm afraid. This is Ambassador {name}. I'm the survey unit. We go about together. It's... a little hard to say which of us has the other.", "to": "ck_lu_hub" }
	n["ck_lu_yes"] = { "who": "sys", "t": "You take one glove by its fingertips and make it wave. There's a gasp right across the plain. Several rocks that you'd taken for rocks sit up.", "to": "ck_lu_yes2" }
	n["ck_lu_yes2"] = { "who": "quill", "t": "It's very good. It also makes tea. ...Ambassador, I must put a stop to this. I must do it soon. Speaker: this is Ambassador {name}. I'm the survey unit. We go about together.", "to": "ck_lu_hub" }
	n["ck_lu_q"] = { "who": "quill", "t": "Thank you, Speaker. We are honoured. I ought to say that this is Ambassador {name}, and I'm the survey unit. But I'd like it to be known that I was asked to take this one, and that I took it.", "to": "ck_lu_hub" }
	n["ck_lu_hub"] = { "who": "luckily", "t": "Forgive us. We have never spoken to a puddle before. You do it very well. What would you like to know?", "ch": [
		{ "t": "Who made you?", "if": "!ck_lu_who", "set": ["ck_lu_who"], "to": "ck_lu_who" },
		{ "t": "Is it a good way to be, an accident?", "if": "ck_lu_who & !ck_lu_acc", "set": ["ck_lu_acc"], "to": "ck_lu_acc" },
		{ "t": "Why did you call us?", "if": "!ck_lu_why", "set": ["ck_lu_why"], "to": "ck_lu_why" },
		{ "t": "You think that Quill made me?", "if": "!ck_wet", "set": ["ck_wet"], "to": "ck_lu_wet" },
		{ "t": "We'll look around.", "to": "ck_lu_bye" }] }
	n["ck_lu_who"] = { "who": "luckily", "t": "Made? Nobody. What a thing to say! There was a plain, and there was lightning, and there was a very great deal of time. One day somebody stood up and said 'Oh.' That is still how we say good morning.", "to": "ck_lu_hub" }
	n["ck_lu_acc"] = { "who": "luckily", "t": "It is the only way to be! Think of all the lightning that missed. I am not FOR anything. I needn't have been here at all, and here I am, and there's a VIEW. I've been astonished every day for six thousand years.", "to": "ck_lu_hub" }
	n["ck_lu_why"] = { "who": "luckily", "t": "Because of the Excellency. We heard it go by, last year. It was humming. We thought, there's one of us, out there, all on its own. And then we looked, and it has CORNERS. Somebody had put corners on it. On purpose.", "to": "ck_lu_hub" }
	n["ck_lu_wet"] = { "who": "luckily", "t": "Well, somebody must have. You're so complicated, and you leak. Such a thing can't simply have HAPPENED.", "ch": [
		{ "t": "It did, though. Warm water, lightning, and a very great deal of time.", "set": ["ck_same"], "to": "ck_lu_same" },
		{ "t": "We've wondered about that ourselves.", "set": ["ck_same"], "to": "ck_lu_same" }] }
	n["ck_lu_same"] = { "who": "luckily", "t": "...Lightning? You had LIGHTNING? But then you're... Oh! Everyone! EVERYONE! The puddle is a COUSIN!", "to": "ck_lu_same2" }
	n["ck_lu_same2"] = { "who": "quill", "t": "It has just struck me, Ambassador. On this whole plain, of all of us that are standing on it, I'm the only one that anybody ever meant.", "to": "ck_lu_hub" }
	n["ck_lu_bye"] = { "who": "luckily", "t": "Do. The hollow is through the left-hand arch, and there's a child in it that wants to ask you something. The Field is on the right. Touch nothing in the Field. I do not say it to be severe. You'll see.", "to": "" }
	n["eck_pillar"] = { "who": "sys", "t": "Crystal, in steps, each step a different colour, like a staircase for somebody who couldn't make up their mind. You put a hand on it. It moves over, to make room.", "to": "" }
	n["eck_rod"] = { "who": "sys", "t": "A tall iron spike, struck so often that it's gone to glass at the tip. Marks have been scratched round the foot of it: not writing, only a great many small lines. It takes you a moment. They've been counting the ones that missed.", "to": "" }
	n["eck_rocks"] = { "who": "sys", "t": "A row of rocks. You say good evening, to be on the safe side. The third one says it back.", "to": "" }

	# The hollow, and a child who would like to have been meant.
	n["eck_onlyjust"] = { "branch": [["ck_met_just", "ck_oj_hub"], ["", "ck_oj_1"]] }
	n["ck_oj_1"] = { "who": "onlyjust", "set": ["ck_met_just", "j:ck_p_onlyjust"], "t": "You came to the hollow! I'm Only Just. I'm nine. I was nearly a rock. If the lightning had been THAT much over, I'd still be one. I think about it when it's dark. It's always dark.", "to": "ck_oj_1b" }
	n["ck_oj_1b"] = { "who": "onlyjust", "t": "Can I ask it? Can I ask the Excellency? Is it true that somebody WANTED you?", "to": "ck_oj_q" }
	n["ck_oj_q"] = { "who": "quill", "t": "...Yes. There was a drawing. I've seen it. It has my name in the corner; well, my number. A person sat at a table, and thought about what I ought to be like, and rubbed some of it out, and thought again.", "to": "ck_oj_q2" }
	n["ck_oj_q2"] = { "who": "onlyjust", "t": "They thought about you BEFORE. Before there was even any of you. Nobody ever thought about me before. Nobody thought about me until I said 'Oh.'", "to": "ck_oj_hub" }
	n["ck_oj_hub"] = { "who": "onlyjust", "t": "I've got more. I've got about nine hundred more.", "ch": [
		{ "t": "Ask Quill what it was wanted for.", "if": "!ck_meant", "set": ["ck_meant"], "to": "ck_oj_for" },
		{ "t": "Nobody planned me either, you know.", "if": "!ck_oj_me", "set": ["ck_oj_me", "ck_same"], "to": "ck_oj_me" },
		{ "t": "What do you do for fun?", "if": "!ck_oj_fun", "set": ["ck_oj_fun"], "to": "ck_oj_fun" },
		{ "t": "Let's roll something into the lightning.", "if": "ck_oj_fun & !ck_ro_quill", "to": "ck_ro" },
		{ "t": "Save some for later.", "to": "ck_oj_bye" }] }
	n["ck_oj_for"] = { "who": "quill", "t": "For surveying. Hills, mostly. I was extremely good at it. And then the hills were done, and I was still here. No one had drawn that part. Everything since has been... I suppose that I happened, too. Only rather late.", "to": "ck_oj_for2" }
	n["ck_oj_for2"] = { "who": "onlyjust", "t": "So you got BOTH. That's not fair. ...Is it nice, being for something?", "to": "ck_oj_for3" }
	n["ck_oj_for3"] = { "who": "quill", "t": "It's nice to be told. And it's very hard to stop. I should think that there's something to be said for waking up, and saying 'Oh', and nobody handing you a list.", "to": "ck_oj_hub" }
	# Rolling things into the lightning. You're not supposed to.
	n["ck_ro"] = { "branch": [["ck_ro_n>=3", "ck_ro_4"], ["ck_ro_n>=1", "ck_ro_m"], ["", "ck_ro_1"]] }
	n["ck_ro_1"] = { "who": "onlyjust", "t": "REALLY? You've got to be quiet. There's a crack at the back that looks out on the plain, and it slopes. It's not the Field, I'm not allowed near the Field. This is just outdoors. What have you got?", "to": "ck_ro_pick" }
	n["ck_ro_m"] = { "who": "onlyjust", "t": "AGAIN! What else have you got?", "to": "ck_ro_pick" }
	n["ck_ro_pick"] = { "who": "sys", "t": "You turn out your pockets. Outside, the storm is walking up and down, like somebody waiting for a bus.", "ch": [
		{ "t": "A button.", "if": "!ck_ro_button", "set": ["ck_ro_button", "ck_ro_n+1"], "to": "ck_ro_b1" },
		{ "t": "A teaspoon.", "if": "!ck_ro_spoon", "set": ["ck_ro_spoon", "ck_ro_n+1"], "to": "ck_ro_s1" },
		{ "t": "A boiled sweet.", "if": "!ck_ro_sweet", "set": ["ck_ro_sweet", "ck_ro_n+1"], "to": "ck_ro_w1" },
		{ "t": "That's all I've got.", "to": "ck_oj_hub" }] }
	n["ck_ro_b1"] = { "who": "sys", "t": "It trundles off down the slope, falls over, thinks about it, and is struck. When the smoke has gone it's still a button. It's standing on its edge, though, and it stays there.", "to": "ck_ro_b2" }
	n["ck_ro_b2"] = { "who": "onlyjust", "t": "It's being BRAVE. Hello? ...Hello, button? ...No. It's just very well balanced.", "to": "ck_ro" }
	n["ck_ro_s1"] = { "who": "sys", "t": "It's struck before it has stopped rolling. It leaps about a yard into the air, turns over twice, and comes down as a fork.", "to": "ck_ro_s2" }
	n["ck_ro_s2"] = { "who": "quill", "t": "We're one short in the drawer now, Ambassador, and one over. I shall have to put it down as a promotion.", "to": "ck_ro" }
	n["ck_ro_w1"] = { "who": "sys", "t": "There's a small pink flash, and a smell of raspberries drifts across a world that has never had a smell. All over the plain, very large people of iron and crystal stop what they're doing, and look up.", "to": "ck_ro_w2" }
	n["ck_ro_w2"] = { "who": "onlyjust", "t": "What IS that? It's like a colour, but it's INSIDE. ...They all want to know who did it. I'm going to say it was you. I'm going to say you've got a LICENCE.", "to": "ck_ro" }
	n["ck_ro_4"] = { "who": "onlyjust", "t": "You haven't got anything left! ...Has the Excellency got anything?", "to": "ck_ro_5" }
	n["ck_ro_5"] = { "who": "quill", "set": ["ck_ro_quill"], "t": "I have a stone. It's a perfectly ordinary one; it came from a hill that I once surveyed. I've had it for sixty years. I've never known what I was keeping it for. ...Stand back, please.", "to": "ck_ro_6" }
	n["ck_ro_6"] = { "who": "sys", "t": "Quill rolls it, underarm, with great style. The lightning misses. It misses again. It strikes to the left of the stone, and to the right, and in front, and then the storm moves off, and the stone is sitting there exactly as it was.", "to": "ck_ro_7" }
	n["ck_ro_7"] = { "who": "onlyjust", "t": "It MISSED! That's the best one! That's what happens to nearly EVERYBODY! ...I'm going to call it Never Mind. Can I keep it? I'll look after it. I'll tell it about hills.", "to": "ck_oj_hub" }

	n["ck_oj_me"] = { "who": "onlyjust", "t": "But you've got a mum. The Excellency said so. Didn't she draw you?", "ch": [
		{ "t": "She wanted somebody. She didn't know it'd be me.", "to": "ck_oj_me2" },
		{ "t": "No. She was just as surprised as anyone.", "to": "ck_oj_me2" }] }
	n["ck_oj_me2"] = { "who": "onlyjust", "t": "So she got YOU by lightning, and then she kept you on purpose. ...You can do it in that ORDER?", "to": "ck_oj_hub" }
	n["ck_oj_fun"] = { "who": "onlyjust", "t": "I roll things into the lightning. You're not supposed to. Last week I rolled a cup-shaped one in, and it came out a different cup-shape. Nobody was in it, though. I did check. I said 'Hello?' and everything.", "ch": [
		{ "t": "Can we roll something in?", "to": "ck_ro" },
		{ "t": "Very thorough.", "to": "ck_oj_hub" }] }
	n["ck_oj_bye"] = { "who": "onlyjust", "t": "I'll put them in order. Eight hundred and ninety-six is my best one.", "to": "" }
	n["eck_geode"] = { "who": "sys", "t": "The hollow is the inside of one huge crystal. Every face of it holds a small, slightly different you. Quill is looking at its own reflections, all of them exactly the same, and seems to be thinking about it.", "to": "" }
	n["eck_beds"] = { "who": "sys", "t": "Hollows in the floor, each worn to the shape of someone. A blanket has been spread over the smallest. It's made of iron filings, and it has a pattern of ducks on it. Nobody here has ever seen a duck. When you ask, they say that it just came out like that.", "to": "" }

	# The Field.
	n["eck_well"] = { "branch": [["ck_met_well & ck_almost", "ck_we_way"], ["ck_met_well", "ck_we_hub"], ["", "ck_we_1"]] }
	n["ck_we_1"] = { "who": "wellk", "set": ["ck_met_well", "j:ck_p_well", "j:ck_r_field"], "t": [
		"Shh. No, talk. It likes talking. I'm All Being Well. I keep the Field. That's to say, I sit here.",
		"Come round this side, where you won't block the sky. There. Do you see it? That's an Almost. We haven't had one get so far since Only Just."], "to": "ck_we_hub" }
	n["ck_we_hub"] = { "who": "wellk", "t": "Go and look, if you like. Only don't touch. Then come and tell me what you think. I've got nobody to ask, you see. I'm the one who's supposed to know.", "ch": [
		{ "t": "What's an Almost?", "if": "!ck_we_al", "set": ["ck_we_al"], "to": "ck_we_al" },
		{ "t": "Why can't anybody touch it?", "if": "!ck_we_to", "set": ["ck_we_to"], "to": "ck_we_to" },
		{ "t": "I'll take a look.", "to": "" }] }
	n["ck_we_al"] = { "who": "wellk", "t": "All of a person but the 'Oh'. The iron's come together, and the quartz. It hums at night. It wants one more strike, in the right place, and there it'd be. Or it doesn't come, and the rust does. I've sat with four hundred. I gave them all names. You aren't supposed to.", "to": "ck_we_hub" }
	n["ck_we_to"] = { "who": "wellk", "t": "Because then it would have been made. By somebody. And you'd have to look it in the face, and it would say, 'What did you want me for?' ...What would you say? I've thought, and thought. I haven't got anything.", "to": "ck_we_hub" }
	n["eck_almost"] = { "who": "sys", "set": ["ck_almost"], "t": "A heap of iron and crystal, about as big as a sleeping dog. When the lightning goes, you can see a shoulder in it. It's humming two notes, over and over, with a gap where the third ought to be. There's a hollow in the middle of it the size of your fist, and nothing in the hollow.", "to": "eck_almost2" }
	n["eck_almost2"] = { "who": "quill", "t": "Copper, Ambassador. It wants a piece of copper, just there, and the next strike would carry straight through. There's none on this plain; it was all used up long ago. I have some. I have rather a good piece. ...I thought that I had better say so to you, first.", "to": "" }
	n["eck_stones"] = { "who": "sys", "t": "Four hundred little heaps of rust, in rows. Each has a pebble on top of it. All the pebbles are different, and someone has chosen them very carefully.", "to": "" }

	n["ck_we_way"] = { "who": "wellk", "t": "You've seen it. The thick of the storm's coming round tonight, and it won't be over this Field again for nine years. It hasn't GOT nine years. ...You've both gone quiet. Tell me what you think. Please.", "ch": [
		{ "t": "Quill has the piece that it needs. We could put it in.", "to": "ck_wm_1" },
		{ "t": "Leave the copper on the ground, close by. See if it reaches.", "if": "ck_same | ck_meant", "to": "ck_wr_1" },
		{ "t": "Let it happen, or not. We'll sit with you.", "to": "ck_ww_1" },
		{ "t": "Give us a moment.", "to": "" }] }

	n["ck_wm_1"] = { "who": "wellk", "t": "Then it'd be the first. In all this time. The first one that was ever made. ...And when it asks me what for?", "ch": [
		{ "t": "Tell it, 'We didn't want you for anything. We wanted you.'", "set": ["clinker=made"], "to": "ck_om_1" },
		{ "t": "Let me think again.", "to": "ck_we_way" }] }
	n["ck_wr_1"] = { "who": "wellk", "t": "Near it? Not IN it? ...Things do lie about, in a field. That's only what a field's like. And then if it wanted it...", "to": "ck_wr_2" }
	n["ck_wr_2"] = { "who": "quill", "t": "It would be a little of each. I can recommend it. I am one.", "ch": [
		{ "t": "Put it down, Quill. Just there.", "set": ["clinker=reached"], "to": "ck_or_1" },
		{ "t": "Let me think again.", "to": "ck_we_way" }] }
	n["ck_ww_1"] = { "who": "wellk", "t": "Would you? All night? Nobody's ever... they come at the end, you know. To see. Nobody comes for the part before.", "ch": [
		{ "t": "We'll stay for all of it.", "set": ["clinker=waited"], "to": "ck_ow_1" },
		{ "t": "Let me think again.", "to": "ck_we_way" }] }

	# How it goes.
	n["ck_om_1"] = { "who": "sys", "bg": "clinker_field", "t": [
		"Quill opens the small door in its own side. It takes out a coil about the size of a plum, polished with eighty years of work, and hands it to you. You kneel down. You put it in the hollow, and it goes in as if it had been measured.",
		"Then everybody gets well back, and the storm comes round."], "to": "ck_om_2" }
	n["ck_om_2"] = { "who": "sys", "bg": "clinker_oh", "t": "It's a very ordinary stroke of lightning. It isn't even the biggest. There's a smell of hot pennies, and then a third note. And something about as large as a dog sits up in the middle of the Field, and looks at its hands.", "to": "ck_om_3" }
	n["ck_om_3"] = { "who": "newone", "bg": "clinker_oh", "t": "Oh.", "to": "ck_om_4" }
	n["ck_om_4"] = { "who": "wellk", "bg": "clinker_oh", "t": "Hello. Hello! We didn't want you for anything. We wanted YOU. There isn't a list. You can start wherever you like.", "to": "ck_om_5" }
	n["ck_om_5"] = { "who": "newone", "bg": "clinker_oh", "t": "...Can I start with that one? The shiny one? It feels like I know it.", "to": "ck_om_6" }
	n["ck_om_6"] = { "who": "quill", "bg": "clinker_oh", "t": "I... yes. How do you do? I'm Quill. I'm afraid that I've no idea what I am to you. Nobody's drawn it. Shall we see?", "to": "ck_end" }
	n["ck_or_1"] = { "who": "sys", "bg": "clinker_field", "t": [
		"Quill opens the small door in its own side and takes out a coil, about the size of a plum. It lays the coil down on the black ground: an arm's length from the heap, if it had an arm. Then it moves it back an inch, to be fair.",
		"The storm comes round. For an hour, nothing. All Being Well is holding your sleeve. Then, in the dark between two flashes, you hear something scrape."], "to": "ck_or_2" }
	n["ck_or_2"] = { "who": "sys", "bg": "clinker_oh", "t": "In the next flash the heap has a hand, and the hand has the copper. In the flash after that, the lightning finds it.", "to": "ck_or_3" }
	n["ck_or_3"] = { "who": "newone", "bg": "clinker_oh", "t": "Oh. ...I dropped something. No. I PICKED UP something. Was it anybody's?", "to": "ck_or_4" }
	n["ck_or_4"] = { "who": "quill", "bg": "clinker_oh", "t": "It was mine. I'd left it lying about. It's yours. You reached for it, and I happen to know how far that was. I measured it.", "to": "ck_end" }
	n["ck_ow_1"] = { "who": "sys", "bg": "clinker_field", "t": [
		"So you sit, the three of you, in the lightning. All Being Well tells you the names. All four hundred. Some of them are very funny. By the end, half of Clinker has come up in the dark, and is sitting there too, and listening.",
		"The storm goes over. It strikes the plain nine hundred times. It strikes to the left, and it strikes to the right. Towards morning the humming gets quiet, and then it stops."], "to": "ck_ow_2" }
	n["ck_ow_2"] = { "who": "onlyjust", "bg": "clinker_field", "t": "...What was this one called?", "to": "ck_ow_3" }
	n["ck_ow_3"] = { "who": "wellk", "bg": "clinker_field", "t": "Nearly Morning. ...I've never said one out loud before. Would you like to choose the pebble?", "to": "ck_ow_4" }
	n["ck_ow_4"] = { "who": "quill", "bg": "clinker_field", "t": "I still have the copper, Ambassador. I had the little door open all night. They never asked me for it. I'd like you to know that it's extremely heavy, for its size.", "to": "ck_end" }
	n["ck_o_left"] = { "who": "sys", "bg": "clinker_storm", "t": "You say goodbye on the plain. Luckily makes another short speech; it's over almost at once. Behind them, off to the right, a single light is sitting very still beside a small dark heap, and it doesn't look round. The storm is just beginning to turn.", "to": "ck_o_left2" }
	n["ck_o_left2"] = { "who": "quill", "t": "It was their Field, Ambassador. We did the correct thing. I should only like to know how it came out. I expect that I'll go on wanting to.", "to": "ck_end" }
	n["ck_end"] = { "branch": [["ck_pet==yes", "ck_end_w"], ["", "ck_end_n"]] }
	n["ck_end_n"] = { "who": "sys", "bg": "clinker_storm", "t": "The Wren lifts through the storm, leaning a little to the left. All across the plain, in the flashes, small lights are bobbing up and down. It isn't code. Quill has checked. They're only jumping.", "to": "!end:clinker" }
	n["ck_end_w"] = { "who": "sys", "bg": "clinker_storm", "t": "The Wren lifts through the storm, leaning a little to the left. All across the plain, in the flashes, they're holding up their hands: the way you showed them, with the fingers moving. They think that it's how puddles say good luck.", "to": "!end:clinker" }
	return n

static func ending(_w: String, s: Dictionary) -> Dictionary:
	var c: Array = []
	var o := str(s.get("clinker", "left"))
	var title: String = str({ "made": "Not for Anything", "reached": "An Arm's Length", "waited": "The Part Before", "left": "How It Came Out" }.get(o, "How It Came Out"))
	if o == "made":
		c.append(["sys", "They argued over whether it counted. It went on for a year. Then the child in question walked into the middle of the argument, sat down on Luckily's foot, and asked what everybody was cross about. The matter hasn't been raised since. It's called On Purpose. It chose that.", "clinker_oh"])
	elif o == "reached":
		c.append(["sys", "Nobody on Clinker can say if it was made, or if it happened. They've given up trying. The child has settled the question to its own satisfaction, and is called Got It. There's a new custom in the Field: people drop things there now. They're very careless. It's shocking what gets left about.", "clinker_oh"])
	elif o == "waited":
		c.append(["sys", "Nobody sits in the Field alone now. They take it in turns, and they bring the children. They still don't touch anything. But they know the names. There are four hundred and one, and Only Just can say them all, and does the voices.", "clinker_field"])
	else:
		c.append(["sys", "The storm turned in the night. There's no telling, from the lane, what it struck. A survey ship passed that way a year later, and reported lights on the plain, moving about in a ring. It couldn't say if they were dancing. It couldn't say that they were not.", "clinker_storm"])
	if s.get("ck_same", false):
		c.append(["sys", "Luckily has given up the short speech, and now has a long one. It's about warm water. Nobody quite believes it. 'And then,' it ends, 'it got up, and LEAKED, and said Oh.' They always want it again.", "clinker_storm"])
	var after := "I've been thinking about the drawing, Ambassador. There's a smudge on it, near the bottom, where somebody rubbed something out. I used to wonder what I'd been going to have. Lately I've been thinking that they simply left room."
	if o in ["made", "reached"]:
		after = "I run a little rough without that coil, Ambassador. There's a spare in the stores. I haven't fitted it. I find that I don't mind there being a gap, now that I know who's got it."
	c.append(["quill", after, "space_transit"])
	var lines := [
		"The Almost: " + str({ "made": "made, for no reason at all", "reached": "reached for it", "waited": "named, and not alone", "left": "you never heard" }.get(o, "you never heard")),
		"Clinker: no longer listed as uninhabited",
	]
	if s.get("ck_pet", "") == "yes":
		lines.append("The Ambassador: does a trick, and makes tea")
	return { "cards": c, "lines": lines, "head": "CLINKER", "title": title, "scene": "clinker_oh" if o in ["made", "reached"] else "clinker_field" }
