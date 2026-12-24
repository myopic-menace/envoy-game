extends RefCounted

const Small = preload("res://story_small.gd")









const PLACES := ["concord", "exchange", "mags"]

static func missions() -> Dictionary:
	return {
		"cs_m": { "steps": ["cs_met_osei"], "done": "concord_done", "w": "concord", "title": "Concord Station", "text": "'Envoy Thessaly of the Varr Meridian requests the pleasure of the Ambassador's company.' Station Chief Osei's office is through the right-hand door of the main corridor. The lift is at the corridor's south end." },
		"mx_m": { "steps": ["mx_met_maris", "mx_irregular"], "done": "exchange_done", "w": "exchange", "title": "The Meridian Exchange", "text": "A printed catalogue, hand-delivered: 'Lot 9. Glass, spiral-cut, dark. Origin: Tessera.' The Auctioneer's office is through the right-hand door of the concourse corridor; the lots are on view through the left." },
		"mr_m": { "steps": ["mr_met_mags", "mr_rescued", "mr_letters"], "done": "mags_done", "w": "mags", "title": "Mags' Rest", "text": "'Tug adrift in the Shoals. Six aboard. We've nobody fit to fetch her. You'll do. MAGS.' Her office is through the right-hand door of the corridor. The mechanic is in the dock, by your ship." },
	}

static func journal() -> Dictionary:
	return {
		"cs_w": { "cat": "Worlds", "world": "Concord Station", "title": "Concord Station", "text": "A Coalition wheel station above a blue-green world: cream panels, gold bands, plants in every corridor. A waystation for couriers, and, lately, neutral ground." },
		"cs_p_thessaly": { "cat": "People", "world": "Varr Meridian", "title": "Envoy Thessaly", "text": "The Meridian's own ambassador: your opposite number. The finest coat you have seen, a calm equal's gaze, and no smile. Has read every report her factors ever filed about you. 'We always pay. We never stay. We have never once told a people what they ought to want. Can your Service say the same?'" },
		"cs_p_osei": { "cat": "People", "world": "Concord Station", "title": "Station Chief Osei", "text": "Amara Osei. Immaculate, unflappable. Gave the Meridian's envoy the best lounge on the station and then, privately, counted the spoons." },
		"cs_p_petrov": { "cat": "People", "world": "Concord Station", "title": "Dock Officer Petrov", "text": "A clipboard, a moustache, and no capacity to be impressed. Requires everything to be declared. Has never been to Ember Dock, whatever the sign says." },
		"cs_p_anouk": { "cat": "People", "world": "Concord Station", "title": "Anouk", "text": "Grows basil in a corridor, and has never set foot on a world. Keeps one empty pot ready, in case anybody ever comes back with a seed." },
		"cs_r_protocol": { "cat": "Records", "world": "Varr Meridian", "title": "Thessaly's protocol", "text": "Unofficial, and unsigned. Wherever one envoy is called, the other is told; no world meets only one of them. The Coalition would lose its head start. So would the Meridian. Neither government would ever agree to it, which is why she asked you and not them." },
		"mx_w": { "cat": "Worlds", "world": "The Meridian Exchange", "title": "The Meridian Exchange", "text": "A Varr station shaped like a star and lit like a jeweller's window. Everything here is for sale and nothing is out of place. The Exchange accepts three instruments: scrip, title, and undertaking." },
		"mx_p_maris": { "cat": "People", "world": "Varr Meridian", "title": "Auctioneer Maris", "text": "Elderly, grey-crested, exquisite manners, a gavel. Has sold moons. Has never before been offered an ambassador's word as currency, and would rather like to be." },
		"mx_p_ilve": { "cat": "People", "world": "Varr Meridian", "title": "Clerk Ilve", "text": "A junior clerk of the Exchange, young, anxious, carrying more ledgers than arms. Reads the consignment papers, which nobody else does." },
		"mx_r_tessera": { "cat": "Records", "world": "The Meridian Exchange", "title": "Tessera", "text": "A world off the lanes: three peaks under a ringed sun. Uninhabited. It was not always. There are terraces there, and waterworks, and gardens in rings, and nobody in any of them. Lot 9 was cut out of the middle of one.", "more": [["tessera_done", "'Uninhabited' was the catalogue's word. Somebody was in."], ["mx_ma_been", "The catalogue has been put right, in ink."]] },
		"mr_w": { "cat": "Worlds", "world": "Mags' Rest", "title": "Mags' Rest", "text": "An independent station: patched hull plates, mismatched modules, solar sails, strings of lights, tomatoes in ration tins. Poor, proud, warm. Not a world, not a colony, and not on anybody's list." },
		"mr_p_mags": { "cat": "People", "world": "Mags' Rest", "title": "Old Mags", "text": "Runs the station. Welding goggles on her forehead, a patchwork coat. Wrote to 'any ship', and got an ambassador.", "more": [["mr_r_list", "Has written to the Outreach Service eleven times. Has eleven replies, all the same."]] },
		"mr_p_flea": { "cat": "People", "world": "Mags' Rest", "title": "Flea", "text": "In charge of the corridor. Sells star charts, genuine, drawn from life, all of them with a treasure on. Carries a toolbox, and is particular about who looks in it." },
		"mr_p_otti": { "cat": "People", "world": "Mags' Rest", "title": "Otti", "text": "Cooks for the Rest. Nothing is for sale: you eat, and tomorrow you fix something. Puts out a bowl for everybody who's away, so that they have to come back." },
		"mr_p_tumm": { "cat": "People", "world": "Mags' Rest", "title": "Tumm", "text": "The station's mechanic: stocky, grey, four-armed, cheerful, of no people you have met and from no world he will name. 'Here's from here. That's the whole point of here.'" },
		"mr_p_wynn": { "cat": "People", "world": "Mags' Rest", "title": "Wynn", "text": "The Rest's best pilot, in a coat with too many pockets. Not flying at present. Came back from her last run with a new reactor coil for the station and something she won't describe." },
		"mr_r_list": { "cat": "Records", "world": "Mags' Rest", "title": "Eleven letters", "text": "Eleven requests to the Outreach Service for a place on the relief list. Eleven replies: 'The Service regrets that it may assist only recognised polities.' Flea keeps the copies. She has learned to read on them." },
	}

static func hint(s: Dictionary) -> String:
	var loc := str(s.get("loc", ""))
	if loc == "concord":
		if not s.get("cs_met_osei", false):
			return "The Station Chief first: the right-hand door of the corridor. One presents oneself. It is that sort of station."
		return "Envoy Thessaly is in the observation lounge. The lift is at the south end of the corridor. I'd go as I am. She will have read what we are."
	if loc == "exchange":
		if not s.get("mx_met_maris", false):
			return "The Auctioneer's office: the right-hand door off the corridor. Before the sale I would also look at the lot itself, through the left-hand door."
		if not s.get("mx_irregular", false):
			return "The Auctioneer told us how the sale works. Nobody has told us where the lot came from. The clerk in the dock is carrying the consignment papers. And a great deal else."
		return "We know what it is, where it's from, and what's wrong with its papers. The Auctioneer will open the sale when you say."
	if loc == "mags":
		if not s.get("mr_met_mags", false):
			return "Mags' office: the right-hand door of the corridor. I'd be quick. Somebody is running out of air."
		if not s.get("mr_rescued", false):
			return "The mechanic is in the dock, beside the Wren. He has the tow rigged. We have the pilot."
		if not s.get("mr_letters", false):
			return "The tug is home. What was in her hold is another matter. Before you decide about it, I'd ask the child in the corridor what she keeps in that toolbox."
		return "Mags is waiting to hear what you intend to do about forty crates with our seal on them."
	return ""

