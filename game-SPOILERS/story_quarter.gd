extends RefCounted

# A quarter to seven, aboard the Wren: what comes over the long-range set once Harbour Street
# has been called on. One episode for each of the six big worlds, told as something that
# happened on the doorstep of Number Nine, and it goes the way that you made it go. Also the
# supper, the letter, the thing on the sideboard and the last word on Harbour Street.
#
# State: qt_<world> once its episode has been heard, qt_met after the first evening,
# qt_f1 to qt_f3 the fillers, sup_harbour, lt_harbour.

const Supper = preload("res://story_supper.gd")
const BG := "harbour_quarter"

# world: [the title, how it begins, how it goes (by how the world was left), who says so, what Quill says after]
const EPISODES := {
	"sedge": ["The Tap", "Number Seven and Number Eleven share a cold tap, out at the back. Tonight there's only enough in it for one bucket. And here they both are on the step, with a bucket each, and they've asked Maud.", {
		"dry": "'She's got all those stairs to do,' said Maud at last. 'Let her fill hers.' So Number Eleven filled her bucket. Number Seven went home with a dry one. She was very civil about it. She hasn't been round since.",
		"flood": "'She's got the little ones,' said Maud at last. 'Let her fill hers.' And you never heard such a noise as the little ones made in that bath. Number Eleven went in and counted her jugs. You could hear her counting.",
		"machine": "It turned out that there was something stuck in the pipe. The Doctor got it out with a spoon, and the water came for everybody. They stood on either side and listened to it run. Neither of them could think of a thing to say to the other.",
		"joint": "It turned out that there was something stuck in the pipe. And they got it out themselves, the two of them, since neither would let the other one hold the spoon. They've both kept the spoon. It's a week each.",
		"shared": "'Half each,' said Maud, 'and you can argue over the drips.' Well, they did. They argued until the lamps were lit. They're out there every morning now, arguing over the drips. Number Seven has started bringing a chair.",
		"meridian": "Then a gentleman came by, about the tap. He'd a lovely pen. The water comes at four now, and they've a little book each, and he puts a tick in it. It's always right, the book. You'd think that they'd like it more.",
		"hid": "The Doctor knew what was stuck in the pipe. He had it in his pocket. He stood there on the step with his hand round it, and he talked about the weather.",
	}, "tuned", "They ask me what everything sounded like. I send them our reports, with the names left out, and they write back: 'But what did it SOUND like?' I've had to go through all of it again, Ambassador. I had never once put that down."],
	"oum": ["The Trumpet", "Somebody at Number Five has bought a trumpet, and it's done the children no end of good. They can all count to eight. Only now nobody up at the top end can hear the sea. They've come to the door about it. They're very quiet people. It took Maud a while to notice that they were there.", {
		"hood": "'Put a sock in it,' said Maud. She meant it kindly, and she'd brought the sock. So now there's a trumpet; and if you stand at the gate, and hold your breath, then just behind the trumpet there's the sea.",
		"own": "So the whole street had a meeting about whether to put a sock in it. It's still going on. The sock's been in for a month. Nobody likes to mention it, because of the biscuits.",
		"hood_half": "'Put a sock in it,' said Maud. Some of them did. And some of them said that they'd like to hear anyone make them. You can tell just where you are, now, in the dark. It goes sock, trumpet, trumpet, sock.",
		"dark": "So there isn't any trumpet after tea. You can hear the sea all the way up the street. Number Five gets a quarter of an hour each evening, and plays very fast, with one ear on the clock.",
		"gift": "So the Doctor sent away for a machine. You stand it on the wall, and it takes the trumpet out of the air. It hums. There's somebody sits beside it every night, in case it ever stops.",
		"wrong": "'It isn't the trumpet,' said the Doctor, who was quite certain. 'It's the sea that has gone off.' So they all played louder, to cheer it up. Then one night somebody stopped to get their breath, and they heard.",
		"kesh": "And there on the step was a man with a tray of ear plugs. They're a very fair price, by the month. So half the street can't hear the trumpet now, and can't hear the sea, and can't hear him when he comes round for the money.",
	}, "tuned", "It wasn't a trumpet. I told them that it was a light. There was a very long pause on the line, and then they asked me whether I'd mind if it was a trumpet."],
	"kiln": ["Number Eight", "Seven, Nine, Eleven, Thirteen. Nobody had ever asked. And then they took up the floor of the chapel hall, for the damp, and under it there was a tin box, full of somebody's letters. And they were all of them addressed to Number Eight.", {
		"names": "They read the names out on the step, one every night, whether it's raining or it isn't. 'It isn't much,' said Maud. 'It's only what they were called.' They're still a long way from the end.",
		"reading": "They read them out in the hall, all in one go. Old Mr Bell got up and shouted that it was lies, and slammed the door. And at ten o'clock that night there were footsteps, all by themselves, going down to where Number Eight was.",
		"alone": "They thanked the lady who had found it. And they've moved her somewhere nice. There's a garden. They say that she sits with her back to it.",
		"year": "'Give me a year,' said the chairman of the hall, 'and I'll read it out myself.' Maud put it on the calendar. He goes down to where Number Eight was, most evenings, and you can hear him practising.",
		"assembly": "Somebody sent them a long letter about it, from the council. They were very offended. They've hung it up in the hall, in a frame, so that everybody can be offended. There's generally someone stood in front of it, moving their lips.",
		"exodus": "And then there was a knock, and there on the step were the ones from Number Eight. There were hundreds. They'd been under the floor the whole time. 'We're not stopping,' they said. 'We're going out. We've never had an out.'",
		"sealed": "They put the box back. They put the boards down over it, and then a rug. It's a lovely rug. If you stand on it, you can feel a draught.",
	}, "meanwhile", "They did that one without any noises. I asked them about it. They said that Crackle had told them it wasn't that sort. You just put down a cup, and then you leave it."],
	"halcyon": ["Somebody Singing", "There's somebody singing, out past the gate. It's every night, about bedtime, and it's ever so sad, and it's ever so nice. And all the way down Harbour Street the children have started getting up in their sleep, and going to the door to listen.", {
		"duet": "'Well, of course it's sad,' said Number Thirteen, who's ninety. 'That's only the one half of it. It wants somebody on the other part.' And she went out there, in her slippers, and SANG at it.",
		"bridge": "So they let the children answer it. Nobody else could make it out. In the morning the children had got a new word. They wouldn't say what it meant. They only said it to one another, and fell about.",
		"asked": "So Maud put on her coat, and went out to the gate. 'Would you mind, love?' she said. 'It's only that they're so little.' And it stopped. It's been so quiet since, that people keep on going out to see if it's all right.",
		"silence": "So the Doctor put felt round all the doors. You can't hear a thing. The children sleep straight through. Nobody can say if it's still out there. Nobody has liked to go and ask.",
	}, "tuned", "They hardly changed that one at all. They wrote to say so. 'We expect that yours was more complicated,' they said. I started on a reply. I've put it away again. It wasn't, very."],
	"gala": ["Darts for the Doorstep", "There's a family at Number Three who are only so high. The brewery says that the doorstep isn't theirs. They're to play darts for it, Thursday, at the Anchor. And the board at the Anchor is up where the brewery likes it.", {
		"champion": "So Maud threw for them. She got it in one. They carried her home, and sang, and they've put her picture up. 'I'd sooner that they'd had a go,' said Maud to the cat, in the scullery, where nobody could hear.",
		"own": "'I'm no good at darts,' said Maud. It was a lie. She used to play for the harbour. 'You do it.' So the smallest one of all got up on a box; and it went very quiet; and, well. They've still got the doorstep.",
		"rules": "'Why's the board up there?' said Maud. Nobody knew. It had always been up there. So they moved it down a bit. And do you know, it turned out that half the street could play.",
		"lease": "They didn't win. They didn't quite lose. They can stop on that doorstep for so much a week, and it's all down in a book. They've got a tally chalked up behind the door. 'Ninety-eight to go,' they say, and then they put the kettle on.",
		"lost": "They lost. They were ever so good about it. They've got a number on the door now, in enamel. But if you feel along underneath, down where you'd have to be quite small to do it, somebody has scratched the name back in.",
	}, "asyou", "I told them about your face, Ambassador, while the result was being read out. I hope that you don't mind. They wanted to know what it had done. I said that it had made a small noise, through the nose."],
	"verdance": ["The Wall", "There's something in the wall of Number Nine. Tap, tap, tap. It's been there for weeks. 'As you know, Maud, that's a pipe,' said the Doctor. He'd like the wall down. It'd make a lovely big room.", {
		"recognised": "Maud knocked on the wall. Three times. There was a bit of a wait, and then it knocked back. Four. 'Pipes can't count,' said Maud. 'Not on purpose.' And she got down another cup.",
		"shaky": "Maud knocked three times. It knocked back. Maud says that it was four. The Doctor makes it three, and a creak. But he hasn't said any more about the wall; and one evening they came in and caught him with his ear against it.",
		"stay": "'I don't know what it is,' said Maud, 'and nor do you. And nobody's touching that wall until we do.' So there it is. Last week somebody left a biscuit on the skirting board. It's gone. Nobody's saying anything.",
		"cleared": "So they had the wall down. It was a pipe. It IS a lovely big room. There was a bit of a nest behind there, with nobody in it. Maud's quite sure that it was a pipe. She stands in there sometimes, in the evening, and knocks.",
	}, "meanwhile", "They sent that one back to me, twice. They said that they couldn't make out where the difficulty was. 'It KNOCKED,' they said. I read them the ruling. They listened to it very politely. 'Yes,' they said. 'But it knocked.'"],
}

