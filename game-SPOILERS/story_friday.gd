extends RefCounted

# Going back to Harbour Street. Everybody there, by how the door was opened; a lamp that
# somebody has finally asked about; a noise that Crackle hasn't got; and an open evening, when
# the listeners at home say what happens. story_again.gd runs the visit, with the others.
#
# State: rh_* for things said or done on a return visit; hb_who, hb_want and hb_end are
# what was asked for on the last open evening, and rh_f_<who> who has been in one.

const QUARTER := "harbour_quarter"
const DOOR := "harbour_door"

const WHO := {
	"goose": ["A goose.", "a goose"],
	"gas": ["The gas man. At last.", "the gas man"],
	"king": ["A very small king.", "a very small king"],
	"unit": ["A survey unit.", "a survey unit"],
}
const WANT := {
	"sugar": "To borrow a cup of sugar.",
	"sorry": "To say sorry.",
	"sit": "To sit down for a minute.",
	"mend": "To see about something that's broken.",
}
const END := {
	"tea": "With a cup of tea.",
	"gate": "The gate falls off.",
	"song": "Everybody sings.",
	"hush": "And nobody says anything.",
}
# What happens, for each of them and each errand: [who says it, what's said].
const PLAY := {
	"goose_sugar": ["asyou", "'Honk,' said the goose. 'As you know, Maud, that means sugar,' said the Doctor. 'I think you ought to let it have some. It has brought its own cup.'"],
	"goose_sorry": ["meanwhile", "'Honk,' said the goose, very low. 'I should think so,' said Maud. She'd never forgotten about the carpet. '...Well, come in. Not on the carpet.'"],
	"goose_sit": ["tuned", "The goose walked straight past her, and got up into the good armchair. 'That's the Doctor's,' said Maud. 'It WAS,' said the Doctor."],
	"goose_mend": ["tuned", "The goose had brought a spanner. Nobody asked. One doesn't. It did the boiler in four minutes flat, and it wouldn't take a penny."],
	"gas_sugar": ["meanwhile", "'I've come about the gas,' he said. 'Thirty years,' said Maud. 'Thirty years I've waited to hear you say that.' 'And have you got a cup of sugar?' he said. 'It isn't for the gas.'"],
	"gas_sorry": ["tuned", "'I've come to say sorry,' said the gas man. 'I'd got you down as Number Six. I've been knocking at Number Six for thirty years. They never liked to tell me that they were all electric.'"],
	"gas_sit": ["meanwhile", "'D'you mind if I sit down?' said the gas man. 'Only I've been on my way here since the first episode.' And Maud pulled the chair out, and she never even asked to see his card."],
	"gas_mend": ["tuned", "'This'll be it,' said the gas man, and he gave it a tap, and it stopped. Nobody had noticed that there was a noise until there wasn't. They all stood about in the kitchen and missed it."],
	"king_sugar": ["meanwhile", "'We require sugar,' said the king. He came up to about the letter box. 'And what do we say?' said Maud. He had to think. He'd always had people for that."],
	"king_sorry": ["tuned", "'It was Us,' said the king, 'who broke your gate.' It isn't easy, for a king. He'd got it written on his cuff. 'There,' said Maud. 'And was that so very bad?' He said that it was, rather, but that it was over."],
	"king_sit": ["asyou", "'Is there a throne?' said the king. There was a pouffe. He got up on it all by himself. He said that it was better than the other one. There wasn't anybody standing behind it."],
	"king_mend": ["meanwhile", "'Our crown has come apart,' said the king. So Maud got out the glue. He had to wear the tea cosy while it dried. And afterwards he stood on the step for a bit, and asked if he could keep the tea cosy."],
	"unit_sugar": ["quill", "'Good evening,' I said. Said the survey unit. 'I should like to borrow a cup of sugar. I don't eat. I've only ever wanted to know how one asks.'"],
	"unit_sorry": ["quill", "'I've come to say sorry,' said the survey unit. 'I listened to you every night for eleven years, and I never once wrote in.' ...I hadn't rehearsed that, Ambassador. It simply came out."],
	"unit_sit": ["quill", "'Might I sit down?' said the survey unit. 'Just in that one. I've never seen it. I've only heard you pull it out, such a great many times.'"],
	"unit_mend": ["meanwhile", "'I understand that you've a gate that wants seeing to,' said the survey unit. 'I did have,' said Maud. 'It's all right now. It's just come in.' ...Sorry. That wasn't in it. I only thought of it then."],
}

