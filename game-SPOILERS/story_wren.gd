extends RefCounted

# Suppers aboard the Wren: after each of the six big worlds, the player can sit down with Quill
# in the galley and talk that world over. One supper per world, written for every outcome.
# State: sup_<world> once eaten; sup_last after the closing supper; sup_line = the line Quill
# will cut under the player's name on the alcove panel.

const WORLDS := ["sedge", "oum", "kiln", "halcyon", "gala", "verdance"]
const NAMES := { "sedge": "Sedge", "oum": "Oum", "kiln": "Kiln", "halcyon": "Halcyon Deep", "gala": "Gala", "verdance": "Verdance" }
const LINES := { "listened": "Listened.", "asked": "Asked first.", "back": "Came back.", "name": "" }

static func pending(s: Dictionary) -> Array:
	var out := []
	for w in WORLDS:
		if s.get(w + "_done", false) and not s.get("sup_" + w, false):
			out.append(w)
	return out

static func nodes() -> Dictionary:
	var n := { }

	# ---------- the table, the menu, the hub ----------
	var tb := []
	for w in WORLDS:
		tb.append([w + "_done & !sup_" + w, "sup_set"])
	tb.append(["sedge_done & oum_done & kiln_done & halcyon_done & gala_done & verdance_done & sup_sedge & sup_oum & sup_kiln & sup_halcyon & sup_gala & sup_verdance & !sup_last", "sup_set"])
	tb.append(["maren==home", "sup_table_m"])
	tb.append(["", "sup_table"])
	n["ewr_table"] = { "branch": tb }
	n["sup_table"] = { "who": "sys", "t": "The galley table seats four. It has only ever needed to seat one, and a robot who says it does not sit.", "to": "" }
	n["sup_table_m"] = { "who": "sys", "t": "The galley table seats four. It needs two now, and a robot who says it does not sit. Maren's chair is the one with the cushion. She brought the cushion.", "to": "" }
	n["sup_set"] = { "branch": [["maren==home", "sup_set_m"], ["", "sup_set_1"]] }
	n["sup_set_m"] = { "who": "sys", "t": "Three places are laid at the galley table. Something is warming on the hob. Maren has been told twice not to touch it, and is holding the spoon.", "ch": [
		{ "t": "Sit down to supper.", "to": "sup_menu" },
		{ "t": "Later.", "to": "" }] }
	n["sup_set_1"] = { "who": "sys", "t": "Two places are laid at the galley table. Something is warming on the hob. Quill is standing beside it, very straight, the way it stands when it has been waiting and would like you not to know.", "ch": [
		{ "t": "Sit down to supper.", "to": "sup_menu" },
		{ "t": "Later.", "to": "" }] }
	var mch := []
	for w in WORLDS:
		mch.append({ "t": "Let's talk about " + NAMES[w] + ".", "if": w + "_done & !sup_" + w, "to": "sup_" + w })
	mch.append({ "t": "Six worlds, Quill. Tell me about the others who sat here.", "if": "sup_sedge & sup_oum & sup_kiln & sup_halcyon & sup_gala & sup_verdance & !sup_last", "to": "sup_last" })
	mch.append({ "t": "Nothing tonight. Just supper.", "to": "sup_plain" })
	n["sup_menu"] = { "who": "quill", "t": "Sit. Eat. I find a world goes down easier with something warm, and I don't eat, so I've had to take that on trust. What shall we talk about?", "ch": mch }
	n["sup_plain"] = { "who": "quill", "t": "Then just supper. I'll put the rest in the cold store. Worlds keep.", "to": "" }
	n["sup_hub"] = { "branch": [["sedge_done & !sup_sedge", "sup_hub_on"], ["oum_done & !sup_oum", "sup_hub_on"], ["kiln_done & !sup_kiln", "sup_hub_on"], ["halcyon_done & !sup_halcyon", "sup_hub_on"], ["gala_done & !sup_gala", "sup_hub_on"], ["verdance_done & !sup_verdance", "sup_hub_on"], ["", "sup_hub_off"]] }
	n["sup_hub_on"] = { "who": "quill", "t": "Galley. I've been cooking, which is to say I've been heating things with intent. There's a world we haven't talked about yet.", "ch": [
		{ "t": "I'll come down.", "to": "!warp:wgalley,12,14.2,u" },
		{ "t": "Not tonight.", "to": "" }] }
	n["sup_hub_off"] = { "who": "quill", "t": "Nothing on the hob tonight that needs talking over. When there is, I'll lay two places. You'll know.", "to": "" }

	# ---------- the galley's other pieces ----------
	n["ewr_jars"] = { "branch": [["sup_sedge | sup_oum | sup_kiln | sup_halcyon | sup_gala | sup_verdance", "sup_jars2"], ["", "sup_jars1"]] }
	n["sup_jars1"] = { "who": "sys", "t": "Spice jars: eighty years of them, labelled in five different hands. The newest label is yours. It says '?'.", "to": "" }
	n["sup_jars2"] = { "who": "sys", "t": "Spice jars: eighty years of them, labelled in five different hands. The newest labels are yours. They have stopped being question marks.", "to": "" }

	# ---------- the alcove panel ----------
	n["e_alcove"] = { "branch": [["earth_done & sup_line & !sup_line==name", "alc_5l"], ["earth_done", "alc_5"], ["sup_line & !sup_line==name", "alc_4l"], ["", "alc_4"]] }
	n["alc_4"] = { "who": "sys", "t": "Quill's charging alcove. Scratched into the panel beside it, very small, are four names. There's room underneath for a fifth.", "to": "" }
	n["alc_4l"] = { "who": "sys", "t": "Quill's charging alcove. Four names on the panel, each with a line cut under it. Below them, in pencil, very faint, a line with no name above it yet: {line}", "to": "alc_m" }
	n["alc_5"] = { "who": "sys", "t": "Quill's charging alcove. Five names on the panel now. The fifth is yours, cut a little deeper than the others, as if someone went over it twice.", "to": "" }
	n["alc_5l"] = { "who": "sys", "t": "Quill's charging alcove. Five names on the panel now. The fifth is yours, cut a little deeper than the others. Under it, very small: {line}", "to": "alc_m" }
	n["alc_m"] = { "branch": [["maren==home", "alc_maren"], ["", ""]] }
	n["alc_maren"] = { "who": "maren", "t": "Under mine it says 'Still here'. I'd like it noted that I'm not. I'd also like it left exactly as it is.", "to": "" }

	_sedge(n)
	_oum(n)
	_kiln(n)
	_halcyon(n)
	_gala(n)
	_verdance(n)
	_last(n)
	return n

