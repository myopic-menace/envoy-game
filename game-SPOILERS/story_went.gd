extends RefCounted

# The Went: travellers met at three ports, and one stop of their own.

const PLACES := ["went"]

static func missions() -> Dictionary:
	return {
		"wn_m": { "steps": ["wn_met_swept", "wn_tail", "wn_met_mended"], "done": "went_done", "title": "The String", "text": "'You may come. You need not.' Forty dark ships, nose to tail on one line. The next ship aft has a table in it, through the lower door, and an elder called Swept." },
	}

static func journal() -> Dictionary:
	return {
		"sp_went": { "cat": "Species", "world": "The String", "title": "The Went", "text": "Soft grey fur, feathered antennae, cloaks marked like closed wings. Starfaring, like us and the Varr, and like neither: they give no help, take none, and owe nobody. They greet you by holding out a hand and taking it back. Their name for themselves is a verb, in the past tense." },
		"wn_w": { "cat": "Worlds", "world": "The String", "title": "The String", "text": "Forty old ships on one cable, nose to tail, with no lamp showing. 'Nobody should have to wait up for us.' No heading that anyone will tell you. They have been on the way for longer than they have been counting." },
		"wn_p_knocked": { "cat": "People", "world": "The String", "title": "Knocked", "text": "A traveller of the Went, met in other people's ports with a jar on her shoulder and nothing to sell. Always there a little before you. Named, like all of them, for the first thing she ever did that nobody did for her." },
		"wn_p_swept": { "cat": "People", "world": "The String", "title": "Swept", "text": "The eldest of the Went, or the one who admits to it. Keeps the long table, which is laid badly on purpose, and a lamp that has never been lit." },
		"wn_p_mended": { "cat": "People", "world": "The String", "title": "Mended", "text": "Captain, engineer and gardener of the fortieth ship, the last on the line. Has mended everything aboard at least once, and one thing eleven times." },
		"wn_p_notyet": { "cat": "People", "world": "The String", "title": "Not Yet", "text": "A child of the fortieth ship. That isn't a name. It's what you are called among the Went until you have done something by yourself, and it is generally said with great hope." },
		"wn_r_swap": { "cat": "Records", "world": "The String", "title": "The swap", "text": "The Went don't carry anyone's burden, or let anyone carry theirs. They will, however, exchange. 'You carry mine, I'll carry yours. Then nobody's been helped. Two people have just been wrong about whose is whose.'" },
	}

static func hint(s: Dictionary) -> String:
	if not s.get("wn_met_swept", false):
		return "There is a long table in the next ship, through the lower door. Somebody very old is standing beside it, pretending not to have been expecting us."
	if not s.get("wn_tail", false):
		return "I would ask the elder about the table, Ambassador. There is a place laid at it that nobody has looked at, and they have all taken care that I should notice."
	if not s.get("wn_met_mended", false):
		return "The last ship on the line. Through the lower door from the table, and then a long way aft."
	if s.get("wn_swap", false):
		return "They won't be helped. They will exchange. We have a water problem of our own, small but quite real, and I should be proud to see it used."
	return "She has said no, or she will. The child knows a game about carrying things. I'd ask the child."

