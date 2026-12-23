extends RefCounted

# Suppers with Quill for the seven older small places, to go with the six big worlds in
# story_wren.gd and the four newest places in story_again.gd; the menu that all the small
# places share; and a sentence for each of the seven on the last page of the story.
# State: sup_<place> once eaten, as for the others.

const Again = preload("res://story_again.gd")

const WORLDS := ["tycho", "brink", "ember", "quiet", "mags", "exchange", "concord"]
const NAMES := { "tycho": "Tycho Relay", "brink": "Brink", "ember": "Ember Dock", "quiet": "the Quiet Moon", "mags": "Mags' Rest", "exchange": "the Exchange", "concord": "Concord Station" }

# One supper: what is on the table, what Quill says of how it was left, one question back
# (with an answer for each way it can be answered), and how the evening ends.
static func _supper(n: Dictionary, w: String, table: String, said: Array, ask: String, answers: Array, ends: Array) -> void:
	n["sup_" + w] = { "who": "sys", "set": ["sup_" + w], "t": table, "to": "sup_" + w + "_b" }
	_rows(n, "sup_" + w + "_b", "quill", said, "", [{ "t": ask, "to": "sup_" + w + "_x" }, { "t": "Let's just eat.", "to": "sup_" + w + "_e" }])
	_rows(n, "sup_" + w + "_x", "quill", answers, "sup_" + w + "_e", [])
	_rows(n, "sup_" + w + "_e", "sys", ends, "", [])

# A branch over rows of [when, what is said], the last of which is for everybody else.
static func _rows(n: Dictionary, id: String, who: String, rows: Array, to: String, ch: Array) -> void:
	var b := []
	for i in rows.size():
		var d := { "who": who, "t": rows[i][1] }
		if ch.is_empty():
			d["to"] = to
		else:
			d["ch"] = ch
		n[id + str(i)] = d
		b.append([rows[i][0], id + str(i)])
	n[id] = { "branch": b }