# A world's supper: dish -> reflection (by outcome) -> a small menu you can ask round.
static func _menu(n: Dictionary, w: String, close: String, on: String) -> void:
	n["sup_" + w + "_m"] = { "who": "sys", "t": on, "ch": [
		{ "t": "Did I get it right?", "to": "sup_" + w + "_r" },
		{ "t": "What would the others have done? The four before me.", "to": "sup_" + w + "_o" },
		{ "t": "Maren? You've been quiet.", "if": "maren==home", "to": "sup_" + w + "_mar" },
		{ "t": "Let's just eat.", "to": "sup_" + w + "_eat" }] }
	n["sup_" + w + "_eat"] = { "who": "sys", "t": close, "to": "" }

static func _sedge(n: Dictionary) -> void:
	n["sup_sedge"] = { "who": "sys", "set": ["sup_sedge"], "t": "Supper is reed-bread from Lume, which goes stale in a day, and smoked fish from Hathe, which will outlast the ship. Quill sets them down at opposite ends of the plate. The placement is the comment.", "to": "sup_sedge_b" }
	n["sup_sedge_b"] = { "branch": [
		["sedge==shared & sedge_joint & reg==left", "sup_sedge_jl"], ["sedge==shared & sedge_joint", "sup_sedge_jp"], ["sedge==shared", "sup_sedge_sh"],
		["sedge==machine & reg==left & sedge_asked", "sup_sedge_ma"], ["sedge==machine & reg==left", "sup_sedge_ml"], ["sedge==machine", "sup_sedge_mp"],
		["sedge==dry", "sup_sedge_dry"], ["sedge==flood", "sup_sedge_fl"], ["collapse", "sup_sedge_co"], ["", "sup_sedge_me"]] }
	var x := "sup_sedge_x"
	n["sup_sedge_jl"] = { "who": "quill", "t": [
		"Both cities carried the key up the mountain, and argued for most of an hour about whose hand should set it. In the end two hands did it, one small and mottled, one broad and plated.",
		"I've been trying to think of a better outcome, Ambassador, as an exercise. I have run out of exercise."], "to": x }
	n["sup_sedge_jp"] = { "who": "quill", "t": [
		"They borrowed the key, wound their own clock, and gave it back. Every dawn one Korr and one Ilu read the same pole and cut the same number.",
		"One day it will falter again, and they'll have to climb with us or without us. Most ambassadors leave a gift. You left them an appointment, and made sure it's theirs to keep."], "to": x }
	n["sup_sedge_sh"] = { "who": "quill", "t": [
		"Half a gate, and two cities complaining about it to each other, in person, for the first time in thirty years. You kept the key and told them to learn the machine themselves.",
		"In the autumn forty-nine people climbed the mountain and sat in the snow in front of a door that won't open for them, arguing about why. I find I'm envious of the argument."], "to": x }
	n["sup_sedge_ma"] = { "who": "quill", "t": [
		"You set the key with two of them watching: one of each city, either side of you, watching your hands. That isn't the same as their choosing it. It's a long way from your choosing it alone.",
		"The river keeps its appointments again, and two people on Sedge know how. Knowledge travels there at the speed of whoever's oldest. Hathe will carry it a long way."], "to": x }
	n["sup_sedge_ml"] = { "who": "quill", "t": [
		"You mended the river in a day. Under the snow the key glows in its socket, the floods come on time, and nobody on Sedge knows why.",
		"It will go on working for longer than either city has existed. I've turned it over all evening, Ambassador, and I can't find fault with any side of it except the one where they weren't asked."], "to": x }
	n["sup_sedge_mp"] = { "who": "quill", "t": [
		"The regulator runs on a borrowed charge, and the key is back in our cradle. Two Ilu lifetimes, perhaps. Then it falters again.",
		"You bought them time instead of an answer. Time is the one thing that river has always been argued over. I wonder who'll argue for the climb, when it comes due."], "to": x }
	n["sup_sedge_dry"] = { "who": "quill", "t": [
		"Hathe kept the water. In eighty years sixty thousand Korr will live through the drought because of it, and some of them will remember your name, slowly and correctly.",
		"Lume will be smaller every season until then. You chose the people who could wait over the people who couldn't. I'm not saying it was wrong. I'm saying that's what it was."], "to": x }
	n["sup_sedge_fl"] = { "who": "quill", "t": [
		"The eggs woke. Nolo met her children. I have the recording, and I've watched it more often than a survey unit has any business watching anything.",
		"And Hathe spent its reserve, and counts days now. You gave the young their spring and the old their problem. The Korr are good at slow. I hope they're good enough."], "to": x }
	n["sup_sedge_co"] = { "who": "quill", "t": [
		"We told them the truth, Ambassador, before they had a reason to believe it from us. The council broke on the stone, and both cities gave the gates to the one party neither of them had to trust.",
		"The eggs wake, on contract. I wanted a word for a truth that arrives too early. I've checked every language aboard. The Korr have one. It means 'unripe'."], "to": x }
	n["sup_sedge_me"] = { "who": "quill", "t": [
		"The river is very well run now. The Meridian floods it on schedule and sends a clerk with a ledger every spring.",
		"Everyone lives. I keep that sentence at the top of the report, where it belongs. Underneath it, smaller, I've written 'it is nobody's', and I can't make myself delete it."], "to": x }
	n["sup_sedge_x"] = { "branch": [["!sedge==flood & rill==left", "sup_sedge_rill"], ["!sedge==flood & rill==told & !tii_rill", "sup_sedge_rill"], ["", "sup_sedge_m"]] }
	n["sup_sedge_rill"] = { "who": "quill", "t": "And three nights after we left, somebody knocked the pin out of gate three. The Tide House stood. The nursery's far wall didn't. I've put that in the report under both our names.", "to": "sup_sedge_m" }
	_menu(n, "sedge", "You eat Lume's bread before it goes stale, which is the only way to eat it. 'The Ilu bake for the day,' Quill says. 'The Korr smoke for the decade. I've been trying to decide which one we are.'", "The bread is going, and the fish will wait. Quill tops up a glass that did not need it.")
	n["sup_sedge_r"] = { "branch": [
		["sedge==shared & sedge_joint", "sup_sedge_r_j"], ["sedge==shared", "sup_sedge_r_s"], ["sedge==machine & sedge_asked", "sup_sedge_r_a"], ["sedge==machine & reg==left", "sup_sedge_r_l"],
		["sedge==machine", "sup_sedge_r_p"], ["sedge==dry", "sup_sedge_r_d"], ["sedge==flood", "sup_sedge_r_f"], ["collapse", "sup_sedge_r_c"], ["", "sup_sedge_r_m"]] }
	n["sup_sedge_r_j"] = { "who": "quill", "t": "Near the top of anything I've seen. The top is crowded with things that took longer than they should have. This is one of them. Long is fine.", "to": "sup_sedge_m" }
	n["sup_sedge_r_s"] = { "who": "quill", "t": "'Right' isn't the word. 'Theirs' is. They'll be wrong about that machine for a while, and they'll be wrong together, which is new.", "to": "sup_sedge_m" }
	n["sup_sedge_r_a"] = { "who": "quill", "t": "Better than right: witnessed. They didn't choose it, but they watched you do it, and they'll tell it straight. On Sedge, that's most of trust.", "to": "sup_sedge_m" }
	n["sup_sedge_r_l"] = { "who": "quill", "t": "The river says yes. The cities never got to say anything. I can't make those two answers into one, and I've stopped trying.", "to": "sup_sedge_m" }
	n["sup_sedge_r_p"] = { "who": "quill", "t": "You gave them a deadline. Deadlines are honest. Whether anyone climbs when it comes due is the real answer, and we won't be there to hear it.", "to": "sup_sedge_m" }
	n["sup_sedge_r_d"] = { "who": "quill", "t": "It's defensible. I've read the defence; I wrote it. It's very good. I'd still rather not read it aloud in the nursery.", "to": "sup_sedge_m" }
	n["sup_sedge_r_f"] = { "who": "quill", "t": "For this spring, yes. In eighty years it depends on the Korr, which is a strange thing to leave in someone else's hands. It's also the job.", "to": "sup_sedge_m" }
	n["sup_sedge_r_c"] = { "who": "quill", "t": "No. But not the way you're afraid of. You told the truth too early. That's a failure of timing, not of character, and only one of those can be learned.", "to": "sup_sedge_m" }
	n["sup_sedge_r_m"] = { "who": "quill", "t": "It's what they chose when it was put to them, so it's theirs, even if it's no one's. I'll allow that it's legitimate. I won't pretend it's what I wanted.", "to": "sup_sedge_m" }
	n["sup_sedge_o"] = { "who": "quill", "t": [
		"The first would have explained the river until both cities agreed just to make him stop. The third would have pushed the key in before lunch, been right, and never been forgiven.",
		"The second would have listened so carefully that the eggs hatched while she was still taking notes. And the fourth stayed thirty years and was still wrong about the river. Her words, not mine."], "to": "sup_sedge_m" }
	n["sup_sedge_mar"] = { "branch": [["sedge==dry", "sup_sedge_mar_h"], ["sedge==meridian", "sup_sedge_mar_h"], ["", "sup_sedge_mar_g"]] }
	n["sup_sedge_mar_g"] = { "who": "maren", "t": "Maren breaks the reed-bread the way Lume does, in four, and offers a piece to the robot, which refuses, as it has for thirty years. 'I wrote them a peace with an expiry date,' she says. 'Yours will outlast mine. Eat your fish.'", "to": "sup_sedge_m" }
	n["sup_sedge_mar_h"] = { "who": "maren", "t": "'I left them a peace with an expiry date,' Maren says. 'You left them a harder thing. I won't tell you it was worse. I had thirty years of people telling me how I'd done. None of them was right either.'", "to": "sup_sedge_m" }