static func nodes() -> Dictionary:
	var n := { }



	n["cs_go"] = { "who": "quill", "t": "Concord Station. Ours; three days. The message is on very good paper. 'Envoy Thessaly of the Varr Meridian requests the pleasure of the Ambassador's company.' She is what you are, Ambassador, for the other side. I've wondered when she'd ask.", "ch": [
		{ "t": "Set the course.", "to": "cs_go2" },
		{ "t": "Let me think.", "to": "" }] }
	n["cs_go2"] = { "who": "sys", "bg": "station_coalition", "set": ["loc=concord", "j:cs_w", "m:cs_m"], "t": [
		"A cream-and-gold wheel, turning above a blue-green world. Couriers coming and going like bees. After the places you have been, it looks almost unbearably tidy.",
		"In the next berth along sits a ship of deep blue and gold, sharp as a pen. It has the best mooring on the station. Somebody has decided to be very polite."], "to": "" }
	n["cs_hatch"] = { "who": "sys", "t": "The boarding hatch. Station air: clean, warm, faintly of basil.", "ch": [
		{ "t": "Step outside, onto the dock.", "to": "!warp:cdock,12,6.8,d" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["cs_helm"] = { "who": "quill", "t": "She asked for the pleasure of your company, Ambassador. I don't think we can leave before she has had it.", "to": "" }
	n["cs_starmap"] = { "who": "sys", "t": "Concord on the map: a gold ring. Beside it, for the first time on this chart, a small blue star that is not a place. It is a ship. Hers.", "to": "" }
	n["cs_comms"] = { "branch": [["earth==withdraw", "cs_comms_w"], ["", "cs_comms_1"]] }
	n["cs_comms_w"] = { "who": "sys", "t": "The long-range set. Director Okonkwo, six days old: 'I understand that the Meridian's envoy has asked to meet you. There's nobody left here to give you instructions. I find that I'm not worried. I am extremely curious.'", "to": "" }
	n["cs_comms_1"] = { "who": "sys", "t": "The long-range set. The Service, six days old: 'We understand the Meridian's envoy has asked to meet you. We have no instructions. We have a great deal of curiosity.'", "to": "" }
	n["cs_qs"] = { "who": "quill", "t": "Yes, Ambassador? I have been entered as 'equipment'. I'm rising above it.", "ch": [
		{ "t": "Where should I look next?", "to": "_hint" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["cs_lift"] = { "who": "sys", "t": "The lift, at the south end of the corridor.", "ch": [
		{ "t": "The observation lounge.", "to": "!warp:cobs,12,14.2,u" },
		{ "t": "Guest quarters.", "to": "!warp:cquart,12,14.2,u" },
		{ "t": "Stay on this deck.", "to": "" }] }
	n["ecs_petrov"] = { "branch": [["cs_met_petrov", "cs_pe_again"], ["maren==home", "cs_pe_1m"], ["", "cs_pe_1"]] }
	n["cs_pe_1m"] = { "who": "petrov", "set": ["cs_met_petrov", "j:cs_p_petrov"], "t": "Dock Officer Petrov. Vessel: Wren. Crew: one. Passengers: one, retired, who has told me the date on my form is wrong. It is. Plus one robot, which I am entering as 'equipment'. Anything to declare?", "ch": [
		{ "t": "Declare everything in your pockets.", "to": "cs_pe_dec" },
		{ "t": "Nothing to declare.", "to": "cs_pe_none" }] }
	n["cs_pe_1"] = { "who": "petrov", "set": ["cs_met_petrov", "j:cs_p_petrov"], "t": "Dock Officer Petrov. Vessel: Wren. Crew: one, plus one robot, which I am entering as 'equipment'. Anything to declare?", "ch": [
		{ "t": "Declare everything in your pockets.", "to": "cs_pe_dec" },
		{ "t": "Nothing to declare.", "to": "cs_pe_none" }] }
	n["cs_pe_dec"] = { "branch": [["frag_quiet", "cs_pe_d_frag"], ["tycho_done", "cs_pe_d_mitten"], ["vd_e_gift", "cs_pe_d_seed"], ["gala_done", "cs_pe_d_ros"], ["frag_gone", "cs_pe_d_fluff"], ["", "cs_pe_d_plain"]] }
	n["cs_pe_d_fluff"] = { "who": "petrov", "t": "'Pencil, short, one of. Pocket fluff, some.' Thank you. You'd be surprised how few people declare the fluff.", "to": "cs_pe_crates" }
	n["cs_pe_d_frag"] = { "who": "petrov", "t": "'Glass, dark, spiral-cut, warm to the touch.' How many? No, don't fetch them out. I'm putting 'ornaments, assorted'. If they turn out not to be ornaments I don't wish to be told.", "to": "cs_pe_crates" }
	n["cs_pe_d_mitten"] = { "who": "petrov", "t": "'Mitten, knitted, very small, one of.' One. Where is the other? ...There is no other. I see. I'm putting 'incomplete set'.", "to": "cs_pe_crates" }
	n["cs_pe_d_seed"] = { "who": "petrov", "t": "'Seed, luminous, one of.' Is it going to grow? ...You don't know. I'm putting 'undetermined', which I'm told is a category now. Somebody added it last month. It's made a great deal of work.", "to": "cs_pe_crates" }
	n["cs_pe_d_ros"] = { "who": "petrov", "t": "'Rosette, crushed.' And the robot has one. 'BEST ROBOT.' I'm entering that as a claim, not a fact.", "to": "cs_pe_crates" }
	n["cs_pe_d_plain"] = { "who": "petrov", "t": "'Glass, dark, one of. Pocket fluff, some.' Thank you. You'd be surprised how few people declare the fluff.", "to": "cs_pe_crates" }
	n["cs_pe_none"] = { "who": "petrov", "t": "Nobody has nothing to declare. I'll put 'declined'. It goes on a different list.", "to": "cs_pe_crates" }
	n["cs_pe_crates"] = { "branch": [["mags==legit", "cs_pe_c_legit"], ["mags_done", "cs_pe_c_done"], ["", "cs_pe_c_lost"]] }
	n["cs_pe_c_lost"] = { "who": "petrov", "t": "One more thing. Forty crates of medical stores left this dock last quarter, and arrived nowhere. 'Lost in transit.' Nothing is lost in transit. Things are taken. If you see forty crates with our seal on, I would like to know.", "to": "" }
	n["cs_pe_c_done"] = { "who": "petrov", "t": "One more thing. Forty crates of medical stores, 'lost in transit'. You've been out among the drifter stations. I don't suppose you saw them. ...No. Nobody ever has.", "to": "" }
	n["cs_pe_c_legit"] = { "who": "petrov", "t": "One more thing. My forty lost crates have reappeared on the manifest as 'relief: Mags' Rest', countersigned by you. I have never been so annoyed to see a column balance.", "to": "" }
	n["cs_pe_again"] = { "who": "petrov", "t": "You're on the list. Both lists. Mind the yellow line.", "to": "" }
	n["ecs_osei"] = { "branch": [["cs_met_osei", "cs_os_again"], ["", "cs_os_1"]] }
	n["cs_os_1"] = { "who": "osei", "set": ["cs_met_osei", "j:cs_p_osei"], "t": [
		"Ambassador. Amara Osei; this is my station. Sit. You look as if you've been sleeping in a suit, which I suppose you have.",
		"She arrived four days ago and asked, very correctly, for a berth and a room to receive you in. First Meridian envoy ever to dock here. I've given her the observation lounge. And I have counted the spoons.",
		"I've no orders about this, and nor have you. She knows that. I think it's why she chose here. The lift's at the south end of the corridor."], "to": "" }
	n["cs_os_again"] = { "branch": [["thessaly", "cs_os_after"], ["", "cs_os_wait"]] }
	n["cs_os_wait"] = { "who": "osei", "t": "She's waiting. She's very good at it. The lift, south end of the corridor.", "to": "" }
	n["cs_os_after"] = { "who": "osei", "t": "All the spoons are present. She left one extra. Silver, very plain. I don't know what it means and I intend to keep it.", "to": "" }
	n["ecs_anouk"] = { "branch": [["cs_seed", "cs_an_again"], ["vd_e_gift", "cs_an_seed"], ["", "cs_an_1"]] }
	n["cs_an_1"] = { "who": "anouk", "t": "Oh! You've been to worlds. Actual ones. I grow basil in a corridor. If you ever come back with a seed, any seed, I've a pot ready. I've had a pot ready for three years.", "to": "" }
	n["cs_an_seed"] = { "who": "anouk", "t": "Is that... it's glowing. It's GLOWING. Where... no, don't tell me, I'll want to go. May I? I've a pot. I've had a pot ready for three years.", "ch": [
		{ "t": "Plant it. It ought to be in soil.", "set": ["cs_seed"], "to": "cs_an_plant" },
		{ "t": "Not this one. It was put in my hand.", "to": "cs_an_keep" }] }
	n["cs_an_plant"] = { "who": "anouk", "t": "Like this? Press the soil round it? ...Why did you show me it like that, one finger at a time? ...Somebody showed you. I see. I'll do it exactly like that. I'll write and tell you what it does.", "to": "" }
	n["cs_an_keep"] = { "who": "anouk", "t": "No. Of course. Some things aren't specimens. I'll keep the pot ready.", "to": "" }
	n["cs_an_again"] = { "who": "anouk", "t": "It's put up one leaf. It glows at dusk, and only when I'm not looking straight at it. I've stopped looking straight at it.", "to": "" }
	n["ecs_stall"] = { "branch": [["ember_done", "cs_stall_e"], ["", "cs_stall"]] }
	n["cs_stall"] = { "who": "sys", "t": "A market stall: tea, fruit, seedlings in cups. Nothing has a price on it. A card says: 'Take what you need. Leave the cup.' You look round for somebody to thank, and there isn't anyone.", "to": "" }
	n["cs_stall_e"] = { "who": "sys", "t": "A market stall: tea, fruit, seedlings in cups. Nothing has a price on it. A card says: 'Take what you need. Leave the cup.' After Ember, you find you rather miss the tin.", "to": "" }
	n["ecs_cargo"] = { "who": "sys", "t": "Cargo for the couriers, stacked and tagged. One pallet is marked RELIEF in gold. Its manifest lists nine worlds. You read the list twice, looking for a name that isn't a world.", "to": "" }
	n["ecs_bed"] = { "who": "sys", "t": "Guest quarters. A real bunk, a real blanket, a plant. On the table a card in the Station Chief's hand: 'Sleep. That is an order, and I am aware I can't give you one.'", "to": "" }
	n["ecs_blue"] = { "who": "sys", "t": "Through the corridor window: the Meridian ship in its berth. Not one scuff on it. A single Varr in a plain coat is polishing a gold fitting that was already polished.", "to": "" }


	n["ecs_thessaly"] = { "branch": [["thessaly", "cs_th_again"], ["cs_met_osei", "cs_th_1"], ["", "cs_th_early"]] }
	n["cs_th_early"] = { "who": "thessaly", "t": "Ambassador. You will want to present yourself to the Station Chief first. It is her station. I shall be here. I am in no hurry; I am never in a hurry. It is most of the job.", "to": "" }
	n["cs_th_1"] = { "who": "thessaly", "bg": "two_envoys", "set": ["j:cs_p_thessaly", "j:sp_varr"], "t": [
		"Ambassador {name}. Thessaly. I am what you are, for the other side. It seemed absurd that we had not met.",
		"Tea? It is your leaf. I brought my own cup. One learns. Sit; I have read every report my factors have ever filed about you, and I should like to compare them with the original."], "to": "cs_th_r1" }
	n["cs_th_r1"] = { "branch": [["sedge==meridian", "cs_th_s_mer"], ["sedge==shared", "cs_th_s_sh"], ["sedge_done", "cs_th_s_any"], ["", "cs_th_r2"]] }
	n["cs_th_s_mer"] = { "who": "thessaly", "bg": "two_envoys", "t": "On Sedge you let Factor Sael have the river. I confess I was surprised. So, I think, was Sael. He has been uneasy ever since, which in Sael is a kind of respect.", "to": "cs_th_r2" }
	n["cs_th_s_sh"] = { "who": "thessaly", "bg": "two_envoys", "t": "On Sedge you made two peoples share a river that Factor Sael had expected to own. His report on you runs to one word. 'Tiresome.' From Sael that is very nearly a medal.", "to": "cs_th_r2" }
	n["cs_th_s_any"] = { "who": "thessaly", "bg": "two_envoys", "t": "On Sedge you cost Factor Sael a river he had already entered in his ledger. He wrote: 'Tiresome. Thorough.' I have had that framed.", "to": "cs_th_r2" }
	n["cs_th_r2"] = { "branch": [["gala==lost", "cs_th_g_lost"], ["gala==lease", "cs_th_g_lease"], ["gala_done", "cs_th_g_won"], ["", "cs_th_r3"]] }
	n["cs_th_g_lost"] = { "who": "thessaly", "bg": "two_envoys", "t": "On Gala, Factor Vesh took a canyon. He writes that it was the least satisfying profit of his career, and asks whether one is permitted to give a thing back. One is not. I have told him to live with it.", "to": "cs_th_r3" }
	n["cs_th_g_lease"] = { "who": "thessaly", "bg": "two_envoys", "t": "On Gala, Vesh got the title and the spring. The Nim kept their doors and their wages. Ninety-nine years, not forever. He underlined that last part in his report. Twice.", "to": "cs_th_r3" }
	n["cs_th_g_won"] = { "who": "thessaly", "bg": "two_envoys", "t": "On Gala, Factor Vesh read eleven thousand rules and lost to people who cannot see over a table. He has asked for a posting 'somewhere with fewer amendments'.", "to": "cs_th_r3" }
	n["cs_th_r3"] = { "branch": [["verdance==cleared", "cs_th_v_cl"], ["verdance==stay", "cs_th_v_stay"], ["verdance==recognised & vd_shaky", "cs_th_v_appeal"], ["verdance==recognised", "cs_th_v_ok"], ["", "cs_th_r4"]] }
	n["cs_th_v_cl"] = { "who": "thessaly", "bg": "two_envoys", "t": "On Verdance you gave us the forest. Surveyor Thane has resigned. I thought you should know that it was one of ours who could not bear it.", "to": "cs_th_r4" }
	n["cs_th_v_ok"] = { "who": "thessaly", "bg": "two_envoys", "t": "On Verdance you took a forest out of our ledgers. Surveyor Thane struck it through himself, in ink. I am told that is not done. I have promoted him.", "to": "cs_th_r4" }
	n["cs_th_v_stay"] = { "who": "thessaly", "bg": "two_envoys", "t": "On Verdance you bought ten years without paying us a thing. Our factors have written the date in the margin. I hope you have written it down somewhere too.", "to": "cs_th_r4" }
	n["cs_th_v_appeal"] = { "who": "thessaly", "bg": "two_envoys", "t": "Verdance is marked inhabited, pending appeal. Our cutters wait in orbit. I am told neither side has stopped looking for the next piece of evidence.", "to": "cs_th_r4" }
	n["cs_th_r4"] = { "branch": [["halcyon==silence", "cs_th_h_sil"], ["halcyon_done", "cs_th_h_ok"], ["", "cs_th_2"]] }
	n["cs_th_h_sil"] = { "who": "thessaly", "bg": "two_envoys", "t": "On Halcyon young Orlo sold twelve buoys and a silence. He has not sold anything since. He sits in my outer office and listens to recordings. I do not know what to do with him.", "to": "cs_th_2" }
	n["cs_th_h_ok"] = { "who": "thessaly", "bg": "two_envoys", "t": "On Halcyon young Orlo sold nothing, and came home asking what a song would pay in. I have given him a ship and told him to go and find out. It is the first interesting question a factor has asked me in a decade.", "to": "cs_th_2" }
	n["cs_th_2"] = { "who": "thessaly", "bg": "two_envoys", "t": [
		"You think we are the villains of your story. We arrive. We price. We buy.",
		"Consider. We always pay. We never stay. And we have never once told a people what they ought to want. Can your people say the same?"], "ch": [
		{ "t": "No. We can't. It's what keeps me awake.", "set": ["th_r+1", "th_honest"], "to": "cs_th_honest" },
		{ "t": "We go where we are asked.", "to": "cs_th_asked" },
		{ "t": "You'd have cut down a forest with people in it.", "if": "verdance_done & !verdance==cleared", "set": ["th_accuse"], "to": "cs_th_accuse" },
		{ "t": "I signed the ruling. You still asked for the concession.", "if": "verdance_done & verdance==cleared", "set": ["th_accuse"], "to": "cs_th_accuse_cleared" },
		{ "t": "You sell people the thing that harms them. Politely.", "if": "!verdance_done", "set": ["th_accuse"], "to": "cs_th_accuse_general" },
		{ "t": "There's a third way to do it. I met her by the notices.", "if": "wn_met", "to": "cs_th_went" }] }
	n["cs_th_honest"] = { "who": "thessaly", "bg": "two_envoys", "t": "...I had six replies prepared, Ambassador, and none of them was to that. Thank you. I will tell you what keeps me awake, then, since we are trading: that my people cannot tell the difference between a price and a value, and I am paid not to teach them.", "to": "cs_th_3" }
	n["cs_th_asked"] = { "who": "thessaly", "bg": "two_envoys", "t": "They ask because your first ambassadors taught them that asking works. A people who have learned to ask Earth are a people who have learned something about themselves. I don't say it is a bad lesson. I say it is yours, and you wrote it.", "to": "cs_th_3" }
	n["cs_th_went"] = { "who": "thessaly", "bg": "two_envoys", "t": "The Went. Yes. There are a handful of peoples out here with ships, and only one of them wants nothing. We sent them a factor once. He was gone a year. He came back with a bowl he had made himself, and he will not tell us what it cost. I think of them when I cannot sleep. I believe they sleep very well.", "to": "cs_th_3" }
	n["cs_th_accuse"] = { "who": "thessaly", "bg": "two_envoys", "t": "Yes. And been stopped, by you, at no cost to yourselves. It is very comfortable to be the conscience and never the purse. I don't resent it. I only note who pays for the tea.", "to": "cs_th_3" }
	n["cs_th_accuse_cleared"] = { "who": "thessaly", "bg": "two_envoys", "t": "We did. Yours is the signature that made it lawful, not the hand that drew the boundary. I don't confuse the two. I don't think either of us gets to put the paper down.", "to": "cs_th_3" }
	n["cs_th_accuse_general"] = { "who": "thessaly", "bg": "two_envoys", "t": "Politeness can hide a price. So can a gift. It is very comfortable to be the conscience and never the purse. I don't resent it. I only note who pays for the tea.", "to": "cs_th_3" }
	n["cs_th_3"] = { "who": "thessaly", "bg": "two_envoys", "set": ["j:cs_r_protocol"], "t": [
		"I asked you here to propose something our masters would never sign. So I shan't ask them.",
		"Wherever one of us is called, the other is told. No world meets only you. No world meets only me. You lose your head start. I lose mine. And every people out there gets to look at both of us before they choose."], "ch": [
		{ "t": "Agreed. I'd rather they chose with their eyes open.", "set": ["protocol=yes", "th_r+1"], "to": "cs_th_yes" },
		{ "t": "No. Some worlds ask for us because we aren't you.", "set": ["protocol=no"], "to": "cs_th_no" },
		{ "t": "Not yet. Ask me again when I know you.", "set": ["protocol=later"], "to": "cs_th_later" }] }
	n["cs_th_yes"] = { "who": "thessaly", "bg": "two_envoys", "t": "Then it is agreed, between two people with no authority to agree it. Those are the only agreements I have ever seen kept. You will hear from me before I land anywhere. I shall expect the same. I shall know if I don't get it.", "to": "cs_th_end" }
	n["cs_th_no"] = { "who": "thessaly", "bg": "two_envoys", "t": "A fair answer, and an honest one. Then we go on as we are: you arriving first with gifts, I arriving second with prices, and each of us telling ourselves the other is the danger. I had hoped to be bored by you, Ambassador. I'm not.", "to": "cs_th_end" }
	n["cs_th_later"] = { "who": "thessaly", "bg": "two_envoys", "t": "'When I know you.' That is what I would have said. Very well. I shall ask again. I am good at waiting; it is most of the job.", "to": "cs_th_end" }
	n["cs_th_end"] = { "branch": [["th_r>=2", "cs_th_e_col"], ["th_accuse & protocol==no", "cs_th_e_riv"], ["", "cs_th_e_wary"]] }
	n["cs_th_e_col"] = { "who": "thessaly", "bg": "two_envoys", "set": ["thessaly=colleague"], "t": "Take the cup. It is chipped; I did that myself, on a world neither of us should have been on. I should like you to have something of mine that is not perfect. Until the next one, colleague.", "to": "!end:concord" }
	n["cs_th_e_riv"] = { "who": "thessaly", "bg": "two_envoys", "set": ["thessaly=rival"], "t": "Then we know where we stand, which is more than most rivals do. Take the cup; I have others. I should like you to think of me when you drink. It will keep you careful. Until the next one, Ambassador.", "to": "!end:concord" }
	n["cs_th_e_wary"] = { "who": "thessaly", "bg": "two_envoys", "set": ["thessaly=wary"], "t": "Take the cup. It is chipped. I find people are more honest over a chipped cup; nobody is trying to impress it. Until the next one, Ambassador. There will be a next one.", "to": "!end:concord" }
	n["cs_th_again"] = { "who": "sys", "t": "The lounge is empty. Two cups have been washed and set to dry. Out of the long window, a blue-and-gold ship is already a star among the others.", "to": "" }
	n["ecs_view"] = { "who": "sys", "t": "The long window. Stars, and the limb of the world below, and no sound. She chose the seat with her back to it. She wanted you to have the view.", "to": "" }




	n["mx_go"] = { "who": "quill", "t": "The Meridian Exchange; six days. This came by hand: a printed catalogue. Somebody has turned down the corner at Lot 9. 'Glass, spiral-cut, dark. Luminous on handling. Origin: Tessera.' Ambassador, they are selling one.", "ch": [
		{ "t": "Set the course.", "to": "mx_go2" },
		{ "t": "Let me think.", "to": "" }] }
	n["mx_go2"] = { "who": "sys", "bg": "station_varr", "set": ["loc=exchange", "j:mx_w", "m:mx_m"], "t": [
		"A star of deep blue glass and gold, lit from within, hung with gardens. Every ship in its berth is parked at exactly the same angle.",
		"You are met at the lock by nobody at all. A card on a silver tray reads: 'The Ambassador is expected. The Ambassador may go where the Ambassador pleases. The sale is at the Ambassador's convenience.' It is somehow more alarming than guards."], "to": "" }
	n["mx_hatch"] = { "who": "sys", "t": "The boarding hatch. Cool air. Not a sound. Somewhere a single clock is ticking, expensively.", "ch": [
		{ "t": "Step outside, onto the dock.", "to": "!warp:vdock,12,6.8,d" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["mx_helm"] = { "who": "quill", "t": "The sale hasn't been held, Ambassador. I don't think they'll begin without you. I am fairly sure that is the point.", "to": "" }
	n["mx_starmap"] = { "branch": [["tessera_done", "mx_starmap_t"], ["", "mx_starmap_1"]] }
	n["mx_starmap_t"] = { "who": "sys", "t": "The Exchange on the map: a blue star. And, far off the lanes, a light with a note beside it. Quill has copied in the catalogue's entry for Tessera: 'Uninhabited.' It has been crossed out, once, very neatly. Beside it, in small letters: 'In.'", "to": "" }
	n["mx_starmap_1"] = { "who": "sys", "t": "The Exchange on the map: a blue star. And, far off the lanes, a faint mark the map did not have yesterday. Quill has added it from the catalogue. It has no light on it. It is only a name: Tessera.", "to": "" }
	n["mx_comms"] = { "who": "sys", "t": "The long-range set. Noor, twelve days old: 'A CATALOGUE? They're SELLING one? {name}, do not let it go to someone's mantelpiece. I don't care what it costs. ...We haven't got any money, have we. As a species.'", "to": "" }
	n["mx_qs"] = { "who": "quill", "t": "Ambassador. Three people have asked my price. I said I'd have to ask you. I didn't care for the pause afterwards.", "ch": [
		{ "t": "Where should I look next?", "to": "_hint" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["mx_lift"] = { "who": "sys", "t": "The lift. Its buttons are gold, and unlabelled. One simply knows.", "ch": [
		{ "t": "The auction room.", "to": "!warp:vauct,12,14.2,u" },
		{ "t": "The guest suite.", "to": "!warp:vquart,12,14.2,u" },
		{ "t": "Stay on this deck.", "to": "" }] }
	n["emx_ilve"] = { "branch": [["exchange", "mx_il_done"], ["mx_irregular", "mx_il_again"], ["mx_met_ilve", "mx_il_hub"], ["", "mx_il_1"]] }
	n["mx_il_1"] = { "who": "ilve", "set": ["mx_met_ilve", "j:mx_p_ilve"], "t": "Ambassador! Forgive me. Ilve, clerk, third desk. I was to meet you with the tray, and then the tray had a card on it, and the card said nobody was to meet you. I'm so sorry. I'm carrying nine ledgers. I only have the two arms.", "to": "mx_il_hub" }
	n["mx_il_hub"] = { "who": "ilve", "t": "Is there anything the Ambassador requires?", "ch": [
		{ "t": "Give me half of those.", "to": "mx_il_help" },
		{ "t": "Who's the visitor with the jar?", "if": "wn_mx & !mx_il_jar", "set": ["mx_il_jar"], "to": "mx_il_jar" },
		{ "t": "Who consigned Lot 9?", "to": "mx_il_ask" },
		{ "t": "Carry on, Ilve.", "to": "" }] }
	n["mx_il_jar"] = { "who": "ilve", "t": "One of the Went. She bought a button, for the exact price, and she's signed for nothing. There's no form for somebody who doesn't owe us anything. First desk has gone to lie down.", "to": "mx_il_hub" }
	n["mx_il_ask"] = { "who": "ilve", "t": "I couldn't possibly say. The consignor's name is confidential. It's in the fourth ledger from the top. Which I can't reach. Because of the other eight. I couldn't possibly say.", "to": "" }
	n["mx_il_help"] = { "who": "ilve", "set": ["mx_irregular"], "t": [
		"Oh. Nobody has ever... thank you. That one's Lot 9's consignment. Since you are holding it, and since it has fallen open: consignor 'W.', a drifter pilot. Salvage licence for Tessera: none.",
		"No licence. I flagged it. A lot with no licence must be impounded if challenged by a party of standing before the hammer. Nobody of standing has challenged. Nobody of standing has read it. I'm third desk; I haven't standing. You have rather a lot."], "to": "" }
	n["mx_il_again"] = { "who": "ilve", "t": "Before the hammer, Ambassador. After it, the lot is the buyer's and the papers are only history.", "to": "" }
	n["mx_il_done"] = { "branch": [["exchange==impound", "mx_il_d_imp"], ["", "mx_il_d_ok"]] }
	n["mx_il_d_imp"] = { "who": "ilve", "t": "I've been moved to second desk. For 'diligence'. The Auctioneer said it as though the word tasted strange. I have a tray of my own now.", "to": "" }
	n["mx_il_d_ok"] = { "who": "ilve", "t": "It's filed. Everything is filed. I filed the flag as well, though nobody will read it. Somebody should be able to find it, one day.", "to": "" }
	n["emx_maris"] = { "branch": [["exchange", "mx_ma_done"], ["mx_met_maris", "mx_ma_hub"], ["", "mx_ma_1"]] }
	n["mx_ma_1"] = { "who": "maris", "set": ["mx_met_maris", "j:mx_p_maris"], "t": [
		"Ambassador. Maris; I have the gavel. Do sit. I have sold moons from that chair. It is very comfortable; people agree to things in it.",
		"Lot 9. You will have been told that your people have no money. This is true, and of no consequence. The Exchange accepts three instruments: scrip; title; and undertaking. A promise, from someone whose promise has a market. Yours has. I looked it up."], "to": "mx_ma_hub" }
	n["mx_ma_hub"] = { "who": "maris", "t": "How may the Exchange assist?", "ch": [
		{ "t": "Where is Tessera?", "if": "!tessera & !tessera_done", "to": "mx_ma_tess" },
		{ "t": "Your catalogue says that Tessera is uninhabited. I've been.", "if": "tessera_done & !mx_ma_been", "to": "mx_ma_been" },
		{ "t": "Who else is bidding?", "if": "!mx_ma_who", "set": ["mx_ma_who"], "to": "mx_ma_who" },
		{ "t": "Open the sale.", "to": "mx_gate" },
		{ "t": "Not yet.", "to": "" }] }
	n["mx_ma_tess"] = { "who": "maris", "set": ["tessera", "j:mx_r_tessera"], "t": [
		"Off the lanes. Three peaks, a ringed sun. Uninhabited: I have that in writing, or I could not sell from it. There are terraces. Waterworks. Gardens, in rings. All very well kept, I am told, for a place with nobody in it.",
		"The lot was cut from the centre of one such garden. I do not ask why a garden should have glass at its centre. I ask only whether the consignor was entitled to cut."], "to": "mx_ma_tess2" }
	n["mx_ma_been"] = { "who": "maris", "set": ["mx_ma_been", "j:mx_r_tessera"], "t": [
		"I have that in writing, Ambassador. 'Uninhabited.' I could not sell from it otherwise. ...You have stood in it. You are telling me that there is somebody to be stood in front of.",
		"Then the catalogue is wrong, and I do not print a wrong catalogue. It will say, 'Origin, Tessera. Inhabited.' I shall be asked for my source, and I shall say that I have one."], "to": "mx_ma_been2" }
	n["mx_ma_been2"] = { "who": "quill", "t": "She changed it in ink, Ambassador. I'd been wondering how I was going to stand quietly next to that word.", "to": "" }
	n["mx_ma_tess2"] = { "branch": [["qm_read", "mx_ma_tess_q"], ["", "mx_ma_tess_p"]] }
	n["mx_ma_tess_p"] = { "who": "quill", "t": "Gardens with glass at the centre, and nobody in them. Ambassador, I should like to see that. I should also like, rather strongly, not to.", "to": "" }
	n["mx_ma_tess_q"] = { "who": "quill", "t": "Three peaks under a ringed sun. Ambassador. The sixth pedestal. They placed one there. And there is nobody there now. I should like, very much, not to draw the obvious conclusion from 'we tended too much'.", "to": "" }
	n["mx_ma_who"] = { "who": "maris", "t": "A collector on Varr Prime who likes things that glow; Factor Kesh bids for her. Two museums. And a gentleman who intends, I believe, to have it set in a ring. It is a small lot. Small lots attract small imaginations.", "to": "" }
	n["mx_ma_done"] = { "branch": [["exchange==marker", "mx_ma_d_mark"], ["exchange==impound", "mx_ma_d_imp"], ["", "mx_ma_d_ok"]] }
	n["mx_ma_d_mark"] = { "who": "maris", "t": "I have your undertaking under glass, Ambassador, on the plinth by the door. It is the only one of its kind. I've no idea yet what I shall ask for. I intend to enjoy not knowing for as long as possible.", "to": "" }
	n["mx_ma_d_imp"] = { "who": "maris", "t": "Impounded, on a clerk's flag and an ambassador's standing. In forty years nobody has used that rule on me. I am not angry. I am taking notes.", "to": "" }
	n["mx_ma_d_ok"] = { "who": "maris", "t": "A clean sale. The Exchange thanks the Ambassador for attending. The chair remains available.", "to": "" }
	n["emx_kesh"] = { "branch": [["oum_done", "mx_ke_oum"], ["", "mx_ke_new"]] }
	n["mx_ke_oum"] = { "who": "kesh2", "t": "Ambassador. Oum. I still think about that village. I don't sell lamps now. I bid for other people's wants, which is restful: they are never mine. Lot 9? For a client. She will put it on a shelf. It will be dusted weekly.", "to": "" }
	n["mx_ke_new"] = { "who": "kesh2", "set": ["mx_ke"], "t": "We haven't met. Kesh. Lamps, mostly, on a small world with a great deal of dusk. In between I bid for other people's wants, which is restful: they are never mine. Lot 9? For a client. She will put it on a shelf. It will be dusted weekly.", "to": "" }
	n["emx_lot"] = { "branch": [["exchange", "mx_lot_gone"], ["", "mx_lot_1"]] }
	n["mx_lot_1"] = { "who": "sys", "t": "Lot 9, in a case of its own, under a cool white light. A leaf of dark glass the length of a finger, spiral-cut. One edge is not like the others: it has been sawn. Somebody cut this out of something larger, and was not gentle.", "to": "mx_lot_2" }
	n["mx_lot_2"] = { "branch": [["frag_oum", "mx_lot_warm"], ["!frag_gone", "mx_lot_warm"], ["frag_quiet", "mx_lot_warm"], ["", "mx_lot_cold"]] }
	n["mx_lot_warm"] = { "who": "quill", "t": "Your pocket is warm, Ambassador. And the lot has brightened, in its case, by about a candle. Nobody else in this room has noticed. I suggest we keep it that way until you've decided what it's worth their knowing.", "to": "" }
	n["mx_lot_cold"] = { "who": "quill", "t": "The same hand as ours, Ambassador. The one we left in the river. I had not thought I would feel protective of a piece of glass. I find that I do.", "to": "" }
	n["mx_lot_gone"] = { "who": "sys", "t": "An empty case, under a cool white light. The card has been turned face down.", "to": "" }
	n["emx_cases"] = { "who": "sys", "t": "Crystals, under glass, each on its own cushion with its own small lamp. Every one is flawless. You realise after a while that they have been sorted by how much they would be missed.", "to": "" }
	n["emx_suite"] = { "who": "sys", "t": "The guest suite. Everything in it is perfect, and yours, for as long as you stay. On the pillow, a card: 'With the Exchange's compliments.' On the back, very small: an itemised bill, marked 'waived'.", "to": "" }
	n["emx_bench"] = { "who": "sys", "t": "A bench in the exact centre of the corridor. Nobody is sitting on it. You suspect nobody ever has. It is for knowing that one could.", "to": "" }
	n["emx_lectern"] = { "who": "sys", "t": "The auction room: a dais, a lectern, ranked seats. On the lectern a gavel lies on a small velvet pad. The pad is worn through in one spot. Forty years of exactly the same place.", "to": "" }


	n["mx_gate"] = { "who": "quill", "t": "Once the gavel comes down, Ambassador, it is somebody's. If there is a ledger you haven't looked into, or a clerk you haven't helped, I'd see to it first.", "ch": [
		{ "t": "Open the sale.", "to": "mx_sale_0" },
		{ "t": "Not yet.", "to": "" }] }
	n["mx_sale_0"] = { "branch": [["mx_ke | u_met_kesh | exchange_done", "mx_sale_1"], ["", "mx_sale_1n"]] }
	n["mx_sale_1n"] = { "who": "sys", "t": "The auction room fills without a sound. Forty Varr, seated by rank. Three rows back, a lamp trader called Kesh is sitting with a paddle on his knee. Maris ascends the dais as if it had been built round her.", "to": "mx_sale_l" }
	n["mx_sale_1"] = { "who": "sys", "t": "The auction room fills without a sound. Forty Varr, seated by rank. Kesh, three rows back, with a paddle. Maris ascends the dais as if it had been built round her.", "to": "mx_sale_l" }
	n["mx_sale_l"] = { "branch": [["mx_ma_been", "mx_sale_2b"], ["", "mx_sale_2"]] }
	n["mx_sale_2"] = { "who": "maris", "t": "Lot 9. Glass, spiral-cut, dark. Luminous on handling. Origin, Tessera. I have four thousand. Five. Five and a half, at the back. The Ambassador?", "ch": [
		{ "t": "I challenge the lot. No salvage licence.", "if": "mx_irregular", "last": true, "to": "mx_s_impound" },
		{ "t": "I bid an undertaking. One favour, owed by me.", "last": true, "to": "mx_s_marker" },
		{ "t": "Before you bid: let me tell you what it is.", "last": true, "to": "mx_s_told" },
		{ "t": "Say nothing. Let it go.", "last": true, "to": "mx_s_sold" }] }
	n["mx_sale_2b"] = { "who": "maris", "t": "Lot 9. Glass, spiral-cut, dark. Luminous on handling. Origin, Tessera. Inhabited. ...Yes; I did say inhabited. It is in ink. I have four thousand. Five. Five and a half, at the back. The Ambassador?", "ch": [
		{ "t": "I challenge the lot. No salvage licence.", "if": "mx_irregular", "last": true, "to": "mx_s_impound_b" },
		{ "t": "I bid an undertaking. One favour, owed by me.", "last": true, "to": "mx_s_marker" },
		{ "t": "Before you bid: let me tell you what it is.", "last": true, "to": "mx_s_told" },
		{ "t": "Say nothing. Let it go.", "last": true, "to": "mx_s_sold" }] }
	n["mx_s_impound"] = { "who": "maris", "set": ["exchange=impound"], "t": [
		"...A challenge. On the papers. From a party of standing. I must ask the room's patience; I have not said the next words in forty years and I wish to get them right.",
		"The lot is impounded. It goes under the Exchange's seal until a rightful claimant appears. From Tessera, I gather, none will. So it will sit, unsold, unowned, in a locked room. Is that what the Ambassador wanted?"], "to": "mx_s_impound2" }
	n["mx_s_impound_b"] = { "who": "maris", "set": ["exchange=impound"], "t": [
		"...A challenge. On the papers. From a party of standing. I must ask the room's patience; I have not said the next words in forty years and I wish to get them right.",
		"The lot is impounded. It goes under the Exchange's seal until a rightful claimant appears. I would once have told you that none could. You have been and met one. So it will sit in a locked room, unsold, and it will wait to be asked for. Is that what the Ambassador wanted?"], "to": "mx_s_impound2" }
	n["mx_s_impound2"] = { "who": "quill", "t": "Not on a mantelpiece. Not in a ring. And not, I notice, in our pocket. I think that may be the most honest place for it, Ambassador. Nobody has it.", "to": "!end:exchange" }
	n["mx_s_marker"] = { "who": "maris", "set": ["exchange=marker", "frag_lot", "marker_owed"], "t": [
		"An undertaking. From an ambassador of Earth. Does the room wish to bid against that? ...I thought not. Nobody here can price it, and my people do not bid against what they cannot price.",
		"Sold. One fragment, for one favour, unspecified, to be named by the Exchange at a time of its choosing. Do sign here, Ambassador. And here. I shall have it framed."], "to": "mx_s_marker2" }
	n["mx_s_marker2"] = { "who": "quill", "t": "We have it. I've logged what it cost: 'one favour, unspecified'. My second ambassador signed one like it. She told me afterwards that 'unspecified' is the most expensive word in any language.", "to": "!end:exchange" }
	n["mx_s_told"] = { "who": "sys", "set": ["exchange=told", "varr_know"], "t": [
		"You stand, and you tell them. That there are others. That they were placed, world by world, by people who are gone. That this one was cut out of a garden where somebody was once looked after.",
		"The room is silent. Then every paddle in it goes up at once."], "to": "mx_s_told2" }
	n["mx_s_told2"] = { "who": "maris", "t": "I must withdraw the lot. The Ambassador has just made it priceless, and the Exchange does not sell what has no price. It goes to the Meridian's own vault. I thank the Ambassador for the provenance. It was more than we asked for.", "to": "!end:exchange" }
	n["mx_s_sold"] = { "who": "maris", "set": ["exchange=sold"], "t": "Six thousand. Six and a half. Seven, to Factor Kesh, for his client. Any more? ...Sold. It is a pleasant thing, a small lot. It will look very well on a shelf.", "to": "!end:exchange" }




	n["mr_go"] = { "who": "quill", "t": "Mags' Rest. A drifter station; two days if we hurry. 'Tug adrift in the Shoals. Six aboard. We've nobody fit to fetch her. You'll do. MAGS.' It isn't addressed to the Service, Ambassador. It's addressed to 'any ship'. We are any ship.", "ch": [
		{ "t": "Set the course. Hurry.", "to": "mr_go2" },
		{ "t": "Let me think.", "to": "" }] }
	n["mr_go2"] = { "who": "sys", "bg": "station_drifter", "set": ["loc=mags", "j:mr_w", "m:mr_m"], "t": [
		"Against a red nebula: a station built out of other stations. Patched modules, solar sails, a string of coloured lights running the whole length of it, a third of them out.",
		"The docking arm is hand-cranked. Somebody is cranking it, very fast, and shouting at you to hold still."], "to": "" }
	n["mr_hatch"] = { "who": "sys", "t": "The boarding hatch. Warm air, oil, frying onions, tomatoes. Somebody's radio. Somebody else's radio.", "ch": [
		{ "t": "Step outside, onto the dock.", "to": "!warp:ddock,12,6.8,d" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["mr_helm"] = { "branch": [["mr_rescued", "mr_helm_b"], ["", "mr_helm_a"]] }
	n["mr_helm_a"] = { "who": "quill", "t": "Six people, Ambassador, and a day of air. The mechanic is in the dock with a tow rig. I would talk to him and then I would sit in this chair.", "to": "" }
	n["mr_helm_b"] = { "who": "quill", "t": "The tug is home. What was in her hold is still in her hold. I don't think we leave until you have said what you mean to do about that.", "to": "" }
	n["mr_starmap"] = { "who": "sys", "t": "Mags' Rest is not on the map. Quill has drawn it in by hand: a small crooked cross, and the word 'here'.", "to": "" }
	n["mr_comms"] = { "branch": [["mr_rescued", "mr_comms2"], ["", "mr_comms1"]] }
	n["mr_comms2"] = { "who": "sys", "t": "The long-range set. The drifter band is busy: six people telling the same story to everyone they know, no two of them the same way. In all six the cat is the hero.", "to": "" }
	n["mr_comms1"] = { "who": "sys", "t": "The long-range set. A beacon, very faint, on a drifter band: a tug's call-sign, 'MARIGOLD', and a number counting down. It is hours of air.", "to": "" }
	n["mr_qs"] = { "who": "quill", "t": "Ambassador. Somebody has offered to paint flames on me. I'm considering it. What do you need?", "ch": [
		{ "t": "Where should I look next?", "to": "_hint" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["mr_lift"] = { "who": "sys", "t": "Not a lift: a ladder, a hatch, and a hand-painted arrow in each direction.", "ch": [
		{ "t": "The bar.", "to": "!warp:dbar,12,14.2,u" },
		{ "t": "The bunks.", "to": "!warp:dquart,12,14.2,u" },
		{ "t": "Stay on this deck.", "to": "" }] }
	n["emr_mags"] = { "branch": [["mags", "mr_ma_done"], ["mr_rescued", "mr_ma_hold"], ["mr_met_mags", "mr_ma_wait"], ["", "mr_ma_1"]] }
	n["mr_ma_1"] = { "who": "mags", "set": ["mr_met_mags", "j:mr_p_mags"], "t": [
		"You came. Hah. I sent that to 'any ship' and got an ambassador. Mags. This heap is mine. Don't sit; there isn't time.",
		"The Marigold's adrift in the Shoals. Ice and rock, all of it moving. Six of mine aboard and the air going. Wynn's our pilot and Wynn isn't flying; ask her why, if you like wasting breath. Tumm's rigged a tow on your ship. He's in the dock. Go."], "to": "" }
	n["mr_ma_wait"] = { "who": "mags", "t": "Why are you still here? The dock. Tumm. GO.", "to": "" }
	n["mr_ma_hold"] = { "who": "mags", "t": [
		"You got them. All six. I'll say thank you once, and I'll mean it, and then we'll talk about what Tumm found when he opened her hold. Because I can see you've seen it.",
		"Forty crates. Your seal. Medicines. 'Lost in transit' from your tidy wheel station. Wynn lifted them. I knew. I'd do it again. So: what does an ambassador do about that?"], "ch": [
		{ "t": "Why not just ask for them?", "if": "!mr_asked", "set": ["mr_asked"], "to": "mr_ma_ask" },
		{ "t": "Put you on the list. You are a polity. I say so.", "if": "mr_letters", "last": true, "to": "mr_d_legit" },
		{ "t": "I saw six people, and nothing else.", "last": true, "to": "mr_d_quiet" },
		{ "t": "It has to be reported. I'm sorry.", "if": "!earth==withdraw", "last": true, "to": "mr_d_report" },
		{ "t": "It has to be reported. I'm sorry.", "if": "earth==withdraw", "last": true, "to": "mr_d_report_w" },
		{ "t": "I need to think.", "to": "" }] }
	n["mr_ma_ask"] = { "who": "mags", "t": "Ask. HAH. Go and find Flea, in the corridor, and ask her what she keeps in her toolbox. Then come back and tell me to ask.", "to": "" }
	n["mr_d_legit"] = { "who": "mags", "set": ["mags=legit"], "t": [
		"...You can do that? Just say it? Eleven letters, and all it wanted was somebody standing here to say 'that's a place, and people live in it'?",
		"Then say it in writing, and put your name where I can see it. And put the forty crates on it as the first delivery, back-dated, so your man with the clipboard can stop looking. Flea! Fetch the box. We're a polity. No, I don't know what it means either."], "to": "!end:mags" }
	n["mr_d_quiet"] = { "who": "mags", "set": ["mags=quiet"], "t": "Then you saw right. Six people. I'll remember it; I've a long memory and a short list of ambassadors. But mind: next time we need medicine, we'll have to steal it again. You've been kind. You haven't changed anything.", "to": "!end:mags" }
	n["mr_d_report_w"] = { "who": "mags", "set": ["mags=reported"], "t": "Then report it. All of it. And whoever's left at your end to read it, when they ask why somebody would steal bandages, tell them that as well. I'll not have Wynn take it alone; put my name on. Spell it right. M, A, G, S. There isn't any more of it.", "to": "!end:mags" }
	n["mr_d_report"] = { "who": "mags", "set": ["mags=reported"], "t": "Then report it. All of it. And when your Service asks why somebody would steal bandages, tell them that as well. I'll not have Wynn take it alone; put my name on. Spell it right. M, A, G, S. There isn't any more of it.", "to": "!end:mags" }
	n["mr_ma_done"] = { "who": "mags", "t": "Still here? There's stew. Otti will have saved you some. She saves everybody some. It's how we know who's missing.", "to": "" }
	n["emr_tumm"] = { "branch": [["mr_rescued", "mr_tu_after"], ["mr_met_mags", "mr_tu_go"], ["", "mr_tu_1"]] }
	n["mr_tu_1"] = { "who": "tumm", "set": ["j:mr_p_tumm"], "t": "Tumm! Mechanic! Four hands, all busy! You'll want Mags. Corridor, right-hand door. Quick, quick. I'm putting a tow on your pretty ship. I'm being very careful. I've only dented it the once.", "to": "" }
	n["mr_tu_go"] = { "who": "tumm", "set": ["j:mr_p_tumm"], "t": "Tow's rigged! Here's the Shoals: ice and rock, all drifting, no two the same way. Find the Marigold, hold still beside her, and I'll throw the line. Three legs: out, in close, and home again dragging her. You fly. Or I call the rocks and you only steer.", "ch": [
		{ "t": "I'll fly it.", "to": "!mini:shoals>mr_res_after" },
		{ "t": "You call them. I'll steer by your voice.", "to": "mr_res_skip" },
		{ "t": "Give me a moment.", "to": "" }] }
	n["mr_res_skip"] = { "who": "sys", "bg": "asteroid_run", "t": "Tumm sits behind you with a hand on each of your shoulders and two more pointing. 'Left! Other left! That one's ice, ice is slow, GO UNDER.' It is the least dignified flying of your career. It works.", "to": "mr_res_done" }
	n["mr_res_after"] = { "branch": [["mg_shoals>=30", "mr_res_clean"], ["", "mr_res_done"]] }
	n["mr_res_clean"] = { "who": "tumm", "set": ["mr_clean"], "t": "Not a scratch! Well. One scratch. It was there before. I'm nearly sure. Wynn couldn't have flown that prettier, and I'll tell her so, and she'll throw something.", "to": "mr_res_done" }
	n["mr_res_done"] = { "who": "sys", "bg": "distress", "set": ["mr_rescued"], "t": [
		"The Marigold: dark, tumbling, one red light. You match her roll. Tumm throws the line from the open lock with three hands and holds on with the fourth.",
		"Six people come across in patched suits, one at a time. The last one is carrying the tug's cat in a sealed stew-pot. Nobody remarks on this.",
		"Back in the dock, Tumm cracks the Marigold's hold to check her frames. He stops. He looks at you. He very slowly closes it again. He was not quick enough."], "to": "" }
	n["mr_tu_after"] = { "who": "tumm", "t": "I shut it as fast as I could. You've good eyes, for two. I'm not saying what's in there. I'm saying Mags is in her office, and I've never seen her wait for anybody before.", "to": "" }
	n["emr_flea"] = { "branch": [["mr_fl_been & mr_letters", "mr_fl_again2"], ["chart_tessera & mr_letters", "mr_fl_again"], ["mr_met_flea", "mr_fl_hub"], ["", "mr_fl_1"]] }
	n["mr_fl_1"] = { "who": "flea", "set": ["mr_met_flea"], "t": "Star charts! Genuine! Drawn from life! This one's got a treasure on it. They've all got a treasure on. I'm Flea. I'm in charge of the corridor.", "to": "mr_fl_hub" }
	n["mr_fl_hub"] = { "who": "flea", "t": "You buying?", "ch": [
		{ "t": "What do you keep in the toolbox?", "if": "!mr_letters", "to": "mr_fl_box" },
		{ "t": "I've no money. I could tell you about a world.", "if": "!chart_tessera & !tessera_done", "to": "mr_fl_trade" },
		{ "t": "I've no money. I could tell you about a world.", "if": "!chart_tessera & tessera_done", "to": "mr_fl_been" },
		{ "t": "Not today.", "to": "" }] }
	n["mr_fl_box"] = { "who": "flea", "set": ["mr_letters", "j:mr_r_list"], "t": [
		"Letters. Mags's ones. She writes to your lot and asks to be on the list for medicine. Eleven times. They write back. I've got all eleven. They're all the same; that's how I learned to read. Look.",
		"'The Service regrets that it may assist only recognised polities.' What's a polity? Mags says it's a place somebody important has looked at. Are you important? You could look at us. It doesn't take long. We're not big."], "to": "" }
	n["mr_fl_trade"] = { "who": "flea", "set": ["chart_tessera"], "t": [
		"A whole world? With weather? ...Go on, then. ...It RAINS? On purpose? All right. That's worth a chart. A real one. Not the treasure ones.",
		"Mum drew this from Wynn's log, the last run. Three mountains and a sun with a hoop on it. Wynn says don't go. Wynn says there's gardens and nobody in them and it's the quietest place she ever stood. I think it sounds nice."], "to": "" }
	n["mr_fl_been"] = { "who": "flea", "set": ["chart_tessera", "mr_fl_been", "ro_flea"], "t": [
		"A whole world? With mountains? ...Three? And a sun with a hoop on? That's MINE! I've got that one! Mum drew it from Wynn's log. Wynn says don't go. Wynn says there's gardens and nobody in them.",
		"...There WAS somebody? And you just went up and said hello? ...You'd better have it, then. It's a real one. Wait. Wait, it's wrong now. Give me the pen."], "to": "" }
	n["mr_fl_again2"] = { "who": "flea", "t": "That one's real. Don't lose it. I'm going to tell Wynn there was somebody in. She'll say she knew. She didn't.", "to": "" }
	n["mr_fl_again"] = { "who": "flea", "t": "That one's real. Don't lose it. And don't go. Or go and tell me. One of those.", "to": "" }
	n["emr_otti"] = { "branch": [["wn_mr & mr_rescued & !mr_ot_w", "mr_ot_went"], ["mr_rescued", "mr_ot_after"], ["", "mr_ot_wait"]] }
	n["mr_ot_wait"] = { "who": "otti", "t": "Stew's on. No, not for you; not yet. Six bowls out, see? I've put them out, so they have to come back. That's how it works. You go and see Tumm. I'll put out a seventh.", "to": "" }
	n["mr_ot_went"] = { "who": "otti", "set": ["mr_ot_w"], "t": "That one with the jar? Comes by every year or so. Eats nothing till she's mended something. I don't hold with it. I put a bowl out for her all the same, and she puts it back, clean. That's sixteen years we've been having the same argument. I'd miss it.", "to": "" }
	n["mr_ot_after"] = { "who": "otti", "t": "Sit, sit. Stew. No, it isn't for sale; nothing I cook is for sale; you eat, and tomorrow you fix something. That's the price. You fixed six people today. You're paid up till spring.", "to": "" }
	n["emr_wynn"] = { "branch": [["mr_wynn & mr_rescued & !mr_wy_c", "mr_wy_2"], ["mr_wynn", "mr_wy_again"], ["mr_rescued", "mr_wy_1"], ["", "mr_wy_0"]] }
	n["mr_wy_0"] = { "who": "wynn", "set": ["j:mr_p_wynn"], "t": "You're what Mags got for 'any ship'. Good. There's a slab of ice the size of this bar at the second marker, and it turns the wrong way. Go under it. ...It should be me. I know it. Everyone's too kind to say so.", "ch": [
		{ "t": "Why aren't you flying?", "set": ["mr_wynn", "tessera"], "to": "mr_wy_why" },
		{ "t": "Under it. Thank you.", "to": "" }] }
	n["mr_wy_2"] = { "who": "wynn", "t": "You went under it. I watched. You brake too early, and you brought all six of them home. Both of those are going in my log.", "ch": [
		{ "t": "The crates. That was you.", "to": "mr_wy_crates" },
		{ "t": "Leave her be.", "to": "" }] }
	n["mr_wy_1"] = { "who": "wynn", "set": ["j:mr_p_wynn"], "t": "You're the one who flew my Shoals. In a ship with a teal roof. I watched from here. You brake too early. ...Thank you. I should have been in that chair. I know it. Everyone's too kind to say it.", "ch": [
		{ "t": "Why aren't you flying?", "set": ["mr_wynn", "tessera"], "to": "mr_wy_why" },
		{ "t": "The crates. That was you.", "if": "mr_rescued", "to": "mr_wy_crates" },
		{ "t": "Leave her be.", "to": "" }] }
	n["mr_wy_why"] = { "who": "wynn", "set": ["j:mx_r_tessera"], "t": [
		"Last run, I went somewhere off the lanes. Three peaks, a sun with a ring. I'd heard there was salvage. There was a city. Terraces. Water still running in the channels. Gardens, planted in circles, weeded. WEEDED. And nobody. Not a bone. Not a shoe.",
		"In the middle of the biggest garden there was a piece of black glass, set in like a seed. I cut it out. I sold it to the Varr for a reactor coil, and this station has heat because of it.",
		"And I haven't wanted the stick since. Something there was still looking after the place. I don't know what for."], "to": "mr_wy_l" }
	n["mr_wy_l"] = { "branch": [["tessera_done & !ro_wyt", "mr_wy_been"], ["", ""]] }
	n["mr_wy_been"] = { "who": "sys", "t": "Wynn turns the glass round on the bar, a quarter turn at a time. You could say something. You've been up that street.", "ch": [
		{ "t": "I've been. There's somebody in.", "set": ["mr_wy_told"], "to": "mr_wy_been2" },
		{ "t": "Leave it for now.", "to": "" }] }
	n["mr_wy_been2"] = { "who": "wynn", "t": "...In. All that time I was sawing. ...No. Don't tell me. Not today. If you tell me it was angry I'll not sleep, and if you tell me it wasn't I'll not sleep either. Come back when I can sit still for it. Then I'll ask you.", "to": "" }
	n["mr_wy_crates"] = { "who": "wynn", "set": ["mr_wy_c"], "t": "That was me. Forty crates off your wheel station, between one manifest and the next. Easiest lift of my life. Nobody there has ever had anything stolen; they don't know what it looks like. If you're reporting it, report me. Mags only said yes.", "to": "" }
	n["mr_wy_again"] = { "who": "wynn", "t": "I'll fly again. Not yet. When I've stopped hearing the water.", "to": "" }
	n["emr_bunks"] = { "branch": [["mr_rescued", "mr_bk_b"], ["", "mr_bk_a"]] }
	n["mr_bk_a"] = { "who": "sys", "t": "The bunks. Two made-up bunks in here, blankets turned down. Nobody is in them. There are four more ready in the next room. Somebody did this in the last hour, for something to do with their hands.", "to": "" }
	n["mr_bk_b"] = { "who": "sys", "t": "The bunks. Two people asleep with their boots on. The other four are resting in the next room. Out there, the cat is washing with the air of having planned the whole thing.", "to": "" }
	n["emr_stall"] = { "who": "sys", "t": "A market stall of instruments: spanners laid out in order of size, a brass ring that fits nothing, a telescope with one lens. A sign: 'ALL GENUINE. ALL MENDED. SOME TWICE.'", "to": "" }
	n["emr_stage"] = { "who": "sys", "t": "A small stage with a red curtain and one microphone. A chalkboard: 'TONIGHT: whoever turns up.' Under it, in another hand: 'Last night: nobody. It was very good.'", "to": "" }
	n["emr_crates"] = { "branch": [["mr_rescued", "mr_cr_after"], ["", "mr_cr_wait"]] }
	n["mr_cr_wait"] = { "who": "sys", "t": "The dock's own cargo: crates and trunks, no two alike, each re-labelled so many times the labels are the thickest part.", "to": "" }
	n["mr_cr_after"] = { "who": "sys", "t": "The dock's own cargo: crates and trunks, no two alike, each re-labelled so many times the labels are the thickest part. None of them has a gold seal. Those are still in the tug.", "to": "" }
	n["emr_tomato"] = { "who": "sys", "t": "Tomatoes, in ration tins, under a string of lights. Every corridor on the Rest has them. A tag on this one: 'FLEA'S. DO NOT PICK. (Flea: you may pick.)'", "to": "" }
	return n



static func ending(w: String, s: Dictionary) -> Dictionary:
	var c: Array = []
	var lines := []
	var title := ""
	var scene := ""
	var head := ""
	if w == "concord":
		head = "CONCORD STATION"
		scene = "two_envoys"
		var o := str(s.get("thessaly", "wary"))
		var p := str(s.get("protocol", "later"))
		title = "Colleague" if o == "colleague" else ("Rival" if o == "rival" else "Opposite Number")
		if p == "yes":
			c.append(["sys", "Nothing is signed. Nineteen days later a message reaches the Wren on no official channel: a set of coordinates, a date, and one line. 'I am called here. Now you are told. T.'", scene])
		elif p == "no":
			c.append(["sys", "Nothing is signed, and nothing is agreed. But on the Wren's long-range set there is now a frequency nobody at the Service assigned, and neither of you has closed it.", scene])
		else:
			c.append(["sys", "Nothing is signed. She said she would ask again. You find you are already composing the answer, and that it changes with each world.", scene])
		c.append(["sys", "On the shelf in the alcove: a plain clay cup with a chip in the rim. Quill has turned it so that the chip faces outward. 'It's the part she wanted seen,' it says.", "station_coalition"])
		if s.get("cs_seed", false):
			c.append(["sys", "In a pot on Concord Station, pressed in one finger at a time, a seed from Verdance has put up a leaf. A botanist is writing you a letter about it. It is already eleven pages long.", "station_coalition"])
		c.append(["quill", "I had four ambassadors before you, and none of them ever sat down with theirs. I don't know whether that is why things went as they did. I've logged the tea. I've logged that you both drank it.", "space_transit"])
		lines = ["Concord Station: " + title, "Thessaly's protocol: " + ("agreed" if p == "yes" else ("refused" if p == "no" else "not yet")), "The glow seed: " + ("planted on Concord" if s.get("cs_seed", false) else ("kept" if s.get("vd_e_gift", false) else "none"))]
	elif w == "exchange":
		head = "THE MERIDIAN EXCHANGE"
		scene = "station_varr"
		var o := str(s.get("exchange", "sold"))
		if o == "impound":
			title = "Under Seal"
			c.append(["sys", "Lot 9 goes into a locked room at the heart of the Exchange, under a seal that names no owner. It is the only thing on the station that is not for sale. Varr come, sometimes, to stand outside the door.", scene])
		elif o == "marker":
			title = "One Favour, Unspecified"
			var others := Small.leaves(s, "frag_lot")
			c.append(["sys", Small.ORDER[others] + " leaf of dark glass in the locker, sawn along one edge. " + [
				"It does not sit easily. It is slow to warm.",
				"It does not sit easily with the other. When they are close it is the last to warm.",
				"It does not sit easily with the others. When they are close it is the last to warm."][mini(others, 2)], scene])
			c.append(["sys", "And at the Exchange, under glass, on the plinth by the door: a single sheet with your name at the bottom. Maris has had a small lamp fitted. She is in no hurry to spend it.", scene])
		elif o == "told":
			title = "Priceless"
			c.append(["sys", "The lot is withdrawn into the Meridian's own vault. Within the month there are Varr survey ships on courses nobody can explain, all of them looking for dark glass. You told forty people. Forty Varr are a market.", scene])
		else:
			title = "A Small Lot"
			c.append(["sys", "On Varr Prime a piece of a dead world's garden stands on a shelf between a geode and a clock. It is dusted weekly. Once, the maid says, it was warm. Nobody believes the maid.", scene])
		if s.get("tessera_done", false):
			if s.get("mx_ma_been", false):
				c.append(["quill", "Tessera, Ambassador. The Exchange has printed its correction. It's one word long, and I've cut it out and put it by the star map. 'Inhabited.'", "space_transit"])
		elif s.get("tessera", false):
			c.append(["quill", "Tessera. Three peaks under a ringed sun. I've put it on the map, Ambassador, with no light on it. Something there is still weeding the gardens. I should like to know what. I should like, more, to know for whom.", "space_transit"])
		lines = ["The Meridian Exchange: " + title, "Lot 9: " + str({ "impound": "impounded", "marker": "yours, for a favour", "told": "in the Meridian's vault", "sold": "sold to a collector" }.get(o, "sold")), "The consignment papers: " + ("read" if s.get("mx_irregular", false) else "not read"), "Tessera: " + ("put right in the catalogue" if s.get("mx_ma_been", false) else ("named" if s.get("tessera", false) or s.get("tessera_done", false) else "not asked about"))]
	else:
		head = "MAGS' REST"
		scene = "station_drifter"
		var o := str(s.get("mags", "quiet"))
		if o == "legit":
			title = "A Recognised Polity"
			c.append(["sys", "It takes one page. 'I, the undersigned, having stood in it, find Mags' Rest to be a place where people live.' " + ("What's left of the Service" if s.get("earth", "") == "withdraw" else "The Service") + " has no form for that. It files it under 'worlds', for want of anywhere else.", scene])
			if s.get("earth", "") == "withdraw":
				c.append(["sys", "The relief desk turns out to be in another building. The Service was closed. Nobody has told the relief desk, and it has decided not to ask.", scene])
			c.append(["sys", "The first relief pallet arrives marked in gold. Flea reads the manifest aloud to the whole corridor, including the part number. There is a twelfth letter in her toolbox now. It doesn't say 'regrets'.", scene])
		elif o == "reported":
			title = "Reported"
			c.append(["sys", "Dock Officer Petrov arrives in person, with a clipboard, and counts forty crates. Thirty-one are empty. He writes down 'thirty-one, empty'. He stands for some time in the clinic, where the other nine went.", scene])
			c.append(["sys", "Nobody is charged; there is nobody to charge that the Coalition recognises. The report closes: 'Stores recovered in part. Cause of loss: need.' Petrov wrote that. It was sent back for revision. He sent it in again unchanged.", scene])
		else:
			title = "Six People"
			c.append(["sys", "You saw six people and a cat. That is what the log says. Forty crates go on being lost in transit, and a clinic on a station that is on nobody's list goes on having bandages.", scene])
			c.append(["quill", "I've logged what you saw. I have not logged what I saw. I find that I'm able to do that. I hadn't known. I'm not certain I like it.", "space_transit"])
		if s.get("mr_fl_been", false):
			c.append(["sys", "Pinned up in the alcove: a hand-drawn chart, bought for a story about who was in. Three mountains. A sun with a hoop. In a child's capitals, added in a different pen: ITS NOT EMPTY. SAY HELLO.", "space_transit"])
		elif s.get("chart_tessera", false):
			c.append(["sys", "Pinned up in the alcove: a hand-drawn chart, bought for a story about rain. Three mountains. A sun with a hoop. In a child's capitals, added later in a different pen: DONT GO. OR GO AND TELL ME.", "space_transit"])
		lines = ["Mags' Rest: " + title, "The Marigold: " + ("brought home clean" if s.get("mr_clean", false) else "brought home"), "The eleven letters: " + ("read" if s.get("mr_letters", false) else "not seen"), "Flea's chart: " + ("yours" if s.get("chart_tessera", false) else "not bought")]
	var out_lines := []
	for l in lines:
		out_lines.append(str(l))
	return { "cards": c, "lines": out_lines, "head": head, "title": title, "scene": scene }