static func nodes() -> Dictionary:
	var n := { }
	# The set, when you're between places.
	n["qt_set"] = { "who": "sys", "t": "The long-range set. By the clock on the wall it's a quarter to seven. It generally is, when you happen to be passing. Quill has put a cushion on the floor. It's put one there for itself, as well.", "ch": [
		{ "t": "Harbour Street.", "to": "qt_go" },
		{ "t": "Play the messages.", "to": "comms_home" },
		{ "t": "Leave it.", "to": "" }] }
	n["qt_go"] = { "branch": [["qt_met", "qt_next"], ["harbour==ida", "qt_first_i"], ["harbour==left", "qt_first_l"], ["", "qt_first"]] }
	n["qt_first"] = { "who": "quill", "set": ["qt_met"], "t": [
		"There's something that I ought to tell you before it starts. They've got to do a new one every night, now, and by the third week they had used up the goose. They asked me if I'd ever heard of anything happening. I said that I had heard of one or two things.",
		"I've left out all the names. I don't think that anybody would know."], "to": "qt_next" }
	n["qt_first_i"] = { "who": "quill", "set": ["qt_met"], "t": [
		"There's something that I ought to tell you before it starts. Ida Marsh has gone back to work. She does one a week, for them. She said that she'd got the kettle and the street, and she only wanted something to happen. I said that I'd heard of one or two things.",
		"I've left out all the names. I don't think that anybody would know."], "to": "qt_next" }
	n["qt_first_l"] = { "who": "quill", "set": ["qt_met"], "t": [
		"I wrote to them, Ambassador, after we'd gone. I said that I was sorry, and that there was a good deal going on. They wrote back and asked, 'Such as what?' So I told them one or two things.",
		"They're halfway through the first year again. But they do something new on a Thursday. I've left out all the names. I don't think that anybody would know."], "to": "qt_next" }
	var next := []
	for w in EPISODES:
		next.append(["%s_done & !qt_%s" % [w, w], "qt_" + w])
	n["qt_next"] = { "branch": next + [["!qt_f1", "qt_f1"], ["!qt_f2", "qt_f2"], ["!qt_f3", "qt_f3"], ["", "qt_f4"]] }
	for w in EPISODES:
		var e: Array = EPISODES[w]
		n["qt_" + w] = { "who": "tuned", "bg": BG, "set": ["qt_" + w], "t": [
			"Good evening. This is Harbour Street, where nothing much ever happens. Tonight: '%s'." % e[0], e[1]], "to": "qt_%s_b" % w }
		var rows := []
		for k in e[2]:
			var when: String = "%s==%s" % [w, k]
			if k == "hid":
				when = "src_back & reg==none & sedge==dry | sedge==flood"
			rows.append([k, when])
			n["qt_%s_%s" % [w, k]] = { "who": e[3], "bg": BG, "t": e[2][k], "to": "qt_%s_q" % w }
		n["qt_%s_b" % w] = { "branch": _order(w, rows) }
		n["qt_%s_q" % w] = { "who": "quill", "t": e[4], "to": "qt_more" }
	var left := []
	for w in EPISODES:
		left.append(["%s_done & !qt_%s" % [w, w], "qt_more_q"])
	n["qt_more"] = { "branch": left + [["", ""]] }
	n["qt_more_q"] = { "who": "quill", "t": "They've saved us one, Ambassador, from when we were busy.", "ch": [
		{ "t": "Budge up, then.", "to": "qt_next" },
		{ "t": "Tomorrow. One a night.", "to": "" }] }
	n["qt_f1"] = { "who": "asyou", "bg": BG, "set": ["qt_f1"], "t": "'Well, Maud, as you know, there's no news tonight.' I'm warming my hands. 'None at all. I walked the whole way round the harbour to make sure of it. It's a lovely evening. I thought you'd want to be told.'", "to": "" }
	n["qt_f2"] = { "who": "crackle", "bg": BG, "set": ["qt_f2"], "t": "Hello! It's me! Everybody's got a cold, so tonight's just noises. This is the harbour. ...This is somebody rowing. ...This is somebody rowing who's FORGOTTEN something. ...This is him going back. Good night!", "to": "" }
	n["qt_f3"] = { "who": "meanwhile", "bg": BG, "set": ["qt_f3"], "t": "'...No, there's nobody been today,' said Maud. 'I've had the door open, too. I expect they'll be a long way off by now, whoever they are. I hope that they've got something hot.' And she put the lamp on, all the same.", "to": "qt_f3b" }
	n["qt_f3b"] = { "who": "quill", "t": "...They don't know what a lamp's for, Ambassador. They asked me, once, what it was that I'd liked about the street. I said that you could see it from a long way off. I didn't think that they had taken any notice.", "to": "" }
	n["qt_f4"] = { "who": "sys", "bg": BG, "t": "There's rain, and a kitchen, and a cup going down on a saucer. Nothing much happens. You both listen to it until the end.", "to": "" }

	# ---------------------------------------------------------------- Supper
	Supper._supper(n, "harbour", "Supper is toast. It was the noise that you both wanted. Quill has stood the old wireless on the end of the table, and laid a place for it.", [
		["harbour==ida", "I'd carried that letter for fifty-nine years, Ambassador. It's a very odd feeling to have an empty drawer. I keep on opening it. There's a fuse in there. I'd forgotten that we had a fuse."],
		["harbour==child", "You only put a hand on the child's back. I've gone through it several times. I don't think that I've ever seen you say less, and I've got you down in the log for four pages."],
		["harbour==true", "I'd thought that they'd be heartbroken. I had my hand on the tissues. And all that he wanted to know was whether she'd been cold. I have been wrong about a good many people, but seldom so pleasantly."],
		["harbour==you", "'I'd come about the room,' or whatever it was that you said. I've played it back. You did a voice, Ambassador. I don't know if you knew that you were doing a voice."],
		["", "They'll be up to about the second week by now. Maud's just had the new linoleum. ...I know how it goes on, you see. I know it all the way to the step."]],
		"Who did she think it was, your second ambassador?", [
		["harbour==ida", "It was written on the back of the envelope. I had never turned it over. It only said, 'Us?' With a question mark. She'd got it, and she'd never told me that she'd got it. I expect she was hoping that I'd ask."],
		["", "She never would say. She'd just look at the door of whatever room we were in. ...I used to think that she was working it out. I believe now that she was only making sure it was on the latch."]], [
		["", "At a quarter to seven neither of you says anything. The wireless ticks as it warms up. Quill leans over, without looking, and does the gate."]])

	# ---------------------------------------------------------------- The post
	n["lt_harbour"] = { "branch": [["harbour==ida", "lt_hb_i"], ["harbour==child", "lt_hb_c"], ["harbour==true", "lt_hb_t"], ["harbour==you", "lt_hb_y"], ["", "lt_hb_l"]] }
	var h := {
		"i": "A letter in pencil, from a flat with too many books in it. 'Dear Ambassador. They tell me that it went down well. I've had nine hundred letters. They're string! I've got a neighbour's boy in to feel them for me. I'm ninety-six, and I've a deadline. I can't thank you enough. I. Marsh.'",
		"c": "A length of string, with a label. 'FROM CRACKLE. FEEL IT.' Quill runs it through its fingers. 'It says, \"I'm in it now. I've got a chair. I did the rain AND I was in the rain. It was COLD.\" And then it's just the one knot, a great many times. I believe that's laughing.'",
		"t": "A parcel. It's a scarf. It's yours; it's about the length of the corridor. The note's in raised letters. 'WE HAVE NINE STREETS NOW AND NOT ONE OF THEM IS TRUE. ISN'T IT MARVELLOUS? S.T.' The stripes don't go together at all. It's extremely warm.",
		"y": "An envelope, stiff, and rather grand. It's your lines. All six of them, on a string, with a ribbon round it. 'IN CASE YOU SHOULD BE PASSING,' says the card. 'WE HAVE NOT RECAST. THERE HAVE BEEN ENQUIRIES.'",
		"l": "A small box. Inside there's a bit of gravel, in cotton wool. 'YOU WILL REMEMBER THIS,' says the note, in raised letters. 'IT WAS UNDER YOUR LEFT BOOT. IT WAS A PLEASURE TO HEAR YOU. DO COME IN, ANY TIME.'",
	}
	for k in h:
		n["lt_hb_" + k] = { "who": "sys", "set": ["lt_harbour"], "t": h[k], "to": "lt_more" }

	# ---------------------------------------------------------------- The sideboard
	n["den_k_harbour"] = { "branch": [["harbour==ida", "den_k_hb_i"], ["", "den_k_hb"]] }
	n["den_k_hb"] = { "who": "sys", "t": "A letter, in a stand made to the measure of it. It's addressed to somebody who hasn't been alive for a long time. It has never been opened. The card says: 'WHO WAS AT THE DOOR.' And, in smaller letters: 'Don't.'", "to": "" }
	n["den_k_hb_i"] = { "who": "sys", "t": "A letter, in a stand made to the measure of it. It's been opened, very neatly, along the top. It's turned round, so that you see the back of the envelope. There's one word there, in an old-fashioned hand. 'Us?'", "to": "" }
	return n