static func _oum(n: Dictionary) -> void:
	n["sup_oum"] = { "who": "sys", "set": ["sup_oum"], "t": "Supper is salt-crusted fish from Lowtide, packed by somebody who would not take no for an answer. The salt comes off in one piece, like a lid.", "to": "sup_oum_b" }
	n["sup_oum_b"] = { "branch": [["oum==hood", "sup_oum_hood"], ["oum==own", "sup_oum_own"], ["oum==dark", "sup_oum_dark"], ["oum==gift", "sup_oum_gift"], ["oum==hood_half", "sup_oum_half"], ["oum==wrong", "sup_oum_wrong"], ["", "sup_oum_kesh"]] }
	n["sup_oum_hood"] = { "who": "quill", "t": [
		"Hoods. Knotted by weavers, hung by students, over lamps the village wanted to keep. The pool went dark and the school stayed lit.",
		"A purifier would have taken an afternoon. You found the answer that let them keep both things they loved. I didn't know there was one. I'm not sure you did, until it was there."], "to": "sup_oum_m" }
	n["sup_oum_own"] = { "who": "quill", "t": [
		"You knew the answer and you let them find it. Somebody else said 'shade-weave' first. Nobody thanked you, because it wasn't yours.",
		"I filed that as an error at the time. I've moved it. The folder it's in now doesn't have a name yet. I'm in no hurry to give it one."], "to": "sup_oum_m" }
	n["sup_oum_dark"] = { "who": "quill", "t": [
		"The lamps came down and the pool came back. The water tastes of nothing again, which is how water should taste.",
		"And the night school meets for a quarter of an hour at midsummer. You fixed the water by switching off a school. It was the cause, and it was a school, and both of those are true."], "to": "sup_oum_m" }
	n["sup_oum_gift"] = { "who": "quill", "t": [
		"Clean water in six hours, from a crate in our hold. The lamps burn on, and the pools go dark one by one as the village grows towards them.",
		"This is what we are for, I said, and I believe it. I also notice Lowtide is on a manifest now with no end date, and a manifest is a kind of lead, however kindly it's held."], "to": "sup_oum_m" }
	n["sup_oum_half"] = { "who": "quill", "t": [
		"The hoods got made because the council said so, and made badly because half the village blamed the other half. The pool sits at half its glow.",
		"You had the right answer, Ambassador. You gave it before they had a reason to take it from your hands. That's the part I keep turning over: being right too early."], "to": "sup_oum_m" }
	n["sup_oum_wrong"] = { "who": "quill", "t": [
		"We guessed, and they did exactly what we said, because of who said it. The pool kept dimming. When the Meridian's filters came, nobody argued.",
		"I carry a great deal of data from that world. The heaviest item is very small. It's how quickly they believed us."], "to": "sup_oum_m" }
	n["sup_oum_kesh"] = { "who": "quill", "t": [
		"The council broke up without deciding, and Factor Kesh understood that first. Half the village drinks from his filters now, a little dearer every season.",
		"We weren't wrong. We weren't enough. I said that on the way out. I've had time since to think of a better sentence, and I haven't."], "to": "sup_oum_m" }
	_menu(n, "oum", "You crack the salt lid. Quill watches the steam with professional interest. 'Lowtide eats at dusk, after the song,' it says. 'I timed this for dusk, ship's time. I didn't mention it in case it seemed sentimental. It is sentimental.'", "The salt lid sits on the edge of the plate. Neither of you is in a hurry.")
	n["sup_oum_r"] = { "branch": [["oum==hood", "sup_oum_r1"], ["oum==own", "sup_oum_r2"], ["oum==dark", "sup_oum_r3"], ["oum==gift", "sup_oum_r4"], ["oum==hood_half", "sup_oum_r5"], ["oum==wrong", "sup_oum_r6"], ["", "sup_oum_r7"]] }
	n["sup_oum_r1"] = { "who": "quill", "t": "Yes. I'm saying it plainly so you can't argue me out of it later.", "to": "sup_oum_m" }
	n["sup_oum_r2"] = { "who": "quill", "t": "Right, and invisible. The best kind, and the hardest to report. I've written four drafts. The fifth just says 'they did it'.", "to": "sup_oum_m" }
	n["sup_oum_r3"] = { "who": "quill", "t": "The water is right. The school is wrong. I can't average them, and I don't think I'm supposed to.", "to": "sup_oum_m" }
	n["sup_oum_r4"] = { "who": "quill", "t": "It was kind. I'd like 'kind' and 'right' to be the same word. On Oum they turned out to be cousins.", "to": "sup_oum_m" }
	n["sup_oum_r5"] = { "who": "quill", "t": "Nearly. 'Nearly' is a big word on Oum. The whole pool is sitting in it.", "to": "sup_oum_m" }
	n["sup_oum_r6"] = { "who": "quill", "t": "No. But you stood by it, and they'll remember that you didn't run. I'd rather we were honest and right. Next time, both.", "to": "sup_oum_m" }
	n["sup_oum_r7"] = { "who": "quill", "t": "No. Nobody was. That's what made it Kesh's.", "to": "sup_oum_m" }
	n["sup_oum_o"] = { "who": "quill", "t": [
		"The third would have shipped the purifier before we landed. He'd have been thanked. He was always thanked. It would never have occurred to him to ask why the pool was failing.",
		"The second would have sat in the night school for a month learning to read. She'd have been the best student Tavi ever had, and the pool would have gone out while she was conjugating."], "to": "sup_oum_m" }
	n["sup_oum_mar"] = { "who": "maren", "t": "'They'll sing to that pool for a thousand years,' Maren says, 'whatever we did. That's the thing about a song. It doesn't need the singer to be right.' She takes the last of the fish. 'Rank has its privileges.'", "to": "sup_oum_m" }

