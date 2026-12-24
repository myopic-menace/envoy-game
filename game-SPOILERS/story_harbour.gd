extends RefCounted

# Harbour Street: people who can't see, and learned to speak from an old radio serial that
# stopped in the middle of a sentence.

const PLACES := ["harbour"]

static func missions() -> Dictionary:
	return {
		"hb_m": { "steps": ["hb_met_tuned", "hb_met_asyou", "hb_met_mean", "hb_met_crackle"], "done": "harbour_done", "title": "Do Come In", "text": "'Don't just stand there. Come in, come in, you'll catch your death.' A first meeting, on a dark moon, with people who already speak your language. They learned all of it from one place." },
	}

static func journal() -> Dictionary:
	return {
		"sp_listeners": { "cat": "Species", "world": "Harbour Street", "title": "The Listeners", "text": "People with fur, good manners, very large ears, and no eyes. Their moon has never had any light on it, and nobody had mentioned that it might. They've had one word for 'sound' and 'thing' for as long as they can remember, since they'd never come across a thing that didn't make one." },
		"hb_w": { "cat": "Worlds", "world": "Harbour Street", "title": "Harbour Street", "text": "A street of front doors on a small dark moon. There's nothing behind any of them. They have steps, knockers, letter boxes and gravel, and one garden gate with no garden. It was built entirely by ear." },
		"hb_p_tuned": { "cat": "People", "world": "Harbour Street", "title": "Stay Tuned", "text": "Keeper of the Set, and the announcer. Wears a dinner jacket, because announcers did. Heard the last broadcast as a child of six, and has been explaining ever since that it was only an interruption." },
		"hb_p_mean": { "cat": "People", "world": "Harbour Street", "title": "Meanwhile", "text": "Plays Maud Pettifer, of Number Nine, as her mother did. Has been wondering lately about something that you aren't supposed to wonder about." },
		"hb_p_asyou": { "cat": "People", "world": "Harbour Street", "title": "As You Know", "text": "Plays the Doctor. Tells everybody what they know already, because in his experience that's how one opens a conversation. A kind man, and quite unable to leave a room without saying that he's leaving it." },
		"hb_p_crackle": { "cat": "People", "world": "Harbour Street", "title": "Crackle", "text": "Does all of the noises: the rain, the hooves, the kettle and the crowds. Ten years old. The only person on Harbour Street who has never been in any doubt." },
		"hb_r_serial": { "cat": "Records", "world": "Harbour Street", "title": "'Harbour Street'", "text": "'Where nothing much ever happens, every evening at a quarter to seven.' A radio serial, broadcast on Earth for thirty years, about a widow called Maud Pettifer and the people who came to her door. It was taken off sixty years ago, on a Thursday, without notice, halfway through a sentence." },
	}

static func hint(s: Dictionary) -> String:
	if not s.get("hb_met_tuned", false):
		return "The one in the dinner jacket, in the middle of the street. I should say good evening. Clearly, and from about there. It's how it's done."
	var left := []
	if not s.get("hb_met_asyou", false):
		left.append("the Doctor, who's also in the street, and is about to tell you so")
	if not s.get("hb_met_mean", false):
		left.append("whoever's sitting by herself in the hall, through the first door on the left")
	if not s.get("hb_met_crackle", false):
		left.append("somebody very small, making rain, through the yellow door in the middle")
	if not left.is_empty():
		return "They're all getting ready for tonight. You haven't met " + "; or ".join(PackedStringArray(left)) + "."
	return "They begin at a quarter to seven, Ambassador, and the one in the dinner jacket says when. I'd tell them that we're ready. ...I'm not, particularly."

