extends RefCounted







const PLACES := ["tycho", "quiet", "brink", "ember"]

static func missions() -> Dictionary:
	return {
		"ty_m": { "steps": ["ty_met"], "done": "tycho_done", "w": "tycho", "title": "Tycho Relay", "text": "'No emergency. A visitor would be welcome. H. Diallo.' The relay keeper is in the dome, north of the landing pad." },
		"qm_m": { "steps": ["qm_open", "qm_read", "quiet"], "done": "quiet_done", "w": "quiet", "title": "The Quiet Moon", "text": "A moon off the lanes, flagged by Survey and then un-flagged. There is something in the cliff north of where you set down." },
		"bk_m": { "steps": ["bk_met_tobias", "bk_bean"], "done": "brink_done", "w": "brink", "title": "Brink", "text": "Two messages from one settlement. 'Brink requires nothing. T. Kell.' And: 'Brink requires antibiotics, a pump seal, and for someone to make him say so. R. Menon.' The long hall is north of the landing field; the infirmary is the dome to its west; somebody is welding by the greenhouse, east." },
		"em_m": { "steps": ["em_met_dolores", "em_ledger"], "done": "ember_done", "w": "ember", "title": "Ember Dock", "text": "'Requesting an ambassador to settle a dispute. Bring a sense of humour. D. Reyes.' The foreman's office is in the dock building, north. The canteen is through the side door, east of it. The pit-head is to the west." },
	}

static func journal() -> Dictionary:
	return {
		"ty_w": { "cat": "Worlds", "world": "Tycho Relay", "title": "Tycho Relay", "text": "A one-person station on a grey lunar plain, with Earth huge in a black sky. Every message between Earth and its ambassadors passes through it: nineteen days out, nineteen back, and one keeper in the middle making sure nothing is dropped." },
		"ty_p_halima": { "cat": "People", "world": "Tycho Relay", "title": "Halima Diallo", "text": "Keeper of the relay, alone, for eleven years. Knits. Grows tea in the shower. Formidably calm. They're replacing her with a box next month.", "more": [["ty_r_held", "In eleven years she has delayed two hundred and fourteen messages, each by a few days, each because the person it was for was in the middle of something that could not bear it."]] },
		"ty_r_held": { "cat": "Records", "world": "Tycho Relay", "title": "The held messages", "text": "A death, a divorce, a house burned down: news that would arrive in the middle of a negotiation nineteen days from home, where nothing could be done about it. Halima held each one until the work was finished. Nobody asked her to. Nobody knew. Once or twice, the sender asked." },
		"qm_w": { "cat": "Worlds", "world": "The Quiet Moon", "title": "The Quiet Moon", "text": "A dark basalt moon with no base, no beacon and no name. In a black cliff: a sloping face of dark glass and pale stone, and a round door whose spiral closes into something like an eye." },
		"qm_a_vault": { "cat": "Artifacts", "world": "The Quiet Moon", "title": "The vault", "text": "Four hundred and twelve niches, each the size of a hand, each with a spiral socket, all empty. The fragments on Earth and elsewhere were not lost things. They were sent out from here, one by one, on purpose.", "more": [["qm_ring | quiet_done", "Beyond the niches there's a ring of seven pedestals, with a picture on each. When you came, one of them still held its fragment."]] },
		"qm_r_wall": { "cat": "Records", "world": "The Quiet Moon", "title": "The writing on the spiral wall", "text": "'We tended too much. Now we listen. We do not come.' Carved once, large, where anyone opening the vault would have to read it. Not a warning, and not an apology. A decision, written down by people who expected to be asked about it." },
		"bk_w": { "cat": "Worlds", "world": "Brink", "title": "Brink", "text": "An ice moon, and on it thirty people who left Earth on purpose. They found paradise unbearable and came to the hardest place they could reach. Domes patched with scrap. One greenhouse. Eleven books." },
		"bk_p_tobias": { "cat": "People", "world": "Brink", "title": "Tobias Kell", "text": "Founder of Brink. Gaunt, white-bearded, wrapped in patched layers. 'On Earth, nothing I did was needed. Here, if I don't mend the pump, thirty people die. I have never been so happy.' Has never once admitted regretting it, and may not." },
		"bk_p_astrid": { "cat": "People", "world": "Brink", "title": "Astrid Kell", "text": "His daughter, born on the ice. Welder. Bred a bean that fruits at ten below. Has never seen Earth and wants to, once, 'to know what he ran from'." },
		"bk_p_ravi": { "cat": "People", "world": "Brink", "title": "Dr Ravi Menon", "text": "Brink's only doctor, running out of everything. Keeps a ledger of every dose given in nine years. Sent the second message. 'He'll take a trade. He won't take a present.'" },
		"bk_p_sol": { "cat": "People", "world": "Brink", "title": "Sol", "text": "Tobias's grandchild, and Brink's whole radio department. Has never seen a tree, and has questions about who does the watering." },
		"em_w": { "cat": "Worlds", "world": "Ember Dock", "title": "Ember Dock", "text": "A mining outpost on a rust-red moon under a banded giant. A joint venture: the Coalition's licence, the Meridian's capital, forty human miners who came here to be paid. Wages. They find the idea thrilling." },
		"em_p_dolores": { "cat": "People", "world": "Ember Dock", "title": "Dolores Reyes", "text": "Foreman. Hard hat, enormous laugh. Has halved the loads in the lift on her own authority while two governments argue about whose cable it is." },
		"em_p_lune": { "cat": "People", "world": "Ember Dock", "title": "Factor Lune", "text": "The Meridian's quartermaster at Ember. Sleeves rolled, coat dusty, the only Varr you have met who has ever carried anything. Has flagged the lift cable nine times." },
		"em_p_kwame": { "cat": "People", "world": "Ember Dock", "title": "Kwame", "text": "Miner. Dusty, earnest, a harmonica in his pocket. Has an idea about the cable that nobody asked him for." },
		"em_r_clause": { "cat": "Records", "world": "Ember Dock", "title": "Clause 14", "text": "'Surface plant is the charge of the Meridian. Shaft plant is the charge of the Coalition.' The lift is both. Six months of letters, nineteen days each way. The cable costs four-tenths of one per cent of what the mine makes in a year." },
	}

# How many leaves of dark glass are aboard, besides this one.
const ORDER := ["A", "A second", "A third", "A fourth"]
static func leaves(s: Dictionary, but: String) -> int:
	var n := 0 if s.get("frag_gone", false) else 1
	for k in ["frag_oum", "frag_quiet", "frag_lot"]:
		if k != but and s.get(k, false):
			n += 1
	return n

static func hint(s: Dictionary) -> String:
	var loc := str(s.get("loc", ""))
	if loc == "tycho":
		if not s.get("ty_met", false):
			return "The keeper is in the dome, north of the pad. She asked for a visitor, not for help. I'd go as one."
		return "She asked us here for a reason and hasn't said it. The wall of paper slips by the window, perhaps. Then I'd simply ask her."
	if loc == "quiet":
		if not s.get("qm_open", false):
			return "North. The cliff. There is a door in it, and I am fairly sure it has been waiting for something you carry."
		if not s.get("qm_read", false):
			return "The far wall of the long chamber is carved. I'd read it before going any further in. People who carve things that large generally want them read."
		return "There is a second chamber beyond the spiral. After that, the helm. I'll go wherever you decide; I'd only ask that you decide slowly."
	if loc == "brink":
		if not s.get("bk_met_tobias", false):
			return "The long hall, north of the field. The founder will tell you they need nothing. I'd let him. Then I'd see the doctor, in the dome to the west."
		if not s.get("bk_bean", false):
			return "The doctor says he'll take a trade and not a gift. Somebody is welding by the greenhouse, east of the hall. I'd find out what this place makes."
		return "You know what they need and what they have. The founder is the one who has to say yes. He's in the hall."
	if loc == "ember":
		if not s.get("em_met_dolores", false):
			return "The foreman's office: the big door of the dock building, north. Follow the laughing."
		if not s.get("em_ledger", false):
			return "There's a Varr quartermaster in the canteen, east door. If anyone here has actual numbers, it will be her."
		return "You've heard the foreman, the quartermaster and, if you've been to the canteen, a miner with an idea. The foreman is waiting for an answer."
	return ""