static func _kiln(n: Dictionary) -> void:
	n["sup_kiln"] = { "who": "sys", "set": ["sup_kiln"], "t": "Supper is flatbread baked on a hot stone, the way the foundry crews make it. It came wrapped in a page from an Anvil schoolbook. Quill has smoothed the page flat beside your plate, and does not say why.", "to": "sup_kiln_b" }
	n["sup_kiln_b"] = { "branch": [["kiln==names", "sup_kiln_names"], ["kiln==reading", "sup_kiln_read"], ["kiln==alone", "sup_kiln_alone"], ["kiln==year", "sup_kiln_year"], ["kiln==assembly", "sup_kiln_asm"], ["kiln==exodus", "sup_kiln_exo"], ["", "sup_kiln_seal"]] }
	n["sup_kiln_names"] = { "who": "quill", "t": [
		"Four thousand one hundred and twelve names cut into the glass, and a second stele in the square beside the first. Asha said yes, and one of Anvil's own stood up.",
		"We were asked to witness, Ambassador. In the end we witnessed a city deciding to remember. I didn't know that was on the list of things that could happen."], "to": "sup_kiln_m" }
	n["sup_kiln_read"] = { "who": "quill", "t": [
		"You read the record aloud, with Asha's consent, and nobody of Anvil's own stood beside you. The city split down the middle of its streets.",
		"It can't not know now. That's the whole of what you did, and it's a great deal, and it isn't healing. I've stopped expecting those two to arrive together."], "to": "sup_kiln_m" }
	n["sup_kiln_alone"] = { "who": "quill", "t": [
		"You read it out without Asha's yes. They found the tunnel before midnight: constables, blankets, a wagon. 'For your safety.'",
		"She told you to write all of it down. I have. I put your intentions in too, because she asked for all of it, and they're part of it. They just aren't the part that happened to her."], "to": "sup_kiln_m" }
	n["sup_kiln_year"] = { "who": "quill", "t": [
		"Halane asked for a year, and you gave it to her. She walked north with bread the next morning, alone, and somebody came out to meet her.",
		"We don't know how it ends. I'm used to not knowing how things end; I'm old. I'm not used to choosing not to know. That was yours. I think it was brave, and I'm going to worry about it for exactly one year."], "to": "sup_kiln_m" }
	n["sup_kiln_asm"] = { "who": "quill", "t": [
		"You referred it home. Fifty-one days later Earth sent a censure to a city that had never heard the charge, about a field it had already paved.",
		"The Assembly did its duty, from a long way off. The survivors are still in the tunnels, a little deeper. I don't know whose failure that is. I suspect it belongs to distance."], "to": "sup_kiln_m" }
	n["sup_kiln_exo"] = { "who": "quill", "t": [
		"Two hundred and thirty people walked out of the cliff in daylight and boarded a Service transport. They'll have a sky. One of them stood at a viewport the whole first day.",
		"And behind them the foundry was poured, and the highland folk have 'chosen to depart', which is what the stele always said. That's the blade in it. They're safe, and the lie came true."], "to": "sup_kiln_m" }
	n["sup_kiln_seal"] = { "who": "quill", "t": [
		"You did exactly what Asha asked. You looked. The record is in her hall, under the lamp. The foundry was poured three days later, with speeches.",
		"Somebody leaves beads at the foundry fence. You did what you were asked. I've been trying to decide if that was the most respectful thing we've done or the least, and I think it may be both."], "to": "sup_kiln_m" }
	_menu(n, "kiln", "You eat. Quill does not make conversation, which for Quill is a kind of conversation. After a while it says: 'The bread is good. I wanted that on the record too.'", "The bread is still warm. The schoolbook page lies where Quill put it.")
	n["sup_kiln_r"] = { "branch": [["kiln==names", "sup_kiln_r1"], ["kiln==reading", "sup_kiln_r2"], ["kiln==alone", "sup_kiln_r3"], ["kiln==year", "sup_kiln_r4"], ["kiln==assembly", "sup_kiln_r5"], ["kiln==exodus", "sup_kiln_r6"], ["", "sup_kiln_r7"]] }
	n["sup_kiln_r1"] = { "who": "quill", "t": "I don't think 'right' is a word Kiln has room for. It was true, and it was theirs, and it was the best version of a terrible thing. I'd do it again with you.", "to": "sup_kiln_m" }
	n["sup_kiln_r2"] = { "who": "quill", "t": "It was true. Truth with nobody to hold it is heavy. Anvil is holding it now, badly, and better than not at all.", "to": "sup_kiln_m" }
	n["sup_kiln_r3"] = { "who": "quill", "t": "No. You were right about what happened, and wrong about who should say it. The second was the one that mattered.", "to": "sup_kiln_m" }
	n["sup_kiln_r4"] = { "who": "quill", "t": "Ask me in a year. I mean that literally. I've set a reminder.", "to": "sup_kiln_m" }
	n["sup_kiln_r5"] = { "who": "quill", "t": "You trusted Earth with it. I'd like to say Earth deserved that more than it did.", "to": "sup_kiln_m" }
	n["sup_kiln_r6"] = { "who": "quill", "t": "They wanted to go, and they had every right to. I'd still have liked one road on that world to lead to staying.", "to": "sup_kiln_m" }
	n["sup_kiln_r7"] = { "who": "quill", "t": "You did what was asked. On Kiln that may be the only kind of right a stranger is allowed.", "to": "sup_kiln_m" }
	n["sup_kiln_o"] = { "who": "quill", "t": [
		"None of them went to a world like that. I'm glad, and I'm ashamed of being glad.",
		"The first would have made a speech. The second would have listened until it hurt. The third would have filed for sanctions before we landed. The fourth would have asked Asha what she wanted, and then done it."], "to": "sup_kiln_m" }
	n["sup_kiln_mar"] = { "who": "maren", "t": "Maren is quiet a long time. 'I never had a world like that,' she says at last. 'I had a river. Everyone on it was alive.' She folds the schoolbook page into a small square and puts it in her pocket. 'I'll read it later. Not tonight.'", "to": "sup_kiln_m" }

