extends RefCounted









static func missions() -> Dictionary:
	return {
		"g_m_arrive": { "steps": ["g_met_bolo"], "title": "The Thousand-Stall Fair", "text": "The request came from Nim Canyon: 'We are told we may win if we are taller. Please send someone tall.' The Grand Marshal is outside the big top, north up the striped carpet. The burrows are in the canyon wall, west of the fairground." },
		"g_m_prepare": { "steps": ["g_met_wamba", "g_met_fenn"], "title": "Best of four", "text": "The Claim Match: the Great Pot, the Canyon Run, Tumble, and the Speaking. The burrow must win three; a tie goes to the claimant. Worth seeing first: Head Judge Wamba (pavilion, west side), Chef Odo and Bix (cook tent, east), Tully (skiff garage, south-east), Fenn (workshop in the canyon wall), Factor Vesh (blue caravan, south-west). When you're ready, tell the Grand Marshal." },
		"g_m_ledger": { "opt": true, "title": "Before Marshal Gubb", "text": "'Regulation stature' was added to fair-law three hundred and six years ago. The First Ledger is older than that. It is in the Head Judge's room, on the shelf at the far left, and nobody consults it." },
	}

static func journal() -> Dictionary:
	return {
		"g_w_gala": { "cat": "Worlds", "world": "Gala", "title": "Gala", "text": "A desert of red and gold canyons. Once every thirty years its peoples gather for the Thousand-Stall Fair, where by ancient custom every quarrel is settled by a contest: a race, a recipe, a riddle, a game. Gala has never had a war. It tried one once. Nobody could agree who had won." },
		"g_sp_jubb": { "cat": "Species", "world": "Gala", "title": "The Jubb", "text": "Big, round, jovial amphibians, two metres tall and nearly as wide, with four arms and eyes on top of the head. They love noise, food, rules and ribbons. Showmen and sticklers, and soft-hearted once something has been pointed out to them. It usually has to be pointed out." },
		"g_sp_nim": { "cat": "Species", "world": "Gala", "title": "The Nim", "text": "About sixty centimetres tall, sand-furred, huge-eared, long-fingered. They live in burrow-towns in the canyon walls. Quick, communal, polite, and easily overlooked, which is a thing that is done to them, not a thing they are. They do nearly all of the Fair's actual work." },
		"g_r_fairlaw": { "cat": "Records", "world": "Gala", "title": "Fair-law", "text": "The Rulebook: eleven thousand rules, the same for everyone. One counter height. One skiff length. One table. One bar to stand at. Every rule applies equally to a Jubb two metres tall and a Nim of sixty centimetres. Head Judge Wamba has read each one aloud." },
		"g_r_claim": { "cat": "Records", "world": "Gala", "title": "The claim on Nim Canyon", "text": "The canyon wall was never registered: the Fair Ledger must be signed 'in the claimant's own hand, unassisted', and it stands on a lectern two paces high. Factor Vesh read this, and registered a claim. A claim is settled by a match of four contests. A party must be represented by a champion 'of regulation stature'." },
		"g_r_gubb": { "cat": "Records", "world": "Gala", "title": "The Amendment of Marshal Gubb", "text": "Three hundred and six years old. 'A party may be represented only by a champion of regulation stature: no less than one and a half paces.' Reason given: 'for the dignity of the Fair.' Burrow tradition holds that Marshal Gubb had recently lost at Tumble." },
		"g_r_ledger": { "cat": "Records", "world": "Gala", "title": "The First Ledger", "text": "The charter of the first Fair, nine hundred years old. A page of huge Jubb signatures. And beneath them, a hand's width above the bottom edge where nobody reads: forty tiny pawprints, each with a name. The Nim did not join the Fair. They founded it." },
		"g_r_tumble": { "cat": "Records", "world": "Gala", "title": "Tumble", "text": "Twenty-one stones. Take one, two or three. Whoever takes the last stone wins. The Jubb think it is luck. The Nim have known for nine hundred years that it is arithmetic: leave your opponent a number that fours go into." },
		"g_p_bolo": { "cat": "People", "world": "Gala", "title": "Grand Marshal Bolo", "text": "Master of the Fair, three hundred and first of the name. Rust-red, a sash that clanks, a tiny top hat, a megaphone. Booming, vain, and fair-minded in the way of someone who has never had to check." },
		"g_p_wamba": { "cat": "People", "world": "Gala", "title": "Head Judge Wamba", "text": "Keeper of the Rulebook. Half-moon spectacles on eyes that are on top of her head. Incorruptible, exhausting, and privately troubled: 'I am told the same is not the same as fair. Nobody has told me which rule says so.'" },
		"g_p_odo": { "cat": "People", "world": "Gala", "title": "Chef Odo", "text": "Champion of the Great Pot, three Fairs running. Aprons on aprons, a ladle in each hand, weeps when moved, and is always moved. Entered by Factor Vesh to cook against the burrow.", "more": [["g_bix", "His prize stew is not his recipe."]] },
		"g_p_tully": { "cat": "People", "world": "Gala", "title": "Tully", "text": "Sand-skiff racer, young, reckless, cheerful. Entered by Factor Vesh for the Canyon Run. Does not throw races and does not fix them. Would race her own grandmother, and has, and lost." },
		"g_p_tik": { "cat": "People", "world": "Gala", "title": "Speaker Tik", "text": "Eldest of the burrow at Nim Canyon: a hundred and four, grey-muzzled, a staff taller than she is. Wrote the request herself, short, 'because the tall do not read long letters from the short'." },
		"g_p_fenn": { "cat": "People", "world": "Gala", "title": "Fenn", "text": "Nim engineer. Keeps the Fair's pumps and horn valves running. Has built a sand-skiff one-third the regulation size and never been allowed to enter it. Signs every drawing 'F.' in the corner; every one is filed under 'Fair, misc.'" },
		"g_p_bix": { "cat": "People", "world": "Gala", "title": "Bix", "text": "Carries thirty bowls a trip for Chef Odo, on a tray she cannot see over. The canyon-root stew that has won the Great Pot three times is her grandmother's: nine hours, salt at the very end." },
		"g_p_dot": { "cat": "People", "world": "Gala", "title": "Dot", "text": "A very small Nim with a ticket for the ring-toss, and a window a long way up. Will tell you that she'll still be this size tomorrow. Isn't complaining; only letting you know." },
		"g_p_vesh": { "cat": "People", "world": "Varr Meridian", "title": "Factor Vesh", "text": "A Meridian trader who read the whole Rulebook, which nobody on Gala had done in three centuries. Courteous, exact, and entirely within the law. Wants the canyon for its spring. 'I merely noticed which way the floor tilts, and stood at the bottom.'" },
	}

static func hint(s: Dictionary) -> String:
	if not s.get("g_met_bolo", false) and not s.get("g_met_tik", false) and not s.has("gala"):
		return "The Grand Marshal is outside the big top, straight north up the striped carpet. He is the red one. He is the loud one. You will not need the map."
	if not s.get("g_met_tik", false):
		return "The request came from the burrows. West edge of the fairground, then the first round door in the canyon wall. Mind your head."
	if s.get("g_rule_gubb", false) and not s.get("g_ledger", false):
		return "The Head Judge mentioned a First Ledger, older than the rule about stature. Far left shelf, in her room. I'd read all of the first page. All of it."
	if s.get("g_ledger", false) and not s.get("g_wamba_ok", false):
		return "The Head Judge should see what is at the bottom of that page. She likes things in writing. This has been in writing for nine hundred years."
	if s.get("g_ledger", false) and not s.get("g_bo_ledger", false):
		return "The Grand Marshal should see that page as well. Only he can put a motion from the floor."
	if not s.get("g_met_wamba", false):
		return "I'd start with the Rulebook. The Head Judge's pavilion is on the west side of the fairground. Ask her what each contest actually requires. Word for word."
	if not s.get("g_met_fenn", false):
		return "There's an engineer in the canyon wall, two doors along from the Speaker. Engineers are what you want when a rule turns out to have a gap in it."
	if not s.get("gala", ""):
		return "Four contests. For each, somebody on this fairground knows how to win it, and somebody small could very nearly enter it. When you've done what you can, the Grand Marshal will sound the gong."
	return "The Fair is over, for thirty years. The ship is waiting."

