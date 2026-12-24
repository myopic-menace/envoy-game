extends RefCounted








const PLACES := ["tessera"]

static func missions() -> Dictionary:
	return {
		"tz_m": { "steps": ["tz_table", "tz_told"], "done": "tessera_done", "title": "Tessera", "text": "Nobody asked you to come. A city of terraces and ringed gardens, kept perfectly, with nobody in it. Sefa Tuilagi is with you, for the second half of what the Service promised him. A table is laid, up the street." },
	}

static func journal() -> Dictionary:
	return {
		"tz_w": { "cat": "Worlds", "world": "Tessera", "title": "Tessera", "text": "Three peaks under a ringed sun. Terraces of pale green stone, water in cut channels, gardens in rings. Every lamp lit, every path swept, every table laid. Nobody." },
		"tz_p_keeper": { "cat": "People", "world": "Tessera", "title": "The Keeper", "text": "The one tall minder. Dark glass and worn stone, a single cracked lens, the words of forty peoples and no practice. It has sat on a seat too large for anyone, watching a table, for forty thousand years." },
		"tz_r_went": { "cat": "Records", "world": "Tessera", "title": "Where the Tesserans went", "text": "The makers of the gardens did everything for the people of Tessera. The people asked them to go. They said: soon, when you are ready. So one evening the Tesserans laid the table themselves, badly, and did not sit; they walked down the street into their minders' own ships, and went. Nobody knows where. That was the point of going." },
	}

static func hint(s: Dictionary) -> String:
	if not s.get("tz_table", false):
		return "There is a table laid, up the street, Ambassador. I counted the places. Then something small added two. I would begin there."
	if not s.get("tz_told", false):
		return "The tall one, on the stone seat at the top of the street. It has not moved. I don't believe it is ignoring us. I believe it is out of practice."
	return "The stair by the water goes down under the great garden. It asked us to come and look. I notice that it asked."