static func _halcyon(n: Dictionary) -> void:
	n["sup_halcyon"] = { "who": "sys", "set": ["sup_halcyon"], "t": "Supper is kelp noodles and something from the sea under Halcyon that Quill has identified, catalogued, and asked you not to look up. It is delicious. You don't look it up.", "to": "sup_halcyon_b" }
	n["sup_halcyon_b"] = { "branch": [["halcyon==duet", "sup_hal_duet"], ["halcyon==bridge", "sup_hal_bridge"], ["h_silence==asked", "sup_hal_asked"], ["h_asked_quiet", "sup_hal_both"], ["h_fail", "sup_hal_fail"], ["", "sup_hal_buoys"]] }
	n["sup_hal_duet"] = { "who": "quill", "t": [
		"The whole city on the dock at dusk, clipped to the rail like washing. Ovessa sang four notes, a gap, and two rising, and every harp in Halcyon answered at once.",
		"A city that forgot it ever went below, singing down to something that never forgot them. I recorded it. I've played it back three times tonight. I'm told that's called listening to music."], "to": "sup_halcyon_m" }
	n["sup_hal_bridge"] = { "who": "quill", "t": [
		"Twenty children down the ladder in twenty sailcloth harnesses, each on a line in a parent's hands. Tuck counted them back up twice.",
		"The children are the bridge now. They bring the water-words up like fish. It's the best thing I know to do with a dangerous idea: tie a rope to it and give the rope to someone who loves you."], "to": "sup_halcyon_m" }
	n["sup_hal_asked"] = { "who": "quill", "t": [
		"You asked the Choir for quiet, and it kept its word. The children waited at the dock nine nights. On the tenth Pipit hummed the greeting down by herself, listened, and went home.",
		"Under that city something enormous is being quiet on purpose. It's good at waiting. I think it's waiting for them to change their minds, and I hope it's as patient as it sounds."], "to": "sup_halcyon_m" }
	n["sup_hal_both"] = { "who": "quill", "t": [
		"Twelve grey buoys in a ring, Ambassador, round a thing that had already stopped singing. It stopped when you asked it to. Nobody up there thought to notice, and we didn't think to say.",
		"Every child came home that first night. I keep that sentence where I can see it. I keep the other one next to it: it had said yes, and they fenced it in all the same."], "to": "sup_halcyon_m" }
	n["sup_hal_buoys"] = { "who": "quill", "t": [
		"Twelve grey buoys in a ring, and Orlo at his rail, not selling anything. The song asked for eleven more nights. Then it stopped asking.",
		"Every child came home that first night. I keep that sentence where I can see it. Next to it I keep the other one: the second loop on Tuck's chart is no longer in step."], "to": "sup_halcyon_m" }
	n["sup_hal_fail"] = { "who": "quill", "t": [
		"Twelve grey buoys in a ring. We had the translation, and not their trust, and we asked for something that needed it. When it fell through, the buoys were what was left.",
		"Every child came home that first night. The song asked for eleven more nights, and then stopped asking. I've filed it under my name as well as yours. I meant that."], "to": "sup_halcyon_m" }
	_menu(n, "halcyon", "The noodles are long, and you have been told it is rude to bite them, so supper takes a while. 'They eat slowly so the song can catch up,' Quill says. 'I made that up. It ought to be true.'", "You wind up another noodle. Somewhere under the floor the ship is holding one long low note.")
	n["sup_halcyon_r"] = { "branch": [["halcyon==duet", "sup_hal_r1"], ["halcyon==bridge", "sup_hal_r2"], ["h_silence==asked", "sup_hal_r3"], ["", "sup_hal_r4"]] }
	n["sup_hal_r1"] = { "who": "quill", "t": "Yes. And I'd like it noted that a robot said so about a song.", "to": "sup_halcyon_m" }
	n["sup_hal_r2"] = { "who": "quill", "t": "Yes, with the ropes. Without the ropes I'd have said no. That's the whole of it, really.", "to": "sup_halcyon_m" }
	n["sup_hal_r3"] = { "who": "quill", "t": "It was asked for, and given, and kept. That's a kind of right. It's a lonely kind.", "to": "sup_halcyon_m" }
	n["sup_hal_r4"] = { "who": "quill", "t": "The children are safe. I can't make myself say more than that. I've tried.", "to": "sup_halcyon_m" }
	n["sup_halcyon_o"] = { "who": "quill", "t": [
		"The first would have tried to teach the Choir to speak Standard. The third would have bought the buoys himself and called it caution.",
		"The second would have gone down to the sea floor and listened until her air ran low, and come up with the whole song by heart. And the fourth would have stayed, I expect. She has a weakness for staying."], "to": "sup_halcyon_m" }
	n["sup_halcyon_mar"] = { "who": "maren", "t": "'Children singing to something under the sea,' Maren says. 'In my day we'd have filed that as a security incident.' She smiles into her bowl. 'We'd have been wrong. We were wrong about a great many things, very quickly.'", "to": "sup_halcyon_m" }