static func nodes() -> Dictionary:
	var n := { }

	# Knocked, in other people's ports. What she says depends on how many times
	# you have met, not on where, so the ports can be visited in any order.
	n["ewn_cs"] = { "branch": [["wn_cs", "wn_kn_bye"], ["wn_two", "wn_cs_c"], ["wn_met", "wn_cs_b"], ["", "wn_cs_a"]] }
	n["ewn_mx"] = { "branch": [["wn_mx", "wn_kn_bye"], ["wn_two", "wn_mx_c"], ["wn_met", "wn_mx_b"], ["", "wn_mx_a"]] }
	n["ewn_mr"] = { "branch": [["wn_mr", "wn_kn_bye"], ["wn_two", "wn_mr_c"], ["wn_met", "wn_mr_b"], ["", "wn_mr_a"]] }
	n["wn_cs_a"] = { "who": "sys", "set": ["wn_cs"], "t": "A stranger is reading the station's notices, all of them, in order. Soft dusk-coloured fur, two feathered antennae, a cloak marked like a folded wing. A clay jar on one shoulder. Everyone is walking round them, and nobody could say why.", "to": "wn_kn_1" }
	n["wn_mx_a"] = { "who": "sys", "set": ["wn_mx"], "t": "One visitor to the Exchange isn't looking at the prices. Soft dusk-coloured fur, two feathered antennae, a cloak marked like a folded wing, a clay jar on one shoulder. Three clerks are watching from a doorway, in some distress.", "to": "wn_kn_1" }
	n["wn_mr_a"] = { "who": "sys", "set": ["wn_mr"], "t": "Somebody is rinsing one bowl, with great care, out of their own water jar. Soft dusk-coloured fur, two feathered antennae, a cloak marked like a folded wing. Otti has offered a cloth. They have thanked it, and brought their own.", "to": "wn_kn_1" }
	n["wn_kn_1"] = { "who": "sys", "t": "They hold out a hand to you, palm up. You reach for it. It is withdrawn: not rudely, but quite completely. It seems to have been the whole of the greeting.", "ch": [
		{ "t": "Hold out your own hand, and take it back.", "set": ["wn_greet"], "to": "wn_kn_2a" },
		{ "t": "Hello. Can I help you with that jar?", "to": "wn_kn_2b" }] }
	n["wn_kn_2a"] = { "who": "knocked", "set": ["wn_met", "j:sp_went", "j:wn_p_knocked"], "t": "Oh, that was well done. Most people chase it.", "to": "wn_kn_3" }
	n["wn_kn_2b"] = { "who": "knocked", "set": ["wn_met", "j:sp_went", "j:wn_p_knocked"], "t": "No. ...You meant that kindly. I've looked at it, and I'm putting it down again. There.", "to": "wn_kn_3" }
	n["wn_kn_3"] = { "who": "quill", "t": "I know the language a little, Ambassador. Nobody has ever stayed to teach me more. Their word for themselves is a verb, in the past tense. The nearest I can do is 'the Went'.", "to": "wn_kn_hub" }
	n["wn_kn_hub"] = { "who": "knocked", "t": "Ask, if you like. I may not answer. Don't take it to heart.", "ch": [
		{ "t": "What's your name?", "if": "!wn_k_name", "set": ["wn_k_name"], "to": "wn_kn_name" },
		{ "t": "Where are you from?", "if": "!wn_k_from", "set": ["wn_k_from"], "to": "wn_kn_from" },
		{ "t": "What's in the jar?", "if": "!wn_k_jar", "set": ["wn_k_jar"], "to": "wn_kn_jar" },
		{ "t": "What do you make of this place?", "to": "wn_kn_here" },
		{ "t": "Good travels.", "to": "wn_kn_end" }] }
	n["wn_kn_name"] = { "who": "knocked", "t": "Knocked. We're called for the first thing we did that nobody did for us. There was a door, and I was small, and somebody was about to open it for me. It was a cupboard, as it turned out. I kept the name.", "to": "wn_kn_hub" }
	n["wn_kn_from"] = { "who": "knocked", "t": "The String. Forty ships on one line, nose to tail. You won't have seen us. We don't put lamps out. Nobody should have to wait up for us.", "to": "wn_kn_hub" }
	n["wn_kn_jar"] = { "who": "knocked", "t": "Water. Mine. ...You're about to offer to hold it. Everyone does. No, thank you. I know what it weighs. That's what it's for.", "to": "wn_kn_hub" }
	n["wn_kn_here"] = { "branch": [["loc==concord", "wn_kn_h_cs"], ["loc==exchange", "wn_kn_h_mx"], ["", "wn_kn_h_mr"]] }
	n["wn_kn_h_cs"] = { "who": "knocked", "t": "Very kind. Nine people have asked if I'm all right. There's a notice about it: 'If you need anything, ask.' I've read it four times. I keep looking for the part where one is allowed not to.", "to": "wn_kn_hub" }
	n["wn_kn_h_mx"] = { "who": "knocked", "t": "Very handsome. I bought a button and paid for it. Then I went to leave, and they were so upset. Nobody had told them you could just stop.", "to": "wn_kn_hub" }
	n["wn_kn_h_mr"] = { "who": "knocked", "t": "The cook says I must eat now and mend something tomorrow. I said I'd rather mend first. We've been arguing for an hour. I like it here very much.", "to": "wn_kn_hub" }
	n["wn_kn_end"] = { "who": "knocked", "t": "They were. They will be. That's the good of them.", "to": "" }
	n["wn_kn_bye"] = { "branch": [["wn_invited", "wn_kn_bye2"], ["", "wn_kn_hub"]] }
	n["wn_kn_bye2"] = { "who": "knocked", "t": "I've said it once. If I said it twice it would be persuading.", "to": "" }

	n["wn_cs_b"] = { "who": "sys", "set": ["wn_cs"], "t": "Knocked, on Concord Station, reading the notices. Two pots of basil have been moved out of the way of her jar. She has moved them both back.", "to": "wn_kn_b" }
	n["wn_mx_b"] = { "who": "sys", "set": ["wn_mx"], "t": "Knocked, at the Exchange, with her jar on her shoulder. A clerk is following at a careful distance with a chair, in case. She has not once looked at it.", "to": "wn_kn_b" }
	n["wn_mr_b"] = { "who": "sys", "set": ["wn_mr"], "t": "Knocked, at Mags' Rest, washing one bowl. Flea is watching with enormous interest, and holding the towel, and has been told she may not use it.", "to": "wn_kn_b" }
	n["wn_kn_b"] = { "who": "knocked", "set": ["wn_two"], "t": [
		"You. You got here after me, and you didn't hurry. I was pleased.",
		"I'll tell you a thing that puzzles your people. Yesterday a porter and I each had a load, and each of us was going the other one's way. So he took mine and I took his."], "ch": [
		{ "t": "I thought you didn't take help.", "to": "wn_kn_b2" },
		{ "t": "That sounds sensible.", "to": "wn_kn_b2" }] }
	n["wn_kn_b2"] = { "who": "knocked", "set": ["wn_swap", "j:wn_r_swap"], "t": "It wasn't help. It was a swap. You carry mine, I carry yours. Nobody's been helped. Two people have just been wrong about whose is whose.", "to": "wn_kn_hub" }

	n["wn_cs_c"] = { "who": "sys", "set": ["wn_cs"], "t": "Knocked, on Concord Station, sitting on her own folded cloak beside a perfectly good bench.", "to": "wn_kn_c" }
	n["wn_mx_c"] = { "who": "sys", "set": ["wn_mx"], "t": "Knocked, at the Exchange. They have put a small rope round the place where she stands. It isn't clear which side of it is on display.", "to": "wn_kn_c" }
	n["wn_mr_c"] = { "who": "sys", "set": ["wn_mr"], "t": "Knocked, at Mags' Rest, washing one bowl. There is a hook on Otti's stall now with a second cloth on it. A label, in Otti's hand: 'HERS.'", "to": "wn_kn_c" }
	n["wn_kn_c"] = { "who": "knocked", "set": ["wn_invited"], "t": [
		"Three doors, and you at every one. I've been counting whether you'd hold them open for me. You looked as if you wanted to. You didn't.",
		"There's a line of ships, out between the lanes. You may come. You need not. I shan't say it again; that would be persuading."], "to": "" }

	# The String.
	n["wn_go"] = { "who": "quill", "t": "Something on the long-range set, Ambassador. It isn't a call. It has only stopped being quiet. 'You may come. You need not.' Four days, to a place on the chart where there isn't anything. Couriers talk about dark ships out there. I had always put it down to the hour.", "ch": [
		{ "t": "Set the course.", "to": "wn_go2" },
		{ "t": "Let me think.", "to": "" }] }
	n["wn_go2"] = { "who": "sys", "bg": "string", "set": ["loc=went", "j:wn_w", "j:sp_went", "m:wn_m"], "t": [
		"Nothing. And then not nothing: forty ships, nose to tail on one long cable, and not a lamp lit on any of them. You only see them by the stars they cover.",
		"The first ship puts out a mooring line. Quill reaches for it. It draws back an arm's length, and waits. Quill puts ours out, and draws it back the same. A pause. Then the line comes over."], "to": "wn_go3" }
	n["wn_go3"] = { "who": "quill", "t": [
		"One small thing of our own, while I remember it. The feed valve on our water tank has begun to stick. It wants a day at a good bench, and we haven't a good bench. It's a nuisance and not an emergency.",
		"I mention it because the fortieth ship, right at the back, has ice down one side of her. I'd say that was the other way about."], "to": "" }
	n["wn_hatch"] = { "who": "sys", "t": "The boarding hatch. Through it: warm wood, wool, and clay after rain. Nobody is waiting to meet you, and you have the feeling they are all being careful to be elsewhere.", "ch": [
		{ "t": "Step across.", "to": "!warp:went_lead,12,6.8,d" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["wn_starmap"] = { "who": "sys", "t": "The String isn't on the star map. Quill has drawn a line, very lightly, and written beside it: 'Asked not to be put here. Have noted that we were asked.'", "to": "" }
	n["wn_comms"] = { "who": "sys", "t": "The long-range set. Forty ships within a stone's throw, and not one word between them. They aren't unfriendly. They are each being careful not to interrupt.", "to": "" }
	n["wn_qs"] = { "who": "quill", "t": "Ambassador. A child asked whether I had been made or had happened. I said the first, and they said they were sorry. What do you need?", "ch": [
		{ "t": "Where should I look next?", "to": "_hint" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["wn_helm"] = { "branch": [["wn_met_mended", "wn_helm_b"], ["", "wn_helm_a"]] }
	n["wn_helm_a"] = { "who": "quill", "t": "We need not have come, Ambassador. They said so. But having come, I think it would be odd to leave before anybody has had the chance to be difficult with us.", "to": "" }
	n["wn_helm_b"] = { "who": "quill", "t": "We could cast off. She has told us no, or she is about to, and there's nothing in the book about what to do with a no except hear it.", "ch": [
		{ "t": "Cast off. It's hers to carry.", "set": ["went=left"], "to": "wn_o_left" },
		{ "t": "Not yet.", "to": "" }] }

	# The lead ship.
	n["ewn_knocked"] = { "branch": [["wn_met_mended & !wn_met", "wn_kl_late"], ["wn_met_mended", "wn_kl_c"], ["wn_kl", "wn_kl_b"], ["wn_met", "wn_kl_1"], ["", "wn_kl_new"]] }
	n["wn_kl_1"] = { "who": "knocked", "set": ["wn_kl"], "t": [
		"You came. You needn't have. Good. This is the lead ship; it's only the lead because it's in front.",
		"Go down the line if you like. The next one has the table in it. There's an old man there who'll pretend he wasn't expecting you. He's been pretending since breakfast."], "to": "" }
	n["wn_kl_new"] = { "who": "sys", "set": ["wn_met", "wn_kl", "j:wn_p_knocked"], "t": "Somebody with soft dusk-coloured fur holds out a hand to you, palm up. As you reach for it, it is withdrawn. It seems to have been the whole of the greeting.", "to": "wn_kl_new2" }
	n["wn_kl_new2"] = { "who": "knocked", "t": [
		"I'm Knocked. That's the first thing I did that nobody did for me. We all have one. We had heard there was an ambassador who sometimes waits to be asked. I said I'd believe it when I saw it.",
		"The table's in the next ship, through the lower door. There's an old man there who'll pretend he wasn't expecting you."], "to": "" }
	n["wn_kl_b"] = { "who": "knocked", "t": "I'm not going to ask how you're getting on. I'm going to stand here, and you may tell me, or not.", "to": "" }
	n["wn_kl_late"] = { "who": "sys", "set": ["wn_met", "wn_kl", "j:wn_p_knocked"], "t": "Somebody with soft dusk-coloured fur holds out a hand to you, palm up. As you reach for it, it is withdrawn. It seems to have been the whole of the greeting.", "to": "wn_kl_late2" }
	n["wn_kl_late2"] = { "who": "knocked", "t": "I'm Knocked. That's the first thing I did that nobody did for me. We all have one. You went straight by me, before. I thought that was very good manners.", "to": "wn_kl_c" }
	n["wn_kl_c"] = { "who": "knocked", "t": "So you've been to the last ship. ...I'm not asking what you saw. I'd have to know, then. We've all been so careful not to know. It's been eleven days, and it's getting very hard work.", "to": "" }
	n["ewn_notyet"] = { "branch": [["wn_met_ny", "wn_ny_hub"], ["", "wn_ny_1"]] }
	n["wn_ny_1"] = { "who": "notyet", "set": ["wn_met_ny", "j:wn_p_notyet"], "t": "I'm Not Yet. It isn't my NAME. It's what you get called until you've done a thing by yourself. I've nearly done lots. People keep seeing me start.", "to": "wn_ny_hub" }
	n["wn_ny_hub"] = { "who": "notyet", "t": "Do you want to play the carrying game?", "ch": [
		{ "t": "How does it go?", "to": "wn_ny_game" },
		{ "t": "What do they teach you here?", "to": "wn_ny_school" },
		{ "t": "Later.", "to": "" }] }
	n["wn_ny_game"] = { "who": "notyet", "set": ["wn_swap", "j:wn_r_swap"], "t": "You've got a heavy thing and I've got a heavy thing. You carry mine. I carry yours. So nobody HELPED. That's the whole game. Grown-ups play it for hours and pretend it's work.", "to": "wn_ny_hub" }
	n["wn_ny_school"] = { "who": "notyet", "t": "Knots, and patches, and counting. One, two, three, up to nine, and the one you find yourself. I haven't found it. I looked under the bunks.", "to": "wn_ny_hub" }
	n["ewn_jars"] = { "who": "sys", "t": "Forty water jars belong on this shelf, one from every ship, all made by hand and none of them straight. Each has a thumbprint pressed under the rim. You count thirty-nine. Somebody has spread them out, so that the gap won't show.", "set": ["wn_gap"], "to": "" }
	n["ewn_pegs"] = { "who": "quill", "t": "Name pegs, Ambassador. 'Climbed.' 'Asked.' 'Dropped It And Told Someone.' 'Swam.' I'm not certain how that last was managed on a ship. There is one bare peg at the end. It has been dusted, and it is hung rather low.", "to": "" }
	n["ewn_cloak"] = { "who": "sys", "t": "A cloak on a rail, marked with two great painted eyes. The stitches are uneven all the way down one side, and neater down the other. Whoever made it learned as they went, and left the learning in.", "to": "" }
	n["ewn_cable"] = { "who": "sys", "t": "Spare cable. Every strand is a different colour: a little of each ship, laid in together. Halfway along, a joint has been made and made again. Beside it, scratched in the deck: 'STILL MINE. DO NOT.'", "to": "" }
	n["ewn_trunks"] = { "who": "sys", "t": "Three trunks. Each has a carrying-handle on one end only.", "to": "" }

	# The table.
	n["ewn_swept"] = { "branch": [["wn_met_mended", "wn_sw_c"], ["wn_met_swept", "wn_sw_hub"], ["", "wn_sw_1"]] }
	n["wn_sw_1"] = { "who": "swept", "set": ["wn_met_swept", "j:wn_p_swept"], "t": [
		"Ah. A visitor. I had no idea. I'm Swept. Yes, a floor. It was a very large floor, and I was a very small boy, and they let me do it all.",
		"Sit or don't. There's a place there and it isn't necessarily yours. If you want water, you'll have brought some."], "to": "wn_sw_hub" }
	n["wn_sw_hub"] = { "who": "swept", "t": "Well?", "ch": [
		{ "t": "Your table's laid a bit crooked.", "if": "!wn_s_table", "set": ["wn_s_table"], "to": "wn_sw_table" },
		{ "t": "Where did your people come from?", "if": "wn_s_table & !wn_s_from", "set": ["wn_s_from"], "to": "wn_sw_from" },
		{ "t": "Does it work? Nobody helping anybody?", "if": "!wn_s_work", "set": ["wn_s_work"], "to": "wn_sw_work" },
		{ "t": "There's a place nobody's looking at.", "if": "!wn_tail", "to": "wn_sw_place" },
		{ "t": "I'll look around.", "to": "" }] }
	n["wn_sw_table"] = { "who": "swept", "t": [
		"I should hope so. That's how it goes. Cups the wrong way up, one spoon too many. Somebody laid it that way once, the first time any of us ever laid one, and it was dreadful, and it was OURS.",
		"We've kept it exactly. I've known captains lie awake for fear they'd put a fork straight."], "to": "wn_sw_hub" }
	n["wn_sw_from"] = { "who": "swept", "t": "From. Out of. Away. It's in the name; I can't put it plainer. It was a good place. There was nothing whatever the matter with it. You'd be surprised how long it takes to leave one of those.", "to": "wn_sw_from2" }
	n["wn_sw_from2"] = { "who": "quill", "t": "He looked at the lamp when he said that, Ambassador, and then he looked at me. I have been looked at in many ways. I don't think I've been forgiven before.", "to": "wn_sw_hub" }
	n["wn_sw_work"] = { "who": "swept", "t": "It's quiet. Your lot come to the door with your arms full. The blue-and-gold lot come with a bill. We come with our own cup. I've always thought ours was the best manners. ...I've thought so a little less, this last week or two.", "to": "wn_sw_hub" }
	n["wn_sw_place"] = { "who": "swept", "set": ["wn_tail"], "t": [
		"Is there? How observant. I couldn't possibly have mentioned it.",
		"The fortieth ship hasn't been up to the table for eleven days. Everyone has noticed. To say so would be to say she can't manage, and that's the worst thing one of us can say to another.",
		"But you're a foreigner. You've no manners at all. You might go wandering off down the line, all the way to the back, and nobody could blame you. The lower door sticks. I'm only remarking on it."], "to": "" }
	n["wn_sw_c"] = { "who": "swept", "t": "Don't tell me. ...Is the child eating? No. Don't tell me. ...You might nod.", "ch": [
		{ "t": "Nod.", "to": "wn_sw_nod" },
		{ "t": "Say nothing.", "to": "wn_sw_nod2" }] }
	n["wn_sw_nod"] = { "who": "swept", "t": "What a peculiar habit you people have with your heads. It means nothing to me. Thank you.", "to": "" }
	n["wn_sw_nod2"] = { "who": "swept", "t": "No. Quite right. You're learning manners, and I could wish you'd picked another day for it.", "to": "" }
	n["ewn_table"] = { "who": "sys", "t": "Bowls, cups and spoons for eighteen, and nothing is straight. Half the cups are upside down. There is one spoon too many. Then you notice that it is wrong in exactly the same way at every place.", "to": "" }
	n["ewn_lamp"] = { "who": "sys", "t": "One lamp, very old and very fine, on a shelf in front of the window. It has never been lit. The wick is new; someone changes it. A card beside it, in several hands: 'For us, or for them?' and under that, 'Discuss.' and under that, 'AGAIN?'", "to": "" }
	n["ewn_garden"] = { "who": "sys", "t": "A hanging, older than the ship. Rings inside rings, and a dark place in the middle. It might be an eye, or a pond, or a garden seen from a hill. The edge has been let down four times, as you do with a child's coat.", "to": "ewn_garden2" }
	n["ewn_garden2"] = { "branch": [["tessera_done", "ewn_garden_tz"], ["", ""]] }
	n["ewn_garden_tz"] = { "who": "quill", "t": "We have stood in the middle of that, Ambassador. I don't think they know that we have. I think that they are wondering how to ask whether we wiped our feet.", "to": "" }
	n["ewn_stove"] = { "who": "sys", "t": "A stove with one great pot on it. Eighteen small wooden scoops hang alongside. Everybody puts in their own, and everybody takes out exactly what they put in. It must be the most honest soup in the sky.", "to": "" }
	n["ewn_aft_shut"] = { "who": "sys", "t": "The way down the line: thirty-eight more ships before the last. You've been asked aboard as far as the table. It would be polite to speak to somebody at the table first.", "to": "" }

	# The last ship.
	n["ewn_mended"] = { "branch": [["wn_met_mended", "wn_me_hub"], ["", "wn_me_1"]] }
	n["wn_me_1"] = { "who": "mended", "set": ["wn_met_mended", "j:wn_p_mended"], "t": [
		"Mind the bucket. No. Don't MOVE the bucket. Mind it.",
		"I'm Mended. This is the last ship, and it's cold, and I've work to do. If the old man sent you, then he didn't, and you can tell him I said so."], "to": "wn_me_hub" }
	n["wn_me_hub"] = { "who": "mended", "t": "What?", "ch": [
		{ "t": "What's wrong with the tank?", "if": "!wn_m_tank", "set": ["wn_m_tank"], "to": "wn_me_tank" },
		{ "t": "Do the others know?", "if": "wn_m_tank & !wn_m_know", "set": ["wn_m_know"], "to": "wn_me_know" },
		{ "t": "Let me help.", "if": "!wn_no", "set": ["wn_no"], "to": "wn_me_no" },
		{ "t": "Our feed valve sticks. Do mine; I'll do yours.", "if": "wn_swap & wn_m_tank", "to": "wn_me_swap" },
		{ "t": "All right. May I just sit here a while?", "if": "wn_no", "to": "wn_me_sit" },
		{ "t": "I'll leave you to it.", "to": "" }] }
	n["wn_me_tank"] = { "who": "mended", "t": "Cracked. The frost gets in at the hull, outside, three places, and the tank splits along the same line. I've mended it eleven times. It wants plating from the outside. A plate wants holding while it's bolted. I've two hands, and so has the plate.", "to": "wn_me_hub" }
	n["wn_me_know"] = { "who": "mended", "t": "They've been very loud about not knowing. Somebody left a jar outside my door on the third night. I put it back outside theirs. I hope I got the right door. It was that or start guessing who pities me.", "to": "wn_me_hub" }
	n["wn_me_no"] = { "who": "mended", "t": "No.", "to": "wn_me_no2" }
	n["wn_me_no2"] = { "who": "sys", "t": "It isn't an angry no. She has simply shut it, the way you'd shut a door in winter. Behind her Not Yet is holding a bucket very straight, and looking at you, and trying not to be seen to.", "to": "wn_me_hub" }
	n["ewn_notyet2"] = { "branch": [["!wn_met_ny", "wn_ny_1"], ["wn_ny_t", "wn_ny_hub2"], ["", "wn_ny_t1"]] }
	n["wn_ny_t1"] = { "who": "notyet", "set": ["wn_ny_t"], "t": "I hold the buckets. It isn't doing something by myself, because she tells me when. I did ask to go out and hold the plate. She said 'not yet'. And then she said she didn't mean it like that.", "to": "wn_ny_hub2" }
	n["wn_ny_hub2"] = { "who": "notyet", "t": "We've got six days of water. I'm not supposed to know. I counted it. Well, I counted to nine and then I thought about it.", "ch": [
		{ "t": "Tell me about the carrying game.", "to": "wn_ny_game2" },
		{ "t": "You hold that bucket very well.", "to": "wn_ny_well" },
		{ "t": "Hang on in there.", "to": "" }] }
	n["wn_ny_game2"] = { "who": "notyet", "set": ["wn_swap", "j:wn_r_swap"], "t": "You've got a heavy thing and I've got a heavy thing. You carry mine and I carry yours. So nobody HELPED. ...Have you got a heavy thing?", "to": "" }
	n["wn_ny_well"] = { "who": "notyet", "t": "I know. It's my main thing at the moment.", "to": "" }
	n["ewn_tank"] = { "who": "sys", "t": "The water tank. Eleven patches along one seam, each neater than the one before. The twelfth crack goes straight through the best of them. It drips into three buckets, in turn, and somebody has tuned the buckets.", "to": "" }
	n["ewn_bench"] = { "who": "sys", "t": "A very good bench. Every tool is worn to the shape of the same hand. In the vice, three hull plates, cut and drilled and ready. They have been ready for a while.", "to": "" }
	n["ewn_lock"] = { "branch": [["wn_no", "wn_lk_2"], ["", "wn_lk_1"]] }
	n["wn_lk_1"] = { "who": "sys", "t": "A hatch in the deck, down to the outside. The frost has drawn ferns all round the rim. Three hull plates' worth of trouble is just the other side of it.", "to": "" }
	n["wn_lk_2"] = { "who": "sys", "t": "The hatch to the outside. She sleeps, presumably. The plates are cut. Your suit is by the door. You could have it done before anybody woke, and nobody would need to say a word about it.", "ch": [
		{ "t": "Wait for the night watch. Go out and do it.", "set": ["wn_plan=secret"], "to": "wn_lk_out" },
		{ "t": "She said no.", "to": "" }] }
	n["wn_lk_out"] = { "who": "sys", "t": "It is quite dark, and extremely cold. You have three plates on a strap, and a bolt-driver that belongs to somebody else.", "ch": [
		{ "t": "Go out and plate the hull.", "to": "!mini:walk>wn_done" },
		{ "t": "Take it slowly, with Quill talking you round.", "to": "wn_skip" },
		{ "t": "Go back to bed.", "set": ["wn_plan=none"], "to": "" }] }
	n["wn_me_swap"] = { "who": "mended", "set": ["wn_plan=swap"], "t": [
		"...What sort of sticks?",
		"No. Don't be clever. I know what you're doing. ...It really sticks? It's really a nuisance? You're not just SAYING it's a nuisance?"], "to": "wn_me_swap2" }
	n["wn_me_swap2"] = { "who": "quill", "t": "Madam, it knocks at three in the morning. I have written it a letter.", "to": "wn_me_swap3" }
	n["wn_me_swap3"] = { "who": "mended", "t": "Hah. Then yours is worse than mine. Mine's only killing me. Give me the valve. You take the plates. And there's your water wants carrying down to my bench, to test it. That's the whole length of the line. Forty ships. Who's going to...", "to": "wn_me_swap4" }
	n["wn_me_swap4"] = { "who": "notyet", "t": "I've put the bucket down.", "to": "wn_me_out" }
	n["wn_me_sit"] = { "who": "sys", "set": ["wn_plan=asked"], "t": [
		"You sit on a stool. You don't say anything. You don't look at the tank. She works, and the buckets drip, each on its own note. It is perhaps the hardest hour of the whole posting.",
		"The driver slips. She catches the plate against her knee. She stands there with it, and shuts her eyes."], "to": "wn_me_sit2" }
	n["wn_me_sit2"] = { "who": "mended", "t": [
		"I'm going to say something. I'm not saying it to you. I'm saying it out loud, in a room, and you may happen to be in it.",
		"A plate wants three hands. ...I would like somebody to hold the plate. Please. There. Nobody in this family has said that word since before we were counting, and the roof is still on."], "to": "wn_me_out" }
	n["wn_me_out"] = { "who": "sys", "t": "Three plates, a strap, a driver with somebody else's grip worn into it. The hatch lets you out into the dark under the last ship of the line.", "ch": [
		{ "t": "Go out and plate the hull.", "to": "!mini:walk>wn_done" },
		{ "t": "Take it slowly, with Quill talking you round.", "to": "wn_skip" },
		{ "t": "Give me a moment.", "to": "" }] }
	n["wn_skip"] = { "who": "sys", "t": "'Left hand,' says Quill in your ear. 'The other left hand. Now the bolt. Now breathe, if you would; I can hear you not doing it.' Three plates. It takes two hours, and your fingers never quite get warm. But they hold.", "to": "wn_done" }
	n["wn_done"] = { "branch": [["wn_plan==secret", "wn_o_secret"], ["wn_plan==swap", "wn_o_swap"], ["wn_plan==asked", "wn_o_asked"], ["", ""]] }

	# How it ends.
	n["wn_o_swap"] = { "who": "sys", "set": ["went=swap"], "t": 		"When you come in, there's a very small person at the far end of the passage with your water flask in both arms. It is as big as they are. They have come forty ships. In every doorway, somebody is standing with their hands behind their back, looking at the ceiling, not helping as hard as they can.", "to": "wn_o_swap1b" }
	n["wn_o_swap1b"] = { "who": "sys", "bg": "swap", "t": "They set it down on the bench: your steel beside their clay, exactly level. They have spilled about a cupful. They look straight ahead, and breathe through their nose.", "to": "wn_o_swap2" }
	n["wn_o_swap2"] = { "who": "mended", "bg": "swap", "t": "Who did that?", "to": "wn_o_swap3" }
	n["wn_o_swap3"] = { "who": "notyet", "bg": "swap", "t": "I did. I carried it.", "to": "wn_o_swap4" }
	n["wn_o_swap4"] = { "who": "mended", "bg": "swap", "t": "Yes. You did, didn't you. ...Well, then. Hello, Carried.", "to": "wn_o_swap5" }
	n["wn_o_swap5"] = { "who": "sys", "bg": "swap", "t": "Your valve comes back wrapped in cloth, and it has never moved so sweetly. Forty jars stand on the shelf in the lead ship. The peg at the low end has a name on it. Nobody thanks you, and you don't thank them. It's the best manners you have ever had.", "to": "wn_msg" }
	n["wn_o_asked"] = { "who": "sys", "set": ["went=asked"], "t": [
		"You hold, and she bolts. Three plates. She doesn't speak until the last one's home, and then she says, 'Well, that was horrible,' and laughs until her visor fogs.",
		"By the time you've got your helmet off it has gone the whole length of the line. She ASKED. People come down in twos and threes. They don't say why. After a while a man from the nineteenth ship clears his throat."], "to": "wn_o_asked2" }
	n["wn_o_asked2"] = { "who": "sys", "t": "'I don't suppose,' he says to the wall, 'that anybody knows anything about stoves.' There is a dreadful silence. Then four people start talking at once. Not Yet slips out to the lead ship, climbs on a trunk, and moves the pegs up without being told. 'I made room,' they say, when asked. So that's who they are: Made Room.", "to": "wn_msg" }
	n["wn_o_secret"] = { "who": "sys", "set": ["went=secret"], "t": [
		"Three plates. You're in your bunk before the watch changes. In the morning there is no drip.",
		"There is also no String. The line that held the Wren has been cut, very neatly, and coiled, and hung on your own hook. Next to it stands one jar of water, full to the brim. It is exactly what a night's work would cost."], "to": "wn_o_secret2" }
	n["wn_o_secret2"] = { "who": "quill", "t": "They will be warm, Ambassador. They'll have water. I keep coming back to that. And I keep coming back to the fact that she said no to your face, and you went round it by the hatch.", "to": "wn_o_secret3" }
	n["wn_o_secret3"] = { "who": "sys", "t": "Under the jar is a scrap of paper in a child's hand. 'I SAW YOU. I didnt tell. That was the first thing I did by myself. So Im called Kept It now. I dont know if I like it.'", "to": "wn_end" }
	n["wn_o_left"] = { "who": "sys", "t": [
		"You go back up the line, all forty ships of it, and say that you're going. Nobody asks why. In every doorway somebody holds out a hand, and draws it back.",
		"At the table, Swept has turned one cup the right way up. When he sees you looking, he turns it over again."], "to": "wn_msg" }

	n["wn_msg"] = { "branch": [["tessera_done & tz_out==rest", "wn_ms_rest"], ["tessera_done", "wn_ms_been"], ["", "wn_ms_1"]] }
	n["wn_ms_1"] = { "who": "swept", "set": ["wn_word"], "t": [
		"You get about. You'll go to places we wouldn't. So. If you should ever come on a house. A very TIDY house.",
		"Don't tell it where we are. I mean that. It would only come. But you might say we carry our own water. It would want to know. It would never ask."], "to": "wn_end" }
	n["wn_ms_been"] = { "who": "swept", "t": "You've been to the house. Don't look like that. Something has polished your boots, and got right into the welts. I'd know it anywhere, and I've never seen it in my life. ...No, don't tell me. Tell me one thing. Is the table still laid?", "ch": [
		{ "t": "Every evening.", "to": "wn_ms_b2" },
		{ "t": "Yes. It's perfect.", "to": "wn_ms_b2" }] }
	n["wn_ms_b2"] = { "who": "swept", "set": ["wn_lit"], "t": "It would be. Oh, dear. It would be. ...Somebody help me with this lamp. Yes. I did say 'help'. I'm very old, and I'll say what I like.", "to": "wn_end" }
	n["wn_ms_rest"] = { "who": "swept", "t": "You've been to the house. Something has polished your boots, and got right into the welts. ...Is it still waiting up?", "ch": [
		{ "t": "No. It asked if it could stop. It has.", "to": "wn_ms_r2" }] }
	n["wn_ms_r2"] = { "who": "swept", "set": ["wn_lit"], "t": "It asked? It ASKED. Well. ...Well. Then they did learn it. Both lots of us. Somebody help me with this lamp. Yes, I said 'help'. I'm very old, and I'll say what I like.", "to": "wn_end" }
	n["wn_end"] = { "who": "sys", "t": "The Wren falls away from the line, or the line from the Wren. You try to see where it ends. Then you're only looking at stars.", "to": "!end:went" }
	return n

static func ending(_w: String, s: Dictionary) -> Dictionary:
	var c: Array = []
	var o := str(s.get("went", "left"))
	var title: String = str({ "swap": "Carried", "asked": "A Plate Wants Three Hands", "secret": "Exact Payment", "left": "It Was Hers to Carry" }.get(o, "It Was Hers to Carry"))
	if o == "swap":
		c.append(["sys", "Forty ships, nose to tail. On the last of them, someone who has a name now is teaching the carrying game to someone who doesn't yet. The feed valve on the Wren has not knocked since. Quill says that it misses the correspondence.", "swap"])
	elif o == "asked":
		c.append(["sys", "It isn't quick. For weeks they ask for things as if it hurt: a spanner, an opinion, the salt. Then one evening somebody asks for a song. Some of the oldest say it will be the end of the Went. Some of them say so while holding a ladder.", "string"])
	elif o == "secret":
		c.append(["sys", "The fortieth ship is warm. The plates hold. On the String they still give their word that no stranger ever did a thing for them; and one child, whenever it is said, looks at the floor. They changed their heading that same night. It isn't known to what.", "string"])
	else:
		c.append(["sys", "On the sixth day she sent the child out to hold the plate. It took them nineteen hours. The tank is sound. They lost the garden, and the tips of two of her fingers. Not Yet is called Held. You had this by courier, months later, unsigned.", "string"])
	if s.get("wn_lit", false):
		c.append(["sys", "Late in the year, one ship goes by above a world with gardens in rings. It doesn't land. It doesn't call. But it has a lamp in one window, not bright enough to be found by. Only bright enough to say that somebody is up, and well, and need not be waited for.", "lamp_passing"])
	if o != "secret":
		c.append(["quill", "There is a spoon in our galley that isn't ours, Ambassador. I asked by radio whether we should send it back. They said it was not a gift. They said that there is always one too many.", "space_transit"])
	else:
		c.append(["quill", "I have logged it as a repair. I tried to log it as a kindness, and I tried to log it as a trespass. The form has one box.", "space_transit"])
	var lines := [
		"The last ship: " + str({ "swap": "mended, for a mended valve", "asked": "mended, because she asked", "secret": "mended in the night, against her word", "left": "left to her" }.get(o, "left to her")),
		"The child is called: " + str({ "swap": "Carried", "asked": "Made Room", "secret": "Kept It", "left": "Held" }.get(o, "Held")),
		"The lamp: " + ("lit" if s.get("wn_lit", false) else "under discussion"),
	]
	if s.get("wn_word", false):
		lines.append("Swept's message: yours to deliver")
	return { "cards": c, "lines": lines, "head": "THE STRING", "title": title, "scene": "string" }
