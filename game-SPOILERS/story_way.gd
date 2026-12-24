extends RefCounted

# Things that happen on the way. The Wren spends days between one place and the next, and
# now and then something turns up. Which, and when, is different on every journey; some of
# them come back later, and remember what was said. None of it touches the story.
#
# State: wy_<id> once it has happened (wn_ is the String's), wa_<id> on which trip, wy_n how
# many trips there have been, wy_last the trip that something last happened on, wy_now what
# is happening on this one ("" for nothing), wy_to where the ship is going. What was
# answered is kept as wq_<id>.

const BG := "space_transit"

# Where nothing turns up on the way: there's enough to be thinking about.
const QUIET := ["kiln", "quiet", "went", "earth", "tessera"]
# The line that sets the course for each place, and what it runs on to.
const GO := {
	"sedge": ["sedge_go", "sedge_go2"], "oum": ["u_go", "u_go2"], "halcyon": ["h_go", "h_go2"], "gala": ["g_go", "g_go2"], "verdance": ["vd_go", "vd_go2"],
	"tycho": ["ty_go", "ty_go2"], "brink": ["bk_go", "bk_go2"], "ember": ["em_go", "em_go2"], "concord": ["cs_go", "cs_go2"], "exchange": ["mx_go", "mx_go2"], "mags": ["mr_go", "mr_go2"],
	"reach": ["rc_go", "rc_go2"], "weekend": ["wd_go", "wd_go2"], "clinker": ["ck_go", "ck_go2"], "harbour": ["hb_go", "hb_go2"],
}

const FIRST := ["buoy", "bottle", "parcel", "quiz", "caravan", "flag", "rock", "whale", "minutes", "toll", "joke", "nan", "corner", "lamp"]
# What may follow: [what it follows, what must be so]
const NEXT := {
	"buoy2": ["buoy", ""], "bottle2": ["bottle", "!wq_bottle==keep"], "parcel2": ["parcel", ""], "quiz2": ["quiz", ""], "caravan2": ["caravan", ""],
	"flag2": ["flag", ""], "rock2": ["rock", ""], "whale2": ["whale", ""], "toll2": ["toll", "wq_toll"], "joke2": ["joke", ""], "nan2": ["nan", ""],
}
const ONLY_IF := { "corner": "rv_r_cats" }
const GAP := 2 # trips before a thing may come back

# What the rock was called, and what the story was about.
const ROCK := { "mum": "Mum's", "quill": "Quill's Rock", "rock": "Rock" }

static func pick(s: Dictionary, cond: Callable, roll: float = -1.0) -> void:
	var n := int(s.get("wy_n", 0)) + 1
	s["wy_n"] = n
	s["wy_now"] = ""
	var since := n - int(s.get("wy_last", 0))
	var chance := 0.4 if since < 2 else 0.75 # some peace and quiet, straight after
	if not s.has("wy_last"):
		chance = 1.0 if int(s.get("worlds", 0)) > 0 or n > 1 else 0.4
	elif since >= 3:
		chance = 1.0
	if (randf() if roll < 0.0 else roll) >= chance:
		return
	var back := []
	for id in NEXT:
		var was: String = NEXT[id][0]
		if s.get("wy_" + was, false) and not s.get("wy_" + id, false) and n - int(s.get("wa_" + was, 0)) >= GAP and (NEXT[id][1] == "" or cond.call(NEXT[id][1])):
			back.append(id)
	var fresh := FIRST.filter(func(id): return not s.get("wy_" + id, false) and (not ONLY_IF.has(id) or cond.call(ONLY_IF[id])))
	var from: Array = back if not back.is_empty() and (fresh.is_empty() or randf() < 0.5) else fresh
	if from.is_empty():
		return
	var id: String = from[randi() % from.size()]
	s["wy_now"] = id
	s["wy_" + id] = true
	s["wa_" + id] = n
	s["wy_last"] = n

static func weave(n: Dictionary, back: Array) -> void:
	n.merge(nodes())
	var rows := []
	for id in FIRST + NEXT.keys():
		rows.append(["wy_now==" + id, "wy_%s_1" % id])
	var home := []
	for w in GO:
		_send(n, GO[w][0], GO[w][1], w, rows)
		home.append(["wy_to==" + w, GO[w][1]])
	for w in back:
		if w in QUIET:
			continue
		_send(n, "rv_go_" + w, "rv_arr_" + w, "r_" + w, rows)
		home.append(["wy_to==r_" + w, "rv_arr_" + w])
	home.append(["", ""])
	n["wy_on"] = { "branch": home }

# The answer that used to go straight there goes by way of whatever turns up.
static func _send(n: Dictionary, go: String, to: String, w: String, rows: Array) -> void:
	for c in n[go]["ch"]:
		if c.get("to", "") == to:
			c["to"] = "wy_go_" + w
	n["wy_go_" + w] = { "set": ["wy_to=" + w, "tally:way"], "branch": rows + [["", to]] }

static func _p(n: Dictionary, id: String, who: String, t, to := "wy_on", set_ := []) -> void:
	n[id] = { "who": who, "bg": BG, "t": t, "to": to }
	if not set_.is_empty():
		n[id]["set"] = set_

# Answers are [what's said, what is kept, where it goes].
static func _ask(n: Dictionary, id: String, who: String, t, answers: Array, key := "") -> void:
	var ch := []
	for a in answers:
		var c := { "t": a[0], "to": a[2] }
		if a[1] != "":
			c["set"] = ["wq_%s=%s" % [key, a[1]]]
		ch.append(c)
	n[id] = { "who": who, "bg": BG, "t": t, "ch": ch }