static func _gala(n: Dictionary) -> void:
	n["sup_gala"] = { "who": "sys", "set": ["sup_gala"], "t": "Supper is canyon-root stew from the Fair, nine hours in the pot and two more in the hold. Quill's BEST ROBOT rosette is pinned to the tablecloth, because where else would it go.", "to": "sup_gala_b" }
	n["sup_gala_b"] = { "branch": [["gala==rules", "sup_gala_rules"], ["gala==own", "sup_gala_own"], ["gala==champion", "sup_gala_champ"], ["gala==lease", "sup_gala_lease"], ["", "sup_gala_lost"]] }
	n["sup_gala_rules"] = { "who": "quill", "t": [
		"The Ledger on the bar, Rule One read aloud, and forty names from the bottom of the page. The match was never won. It was dissolved.",
		"You didn't make the Nim tall enough. You made the rule small enough. I've never seen a contest won by proving it shouldn't exist. I would very much like to see it again."], "to": "sup_gala_m" }
	n["sup_gala_own"] = { "who": "quill", "t": [
		"They won it in person. Whoever stood up stood up as themselves, at their own height, and sixty thousand people watched them do it.",
		"The rule's still in the book. But you can't unsee a small person winning a thing designed for tall ones. That's the kind of change that takes thirty years and starts in an afternoon."], "to": "sup_gala_m" }
	n["sup_gala_champ"] = { "who": "quill", "t": [
		"You won. The canyon is safe for thirty years. You had more rosettes than you could carry, and somebody small was assigned to carry them.",
		"In thirty years the Fair comes round again, and the rule will still be in the book, and we won't be. That isn't a complaint. It's a calendar."], "to": "sup_gala_m" }
	n["sup_gala_lease"] = { "who": "quill", "t": [
		"Ninety-nine years, signed low on the page where Tik could reach. The doors stay, the wages stay, and the spring belongs to the Meridian.",
		"It was fair. Tik said so, and Tik had been thinking hard about the word. I suspect the tally on the burrow wall will be the most-read document on that world."], "to": "sup_gala_m" }
	n["sup_gala_lost"] = { "who": "quill", "t": [
		"The Meridian's flag beside the boundary stone, taller than the stone. Fair wages, in writing. A number painted over every door.",
		"Every rule was followed. I checked. I've been checking again tonight, as though it might come out differently. It doesn't. That's the thing about rules."], "to": "sup_gala_m" }
	_menu(n, "gala", "The stew is extraordinary. Quill watches you eat it and straightens its rosette. 'There was one entrant,' it says, unprompted. 'I've decided it still counts.' It says this whenever the rosette comes up. The rosette comes up a lot.", "There is more stew. There is, it turns out, a great deal more stew.")
	n["sup_gala_r"] = { "branch": [["gala==rules", "sup_gala_r1"], ["gala==own", "sup_gala_r2"], ["gala==champion", "sup_gala_r3"], ["gala==lease", "sup_gala_r4"], ["", "sup_gala_r5"]] }
	n["sup_gala_r1"] = { "who": "quill", "t": "Yes. And it was funny, which right things very rarely manage.", "to": "sup_gala_m" }
	n["sup_gala_r2"] = { "who": "quill", "t": "Yes. Beside them, not in front. I'm going to steal that for whoever comes after you.", "to": "sup_gala_m" }
	n["sup_gala_r3"] = { "who": "quill", "t": "You kept the canyon. That's not nothing. It isn't the same as changing the rule, and you know that, which is why you asked.", "to": "sup_gala_m" }
	n["sup_gala_r4"] = { "who": "quill", "t": "Their call, on your advice. Ninety-nine years is long for a mistake and short for a home. I don't know yet which this is.", "to": "sup_gala_m" }
	n["sup_gala_r5"] = { "who": "quill", "t": "It was lawful. I've stopped believing those are the same word.", "to": "sup_gala_m" }
	n["sup_gala_o"] = { "who": "quill", "t": [
		"The first would have entered every contest himself and lost them all, gloriously, to applause.",
		"The third would have read the whole Rulebook on the flight in, and found the answer, and explained it to the Nim so thoroughly that they'd have sided with the Meridian out of spite."], "to": "sup_gala_m" }
	n["sup_gala_mar"] = { "who": "maren", "t": "'A fair that gives prizes for being tall,' Maren says, 'and they sent for a human.' She laughs until she has to put her spoon down. 'I'm sorry. It isn't funny. It's a bit funny.'", "to": "sup_gala_m" }