static func nodes() -> Dictionary:
	var n := {}
	_supper(n, "tycho", "Supper is soup, and a pot of Halima Diallo's tea, the kind she grows in the shower. Quill has taken its temperature with a thermometer, and is trying to look as if it guessed.", [
		["tycho==rule", "A tick-box, Ambassador. Eleven years of lying awake, and what was wanted was a small square. I've measured it. It's four millimetres across. I've never seen so much kindness got into so little room."],
		["tycho==told", "She wanted somebody to tell her to own up to it, and you did, and she looked ten years younger. I've noticed that people will carry a thing for years, and put it down in an afternoon, if there's only someone there to say, 'Just there will do.'"],
		["tycho==taught", "They're teaching a box to be kind. I said that I wouldn't want the job. I've thought since that it must be rather hard on the box. I do hope somebody's told it that it's allowed to ring for help."],
		["", "So nobody's ever to know. Two hundred and fourteen people think that their bad news came at a bearable moment, by luck. I've been through all my old messages, Ambassador, to see if I'd had any luck."]],
		"Would you have held a letter back, Quill?", [
		["msg_pref==all", "I'd have wanted to. You've asked to have yours at once, so you shall. But I'd have stood outside your door with it for a minute first. I expect that you'd have heard me. I'm not very good at standing quietly."],
		["msg_pref==held", "You've asked me to wait until the work's done. So if ever I'm a little too helpful, and the tea's too hot, and I want to know if you've slept... No. Now you'll know what it means. I'll have to find some other way to fuss."],
		["", "I'd have wanted to ask whoever wrote it. Which is what you chose, I think. It's the only one of the three where nobody has to guess. I should warn you that your mother's instructions are extremely thorough."]], [
		["ty_quill_letter", "Later you go by the alcove, and hear it reading something over, very quietly. There's a dog in it, and a leaking roof. It does the sister's voice."],
		["", "Quill washes the cups. It dries them, and hangs them up, and then takes one down again and stands there holding it, as if there'd been something that it was going to say."]])

	_supper(n, "brink", "Supper is beans. They're small, dark and stubborn, and they've been on the hob since yesterday morning. There was a bag of them on the hatch step when you left Brink, and no note. Quill tries one with a fork. The fork bends.", [
		["brink==trade", "I watched him write 'set by seller'. He pressed so hard that it's gone through onto the next four pages. Whatever else they sell there, Ambassador, they've already set the rate."],
		["brink==gift", "He checked that pump for an hour. I could hear him through the wall. He was telling it all about us. I don't think that he was complaining. He simply hadn't anybody else to tell that he wasn't looking."],
		["", "He said no, and you believed him, and we left. I've been trying to find what's wrong with that. It's perfectly correct. I've come to think that may be what's wrong with it."]],
		"What did he leave Earth for, Quill? Really?", [
		["", "He wanted to be needed. I've no business smiling at it, Ambassador. I've stood in that alcove for eighty years, hoping that somebody would lose something."]], [
		["", "The beans taste of effort. You eat every one. Quill puts the last three in a jar, and labels it 'BRINK: SPARE', in case thirty people should ever need them back."]])

	_supper(n, "ember", "Supper is the orange thing from the canteen at Ember. Next to it is the green thing. In the middle of the table there's a tin with a slot in the lid, and a sign in Quill's handwriting: 'PAY WHAT IT SAYS.' It doesn't say anything.", [
		["ember==share", "They've sent us the minutes of that first meeting. It's sixty pages. They argued for six hours, and the only thing that was settled was that there should be biscuits. It was carried by forty votes to nothing. I'm told that two of them wept."],
		["ember==meridian", "Nine flags. She raised it nine times, Ambassador, properly, in the right box. And what did it was two numbers on one page. I've been back through all my old reports, to see what else I've gone and put on page nine."],
		["ember==closed", "'We're not yours to send.' I've thought about that a good deal. I AM yours to send, strictly speaking. There's a form. It had never struck me, until she said it, that you've always asked."],
		["", "You paid for it the same afternoon. It was quick, and it was kind, and they're safe. I'd only say that there were six months of letters about whose cable it was, and nobody ever had to find out. They still haven't."]],
		"Have you ever wanted wages?", [
		["", "I had some once. My third ambassador thought that it was only right. I had them for a month, and I couldn't think what they were for, so I bought a hat. It's a very good hat. I've never had anywhere to wear it."]], [
		["", "You put a button in the tin. It makes an excellent noise. Quill looks into the tin, and looks at you, and takes the button out, and gives you your change."]])

	_supper(n, "quiet", "Supper came out of a tin with no label. It's grey. Neither of you says much. It seemed right, after that place, to eat something that didn't draw attention to itself.", [
		["ro_back", "I've known a good many people put right a mistake. I had never known one go eleven days off the lanes to do it, when nobody would ever have found out. I'd have known. I did notice that you didn't once say so."],
		["quiet==left", "I must have sent home nine hundred reports that begin 'We found'. This one says, 'We found it, and looked at it, and it's still there.' I read that line over quite often. I believe it's my favourite."],
		["quiet==took", "You took it, and nothing happened. I'd braced for something, Ambassador. An alarm. A curse. A very stern recording. I've been uneasy ever since, and I think that it's because nobody was cross."],
		["qm_read", "We read the wall, and then we turned round. 'We do not come,' it said. So we didn't, either. I can't make up my mind if that was good manners or nerves. I'm told that they often look alike."],
		["qm_open", "We went in at the door, and we came away again. I don't hold it against us. But there's a page in the log headed 'What the wall says', and there's nothing on it. It's making the other pages nervous."],
		["", "It never opened. We stood in front of it for quite some time. I said good evening to it, when you'd turned to go. I didn't mention it. It seemed a very long while for a door to have gone without."]],
		"What do you think they were like?", [
		["tessera_done", "We've met their work, now. I think they were kind, and I think they were tired, and that towards the end they couldn't tell which one was doing the talking. I don't find that at all hard to picture."],
		["qm_read", "Tall. Tidy. And they'd been asked something once, and hadn't cared for their own answer. Nobody carves a thing that large, Ambassador, unless they've already tried saying it quietly."],
		["", "Patient. It's a very patient door. Beyond that I'd only be guessing, and I've an idea that they'd have had something to say about guessing."]], [
		["", "You turn the lamp down for the last of it, and sit there. It isn't at all a bad sort of quiet. After a while Quill says, 'I'll just leave that as it is, then,' and it does."]])

	_supper(n, "mags", "Supper is Otti's stew, out of a jar with a cloth tied over the top. Quill has laid the two places, and then, after some thought, one more. 'It's how they do it there,' it says. 'I believe that it works.'", [
		["mags==legit", "One page, Ambassador. I've filed treaties that came on a trolley. This one says that it's a place, and that people live in it. They'd been told no eleven times, and it was only that nobody had written down what anyone could see from the window."],
		["mags==reported", "You told the truth. It was hard on them, and they'd fed us. I've set it out in two columns, as one does. I have added them up eleven times now, and they will go on coming out level."],
		["", "I left it out of the log. If I look, I can still find the gap. I had always supposed that the hard part would be not telling. It wasn't, Ambassador. The hard part is that now I know how."]],
		"Did we do right by them?", [
		["mags==legit", "Yes. I looked for the catch in it for a fortnight. I'm not used to there not being one. I've had to file it under 'Miscellaneous, pleasant'. It's rather a thin folder. I'm hoping for more."],
		["mags==reported", "By the crates, certainly. I can account for every one. ...I'll keep at the rest of it. I don't think that it's the sort of sum that comes out. I think it's the sort that one's supposed to keep."],
		["", "By the six in the tug, yes. By whoever's ill there next, I'm not so sure. We gave them our silence. It was kindly meant. One can't bandage anybody with it."]], [
		["", "The stew is the best thing you've had in a month. Nobody comes for the third bowl. You leave it out all night anyway, with a plate on top to keep it warm."]])

	_supper(n, "exchange", "Supper is nine very small things on nine very small plates, sent over from the Exchange. There's a card. 'With compliments.' Quill has turned it over, and is reading the back.", [
		["exchange==impound", "Everything in that building had a price on it, Ambassador. I think that I had one. And now there's one locked door, with something behind it that isn't for anybody. I find that I stand up straighter when I think of it."],
		["exchange==marker", "I've known people who'd promise anything, and I've known people who wouldn't promise at all. I had never met one who'd sign for a thing and leave the price blank. I put the kettle on. I didn't know what else one does."],
		["exchange==told", "You told them what it was. I think you hoped that they'd be ashamed. And forty paddles went up. I was watching the Auctioneer. She shut her eyes, just for a moment. I don't believe that it was the money."],
		["ro_lot==taken", "It went for seven thousand, and it came back for nothing, because an old man was careless with a parcel. I've written to thank Factor Kesh for being such a fool. I expect that he'll frame it."],
		["ro_lot==kept", "It went to a shelf, and it's ended up beside an old man's bed, being said good night to. I could never have put that in a recommendation, Ambassador. I'd have been sent home for tests."],
		["", "It went for seven thousand, to stand on a shelf. You didn't say anything. I've asked myself since if I ought to have coughed."]],
		"What would they have paid for you?", [
		["", "One of them had got as far as a figure. I'm told it was a good one. I went and stood in the corridor for a while. And then you came round the corner, and you said, 'There you are.' I don't know what that would fetch."]], [
		["", "On the back of the card, very small, it says, 'Compliments: waived.' By then you've eaten all nine, and you're hungrier than when you began. Quill makes toast."]])

	_supper(n, "concord", "Supper is basil. There's some pasta underneath. It would seem that one shouldn't tell a botanist how much one likes a smell. Quill has put the chipped cup at your place, and turned it so that the chip faces you.", [
		["protocol==yes", "An agreement that nobody signed, between two people who weren't allowed to make it. I didn't know where to put it. In the end I filed it under 'Friends'. I can always move it, if you'd sooner."],
		["protocol==no", "You told her no, and I believe that she was pleased. I've been back over it. I should think she's had forty years of people telling her yes, and every one of them wanted something."],
		["", "'Ask me again when I know you.' I thought that was rather well done. Most people would have said yes, or said no. You went and gave her something to look forward to."]],
		"Are we any different from them, Quill?", [
		["th_honest", "You told her that it keeps you awake, and she put down her cup. So does she lie awake, it turns out. If there's a difference that matters, I don't think that it's in the flags. I think it's in who's still up at three in the morning."],
		["", "They send a bill, and we don't. I used to think that was the whole of it. But theirs comes with the goods, Ambassador. Ours comes along years afterwards, and it's generally addressed to somebody else."]], [
		["", "You drink from the side with the chip in it. It's quite comfortable, once you know where it is. Quill doesn't say a word, but it has the look of somebody who has won a bet."]])
	return n