static func nodes() -> Dictionary:
	var n := { }

	# ---------------------------------------------------------------- A buoy, with a queue
	_p(n, "wy_buoy_1", "sys", "On the second day out, the set comes on by itself. It plays eleven bars of a tune, stops in the middle, and starts it again.", "wy_buoy_2")
	_ask(n, "wy_buoy_2", "buoy", "Thank you for calling Lane Control. Your passage is important to us. You are number... FOUR... in the queue. Please hold.", [
		["Hold.", "held", "wy_buoy_h"],
		["We didn't call. Who's this?", "asked", "wy_buoy_a"],
		["Tell it that it can stop now.", "stop", "wy_buoy_s"]], "buoy")
	_p(n, "wy_buoy_h", "sys", "So you hold. You have your supper to it. By bedtime you're number three, and Quill has started to conduct.", "wy_buoy_h2")
	_p(n, "wy_buoy_h2", "quill", "It's a lane buoy, Ambassador. The lane was moved, three hundred and forty years ago. Nobody has been through here since. ...I should like to know who's one and two.")
	_p(n, "wy_buoy_a", "buoy", "I'm sorry. I didn't quite catch that. For arrivals, say 'arrivals'. For departures, say 'departures'. For anything else... For anything else... Nobody's ever wanted anything else. What's it like?", "wy_buoy_a2")
	_p(n, "wy_buoy_a2", "quill", "I told it about soup, Ambassador. It seemed the best place to begin. We're out of range now. It was asking what a spoon was.")
	_p(n, "wy_buoy_s", "quill", "I've sent it the closing order for the lane. It's three hundred and forty years late. It said, 'Thank you for your patience.' Then it was quiet. And then it said, 'What do I do now?'", "wy_buoy_s2")
	_p(n, "wy_buoy_s2", "quill", "I said that it was up to it. I'm not sure if that was kind. It's what somebody ought to have said to me, and they'd have been quite right, and I should have hated it.")
	n["wy_buoy2_1"] = { "branch": [["wq_buoy==held", "wy_buoy2_h"], ["wq_buoy==stop", "wy_buoy2_s"], ["", "wy_buoy2_a"]] }
	_p(n, "wy_buoy2_h", "buoy", "Thank you for holding. You are number... ONE... in the queue. How may I help you?", "wy_buoy2_h2")
	_ask(n, "wy_buoy2_h2", "sys", "It's the same buoy. It must have been moving you up the whole time, all by itself, in the dark. There's a silence. It has a hopeful sound.", [
		["We just wondered how you were.", "", "wy_buoy2_h3"],
		["We'd like to go through, please.", "", "wy_buoy2_h4"]])
	_p(n, "wy_buoy2_h3", "buoy", "How I... One moment, please. ...I'm transferring you to somebody who can answer that. ...Hello. This is me. I'm all right. I'm all right! Is there anything else that I can help you with today?")
	_p(n, "wy_buoy2_h4", "buoy", "CERTAINLY! You're through! Go on! ...That was wonderful. That's the first one I've ever done. Please stay on the line for a short survey.")
	_p(n, "wy_buoy2_s", "sys", "There's a light on the port side, bobbing along. It has no business to be there. It's a lane buoy. It has let go of its anchor.", "wy_buoy2_s2")
	_p(n, "wy_buoy2_s2", "buoy", "Your passage is important to us! It IS! I've seen two moons, and a sort of a gas! You are number ONE! Everyone's number one! I've stopped COUNTING!")
	_p(n, "wy_buoy2_a", "buoy", "Lane Control. I've thought about soup. I have some questions. For questions about soup, please say 'soup'.", "wy_buoy2_a2")
	_p(n, "wy_buoy2_a2", "sys", "You say 'soup'. It takes most of the afternoon. By the end the buoy knows about bowls, and what bread is for, and that you can have it when you're sad. It says that your call has been very important to it.")

	# ---------------------------------------------------------------- A message, in a tin
	_p(n, "wy_bottle_1", "quill", "We've bumped into something, Ambassador. It's a biscuit tin. It has been taped shut by somebody who meant it. I've brought it in. It's a hundred and twenty years old, and it isn't biscuits.", "wy_bottle_2")
	_ask(n, "wy_bottle_2", "sys", "There's one sheet of paper. 'To anybody. If you see Arthur, would you tell him that he was right about the tap? I ought to have said so at the time. It was only that he was so pleased. J.'", [
		["Put it back, with a line of our own.", "wrote", "wy_bottle_w"],
		["Try to find Arthur.", "find", "wy_bottle_f"],
		["Keep it safe aboard.", "keep", "wy_bottle_k"]], "bottle")
	_p(n, "wy_bottle_w", "quill", "'Seen by the Wren. No sign of Arthur. We are looking.' I added 'We are looking.' I hope that was all right. We've four minutes a day that aren't being used for anything.")
	_p(n, "wy_bottle_f", "quill", "There were eleven thousand Arthurs in the fleet that year. Two hundred and six of them were plumbers. I've written to all the families, Ambassador. I had the postage put down as 'survey'.")
	_p(n, "wy_bottle_k", "quill", "I've put it in with the ship's papers. If Arthur ever comes aboard, it's under T, for tap.")
	n["wy_bottle2_1"] = { "branch": [["wq_bottle==find", "wy_bottle2_f"], ["", "wy_bottle2_w"]] }
	_p(n, "wy_bottle2_f", "quill", "There's a letter, Ambassador. It's from a Mrs Osei on Mars. Her great-grandfather was called Arthur. He mended a tap in 2611, and was told by his sister that he'd made it worse. It's still a saying in the family. 'Like Arthur's tap.' It means that you're going to be proved right.", "wy_bottle2_f2")
	_p(n, "wy_bottle2_f2", "quill", "They never knew who he was right TO. She's having our letter framed. It's going over the sink.")
	_p(n, "wy_bottle2_w", "quill", "It's the tin, Ambassador. The same one. It has been going round and round in this lane. Somebody else has had it since. There are nine lines on the paper now, underneath ours.", "wy_bottle2_w2")
	_p(n, "wy_bottle2_w2", "sys", "'No Arthur on the Meridian run.' 'Asked at Ember Dock. No.' 'Not him, but MY Arthur says hello.' 'Still looking, freighter Dunnock.' And right at the bottom, very shaky: 'It was the washer. I knew it was. Tell her I'm not cross. A.'")

	# ---------------------------------------------------------------- A parcel, for somebody else
	_p(n, "wy_parcel_1", "drone", "PARCEL. Parcel for the Occupant, 4 Larkspur Close. I've knocked eleven times. Will you take it in? Say you'll take it in. I can't go home until somebody takes it in.", "wy_parcel_2")
	_ask(n, "wy_parcel_2", "quill", "It's a delivery drone, Ambassador. It's a very long way from Larkspur Close. I should think that it was given a wrong turning, and was too polite to say so.", [
		["Sign for it.", "signed", "wy_parcel_s"],
		["Help it to find the right address.", "helped", "wy_parcel_h"],
		["Tell it to go home. It has done enough.", "home", "wy_parcel_g"]], "parcel")
	_p(n, "wy_parcel_s", "drone", "OH, thank you. Sign here. And here. And there, for the weather. Have a lovely day. I'm going to have a sit down. I'm going to have a sit down for a YEAR.", "wy_parcel_s2")
	_p(n, "wy_parcel_s2", "quill", "We oughtn't to open it, Ambassador. It isn't ours. ...I've weighed it. I've only weighed it. It's one kilogram exactly, and it's ticking, but in a friendly way. I've put it by the window.")
	_p(n, "wy_parcel_h", "quill", "Larkspur Close, Harrogate, Ceres. It's six days in the other direction. I've drawn it a map. I put in the turning that everybody misses, and a cross where there's a good place to recharge. It read it twice, and then it asked if it might keep the pencil.")
	_p(n, "wy_parcel_g", "drone", "Am I ALLOWED? ...You're the first person who's opened the door, and you're telling me to go home. I'm going to tell them that you said. What's your name? I'm going to tell them that it was YOU.")
	n["wy_parcel2_1"] = { "branch": [["wq_parcel==signed", "wy_parcel2_s"], ["wq_parcel==helped", "wy_parcel2_h"], ["", "wy_parcel2_g"]] }
	_p(n, "wy_parcel2_s", "quill", "It has stopped ticking, Ambassador. So I thought... It's a clock. It's for a retirement. 'To Desmond, with thanks for thirty years on Larkspur Close, from all of us at Deliveries.' He never got it. It was HIS last parcel. He'd have been the one bringing it.", "wy_parcel2_s2")
	_p(n, "wy_parcel2_s2", "quill", "I've found him. He's ninety, and he lives by the sea at Whitby. I've sent it on. I've marked it 'Signed for', because it was.")
	_p(n, "wy_parcel2_h", "drone", "It's ME! I found it! I've got a CARD for you! They were IN! They've been in the whole TIME! They were so NICE about it!", "wy_parcel2_h2")
	_p(n, "wy_parcel2_h2", "sys", "The card has a picture on it of a close, with larkspurs. 'Thank you for sending our parcel on. It was the instructions for the shed. We'd put it up without them. We now live in what we believe is a boat.'")
	_p(n, "wy_parcel2_g", "drone", "Hello! I've not got anything for you. I'm on HOLIDAY! I told them what you said, and they said, 'What, all this time?' and gave me a fortnight! I'm only knocking because I like it!")

	# ---------------------------------------------------------------- A quiz
	_p(n, "wy_quiz_1", "host", "And we're BACK, with Lines Are Open, the quiz for people who are a long way from anywhere! And who's our caller tonight? ...Caller? You're on the air, my love!", "wy_quiz_2")
	_ask(n, "wy_quiz_2", "quill", "I was only trying to get the weather, Ambassador. I appear to have entered us. There are four million people listening. What shall I say?", [
		["We'll play.", "", "wy_quiz_3"],
		["Wrong number. So sorry.", "shy", "wy_quiz_n"]], "quiz")
	_p(n, "wy_quiz_n", "host", "WRONG NUMBER! Isn't that LOVELY? Give them a hand! And that means, under the rules, that you win tonight's booby prize! It's in the post!")
	_ask(n, "wy_quiz_3", "host", "They'll PLAY! Three questions, and they get harder! Number one, for a tea towel. Which of these can you NOT hear in space?", [
		["A trumpet.", "", "wy_quiz_4b"],
		["Any of them.", "", "wy_quiz_4a"],
		["Your mother.", "", "wy_quiz_4c"]])
	_p(n, "wy_quiz_4a", "host", "ANY of them is RIGHT! There's no air! It's the first thing they tell you, and the last thing you notice!", "wy_quiz_5", ["wq_right+1"])
	_p(n, "wy_quiz_4b", "host", "A trumpet! Half right! It's ANY of them, my love, but we'll let you have it, because I can't stand the trumpet!", "wy_quiz_5", ["wq_right+1"])
	_p(n, "wy_quiz_4c", "host", "Your MOTHER! Oh, no, no, no. You can ALWAYS hear your mother. Ask anybody.", "wy_quiz_5")
	_ask(n, "wy_quiz_5", "host", "Number TWO, for a set of spoons. How long does it take light to get from the Sun to the Earth?", [
		["About eight minutes.", "", "wy_quiz_6a"],
		["About eight hours.", "", "wy_quiz_6b"],
		["It depends who's looking.", "", "wy_quiz_6c"]])
	_p(n, "wy_quiz_6a", "host", "EIGHT MINUTES! Correct! It's always a bit late, and nobody ever says anything!", "wy_quiz_7", ["wq_right+1"])
	_p(n, "wy_quiz_6b", "host", "Eight HOURS! That's the slow light, my love! That's the light that stops off for a sandwich! It's eight MINUTES!", "wy_quiz_7")
	_p(n, "wy_quiz_6c", "host", "Ooh, we've got a PHILOSOPHER on! It's eight minutes, my love. It's eight minutes if NOBODY'S looking. I'm sorry. I find that sad as well.", "wy_quiz_7")
	_ask(n, "wy_quiz_7", "host", "And number THREE, for tonight's star prize! There's no right answer to this one; the audience decides. What's the loveliest sound there is?", [
		["Somebody coming home.", "", "wy_quiz_8"],
		["The kettle.", "", "wy_quiz_8"],
		["Rain, when you're indoors.", "", "wy_quiz_8"]])
	n["wy_quiz_8"] = { "branch": [["wq_right>=2", "wy_quiz_8a"], ["", "wy_quiz_8b"]] }
	_p(n, "wy_quiz_8a", "host", "They LIKE it! Listen to that! Four million people going 'aah'! You've got the LOT, my love! It's the STAR PRIZE! It's in the post!", "wy_on", ["wq_quiz=won"])
	_p(n, "wy_quiz_8b", "host", "They LIKE it! Listen to that! You've not got the star prize, my love, but you've got a place in our hearts, and a tea towel! It's in the post!", "wy_on", ["wq_quiz=towel"])
	n["wy_quiz2_1"] = { "branch": [["wq_quiz==won", "wy_quiz2_w"], ["wq_quiz==shy", "wy_quiz2_s"], ["", "wy_quiz2_t"]] }
	_p(n, "wy_quiz2_w", "quill", "The star prize has come, Ambassador. It's a toaster. It's a very good one. It has nine settings, and it says 'Well done!' when it's finished. It says it to the toast, I believe. But I was standing next to it.")
	_p(n, "wy_quiz2_t", "quill", "Our tea towel has come, Ambassador. It says 'I WAS A LONG WAY FROM ANYWHERE' on it. I've hung it up where I can see it.")
	_p(n, "wy_quiz2_s", "quill", "The booby prize has come, Ambassador. It's a certificate. 'For Having the Wrong Number, and Being Nice About It.' I've looked at a good many certificates in my time. I've never before seen one that I'd have wanted.")

	# ---------------------------------------------------------------- Two people and a map
	_p(n, "wy_caravan_1", "sys", "There's a very small, very old ship stopped at the junction, with curtains in its windows. Its lamps are flashing left. Then they flash right. Then they flash left.", "wy_caravan_2")
	_ask(n, "wy_caravan_2", "caravan", "Hallo there! We're not lost! He says that it's left at the nebula, and I say it's right, and we've been stopped here since Tuesday. We're on our holidays! Which is it?", [
		["Left.", "left", "wy_caravan_l"],
		["Right.", "right", "wy_caravan_r"],
		["Where are you trying to get to?", "asked", "wy_caravan_a"]], "caravan")
	_p(n, "wy_caravan_l", "caravan", "LEFT! He's going to be unbearable. ...He's being very nice about it. That's worse. Ta ever so!")
	_p(n, "wy_caravan_r", "caravan", "RIGHT! I said right! I said it on TUESDAY! ...He's put the kettle on. He's a good man. Ta ever so!")
	_p(n, "wy_caravan_a", "caravan", "D'you know, I don't think that either of us has ever asked? Hang on. ...He thought that I wanted to see the rings. I thought that HE did. Neither of us can stand rings! Forty years! We're going to go and have a look at nothing. It'll be LOVELY.")
	n["wy_caravan2_1"] = { "branch": [["wq_caravan==left", "wy_caravan2_l"], ["wq_caravan==right", "wy_caravan2_r"], ["", "wy_caravan2_a"]] }
	_p(n, "wy_caravan2_l", "quill", "There's a postcard, Ambassador. 'We went LEFT. It was a scrapyard. It was the best scrapyard we have ever seen. He's bought a propeller. Wish you were here.' There's a picture of him with it. It's bigger than their ship.")
	_p(n, "wy_caravan2_r", "quill", "There's a postcard, Ambassador. 'We went RIGHT. It was closed. We sat outside it for a week, with the chairs out, and other people came along and thought that it was open. So now it is. We do teas. Wish you were here.'")
	_p(n, "wy_caravan2_a", "quill", "There's a postcard, Ambassador. It's quite black. I took it for a mistake. On the back it says, 'This is the view! There's NOTHING HERE! Three weeks! He has started to whistle! Wish you were here, but not very much.'")

	# ---------------------------------------------------------------- A very small flag
	_p(n, "wy_flag_1", "quill", "Ambassador, would you come and look at the port landing lamp? Don't breathe on it. There's a flag on it. It's two millimetres high. I believe that we've been discovered.", "wy_flag_2")
	_ask(n, "wy_flag_2", "tiny", "HAIL, O LARGE THING! WE CLAIM THIS WARM PLATEAU FOR ALL THE PEOPLES OF THE CRUMB! WE'VE COME A VERY LONG WAY! NEARLY A YARD!", [
		["Welcome aboard. It's all yours.", "given", "wy_flag_g"],
		["You can stay. There'll be rent.", "rent", "wy_flag_r"],
		["We'll drop you somewhere nicer.", "moved", "wy_flag_m"]], "flag")
	_p(n, "wy_flag_g", "tiny", "IT TALKS! IT'S GIVEN US THE PLATEAU! THREE CHEERS FOR THE PLATEAU! ...IT DOES GET VERY HOT WHEN IT'S LIT. WE SHAN'T COMPLAIN! WE SHALL CALL IT SUMMER!", "wy_flag_g2")
	_p(n, "wy_flag_g2", "quill", "I've put a note on the switch, Ambassador. 'Not without asking.' We've another lamp.")
	_p(n, "wy_flag_r", "tiny", "RENT? ...WE'VE HAD A MEETING. IT TOOK THREE OF OUR GENERATIONS. WE CAN OFFER ONE GRAIN OF SALT A YEAR, AND A SONG.", "wy_flag_r2")
	_p(n, "wy_flag_r2", "quill", "I took the liberty of accepting. I've had the first quarter's song. It's extremely good, and about as long as a sneeze.")
	_p(n, "wy_flag_m", "tiny", "NICER THAN THIS? THERE'S SOMEWHERE NICER THAN THIS? ...WE'LL GET OUR COATS.", "wy_flag_m2")
	_p(n, "wy_flag_m2", "quill", "I've put them on the fern in the galley, Ambassador. They've been standing at the edge of the pot for an hour. One of them's trying to describe green to the others, and has had to sit down.")
	n["wy_flag2_1"] = { "branch": [["wq_flag==given", "wy_flag2_g"], ["wq_flag==rent", "wy_flag2_r"], ["", "wy_flag2_m"]] }
	_p(n, "wy_flag2_g", "tiny", "HAIL, O LARGE THING! WE'VE BUILT A THEATRE! IT'S ON THE SCREW! WE DO THE ONE ABOUT YOU! YOU'RE PLAYED BY ELEVEN OF US, IN A COAT!", "wy_flag2_g2")
	_p(n, "wy_flag2_g2", "quill", "I went, Ambassador. I had to use the long lens. You come out of it very well. I'm played by a bead. It got the only laugh in the second act, and I don't mind telling you that it was deserved.")
	_p(n, "wy_flag2_r", "tiny", "HAIL, O LANDLORD! WE'VE BROUGHT THE SALT! IT TOOK FORTY OF US! AND THERE'S A TAP THAT DRIPS! IT ISN'T A TAP, IT'S A RIVET! BUT IT DRIPS!", "wy_flag2_r2")
	_p(n, "wy_flag2_r2", "quill", "I've seen to the rivet, Ambassador. They've put up a plaque to me. I can't read it without the microscope. It says, 'CAME THE SAME DAY.'")
	_p(n, "wy_flag2_m", "quill", "It's about the fern, Ambassador. There's a railway on it. It runs from the big frond to the pot, and it's on time. They've asked if I would stop watering at half past eight. It floods the station.")

	# ---------------------------------------------------------------- A rock wants a name
	_p(n, "wy_rock_1", "quill", "We've come upon a rock, Ambassador, and it isn't on the chart. That means it's ours to name. There's a form. It has to be in by noon, or else they give it a number, and then nobody ever visits.", "wy_rock_2")
	_ask(n, "wy_rock_2", "sys", "It's about as big as a town hall. It's grey, and it's turning over very slowly, like somebody trying to get comfortable.", [
		["Name it after Mum.", "mum", "wy_rock_m"],
		["Name it after Quill.", "quill", "wy_rock_q"],
		["Call it Rock. It looks like a Rock.", "rock", "wy_rock_r"]], "rock")
	_p(n, "wy_rock_m", "quill", "'Mum's.' With an apostrophe. I like that. It sounds as though there'd be something in the oven. I'll see that they send her the certificate.")
	_p(n, "wy_rock_q", "quill", "After... Ambassador, I've charted nine hundred and four bodies. There were rules. One didn't. One was not to... I'm going to need you to spell it out for them. I find that I can't.")
	_p(n, "wy_rock_r", "quill", "'Rock.' There's a box for the reason. I have written, 'Look at it.'")
	n["wy_rock2_1"] = { "branch": [["wq_rock==mum", "wy_rock2_m"], ["wq_rock==quill", "wy_rock2_q"], ["", "wy_rock2_r"]] }
	_p(n, "wy_rock2_m", "quill", "You'll remember 'Mum's', Ambassador. It's on the new chart. Three freighters have stopped there on the strength of the name. There wasn't anything in the oven. So one of them has put in an oven.")
	_p(n, "wy_rock2_q", "quill", "We're passing Quill's Rock, Ambassador. I only mention it. It's off to the left. I'm not going to ask you to look. ...It's turning a little faster than it was. I think that it's got its shoulders back.")
	_p(n, "wy_rock2_r", "quill", "It's about Rock, Ambassador. There's a dispute. Somebody has found another one, just behind it. They'd like to know if they may call it 'Roll'. I've said that I'd have to ask you. I haven't slept.")

	# ---------------------------------------------------------------- Something very large
	_p(n, "wy_whale_1", "sys", "You wake in the middle of the night, and don't know why. The stars on the port side have gone. All of them. Then, very slowly, a few of them come back; and you understand that something is swimming past.", "wy_whale_2")
	_ask(n, "wy_whale_2", "quill", "It's four miles long, Ambassador. It isn't on any list. It's singing. It has only got the one note, and it's too low for you, but you might put your hand flat on the hull. What should we do?", [
		["Sing it back.", "sang", "wy_whale_s"],
		["Turn the lights down, and keep it company.", "dark", "wy_whale_d"],
		["Get out of its way.", "way", "wy_whale_w"]], "whale")
	_p(n, "wy_whale_s", "sys", "Quill does something to the engines. The whole ship says it: one note, so low that the spoons walk off the table. Out in the dark, the great side stops moving. There's a pause that lasts eleven minutes. Then it does it again, a very little higher.", "wy_whale_s2")
	_p(n, "wy_whale_s2", "quill", "I think that we've been corrected, Ambassador. I think we were flat.")
	_p(n, "wy_whale_d", "sys", "You put out every lamp on the ship. You and Quill sit at the window, and it goes by, and goes by, and goes by. It takes until the morning. Towards the end something opens that's as big as a lake, and looks in at you, and shuts.", "wy_whale_d2")
	_p(n, "wy_whale_d2", "quill", "I had better log it. ...I don't believe I shall. I think that I'll just remember it, for once.")
	_p(n, "wy_whale_w", "quill", "I've moved us over. It's what one does. You'd be surprised how few ships would. ...It has moved over as well, Ambassador. Now we're both going round one another. Oh, dear. After you. No, no. After YOU.")
	n["wy_whale2_1"] = { "branch": [["wq_whale==sang", "wy_whale2_s"], ["wq_whale==dark", "wy_whale2_d"], ["", "wy_whale2_w"]] }
	_p(n, "wy_whale2_s", "sys", "The spoons walk off the table. You both know what it means. This time there are two notes: the one that you remember, and with it another, very high and quick, that can't quite hold on to the tune.", "wy_whale2_s2")
	_p(n, "wy_whale2_s2", "quill", "It's brought somebody, Ambassador. That one's only half a mile long. ...It's teaching it our bit. It's teaching it our bit, with the mistake left in.")
	_p(n, "wy_whale2_d", "sys", "Around midnight all the lamps on the Wren go out. Quill hasn't touched them. You feel your way to the window. The stars on the port side have gone. It's keeping you company.")
	_p(n, "wy_whale2_w", "quill", "It's the large one, Ambassador. It has seen us, and it's moving over. I've moved over too. It's stopped. I've stopped. I believe that it's laughing. It's very hard to tell, at four miles.")

	# ---------------------------------------------------------------- Eight minutes
	_p(n, "wy_minutes_1", "quill", "I have something for you, Ambassador. We've been going rather fast, and the clocks have come out uneven. There are eight minutes left over. They haven't happened to anybody else. I can't put them in the log, so I thought that you might like them.", "wy_minutes_2")
	_ask(n, "wy_minutes_2", "sys", "Quill has written it out on a card. 'EIGHT MINUTES. For the use of the bearer.'", [
		["Spend them asleep.", "sleep", "wy_minutes_s"],
		["Spend them looking out of the window.", "look", "wy_minutes_l"],
		["You have them, Quill.", "quill", "wy_minutes_q"]], "minutes")
	_p(n, "wy_minutes_s", "sys", "It's the best sleep that you've ever had. It isn't on anyone's books. When you wake up, there's a blanket over you, and a card propped against the lamp. 'That was nine. I found one down the back.'")
	_p(n, "wy_minutes_l", "sys", "You put your feet up on the rail, and look. Nobody wants anything. Nobody knows where you are, or, strictly, when. Afterwards you can't remember one thing that you thought about, and you feel as though you'd been away for a week.")
	_p(n, "wy_minutes_q", "quill", "Me? ...What would one DO with them? I've never had any that weren't somebody's. ...I'll tell you afterwards.", "wy_minutes_q2")
	_p(n, "wy_minutes_q2", "sys", "Eight minutes later Quill comes back. It doesn't say what it did. But for the rest of the day there's something about it, and it isn't until you're in bed that you place it. It had its hat on.")

	# ---------------------------------------------------------------- A toll gate
	_p(n, "wy_toll_1", "sys", "There's a gate across the lane. It's a pole, painted in stripes, with nothing on either side of it for a light year. Next to it is a tin with a slot in the top. 'TOLL. ONE COIN. (Honesty.)'", "wy_toll_2")
	_ask(n, "wy_toll_2", "quill", "We could go round it, Ambassador. It'd take us four seconds. I want that understood. I'm not suggesting it. I only think that it ought to be said out loud how easy it would be.", [
		["Put a coin in.", "paid", "wy_toll_p"],
		["Put in two. One for whoever's next.", "two", "wy_toll_t"],
		["Go round.", "round", "wy_toll_r"]], "toll")
	_p(n, "wy_toll_p", "sys", "The coin goes in with a clunk. The pole goes up. As you pass under it a small bell rings, somewhere, and a little sign turns round. It says 'THANK YOU'. It must have been waiting to say it for a very long time. It sticks halfway.")
	_p(n, "wy_toll_t", "sys", "Two clunks. The pole goes up, and stops, and goes up a bit more. A little sign turns round: 'THANK YOU'. After a moment, it turns round again. Someone has painted something on the back, in case it was ever needed. 'OH!'")
	_p(n, "wy_toll_r", "quill", "Round we go. ...There. Four seconds. Nobody saw. ...I've gone back and put one in, Ambassador. I used the small boat. I'm sorry. I got as far as lunch.")
	n["wy_toll2_1"] = { "branch": [["wq_toll==two", "wy_toll2_t"], ["wq_toll==round", "wy_toll2_r"], ["", "wy_toll2_p"]] }
	_p(n, "wy_toll2_t", "sys", "The gate again, from the other side. You've got the coin ready. But the pole's already going up. There's a slip of paper stuck to the tin. 'Somebody had paid for me. So I've paid for you. So has the one before me. It's got a bit out of hand. There are sixty-one in here.'")
	_p(n, "wy_toll2_r", "sys", "The gate again, from the other side. This time you put your coin in. The pole goes up, and a bell rings, and a small sign comes round. 'THANK YOU.' Quill looks at it for longer than it takes to read. On the back, in new paint, it says: 'I live just over there. It's nice to hear the bell.'")
	_p(n, "wy_toll2_p", "sys", "The gate again, from the other side. You put your coin in. The sign comes round, and this time it goes all the way. Someone's been and oiled it. On the back, in new paint, it says: 'I live just over there. It's nice to hear the bell.'")

	# ---------------------------------------------------------------- Quill's joke
	_p(n, "wy_joke_1", "quill", "I've been working on a joke, Ambassador. I've read all about them. I've got the beginning, and it's a good one. A surveyor, a lighthouse and a goat go into a bar. And the barman says... That's as far as I've got.", "wy_joke_2")
	_ask(n, "wy_joke_2", "quill", "I have tried it with four thousand endings. They're all correct. None of them is funny. What does the barman say?", [
		["'We don't serve goats.' And the goat says, 'I'm driving.'", "goat", "wy_joke_g"],
		["'Is this some sort of joke?'", "joke", "wy_joke_j"],
		["'You again,' to the lighthouse.", "light", "wy_joke_l"]], "joke")
	_p(n, "wy_joke_g", "quill", "'I'm driving.' ...But he'd need a licence. And hands. ...Oh. Oh, I see. He CAN'T be. ...Ambassador, I shall have to go and stand in the hold for a minute. I'm making a noise.")
	_p(n, "wy_joke_j", "quill", "'Is this some sort of...' But it IS one. He's IN it. Does he know? ...That's frightening. That's extremely good, and I don't think that I'll sleep.")
	_p(n, "wy_joke_l", "quill", "'You again.' Why is that funny? It's been before. It's a lighthouse, and it's been BEFORE. It must have walked. I'm so sorry. It's the 'again'.")
	_p(n, "wy_joke2_1", "sys", "It's three in the morning. There's a knock at your cabin door. Quill's outside. It's got a freighter captain on the other set, and two lane inspectors, and what sounds like the whole of a choir. It wants you to hear this.", "wy_joke2_2")
	n["wy_joke2_2"] = { "branch": [["wq_joke==goat", "wy_joke2_g"], ["wq_joke==light", "wy_joke2_l"], ["", "wy_joke2_j"]] }
	_p(n, "wy_joke2_g", "quill", "...and the barman says, 'We don't serve goats.' And the goat says... The goat... No. No, wait. The goat says... Ambassador, you do it. I can't. I can't get past the GOAT.", "wy_joke2_3")
	_p(n, "wy_joke2_l", "quill", "...and the barman looks at the lighthouse, and he says... he says... No. Give me a moment. He's SEEN it before, you see. It's been IN. Ambassador, you do it.", "wy_joke2_3")
	_p(n, "wy_joke2_j", "quill", "...and the barman says, 'Is this some sort of joke?' And then, this is the bit I've added, they all look round. ...Nobody's laughing. They're all looking round. Oh, that's BETTER.", "wy_joke2_3")
	_p(n, "wy_joke2_3", "sys", "The choir wants to know if it has another one. There's a long silence. You can hear Quill beginning to work on it.")

	# ---------------------------------------------------------------- A bedtime story
	_p(n, "wy_nan_1", "wee", "Nan? ...You're not Nan. I pressed Nan. She's meant to do my story. Are you somebody's nan?", "wy_nan_2")
	_ask(n, "wy_nan_2", "quill", "It's a wrong number, Ambassador, from about four hundred light years off. The grandmother's line is engaged. I could cut it off. ...I've no intention of cutting it off. Who's the story about?", [
		["A bear who couldn't sleep.", "bear", "wy_nan_3"],
		["A spoon that ran away.", "spoon", "wy_nan_3"],
		["You.", "you", "wy_nan_3"]], "nan")
	n["wy_nan_3"] = { "branch": [["wq_nan==bear", "wy_nan_3b"], ["wq_nan==spoon", "wy_nan_3s"], ["", "wy_nan_3y"]] }
	var ways := [
		["Down to the sea, to ask.", "sea", "wy_nan_4"],
		["Up a very tall ladder.", "ladder", "wy_nan_4"],
		["Nowhere. It stayed in, and had toast.", "toast", "wy_nan_4"]]
	_ask(n, "wy_nan_3b", "wee", "Was it a BIG bear? ...Good. Where did it go?", ways, "nan2")
	_ask(n, "wy_nan_3s", "wee", "Spoons haven't got LEGS! ...Did it roll? Where did it go?", ways, "nan2")
	_ask(n, "wy_nan_3y", "wee", "ME? I'm in it? What am I wearing? ...Where did I go?", ways, "nan2")
	n["wy_nan_4"] = { "branch": [["wq_nan2==sea", "wy_nan_4s"], ["wq_nan2==ladder", "wy_nan_4l"], ["", "wy_nan_4t"]] }
	_p(n, "wy_nan_4s", "sys", "You do the sea. Quill does the waves, very quietly, with a tray of screws. You're getting to the good bit when you notice that nobody has asked a question for a while. There's just somebody breathing, a very long way off.", "wy_nan_5")
	_p(n, "wy_nan_4l", "sys", "You go up the ladder. You count the rungs; it seems to be what's wanted. Round about two hundred and six the counting at the other end gets slower, and stops. You do three more, to be on the safe side.", "wy_nan_5")
	_p(n, "wy_nan_4t", "sys", "You do the toast. You do it slice by slice, and what went on each. It isn't much of a story. By the fourth slice there's only somebody breathing, a very long way off.", "wy_nan_5")
	_p(n, "wy_nan_5", "quill", "I'm going to leave the line open, Ambassador. It isn't costing us anything. ...It's costing us a good deal. I'll find it from somewhere.")
	_p(n, "wy_nan2_1", "wee", "Is that Not-Nan? It's ME. You never said the END. I told Nan, and she did an end, but it was the wrong one. What happened?", "wy_nan2_2")
	_ask(n, "wy_nan2_2", "quill", "I kept notes, Ambassador, in case. What did happen?", [
		["Somebody had left a light on. So it was easy to find the way home.", "home", "wy_nan2_h"],
		["It hasn't ended. It's still going on.", "on", "wy_nan2_o"],
		["What do you think happened?", "ask", "wy_nan2_a"]], "nan3")
	# There's no way home in the one about the toast.
	n["wy_nan2_2"]["ch"][0]["if"] = "!wq_nan2==toast"
	n["wy_nan2_2"]["ch"].push_front({ "t": "There was one more slice. It had jam on.", "if": "wq_nan2==toast", "set": ["wq_nan3=jam"], "to": "wy_nan2_j" })
	_p(n, "wy_nan2_j", "wee", "...JAM. I THOUGHT it would be jam. That's a proper end, that is. Good night, Not-Nan. Good night, other person.")
	n["wy_nan2_h"] = { "branch": [["wq_nan2==sea", "wy_nan2_hs"], ["", "wy_nan2_hl"]] }
	_p(n, "wy_nan2_hl", "wee", "...That's what I THOUGHT. I've got a light on. It's a duck. Good night, Not-Nan. Good night, other person.")
	_p(n, "wy_nan2_hs", "wee", "...That's what I THOUGHT. I've got a light on. It's a duck. Good night, Not-Nan. Good night, waves person.")
	_p(n, "wy_nan2_o", "wee", "NOW? It's going on NOW? ...I'm going to have to stay awake, then. I'm going to have to... Is it all right if I just listen with my eyes shut?")
	_p(n, "wy_nan2_a", "wee", "There was a dragon, and it was nice, and then there was a horrible one, and they had a fight, and then they had CRISPS. The end. ...You can have that one. You can tell it to people.")

	# ---------------------------------------------------------------- A corner
	_p(n, "wy_corner_1", "sys", "All five of the cats are in the corridor. They're sitting in a row, and they aren't looking at each other, or at you. They're looking at a corner. There isn't anything in it.", "wy_corner_2")
	_ask(n, "wy_corner_2", "quill", "It's been forty minutes, Ambassador. I've scanned it. It's a corner. I've scanned it again.", [
		["Sit down, and look at it with them.", "sat", "wy_corner_s"],
		["Leave a biscuit in it.", "biscuit", "wy_corner_b"],
		["Stand in it.", "stood", "wy_corner_t"]], "corner")
	_p(n, "wy_corner_s", "sys", "You sit at the end of the row. After a minute Alice moves over, to make room. It's a very good corner, once you get your eye in. At ten past four all five of them get up, at the same moment, and go away. You never do find out.")
	_p(n, "wy_corner_b", "sys", "You put a biscuit in the corner, and go to bed. In the morning it's gone, and the cats deny it. In its place there's a button. It isn't one of yours. Quill has checked it against everybody who has ever been aboard.")
	_p(n, "wy_corner_t", "sys", "You go and stand in it. Ten eyes come up, and rest on you, with a sort of terrible patience. You last for a minute and a half. When you step out again, they all lean a little to the left, to see round you.")

	# ---------------------------------------------------------------- The last lamp
	_p(n, "wy_lamp_1", "keeperl", "Wren, this is Farthing Light. I wonder if I might trouble you? I've kept this lamp for fifty-one years. They're turning it off at midnight. It isn't needed; everyone has got a better one aboard. I only wondered if you'd mind going past.", "wy_lamp_2")
	_ask(n, "wy_lamp_2", "quill", "It isn't on our way, Ambassador. It's four hours off our way. I've already laid it in.", [
		["Go past, and signal: 'Seen you. Thank you.'", "thanks", "wy_lamp_t"],
		["Go past with all of our own lights on.", "lights", "wy_lamp_l"],
		["Go past, and steer by it. Properly.", "steer", "wy_lamp_s"]], "lamp")
	_p(n, "wy_lamp_t", "keeperl", "'Seen you.' ...I've had ships say 'position noted'. I have had 'please confirm'. Fifty-one years. Well. There you are. That's what it was for.")
	_p(n, "wy_lamp_l", "sys", "Quill puts on everything: landing lamps, cabin lamps, the little one over the stove. The Wren goes by Farthing Light at five to midnight, lit up like a birthday. The big lamp swings round and finds you, and stays on you, all the way across. It never used to stop for anybody.")
	_p(n, "wy_lamp_s", "quill", "Instruments off. I've not done this since I was new. You keep it on the left shoulder until it dips, and then you come about. ...It's good, Ambassador. It's a good light. It's exactly where he said that it would be.", "wy_lamp_s2")
	_p(n, "wy_lamp_s2", "keeperl", "You're STEERING by it! I can see that you are! You came about on the dip! Oh, I must write that down! That's the last entry, that is! 'Eleven fifty-six. One ship, safely past.'")
	for id in FIRST + NEXT.keys():
		var one: Dictionary = n["wy_%s_1" % id]
		one["set"] = one.get("set", []) + ["wy_" + id]
	return n