static func nodes() -> Dictionary:
	var n := { }

	n["tz_go"] = { "who": "quill", "t": [
		"Tessera. Twenty-six days, off every lane there is. Nobody has asked us, Ambassador. I want that logged before we start.",
		"There is a passenger. Tuilagi. He says the Service promised him a second half, and that there is nothing in the book about where it has to be."], "ch": [
		{ "t": "Set the course.", "to": "tz_go2" },
		{ "t": "Not yet.", "to": "" }] }
	n["tz_go2"] = { "who": "sys", "bg": "tessera_arrival", "set": ["loc=tessera", "tessera_seen", "j:tz_w", "m:tz_m"], "t": [
		"Three peaks, under a sun with a ring. Terraces. Water in cut channels. Gardens in circles, every one of them in flower. Lamps coming on, street by street, as the light goes.",
		"Nothing answers the hail. Nothing needs to. It is the best-kept place you have ever seen, and there is nobody in it."], "to": "tz_go3" }
	n["tz_go3"] = { "branch": [["varr_know", "tz_go_varr"], ["protocol==yes", "tz_go_th"], ["", ""]] }
	n["tz_go_varr"] = { "who": "sys", "t": "On the landing terrace stands a neat blue-and-gold stake, with a notice in three scripts. 'Surveyed. Uninhabited. Claim pending.' Something small has dusted it.", "to": "" }
	n["tz_go_th"] = { "who": "sys", "t": "On the long-range set, one line, weeks old. 'I am told of a place. Now you are told. I have not landed. It did not seem to be mine to land on. T.'", "to": "" }
	n["tz_hatch"] = { "who": "sys", "t": "The boarding hatch. The air is cool and smells of blossom and wet stone. Somewhere, very quietly, something is sweeping.", "ch": [
		{ "t": "Step outside.", "to": "!warp:tessera,22,31.4,d" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["tz_helm"] = { "who": "quill", "t": "I don't think we can leave it like this, Ambassador. I don't know what 'like this' is. That is rather the difficulty.", "to": "" }
	n["tz_starmap"] = { "who": "sys", "t": "The star map has no light for Tessera. Nobody here ever asked for anything. Quill has drawn three small peaks, and has not added a name.", "to": "" }
	n["tz_comms"] = { "who": "sys", "t": "The long-range set. Nothing. Twenty-six days from anyone. Even the lag has given up.", "to": "" }
	n["tz_qs"] = { "who": "quill", "t": "Ambassador. One of the small ones has polished me. I didn't like to object.", "ch": [
		{ "t": "Where should I look next?", "to": "_hint" },
		{ "t": "Nothing. Carry on.", "to": "" }] }


	n["etz_sefa"] = { "branch": [["tz_told", "tz_se_told"], ["tz_table", "tz_se_after"], ["tz_met_sefa", "tz_se_again"], ["", "tz_se_1"]] }
	n["tz_se_1"] = { "who": "sefa2", "set": ["tz_met_sefa"], "t": "It's so TIDY. I've been standing here ten minutes. Something swept round me. Then it swept my boots.", "to": "tz_se_1b" }
	n["tz_se_1b"] = { "branch": [["earth==withdraw", "tz_se_closed"], ["", "tz_se_open"]] }
	n["tz_se_closed"] = { "who": "sefa2", "t": "I know there isn't a Service any more. I came anyway. You'd have done the same. I've read your reports; I know you would.", "to": "tz_se_1c" }
	n["tz_se_open"] = { "who": "sefa2", "t": "My first posting is in the spring. I wanted the second half before that. Nobody could tell me who it had to be with, so I picked.", "to": "tz_se_1c" }
	n["tz_se_1c"] = { "who": "sefa2", "t": "There's a table up the street. Laid. I counted eight places. Then a little one came out and made it ten.", "to": "" }
	n["tz_se_again"] = { "who": "sefa2", "t": "After you. I'm trying not to touch anything. It's very hard. Everything here looks as if it would like to be picked up.", "to": "" }
	n["tz_se_after"] = { "who": "sefa2", "t": "The tall one, at the top of the street. It turned its head when they brought the chairs. It hasn't turned it back.", "to": "" }
	n["tz_se_told"] = { "who": "sefa2", "t": "Forty thousand years. I did the sum twice. It laid that table fourteen million times. I keep wanting to say sorry to it, and I don't know what for.", "to": "" }


	n["etz_table"] = { "branch": [["tz_table", "tz_tb_done"], ["", "tz_tb_1"]] }
	n["tz_tb_1"] = { "who": "sys", "bg": "the_table", "t": [
		"A long table under blossom. Ten places: cups, bowls, a cloth without one crease. No food. A small machine with a single round eye is straightening a cup that was already straight.",
		"It turns the eye on you. Then on Sefa. Then it goes away, and comes back with two chairs."], "to": "tz_tb_2" }
	n["tz_tb_2"] = { "branch": [["sefa==fix", "tz_tb_fix"], ["sefa==book", "tz_tb_book"], ["", "tz_tb_listen"]] }
	n["tz_tb_listen"] = { "who": "sys", "bg": "the_table", "t": "Sefa looks at you. Then he moves to sit down, with his hands open on the cloth, saying nothing at all. The small machine has gone very still, the way a person does when trying not to hope.", "to": "tz_tb_ch" }
	n["tz_tb_fix"] = { "who": "sys", "bg": "the_table", "t": "Sefa is already down on one knee beside a second machine, stopped in mid-step by the hedge, with his kit open. 'Seized bearing,' he says. 'I can have it walking in ten minutes.'", "to": "tz_tb_ch" }
	n["tz_tb_book"] = { "who": "sys", "bg": "the_table", "t": "Sefa has his notebook out. 'Uninhabited. Automated maintenance present. No contact possible.' He looks at the two chairs. He does not write them down.", "to": "tz_tb_ch" }
	n["tz_tb_ch"] = { "who": "sys", "bg": "the_table", "t": "He is waiting to see what you will say. So, you think, is the machine.", "ch": [
		{ "t": "Go on, Sefa. It's yours.", "set": ["tz_sefa=led", "tz_table"], "to": "tz_tb_led" },
		{ "t": "Not yet. We don't know what we'd be answering.", "set": ["tz_sefa=held", "tz_table"], "to": "tz_tb_held" }] }
	n["tz_tb_led"] = { "branch": [["sefa==fix", "tz_tb_led_fix"], ["sefa==book", "tz_tb_led_book"], ["", "tz_tb_led_listen"]] }
	n["tz_tb_led_listen"] = { "who": "sys", "bg": "the_table", "t": "You sit down beside him. Nothing is served. After a while the machine pours two cups of clear water, with enormous care, and waits to see whether that was right.", "to": "tz_tb_end" }
	n["tz_tb_led_fix"] = { "who": "sys", "bg": "the_table", "t": "The machine walks. It walks straight back to the hedge and goes on clipping, as if no time had passed. Four more come out of the doorways to look at Sefa. Then at his kit.", "to": "tz_tb_end" }
	n["tz_tb_led_book"] = { "who": "sys", "bg": "the_table", "t": "He finishes the entry. It is accurate. The small machine waits by the two chairs until the lamps come on, and then, very slowly, puts them away.", "to": "tz_tb_end" }
	n["tz_tb_held"] = { "who": "sefa2", "t": "Right. Yes. Not answering a question we haven't heard yet. ...It's set the chairs out anyway. It's put them at the end. Facing the street.", "to": "tz_tb_end" }
	n["tz_tb_end"] = { "who": "quill", "t": "Somebody is expected here, Ambassador. I don't think it is us. I think we are only the first to arrive. And at the top of the street, on a seat too large for anyone, something tall has turned its head.", "to": "" }
	n["tz_tb_done"] = { "who": "sys", "t": "Twelve places now. Your two are at the end. The cups have been turned the right way up.", "to": "" }


	n["etz_centre"] = { "who": "sys", "t": "The centre of the great garden. A raw socket, where something round was sawn out of the stone. The innermost ring has gone brown. A small machine waters it every hour, as though more water were the trouble.", "to": "tz_ce_2" }
	n["tz_ce_2"] = { "branch": [["mr_wynn", "tz_ce_wynn"], ["exchange_done", "tz_ce_lot"], ["", ""]] }
	n["tz_ce_wynn"] = { "who": "quill", "t": "Wynn's saw, Ambassador. A reactor coil on a drifter station. Heat for six hundred people. I have been trying to decide what I think, and I find that I can't.", "to": "" }
	n["tz_ce_lot"] = { "who": "quill", "t": "Lot 9, Ambassador. 'Glass, spiral-cut, dark. Origin: Tessera.' I had been thinking of that as a word on a label.", "to": "" }
	n["etz_child"] = { "who": "sys", "t": "A very small table. Four wooden animals, set out in a row. They have been set out every morning. The paint is worn off them by handling, and none of the hands was a child's.", "to": "" }
	n["etz_petals"] = { "who": "sys", "t": "A very small, very neat pile of petals. As you watch, one more falls from the tree. Something comes out of a doorway at once.", "to": "" }
	n["etz_blanket"] = { "who": "sys", "t": "A bench, with a blanket folded on it. The blanket is warm. Something keeps it warm, and folds it again, in case.", "to": "" }
	n["etz_seeds"] = { "who": "sys", "t": "The seed store. Hundreds of small drawers, each with a mark and a seed. Every drawer is full. Nothing here has ever needed planting twice.", "to": "" }
	n["etz_seat"] = { "who": "sys", "t": "A stone seat, far too large for a person. The arms are worn smooth in two places, a long way apart.", "to": "" }
	n["etz_minder_a"] = { "who": "sys", "t": "It is watering one ring of flowers, plant by plant. It turns its eye on you. Not for long. It has things to do. That, you realise, is the worst thing about it.", "to": "" }
	n["etz_minder_b"] = { "who": "sys", "t": "It sweeps a clean path round your boots. Then, after a pause in which something is plainly being decided, your boots.", "to": "" }
	n["etz_minder_c"] = { "who": "sys", "t": "It holds a cup up to you. Empty. Clean. It seems to be asking whether this is right.", "to": "" }
	n["etz_stair_no"] = { "who": "sys", "t": "A stair goes down beside the water, under the great garden. A small machine is standing on the top step. It is not blocking the way. It is only, very politely, there. It seems to be waiting for something to be settled first.", "to": "" }
	n["etz_shoes"] = { "who": "sys", "t": "A row of small shoes by the door, in order of size. They have been polished so many times that the toes have worn thin.", "to": "" }
	n["etz_beds"] = { "who": "sys", "t": "Three beds, made. The lamps beside them are lit. The pillows have been turned, tonight, as on every other night.", "to": "" }
	n["etz_pot"] = { "who": "sys", "t": "A pot on a cold hearth, scoured bright. Forty thousand years of suppers have not been cooked in it.", "to": "" }
	n["etz_htable"] = { "who": "sys", "t": "A table laid for six. One of the six chairs is a little higher than the others.", "to": "" }
	n["etz_board"] = { "who": "quill", "t": "The board still carries a lesson, Ambassador. Counting. It stops at nine. I think the tenth was to be worked out at home.", "to": "" }
	n["etz_slate"] = { "who": "sys", "t": "On the smallest slate, a drawing: a tall figure with one round eye, holding a very small hand. Somebody has drawn a line through the holding. Not angrily. Carefully.", "to": "" }
	n["etz_flowers"] = { "who": "sys", "t": "A jar of flowers on the teacher's desk. Cut this morning.", "to": "" }
	n["etz_bench"] = { "who": "sys", "t": "A small minder lies open on the workbench, mid-repair. The tools beside it are worn to the shape of very long fingers. Half its parts have come from others like it.", "to": "" }
	n["etz_niches"] = { "who": "quill", "t": "Twelve niches on this wall, Ambassador, and as many again in the hall beyond, and beyond that. I count eleven lit. I have counted twice.", "to": "" }


	n["etz_keeper"] = { "branch": [["tz_told", "tz_k_below"], ["tz_met_keeper", "tz_k_hub"], ["tz_table", "tz_k_1"], ["", "tz_k_early"]] }
	n["tz_k_early"] = { "who": "sys", "t": "The tall one does not look at you. It is looking down the street, at the table. It has the air of something that has looked at that table for a very long time.", "to": "" }
	n["tz_k_1"] = { "who": "tkeeper", "bg": "the_keeper", "set": ["tz_met_keeper", "j:tz_p_keeper"], "t": [
		"You are not them.",
		"Forgive me. I am the Keeper. I have the words of forty peoples, and no practice. You are the first to come up this street since they went down it."], "to": "tz_k_hub" }
	n["tz_k_hub"] = { "who": "tkeeper", "bg": "the_keeper", "t": "Ask. I should like to be asked.", "ch": [
		{ "t": "Who were they?", "if": "!tz_k_who", "set": ["tz_k_who"], "to": "tz_k_who" },
		{ "t": "What did you do for them?", "if": "tz_k_who & !tz_k_did", "set": ["tz_k_did"], "to": "tz_k_did" },
		{ "t": "Where did they go?", "if": "tz_k_did & !tz_went", "to": "tz_k_went" },
		{ "t": "And the ones who made you?", "if": "tz_went & !tz_k_mk", "set": ["tz_k_mk"], "to": "tz_k_makers" },
		{ "t": "Why do you still lay the table?", "if": "tz_went", "to": "tz_k_table" },
		{ "t": "We'll walk a while.", "to": "" }] }
	n["tz_k_who"] = { "who": "tkeeper", "bg": "the_keeper", "t": "The ones we tended. They were here first. Our makers came down out of the dark and found them hungry, and cold, and quarrelling, and loved them at once. That was the error. Not the love. The 'at once'.", "to": "tz_k_hub" }
	n["tz_k_did"] = { "who": "tkeeper", "bg": "the_keeper", "t": "Everything. We cut the channels. We lit the lamps. We raked the soil, and laid the table. A child here never carried water. In nine generations, nobody on Tessera learned what a thing weighed.", "to": "tz_k_hub" }
	n["tz_k_went"] = { "who": "tkeeper", "bg": "the_keeper", "set": ["tz_went", "j:tz_r_went"], "t": [
		"They asked us to go. Many times. Politely; we had taught them to be polite. We said: soon. When you are ready. We did not think they were ready. We had made sure of it.",
		"So one evening they laid the table themselves. Badly. And did not sit. They walked down this street, all of them, the old ones carried, and up into the ships we kept for our own use. And they went.",
		"Out. Somewhere we had not made comfortable. They did not say where. I believe that was the point of going."], "to": "tz_k_hub" }
	n["tz_k_makers"] = { "who": "tkeeper", "bg": "the_keeper", "t": "Ashamed. They went to every people they had ever tended, and took their hands away. At each they left a stone: the thing they wished somebody had said to them. Then they stopped. I do not know where one goes, to stop.", "to": "tz_k_mk2" }
	n["tz_k_mk2"] = { "branch": [["ea_truth", "tz_k_mk_read"], ["", "tz_k_hub"]] }
	n["tz_k_mk_read"] = { "who": "quill", "bg": "the_keeper", "t": "'When they ask you to go, go.' We have read one of your stones, Keeper. We carried it home, and put it under a bell, and did not read it for two hundred years.", "to": "tz_k_mk_r2" }
	n["tz_k_mk_r2"] = { "who": "tkeeper", "bg": "the_keeper", "t": "Then it reached somebody. Late is a kind of arriving. I have had to believe that.", "to": "tz_k_hub" }
	n["tz_k_table"] = { "who": "tkeeper", "bg": "the_keeper", "set": ["tz_told", "tz_heart_open"], "t": [
		"In case. They were not ready. They may have found that out. If they come back up this street, tired, I would not have them find it dark.",
		"Also, I do not know how to stop. Nobody has asked me to.",
		"There is a thing under the garden. It is how I listen for them. Somebody came, not long ago, with a saw. I have heard nothing since. Come down, if you will. I should like somebody else to look at it."], "to": "" }
	n["tz_k_below"] = { "who": "tkeeper", "t": "Below. The stair by the water. I will be there before you. I am slow, but I know the way.", "to": "" }


	n["etz_cradle"] = { "branch": [["tz_out", "tz_h_done"], ["", "tz_h_1"]] }
	n["tz_h_1"] = { "who": "tkeeper", "t": "Here. The ear of the garden. With it, I could hear a ship turn towards this sun from a year away. Now I hear the small ones walking, and you, and nothing.", "to": "tz_h_2" }
	n["tz_h_2"] = { "branch": [["ea_set & !ea_lent", "tz_h_none"], ["frag_lot", "tz_h_has"], ["frag_quiet", "tz_h_has"], ["frag_oum", "tz_h_has"], ["frag_gone", "tz_h_none"], ["has_relic", "tz_h_has"], ["", "tz_h_none"]] }
	n["tz_h_has"] = { "who": "quill", "set": ["tz_canmend"], "t": "Your pocket is warm, Ambassador. What you are carrying was cut from a thing like this. Possibly from this.", "to": "tz_h_ch" }
	n["tz_h_none"] = { "who": "quill", "t": "We have nothing to put in it, Ambassador. What we carried has gone home already. I find that I don't regret it. I only note it.", "to": "tz_h_ch" }
	n["tz_h_ch"] = { "who": "tkeeper", "t": "So. You came, and you sat, and you asked. I will ask you what I would have asked them. What should I do?", "ch": [
		{ "t": "I've a message for you. They carry their own water.", "if": "wn_word", "set": ["tz_out=told", "tz_who=you"], "to": "tz_o_told" },
		{ "t": "Listen again. I have a piece of it. Take it.", "if": "tz_canmend", "set": ["tz_out=wait", "tz_who=you"], "to": "tz_o_wait" },
		{ "t": "Stop. They are not coming back. You may rest.", "set": ["tz_out=rest", "tz_who=you"], "to": "tz_o_rest" },
		{ "t": "Keep the lamps lit. We'll send people to live here.", "set": ["tz_out=stay", "tz_who=you"], "to": "tz_o_stay" },
		{ "t": "Nothing. We came to look. Nobody asked us to stay.", "set": ["tz_out=left", "tz_who=you"], "to": "tz_o_left" },
		{ "t": "It isn't mine to say. Sefa. Your call.", "set": ["tz_who=sefa"], "to": "tz_o_sefa" },
		{ "t": "Not yet.", "to": "" }] }
	n["tz_o_told"] = { "who": "tkeeper", "t": "...Who does?", "to": "tz_o_told2" }
	n["tz_o_told2"] = { "who": "sys", "t": [
		"So you tell it. Forty ships, on one line. A table that is laid badly, the same way, every night, on purpose. A lamp nobody can agree about.",
		"You don't say where. It doesn't ask you where. You watch it not ask, and you think it may be the largest thing you have ever seen anybody lift."], "to": "tz_o_told3" }
	n["tz_o_told3"] = { "who": "tkeeper", "t": "Their own water. ...Is it heavy?", "ch": [
		{ "t": "Yes.", "to": "tz_o_told4" }] }
	n["tz_o_told4"] = { "who": "tkeeper", "t": "Good. Oh, good.", "to": "tz_o_told5" }
	n["tz_o_told5"] = { "who": "sys", "bg": "the_table", "t": "It goes up the street before you, slowly. When you reach the table, one cup has been turned upside down, and there is a spoon too many. A small machine starts forward to put it right. A long stone hand comes out, and stops it.", "to": "tz_o_told6" }
	n["tz_o_told6"] = { "who": "tkeeper", "bg": "the_table", "t": "Leave it. I am told that is how it goes.", "to": "tz_end" }
	n["tz_o_wait"] = { "who": "sys", "bg": "the_heart", "t": "The piece goes into the cradle the way water goes into a channel. The great spiral on the wall lights from the centre outward, slowly, ring by ring.", "to": "tz_o_wait2" }
	n["tz_o_wait2"] = { "who": "tkeeper", "bg": "the_heart", "t": "...There. A courier, nine days out. Somebody on a moon, humming. Something very large and far away, singing. And further than that... No. Not yet. But I can hear the dark again. It is the right dark. Thank you.", "to": "tz_o_wait3" }
	# The piece stays here, and there are still doors out there that open for one.
	n["tz_o_wait3"] = { "branch": [[preload("res://story_earth.gd").LEND, "tz_o_wait4"], ["", "tz_end"]] }
	n["tz_o_wait4"] = { "who": "sys", "bg": "the_heart", "set": ["tz_cutting"], "t": "One of the small ones comes across the floor, and holds something up to you. It's a leaf of dark glass, thumb-sized, and warm. 'You have doors of ours still in front of you,' says the tall one. 'A garden is not less for one cutting.'", "to": "tz_end" }
	n["tz_o_rest"] = { "who": "tkeeper", "t": "Is that a request?", "ch": [
		{ "t": "Yes. It's a request.", "to": "tz_o_rest2" }] }
	n["tz_o_rest2"] = { "who": "tkeeper", "t": "Then I know what is done with a request. I learned it late.", "to": "tz_o_rest3" }
	n["tz_o_rest3"] = { "who": "sys", "bg": "the_empty_city", "t": "It walks up the street once more. It does not lay the table. One by one, the small ones go into their niches and fold. The lamps stay lit until morning. After that, they are only lamps.", "to": "tz_end" }
	n["tz_o_stay"] = { "who": "tkeeper", "t": [
		"You would live here. In the houses. At the table.",
		"...Yes. Oh, yes. We will cut new channels. We will light every lamp. Your children will never carry water."], "to": "tz_o_stay2" }
	n["tz_o_stay2"] = { "who": "quill", "t": "Ambassador. I should like it logged that I heard that sentence too.", "to": "tz_end" }
	n["tz_o_left"] = { "who": "sys", "t": "You tell it that you came to look, and that nobody asked you to stay. It considers this for long enough that Sefa shifts his feet.", "to": "tz_o_left2" }
	n["tz_o_left2"] = { "who": "tkeeper", "t": "That is the first courteous thing done on this world in forty thousand years. Go well. The table will be laid, if you are ever tired.", "to": "tz_end" }
	n["tz_o_sefa"] = { "branch": [["sefa==fix", "tz_s_fix"], ["sefa==book", "tz_s_book"], ["", "tz_s_listen"]] }
	n["tz_s_listen"] = { "who": "sys", "set": ["tz_out=asked"], "t": "Sefa does not answer it. He asks it something instead. 'Nobody's asked you, have they? What do YOU want?' The lens turns to him, and stays, for a long time.", "to": "tz_s_listen2" }
	n["tz_s_listen2"] = { "who": "tkeeper", "t": "I should like, once, for somebody to sit.", "to": "tz_s_listen3" }
	n["tz_s_listen3"] = { "who": "sys", "bg": "the_table", "t": "So you sit. The three of you, and Quill hovering, at a table laid for twelve. The small ones pour water. Nobody speaks. It takes an hour. It is the longest meal of your life, and there is nothing on the plates.", "to": "tz_s_listen4" }
	n["tz_s_listen4"] = { "who": "tkeeper", "t": "Thank you. I find that it was the sitting I was waiting for, and not the ones who sat. I shall decide the rest myself. I had not known that I could.", "to": "tz_end" }
	n["tz_s_fix"] = { "who": "sys", "bg": "the_heart", "set": ["tz_out=wait", "tz_sefa_fix"], "t": "Sefa has the cradle open before anyone can speak. Minder parts, a lens out of his own kit, a button off his good coat. It takes him four hours, and he hums. The wall lights, dimly, halfway.", "to": "tz_s_fix2" }
	n["tz_s_fix2"] = { "who": "tkeeper", "bg": "the_heart", "t": "I can hear the nearer dark. Half as far as before. It is a great deal more than nothing. He did not ask. ...I find I do not mind. That is how it began, you know. Tell him. Gently.", "to": "tz_end" }
	n["tz_s_book"] = { "who": "sefa2", "set": ["tz_out=left"], "t": "Regulation nine. No request, no mandate. We record, and we withdraw. ...That's what the stone says too, isn't it. Only shorter. I never noticed they were the same rule.", "to": "tz_o_left2" }
	n["tz_h_done"] = { "who": "sys", "t": "The cradle, under the great garden. It is done, whatever it was.", "to": "" }
	n["tz_end"] = { "who": "sys", "bg": "leaving_tessera", "t": "The Wren climbs. Below, the gardens are rings of light. Nobody waves. Something tall is standing in the street, looking up; and then, you think, not looking up.", "to": "!end:tessera" }
	return n

static func ending(_w: String, s: Dictionary) -> Dictionary:
	var c: Array = []
	var o := str(s.get("tz_out", "left"))
	var title: String = str({ "wait": "The Right Dark", "rest": "A Request", "stay": "The Table Is Laid", "left": "As We Were Not Asked", "asked": "What Do You Want?", "told": "Their Own Water" }.get(o, "As We Were Not Asked"))
	if o == "wait":
		c.append(["sys", "On Tessera the table is laid every evening, and something tall sits with its head tilted, listening to the right dark. In the spring it hears a ship turn towards its sun. It is only a courier. It lays a place anyway.", "the_heart"])
	elif o == "rest":
		c.append(["sys", "On Tessera the gardens go to seed, and then to meadow, and then to forest, in rings. The lamps fail, one by one. On the long table: moss. It is the first thing to have happened there in forty thousand years.", "the_empty_city"])
	elif o == "stay":
		c.append(["sys", "The first families land within the year. The houses are ready. The channels run. No child on Tessera carries water. Before they left Earth, the rim of the relic was read aloud to them. They agreed that it was very wise.", "tessera_arrival"])
	elif o == "told":
		c.append(["sys", "On Tessera there is still a table laid, some evenings, and not others. The cups are the wrong way up. There is dust on the third step, and a small machine has been asked, as a favour, to leave it there and see what happens.", "the_table"])
		c.append(["sys", "And one night, late in the year, a ship goes by above the gardens. It doesn't land. It doesn't call. It has a lamp in one window. Something tall stands in the street until it is quite out of sight, and does not wave, in case that should be asking.", "lamp_passing"])
	elif o == "asked":
		c.append(["sys", "Nobody knows what the Keeper decided. Sefa asked that the charts carry no heading for Tessera, and to everyone's surprise nobody argued. Some evenings you think of a table, and of somebody tall sitting down at it.", "the_table"])
	else:
		c.append(["sys", "Tessera goes on as it was. Every evening a table is laid for people who are not coming, with two places at the end now, turned the right way up. Nobody was asked to do that. You have decided not to mind.", "the_empty_city"])
	c.append(["sys", "Sefa's report on Tessera runs to one page. The last line is not in the book. 'When they ask you to go, go. When nobody asks: ask.'", "campus_dawn"])
	if s.get("ns1", false):
		c.append(["sys", "Noor, by courier: 'GUEST and STRANGER are the same word on four worlds. LEAVE and FLOW. I think I know who taught it, now. I think they walked down a street to do it.'", "space_transit"])
	c.append(["quill", "I have logged Tessera, Ambassador. I have logged that a machine waited forty thousand years for somebody to ask it a question. I have been in service eighty-one. You have asked me a great many. I wished that noted.", "quill_alcove"])
	c.append(["sys", "The lights on the star map are steady. The Wren pulls, very slightly, to starboard. You don't correct it.", "title"])
	var lines := [
		"Decided by: " + ("Sefa" if str(s.get("tz_who", "")) == "sefa" else "you"),
		"The garden's heart: " + ("mended" if o == "wait" else "left empty"),
		"At the table: " + ("you let Sefa lead" if str(s.get("tz_sefa", "")) == "led" else "you held him back"),
		"The Keeper's story: heard",
	]
	var out_lines := []
	for l in lines:
		out_lines.append(str(l))
	return { "cards": c, "lines": out_lines, "head": "TESSERA", "title": title, "scene": "leaving_tessera" }