# The menu for the small places, all eleven of them, and the ways to it.
static func weave(n: Dictionary) -> void:
	var small := []
	var owed := []
	for place in [[WORLDS, NAMES], [Again.WORLDS, Again.NAMES]]:
		for w in place[0]:
			var c: String = w + "_done & !sup_" + w
			small.append({ "t": "Let's talk about " + place[1][w] + ".", "if": c, "to": "sup_" + w })
			owed.append([c, "sup_menu_s"])
			n["ewr_table"]["branch"].push_front([c, "sup_set"])
			n["sup_hub"]["branch"].push_front([c, "sup_hub_on"])
	small.append({ "t": "Something else.", "to": "sup_menu" })
	n["sup_small"] = { "who": "quill", "t": "The small places. I keep those in a drawer of their own. They take up a good deal more room than you'd think.", "ch": small }
	# At supper they have a menu to themselves, so that the list fits, and it's only
	# offered while there's one of them still to talk over.
	var with: Dictionary = n["sup_menu"].duplicate(true)
	var m: Array = with["ch"]
	# before "Six worlds, Quill" and "Nothing tonight"
	m.insert(m.size() - 2, { "t": "One of the small places.", "to": "sup_small" })
	n["sup_menu_s"] = with
	n["sup_menu_n"] = n["sup_menu"]
	owed.append(["", "sup_menu_n"])
	n["sup_menu"] = { "branch": owed }