static func nodes() -> Dictionary:
	var n := { }
	n["hb_go"] = { "who": "quill", "t": [
		"There's a voice on the old short wave, Ambassador, from a moon that has no lights on it. It says: 'FOOTSTEPS. GRAVEL. A gate that wants oil. Three knocks.' Somebody is saying the noises out loud. Then it says, 'Don't just stand there! Come in, come in, you'll catch your death.' And then, rather more quietly: 'Please.'",
		"I know this street. I've never been there in my life. I know which step creaks."], "ch": [
		{ "t": "Then we'd better go and knock. Set the course.", "to": "hb_go2" },
		{ "t": "Let me think.", "to": "" }] }
	n["hb_go2"] = { "who": "sys", "bg": "harbour_moon", "set": ["loc=harbour", "j:hb_w", "m:hb_m"], "t": [
		"A small moon, a very long way from any sun, and black from one side to the other. The Wren puts her landing lamp on it. There's a row of front doors.",
		"There aren't any houses. There are only the doors, each in its frame, each with a step and a knocker, propped up from behind with bits of wood. There are street lamps between them. Not one of them is lit. They don't look as though they ever have been."], "to": "hb_go3" }
	n["hb_go3"] = { "who": "quill", "bg": "harbour_moon", "t": [
		"It's 'Harbour Street', Ambassador. It was on the wireless at home, every evening at a quarter to seven, for thirty years. My second ambassador never missed it. We'd be nineteen days from anywhere, picking up last month's through the static, and nobody was allowed to speak.",
		"They've got the lamp posts because Maud Pettifer once leaned on one. I don't believe they know what they're for. ...I've put a match to them. I hope that wasn't a liberty. Nobody has noticed."], "to": "" }
	n["hb_hatch"] = { "who": "sys", "t": "The boarding hatch. The air's thin, and quite good, and nobody has told it what time it is. Outside there's gravel. Somebody has gone to the trouble of bringing it right up to the foot of the ramp, so that you'll make a noise.", "ch": [
		{ "t": "Step outside.", "to": "!warp:harbour_street,12,13.2,u" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["hb_starmap"] = { "who": "sys", "t": "The star map has a small grey dot, and no name beside it. Quill has written one in. It's the only entry on the whole map with a house number.", "to": "" }
	n["hb_comms"] = { "who": "sys", "t": "The long-range set. Under the hiss, very faint, somebody is clearing their throat. 'And now,' says a voice, and stops, and says it again a little lower. 'And NOW.'", "to": "" }
	n["hb_qs"] = { "who": "quill", "t": "Ambassador. I keep wanting to wipe my feet, and I haven't got any.", "ch": [
		{ "t": "Where should I look next?", "to": "_hint" },
		{ "t": "You know all of this by heart.", "if": "!hb_q_heart", "set": ["hb_q_heart"], "to": "hb_q_1" },
		{ "t": "Somebody has oiled the garden gate.", "if": "hb_gate & !hb_q_gate", "set": ["hb_q_gate"], "to": "hb_q_gate" },
		{ "t": "Who did you two think it was, at the door?", "if": "hb_q_heart & !hb_letter", "to": "hb_q_3" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["hb_q_1"] = { "who": "quill", "t": [
		"She'd have her supper on her knee. I'd hold the aerial. After a year or so she said that the gate didn't sound right, on our set, and would I mind doing it? I've a hinge in my left side that has never been quite true. So I did the gate.",
		"Eleven years. Nobody could have told that it wasn't a gate."], "to": "hb_q_2" }
	n["hb_q_2"] = { "who": "quill", "t": "And then one Thursday there were three knocks. Maud opened the door. 'And there, on the step, was' ...and that was the end. It wasn't the end of the episode. It was the end. They'd taken it off, between one word and the next. We sat and looked at the set until about nine.", "to": "" }
	n["hb_q_3"] = { "who": "quill", "set": ["hb_letter"], "t": [
		"She had a theory. She'd never tell me what it was. She wrote to the programme and asked. And a year later there was a reply, from somebody called Ida Marsh, who'd been the writer.",
		"She didn't open it. She said that there were two sorts of people, the ones who want to know and the ones who want to wonder, and that she'd always been told she was the first sort, and she'd like to give the other a try. She gave it to me to keep. It's in the drawer with the spare fuses. It has been there for fifty-nine years."], "to": "hb_q_4" }
	n["hb_q_4"] = { "who": "quill", "t": "I'm not going to say what I think you ought to do with it. I only thought that you should know it's aboard. It weighs four grams.", "to": "" }
	n["hb_q_gate"] = { "who": "quill", "t": "Oiled it? ...Oh, dear. That will have been somebody being kind. There's nothing to be done about it by tonight. You can't put a squeak back. ...Ambassador. I don't want to push myself forward. But I do still have the hinge.", "ch": [
		{ "t": "I think they'd be honoured.", "set": ["hb_q_does"], "to": "hb_q_gate2" },
		{ "t": "Only if you'd like to.", "set": ["hb_q_does"], "to": "hb_q_gate2" }] }
	n["hb_q_gate2"] = { "who": "quill", "t": "I'll have a word with the child who does the noises. I shall say that I've had some experience. ...I might just go round behind the ship for a moment, first, and see that it's still there.", "to": "" }
	n["hb_helm"] = { "branch": [["hb_met_tuned", "hb_helm_b"], ["", "hb_helm_a"]] }
	n["hb_helm_a"] = { "who": "quill", "t": "Now? Without knocking? They've swept the step, Ambassador. I heard them do it.", "to": "" }
	n["hb_helm_b"] = { "who": "quill", "t": "We could go. They'd carry on without us, just as they did before. They'd do it all as far as the door, and then they would wait for a bit, and start again from the beginning.", "ch": [
		{ "t": "It's their story. Cast off.", "set": ["harbour=left"], "to": "hb_o_left" },
		{ "t": "Not yet.", "to": "" }] }

	# The street.
	n["ehb_tuned"] = { "branch": [["hb_met_tuned & hb_met_asyou & hb_met_mean & hb_met_crackle", "hb_tu_ready"], ["hb_met_tuned", "hb_tu_hub"], ["", "hb_tu_1"]] }
	n["hb_tu_1"] = { "who": "sys", "t": "You take a step. All the way along the street, forty pairs of enormous ears swing round, like dishes. 'FOOTSTEPS!' says somebody happily. 'GRAVEL!' says somebody else.", "to": "hb_tu_2" }
	n["hb_tu_2"] = { "who": "tuned", "set": ["hb_met_tuned", "j:sp_listeners", "j:hb_p_tuned"], "t": [
		"Good evening, and welcome to Harbour Street, where nothing much ever happens. I am Stay Tuned. That was a BEAUTIFUL step. There was somebody in it. You wouldn't care to do another?",
		"You must be our listeners at home. We've so often been told about you. 'And now, for our listeners at home.' We had pictured... well, we don't picture. But we'd thought that there would be more of you."], "to": "hb_tu_3" }
	n["hb_tu_3"] = { "who": "sys", "t": "The fur is combed. The dinner jacket is perfect. Above the bow tie there's a kind, whiskery, attentive face, with two small folds in the fur where you'd look for the eyes, and no sign that anybody has ever felt the lack.", "ch": [
		{ "t": "That's us. We came as soon as we heard.", "set": ["hb_role=home"], "to": "hb_tu_home" },
		{ "t": "I thought that YOU were the listeners.", "set": ["hb_role=other"], "to": "hb_tu_other" },
		{ "t": "Good evening. I'm {name}. Is that your real door?", "set": ["hb_role=name"], "to": "hb_tu_name" }] }
	n["hb_tu_home"] = { "who": "tuned", "t": "As soon as you HEARD! Did everybody hear that? It's exactly what they'd say. Oh, do stand somewhere resonant.", "to": "hb_tu_hub" }
	n["hb_tu_other"] = { "who": "tuned", "t": "We ARE. We are the Listeners. And you are the listeners at home. And so somebody, somewhere, must be doing the talking. ...I've sometimes lain awake over that. Do go on, you've a lovely clear top.", "to": "hb_tu_hub" }
	n["hb_tu_name"] = { "who": "tuned", "t": "It has a knocker, a latch, a hinge and a draught. What else would you want in a door? Good evening, {name}. That's a fine name. It has a beginning and an end. So few things do.", "to": "hb_tu_hub" }
	n["hb_tu_hub"] = { "who": "tuned", "t": "It's a great night to have come. It's the last Thursday. Ask me anything at all. I've been told that I'm inclined to go on, and it was meant as a compliment.", "ch": [
		{ "t": "Where did you learn to talk like this?", "if": "!hb_tu_a", "set": ["hb_tu_a", "j:hb_r_serial"], "to": "hb_tu_a" },
		{ "t": "What's the last Thursday?", "if": "hb_tu_a & !hb_tu_b", "set": ["hb_tu_b"], "to": "hb_tu_b" },
		{ "t": "Why call us now, after sixty years?", "if": "hb_tu_b & !hb_tu_c", "set": ["hb_tu_c"], "to": "hb_tu_c" },
		{ "t": "That's a very long scarf.", "if": "hb_tu_a & !hb_tu_d", "set": ["hb_tu_d"], "to": "hb_tu_d" },
		{ "t": "I'll go and meet the others.", "to": "hb_tu_bye" }] }
	n["hb_tu_a"] = { "who": "tuned", "t": [
		"From the Set! We'd only the one word before that. It was a good word, but it had to do for everything. And then one evening the wires in the great hall began to talk. 'This is Harbour Street.' Nobody breathed.",
		"It came every evening for thirty years. My grandmother learned 'good evening' the first night, and said it to everybody for a week. We'd never had an evening. We've had one every day since."], "to": "hb_tu_hub" }
	n["hb_tu_b"] = { "who": "tuned", "t": [
		"The night that it was interrupted. I was six. Maud had opened the door. 'And there, on the step, was' ...and then nothing. Only the hiss. We waited all night. In the morning my grandmother said, 'Well. We'd better keep her place for her.' And she began it again, out loud, from the first evening.",
		"It takes thirty years. An episode every evening, at a quarter to seven. That was once through; and this is twice. And tonight we've come to the last Thursday again."], "to": "hb_tu_hub" }
	n["hb_tu_c"] = { "who": "tuned", "t": "Because the last time, when we got there, we stopped, where it stops. And we all stood there. And I heard my grandmother breathe in, as if she was going to say who it was. ...And she didn't. She didn't know. I don't believe I could listen to that twice.", "to": "hb_tu_hub" }
	n["hb_tu_d"] = { "who": "tuned", "t": "It isn't mine, it's for Maud. She opens that door every night in only a cardigan. I've been knitting it since the interruption. It goes round the hall eleven times. I should hate her to be cold, you see, while she's waiting.", "to": "hb_tu_hub" }
	n["hb_tu_bye"] = { "who": "tuned", "t": "Do. The hall's behind the green door, on the left, and Number Nine's the one in the middle. We begin at a quarter to seven. Mind the kerb. It's only there for the sound.", "to": "" }
	n["hb_tu_ready"] = { "who": "tuned", "t": "I make it twenty-five to seven. They're all in their places. I've done my vowels. If there's anything that you'd still like to hear, now's the time. Once I've said 'good evening', it's said.", "ch": [
		{ "t": "We're ready. Good evening.", "to": "hb_pf_0" },
		{ "t": "What was that about the scarf?", "if": "!hb_tu_d", "set": ["hb_tu_d"], "to": "hb_tu_d" },
		{ "t": "Tell me about the last Thursday.", "if": "!hb_tu_b", "set": ["hb_tu_a", "hb_tu_b", "j:hb_r_serial"], "to": "hb_tu_b" },
		{ "t": "Not just yet.", "to": "" }] }

	n["ehb_asyou"] = { "branch": [["hb_met_asyou", "hb_ay_hub"], ["", "hb_ay_1"]] }
	n["hb_ay_1"] = { "who": "asyou", "set": ["hb_met_asyou", "j:hb_p_asyou"], "t": [
		"Ah! Ambassador! As you know, I'm the Doctor. As you also know, it is a quarter past six, it's raining, and I have just come in and am taking off my hat.",
		"I haven't actually taken it off. One only has to say it. It saves a good deal of wear on the hat."], "to": "hb_ay_hub" }
	n["hb_ay_hub"] = { "who": "asyou", "t": "As You Know. That's the name, and I do find that it reassures people. What seems to be the trouble?", "ch": [
		{ "t": "Do you say everything that you do?", "if": "!hb_ay_a", "set": ["hb_ay_a"], "to": "hb_ay_a" },
		{ "t": "Are you a real doctor?", "if": "!hb_ay_b", "set": ["hb_ay_b"], "to": "hb_ay_b" },
		{ "t": "You look as if you'd like to ask me something.", "if": "!hb_red", "to": "hb_ay_c" },
		{ "t": "I'll leave you to it.", "to": "hb_ay_bye" }] }
	n["hb_ay_a"] = { "who": "asyou", "t": "Naturally. 'I'll just put this down here,' they'd say, on the Set, and so you always knew where it was. Before that we used simply to put things down. Nobody could find ANYTHING. I'm crossing my arms now, by the way. It isn't temper. It's only comfortable.", "to": "hb_ay_hub" }
	n["hb_ay_b"] = { "who": "asyou", "t": "As you know, I tell people that they'll be right as rain, and to stay in bed, and that I'll look in again on Thursday. Nine in every ten of them get better. I'm told it's much the same with the other kind.", "to": "hb_ay_hub" }
	n["hb_ay_c"] = { "who": "asyou", "t": "'Look'! There, that's one of them. We say it, you know. 'Well, just LOOK at you.' We've always done that line by patting. ...May I ask you something, as one professional to another? In the third year she says that the door of Number Nine is red. We've turned it over for a lifetime. What's RED?", "ch": [
		{ "t": "It's warm. It's like standing close to a stove.", "set": ["hb_red=warm"], "to": "hb_ay_warm" },
		{ "t": "It's loud. It's the colour that you hear first.", "set": ["hb_red=loud"], "to": "hb_ay_loud" },
		{ "t": "I don't know how to say it. I'd only be guessing.", "set": ["hb_red=owned"], "to": "hb_ay_owned" }] }
	n["hb_ay_warm"] = { "who": "asyou", "t": "WARM! Oh, but of course it would be. Then that's how they always found it, coming home. I'm putting out my hand to the door. ...Yes. Do you know, I believe that I can feel it.", "to": "hb_ay_red2" }
	n["hb_ay_loud"] = { "who": "asyou", "t": "Then we've had it far too quiet! We had it down as a sort of mumble. Wait until I tell the others. We'll want a bigger knocker.", "to": "hb_ay_red2" }
	n["hb_ay_owned"] = { "who": "asyou", "t": "...Thank you. Do you know, I've asked every trader who has ever stopped here, and they all of them told me something at once, and it was never the same thing twice. You're the first who has said that it was hard.", "to": "hb_ay_red2" }
	n["hb_ay_red2"] = { "who": "sys", "t": "You look along the street, at the door of Number Nine. It's yellow. They'll have had the paint from a passing ship, and somebody will have read them the tin wrong. You find that you haven't the heart.", "to": "hb_ay_hub" }
	n["hb_ay_bye"] = { "who": "asyou", "t": "Then I'll see you to the door. Here we are, at the door. Mind how you go. I'm waving.", "to": "" }

	n["ehb_door5"] = { "who": "sys", "t": "Number Seven. It's red, as it happens. You knock. The knocker is a joy. A voice from no distance at all says, 'Who can that be, at this hour?', and the door opens, and there's a Listener behind it holding a teacup, and behind the Listener there's the rest of the moon.", "to": "" }
	n["ehb_door11"] = { "who": "sys", "t": "Number Eleven sticks. In the serial it has stuck since the second year, when it swelled in the wet. There has never been any wet here. Somebody planes it down every spring, and somebody else puts a wedge back in.", "to": "" }
	n["ehb_door13"] = { "who": "sys", "t": "Number Thirteen. On Earth it was where they put the characters that they'd run out of things for. 'Gone to stay with her sister, at Number Thirteen.' There's a bench inside the frame, with cushions on it, for whoever isn't in it tonight.", "to": "" }
	n["ehb_gate"] = { "who": "sys", "set": ["hb_gate"], "t": "A garden gate, with no garden, and no fence on either side. It's in every episode: 'the gate that wants oil'. You push it. It swings open without a sound. You try it again. Nothing at all. On the ground underneath there's a neat little can, and a card. 'You're welcome! M.R.S. Punctual, passing through.'", "to": "" }
	n["ehb_box"] = { "who": "sys", "t": "A pillar box. It's painted blue. You put your ear to the slot, since that seems to be how things are done here. Inside there's a small bell on a spring, and a slip of felt, so that a letter will land with just the right sort of flop. There's never been a letter.", "to": "" }
	n["ehb_lamp"] = { "who": "sys", "t": "The lamp that Maud leaned on, one wet night in the ninth year, and said, 'Oh, well.' There's a place at shoulder height worn as smooth as a spoon. They've all of them had a lean on it. It's lit, tonight, for the first time in its life, and nobody has mentioned it. But you notice that they've all drifted over to the warm side.", "to": "" }

	# The hall, where the Set is.
	n["ehb_mean"] = { "branch": [["hb_met_mean", "hb_me_hub"], ["", "hb_me_1"]] }
	n["hb_me_1"] = { "who": "sys", "t": "Rows and rows of cushions, all empty. There's somebody in a green cardigan on the end of one of them, with a script in her lap. It isn't written down. It's a length of string, with knots in it. She's running it through her fingers, and her lips are moving.", "to": "hb_me_2" }
	n["hb_me_2"] = { "who": "meanwhile", "set": ["hb_met_mean", "j:hb_p_mean"], "t": [
		"'Don't just stand there, come in, come in, you'll...' Oh! That was a real one. I'm so sorry. I'm Meanwhile. I'm Maud. That's to say I DO Maud. My mother did her before me, and she had a much better sniff.",
		"I'm quite all right. I'm only sitting where I can hear the Set. It doesn't say anything. But you'd be surprised how much nicer it is than sitting where you can't."], "to": "hb_me_hub" }
	n["hb_me_hub"] = { "who": "meanwhile", "t": "I'm on at a quarter to. I've time.", "ch": [
		{ "t": "What's it like, being Maud?", "if": "!hb_me_a", "set": ["hb_me_a"], "to": "hb_me_a" },
		{ "t": "Something's bothering you.", "if": "!hb_me_asks", "to": "hb_me_b" },
		{ "t": "Who do you think is at the door?", "if": "!hb_me_c", "set": ["hb_me_c"], "to": "hb_me_c" },
		{ "t": "Break a leg.", "if": "!hb_me_leg", "set": ["hb_me_leg"], "to": "hb_me_leg" },
		{ "t": "I'll let you practise.", "to": "hb_me_bye" }] }
	n["hb_me_a"] = { "who": "meanwhile", "t": "She lets people in. That's all she does, really. Thirty years, and nothing much ever happens, and there's somebody at the door, and she says 'come in' before she's even asked who it is. I'm not like that at all. I hold my breath and pretend that I'm out. ...And then it's a quarter to seven, and I'm her, and I'm not frightened of anybody.", "to": "hb_me_hub" }
	n["hb_me_b"] = { "who": "meanwhile", "t": [
		"You're not supposed to say it. It's only... on a Tuesday, in the twelfth year, somebody drops a cup. And she laughs. And it isn't Maud's laugh. It's somebody else's laugh, for just a second. And then it's Maud again.",
		"I've done that laugh for nineteen years, and I've got it exactly. And I've started to think, whose was it? ...What if there was somebody BEING her? The way that I am?"], "to": "hb_me_b1" }
	n["hb_me_b1"] = { "branch": [["harbour==left", "hb_me_b3"], ["", "hb_me_b2"]] }
	n["hb_me_b3"] = { "who": "meanwhile", "set": ["hb_me_asks", "rh_me"], "t": "You'd know. You're from there. No, don't tell me! I asked it out loud, once, after you'd gone, and nobody fell over. I'd sooner go on wondering for a bit. It has done wonders for the laugh.", "to": "hb_me_hub" }
	n["hb_me_b2"] = { "who": "meanwhile", "set": ["hb_me_asks"], "t": "You'd know. You're from there. No, don't tell me! Not now. I've got to go on in a minute. If it ought to be said, you say it tonight, at the door, so that everyone hears it at once. And if it oughtn't, then... then you'll have thought of something better, I expect.", "to": "hb_me_hub" }
	n["hb_me_c"] = { "who": "meanwhile", "t": "I'm the one who opens it, and I haven't the least idea! The Doctor says that it's her husband, back from sea. Stay Tuned says that it isn't for him to say. My mother thought it was the gas man. She said that in thirty years there'd never once been a gas man, and that it stood to reason.", "to": "hb_me_hub" }
	n["hb_me_leg"] = { "who": "meanwhile", "t": "...WHY?", "to": "hb_me_leg2" }
	n["hb_me_leg2"] = { "who": "quill", "t": "It's an expression, madam. It means that the Ambassador hopes it'll go well. I can't defend it. I've looked into where it comes from, and it only gets worse.", "to": "hb_me_hub" }
	n["hb_me_bye"] = { "who": "meanwhile", "t": "Thank you for sitting down. Most people come in, and say 'CUSHIONS!', and go out again.", "to": "" }
	n["ehb_set"] = { "who": "sys", "t": "The Set goes up nearly to the ceiling. They built it round the place where the wires talked, and polished it, and gave it a front like a cathedral. The dial glows. They don't know that. You could tell them. It's been glowing at an empty room for sixty years, tuned to the exact place on the dial where there isn't anything.", "to": "ehb_set2" }
	n["ehb_set2"] = { "who": "sys", "t": "If you stand close there's a hiss, and it isn't quite steady. It breathes a little. It's only the stars. You can hear why you might keep somebody's place for them.", "to": "" }
	n["ehb_string"] = { "who": "sys", "t": "Balls of knotted string, in every colour, sorted by year. It's the whole of Harbour Street, ten thousand nine hundred and fifty episodes, in knots. One big ball has gone quite grey. 'YEAR SEVEN', it says on the ticket, in raised letters. 'THE ONE WITH THE GOOSE.' It's been handled a good deal more than the others.", "to": "" }
	n["ehb_scarf"] = { "who": "sys", "t": "The end of a scarf, on the arm of a chair, with the needles still in. You follow it with your eyes. It goes along the wall, over a rail, behind the curtains, and out on the other side. It's striped. No two of the stripes go together. It must be the warmest thing for a light year in any direction.", "to": "" }

	# Number Nine.
	n["ehb_crackle"] = { "branch": [["hb_met_crackle", "hb_cr_hub"], ["", "hb_cr_1"]] }
	n["hb_cr_1"] = { "who": "sys", "t": "It's raining in the kitchen. It takes you a moment to find out why. Somebody small, in a sou'wester, is standing on a box, and pouring dried peas very slowly from one tin tray on to another.", "to": "hb_cr_2" }
	n["hb_cr_2"] = { "who": "crackle", "set": ["hb_met_crackle", "j:hb_p_crackle"], "t": [
		"Shh, it's drizzle. I'm bringing it on for tonight. You can't just START rain, people get a shock. ...There. That's set in. I'm Crackle. I do the noises. ALL the noises. I did a cavalry charge once by myself, and I was eight.",
		"I like your boots. The left one's got a stone in it. Don't take it out."], "to": "hb_cr_hub" }
	n["hb_cr_hub"] = { "who": "crackle", "t": "What d'you want to know? I can talk and do hooves.", "ch": [
		{ "t": "Can I have a go at the noises?", "if": "!mg_cues", "to": "!mini:cues>hb_cr_after" },
		{ "t": "Can I have another go?", "if": "mg_cues", "to": "!mini:cues>hb_cr_after" },
		{ "t": "Do you know that it's a story?", "if": "!hb_cr_a", "set": ["hb_cr_a"], "to": "hb_cr_a" },
		{ "t": "Who do you think it was, on the step?", "if": "!hb_cr_door", "to": "hb_cr_door" },
		{ "t": "What's the hardest one?", "if": "!hb_cr_b", "set": ["hb_cr_b"], "to": "hb_cr_b" },
		{ "t": "I'll mind the rain.", "to": "hb_cr_bye" }] }
	n["hb_cr_after"] = { "branch": [["mg_cues>=15", "hb_cr_g"], ["", "hb_cr_n"]] }
	n["hb_cr_g"] = { "who": "crackle", "t": "That was GOOD! You did the door when it was the DOOR! You'd be surprised how many people do the door when it's the horse. You can be my deputy. There's no hat.", "to": "hb_cr_hub" }
	n["hb_cr_n"] = { "who": "crackle", "t": "She went out on a horse, then, and came back in down a chimney. It's all right! We had a year like that. People still talk about it. You just say, 'What strange weather we're having.'", "to": "hb_cr_hub" }
	n["hb_cr_a"] = { "who": "crackle", "t": "'Course it is. It's pretend. I do the RAIN. ...You still get wet, though. Everyone out there gets their collars up. I've felt them. Why, did you think that they didn't know? The big ones all know. They only don't like to say it, in case one of the others doesn't.", "to": "hb_cr_hub" }
	n["hb_cr_door"] = { "who": "crackle", "set": ["hb_cr_door"], "t": [
		"I know who it was. Nobody ever asks me. You just listen to the knock. It's in the string. Knock, knock... KNOCK. There's a gap. If it was her husband he'd have a key. If it was the gas man he'd go bang bang bang.",
		"It's somebody who's come a really long way, and they've got the address written down, and they aren't sure it's the right house. That's what the gap is. That's them checking."], "to": "hb_cr_hub" }
	n["hb_cr_b"] = { "who": "crackle", "t": "Somebody not saying anything. You'd think that you'd just do nothing. But nothing sounds like nothing. You have to do a cup. You put it down on the saucer, ever so slowly, like you've thought of something. Then everybody goes, 'Ohh.'", "to": "hb_cr_hub" }
	n["hb_cr_bye"] = { "who": "crackle", "t": "Not too hard. It's a THURSDAY.", "to": "" }
	n["ehb_props"] = { "who": "sys", "t": "Four half coconuts, five bells in order of size, and a book that's only for shutting. Everything on the table has a raised label. 'HORSE.' 'BIGGER HORSE.' 'TEA.' 'BAD NEWS.' You pick up BAD NEWS. It's a teaspoon, on a string, and you tap it. It's quite true. You put it down again.", "to": "" }
	n["ehb_wind"] = { "who": "sys", "t": "A drum with slats, and canvas stretched over it, and a handle. You turn it. A cold wind gets up in the kitchen. You turn it faster, and somewhere out in the street a voice says, 'Ooh, it's a wild night,' and you hear several people pulling their coats round them.", "to": "" }
	n["ehb_thunder"] = { "who": "sys", "t": "A sheet of tin, as tall as you are, hung from a rail. The label says: 'THUNDER. ASK CRACKLE.' Underneath, in the same letters, only smaller: 'SAID NO.'", "to": "" }
	n["ehb_kettle"] = { "who": "sys", "t": "Everything else in this kitchen is pretending. The kettle's real. It's hot. They found out quite early on that you could fake a horse, and an ocean, and a train going away; but if you want people to believe in a kitchen, somebody has to be making tea.", "to": "" }
	n["ehb_door9"] = { "branch": [["hb_met_crackle", "hb_d9_b"], ["", "hb_d9_a"]] }
	n["hb_d9_a"] = { "who": "sys", "t": "The other side of the yellow door. There's a mat on it, a hook with one coat, and a worn place on the boards where somebody has stood, every evening for sixty years, with a hand on the latch.", "to": "" }
	n["hb_d9_b"] = { "who": "crackle", "t": "That's THE door. Don't open it! It's not till the end. Meanwhile does it. I do the latch, and she does the opening, and then nobody does anything.", "to": "" }

	# A quarter to seven.
	n["hb_pf_0"] = { "branch": [["!hb_letter", "hb_pf_q"], ["", "hb_pf_1"]] }
	n["hb_pf_q"] = { "who": "quill", "set": ["hb_letter"], "t": [
		"Ambassador. Before they start. There's something that I ought to have said when we landed. When the serial stopped, my second ambassador wrote and asked them who was at the door. The writer answered: a person called Ida Marsh. And my ambassador never opened it. She said that she'd sooner wonder.",
		"It was in the drawer, with the spare fuses. It has been there for fifty-nine years. I've brought it out with me. I don't say that you should. I only say that I've got it."], "to": "hb_pf_1" }
	n["hb_pf_1"] = { "who": "sys", "bg": "harbour_quarter", "t": [
		"The hall fills up. There must be four hundred of them. They sit down on the cushions with their backs very straight and their ears all turned the one way. Nobody coughs. On the stroke of a quarter to seven the only sound on that whole moon is the hiss of the Set.",
		"Stay Tuned steps forward, and puts two fingers to his bow tie."], "to": "hb_pf_2" }
	n["hb_pf_2"] = { "who": "tuned", "bg": "harbour_quarter", "t": "Good evening. This is Harbour Street, where nothing much ever happens. Tonight: a wet Thursday. The Doctor has called in, and won't stop. Maud has the kettle on.", "to": "hb_pf_3" }
	n["hb_pf_3"] = { "who": "asyou", "bg": "harbour_quarter", "t": "'Well, Maud, as you know, I can't stay.' I'm sitting down. 'It's a filthy night. There won't be a soul about.'", "to": "hb_pf_4" }
	n["hb_pf_4"] = { "who": "meanwhile", "bg": "harbour_quarter", "t": "'There's always somebody about, Doctor. It's only that they don't always knock.'", "to": "hb_pf_5" }
	n["hb_pf_5"] = { "who": "sys", "bg": "harbour_quarter", "t": "And the odd thing is that it's good. It's a kitchen. It's raining. Crackle sets down a cup on a saucer, as if somebody had thought of something, and four hundred people sigh. You find that you've turned your collar up.", "to": "hb_pf_6" }
	n["hb_pf_6"] = { "branch": [["hb_q_does", "hb_pf_gate"], ["", "hb_pf_nogate"]] }
	n["hb_pf_gate"] = { "who": "sys", "bg": "harbour_quarter", "t": "Footsteps. Gravel. Then Crackle looks round, and nods. Quill comes forward into the light, which only you can see it do, and opens a panel in its left side, very slowly. It's a gate. It's the gate. It has wanted oil for ninety years. All over the hall people reach out and take hold of the hand of whoever's next to them.", "to": "hb_pf_7" }
	n["hb_pf_nogate"] = { "who": "sys", "bg": "harbour_quarter", "t": "Footsteps. Gravel. Then there's a small gap, where there ought to be something else, and all the ears in the hall tilt, very slightly. '...A gate,' says Stay Tuned, kindly. 'That wants oil.'", "to": "hb_pf_7" }
	n["hb_pf_7"] = { "who": "sys", "bg": "harbour_quarter", "t": "Knock. Knock. And a gap. And knock.", "to": "hb_pf_8" }
	n["hb_pf_8"] = { "who": "tuned", "bg": "harbour_door", "t": "Maud put down the pot. She went to the door, and she opened it. And there, on the step, was", "to": "hb_pf_9" }
	n["hb_pf_9"] = { "who": "sys", "bg": "harbour_door", "t": [
		"And there it stops. Nobody moves. The rain goes on, and then the rain leaves off as well. Meanwhile is standing in the doorway with the light behind her, and her hand still on the latch.",
		"Stay Tuned breathes in."], "to": "hb_pf_10" }
	n["hb_pf_10"] = { "who": "sys", "bg": "harbour_door", "t": "Four hundred pairs of ears turn, all together, towards you.", "ch": [
		{ "t": "Quill. Open the letter.", "set": ["harbour=ida"], "to": "hb_oi_1" },
		{ "t": "(Nudge Crackle forward, on to the step.)", "if": "hb_cr_door", "set": ["harbour=child"], "to": "hb_oc_1" },
		{ "t": "It was a story. Some people on Earth made it up.", "if": "hb_me_asks", "set": ["harbour=true"], "to": "hb_ot_1" },
		{ "t": "(Go round to the step, and knock.)", "set": ["harbour=you"], "to": "hb_oy_1" }] }

	# The letter.
	n["hb_oi_1"] = { "who": "sys", "bg": "harbour_door", "t": "It's a long time before Quill does anything. Then there's a very small tearing sound. In that hall it's as loud as a tree coming down.", "to": "hb_oi_2" }
	n["hb_oi_2"] = { "who": "quill", "bg": "harbour_door", "t": [
		"'Dear Ambassador. How kind. I've had two letters about it, and the other one was from my mother. They told us on the Thursday, at ten to seven, in the corridor. I hadn't written the Friday. I was going to do it on the train.",
		"'So I never knew who it was. I was rather hoping that I'd find out. But I'd not like you to be left standing there, so I've done it now. It took me twenty minutes. I cried the whole time, which is a thing you can only do on radio.'"], "to": "hb_oi_3" }
	n["hb_oi_3"] = { "who": "quill", "bg": "harbour_door", "t": "'And there, on the step, was everybody. All of the ones who'd been listening. They went right down the path, and out of the gate, and away along the harbour, in the wet, further than she could see. And nobody knew what to say. So Maud said it.'", "to": "hb_oi_4" }
	n["hb_oi_4"] = { "who": "sys", "bg": "harbour_door", "t": "Quill holds the page out to Meanwhile. Then it remembers. It leans over, and says the last line to her, very quietly, and she listens to it with her whole head. She wipes her hands on her apron. She turns to the hall.", "to": "hb_oi_5" }
	n["hb_oi_5"] = { "who": "meanwhile", "bg": "harbour_door", "t": "'Oh! It's YOU. I THOUGHT I could hear somebody. ...Well, don't just stand there. Come in, come in. The kettle's on.'", "to": "hb_oi_6" }
	n["hb_oi_6"] = { "who": "sys", "bg": "harbour_door", "t": "Nobody claps. They don't know that you're supposed to. One by one four hundred people get up off their cushions, and go round to the front, and wipe their feet, and come in.", "to": "hb_oi_7" }
	n["hb_oi_7"] = { "who": "quill", "t": "She'd got it right, Ambassador. My second. I've just remembered something that she used to do. When it was over, every night, she'd say, 'Good night, all of us.' I thought that it was only a slip.", "to": "hb_end" }

	# The child's.
	n["hb_oc_1"] = { "who": "sys", "bg": "harbour_door", "t": "You put a hand between Crackle's shoulders. That's all. Crackle looks up at you, or listens up at you, and puts down the coconuts. The boots go round to the front, in the gravel. There's nobody left to do the footsteps, so they simply are footsteps.", "to": "hb_oc_2" }
	n["hb_oc_2"] = { "who": "sys", "bg": "harbour_door", "t": "Knock. Knock. ...Knock.", "to": "hb_oc_3" }
	n["hb_oc_3"] = { "who": "crackle", "bg": "harbour_door", "t": "Um. Hello. I've come a really long way. I had it written down, but it got wet. ...I wasn't sure if this was the right house. Is it?", "to": "hb_oc_4" }
	n["hb_oc_4"] = { "who": "sys", "bg": "harbour_door", "t": "It isn't in the string. There's nothing in the string after this. You can hear Meanwhile find that out. You hear her breathe in, just the way that Stay Tuned's grandmother must have done. And then she lets it go again, and it's a laugh. It isn't Maud's laugh. It's one that you've never heard before.", "to": "hb_oc_5" }
	n["hb_oc_5"] = { "who": "meanwhile", "bg": "harbour_door", "t": "It is now. ...You're soaked! Give me that hat. Doctor, budge up. Somebody get another cup, there's one more of us.", "to": "hb_oc_6" }
	n["hb_oc_6"] = { "who": "tuned", "bg": "harbour_door", "t": "...And, and so they, so there was... I don't KNOW what they did next! I don't know what comes NEXT! Oh, my goodness! Listeners! Stay... stay TUNED!", "to": "hb_oc_7" }
	n["hb_oc_7"] = { "who": "quill", "t": "She used to say the same, about the knock. My second. She said, 'It's somebody who isn't sure.' I had forgotten that. The letter's still in my drawer, Ambassador. I thought that I'd mind not knowing what was in it. I find that it's been answered.", "to": "hb_end" }

	# The truth.
	n["hb_ot_1"] = { "who": "sys", "bg": "harbour_door", "t": "You tell them. There was a room, with egg boxes on the walls. There was a woman with a script, and a man who smoked, and a tray of gravel. There was no street. There was never any Maud. They came to work on the tram, and did it as well as they could, and one Thursday somebody told them to stop.", "to": "hb_ot_2" }
	n["hb_ot_2"] = { "who": "sys", "bg": "harbour_door", "t": "You've delivered bad news before, and you know what the quiet afterwards is like. This isn't that one. It goes on for some time. Then, from beside the yellow door, there's a voice, and it isn't using any of its announcing.", "to": "hb_ot_3" }
	n["hb_ot_3"] = { "who": "tuned", "bg": "harbour_door", "t": "...You mean that she hasn't been standing there? All this time? In the draught?", "ch": [
		{ "t": "No. She was never cold. Nobody was.", "to": "hb_ot_4" },
		{ "t": "She went home that night, and had her supper.", "to": "hb_ot_4" }] }
	n["hb_ot_4"] = { "who": "tuned", "bg": "harbour_door", "t": "Oh, thank goodness. Oh, thank GOODNESS. Sixty years! I've not had one night's sleep! ...I'll finish the scarf for somebody who's got a neck.", "to": "hb_ot_5" }
	n["hb_ot_5"] = { "who": "meanwhile", "bg": "harbour_door", "t": "So there WAS somebody being her. And she dropped a cup, and it made her laugh. ...I've been doing a real person's laugh. For nineteen years. I've been keeping it for her. Does she know?", "to": "hb_ot_6" }
	n["hb_ot_6"] = { "who": "asyou", "bg": "harbour_door", "t": "As you... no. Do you know, I don't think that anybody did know that! One moment. If they made it up, on an ordinary Tuesday, in a room... then ANYBODY could. Couldn't they? Somebody could simply make up a Friday.", "to": "hb_ot_7" }
	n["hb_ot_7"] = { "who": "sys", "bg": "harbour_door", "t": "It goes back through the hall like a wind. 'A Friday.' 'A FRIDAY?' 'What would you have in it?' Within about a minute there are four hundred people talking at once, and as far as you can make out, every one of them has a goose.", "to": "hb_ot_8" }
	n["hb_ot_8"] = { "who": "quill", "t": "I had thought that you'd break it, Ambassador. I'd got ready to be very tactful, on the way home. I've still got the letter. I believe that I'll let it alone. My second would have liked four hundred answers a good deal better than one.", "to": "hb_end" }

	# You.
	n["hb_oy_1"] = { "who": "sys", "bg": "harbour_door", "t": "You go out by the side, and round to the front, and there you are on the step, in the light, in your good boots, with a stone in the left one. Everybody listens to you arrive. You haven't any idea who you are.", "to": "hb_oy_2" }
	n["hb_oy_2"] = { "who": "sys", "bg": "harbour_door", "t": "Meanwhile hasn't let go of the latch. She's gone quite white round the nose. '...Yes?' says Maud Pettifer. 'Can I help you?'", "ch": [
		{ "t": "I've come about the room. If it's still going.", "set": ["hb_part=lodger"], "to": "hb_oy_lodger" },
		{ "t": "It's about the gate. I've come to see to it.", "set": ["hb_part=gate"], "to": "hb_oy_gate" },
		{ "t": "I was only passing. I saw your light on.", "set": ["hb_part=passing"], "to": "hb_oy_passing" }] }
	n["hb_oy_lodger"] = { "who": "meanwhile", "bg": "harbour_door", "t": "The room? But I never put a card up for the... I only THOUGHT about it. I only thought it this morning, when I was doing the stairs. ...It's at the back. It gets the sun. You'd better come in and meet everybody.", "to": "hb_oy_3" }
	n["hb_oy_gate"] = { "who": "meanwhile", "bg": "harbour_door", "t": "The GATE? Thirty years I've been on at them about that gate! ...No. No, do you know, leave it. I'd not hear people coming. But you've had a wasted journey, and you're wet through. You'd better come in.", "to": "hb_oy_3" }
	n["hb_oy_passing"] = { "who": "meanwhile", "bg": "harbour_door", "t": "'Only passing.' Nobody's only passing. It's a dead end. ...'Saw your light on.' I don't know what that means. It's a lovely thing to say. Come in, come in, you'll catch your death.", "to": "hb_oy_3" }
	n["hb_oy_3"] = { "who": "sys", "bg": "harbour_door", "t": "So you go in. The Doctor stands up, and says that he's standing up. Somebody gives you a cup, and it's got real tea in it. You have four more lines, and two of them are 'Thank you'. When the knocker of Number Nine shuts behind you, four hundred people let out a breath that they had been holding since before you were born.", "to": "hb_oy_4" }
	n["hb_oy_4"] = { "who": "tuned", "bg": "harbour_quarter", "t": "...And that was Harbour Street. Where, tonight, something did. The part of the Stranger was played by, by... no. No, I don't think that we'll say. Good night, listeners. Good NIGHT.", "to": "hb_oy_5" }
	n["hb_oy_5"] = { "branch": [["hb_q_does", "hb_oy_q1"], ["", "hb_oy_q2"]] }
	n["hb_oy_q1"] = { "who": "quill", "t": "You were very good. You came in a shade early on 'thank you'. ...That's the two of us in it now, Ambassador. You and I. I should like to have told her that. 'I did the gate,' I'd have said. 'On the night.'", "to": "hb_end" }
	n["hb_oy_q2"] = { "who": "quill", "t": "You were very good. You came in a shade early on 'thank you'. ...I'd have liked to tell her, you know. My second. All that wondering, and it turns out to have been somebody that I work with.", "to": "hb_end" }

	n["hb_o_left"] = { "who": "sys", "bg": "harbour_moon", "t": "You go at twenty to seven. They come out to the end of the gravel to hear you off, and they say 'ENGINES!' and 'GOING AWAY!' and 'GOODBYE!', and every bit of it is as cheerful as can be. On the long-range set, for most of an hour, there's rain, and a kitchen, and somebody knocking. Then there's only the hiss.", "to": "hb_o_left1" }
	n["hb_o_left1"] = { "branch": [["hb_letter", "hb_o_left2"], ["", "hb_o_left3"]] }
	n["hb_o_left2"] = { "who": "quill", "t": "It was their door. ...I've got that letter still. I had it in my hand, just now. I'd told you all about it, and I still didn't say, 'What about the letter?' I think that perhaps I know why.", "to": "hb_end" }
	n["hb_o_left3"] = { "who": "quill", "t": "It was their door. ...I ought to have told you. My second ambassador wrote to them, once, to ask who it was. There was an answer, and she never opened it. It's in the drawer with the spare fuses. I had it in my hand, just now. I don't know why I didn't mention that sooner. I think that perhaps I do.", "set": ["hb_letter"], "to": "hb_end" }
	n["hb_end"] = { "who": "sys", "bg": "harbour_moon", "t": "The Wren lifts off from Harbour Street with great care, so as to make a good noise. Behind you, small and yellow on the dark, there's a row of lamps that nobody down there knows is lit. Quill has left them a note about the oil. It's in raised letters.", "to": "!end:harbour" }
	return n

static func ending(_w: String, s: Dictionary) -> Dictionary:
	var c: Array = []
	var o := str(s.get("harbour", "left"))
	var title: String = str({ "ida": "The Kettle's On", "child": "Is This the Right House?", "true": "Somebody Made Up a Friday", "you": "A Small Part" }.get(o, "A Draught"))
	match o:
		"ida":
			c.append(["sys", "They still do it every evening, at a quarter to seven. They've gone back to the beginning. But it's got an end now, and they know what it is, and it has made all the rest sound different. Nobody's waiting any longer. They're only listening.", "harbour_quarter"])
			c.append(["sys", "On Earth, in a flat with too many books in it, a woman called Ida Marsh is ninety-six. A letter comes, by courier, with a hole in it where a stamp should be. She reads it standing up. Then she looks for a pencil.", "harbour_door"])
		"child":
			c.append(["sys", "The Stranger has a name now. It took them eleven episodes to get round to asking. There's a sixth chair at the table at Number Nine, and nobody has the smallest idea what's going to happen on Monday. Stay Tuned says that he hasn't been so frightened since he was six, and he wouldn't miss it for anything.", "harbour_door"])
			c.append(["sys", "Crackle still does the noises. There's a deputy, for the evenings when you can't be the rain and be out in it.", "harbour_quarter"])
		"true":
			c.append(["sys", "On the Friday there was a goose. On the Saturday there were two. By the end of the month there were nine different Harbour Streets, all on at once, in different corners of the hall, and one of them was set at sea. The quarrels have been magnificent.", "harbour_quarter"])
			c.append(["sys", "The scarf went round everybody. It went round the whole hall, one evening in the cold season, all four hundred of them, with a bit left over. They've kept a cushion at the front for somebody who came to work on the tram.", "harbour_quarter"])
		"you":
			c.append(["sys", str({ "lodger": "The Stranger took the room at the back. They're hardly ever in it. 'Away on business,' says Maud, every few weeks, and she dusts it, and leaves the lamp on.", "gate": "The Stranger comes about the gate. They come every spring, now, and never get round to it. There's cake.", "passing": "'Only passing,' people say to one another now on Harbour Street, when they've come round specially. It has got a laugh every time." }.get(str(s.get("hb_part", "")), "The Stranger had a cup of tea, and stopped for an hour, and was very well thought of.")), "harbour_door"])
			c.append(["sys", "They've kept the part open. It's in the string: a gap, about as long as somebody wiping their feet. Nobody else is allowed to do it.", "harbour_quarter"])
		_:
			c.append(["sys", "They did it as far as the door. They waited for a little while, to be polite. Then somebody said, 'Good evening, and welcome to Harbour Street,' and they began again. It'll be thirty years. It isn't so very long. They've got someone to keep a place for.", "harbour_quarter"])
	var red := str(s.get("hb_red", ""))
	if red != "":
		c.append(["sys", str({ "warm": "They've put a stove behind the door of Number Nine. If you hold your hand out as you come up the path you can tell that it's red.", "loud": "There's a new knocker on Number Nine. It's the size of a dinner plate, and it can be heard on the far side of the moon. 'RED!' they say, whenever it goes, with great satisfaction.", "owned": "The Doctor has a new line in the third year. 'The door's red,' says Maud. 'As you know,' he used to say. Now he says, 'I don't, quite. Tell me about it?' It always gets a hush." }.get(red, "")), "harbour_moon"])
	var gate: bool = s.get("hb_q_does", false) and o != "left"
	c.append(["quill", "They've asked me for a recording, Ambassador. Of the gate. I've sent them nine. I did them in the hold last night, with the door shut. You may have heard something. I'd be obliged if you'd say that it was the drive." if gate else "I tried the hinge last night, Ambassador, when you were asleep. It still does it. I thought that somebody ought to know.", "space_transit"])
	c.append(["sys", "And a few evenings later, at a quarter to seven, the long-range set gives a crackle, and clears its throat.", "space_transit"])
	var lines := [
		"On the step: " + str({ "ida": "everybody who had been listening", "child": "somebody who wasn't sure it was the right house", "true": "whoever they'd like it to be", "you": "you" }.get(o, "you never heard")),
	]
	if red != "":
		lines.append("Red: " + str({ "warm": "warm, like a stove", "loud": "the one that you hear first", "owned": "hard to say" }.get(red, "")))
	lines.append("The gate: " + ("played by Quill" if gate else "oiled"))
	lines.append("The letter: " + ("opened" if o == "ida" else "still in the drawer, with the fuses"))
	return { "cards": c, "lines": lines, "head": "HARBOUR STREET", "title": title, "scene": "harbour_door" if o != "left" else "harbour_moon" }