static func nodes() -> Dictionary:
	var n := { }
	n["small_fly"] = { "who": "sys", "t": "{star_small}", "ch": [
		{ "t": "TYCHO RELAY: 'A visitor would be welcome.'", "if": "!tycho_done", "to": "ty_go" },
		{ "t": "BRINK: 'Brink requires nothing.'", "if": "!brink_done", "to": "bk_go" },
		{ "t": "EMBER DOCK: 'Bring a sense of humour.'", "if": "!ember_done", "to": "em_go" },
		{ "t": "A light with no request attached.", "if": "!quiet_done", "to": "qm_go" },
		{ "t": "MAGS' REST: 'Tug adrift. You'll do.'", "if": "!mags_done", "to": "mr_go" },
		{ "t": "THE MERIDIAN EXCHANGE: 'Lot 9.'", "if": "!exchange_done", "to": "mx_go" },
		{ "t": "CONCORD STATION: 'Envoy Thessaly requests the pleasure.'", "if": "worlds>=1 & !concord_done", "to": "cs_go" },
		{ "t": "THE THIRD OPINION: 'Good evening. We have eleven days and a list.'", "if": "worlds>=1 & !reach_done", "to": "rc_go" },
		{ "t": "A voice, very clear, and then a pause: 'Do come in. ...Please.'", "if": "worlds>=1 & !harbour_done", "to": "hb_go" },
		{ "t": "WEEKEND: 'Come any time. We're not doing anything.'", "if": "worlds>=2 & reach_done | rc_weekend & !weekend_done", "to": "wd_go" },
		{ "t": "Something knocking: 'Is there anyone in there? We mean the metal one.'", "if": "worlds>=3 & !clinker_done", "to": "ck_go" },
		{ "t": "Where there is no light at all: 'You need not.'", "if": "worlds>=2 & wn_met | worlds>=3 & !went_done", "to": "wn_go" },
		{ "t": "Back.", "to": "" }] }




	n["ty_go"] = { "who": "quill", "t": "Tycho Relay. Luna. Two days; it is practically next door. 'No emergency. A visitor would be welcome. H. Diallo.' Every word you have ever had from home went through her hands, Ambassador. I'd go.", "ch": [
		{ "t": "Set the course.", "to": "ty_go2" },
		{ "t": "Let me think.", "to": "" }] }
	n["ty_go2"] = { "who": "sys", "bg": "tycho_earthrise", "set": ["loc=tycho", "j:ty_w", "m:ty_m"], "t": [
		"The Moon. Grey plain, black sky, and hanging over the horizon, enormous and blue, the place you are from. You hadn't expected it to be so bright.",
		"One dome. One dish. One lit window. You set down beside a line of boot-prints that all belong to the same pair of boots."], "to": "" }
	n["ty_hatch"] = { "who": "sys", "t": "The boarding hatch. Suit sealed. Outside: no air, no sound, and Earth.", "ch": [
		{ "t": "Step outside.", "to": "!warp:tycho,20,25.3,u" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["ty_helm"] = { "who": "quill", "t": "She asked for a visitor, Ambassador. I don't think we've finished visiting.", "to": "" }
	n["ty_starmap"] = { "who": "sys", "t": "The map shows Luna, and Earth beside it, close enough to cover with one hand.", "to": "" }
	n["ty_comms"] = { "who": "sys", "t": "The long-range set. For once there is no delay to speak of: the relay is four hundred metres away. The light is steady. Somebody is keeping it steady.", "to": "" }
	n["ty_qs"] = { "who": "quill", "t": "Ambassador. I've wiped my casing on the mat. It seemed expected.", "ch": [
		{ "t": "Where should I look next?", "to": "_hint" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["ety_halima"] = { "branch": [["ty_asked", "ty_ha_decide"], ["ty_met", "ty_ha_hub"], ["", "ty_ha_1"]] }
	n["ty_ha_1"] = { "who": "halima", "set": ["ty_met", "j:ty_p_halima"], "t": [
		"There you are. Halima Diallo. Helmet on the hook, boots on the mat; I've only the one floor. Tea? It's real. I grow it in the shower.",
		"Eleven years I've kept this relay. Nineteen days out, nineteen back, and one old woman in the middle seeing that nothing's dropped. They're replacing me with a box next month. That's not why I asked you."], "to": "ty_ha_hub" }
	n["ty_ha_hub"] = { "who": "halima", "t": "Sit. The chair's only for me, but I've a crate.", "ch": [
		{ "t": "Eleven years, alone?", "if": "!ty_alone", "set": ["ty_alone"], "to": "ty_ha_alone" },
		{ "t": "Do you ever get a message that isn't for anyone?", "if": "ty_alone & !ty_dark", "set": ["ty_dark"], "to": "ty_ha_dark" },
		{ "t": "Then why did you ask me?", "to": "ty_ha_why" },
		{ "t": "I'll look round, if I may.", "to": "" }] }
	n["ty_ha_alone"] = { "who": "halima", "t": "Alone? I've four thousand people's letters going through my kitchen. I know whose mother is ill and whose garden's flooded. I've never been so crowded in my life. I simply don't have to feed any of them.", "to": "" }
	n["ty_ha_dark"] = { "who": "halima", "t": "One. Every spring, in no language I've got. It sounds like somebody counting. It goes by out past the relay, forty little gaps in the stars, nose to tail, no lamps. I flash the dish at them. They've never once flashed back. But they do dip, all forty, one after another. It takes ten minutes.", "to": "ty_ha_hub" }
	n["ty_ha_why"] = { "who": "halima", "set": ["ty_asked", "j:ty_r_held"], "t": [
		"Because I've been doing something for eleven years that isn't in the manual, and the box won't do it, and I can't decide whether that's a loss or a mercy.",
		"Sometimes a message comes through for one of you: a death, a house burned down. And I look at the log, and that ambassador is nineteen days away in the middle of stopping a war. So I hold it. Three days. Five. Until the work's done.",
		"Two hundred and fourteen times. Nobody asked me to. Nobody knows. You're the first I've told. And I've one here for you. Six days old."], "ch": [
		{ "t": "Give it to me. Now.", "to": "ty_letter" },
		{ "t": "Who decided I shouldn't have it?", "to": "ty_who" }] }
	n["ty_who"] = { "who": "halima", "t": "This time? Your mother. It's in the header: 'Not until the work is done.' I don't often get asked. Mostly I decide. That's the part I wanted to say to somebody's face.", "to": "ty_letter" }
	n["ty_letter"] = { "who": "sys", "set": ["ty_letter"], "t": [
		"It is from your mother. 'Your father had a fall. He is mending; don't come. He is cross that he can't write himself, and crosser that I've told you at all.'",
		"'The tree fruited. He has saved you one. It will be long gone before you're home. He knows that. He saved it anyway. Do your work, {name}. We're here.'",
		"Six days. You count back to what you were doing six days ago, and whether you'd have done it as well."], "to": "ty_ha_decide" }
	n["ty_ha_decide"] = { "who": "halima", "t": "So. The box arrives in a month. It will pass every message the instant it lands, the way the manual says. What do I do about that, Ambassador?", "ch": [
		{ "t": "Make it a rule. Senders and ambassadors choose, in advance.", "set": ["tycho=rule"], "to": "ty_d_rule" },
		{ "t": "Tell Earth everything. Let them decide.", "if": "earth==withdraw", "set": ["tycho=told"], "to": "ty_d_told" },
		{ "t": "Tell the Service everything. Let them decide.", "if": "!earth==withdraw", "set": ["tycho=told"], "to": "ty_d_told" },
		{ "t": "Teach the box to do what you did.", "set": ["tycho=taught"], "to": "ty_d_taught" },
		{ "t": "Say nothing. Let it end with you.", "set": ["tycho=kept"], "to": "ty_d_kept" }] }
	n["ty_d_rule"] = { "who": "halima", "t": "...A tick-box. 'Hold hard news until I'm done: yes, no.' Eleven years of lying awake, and it could have been a tick-box. Yes. Then it's theirs to choose and not mine to guess. I'll draft it tonight. I'll put my two hundred and fourteen in the annex, so they know why.", "to": "ty_pref" }
	n["ty_d_told"] = { "who": "halima", "t": "All of it. They'll call it tampering. It was. I'd like it on the record that I knew what it was while I did it. Thank you. I think I wanted somebody to tell me to.", "to": "ty_pref" }
	n["ty_d_taught"] = { "who": "halima", "t": "A box that decides what you can bear. Hm. I had a face, and a kettle, and I lay awake over each one. I'll write it the rules I used. I'm not sure they were rules. I'm not sure it'll lie awake.", "to": "ty_d_taught2" }
	n["ty_d_taught2"] = { "who": "quill", "t": "For the record, Ambassador: I'm a machine, and I wouldn't want the job. Not because I couldn't do it. Because nobody could check me, and I'd know that.", "to": "ty_pref" }
	n["ty_d_kept"] = { "who": "halima", "t": "Then it stops with me. From next month everyone gets everything the moment it lands, and nobody will ever know there was another way. Perhaps that's cleaner. It's certainly quieter.", "to": "ty_pref" }
	n["ty_pref"] = { "who": "halima", "t": "And you, {name}? I've a month left on the switch. If something comes for you: at once, or when the work's done?", "ch": [
		{ "t": "At once. Always. It's mine to carry.", "set": ["msg_pref=all"], "to": "ty_end" },
		{ "t": "When the work is done.", "set": ["msg_pref=held"], "to": "ty_end" },
		{ "t": "Whatever the sender asks.", "set": ["msg_pref=sender"], "to": "ty_end" }] }
	n["ty_end"] = { "who": "halima", "t": "Noted. In ink. Now finish your tea. And take this; I only made the one, and I've never known why. Perhaps it was for this.", "to": "!end:tycho" }
	n["ety_slips"] = { "branch": [["ty_slips", "ty_sl_again"], ["", "ty_sl_1"]] }
	n["ty_sl_1"] = { "who": "sys", "set": ["ty_slips"], "t": [
		"A wall of paper slips, hundreds, pinned edge to edge. Each is a message, copied out by hand. Each is addressed to somebody who was dead, or lost, before it arrived.",
		"One near the window: 'AMB. R. CASTELLAN, COURIER WREN.' From a sister. It reached Tycho nine days after the Wren came home without her."], "to": "ty_sl_2" }
	n["ty_sl_2"] = { "who": "quill", "t": "...That was my second. I didn't know there was a letter.", "ch": [
		{ "t": "Read it to Quill.", "set": ["ty_quill_letter"], "to": "ty_sl_read" },
		{ "t": "Leave it on the wall.", "to": "" }] }
	n["ty_sl_read"] = { "who": "sys", "t": "You read it aloud. It is about nothing: a dog, a leaking roof, a joke that needs the sister's voice. Quill's lamp dims almost to nothing while you read, and stays that way for some time after.", "to": "ty_sl_read2" }
	n["ty_sl_read2"] = { "who": "quill", "t": "Thank you. I should like it noted that somebody read it. That seems to be what the wall is for.", "to": "" }
	n["ty_sl_again"] = { "who": "sys", "t": "The wall of slips. Halima's hand on every one. 'Somebody should have read them once,' she says, not looking up from her knitting.", "to": "" }
	n["ety_console"] = { "who": "sys", "t": "The relay console: dozens of small lights, each an ambassador somewhere. One is yours. It is steady. Beside the switch marked HOLD, the label has been worn blank by a thumb.", "to": "" }
	n["ety_knit"] = { "who": "sys", "t": "Shelves of wool and finished knitting, sorted by colour. Scarves, mostly, each with a name-tag. None has been posted. There is nowhere on the Moon to post them from, and she has not let that stop her.", "to": "" }
	n["ety_earth"] = { "who": "sys", "t": "A round window, full of Earth. From here you can cover it with one hand. You try it. Then you take the hand away, quickly.", "to": "" }
	n["ety_marker"] = { "who": "sys", "t": "A cairn of grey stones with a brass plaque. 'TYCHO RELAY. KEEPERS.' Four names. The last is H. DIALLO, with a first date and a dash. Somebody has already cut the space for the second date. It was her.", "to": "" }
	n["ety_dish"] = { "who": "sys", "t": "The dish, turning slowly to keep Earth in its bowl. Everything anyone has ever said to you from home came down that arm.", "to": "" }
	n["ety_rover"] = { "who": "sys", "t": "A six-wheeled rover under a film of dust. The odometer reads forty-one kilometres. In eleven years.", "to": "" }




	n["qm_go"] = { "who": "quill", "t": "A light with no request. A moon, eleven days off the lanes. Survey flagged it and then, I notice, un-flagged it. In the margin, in Noor's hand: 'DO NOT GO WITHOUT ME.' She is some weeks away. I am only saying that it's there.", "ch": [
		{ "t": "Set the course.", "to": "qm_go2" },
		{ "t": "Not without Noor.", "to": "" }] }
	n["qm_go2"] = { "who": "sys", "bg": "quiet_moon_vault", "set": ["loc=quiet", "j:qm_w", "m:qm_m"], "t": [
		"Black rock under starlight. No beacon answers. No dust has been disturbed here by anything, ever.",
		"Then the lamps find the cliff, and the cliff is not a cliff. A sloping face of dark glass and pale stone. A round door. A spiral that closes, at its centre, into something very like an eye."], "to": "" }
	n["qm_hatch"] = { "who": "sys", "t": "The boarding hatch. Suit sealed. Outside, nothing has ever made a sound.", "ch": [
		{ "t": "Step outside.", "to": "!warp:quiet,20,27.3,u" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["qm_helm"] = { "who": "quill", "t": "The helm. We can go whenever you say. I don't think this place minds either way. I'm not sure it minds anything.", "ch": [
		{ "t": "Leave the Quiet Moon.", "to": "qm_leave" },
		{ "t": "Not yet.", "to": "" }] }
	n["qm_leave"] = { "branch": [["quiet", "qm_leave2"], ["qm_read", "qm_leave_unread"], ["qm_open", "qm_leave_unread"], ["", "qm_leave_shut"]] }
	n["qm_leave_shut"] = { "who": "sys", "set": ["quiet=shut"], "t": "You lift. Below, the door has not opened and the eye has not moved. It will be exactly like that for another ten thousand years, or until somebody comes back with the right thing in their pocket.", "to": "!end:quiet" }
	n["qm_leave_unread"] = { "who": "sys", "set": ["quiet=unread"], "t": "You lift. Behind you the round door turns closed, unhurried, the way a flower shuts.", "to": "!end:quiet" }
	n["qm_leave2"] = { "who": "sys", "t": "You lift. Behind you the round door turns closed, unhurried, the way a flower shuts.", "to": "!end:quiet" }
	n["qm_starmap"] = { "who": "sys", "t": "The map shows a moon with no name. Survey's flag is still there, with a line through it.", "to": "" }
	n["qm_comms"] = { "who": "sys", "t": "The long-range set. Nothing. You have never been anywhere with so little to say.", "to": "" }
	n["qm_qs"] = { "who": "quill", "t": "I'm here, Ambassador. I thought I'd say so. It's very quiet.", "ch": [
		{ "t": "Where should I look next?", "to": "_hint" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["eqm_door"] = { "branch": [["qm_open", "qm_door_again"], ["frag_oum | frag_lot", "qm_door_open"], ["!frag_gone", "qm_door_open"], ["", "qm_door_no"]] }
	n["qm_door_open"] = { "who": "sys", "bg": "vault_opens", "set": ["qm_open"], "t": [
		"The fragment in your pocket is warm through the suit. You hold it up. In the centre of the door, the eye turns to it.",
		"The spiral unwinds without a sound. Aqua light spills out across the black dust, over your boots, and stops exactly at the Wren's landing legs, as if it had measured."], "to": "qm_door_q" }
	n["qm_door_q"] = { "who": "quill", "t": "It opened for a piece of itself. I would like to say I'm not frightened. I'm a little frightened. It's a very polite door.", "to": "" }
	n["qm_door_no"] = { "who": "sys", "t": "A round door of dark glass, taller than the ship. The eye at its centre does not turn. Your pocket is empty; you left the fragment on Sedge, where it was needed. The door has no way of knowing you are a friend of the family.", "to": "" }
	n["qm_door_again"] = { "who": "sys", "t": "The door stands open. The light inside does not flicker.", "to": "" }
	n["eqm_pylon"] = { "who": "sys", "t": "A leaning pylon of dark glass, spiral-cut, half buried. There are a dozen, in two lines, like an avenue. Whoever walked up it was taller than you, and in no hurry.", "to": "" }
	n["eqm_niches"] = { "who": "sys", "set": ["j:qm_a_vault"], "t": "Niches, row on row, each the size of a hand, each with a spiral socket at the back. Quill counts them. Four hundred and twelve. All empty. The dust in them has never been touched: whatever they held was taken out carefully, long ago, by the people who put it in.", "to": "qm_niche_q" }
	n["qm_niche_q"] = { "branch": [["src_open", "qm_niche_s"], ["sedge_done", "qm_niche_s2"], ["", "qm_niche_p"]] }
	n["qm_niche_s2"] = { "who": "quill", "t": "Four hundred and twelve. Ambassador, I know that number. The river on Sedge floods every four hundred and twelve days. I had taken that for a fact about a river. I don't think it was ever only that.", "to": "" }
	n["qm_niche_s"] = { "who": "quill", "t": "Four hundred and twelve. Ambassador, I know that number. The river on Sedge floods every four hundred and twelve days. I had taken that for an accident of the machine. I don't think they had accidents.", "to": "" }
	n["qm_niche_p"] = { "who": "quill", "t": "Four hundred and twelve. Each one the size of the fragment in your pocket. They weren't lost here and there across the stars, Ambassador. They were sent.", "to": "" }
	n["eqm_wall"] = { "branch": [["qm_read", "qm_wall_again"], ["", "qm_wall_1"]] }
	n["qm_wall_1"] = { "who": "sys", "t": "The end wall is one enormous spiral, and along its arms, cut deep, a few marks repeated in different orders. Beside each group, a small picture. It is writing, and it has been made as easy as its makers knew how.", "ch": [
		{ "t": "Work it out.", "to": "!mini:vault>qm_wall_done" },
		{ "t": "Let Quill work it out.", "to": "qm_wall_done" }] }
	n["qm_wall_done"] = { "who": "quill", "set": ["qm_read", "j:qm_r_wall"], "t": [
		"'We tended too much. Now we listen. We do not come.'",
		"That's all of it. Carved once, large, where anyone who opened this door would have to read it first. It isn't a warning. I think it's an answer, to a question they knew somebody would arrive with."], "to": "qm_wall_q" }
	n["qm_wall_q"] = { "branch": [["tessera_done", "qm_wall_t"], ["", "qm_wall_done2"]] }
	n["qm_wall_t"] = { "who": "quill", "t": "You and I have met the one who was left behind when they decided that, Ambassador. I don't think that anybody ever read this wall to it. I should like to go back, one day, and do that.", "to": "qm_wall_done2" }
	n["qm_wall_done2"] = { "who": "sys", "t": "At the centre of the spiral, the carved eye turns. The wall parts along one arm. Beyond it there is a second, smaller light.", "to": "" }
	n["qm_wall_again"] = { "who": "sys", "t": "'We tended too much. Now we listen. We do not come.' The way through stands open.", "to": "" }
	n["qm_wall_shut"] = { "who": "sys", "t": "The spiral wall. If there is a way through, it has not been offered yet.", "to": "" }
	n["eqm_ring"] = { "branch": [["tessera_done", "qm_ring_been"], ["tessera | chart_tessera", "qm_ring_heard"], ["", "qm_ring_new"]] }
	for v in [["qm_ring_new", "And one you don't know: three peaks under a ringed sun. Those six are empty."],
			["qm_ring_heard", "And three peaks, under a ringed sun. You've heard of that one. Those six are empty."],
			["qm_ring_been", "And three peaks, under a ringed sun. Somebody has cut the terraces in, very small. You've walked up them. Those six are empty."]]:
		n[v[0]] = { "who": "sys", "set": ["qm_ring"], "t": [
			"A round room. Seven low pedestals in a ring. On the side of each, a small carved picture. A river with a wheel in it. A pool under stars. A wave with a spiral inside. Nine rings. A disc with an eye.",
			v[1]], "to": "qm_ring_q" }
	n["qm_ring_q1"] = { "who": "quill", "t": "I recognise some of those. So do you. They weren't things the gardeners left behind, Ambassador. They were placed. One world at a time. From this room.", "to": "" }
	n["qm_ring_q"] = { "branch": [["h_gard", "qm_ring_q1"], ["sedge_done | oum_done | halcyon_done | tessera_done", "qm_ring_q2"], ["", "qm_ring_q3"]] }
	n["qm_ring_q3"] = { "who": "quill", "t": "The disc with an eye is ours. It's been under a bell in the Archive for two hundred years. So I don't think these were things the makers of the glass left behind, Ambassador. They were placed. One world at a time. From this room.", "to": "" }
	n["qm_ring_q2"] = { "who": "quill", "t": "I recognise some of those. So do you. They weren't things the makers of the glass left behind, Ambassador. They were placed. One world at a time. From this room.", "to": "" }
	n["eqm_seventh"] = { "branch": [["quiet", "qm_sev_again"], ["", "qm_sev_1"]] }
	n["qm_sev_1"] = { "who": "sys", "t": [
		"The seventh pedestal still holds its fragment: a leaf of dark glass, standing on edge, faintly lit. The picture on this one is a plain circle with nothing in it.",
		"A world they hadn't chosen yet, when they stopped. Or a place left, on purpose, for whoever came next."], "ch": [
		{ "t": "Take it. Somebody should carry on the work.", "set": ["quiet=took", "frag_quiet"], "to": "qm_sev_take" },
		{ "t": "Leave it. It isn't ours to place.", "set": ["quiet=left"], "to": "qm_sev_leave" }] }
	n["qm_sev_take"] = { "who": "sys", "t": "It comes away from the pedestal as lightly as a leaf from a branch. Nothing closes. Nothing wakes. The room lets you. That is somehow the worst of it.", "to": "qm_sev_take2" }
	n["qm_sev_take2"] = { "who": "quill", "t": "Logged. Three of my four would have taken it, too. I only mention it. And, Ambassador: they wrote on the wall what they concluded about placing these. They did not write that they were wrong to begin.", "to": "" }
	n["qm_sev_leave"] = { "who": "sys", "t": "You take your hand back. The fragment's light steadies, as a candle does when a door is shut. On the pedestal's rim, in the dust, you have left one glove-print. You are the only person who has ever touched this room and decided not to.", "to": "qm_sev_leave2" }
	n["qm_sev_leave2"] = { "who": "quill", "t": "Logged. 'Now we listen.' I think you have just been the first human being to do what the wall says. I don't know if it's right. I know it's what they'd got to.", "to": "" }
	n["qm_sev_again"] = { "branch": [["quiet==took", "qm_sev_a_t"], ["", "qm_sev_a_l"]] }
	n["qm_sev_a_t"] = { "who": "sys", "t": "Seven pedestals. Seven empty.", "to": "" }
	n["qm_sev_a_l"] = { "who": "sys", "t": "The seventh fragment, on its pedestal, lit. One glove-print in the dust beside it.", "to": "" }




	n["bk_go"] = { "who": "quill", "t": "Brink. An ice moon, four days. Two messages, sent an hour apart. 'Brink requires nothing. T. Kell.' And: 'Brink requires antibiotics, a pump seal, and for someone to make him say so. R. Menon.' I have loaded the medical locker. I thought I'd mention it.", "ch": [
		{ "t": "Set the course.", "to": "bk_go2" },
		{ "t": "Let me think.", "to": "" }] }
	n["bk_go2"] = { "who": "sys", "bg": "brink_aurora", "set": ["loc=brink", "j:bk_w", "m:bk_m"], "t": [
		"Blue ice to the horizon, and over it a green aurora, slow as breath. In all that: a handful of domes patched with orange scrap, and one yellow window.",
		"Thirty people live here. Every one of them, or their parents, could have stayed on Earth and wanted for nothing. They wanted that least of all."], "to": "" }
	n["bk_hatch"] = { "who": "sys", "t": "The boarding hatch. Suit sealed. Outside it is two hundred below, and somebody has swept the landing field.", "ch": [
		{ "t": "Step outside.", "to": "!warp:brink,22,31.3,u" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["bk_helm"] = { "who": "quill", "t": "Two messages, Ambassador, and we've answered neither. I'd see the founder before we go. He is the one who has to live with whatever we do.", "to": "" }
	n["bk_starmap"] = { "who": "sys", "t": "Brink on the map: a white dot. The Service's note reads 'voluntary settlement; contact not sought'. Pencilled beside it: 'check on them anyway.'", "to": "" }
	n["bk_comms"] = { "who": "sys", "t": "The long-range set. A third message from Brink, just now, on a channel so weak it must be home-made: 'hello earth is it true about trees'.", "to": "" }
	n["bk_qs"] = { "who": "quill", "t": "Ambassador. My lens has frosted. I'm told that here it counts as character.", "ch": [
		{ "t": "Where should I look next?", "to": "_hint" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["ebk_tobias"] = { "branch": [["bk_met_tobias", "bk_to_hub"], ["", "bk_to_1"]] }
	n["bk_to_1"] = { "who": "tobias", "set": ["bk_met_tobias", "j:bk_p_tobias"], "t": [
		"Tobias Kell. You'll be the ambassador. I sent word we need nothing. I see the Service reads as well as it ever did.",
		"I'll tell you why we're here, since you'll ask. On Earth, nothing I did was needed. Not one thing. Here, if I don't mend the pump, thirty people die. I have never been so happy. Sit. Don't touch the gears; they're sorted."], "to": "bk_to_hub" }
	n["bk_to_hub"] = { "who": "tobias", "t": "Well?", "ch": [
		{ "t": "Earth's seed vault would trade for Astrid's beans.", "if": "bk_bean", "last": true, "to": "bk_to_trade" },
		{ "t": "The medical locker is yours. No conditions.", "if": "bk_met_ravi", "last": "bk_backdoor", "to": "bk_to_gift" },
		{ "t": "Astrid wants to see Earth.", "if": "bk_astrid_ask & !bk_astrid", "to": "bk_to_astrid" },
		{ "t": "Do you ever regret it?", "if": "!bk_to_regret", "set": ["bk_to_regret"], "to": "bk_to_regret" },
		{ "t": "Then I'll respect that, and go.", "if": "bk_met_ravi", "last": true, "to": "bk_to_nothing" },
		{ "t": "I'll look round.", "to": "" }] }
	n["bk_to_regret"] = { "who": "tobias", "t": "No. ...I regret the winters, for the children. I don't regret the reason. You've a world where nobody is needed and you call it paradise. I call it a waiting room with good food.", "to": "" }
	n["bk_to_astrid"] = { "who": "tobias", "t": [
		"...I know she does. She's wanted to since she was six, and asked me what a tree was, and I drew one badly.",
		"I left so she'd have something to push against. I never thought she'd push that way. If I say no, I'm the thing I left. So. What do you say, Ambassador? She'll ask what you said."], "ch": [
		{ "t": "Let her go. A courier can bring her back.", "set": ["bk_astrid=goes"], "to": "bk_to_as_go" },
		{ "t": "It isn't for me to say. Or for you.", "set": ["bk_astrid=goes", "bk_astrid_own"], "to": "bk_to_as_own" },
		{ "t": "Brink needs its welder this winter.", "set": ["bk_astrid=stays"], "to": "bk_to_as_stay" }] }
	n["bk_to_as_go"] = { "who": "tobias", "t": "Then she goes. Tell her to come back and say whether I was wrong. I'd rather hear it from her than wonder.", "to": "" }
	n["bk_to_as_own"] = { "who": "tobias", "t": "...No. It isn't. Thirty years I've said nobody here answers to anybody, and I nearly made an exception of my own daughter. She'll go. She'll come back or she won't. That's the whole of what I came here for.", "to": "" }
	n["bk_to_as_stay"] = { "who": "tobias", "t": "It does. I'll tell her you said so. She'll stay, and she'll weld, and she'll look at the sky. I know that look. I wore it for twenty years, facing the other way.", "to": "" }
	n["bk_to_trade"] = { "who": "tobias", "set": ["brink=trade"], "t": [
		"The beans. Earth wants something of ours. ...Say that again, slowly. I should like to enjoy it.",
		"A trade, then. At a rate, and we set it. Write it down as a sale; I'll not have it called aid in anybody's ledger. Ravi! Stop pretending you're not listening. Go and fetch your list."], "to": "!end:brink" }
	n["bk_to_gift"] = { "branch": [["bk_backdoor", "bk_to_gift_yes"], ["", "bk_to_gift_no"]] }
	n["bk_to_gift_yes"] = { "who": "tobias", "set": ["brink=gift"], "t": "No conditions. There's always a condition; the condition is that we took it. No. ...I'm going to check the pump. It'll take an hour. I shan't be looking at the infirmary door. I don't know what Ravi does in there and I never have.", "to": "!end:brink" }
	n["bk_to_gift_no"] = { "who": "tobias", "t": "A gift from Earth is a leash with a bow on it. No. Thank you. I mean the thanks. I also mean the no.", "to": "" }
	n["bk_to_nothing"] = { "who": "tobias", "set": ["brink=nothing"], "t": "...You're the first one who's believed me. I'm not sure I wanted to be believed quite so quickly. Safe flying, Ambassador. We'll manage. We always have. That's the point of us.", "to": "!end:brink" }
	n["ebk_ravi"] = { "branch": [["bk_met_ravi", "bk_ra_hub"], ["", "bk_ra_1"]] }
	n["bk_ra_1"] = { "who": "ravi", "set": ["bk_met_ravi", "j:bk_p_ravi"], "t": [
		"Ravi Menon. I sent the second message. Don't tell him; he knows. Look at the cabinet. Go on. I leave the doors open so I can't pretend.",
		"Winter is forty days off. I've two with the cough already. He'll take a trade; he won't take a present. Find me something this place has that Earth hasn't, and I'll have my antibiotics by the back door or the front."], "to": "bk_ra_hub" }
	n["bk_ra_hub"] = { "who": "ravi", "t": "Anything else? I've a pump seal to hold together with my thumb.", "ch": [
		{ "t": "If he refuses, would you take it anyway?", "if": "!bk_backdoor", "set": ["bk_backdoor"], "to": "bk_ra_back" },
		{ "t": "Why do you stay?", "if": "!bk_ra_why", "set": ["bk_ra_why"], "to": "bk_ra_why" },
		{ "t": "I'll see what I can find.", "to": "" }] }
	n["bk_ra_back"] = { "who": "ravi", "t": "In a heartbeat. I'm a doctor before I'm a principle. But he'd know, and something would go out of him. I've watched pride keep that man alive through nine winters. I'd rather not be the one who cures it.", "to": "" }
	n["bk_ra_why"] = { "who": "ravi", "t": "On Earth I was the four-hundredth-best physician in a city of perfect health. Here, last spring, I delivered a baby by lamplight with a kitchen spoon. Don't tell the Service about the spoon.", "to": "" }
	n["ebk_astrid"] = { "branch": [["bk_met_astrid", "bk_as_hub"], ["", "bk_as_1"]] }
	n["bk_as_1"] = { "who": "astrid", "set": ["bk_met_astrid", "j:bk_p_astrid"], "t": [
		"Mind the arc. Astrid Kell. I'd shake hands, but we'd both lose fingers. So you're from Earth. Actually from it. Say something. I want to hear if you sound different.",
		"That's the greenhouse. Half the panels are tape. What's inside is mine: beans. I've bred them fourteen years. They fruit at ten below. Dad says they taste of effort."], "to": "bk_as_hub" }
	n["bk_as_hub"] = { "who": "astrid", "t": "What?", "ch": [
		{ "t": "Earth has nothing that fruits at ten below.", "if": "!bk_bean", "set": ["bk_bean"], "to": "bk_as_bean" },
		{ "t": "What do you want, Astrid?", "if": "!bk_astrid_ask", "set": ["bk_astrid_ask"], "to": "bk_as_want" },
		{ "t": "Carry on.", "to": "" }] }
	n["bk_as_bean"] = { "who": "astrid", "t": "...Nothing? With all your everything? Hah. HAH. Then Earth wants something from Brink. Tell him that. Use those words. I want to be there. No, I don't; he'll cry and pretend it's the cold.", "to": "" }
	n["bk_as_want"] = { "who": "astrid", "t": "To see it. Once. Not to stay. I want to stand under a tree and know what he ran from. Then I'd know if I'm here because I chose it, or because he did. He can't tell me that. Nobody born here can.", "to": "" }
	n["ebk_sol"] = { "branch": [["bk_sol", "bk_so_again"], ["", "bk_so_1"]] }
	n["bk_so_1"] = { "who": "sol", "t": "I'm building a radio to Earth. It's nearly loud enough. Is it true about trees? That they're just OUTSIDE? With nobody keeping them warm?", "ch": [
		{ "t": "It's true. Whole hills of them.", "set": ["bk_sol"], "to": "bk_so_true" },
		{ "t": "It's true. It isn't better. It's different.", "set": ["bk_sol"], "to": "bk_so_diff" }] }
	n["bk_so_true"] = { "who": "sol", "t": "HILLS of them. Who does the watering? ...It falls out of the SKY? You're making that up. Astrid says Earth people will say anything.", "to": "" }
	n["bk_so_diff"] = { "who": "sol", "t": "That's what Grandad says. But he says it like it's worse. You said it like it's just different. I'm going to tell him there's two ways of saying it.", "to": "" }
	n["bk_so_again"] = { "who": "sol", "t": "It needs a bigger aerial. Can I have your ship? Not all of it.", "to": "" }
	n["ebk_books"] = { "who": "sys", "t": "A shelf of exactly eleven books, read soft. Everybody on Brink has read all eleven. They argue about the endings. One has had its last chapter torn out, decades ago; they argue about that one most.", "to": "" }
	n["ebk_school"] = { "who": "sys", "t": "Children's schoolwork on the wall. A sun. Stars. Seedlings in a row. A dome. Tucked behind the dome there's a tree, by somebody who has never seen one and had it described by somebody who drew it badly.", "to": "" }
	n["ebk_table"] = { "who": "sys", "t": "The long table: gears, springs, seals, sorted by size and wear. Nothing here is thrown away. Some of these parts have been six different machines.", "to": "" }
	n["ebk_cabinet"] = { "who": "sys", "t": "The medicine cabinet stands open. Two bottles. A roll of bandage, washed and rewound. He leaves the doors open so that nobody, including him, can pretend.", "to": "" }
	n["ebk_ledger"] = { "who": "sys", "t": "Ravi's ledger: every dose given on Brink in nine years, in a small exact hand. On the last pages the column for 'given' has the same word, over and over, written as neatly as all the rest: 'none'.", "to": "" }
	n["ebk_green"] = { "who": "sys", "t": "The greenhouse, fogged from inside. Through a clear patch the size of a hand: rows of something low, dark and stubborn, in flower.", "to": "" }
	n["ebk_turbine"] = { "who": "sys", "t": "A home-made wind turbine. The blades are cut from a shuttle's hull plates: you can still read half a registration. It is how they got here. They made sure they couldn't go back.", "to": "" }
	n["ebk_home"] = { "who": "sys", "t": "The Kells' dome. By the airlock, cut into the ice with a welding torch, thirty years of height marks, and a name beside each: ASTRID. The newest is higher than the door.", "to": "" }




	n["em_go"] = { "who": "quill", "t": "Ember Dock. A mining moon, five days. 'Requesting an ambassador to settle a dispute. Bring a sense of humour. D. Reyes, Foreman.' I have run a search of my records for one. I'll bring what I found.", "ch": [
		{ "t": "Set the course.", "to": "em_go2" },
		{ "t": "Let me think.", "to": "" }] }
	n["em_go2"] = { "who": "sys", "bg": "ember_dock", "set": ["loc=ember", "j:em_w", "m:em_m"], "t": [
		"A rust-red moon, and filling half its sky, a giant world banded in cream and violet. Below: a squat dock, a crane, a pit-head, hazard stripes, and tracks in the dust going everywhere.",
		"Painted on the landing plate, in letters a metre high: WELCOME AMBASSADOR. And underneath, smaller: MIND THE HOPPER."], "to": "" }
	n["em_hatch"] = { "who": "sys", "t": "The boarding hatch. Suit sealed. Outside: dust, machinery, and through the suit radio, faintly, somebody playing a harmonica badly.", "ch": [
		{ "t": "Step outside.", "to": "!warp:ember,22,31.3,u" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["em_helm"] = { "who": "quill", "t": "We were asked to settle something, Ambassador. So far we have only been welcomed. Loudly.", "to": "" }
	n["em_starmap"] = { "who": "sys", "t": "Ember on the map: a red moon, with two flags on it. The Coalition's ring and the Meridian's star, side by side. The mapmaker has drawn them exactly the same size, to the pixel.", "to": "" }
	n["em_comms"] = { "who": "sys", "t": "The long-range set. A file from the Service: 'EMBER DOCK. CLAUSE 14 CORRESPONDENCE.' It is six months long. Every letter in it is polite, and every letter is nineteen days late.", "to": "" }
	n["em_qs"] = { "who": "quill", "t": "Ambassador. I have minded the hopper. Twice. What next?", "ch": [
		{ "t": "Where should I look next?", "to": "_hint" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["eem_dolores"] = { "branch": [["em_met_dolores", "em_do_hub"], ["", "em_do_1"]] }
	n["em_do_1"] = { "who": "dolores", "set": ["em_met_dolores", "j:em_p_dolores", "j:em_r_clause"], "t": [
		"HA! They sent one! Dolores Reyes, foreman. Sit; move the manifests; no, the other manifests. Forty of us here, all from Earth, all on WAGES. You do a shift and then you've GOT something. You wouldn't believe the feeling.",
		"Here's my trouble. The lift cable's fraying. Clause 14: surface plant, the Meridian pays; shaft plant, the Coalition pays. The lift goes from one to the other. Six months of letters. I've halved the loads myself while they argue."], "to": "em_do_hub" }
	n["em_do_hub"] = { "who": "dolores", "t": "So, Ambassador! Whose cable is it?", "ch": [
		{ "t": "The Meridian's. Here's Lune's own ledger, under my seal.", "if": "em_ledger", "last": true, "to": "em_do_mer" },
		{ "t": "The miners'. They buy it, and take a share for it.", "if": "em_share", "last": true, "to": "em_do_share" },
		{ "t": "Earth's. I'll authorise it today.", "last": true, "to": "em_do_earth" },
		{ "t": "Nobody's. It isn't safe. I'm sending the crew home.", "to": "em_do_close" },
		{ "t": "I'd like to hear from the others first.", "to": "" }] }
	n["em_do_mer"] = { "who": "dolores", "set": ["ember=meridian"], "t": "Four-tenths of one per cent! Of a YEAR! She had that the whole time? ...Of course she did. She's flagged it nine times and nobody read past the first line. Seal it. Send it. They'll pay by return, to stop anyone else seeing the sum.", "to": "!end:ember" }
	n["em_do_share"] = { "who": "dolores", "set": ["ember=share"], "t": [
		"Shares. In the MINE. We came out here to get away from committees, and you want to make us one.",
		"...It'd be our lift, though. Nobody argues about whose cable it is when it's theirs. Kwame thought of that? The boy with the mouth-organ? Hm. Then he can chair the first meeting. That'll teach him."], "to": "!end:ember" }
	n["em_do_earth"] = { "who": "dolores", "set": ["ember=earth"], "t": "Today! Just like that! ...I'll take it. I'd take it from the devil; it's a cable. But mark me: Earth's just bought the Meridian a present, and the Meridian keeps very good accounts of what it's given.", "to": "!end:ember" }
	n["em_do_close"] = { "who": "dolores", "t": "Ha! ...Oh. You mean it. Ambassador, you can't send us home. We're not yours to send. That's rather the point of us.", "ch": [
		{ "t": "Then I'll recommend the licence be withdrawn.", "set": ["ember=closed"], "to": "em_do_close2" },
		{ "t": "You're right. Let me think again.", "to": "" }] }
	n["em_do_close2"] = { "who": "dolores", "t": "Then do. We'll be working for the Meridian direct by spring, with no clause 14 and no you. I'd hoped for the sense of humour. Mind the hopper on your way out.", "to": "!end:ember" }
	n["eem_lune"] = { "branch": [["em_met_lune", "em_lu_hub"], ["", "em_lu_1"]] }
	n["em_lu_1"] = { "who": "lune", "set": ["em_met_lune", "j:em_p_lune", "j:sp_varr"], "t": [
		"Ambassador. Lune, quartermaster. Forgive the sleeves. One can't keep a coat on this moon; one can only keep it dusty. I have flagged that cable nine times. Here are the flags. I keep copies.",
		"My factors say: clause 14. Your Service says: clause 14. I say: cable. I am a Varr who is fond of forty humans. I'd ask you not to put that in writing."], "to": "em_lu_hub" }
	n["em_lu_hub"] = { "who": "lune", "t": "Something to drink? It is Dolores's recipe. I don't ask what is in it.", "ch": [
		{ "t": "What does the mine make? And what does a cable cost?", "if": "!em_ledger", "set": ["em_ledger"], "to": "em_lu_ledger" },
		{ "t": "Why do they work for wages? Earth would keep them.", "if": "!em_lu_why", "set": ["em_lu_why"], "to": "em_lu_why" },
		{ "t": "Thank you, Factor.", "to": "" }] }
	n["em_lu_ledger"] = { "who": "lune", "t": "In six months you are the first to ask me that. The Meridian takes thirty-one parts in a hundred. The cable is four-tenths of one part. Put those two numbers on one page, under an ambassador's seal, and my factors will pay to keep it from being read aloud.", "to": "" }
	n["em_lu_why"] = { "who": "lune", "t": "I asked Dolores. She said: 'On Earth I was given everything. Here I'm owed it.' I have thought about that sentence a good deal. I don't think my people have a word for the difference. We may need one.", "to": "" }
	n["eem_kwame"] = { "branch": [["em_met_kwame", "em_kw_hub"], ["", "em_kw_1"]] }
	n["em_kw_1"] = { "who": "kwame", "set": ["em_met_kwame", "j:em_p_kwame"], "t": "Oh! Ambassador. Kwame. Number two shift. Sorry about the noise; I've only the three tunes and one of them's wrong. Can I say something? Nobody's asked me. It's about the cable.", "to": "em_kw_hub" }
	n["em_kw_hub"] = { "who": "kwame", "t": "Is that all right?", "ch": [
		{ "t": "Go on.", "if": "!em_share", "set": ["em_share"], "to": "em_kw_idea" },
		{ "t": "Play me the wrong one.", "if": "!em_kw_tune", "set": ["em_kw_tune"], "to": "em_kw_tune" },
		{ "t": "Later, Kwame.", "to": "" }] }
	n["em_kw_idea"] = { "who": "kwame", "t": "We've all got scrip. Nowhere to spend it; there's a canteen and a dartboard. If forty of us put in, we could buy the cable tomorrow. And if we bought it, a bit of the lift would be ours. Then nobody'd need a clause to say who fixes it.", "to": "" }
	n["em_kw_tune"] = { "who": "sys", "t": "He plays it. It is wrong in a way you can't put your finger on: every note is right and the tune is somebody else's. Three tables away, without turning round, a miner joins in on a spoon.", "to": "" }
	n["eem_miner"] = { "who": "miner", "t": "That's the cable. See the tags? Nine yellow ones: the quartermaster's. One red: the foreman's. I ride it twice a day. I don't look up any more. It's better for my nerves than knowing.", "to": "" }
	n["eem_hopper"] = { "who": "sys", "t": "An ore hopper on legs, full of red rock. A sign: MIND THE HOPPER. Below it, a second sign: THIS MEANS YOU, PETROV. Below that, in a different hand: I DON'T EVEN WORK HERE.", "to": "" }
	n["eem_darts"] = { "who": "sys", "t": "A dartboard. You throw three. One lands in the board. One lands in the wall map, in a tunnel marked 'unsafe', which the miners will now call the Ambassador's Shaft for ever. Nobody finds the third.", "to": "" }
	n["eem_map"] = { "who": "sys", "t": "A wall map of the tunnels. Each is named for whoever dug it first. The newest is called 'Lune's Folly'. The quartermaster dug the first metre herself, to settle a bet, and lost the bet.", "to": "" }
	n["eem_window"] = { "who": "sys", "t": "The window: half the sky is one banded world, turning. Dolores has stuck a note to the frame: 'DO NOT STARE DURING SHIFT. (You will anyway.)'", "to": "" }
	n["eem_piano"] = { "who": "sys", "t": "A battered piano on a stage the size of a tabletop. Pinned to the lid, a list headed 'SONGS NOT TO BE PLAYED AFTER A DOUBLE SHIFT'. It has forty signatures and one song on it.", "to": "" }
	n["eem_hatch"] = { "who": "sys", "t": "The serving hatch. Today: something orange, something green, and a pot of the thing Dolores makes. A sign on the scrip tin: 'PAY WHAT IT SAYS. THAT'S THE FUN OF IT.'", "to": "" }
	return n



static func ending(w: String, s: Dictionary) -> Dictionary:
	var c: Array = []
	var lines := []
	var title := ""
	var scene := ""
	var head := ""
	if w == "tycho":
		head = "TYCHO RELAY"
		scene = "tycho_earthrise"
		var o := str(s.get("tycho", "kept"))
		if o == "rule":
			title = "The Tick-Box"
			c.append(["sys", "It is in the next edition of the manual, as Annex D. 'Hold hard news until my work is done: yes / no.' Two hundred and fourteen cases are attached, with the names removed. " + ("Whoever is left to print it" if s.get("earth", "") == "withdraw" else "Nobody at the Service") + (" can't read them straight through." if s.get("earth", "") == "withdraw" else " can read them straight through."), scene])
		elif o == "told":
			title = "On the Record"
			c.append(["sys", ("The office that is closing the Service" if s.get("earth", "") == "withdraw" else "The Service") + " calls it tampering, in writing, and in the same letter extends her posting by a year 'to supervise the transition'. Nobody in the building is willing to be the one who decides what the box should do.", scene])
		elif o == "taught":
			title = "The Box That Decides"
			c.append(["sys", "The box arrives. It holds its first message in its second week: four days, exactly as the rules say. Nobody lies awake over it. Halima reads the log from her chair, and can't decide whether that is what she wanted.", scene])
		else:
			title = "Everything, At Once"
			c.append(["sys", "The box arrives. From that day every message is passed on the instant it lands. It is fair, and it is exact, and somewhere nineteen days from home an ambassador in the middle of something reads a letter and puts it down.", scene])
		c.append(["sys", "In your pocket: one very small knitted mitten. It fits nobody aboard. Quill has asked, twice, whether it might be hung in the alcove.", scene])
		if s.get("ty_quill_letter", false):
			c.append(["quill", "I've copied out Castellan's letter. In my own hand; I had to borrow one. It's in the locker. I don't intend to do anything with it. I intend to have it.", "space_transit"])
		lines = ["Tycho Relay: " + title, "Your own messages: " + str({ "all": "at once, always", "held": "when the work is done", "sender": "as the sender asks" }.get(str(s.get("msg_pref", "")), "undecided")), "The letter from home: read", "Castellan's letter: " + ("read to Quill" if s.get("ty_quill_letter", false) else "left on the wall")]
	elif w == "quiet":
		head = "THE QUIET MOON"
		scene = "quiet_moon_vault"
		var o := str(s.get("quiet", "shut"))
		if o == "took":
			title = "The Seventh"
			c.append(["sys", ORDER[leaves(s, "frag_quiet")] + " leaf of dark glass, wrapped in a sock, in the locker. " + ("They are warm when they are near each other. You find you keep them a little apart." if leaves(s, "frag_quiet") > 0 else "It is warm some mornings, and not others. You find you look."), "vault_opens"])
			c.append(["quill", "A plain circle with nothing in it. I've wondered all day where you'll put it, Ambassador. And who will come along afterwards, and look at the place, and say: someone tended this.", "space_transit"])
		elif o == "left":
			title = "Now We Listen"
			c.append(["sys", "One glove-print in the dust, beside a fragment nobody took. The door closes on it. If the builders ever come back to count, they will find the number right.", "vault_opens"])
			c.append(["quill", "I've filed the coordinates under a name of my own, and no flag. If anybody asks, I'll tell them. I don't think I'll volunteer. I believe that's what the wall meant.", "space_transit"])
		elif o == "unread":
			title = "The Open Door"
			c.append(["sys", "You saw the niches, and the light, and went no further. The door closed behind you without complaint. It will open again for anyone who carries a piece of it.", scene])
		else:
			title = "The Shut Door"
			c.append(["sys", "The eye did not turn. You had nothing to show it. Somewhere on Sedge a river is rising on time, because of what is not in your pocket.", scene])
		c.append(["noor", "{name}. Survey tells me the Wren's log has an eleven-day hole in it, in a very interesting direction. YOU WENT WITHOUT ME. I am not speaking to you. Send me everything. Every frame. I'm still not speaking to you.", "space_transit"])
		lines = ["The Quiet Moon: " + title, "The door: " + ("opened" if s.get("qm_open", false) else "stayed shut"), "The wall: " + ("read" if s.get("qm_read", false) else "not read"), "The seventh fragment: " + ("taken" if o == "took" else ("left" if o == "left" else "not reached"))]
	elif w == "brink":
		head = "BRINK"
		scene = "brink_aurora"
		var o := str(s.get("brink", "nothing"))
		if o == "trade":
			title = "A Sale"
			c.append(["sys", "It is entered in two ledgers as a sale. Brink's reads: 'Sold to Earth: sixty bean plants, frost-hardy. Price: medicines, seals, sundries. Rate set by seller.' Tobias wrote 'set by seller' himself, and underlined it.", scene])
			c.append(["sys", "On Earth the seed vault files a new strain, 'Kell's Frost Bean', and a curator writes to ask whether Brink has anything else. It is the first letter the settlement has had from home that wanted something.", scene])
		elif o == "gift":
			title = "The Back Door"
			c.append(["sys", "The founder checks the pump for an hour. When he comes back, the cabinet in the infirmary is shut, for the first time in a year. He doesn't mention it. He doesn't open it, either.", scene])
			c.append(["ravi", "He knows. He's decided not to. That costs him something, and he's paying it so the two with the cough don't have to. Don't think less of him. I don't.", scene])
		else:
			title = "Nothing"
			c.append(["sys", "You lift with the medical locker still aboard. Below, somebody has already swept your landing marks off the field.", scene])
			c.append(["quill", "He asked for nothing and we gave it to him. I've logged the doctor's list regardless, with a date forty days out, and flagged it to the next courier. I am permitted to be less principled than an ambassador.", "space_transit"])
		var a := str(s.get("bk_astrid", ""))
		if a == "goes":
			c.append(["astrid", "Astrid Kell, on the next courier. I've a list. A tree. Rain. A crowd. Something useless, done on purpose. Then I'm coming back to tell him. I don't know yet what I'll tell him. That's why I'm going.", scene])
		elif a == "stays":
			c.append(["sys", "Astrid welds the greenhouse through the winter. Sometimes she stops and looks up. The height marks by the Kells' door go no higher; she has started a second column, further along, with nothing in it yet.", scene])
		lines = ["Brink: " + title, "Astrid: " + ("goes to see Earth" if a == "goes" else ("stays the winter" if a == "stays" else "not asked")), "The cabinet: " + ("full" if o != "nothing" else "two bottles")]
	else:
		head = "EMBER DOCK"
		scene = "ember_dock"
		var o := str(s.get("ember", "earth"))
		if o == "share":
			title = "Our Lift"
			c.append(["sys", "Forty miners buy one cable and with it a fortieth each of a forty-first part of a mine. The first shareholders' meeting lasts six hours and is held in the canteen. Kwame chairs. Nobody lets him play.", scene])
			c.append(["lune", "Partners do not file complaints, Ambassador. They file motions. I have had seventeen. It is much worse, and I have never enjoyed my work so much. Don't put that in writing either.", scene])
			c.append(["sys", "In your pocket: a dented harmonica. 'I've got the three tunes by heart,' Kwame said. 'You have it. One of them's wrong, mind.'", "space_transit"])
		elif o == "meridian":
			title = "Four-Tenths of One Per Cent"
			c.append(["sys", "The Meridian pays by return, without comment, nineteen days later to the hour. The new cable arrives with a note in Lune's hand: 'Flag ten. Resolved.'", scene])
		elif o == "closed":
			title = "Licence Withdrawn"
			c.append(["sys", "The Coalition's flag comes down in the spring. The miners stay. They work for the Meridian direct, at better scrip, with no clause 14 and nobody to write to when the next cable frays.", scene])
			c.append(["quill", "They weren't ours to send home, Ambassador. I think they said so quite clearly. I've noted it for next time. I'm afraid I had to note it under 'ambassador's errors'.", "space_transit"])
		else:
			title = "Paid by Earth"
			c.append(["sys", "The cable is in by the end of the week. The loads go back up. In a ledger on a Varr world, somebody enters a line: 'Ember: capital works, shaft and surface, borne by Coalition. Precedent.'", scene])
		lines = ["Ember Dock: " + title, "Lune's ledger: " + ("seen" if s.get("em_ledger", false) else "not asked for"), "Kwame's idea: " + ("heard" if s.get("em_share", false) else "not heard")]
	return { "cards": c, "lines": lines, "head": head, "title": title, "scene": scene }