# How each of them is getting on, for the last page of the story: three to a card at most.
const CARD := 345
static func echo(s: Dictionary) -> Array:
	var bits := []
	for w in WORLDS:
		if s.get(w + "_done", false):
			bits.append(_echo(w, s))
	var out := []
	for b in bits:
		if out.is_empty() or str(out[-1][1]).length() + str(b[0]).length() >= CARD:
			out.append(["sys", b[0], b[1]])
		else:
			out[-1][1] += " " + b[0]
	return out

static func _echo(w: String, s: Dictionary) -> Array:
	match w:
		"tycho":
			return [str({
				"rule": "On Tycho somebody's letter home has a small box on it. They've ticked it, and thought about it, and unticked it.",
				"told": "The Service is still deciding about Halima Diallo. She has run out of shower, and is growing tea in the kettle.",
				"taught": "On Tycho a grey box in a knitted cover has held one letter back for four days. An old woman is sitting up with it." }.get(str(s.get("tycho", "")),
				"At the foot of the hardest letters, now, there's a line that isn't from the sender. 'There's a chair at Tycho.' People come.")), "tycho_earthrise"]
		"brink":
			if s.get("bk_astrid", "") == "goes":
				return ["On Brink there's an oak tree. It's four inches high, and thirty people have opinions about it.", "brink_aurora"]
			if s.get("brink", "") == "trade":
				return ["Brink has sold out of beans until the spring. The founder tells everybody so. He tells them twice.", "brink_aurora"]
			if s.get("brink", "") == "gift":
				return ["On Brink, on the first of every month, a man goes to look at a pump for an hour. It's in perfect order.", "brink_aurora"]
			return ["On Brink they've managed. They always have. There's a shirt tied to a pole by the landing field, just in case.", "brink_aurora"]
		"ember":
			return [str({
				"share": "At Ember forty people have voted on what colour to paint their lift. It took nine hours. It's yellow.",
				"meridian": "At Ember there's a tag on the new cable, in a very neat hand. 'Flag eleven. Only admiring.'",
				"closed": "At Ember one of the flags has gone, and the hopper hasn't. Somebody has added a line to the sign. 'MIND EACH OTHER.'" }.get(str(s.get("ember", "")),
				"At Ember they ride the lift without a thought. There isn't a soul there who could tell you whose it is.")), "ember_dock"]
		"quiet":
			if s.get("ro_back", false):
				return ["On a moon with no name there are two glove-prints in the dust, one on each side of a light.", "vault_opens"]
			if s.get("quiet", "") == "left":
				return ["On a moon with no name there's a light, and one glove-print beside it. It's as sharp as the day that you made it.", "vault_opens"]
			if s.get("quiet", "") == "took":
				return ["On a moon with no name, in the dust, there's one clean place the shape of a leaf.", "vault_opens"]
			return ["On a moon with no name there's a round door, shut. It isn't in any hurry.", "quiet_moon_vault"]
		"mags":
			return [str({
				"legit": "Mags' Rest has an anthem. It's a drain pump, and people stand up for it.",
				"reported": "Every year Dock Officer Petrov takes his holiday at Mags' Rest, and every year, while he's there, he loses nine crates." }.get(str(s.get("mags", "")),
				"Mags' Rest isn't on anybody's list. There's a stool at the end of the bar that's nobody's, either. It's always been dusted.")), "station_drifter"]
		"exchange":
			var lot := str(s.get("ro_lot", ""))
			if s.get("exchange", "") == "sold" and lot != "":
				return ["Factor Kesh has mislaid another parcel. He's said to be getting very good at it." if lot == "taken" else "Every night an old man says good night to a piece of glass. Lately, he swears, it has begun to get a little brighter first.", "station_varr"]
			return [str({
				"impound": "At the Exchange there's still one door that nobody can buy their way through. It's the most visited thing on the station.",
				"marker": "Varr children are taken to see a plinth by the door of the Exchange, and told that a stranger once put a promise on it.",
				"told": "In the Meridian's own vault somebody has left a night-light burning, next to a piece of dark glass. Nobody will own up to it." }.get(str(s.get("exchange", "")),
				"On Varr Prime there's a maid who dusts one shelf a good deal more often than she's asked to.")), "station_varr"]
	return [str({
		"yes": "Last month two envoys were both late for the same world. They'd met on the way, and got talking.",
		"no": "Somewhere there's an envoy in a very good coat who reads your reports before anybody else does, and argues with them aloud." }.get(str(s.get("protocol", "")),
		"A line has come from a blue ship, on no official channel. 'Do you know me yet? T.'")), "two_envoys"]