static func _verdance(n: Dictionary) -> void:
	n["sup_verdance"] = { "who": "sys", "set": ["sup_verdance"], "t": "Supper is a loaf from Camp Fern's mess, packed with a note: 'For the ambassador. Not for the robot. The robot knows why.' The robot does not say why.", "to": "sup_verdance_b" }
	n["sup_verdance_b"] = { "branch": [["verdance==recognised & vd_shaky", "sup_vd_shaky"], ["verdance==recognised", "sup_vd_rec"], ["verdance==stay", "sup_vd_stay"], ["", "sup_vd_clear"]] }
	n["sup_vd_rec"] = { "who": "quill", "t": [
		"Verdance: inhabited. A clerk on Earth changed the sign in four seconds. It took the Lumen a great deal longer to get there, and you were careful with every step of it.",
		"I told you down there that I was a 'unit' until somebody wrote my name on a form. I've been thinking about the form all evening. It's a good form. It's the people filling it in I worry about."], "to": "sup_verdance_m" }
	n["sup_vd_shaky"] = { "who": "quill", "t": [
		"Inhabited, under appeal. You said the right word before the ground under it was clean, and now a tribunal will go looking for the dirt.",
		"I don't think you were wrong. I think you were early. Camp Fern has five years to catch up with you. I've set a reminder, and a second reminder, in case the first is ignored."], "to": "sup_verdance_m" }
	n["sup_vd_stay"] = { "who": "quill", "t": [
		"Ten years, and a sign nobody had used before. 'Undetermined. Do not disturb.' The blue tent came down. Nobody has said the word yet. Nobody has cut anything either.",
		"You declined to decide what they are. For about an hour I thought that was cowardice. Then I thought it was the most honest finding on record. Then I stopped thinking and counted the rings in the garden."], "to": "sup_verdance_m" }
	n["sup_vd_clear"] = { "who": "quill", "t": [
		"Not persons. The camp struck in ninety days, plot seven gridded, one tree left standing for a datum, and a heap of river stones at its foot.",
		"Eleven findings before this one said the same, and nobody went back to check. I've added a note to the twelfth. I'd like it to be the last one that needs the note."], "to": "sup_verdance_m" }
	_menu(n, "verdance", "The loaf is dense and good. When you break it there is a pressed flower inside, nine-petalled. Quill looks at it for a long moment. 'Bao,' it says, which seems to be the whole sentence.", "Crumbs, and a small light on over the table. Quill has turned the others down.")
	n["sup_verdance_r"] = { "branch": [["verdance==recognised & vd_shaky", "sup_vd_r2"], ["verdance==recognised", "sup_vd_r1"], ["verdance==stay", "sup_vd_r3"], ["", "sup_vd_r4"]] }
	n["sup_vd_r1"] = { "who": "quill", "t": "Yes. And earned, which mattered more there than anywhere we've been.", "to": "sup_verdance_m" }
	n["sup_vd_r2"] = { "who": "quill", "t": "Right, and not finished. Which describes most of what I've filed with your name on it. I mean that kindly.", "to": "sup_verdance_m" }
	n["sup_vd_r3"] = { "who": "quill", "t": "I think so. Ten years is a long time not to know. It's a short time to be sure.", "to": "sup_verdance_m" }
	n["sup_vd_r4"] = { "who": "quill", "t": "I don't know, Ambassador. The stones are still growing. I'd like someone to go back and ask them.", "to": "sup_verdance_m" }
	n["sup_verdance_o"] = { "who": "quill", "t": [
		"The second would have lived in the hide for a year, come out speaking Lumen, and filed no finding at all.",
		"The third would have ruled in an afternoon, correctly, by luck, and taken the credit for the luck. The first would still be explaining the Convention to the troop."], "to": "sup_verdance_m" }
	n["sup_verdance_mar"] = { "who": "maren", "t": "'Are they people,' Maren says, turning the question over like the loaf. 'In thirty years on the river I never found a way to make that question any smaller.' She eats. 'You didn't either. Good.'", "to": "sup_verdance_m" }