# The special cases have to be asked about before the ordinary ones, and the last is for anybody.
static func _order(w: String, rows: Array) -> Array:
	var first := []
	var rest := []
	for r in rows:
		var to := "qt_%s_%s" % [w, r[0]]
		match r[0]:
			"hid":
				first.push_front([r[1], to])
			"joint":
				first.append(["sedge==shared & sedge_joint", to])
			"shaky":
				first.append(["verdance==recognised & vd_shaky", to])
			"asked":
				first.append(["halcyon==silence & h_silence==asked", to])
			_:
				rest.append([r[1], to])
	rest.append(["", rest[-1][1]])
	return first + rest

static func weave(n: Dictionary) -> void:
	var c := "harbour_done & !sup_harbour"
	var small: Array = n["sup_small"]["ch"]
	small.insert(small.size() - 1, { "t": "Let's talk about Harbour Street.", "if": c, "to": "sup_harbour" })
	n["sup_menu"]["branch"].push_front([c, "sup_menu_s"])
	n["ewr_table"]["branch"].push_front([c, "sup_set"])
	n["sup_hub"]["branch"].push_front([c, "sup_hub_on"])
	var set: Array = n["e_comms"]["branch"]
	set.insert(set.size() - 1, ["loc==space & harbour_done", "qt_set"])
	var ms: Array = n["ms_hub"]["ch"]
	ms.insert(ms.size() - 2, { "t": "Is it a quarter to seven?", "if": "loc==space & harbour_done", "to": "qt_go" })
	var mus: Array = n["ms_music"]["ch"]
	mus.insert(mus.size() - 1, { "t": "Harbour Street: the signature tune.", "if": "harbour_done", "set": ["mus:harbour"], "to": "" })
	var b: Array = n["lt_hub"]["branch"]
	b.insert(b.size() - 1, ["harbour_done & !lt_harbour", "lt_harbour"])
	var m: Array = n["lt_more"]["branch"]
	m.insert(m.size() - 1, ["harbour_done & !lt_harbour", "lt_more_q"])

# For the last page of the story.
static func echo(s: Dictionary) -> Array:
	if not s.get("harbour_done", false):
		return []
	return [["sys", str({
		"ida": "On Harbour Street, at a quarter to seven, somebody opens the door, and it's everybody. They've done it a great many times by now. They still wipe their feet.",
		"child": "On Harbour Street there's a person called the Stranger, who is ten, and isn't a stranger. Nobody has the least idea what happens tomorrow. They can hardly wait.",
		"true": "On Harbour Street it's Friday. There are nine different Fridays, and a goose in every one. An old man in a dinner jacket sleeps right through the night.",
		"you": "On Harbour Street there's a gap in the script, about as long as somebody wiping their feet. They leave it in every night. It's yours." }.get(str(s.get("harbour", "")),
		"On Harbour Street they've got as far as the third year. Maud has just told somebody that the door's red. It'll be a long time yet before anyone knocks.")), "harbour_door"]]