static func nodes() -> Dictionary:
	var n := { }

	n["g_go"] = { "who": "quill", "t": "Gala. Eleven days. The request reads, in full: 'We are told we may win if we are taller. Please send someone tall.' Signed with a pawprint. I've checked your file, Ambassador. You qualify.", "ch": [
		{ "t": "Set the course.", "to": "g_go2" },
		{ "t": "Let me think.", "to": "" }] }
	n["g_go2"] = { "who": "sys", "bg": "space_transit", "set": ["loc=gala", "j:g_w_gala", "m:g_m_arrive"], "t": "Eleven days. The Service file on Gala is one line: 'No wars on record. One attempted; result disputed.' Added below: 'Bring an appetite.'", "to": "g_go3" }
	n["g_go3"] = { "who": "sys", "bg": "gala_arrival", "t": [
		"Gala. Red canyons to the horizon, and filling one of them from wall to wall: striped canvas, balloons, brass, dust, noise. The Thousand-Stall Fair. It happens once in thirty years and you can hear it from orbit.",
		"You are met at the ramp by something two metres tall and nearly as wide, with four arms. It shakes your hand with two, pins a rosette on you with the third, and stamps a ticket with the fourth.",
		"The rosette says FIRST VISITOR FROM EARTH (PROVISIONAL). Your bag has already been carried off the ship. You did not see by whom. Whoever it was, was very short."], "to": "g_go4" }
	n["g_go4"] = { "who": "quill", "t": [
		"The large ones are the Jubb. They host. They love rules, ribbons and noise, in an order I haven't established.",
		"The request did not come from them. It came from the canyon wall, to the west. First, though, I'd present yourself to the Grand Marshal: north, up the carpet. It's that sort of place."], "to": "" }
	n["g_hatch"] = { "who": "sys", "t": "The boarding hatch. Heat, dust, frying, and several brass bands that have not agreed on a tune.", "ch": [
		{ "t": "Step outside.", "to": "!warp:fair,35,51.3,u" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["g_helm"] = { "who": "quill", "t": "We can't leave, Ambassador. I'm told that departing a Fair without entering anything is a forfeit. I don't know of what. I'd rather not find out.", "to": "" }
	n["g_starmap"] = { "who": "sys", "t": "Gala on the map: a small red world. If you put your ear to the screen you could probably hear the horns.", "to": "" }
	n["g_comms"] = { "who": "sys", "t": "The long-range set. A message from Pim, eight days old: 'Is it true there's a planet that's just a fair?? Bring me a ribbon. Any ribbon. I'll say I won it.'", "to": "" }
	n["g_qs"] = { "branch": [["", "eg_quill"]] }
	n["eg_quill"] = { "who": "quill", "t": "Speak up, Ambassador. There are nine brass bands, and I can't find the switch on any of them.", "ch": [
		{ "t": "Where should I look next?", "to": "_hint" },
		{ "t": "What do you make of it?", "to": "g_q_think" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["g_q_think"] = { "branch": [["gala", "g_q_t5"], ["h_gard & g_met_tik & !g_q_gard", "g_q_gard"], ["g_ledger", "g_q_t3"], ["g_met_tik", "g_q_t2"], ["", "g_q_t1"]] }
	n["g_q_t1"] = { "who": "quill", "t": "I've counted nine hundred and sixty stalls. They've rounded up. I approve; it's festive. I have also been counting who is holding the ropes.", "to": "" }
	n["g_q_t2"] = { "who": "quill", "t": "I've checked sixty rules. Every one applies to everybody equally. It's a very fair staircase, Ambassador. The same steps for all. Some of the people climbing it are sixty centimetres tall.", "to": "" }
	n["g_q_t3"] = { "who": "quill", "t": "They founded it. Then, three hundred years ago, somebody lost a game and wrote a rule about dignity. A great deal of injustice turns out to be one person's hurt feelings with a number on it.", "to": "" }
	n["g_q_gard"] = { "who": "quill", "set": ["g_q_gard"], "t": "'We have helped too much.' I keep hearing it. Win this for them and they'll need someone tall again in thirty years. If they win it themselves, they won't. I only mention it.", "to": "" }
	n["g_q_t5"] = { "who": "quill", "t": "I was awarded a rosette. BEST ROBOT. There was one entrant. I have decided that it still counts.", "to": "" }


	n["eg_bolo"] = { "branch": [["gala", "g_bo_done"], ["g_met_tik & g_met_bolo", "g_bo_hub"], ["g_met_tik", "g_bo_late"], ["g_met_bolo", "g_bo_wait"], ["", "g_bo_1"]] }
	n["g_bo_1"] = { "who": "bolo", "set": ["g_met_bolo", "j:g_p_bolo", "j:g_sp_jubb"], "t": [
		"AMBASSADOR! Bolo! Grand Marshal! Three hundred and first of the name! Don't bow. I'd have to bow back, and it takes four people to get me up again.",
		"The Thousand-Stall Fair! Once in thirty years! Every quarrel on Gala settled by contest. Fair and square, same rules for everyone! No wars. We tried one. Nobody could agree who'd won.",
		"This Fair's great match: Factor Vesh against the Burrow of Nim Canyon. A land claim! Best of four! The Nim sent for you, I hear. West, in the wall. Mind your head. And your knees. Frankly, your everything."], "to": "" }
	# To the burrows first, and only then to the Marshal.
	n["g_bo_late"] = { "who": "bolo", "set": ["g_met_bolo", "j:g_p_bolo", "j:g_sp_jubb"], "t": [
		"AMBASSADOR! There you are! Bolo! Grand Marshal! Three hundred and first of the name! You've been to the burrows FIRST! Nobody goes to the burrows first! Look at your knees!",
		"The Thousand-Stall Fair! Once in thirty years! Every quarrel on Gala settled by contest, same rules for everyone! And the great match is yours, I hear. You and the Nim, against Factor Vesh. Best of four! When you're ready, say so, and I'll sound the gong!"], "to": "g_bo_hub" }
	n["g_bo_wait"] = { "who": "bolo", "t": "The burrows are WEST, Ambassador! Through the gap in the rocks! Follow the sound of something being quietly fixed!", "to": "" }
	n["g_bo_hub"] = { "who": "bolo", "t": "Well? You've seen my Fair! What do you think of it?", "ch": [
		{ "t": "It's the best-run thing I've ever seen. Who runs it?", "if": "!g_bo_asked", "set": ["g_bo_asked", "g_bolo+1"], "to": "g_bo_runs" },
		{ "t": "Magnificent hat.", "if": "!g_bo_hat", "set": ["g_bo_hat"], "to": "g_bo_hat" },
		{ "t": "Rule 88 says 'the cushion provided'. You provide them.", "if": "g_rule_cushion & !g_cushion", "to": "g_bo_cushion" },
		{ "t": "Read this. All of it. To the bottom of the page.", "if": "g_ledger & !g_bo_ledger", "to": "g_bo_ledger" },
		{ "t": "About that page. Will you put the motion?", "if": "g_bo_ledger & !g_bolo_motion & g_bolo>=1", "to": "g_bo_led_yes" },
		{ "t": "Sound the gong. We're ready.", "to": "g_gate" },
		{ "t": "I'm still looking round.", "to": "" }] }
	n["g_bo_runs"] = { "who": "bolo", "t": [
		"I do! Well. I announce it. The ropes are the Nim. And the pots. And the lamps, the tickets, the track, the tents, the horns, the...",
		"...Hm. Thirty years I've said 'I run the Fair.' I think I have just heard it out loud. Don't tell Wamba. She'll minute it."], "to": "" }
	n["g_bo_hat"] = { "who": "bolo", "t": "It IS, isn't it! A Nim made it. They make all the hats. Tiny stitches! You can't get stitches like that from anyone with a normal number of... from anyone large.", "to": "" }
	n["g_bo_cushion"] = { "branch": [["g_bolo>=1", "g_bo_cush_yes"], ["", "g_bo_cush_no"]] }
	n["g_bo_cush_yes"] = { "who": "bolo", "set": ["g_cushion"], "t": "Provided by ME. Ha! Then I provide the Grand Marshal's Ceremonial Cushion! Nine cushions, sewn together, with a ladder. It's for parades. Nobody ever said it wasn't for Tumble!", "to": "" }
	n["g_bo_cush_no"] = { "who": "bolo", "t": "A special cushion? For one side? Ambassador, I am KNOWN for fairness. Same cushion for everybody. That is the entire point of a cushion.", "to": "" }
	n["g_bo_ledger"] = { "who": "sys", "set": ["g_bo_ledger"], "t": "Bolo holds the First Ledger in three hands and a magnifying glass in the fourth. He reads the founders' names aloud, enjoying them. Then the bottom margin, where no Jubb eye has ever had a reason to go.", "to": "g_bo_led2" }
	n["g_bo_led2"] = { "who": "bolo", "t": "Paws. Those are paws. Forty of them. Under ours. ON THE CHARTER. They aren't guests. They're founders. I have been charging founders for TICKETS.", "to": "g_bo_led3" }
	n["g_bo_led3"] = { "branch": [["g_bolo>=1", "g_bo_led_yes"], ["", "g_bo_led_no"]] }
	n["g_bo_led_yes"] = { "who": "bolo", "set": ["g_bolo_motion"], "t": "If somebody lays that on the bar at the Speaking, in front of the whole Fair, I'll put the motion myself. Strike 'regulation stature'. Wamba has to rule it admissible. She'll want it in writing. She wants everything in writing.", "to": "" }
	n["g_bo_led_no"] = { "who": "bolo", "t": "...It's very old, though. And very small writing. A Marshal doesn't overturn Marshal Gubb between breakfast and the parade. I'd want to think. I'd want to be surer of what I'm Marshal OF.", "to": "" }
	n["g_bo_done"] = { "branch": [["gala==lost", "g_bo_d_lost"], ["gala==lease", "g_bo_d_lost"], ["", "g_bo_d_ok"]] }
	n["g_bo_d_lost"] = { "who": "bolo", "t": "Fair and square. I keep saying it. It used to sound better.", "to": "" }
	n["g_bo_d_ok"] = { "who": "bolo", "t": "BEST FAIR IN NINE HUNDRED YEARS! I said so through the horn! A Nim was working the valve. I said thank you. Through the horn! It echoed!", "to": "" }


	n["eg_wamba"] = { "branch": [["gala", "g_wa_done"], ["g_met_wamba", "g_wa_hub"], ["", "g_wa_1"]] }
	n["g_wa_1"] = { "who": "wamba", "set": ["g_met_wamba", "j:g_p_wamba", "j:g_r_fairlaw"], "t": [
		"Head Judge Wamba. State your name, your world and your standing. No. Don't. I have it. 'Ambassador; Earth; Champion (pending).' Sit. Not there. That chair is evidence.",
		"This is the Rulebook. Eleven thousand rules. I have read each one aloud. They are the same for everyone. I am told that is not the same as fair. Nobody has told me which rule says so."], "to": "g_wa_hub" }
	n["g_wa_hub"] = { "who": "wamba", "t": "Cite your question.", "ch": [
		{ "t": "The Great Pot. Must both sides use the same counter?", "if": "!g_rule_station", "to": "g_wa_station" },
		{ "t": "The Canyon Run. What is a 'regulation skiff'?", "if": "!g_rule_skiff", "to": "g_wa_skiff" },
		{ "t": "Tumble. Where must a player sit?", "if": "!g_rule_cushion", "to": "g_wa_cushion" },
		{ "t": "Why must a champion be 'of regulation stature'?", "if": "!g_rule_gubb", "to": "g_wa_gubb" },
		{ "t": "The First Ledger. Read the bottom margin.", "if": "g_ledger & !g_wamba_ok", "to": "g_wa_ledger" },
		{ "t": "No further questions.", "to": "" }] }
	n["g_wa_station"] = { "who": "wamba", "set": ["g_rule_station", "g_rules+1"], "t": "Rule 212. 'Each contestant shall cook at a station.' Sub-rule: 'A contestant may furnish their own.' Nobody has, in four centuries. The station provided is a pace and a half high. It is the same height for everyone.", "to": "g_wa_hub" }
	n["g_wa_skiff"] = { "who": "wamba", "set": ["g_rule_skiff", "g_rules+1"], "t": "Rule 3,340. 'A skiff shall be no longer than nine paces, stem to stern.' ...No. There is no minimum. I have checked. I checked again while you were blinking. Nobody ever thought to want a smaller one.", "to": "g_wa_hub" }
	n["g_wa_cushion"] = { "who": "wamba", "set": ["g_rule_cushion", "g_rules+1"], "t": "Rule 88. 'Each player shall be seated upon the cushion provided.' Provided by the Grand Marshal. The rule does not describe the cushion. I have always assumed a cushion. I see now that I assumed.", "to": "g_wa_hub" }
	n["g_wa_gubb"] = { "who": "wamba", "set": ["g_rule_gubb", "g_rules+1", "j:g_r_gubb", "m:g_m_ledger"], "t": [
		"The Amendment of Marshal Gubb, three hundred and six years ago. 'A party may be represented only by a champion of regulation stature: no less than one and a half paces.' Reason given: 'for the dignity of the Fair.'",
		"Before that? I couldn't say. The First Ledger is on the far shelf, to your left. Nobody consults it. It predates the index."], "to": "g_wa_hub" }
	n["g_wa_ledger"] = { "who": "sys", "set": ["g_wamba_ok"], "t": "Wamba lowers her spectacles onto the eyes on top of her head and reads the bottom margin of the First Ledger. It takes seven minutes. She does not blink. You are fairly sure she can't.", "to": "g_wa_led2" }
	n["g_wa_led2"] = { "who": "wamba", "t": [
		"Forty signatures, by paw. Witnessed. Sealed. Dated the first day of the first Fair. This is admissible. It is the most admissible thing I have ever held.",
		"I cannot move a motion; I am the judge. But if the Grand Marshal puts one, from the floor, in session, I will rule on it. I have already written the ruling. I wrote it while I was reading."], "to": "" }
	n["g_wa_done"] = { "who": "wamba", "t": "It is minuted. All of it. I have had to start a second book.", "to": "" }
	n["eg_ledger"] = { "branch": [["g_ledger", "g_led_again"], ["g_rule_gubb", "g_led_1"], ["", "g_led_0"]] }
	n["g_led_0"] = { "who": "sys", "t": "Shelves of rule scrolls, and at the end one enormous book under a dust cloth. The cloth has the dust of several Marshals on it.", "to": "" }
	n["g_led_1"] = { "who": "sys", "set": ["g_ledger", "j:g_r_ledger", "md:g_m_ledger"], "t": [
		"The First Ledger: the charter of the first Fair, nine hundred years old. A page of huge, proud Jubb signatures, each with four flourishes, one per hand.",
		"The signatures stop a hand's width above the bottom of the page. Everybody stops reading there. Below, in a neat row, in faded ink: forty tiny pawprints. Each has a name beside it, in letters the size of sand grains."], "to": "g_led_2" }
	n["g_led_2"] = { "who": "quill", "t": "They signed the charter. The Nim didn't join the Fair, Ambassador. They founded it. And then, over nine hundred years, the lectern got taller.", "to": "" }
	n["g_led_again"] = { "who": "sys", "t": "Forty pawprints along the bottom of the first page. Still there. They have been very patient.", "to": "" }
	n["eg_chart"] = { "who": "sys", "t": "A wall chart of the Claim Match: four contests, four pairs of ribbons waiting. Under DEFENDANT somebody has pencilled, very low down, at about knee height: 'us'.", "to": "" }
	n["eg_scales"] = { "who": "sys", "t": "Brass scales. One pan holds a rule scroll. The other holds a slightly heavier rule scroll. Wamba has labelled the difference 'precedent'.", "to": "" }


	n["eg_tik"] = { "branch": [["gala", "g_ti_done"], ["g_met_tik", "g_ti_hub"], ["", "g_ti_1"]] }
	n["g_ti_1"] = { "who": "sys", "t": "You come in on your knees. The hall is round, cool, and lit by jars. Forty Nim on small benches stop talking and look up. And then further up.", "to": "g_ti_2" }
	n["g_ti_2"] = { "who": "tik", "set": ["g_met_tik", "j:g_p_tik", "j:g_sp_nim", "j:g_r_claim", "md:g_m_arrive", "m:g_m_prepare"], "t": [
		"You are very tall. Good. I am Tik, Speaker of this burrow. We wrote 'send someone tall'. The young ones wanted to write more. I said: the tall do not read long letters from the short.",
		"A Varr trader has entered a claim on our canyon. By fair-law a claim is settled by a match. By fair-law we may not play it. The counter is too high. The skiff is too big. The table is too tall.",
		"And a champion must be 'of regulation stature'. A pace and a half. So. You."], "ch": [
		{ "t": "I'll be your champion.", "set": ["g_stance=champ"], "to": "g_ti_champ" },
		{ "t": "I will. But you shouldn't need me.", "set": ["g_stance=own"], "to": "g_ti_own" }] }
	n["g_ti_champ"] = { "who": "tik", "t": "Thank you. Win three of the four. A tie goes to the claimant; of course it does. Ask me for whatever you need.", "to": "" }
	n["g_ti_own"] = { "who": "tik", "t": "No. We shouldn't. I have been saying so for ninety years, from about this height. If you can make them hear it from up there, do. But win first. Three of four. A tie goes to the claimant.", "to": "" }
	n["g_ti_hub"] = { "who": "tik", "t": "Ask, tall one.", "ch": [
		{ "t": "Why does Vesh want a canyon wall?", "if": "!g_ti_why", "set": ["g_ti_why"], "to": "g_ti_why" },
		{ "t": "Tell me about Tumble.", "if": "!g_tip_seen", "to": "g_ti_tumble" },
		{ "t": "Play me at Tumble.", "if": "g_tip_seen", "to": "!mini:tumblep>g_ti_after" },
		{ "t": "Factor Vesh offers a lease. Ninety-nine years.", "if": "g_lease_offer & !g_lease_no", "to": "g_ti_lease" },
		{ "t": "I'll get on.", "to": "" }] }
	n["g_ti_why"] = { "who": "tik", "t": "Under this wall is the only spring in the canyon. We keep the pumps. The Fair drinks because we get up early. Whoever holds the wall holds the water, and whoever holds the water holds the Fair. He says we may stay on. As staff.", "to": "" }
	n["g_ti_tumble"] = { "who": "tik", "set": ["g_tip_seen", "j:g_r_tumble"], "t": "Twenty-one stones. Take one, two or three. Whoever takes the last stone wins. That is the whole game. The Jubb think it is luck. The Varr thinks it is nerve. Play me, and afterwards I'll tell you what it is.", "ch": [
		{ "t": "Set them out.", "to": "!mini:tumblep>g_ti_after" },
		{ "t": "Later.", "to": "" }] }
	n["g_ti_after"] = { "branch": [["mg_tumblep>=1", "g_ti_won"], ["", "g_ti_lost"]] }
	n["g_ti_won"] = { "who": "tik", "set": ["g_tip_tumble"], "t": "You saw it. Leave them a number that fours go into: twenty, sixteen, twelve, eight, four. Then whatever they take, you take what makes four. It is not luck. It is arithmetic, and nobody checks our arithmetic.", "to": "" }
	n["g_ti_lost"] = { "who": "tik", "set": ["g_tip_tumble"], "t": "Everyone loses the first one. Go first and take one. Leave them twenty. Then whatever they take, you take what makes four: sixteen, twelve, eight, four. It is not luck, tall one. It is arithmetic.", "to": "" }
	n["g_ti_lease"] = { "who": "tik", "t": [
		"Ninety-nine years. I am a hundred and four. I know exactly how long ninety-nine years is. It is shorter than a burrow.",
		"But I sent for a champion, and if my champion advises it, I will sign. That is what a champion is for. Do you advise it?"], "ch": [
		{ "t": "Sign. A lease is better than a loss.", "last": true, "to": "g_lease_end" },
		{ "t": "No. Don't sign.", "set": ["g_lease_no"], "to": "g_ti_nolease" }] }
	n["g_ti_nolease"] = { "who": "tik", "t": "Good. Then we play.", "to": "" }
	n["g_lease_end"] = { "who": "tik", "set": ["gala=lease"], "t": "Then I will sign. At the bottom of the page, low down. There is always room there.", "to": "!end:gala" }
	n["g_ti_done"] = { "branch": [["gala==lost", "g_ti_d_lost"], ["gala==lease", "g_ti_d_lease"], ["g_stance==own", "g_ti_d_own"], ["", "g_ti_d_ok"]] }
	n["g_ti_d_lost"] = { "who": "tik", "t": "We are still here. They are the same doors. Only the name over them has changed. We have outlasted names before.", "to": "" }
	n["g_ti_d_lease"] = { "who": "tik", "t": "Ninety-nine years. I have started the tally. Somebody will finish it.", "to": "" }
	n["g_ti_d_own"] = { "who": "tik", "t": "Sit, tall one. Mind the ceiling. No, too late. ...You told me that we shouldn't need you. I have had it painted over the door. On the inside, where the tall can read it once they've got down low enough.", "to": "" }
	n["g_ti_d_ok"] = { "who": "tik", "t": "Sit, tall one. Mind the ceiling. No, too late. You've earned the bruise.", "to": "" }
	n["eg_tally"] = { "who": "sys", "t": "Under the jars, all along the wall, there are tally marks: thirty strokes, one for each Fair the burrow has run. Thirty Fairs; nine hundred years. The first stroke is cut deeper than the others, the way you would sign something.", "to": "" }
	n["eg_jars"] = { "who": "sys", "t": "Glow-jars in the wall niches: amber, teal, rose. The Nim breed the glow themselves. Every lantern over the fairground is one of these, with a bigger shade and nobody's name on it.", "to": "" }
	n["eg_nim_1"] = { "who": "nim", "t": "We rehearsed 'welcome' at your height. Did it carry? We stood on each other.", "to": "" }
	n["eg_nim_2"] = { "who": "nim2", "t": "I run the east lanterns, the queue ropes and the big top's left guy-line. During the parade I also carry a banner. It's a full day.", "to": "" }
	n["eg_nim_3"] = { "who": "nim", "t": "The Varr measured our front door. He was very polite about it. He wrote down 'storage'.", "to": "" }
	n["eg_doorb"] = { "who": "sys", "t": "A round door forty centimetres high, with a porch, a boot-scraper and a glow-jar. You could pay a visit. In instalments.", "to": "" }
	n["eg_boundary"] = { "who": "sys", "t": "An old boundary stone, carved by small careful hands. Beside it, a new surveyor's flag in Meridian colours. The flag is taller than the stone. That seems to be the idea.", "to": "" }
	n["eg_ladder"] = { "who": "sys", "t": "A ladder up the canyon wall, the rungs a hand's width apart. Above it, hundreds of small lit doorways. You had taken the wall for a wall.", "to": "" }


	n["eg_fenn"] = { "branch": [["gala", "g_fe_done"], ["g_met_fenn", "g_fe_hub"], ["", "g_fe_1"]] }
	n["g_fe_1"] = { "who": "fenn", "set": ["g_met_fenn", "j:g_p_fenn"], "t": [
		"Oh! You're the tall one! Fenn. Engineer. I do the Fair's pumps, the horn valves, and anything that goes 'ping'. Don't lean on that. Or that. That one's fine. No, it isn't.",
		"I built a skiff. A third the size. On paper she's faster than anything in the garage. I can't enter her. 'Regulation skiff.' I have never found out what the regulation IS. I can't reach the Rulebook."], "to": "g_fe_hub" }
	n["g_fe_hub"] = { "who": "fenn", "t": "What do you need? I've got a wrench.", "ch": [
		{ "t": "There's no minimum size. Only a maximum. Rule 3,340.", "if": "g_rule_skiff & !g_fenn_need", "to": "g_fe_skiff" },
		{ "t": "Tully sent you a sail-pin.", "if": "g_pin & !g_skiff_ready", "to": "g_fe_pin" },
		{ "t": "A cook may bring their own station. Build one for Bix.", "if": "g_rule_station & g_bix & !g_station", "to": "g_fe_station" },
		{ "t": "What do you make of Factor Vesh?", "if": "!g_fe_vesh", "set": ["g_fe_vesh"], "to": "g_fe_vesh" },
		{ "t": "Carry on.", "to": "" }] }
	n["g_fe_skiff"] = { "who": "fenn", "set": ["g_fenn_need"], "t": [
		"No MINIMUM? Nine hundred years, and nobody... She's legal. She's LEGAL.",
		"She's also missing a sail-pin. A regulation pin is as long as I am; I can't forge one. The garage has spares. But Tully's racing for the other side. She wouldn't. Would she?"], "to": "" }
	n["g_fe_pin"] = { "who": "fenn", "set": ["g_skiff_ready"], "t": "She GAVE you one? A racer gave the other side a pin? ...Right. Twenty minutes. Then I'm on the start line in a skiff the size of a tea-tray, against the champion of the canyon. I feel sick. I feel WONDERFUL.", "to": "" }
	n["g_fe_station"] = { "who": "fenn", "set": ["g_station"], "t": "A cooking station at Nim height. With a step, and a pot she can see into. Ambassador, that drawing has been in my bottom drawer for six years. I just never had a rule to put under it.", "to": "" }
	n["g_fe_vesh"] = { "who": "fenn", "t": "He came and looked at my pumps. Asked good questions. Wrote the answers down. That's the thing: he isn't stupid and he isn't rude. He read the Rulebook, and we couldn't reach it.", "to": "" }
	n["g_fe_done"] = { "branch": [["g_c2==nim", "g_fe_d_won"], ["", "g_fe_d_ok"]] }
	n["g_fe_d_won"] = { "who": "fenn", "t": "I've had three orders for small skiffs. From Jubb! For their children! I'm going to need a bigger workshop. Slightly bigger.", "to": "" }
	n["g_fe_d_ok"] = { "who": "fenn", "t": "Pumps are fine. Valves are fine. She's still in the corner. Next Fair, maybe. I'll be old. She'll be faster.", "to": "" }
	n["eg_lskiff"] = { "who": "sys", "t": "A sand-skiff at one-third size, ribs showing, built with the care of someone who never expected to be allowed to use it.", "to": "" }
	n["eg_blueprint"] = { "who": "sys", "t": "Blueprints: the Fair's pump system, the horn valves, the big top's rigging. Each is signed 'F.' in the corner. Each has been stamped by the Fair office: 'MISC.'", "to": "" }
	n["eg_kettle"] = { "who": "sys", "t": "A kettle about the size of an egg. Three cups, one a little bigger than the others: thumb-sized. For guests.", "to": "" }


	n["eg_bix"] = { "branch": [["gala", "g_bx_done"], ["g_bix", "g_bx_hub"], ["", "g_bx_1"]] }
	n["g_bx_1"] = { "who": "bix", "set": ["g_bix", "j:g_p_bix"], "t": [
		"Mind your feet! Sorry. Tray. I'm Bix. I carry for Chef Odo. Thirty bowls a trip. I can't see over it, so I count steps.",
		"His prize stew? Canyon-root, nine hours, salt at the very end. It's my grandmother's. He knows it is. He cries every time he wins with it. Then he wins with it again."], "to": "g_bx_hub" }
	n["g_bx_hub"] = { "who": "bix", "t": "Yes? I've a tray going cold.", "ch": [
		{ "t": "How would you beat him?", "if": "!g_tip_cook", "to": "g_bx_tip" },
		{ "t": "Would you cook against him yourself?", "if": "!g_bx_asked", "set": ["g_bx_asked"], "to": "g_bx_ask" },
		{ "t": "Carry on.", "to": "" }] }
	n["g_bx_tip"] = { "who": "bix", "set": ["g_tip_cook"], "t": "Don't rush the sear, and salt LAST. He salts early when he's nervous, and he's always nervous. And taste it! He never tastes. He just weeps and hopes.", "to": "" }
	n["g_bx_ask"] = { "branch": [["g_station", "g_bx_yes"], ["", "g_bx_if"]] }
	n["g_bx_if"] = { "who": "bix", "t": "Me? At that counter? I'd need a rope to find the pot. Give me a counter I can see over and I'll cook that weeping toad under the table. Kindly. I like him.", "to": "" }
	n["g_bx_yes"] = { "who": "bix", "t": "Fenn's built WHAT? With a step? ...Then yes. Nine hours. I started the roots this morning. Out of habit. I always start them. Somebody else always finishes.", "to": "" }
	n["g_bx_done"] = { "branch": [["g_c1==nim", "g_bx_d_won"], ["", "g_bx_d_ok"]] }
	n["g_bx_d_won"] = { "who": "bix", "t": "Thirty bowls a trip. Same as ever. But now when I put them down, they say 'thank you, Chef.' I keep looking behind me.", "to": "" }
	n["g_bx_d_ok"] = { "who": "bix", "t": "Mind your feet! Thirty bowls. Same as ever.", "to": "" }
	n["eg_odo"] = { "branch": [["gala", "g_od_done"], ["g_met_odo", "g_od_hub"], ["", "g_od_1"]] }
	n["g_od_1"] = { "who": "odo", "set": ["g_met_odo", "j:g_p_odo"], "t": [
		"Odo. Champion of the Great Pot, three Fairs running. Forgive me. I'm not crying. It's the onions. There are no onions. It's the occasion.",
		"The Factor has entered me as his cook. A champion cooks for whoever enters him; that's the rule. So I cook against the burrow. Against Bix's people. With... never mind what with."], "to": "g_od_hub" }
	n["g_od_hub"] = { "who": "odo", "t": "Was there something? I'm about to be moved by a turnip.", "ch": [
		{ "t": "With their recipe.", "if": "g_bix & !g_odo", "to": "g_od_recipe" },
		{ "t": "Why take the job?", "if": "!g_od_why", "set": ["g_od_why"], "to": "g_od_why" },
		{ "t": "Good luck, Chef.", "to": "" }] }
	n["g_od_recipe"] = { "who": "odo", "set": ["g_odo"], "t": [
		"Yes. Nine hours, salt at the end. Her grandmother's. Three ribbons, and I never once said whose it was.",
		"I shall cook honestly. I always do. But I'll tell you now: I can't see a pot when I'm crying, and I intend to cry. That isn't throwing it. It's only true."], "to": "" }
	n["g_od_why"] = { "who": "odo", "t": "Nobody refuses an entry. It isn't done. If champions chose their own sides, the rich would have all the champions. ...Oh. Oh dear. I've just heard that.", "to": "" }
	n["g_od_done"] = { "who": "odo", "t": "I've put her grandmother's name on the menu. In letters my size. It's a start. I cried on the paint.", "to": "" }
	n["eg_pantry"] = { "who": "sys", "t": "A pantry wall of Gala's vegetables: things that glow, things that curl, one that appears to be watching. Every basket has a small neat label, at ankle height.", "to": "" }
	n["eg_gribbons"] = { "who": "sys", "t": "The judging table: three stools, three rosettes. The stools are bolted down at Jubb height. There is no fourth stool, and no short one.", "to": "" }


	n["eg_tully"] = { "branch": [["gala", "g_tu_done"], ["g_met_tully", "g_tu_hub"], ["", "g_tu_1"]] }
	n["g_tu_1"] = { "who": "tully", "set": ["g_met_tully", "j:g_p_tully"], "t": [
		"Tully! Canyon skiff champion. Junior class, senior attitude. You're the tall one who's racing me? Brilliant! I love a race. I'd race my own gran. I have. She won.",
		"The Varr's paying my entry. I don't throw races and I don't fix them. So don't ask, and then I won't have to be rude."], "to": "g_tu_hub" }
	n["g_tu_hub"] = { "who": "tully", "t": "What can I do you for?", "ch": [
		{ "t": "Any advice for a beginner?", "if": "!g_tip_race", "to": "g_tu_tip" },
		{ "t": "A Nim wants to race you. He needs a sail-pin.", "if": "g_fenn_need & !g_pin", "to": "g_tu_pin" },
		{ "t": "See you on the line.", "to": "" }] }
	n["g_tu_tip"] = { "who": "tully", "set": ["g_tip_race"], "t": "Free, because beating a beginner's no fun: don't fight the drift. Brake BEFORE the gate, not in it. And the rocks don't move for anyone. I've asked them.", "to": "" }
	n["g_tu_pin"] = { "who": "tully", "set": ["g_pin"], "t": "A Nim? In what? ...That little thing in the wall is REAL? I thought it was a model! Here. Take two. If I'm going to be beaten by something the size of my lunch, I want it to be a fair beating.", "to": "" }
	n["g_tu_done"] = { "branch": [["g_c2==nim", "g_tu_d_fenn"], ["", "g_tu_d_ok"]] }
	n["g_tu_d_fenn"] = { "who": "tully", "t": "Best race of my life, and I lost it! He went UNDER the rock! I've ordered one. I won't fit in it. I don't care.", "to": "" }
	n["g_tu_d_ok"] = { "who": "tully", "t": "Good Fair! I've got sand in places I didn't know I had places.", "to": "" }
	n["eg_gboard"] = { "who": "sys", "t": "A chalkboard of race times. TULLY, TULLY, TULLY, GRAN, TULLY. In the bottom corner, chalked very small, rubbed out and chalked again: 'F. (not entered)'.", "to": "" }
	n["eg_gskiff"] = { "who": "sys", "t": "A racing skiff on blocks: nine paces of ceramic and striped sail. The pedals are a pace and a half from the seat. You measure that with your eye. Then you measure a Nim.", "to": "" }


	n["eg_vesh"] = { "branch": [["gala", "g_ve_done"], ["g_met_vesh", "g_ve_hub"], ["", "g_ve_1"]] }
	n["g_ve_1"] = { "who": "vesh", "set": ["g_met_vesh", "j:g_p_vesh", "j:sp_varr"], "t": [
		"Ambassador. Factor Vesh, Varr Meridian. I had hoped they would send for someone. A match with no opponent is only paperwork.",
		"Let me save you a speech. I broke no rule. I bent none. I read the Rulebook from end to end, which nobody on this world had done in three centuries. The canyon was unregistered. I registered a claim. That is all."], "to": "g_ve_s" }
	n["g_ve_s"] = { "branch": [["met_sael", "g_ve_sael"], ["", "g_ve_hub"]] }
	n["g_ve_sael"] = { "who": "vesh", "t": "Factor Sael wrote to me about you, from Sedge. 'Tiresome. Thorough.' From Sael, that is a reference.", "to": "g_ve_hub" }
	n["g_ve_hub"] = { "who": "vesh", "t": "Something to drink? No. Of course. You're in training.", "ch": [
		{ "t": "The rules are stacked against them.", "if": "!g_ve_rig", "set": ["g_ve_rig"], "to": "g_ve_rig" },
		{ "t": "What do you want with a canyon wall?", "if": "!g_ve_why", "set": ["g_ve_why"], "to": "g_ve_why" },
		{ "t": "Is there a settlement, short of a match?", "if": "!g_lease_offer", "to": "g_ve_lease" },
		{ "t": "Until the match, Factor.", "to": "" }] }
	n["g_ve_rig"] = { "who": "vesh", "t": "The rules are the same for everyone. I did not make the counter high. It doesn't suit me either; I've hit my crest on every tent pole in this canyon. I merely noticed which way the floor tilts, and stood at the bottom.", "to": "" }
	n["g_ve_why"] = { "who": "vesh", "t": "The spring. Water for sixty thousand once in thirty years, and for a caravan route every year between. The Nim may stay. I would be a fool to evict the only people who know where the valves are.", "to": "" }
	n["g_ve_lease"] = { "who": "vesh", "set": ["g_lease_offer"], "t": "There is. I am not greedy. A lease: ninety-nine years. They keep their doors and their wages. The Meridian holds the title and the spring. No match, no risk. Put it to the Speaker. I would take her paw on it.", "to": "" }
	n["g_ve_done"] = { "branch": [["gala==lost", "g_ve_d_lost"], ["gala==lease", "g_ve_d_lease"], ["gala==rules", "g_ve_d_rules"], ["", "g_ve_d_ok"]] }
	n["g_ve_d_lost"] = { "who": "vesh", "t": "They will be treated correctly, Ambassador. I am a trader, not a villain. Villains are bad for business.", "to": "" }
	n["g_ve_d_lease"] = { "who": "vesh", "t": "Ninety-nine years. A pleasure. It usually is, with people who read what they sign.", "to": "" }
	n["g_ve_d_rules"] = { "who": "vesh", "t": "I lost to a rule I hadn't read: the first one. I started at Rule 2. Everybody does. I shall not make that mistake again.", "to": "" }
	n["g_ve_d_ok"] = { "who": "vesh", "t": "Beaten, fairly. The Meridian will enter again in thirty years. I do hope you'll be available, Ambassador. They will need someone tall.", "to": "" }
	n["eg_vmap"] = { "who": "sys", "t": "A map table: the canyon cut into coloured plots, a brass marker on each. The plot on the Nim wall is labelled, in a fine hand: 'Asset 7 (inhabited)'.", "to": "" }
	n["eg_vchest"] = { "who": "sys", "t": "A locked chest in Meridian blue. A tag on the handle: 'Rulebook, Gala. Complete. Annotated.' He really did read all of it.", "to": "" }
	n["eg_vshelf"] = { "who": "sys", "t": "On the shelf, between the ledgers: small clay domes, Nim-made, bought at the Fair. He has arranged them with some care. He likes them. That is somehow worse.", "to": "" }


	n["eg_dot"] = { "branch": [["gala", "g_do_done"], ["g_dot", "g_do_again"], ["", "g_do_1"]] }
	n["g_do_1"] = { "who": "nimkid", "t": "Excuse me. Tall person. I have a ticket for the ring-toss. I've had it since this morning. The window is up there.", "ch": [
		{ "t": "Lift her up to the window.", "set": ["g_dot=lift"], "to": "g_do_lift" },
		{ "t": "Knock, and ask the booth-keeper to come round.", "set": ["g_dot=round"], "to": "g_do_round" }] }
	n["g_do_lift"] = { "who": "nimkid", "t": "Oh! It's HIGH. Hello! One ring-toss, please! ...Thank you for the lift. I'll still be this size tomorrow, though. Will you be here tomorrow?", "to": "" }
	n["g_do_round"] = { "who": "sys", "t": "The Jubb in the booth leans out, looks down, looks further down, and comes round the side, mortified. He stamps the ticket crouching. Then he stands for some time looking at his own window as if he had never seen it.", "to": "" }
	n["g_do_again"] = { "who": "nimkid", "t": "The rings are as big as I am. I'm going to jump THROUGH one. That should count double.", "to": "" }
	n["g_do_done"] = { "who": "nimkid", "t": "I got a rosette! It says PARTICIPANT. I'm wearing it as a hat.", "to": "" }
	n["eg_jubb_1"] = { "who": "jubb", "t": "Have you tried the fried things? I've had nine. I'm in training for the Eating. It's tomorrow. Also today. It's ongoing.", "to": "" }
	n["eg_jubb_2"] = { "who": "jubb2", "t": "Lovely people, the Nim. Hard workers. Never enter anything, though! No competitive spirit. Shame.", "to": "" }
	n["eg_jubb_3"] = { "who": "jubb", "t": "Tumble? All luck. I have lost four hundred games to the Nim who sweeps this tent. Unluckiest Jubb alive.", "to": "" }
	n["eg_jubb_4"] = { "who": "jubb2", "t": "I've a seat in row ninety for the Claim Match! You can't see the ring from there. You can't see the tent from there. Wonderful atmosphere, though.", "to": "" }
	n["eg_stall_fried"] = { "who": "sys", "t": "Fried things on sticks. The sign promises thirteen kinds. The counter is level with your chin. A small stepladder leans against the side of the stall, unofficially.", "to": "" }
	n["eg_stall_ribbon"] = { "who": "sys", "t": "Rosettes for everything: BEST IN SHOW, MOST IMPROVED, LOUDEST, PARTICIPANT. There is a whole tray of PARTICIPANT. It is the only tray kept at the bottom.", "to": "" }
	n["eg_stall_ring"] = { "who": "sys", "t": "Ring-toss. Four rings a go, one per arm. You have a two-arm handicap and nobody has thought to adjust for it. You notice how that feels.", "to": "" }
	n["eg_stall_fortune"] = { "who": "sys", "t": "A fortune-teller's booth. The sign shows a hand with a great many fingers. A slip in the dish reads: 'You will be asked to win something that is not yours.'", "to": "" }
	n["eg_pot"] = { "who": "sys", "t": "A cooking pot you could bathe in. A Nim on a rope is stirring it from above with an oar, whistling.", "to": "" }
	n["eg_prize"] = { "who": "sys", "t": "The prize table: trophies, rosettes, and the Claim Cup, which goes to whoever takes the canyon. It is engraved with nine hundred years of winners. None of the names is short.", "to": "" }
	n["eg_horn"] = { "who": "sys", "t": "A brass announcement horn the size of a cart. At its base there is a hatch about forty centimetres high, marked: 'VALVES. STAFF.'", "to": "" }
	n["eg_start"] = { "who": "sys", "t": "The starting gate of the Canyon Run: a starter's tower, an arch of flags, and on the sand a start line, a finish line, and a great many skid marks that end at rocks.", "to": "" }
	n["eg_gong"] = { "who": "sys", "t": "The judges' box: three seats, three rosettes, one gong. The bar where speakers stand is a rail a pace and a half off the floor. It is worn smooth at Jubb elbow height and nowhere else.", "to": "" }
	n["eg_board"] = { "who": "sys", "t": "Tumble: a six-sided board and twenty-one stones, on a table a pace high. Four cushions round it. A fifth, much smaller, has been pushed out of sight under the games rack.", "to": "" }
	n["eg_rack"] = { "who": "sys", "t": "A rack of other games: stacking rings, counting frames, a puzzle ball. Each has a maker's mark underneath. A tiny pawprint.", "to": "" }


	n["g_gate"] = { "who": "quill", "t": "Once the gong goes, Ambassador, the match runs to its end. If there is a rule you haven't read, a pin you haven't fetched or a toad you haven't spoken to, now is the time.", "ch": [
		{ "t": "Sound the gong.", "to": "g_ma_1" },
		{ "t": "Not yet.", "to": "" }] }
	n["g_ma_1"] = { "who": "sys", "bg": "opening_parade", "set": ["g_in_match", "md:g_m_prepare"], "t": [
		"The parade goes twice round the ring. Brass horns, four-armed drummers, Bolo out in front. And the banners, moving along at knee height, apparently by themselves, until you look down.",
		"Sixty thousand in the stands. Factor Vesh bows to you from across the ring, exactly as low as the rules require."], "to": "g_ma_2" }
	n["g_ma_2"] = { "who": "bolo", "t": "THE CLAIM MATCH! Vesh of the Meridian against the Burrow of Nim Canyon! Best of four! FIRST: the Great Pot! For the claimant: ODO, three times champion! And for the burrow...", "ch": [
		{ "t": "Bix cooks. At her own station. Rule 212.", "if": "g_station", "to": "g_c1_bix" },
		{ "t": "I'll cook.", "to": "!mini:cook>g_c1_after" },
		{ "t": "I'll cook, and trust to luck.", "to": "g_c1_luck" }] }
	n["g_c1_bix"] = { "who": "sys", "set": ["g_w+1", "g_own+1", "g_c1=nim"], "t": [
		"Fenn's station is wheeled in: knee-high, with a step and a pot Bix can see into. The crowd laughs. Then the smell reaches the front row, and the laughing stops, row by row, all the way to the top.",
		"Wamba tastes both. She tastes Bix's twice, 'for the record'. Odo tastes Bix's and has to be helped to a stool."], "to": "g_c1_bix2" }
	n["g_c1_bix2"] = { "who": "odo", "t": "That's it. That is how it's meant to taste. I've been making a copy of that for sixty years. Give her the ribbon. Give her mine as well.", "to": "g_r2" }
	n["g_c1_after"] = { "branch": [["mg_cook>=4", "g_c1_win"], ["g_tip_cook & mg_cook>=3", "g_c1_win"], ["g_odo & mg_cook>=3", "g_c1_win"], ["", "g_c1_lose"]] }
	n["g_c1_luck"] = { "branch": [["g_tip_cook", "g_c1_win"], ["g_odo", "g_c1_win"], ["", "g_c1_lose"]] }
	n["g_c1_win"] = { "who": "sys", "bg": "the_cook_off", "set": ["g_w+1", "g_c1=you"], "t": "Your stew is brown, hot, and salted last. Odo's is magnificent and, by his own tearful admission, 'a bit damp'. Wamba consults Rule 219, on dampness. The ribbon is yours.", "to": "g_r2" }
	n["g_c1_lose"] = { "who": "sys", "bg": "the_cook_off", "set": ["g_c1=lost"], "t": "Your stew is edible. Wamba writes down 'edible'. Odo's is the best thing sixty thousand people have smelled all year. He accepts the ribbon weeping, and apologises to you, and then to the pot.", "to": "g_r2" }
	n["g_r2"] = { "who": "bolo", "t": "SECOND: the Canyon Run! Three gates, fastest through! For the claimant: TULLY! And for the burrow...", "ch": [
		{ "t": "Fenn races. There's no minimum. Rule 3,340.", "if": "g_skiff_ready", "to": "g_c2_fenn" },
		{ "t": "I'll race.", "to": "!mini:skiff>g_c2_after" },
		{ "t": "I'll race, and trust to luck.", "to": "g_c2_luck" }] }
	n["g_c2_fenn"] = { "who": "sys", "bg": "the_race", "set": ["g_w+1", "g_own+1", "g_c2=nim"], "t": [
		"Fenn's skiff is carried to the line by two Nim, one at each end. The crowd roars. Tully salutes it. Then the flag drops and the thing simply leaves: under the first rock, not round it.",
		"It weighs nothing. The canyon wind picks it up like a leaf with opinions. Fenn crosses the line four lengths ahead, Tully's lengths, screaming with joy the whole way."], "to": "g_c2_fenn2" }
	n["g_c2_fenn2"] = { "who": "tully", "t": "UNDER the rock! He went UNDER it! I want one. I want one of those! Rematch! Not for the canyon. Just because!", "to": "g_r3" }
	n["g_c2_after"] = { "branch": [["mg_skiff>=25", "g_c2_win"], ["g_tip_race & mg_skiff>=10", "g_c2_win"], ["", "g_c2_lose"]] }
	n["g_c2_luck"] = { "branch": [["g_tip_race", "g_c2_win"], ["", "g_c2_lose"]] }
	n["g_c2_win"] = { "who": "sys", "bg": "the_race", "set": ["g_w+1", "g_c2=you"], "t": "You brake before the gates, not in them. Tully takes the last one too hot, kisses a rock that does not move for anyone, and comes in a length behind, laughing so hard she can barely steer.", "to": "g_r3" }
	n["g_c2_lose"] = { "who": "sys", "bg": "the_race", "set": ["g_c2=lost"], "t": "You finish. Wamba notes that you finish. Tully finished some time ago and has had a drink. She comes over and shakes your hand with all four of hers, which takes a while.", "to": "g_r3" }
	n["g_r3"] = { "who": "bolo", "t": "THIRD: Tumble! Twenty-one stones! For the claimant: Factor VESH, in person! And for the burrow...", "ch": [
		{ "t": "Speaker Tik plays. On the cushion provided.", "if": "g_cushion", "to": "g_c3_tik" },
		{ "t": "I'll play.", "to": "!mini:tumble>g_c3_after" },
		{ "t": "I'll play, and trust to luck.", "to": "g_c3_luck" }] }
	n["g_c3_tik"] = { "who": "sys", "bg": "the_board", "set": ["g_w+1", "g_own+1", "g_c3=nim"], "t": [
		"The Grand Marshal's Ceremonial Cushion is nine cushions high and has a ladder. Tik climbs it without hurrying, and looks at Vesh across the board. Eye to eye. It is the first time anyone has seen that.",
		"Vesh plays quickly and well. Tik takes one stone. After that, whatever he takes, she takes what makes four. Around the twelfth stone he sees it. He plays it out anyway. You'll give him that."], "to": "g_c3_tik2" }
	n["g_c3_tik2"] = { "who": "vesh", "t": "Fours. It was fours the whole time. I was told she could not reach the board. Nobody told me what would happen if she could.", "to": "g_r4" }
	n["g_c3_after"] = { "branch": [["mg_tumble>=1", "g_c3_win"], ["", "g_c3_lose"]] }
	n["g_c3_luck"] = { "branch": [["g_tip_tumble", "g_c3_win"], ["", "g_c3_lose"]] }
	n["g_c3_win"] = { "who": "sys", "bg": "the_board", "set": ["g_w+1", "g_c3=you"], "t": "You take one stone and leave him twenty. After that it isn't a game. It's a subtraction. Vesh sees it at twelve. In the front row, at knee height, forty Nim are counting along under their breath.", "to": "g_r4" }
	n["g_c3_lose"] = { "who": "sys", "bg": "the_board", "set": ["g_c3=lost"], "t": "Vesh leaves you four stones and sits back. Whatever you take, he takes the rest. He isn't unkind about it. From knee height comes a small, polite, collective sigh.", "to": "g_r4" }
	n["g_r4"] = { "who": "bolo", "t": "LAST: the Speaking! The motion: 'That the canyon wall is unregistered ground, and may be claimed.' For the motion: Factor VESH! And against...", "ch": [
		{ "t": "I lay the First Ledger on the bar.", "if": "g_ledger", "to": "g_c4_ledger" },
		{ "t": "I'll speak.", "to": "!mini:gdebate>g_c4_after" },
		{ "t": "I'll speak, and trust to luck.", "to": "g_c4_luck" }] }
	n["g_c4_ledger"] = { "branch": [["g_wamba_ok & g_bolo_motion", "g_rules_1"], ["", "g_c4_part"]] }
	n["g_c4_part"] = { "who": "sys", "set": ["g_w+1", "g_c4=you"], "t": "You lay the First Ledger on the bar and read out forty names from the bottom of the page. The tent goes very quiet. Vesh, for once, has nothing prepared.", "to": "g_c4_part2" }
	n["g_c4_part2"] = { "who": "wamba", "t": "Admitted, as argument. It cannot change the law; nobody with standing has moved that it should. But on this motion, on this evidence, the point is the burrow's.", "to": "g_tally" }
	n["g_c4_after"] = { "branch": [["mg_gdebate>=5", "g_c4_win"], ["g_rules>=3 & mg_gdebate>=3", "g_c4_win"], ["", "g_c4_lose"]] }
	n["g_c4_luck"] = { "branch": [["g_rules>=3", "g_c4_win"], ["", "g_c4_lose"]] }
	n["g_c4_win"] = { "who": "sys", "set": ["g_w+1", "g_c4=you"], "t": "You don't raise your voice. You ask who strung the lanterns he is standing under. By the third question the stands are answering for him. Wamba strikes the gong once. The point is the burrow's.", "to": "g_tally" }
	n["g_c4_lose"] = { "who": "sys", "set": ["g_c4=lost"], "t": "Vesh is very good. Every rule he cites is real, and every one says what he says it says. You have right on your side. He has the index. Wamba strikes the gong. The point is the claimant's.", "to": "g_tally" }
	n["g_tally"] = { "branch": [["g_w>=3 & g_own>=2", "g_end_own"], ["g_w>=3", "g_end_champ"], ["", "g_end_lost"]] }
	n["g_end_own"] = { "who": "bolo", "set": ["gala=own"], "t": "THREE! The claim FAILS! The canyon stands with the burrow! And, er. The Head Judge informs me that the burrow won those points... in person. Themselves. That has never... Is that allowed?", "to": "g_end_own2" }
	n["g_end_own2"] = { "who": "wamba", "t": "It was never forbidden. I have checked. Nobody had tried.", "to": "!end:gala" }
	n["g_end_champ"] = { "who": "bolo", "set": ["gala=champion"], "t": "THREE! The claim FAILS! The canyon stands with the burrow! By the hand of their champion, the tall and gracious Ambassador of Earth! A ribbon! Several ribbons! Somebody lift the Speaker up so she can see!", "to": "!end:gala" }
	n["g_end_lost"] = { "who": "bolo", "set": ["gala=lost"], "t": "The... the claim stands. The canyon wall passes to the Meridian. Fair and square. Same rules for... Yes. Well. Fair and square.", "to": "g_end_lost2" }
	n["g_end_lost2"] = { "who": "sys", "t": "Nobody cheers. Sixty thousand people who love a result have just been given one, and are looking at their feet. Which is where the Nim are.", "to": "!end:gala" }
	n["g_rules_1"] = { "who": "sys", "t": "You lay the First Ledger on the bar, open at the first page, and say: read to the bottom.", "to": "g_rules_2" }
	n["g_rules_2"] = { "who": "bolo", "t": "POINT OF ORDER! The Grand Marshal moves, from the floor, in session: that the Amendment of Marshal Gubb be STRUCK, the burrow being FOUNDERS of this Fair, by paw, under seal! I'd second it, but I've only the one voice!", "to": "g_rules_3" }
	n["g_rules_3"] = { "who": "wamba", "set": ["gala=rules"], "t": [
		"Ruled admissible. Ruled in order. Ruled carried. A founder's ground cannot be claimed: Rule 1. I have waited my whole career to cite Rule 1.",
		"The claim is void. The match is void. Sit down, everyone. No. Stand up. I don't know. Cheer."], "to": "g_rules_4" }
	n["g_rules_4"] = { "who": "sys", "t": "Speaker Tik is lifted onto the bar. She doesn't look at the crowd. She looks at the page, finds one pawprint among the forty, and sets her own paw down beside it. It fits.", "to": "!end:gala" }
	return n



static func _who(v: String, nim: String) -> String:
	if v == "nim":
		return "won by " + nim
	if v == "you":
		return "won by you"
	if v == "lost":
		return "lost"
	return "not held"

static func ending(s: Dictionary) -> Dictionary:
	var o := str(s.get("gala", "lost"))
	var c: Array = []
	var title := ""
	var scene := "ribbons"
	var good := o == "rules" or o == "own" or o == "champion"
	match o:
		"rules":
			title = "Founders"
			c = [
				["sys", "The Fair's last night. Lanterns, horns, sixty thousand dancing. The ticket booths have new windows, cut at knee height by a Jubb with a saw and a very red face. There is a queue at every one.", scene],
				["sys", "Rule 1 is read aloud at the closing. Then the forty names from the bottom of the page. Then, because Wamba insists on completeness, the name of everyone who has carried a banner since. It takes until dawn. Nobody leaves.", scene],
				["tik", "You did not win us the canyon. You showed them it was never theirs to put up as a prize. That is better. Thirty years from now, nobody will need to be tall.", scene],
			]
		"own":
			title = "In Person"
			var names: Array = []
			if str(s.get("g_c1", "")) == "nim":
				names.append("Bix has a ribbon and is wearing it to carry trays")
			if str(s.get("g_c2", "")) == "nim":
				names.append("Fenn has been carried round the ring on Tully's shoulders so often he has asked to be put down")
			if str(s.get("g_c3", "")) == "nim":
				names.append("Tik has kept the Ceremonial Cushion, 'pending a ruling'")
			c = [
				["sys", "The Fair's last night. Lanterns, horns, sixty thousand dancing. " + ". ".join(names) + ".", scene],
				["sys", "The rule about stature is still in the book. But sixty thousand people watched what happened when somebody found the way round it. Next Fair every one of them will be thirty years older, and will remember.", scene],
				["tik", "You stood beside us, tall one, and not in front. From down here that is easier to see than you would think.", scene],
			]
		"champion":
			title = "Someone Tall"
			c = [
				["sys", "The Fair's last night. You have more rosettes than you can carry. A Nim has been assigned to carry them for you. Nobody asked her.", scene],
				["sys", "The canyon is safe for thirty years. Then the Fair comes round again. The rule about stature will still be in the book, and somebody else will have read it.", "burrow_at_night"],
				["tik", "Thank you, tall one. Truly. We shall write again in thirty years. A shorter letter, this time. We know now that you read them.", "burrow_at_night"],
			]
		"lease":
			title = "Ninety-Nine Years"
			scene = "burrow_at_night"
			c = [
				["sys", "Tik signs at the bottom of the page, low down, where there is room. Vesh signs above. The match is struck from the programme. The crowd is given a pie-eating contest instead, and forgives everybody.", scene],
				["sys", "The doors stay. The wages stay. The spring is the Meridian's. In the burrow hall somebody starts a new tally on the back wall, counting down.", scene],
				["tik", "I would not have signed, alone. But I sent for a champion and I took my champion's advice. That is fair. 'Fair' is a word I have been thinking about.", scene],
			]
		_:
			title = "Fair and Square"
			scene = "burrow_at_night"
			c = [
				["sys", "The Meridian's flag goes up beside the boundary stone. It is taller than the stone. Vesh keeps every Nim on, at fair wages, in writing. He is exact about it.", scene],
				["sys", "At night the canyon wall is still hundreds of small lit doorways, like stars. They are the same doors. There is a number painted over each one now, in Meridian blue.", scene],
				["quill", "Every rule was followed, Ambassador. I have checked them all. I would like that to be more of a comfort than it is.", scene],
			]
	if good and str(s.get("g_dot", "")) == "round":
		c.append(["sys", "The booth by the gate was the first to get a low window. Dot was the first through it. She bought one ring-toss ticket and gave the Jubb her PARTICIPANT rosette. He is still wearing it.", "ribbons"])
	if o == "champion" and str(s.get("g_dot", "")) == "lift":
		c.append(["sys", "On your way to the ship a very small person with a ticket asks whether you'll be here tomorrow, to lift her. You won't.", "gala_arrival"])
	if s.get("g_odo", false) and o != "lost":
		c.append(["sys", "Odo has repainted his menu. 'Canyon-root stew, nine hours. Recipe: Bix's grandmother.' The letters are as tall as Bix.", "the_cook_off"])
	if o == "rules":
		c.append(["vesh", "I do not sulk, Ambassador; it is unprofitable. I arrived with the only complete reading of the Rulebook on this world. Complete but for one rule, as it proved. I'm leaving it behind, as a gift. They will want it. They can reach it now.", "gala_arrival"])
	c.append(["quill", "Course laid in. They gave me a rosette, Ambassador. BEST ROBOT. There was one entrant. I have decided that it still counts.", "space_transit"])
	var lines := []
	lines.append("Gala: " + title)
	if o == "lease":
		lines.append("The Claim Match: never played")
		lines.append("The First Ledger: " + ("read to the bottom" if s.get("g_ledger", false) else "not opened"))
	else:
		lines.append("The Great Pot: " + _who(str(s.get("g_c1", "")), "Bix"))
		lines.append("The Canyon Run: " + _who(str(s.get("g_c2", "")), "Fenn"))
		lines.append("Tumble: " + _who(str(s.get("g_c3", "")), "Speaker Tik"))
		lines.append("The Speaking: " + ("the First Ledger" if o == "rules" else _who(str(s.get("g_c4", "")), "")))
	return { "cards": c, "lines": lines, "head": "GALA", "title": title, "scene": scene }