static func _last(n: Dictionary) -> void:
	n["sup_last"] = { "who": "quill", "t": [
		"Five ambassadors have eaten at this table. The first talked through every supper and never once let it go cold. The second ate in silence and wrote it all down afterwards. The third ate standing up.",
		"The fourth cooked. Badly. She said it was a matter of principle. I never found out which principle.",
		"Each of them has a name on the panel by my alcove, and a line cut underneath. They chose their own. Under the first it says 'He meant it.' Under the second: 'She heard.' Under the third: 'Right.' Under the fourth: 'Still here.'"], "to": "sup_last_x" }
	var lc := [
		{ "t": "'Listened.'", "set": ["sup_line=listened", "sup_last"], "to": "sup_last_l" },
		{ "t": "'Asked first.'", "set": ["sup_line=asked", "sup_last"], "to": "sup_last_a" },
		{ "t": "'Came back.'", "set": ["sup_line=back", "sup_last"], "to": "sup_last_b" },
		{ "t": "Just the name. Nothing under it.", "set": ["sup_line=name", "sup_last"], "to": "sup_last_n" },
		{ "t": "Not tonight.", "to": "sup_last_later" }]
	n["sup_last_x"] = { "branch": [["earth_done", "sup_last_5"], ["", "sup_last_4"]] }
	n["sup_last_4"] = { "who": "quill", "t": "Your name will go there. I'd like to know what goes under it. You don't have to answer tonight. You do have to answer eventually; I'm very patient, and I have a chisel.", "ch": lc }
	n["sup_last_5"] = { "who": "quill", "t": "Yours is there now, a little deeper than the others. It still has nothing under it. You don't have to answer tonight. You do have to answer eventually; I'm very patient, and I have a chisel.", "ch": lc.duplicate(true) }
	n["sup_last_l"] = { "who": "quill", "t": "'Listened.' Next to 'She heard', it will look like a family resemblance. I'll cut it small. It's the sort of word that doesn't need to be large.", "to": "sup_last_end" }
	n["sup_last_a"] = { "who": "quill", "t": "'Asked first.' That's on a card on the potting bench, in an older hand than mine. I'll cut it in the same lettering. Someone will notice, one day, and wonder.", "to": "sup_last_end" }
	n["sup_last_b"] = { "who": "quill", "t": "'Came back.' I've noticed, Ambassador, that you do. Worlds don't always get that. Neither do survey units.", "to": "sup_last_end" }
	n["sup_last_n"] = { "who": "quill", "t": "Just the name. The fourth asked for that too, once, and changed her mind thirty years later. I'll leave room. Names are enough, if people did enough under them.", "to": "sup_last_end" }
	n["sup_last_later"] = { "who": "quill", "t": "Then I'll keep the chisel sharp. Ask me again whenever you like. I'll be at the table; I don't sit, but I'll be there.", "to": "" }
	n["sup_last_end"] = { "branch": [["maren==home", "sup_last_m"], ["", "sup_last_q"]] }
	n["sup_last_m"] = { "who": "maren", "t": "Maren raises her cup to you, then to the robot, then, after some thought, to the empty chair. 'To the next one,' she says. 'May they cook better than I did.'", "to": "sup_last_q" }
	n["sup_last_q"] = { "who": "sys", "t": "Quill clears the plates. It hums while it does it. It has never once admitted to humming.", "to": "" }