static func hint(s: Dictionary) -> String:
	if not s.get("rh_any", false):
		return "It's an open evening, I'm told. They want somebody to say what happens. The one in the dinner jacket has been saying 'our listeners at home' in your direction for some time."
	if not s.get("rh_lamp", false) and s.get("harbour", "") != "left":
		return "The Doctor's standing by the lamp post, Ambassador, and he has got my note in his hand. I'd hoped that it was self-explanatory."
	return "Nothing much is happening. I do like it here."

static func nodes() -> Dictionary:
	var n := { }
	var at := ["loc=r_harbour", "rv_harbour"]
	n["rv_arr_harbour"] = { "branch": [["harbour==left", "rh_arr_l"], ["", "rh_arr"]] }
	n["rh_arr"] = { "who": "sys", "bg": "harbour_moon", "set": at, "t": "You can see it from a long way off, now that you know where to look. It's a row of small yellow lights, on a moon where nobody has ever seen one. Somebody has filled them up with oil. They've gone by the smell.", "to": "" }
	n["rh_arr_l"] = { "who": "sys", "bg": "harbour_moon", "set": at, "t": "You can see it from a long way off, now that you know where to look. They hear the engines, and come out. 'It's THEM!' somebody shouts. 'It's the ones who went out of the room!' It's in the string, it seems. It's a sort of a joke by now.", "to": "" }

	# Stay Tuned, and the open evening.
	n["rh_tu"] = { "branch": [["rh_tu", "rh_tu_hub"], ["harbour==ida", "rh_tu_i"], ["harbour==child", "rh_tu_c"], ["harbour==true", "rh_tu_t"], ["harbour==you", "rh_tu_y"], ["", "rh_tu_l"]] }
	n["rh_tu_i"] = { "who": "tuned", "set": ["rh_tu"], "t": "Good evening! It's you! We've written to her, you know. All of us. She answers every one. She's told us how Maud takes her tea. Two sugars! We'd had it down as a very long stir.", "to": "rh_tu_hub" }
	n["rh_tu_c"] = { "who": "tuned", "set": ["rh_tu"], "t": "Good evening! I don't know what's on tonight. I'm the ANNOUNCER, and I don't know what's on! I stood up last night and said, 'And now,' and I waited, the same as everybody else. I haven't slept in a month. I've never felt so well.", "to": "rh_tu_hub" }
	n["rh_tu_t"] = { "who": "tuned", "set": ["rh_tu"], "t": "Good evening! I slept until TEN. I do it every day. Sixty years of lying there and hearing the wind and thinking, 'That'll be on her neck.' And now it's only wind. I'd no idea that it was so nice.", "to": "rh_tu_hub" }
	n["rh_tu_y"] = { "who": "tuned", "set": ["rh_tu"], "t": "Shh! ...Good evening! You oughtn't to be on this side of the door! Somebody'll hear you, and then they'll know that it was you! ...They all know that it was you. We've agreed that we don't.", "to": "rh_tu_hub" }
	n["rh_tu_l"] = { "who": "tuned", "set": ["rh_tu"], "t": "You came back! I said that you would. I said, 'They've only gone to put the kettle on.' We're in the second week. The linoleum's just come. We do something else on Fridays, though, for a change. It doesn't count, on a Friday.", "to": "rh_tu_hub" }
	n["rh_tu_hub"] = { "who": "tuned", "t": "It's an open evening. We do whatever the listeners at home would like. And as you're the only ones who've ever turned up, it'll have to be you.", "ch": [
		{ "t": "Then I'd like something to happen.", "to": "rh_w1" },
		{ "t": "What do people usually ask for?", "to": "rh_tu_u" },
		{ "t": "We'll just listen.", "to": "rh_tu_j" }] }
	n["rh_tu_u"] = { "who": "tuned", "t": "A goose. It's always a goose. I put it to a vote once, to have an evening without one. It was very close. The goose voted.", "to": "rh_tu_hub" }
	n["rh_tu_j"] = { "who": "tuned", "t": "Nobody has ever said anything kinder. There's a cushion. There's always a cushion.", "to": "" }
	n["rh_w1"] = { "who": "tuned", "t": "Splendid! There's a knock at the door. Maud opens it. And there, on the step, is...?", "ch": [] }
	for k in WHO:
		n["rh_w1"]["ch"].append({ "t": WHO[k][0], "set": ["hb_who=" + k, "rh_f_" + k], "to": "rh_w1_u" if k == "unit" else "rh_w2" })
	n["rh_w1_u"] = { "who": "quill", "t": "...Me? In front of people? I'm not sure that I've anything to... Which side should I stand on? Is this my good side? Have I GOT a good side?", "to": "rh_w2" }
	n["rh_w2"] = { "who": "tuned", "t": "Oh, that's very good. Did everybody get that? And what have they come for?", "ch": [] }
	for k in WANT:
		n["rh_w2"]["ch"].append({ "t": WANT[k], "set": ["hb_want=" + k], "to": "rh_w3" })
	n["rh_w3"] = { "who": "tuned", "t": "I've gone cold. Feel my ear. And how does it end?", "ch": [] }
	for k in END:
		n["rh_w3"]["ch"].append({ "t": END[k], "set": ["hb_end=" + k, "rh_any", "j:rh_r_friday"], "to": "rh_p1" })
	n["rh_p1"] = { "who": "tuned", "bg": QUARTER, "t": "Good evening, and welcome to Harbour Street, where nothing much ever happens. Tonight, by request: a wet Friday. The Doctor has called in, and won't stop. There's a knock.", "to": "rh_p2" }
	n["rh_p2"] = { "who": "tuned", "bg": DOOR, "t": "Maud put down the pot. She went to the door, and she opened it. And there, on the step, was {hb_who}.", "to": "rh_p3" }
	var b := []
	for w in WHO:
		for k in WANT:
			var id := "rh_p_%s_%s" % [w, k]
			b.append(["hb_who==%s & hb_want==%s" % [w, k], id])
			n[id] = { "who": PLAY[w + "_" + k][0], "bg": DOOR, "t": PLAY[w + "_" + k][1], "to": "rh_p4" }
	b.append(["", b[0][1]])
	n["rh_p3"] = { "branch": b }
	n["rh_p4"] = { "branch": [["hb_end==gate", "rh_e_gate"], ["hb_end==song", "rh_e_song"], ["hb_end==hush", "rh_e_hush"], ["", "rh_e_tea"]] }
	n["rh_e_tea"] = { "who": "tuned", "bg": QUARTER, "t": "And Maud put the kettle on. And that was Friday. ...They nearly all end that way. I've often thought that you could stand almost anything, so long as you knew that there'd be a kettle on after it.", "to": "rh_p5" }
	n["rh_e_gate"] = { "who": "sys", "bg": QUARTER, "t": "And out in the garden, all by itself, the gate falls off. Crackle does this with a tin bath, eleven spoons and a run-up. Nobody has asked for it since year four. There's a silence. Then four hundred people stand up and cheer.", "to": "rh_p5" }
	n["rh_e_song"] = { "who": "sys", "bg": QUARTER, "t": "And somebody starts to sing. Everyone knows the first verse. Nobody has ever known the second, and it's been a great worry to them. But it turns out that {hb_who} does. They have it four times through. The Set hums along, a little flat.", "to": "rh_p5" }
	n["rh_e_hush"] = { "who": "sys", "bg": QUARTER, "t": "And nobody says anything. It goes on for a good while. Then, somewhere in the dark, a cup goes down on a saucer, ever so slowly, as if someone had thought of something. And the whole hall goes, 'Ohh.'", "to": "rh_p5" }
	n["rh_p5"] = { "branch": [["rh_f_goose & rh_f_gas & rh_f_king & rh_f_unit & !rh_author", "rh_author"], ["", "rh_p6"]] }
	n["rh_author"] = { "who": "sys", "set": ["rh_author"], "t": "Stay Tuned has something for you. It's a cushion. It's got raised letters on it, done in wool, and it must have taken him weeks. 'RESERVED. THE LISTENERS AT HOME.' He's put it in the front row, in the middle. 'It's so you'll know that you are,' he says.", "to": "rh_p6" }
	n["rh_p6"] = { "who": "tuned", "t": "Well! I didn't hear THAT coming! And I hear everything coming! Shall we have another?", "ch": [
		{ "t": "Another. There's a knock at the door...", "to": "rh_w1" },
		{ "t": "That was a good one to stop on.", "to": "rh_tu_j2" }] }
	n["rh_tu_j2"] = { "who": "tuned", "t": "It was, wasn't it? Good night, listeners. Good night, all of us.", "to": "" }

	# The Doctor, and what a lamp is for.
	n["rh_ay"] = { "branch": [["harbour==left & !hb_met_asyou", "ehb_asyou"], ["rh_lamp", "rh_ay_2"], ["", "rh_ay_1"]] }
	n["rh_ay_1"] = { "who": "asyou", "t": "Ambassador! As you know, there was a note. 'THE LAMPS ARE LIT. PLEASE FILL THEM ON FRIDAYS.' We've been most particular about it. We've not missed one. ...I wonder if I might ask you something, as one professional to another. What does it DO?", "ch": [
		{ "t": "It lets people find you, from a long way off.", "set": ["rh_lamp=find"], "to": "rh_ay_f" },
		{ "t": "It means that somebody's in.", "set": ["rh_lamp=in"], "to": "rh_ay_i" },
		{ "t": "For you? Nothing at all. It's for whoever's coming.", "set": ["rh_lamp=them"], "to": "rh_ay_t" }] }
	n["rh_ay_f"] = { "who": "asyou", "t": "From a long way OFF? Without knocking? ...So all the time that we were calling and calling, and nobody heard us, we might have just... stood something on a post. I'm sitting down. I'm really sitting down, this time.", "to": "rh_ay_e" }
	n["rh_ay_i"] = { "who": "asyou", "t": "Like the kettle! Like hearing a kettle from the gate! Oh, but then of course one would. Then of course one would want one outside every door. ...I'd thought that it was medical.", "to": "rh_ay_e" }
	n["rh_ay_t"] = { "who": "asyou", "t": "You mean to tell me that there are four hundred of us, out here every Friday, with a can, in the cold, for something that not one of us will ever... Well! Isn't that NICE. Isn't that a nice thing to be doing. We'll do it on Tuesdays as well.", "to": "rh_ay_e" }
	n["rh_ay_e"] = { "who": "quill", "t": "I ought to have explained it, Ambassador. I'd written it all down, and it came to four pages, and I thought that it sounded as if I was telling them what they hadn't got. I'm glad that somebody asked you instead.", "to": "" }
	n["rh_ay_2"] = { "branch": [["rh_ay_red | !hb_red", "rh_ay_3"], ["hb_red==warm", "rh_ay_rw"], ["hb_red==loud", "rh_ay_rl"], ["", "rh_ay_ro"]] }
	n["rh_ay_rw"] = { "who": "asyou", "set": ["rh_ay_red"], "t": "I've told everybody about red. We have two of them now. There's a red by the kettle, and there's one behind the door. I'm warming my hands on it. As you know, it's a colour.", "to": "" }
	n["rh_ay_rl"] = { "who": "asyou", "set": ["rh_ay_red"], "t": "I've told everybody about red. Crackle made us one. It's a dustbin lid, and a drop of about nine feet. I had to go and lie down. MAGNIFICENT colour. We've been asked not to have it after eight.", "to": "" }
	n["rh_ay_ro"] = { "who": "asyou", "set": ["rh_ay_red"], "t": "I've been asking everybody about red. I say, 'Tell me about it, and it's all right if you don't know.' You'd be amazed. They stop, and they think, and they say, 'It was my mother's coat.' I've got nineteen of them now. They're all right.", "to": "" }
	n["rh_ay_3"] = { "who": "asyou", "t": "You're looking very well. I say that to everyone. I listened to you walk over, and you're right as rain. Stay in bed. I'll look in again on Thursday.", "to": "" }

	# Meanwhile.
	n["rh_me"] = { "branch": [["rh_me", "rh_me_2"], ["harbour==ida", "rh_me_i"], ["harbour==child", "rh_me_c"], ["harbour==true", "rh_me_t"], ["harbour==you", "rh_me_y"], ["hb_met_mean", "rh_me_l"], ["", "ehb_mean"]] }
	n["rh_me_i"] = { "who": "meanwhile", "set": ["rh_me"], "t": [
		"I wrote and asked her. About the laugh, in the twelfth year. She knew straight away. She said, 'That'll be Peggy. She'd dropped the cup on the producer.' PEGGY. That was her name.",
		"I do it differently now. I don't do it better. I just think, 'This is for you, Peg,' and drop the cup."], "to": "rh_me_2" }
	n["rh_me_c"] = { "who": "meanwhile", "set": ["rh_me"], "t": "I don't know my lines any more. There AREN'T any. I open the door and I just say something. And it's her that says it, and it's me that says it, and I've stopped being able to tell where the join is. ...I had a boiled egg last night, as Maud. I don't even like them.", "to": "rh_me_2" }
	n["rh_me_t"] = { "who": "meanwhile", "set": ["rh_me"], "t": "I dropped a cup. At home, on my own. And I laughed. And I stopped, and I thought, 'Whose was that?' ...It was mine! I've had one the whole time! It's a bit like a drain. I'm ever so pleased with it.", "to": "rh_me_2" }
	n["rh_me_y"] = { "who": "meanwhile", "set": ["rh_me"], "t": "You frightened the life out of me! I thought, 'There's nobody there. There's never anybody there.' And I opened it, and somebody BREATHED. I've opened that door eleven thousand times. I'd been so sure that I was the one who was pretending.", "to": "rh_me_2" }
	n["rh_me_l"] = { "who": "meanwhile", "set": ["rh_me"], "t": "I had something to ask you, and then you'd gone. It's all right! I've asked it since. I said it out loud, in the middle of the hall. 'What if somebody was BEING her?' And there was a silence, and then somebody at the back said, 'Well, YOU are, dear.' And I'd never thought of that.", "to": "rh_me_2" }
	n["rh_me_2"] = { "who": "meanwhile", "t": "Are you stopping for it? I'm on at a quarter to. I still hold my breath, just before. I think that you're supposed to.", "to": "" }

	# Crackle, who hasn't got every noise.
	n["rh_cr"] = { "branch": [["harbour==left & !hb_met_crackle", "ehb_crackle"], ["rh_cr", "rh_cr_hub"], ["harbour==child", "rh_cr_c"], ["", "rh_cr_1"]] }
	n["rh_cr_1"] = { "who": "crackle", "set": ["rh_cr"], "t": "It's YOU! Do your boots! Do them again! ...That's not the same stone. What happened to the other stone? I LIKED that stone.", "to": "rh_cr_hub" }
	n["rh_cr_c"] = { "who": "crackle", "set": ["rh_cr"], "t": "I'm in it! I've got LINES! I said, 'Is there any more jam?' and they all laughed, and I wasn't even being funny, there just wasn't any jam! And then I had to run round and do the rain, and then run BACK. I'm two people. It's brilliant.", "to": "rh_cr_hub" }
	n["rh_cr_hub"] = { "who": "crackle", "t": "What d'you want? I can talk and do bells.", "ch": [
		{ "t": "Have you got every noise there is?", "if": "!rh_noise", "to": "rh_cr_n" },
		{ "t": "How's the new noise coming on?", "if": "rh_noise", "to": "rh_cr_n2" },
		{ "t": "Can I have a go at the noises?", "to": "!mini:cues>rh_cr_after" },
		{ "t": "I'll mind the rain.", "to": "rh_cr_bye" }] }
	n["rh_cr_bye"] = { "who": "crackle", "t": "Not too hard. It's only a WET Friday. It isn't a gale.", "to": "" }
	n["rh_cr_after"] = { "branch": [["mg_cues>=15", "rh_cr_g"], ["", "rh_cr_b"]] }
	n["rh_cr_g"] = { "who": "crackle", "t": "You're nearly as good as me. You're nearly as good as me with my HAT on.", "to": "rh_cr_hub" }
	n["rh_cr_b"] = { "who": "crackle", "t": "It rained indoors, and then the ferry came in. That's my FAVOURITE kind.", "to": "rh_cr_hub" }
	n["rh_cr_n"] = { "who": "crackle", "t": "Nearly. I've got two hundred and six. I want one that nobody here's ever heard. Not ever. You've been everywhere. What have you got?", "ch": [
		{ "t": "A cat, asleep.", "set": ["rh_noise=cat"], "to": "rh_cr_cat" },
		{ "t": "Snow.", "set": ["rh_noise=snow"], "to": "rh_cr_snow" },
		{ "t": "Quill, trying to whistle.", "set": ["rh_noise=whistle"], "to": "rh_cr_wh" }] }
	n["rh_cr_cat"] = { "who": "sys", "t": "Quill has a recording. It was only taken for the maintenance log. It plays it, rather low. Crackle stands perfectly still, with both ears right forward. After about a minute, so does the whole of the street.", "to": "rh_cr_cat2" }
	n["rh_cr_cat2"] = { "who": "crackle", "t": "What's it DOING? Is it an engine? It's an engine that LIKES you. ...I can't do that one. I'm not even going to try. Can you leave it on?", "to": "rh_cr_hub" }
	n["rh_cr_snow"] = { "who": "crackle", "t": "What's it sound like? ...It DOESN'T? It comes down, all of it, and everything gets quieter? You can hear it getting QUIETER? That's the best one there IS! That's the hardest one in the WORLD! Don't talk to me, I've got to start.", "to": "rh_cr_hub" }
	n["rh_cr_wh"] = { "who": "quill", "t": "I don't whistle, Ambassador. I have told you that I don't. I was clearing a valve. ...Well, only the one bar, then. Phhh. Fff. ...It goes on from there.", "to": "rh_cr_wh2" }
	n["rh_cr_wh2"] = { "who": "crackle", "t": "That's somebody very old, blowing on their soup, who's HAPPY. I could use that EVERY night.", "to": "rh_cr_hub" }
	n["rh_cr_n2"] = { "branch": [["rh_noise==cat", "rh_cr_n2c"], ["rh_noise==snow", "rh_cr_n2s"], ["", "rh_cr_n2w"]] }
	n["rh_cr_n2c"] = { "who": "crackle", "t": "We have it on when somebody's poorly. The Doctor says that it's as good as he is. He said it very quietly. He said, 'As you DON'T know.'", "to": "rh_cr_hub" }
	n["rh_cr_n2s"] = { "who": "crackle", "t": "I've nearly got it. It's all of the noises that are already there, and you take them off, one at a time, so slowly that nobody notices. Last night somebody put their scarf on.", "to": "rh_cr_hub" }
	n["rh_cr_n2w"] = { "who": "crackle", "t": "It's a CHARACTER now. He lives at Number Thirteen. Nobody's ever met him. You just hear him, in the bath.", "to": "rh_cr_hub" }

	# Things.
	n["rh_gate"] = { "who": "sys", "t": "The garden gate. You push it, and it says just what it ought to. They've been taking it in turns to leave it out in the damp. There's a card on it, in raised letters: 'DO NOT OIL. WE KNOW THAT YOU MEANT IT KINDLY.'", "to": "" }
	n["rh_lamp_z"] = { "who": "sys", "t": "The lamp that Maud leaned on. It's lit, and it has been polished, glass and all, by somebody who took it to be a very smooth sort of bell. There's a cushion tied round the post now, at shoulder height.", "to": "" }
	n["rh_set"] = { "branch": [["harbour==ida", "rh_set_i"], ["", "rh_set_1"]] }
	n["rh_set_i"] = { "who": "sys", "t": "The Set. It's still tuned to the exact place on the dial where there isn't anything. But on a Thursday, now, at a quarter to seven, there is. She reads it herself. She has a voice like a door that sticks.", "to": "" }
	n["rh_set_1"] = { "who": "sys", "t": "The Set. The dial glows, and it hisses to itself. Someone has put a cushion in front of it, facing the other way. You think it out. It's so that the Set can listen to THEM.", "to": "" }
	n["rh_scarf"] = { "branch": [["harbour==true", "rh_scarf_t"], ["harbour==ida", "rh_scarf_t"], ["harbour==left", "rh_scarf_l"], ["", "rh_scarf_1"]] }
	n["rh_scarf_t"] = { "who": "sys", "t": "There's no scarf on the chair. There's only the needles, and a ticket: 'FINISHED.' It's gone all round the hall instead, along the backs of the cushions, so that whoever's leaning back gets a bit of it.", "to": "" }
	n["rh_scarf_l"] = { "who": "sys", "t": "The end of a scarf, with the needles still in. It's a good deal longer than it was. There's a draught on that step, and she's still standing in it, and he's nearly up to the fringe.", "to": "" }
	n["rh_scarf_1"] = { "who": "sys", "t": "The end of a scarf, with the needles still in. He isn't worrying over it these days. But he's got to a good bit.", "to": "" }
	n["rh_string"] = { "who": "sys", "t": "Balls of knotted string, in every colour, sorted by year. There's a new shelf underneath. It's got one ball on it, about the size of an orange, and the ticket says: 'YEAR SIXTY-ONE. DON'T TELL ME.'", "to": "" }
	n["rh_door9"] = { "branch": [["harbour==child", "rh_door9_o"], ["harbour==you", "rh_door9_y"], ["", "rh_door9_1"]] }
	n["rh_door9_o"] = { "who": "sys", "t": "The inside of the yellow door. There are two hooks on it now. One has got a very small sou'wester on it, dripping. It isn't raining. Somebody goes round and wets it.", "to": "" }
	n["rh_door9_y"] = { "who": "sys", "t": "The inside of the yellow door. There are two hooks on it now. One has got nothing on it, and a card underneath, in raised letters. 'THE STRANGER'S. DO NOT USE.' Somebody dusts it.", "to": "" }
	n["rh_door9_1"] = { "who": "sys", "t": "The inside of the yellow door. It's on the latch. There's a card stuck up beside it, down low, in a child's raised letters. 'IF YOU ARE NOT SURE IT IS THE RIGHT HOUSE. IT IS.'", "to": "" }
	return n
