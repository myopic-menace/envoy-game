extends RefCounted







# The small places are gone back to as well: the four newest in story_again.gd,
# the seven older in story_round.gd.
const Again = preload("res://story_again.gd")
const Round = preload("res://story_round.gd")
const WORLDS := ["sedge", "oum", "kiln", "halcyon", "gala", "verdance"]

static func journal() -> Dictionary:
	var j := {
		"rv_r_outposts": { "cat": "Records", "world": "The Wren", "title": "Outposts", "text": "A prefab shell, a door, a plate beside it. An outpost goes only where a people have said yes to one, and it is theirs to send away. Some said yes. Some said: be kind from further off." },
	}
	j.merge(Again.journal())
	j.merge(Round.journal())
	return j

static func hint(s: Dictionary) -> String:
	var own := Again.hint(s)
	if own == "":
		own = Round.hint(s)
	if own != "":
		return own
	return "Nobody has asked us for anything here, Ambassador. I find that I don't know what to do with my hands. I would simply walk about, and listen."



const RV_MAPS := {
	"sedge": ["lume", "hathe", "tide", "maren_home", "nursery", "boatshop", "barge", "measures", "weir", "archive", "elder"],
	"oum": ["lowtide", "keeper", "school", "keshtent", "weaver", "saltshed", "dabhome", "oldshore"],
	"kiln": ["anvil", "speakers", "foundry", "kschool", "archive_k", "imehome", "glass", "refuge", "memhall"],
	"halcyon": ["halcyon", "dome", "hschool", "ahome", "loft", "hoffice", "bell"],
	"gala": ["fair", "arena", "judges", "kitchen", "parlour", "garage", "caravan", "burrows", "burrowhall", "workshop"],
	"verdance": ["fern", "comms", "lab", "quarters", "mess", "vtent", "wild", "hide", "canopy"],
}

const RV_HATCH := {
	"sedge": "The boarding hatch. River air, and two cities' worth of bells, not quite together. Nobody is waiting outside. That is, you remind yourself, the point.",
	"oum": "The boarding hatch. Salt on the wind. Somebody small has left a shell on the bottom step, and gone away again.",
	"kiln": "The boarding hatch. The frost on it is black with ash. Nobody has come to meet you, and nobody has come to stop you.",
	"halcyon": "The boarding hatch. The whole deck tilts, a very little, and tilts back. You find you have missed it.",
	"gala": "The boarding hatch. You can hear the Fair through the hull. It appears to be arguing with itself, and enjoying it.",
	"verdance": "The boarding hatch. Wet leaves, warm earth, and no footprints but your own from the last time.",
}

const RV_WALK := {
	"sedge": [["Walk into Lume.", "!warp:lume,51,47.3,d", ""]],
	"oum": [["Walk into Lowtide.", "!warp:lowtide,32,50.3,d", ""]],
	"kiln": [["Seal the suit and walk into Anvil.", "!warp:anvil,32,54.3,d", ""]],
	"halcyon": [["Walk out onto the rafts.", "!warp:halcyon,32,49.3,u", ""]],
	"gala": [["Walk into the Fair.", "!warp:fair,35,51.3,u", ""]],
	"verdance": [["Walk into Camp Fern.", "!warp:fern,30,41.3,u", "!verdance==cleared & !op_verdance"], ["Walk out into the forest.", "!warp:wild,2.6,24.5,r", "op_verdance & !verdance==cleared"]],
}



const RV_ENT := {
	"lume:sisi": ["rvx_sisi", ""], "lume:sellA": ["rvx_sellA", ""], "lume:cit2": ["rvx_cit2", ""], "lume:cit3": ["rvx_cit3", ""], "lume:wen": ["rvx_wen", ""],
	"lume:ferry": ["rvx_ferry_up", ""], "lume:kiran": ["", "-"], "lume:kiran_b": ["", "-"], "lume:courier": ["", "-"],
	"lume:d_barge": ["rvx_barge", "sedge==meridian"],
	"hathe:ferry": ["rvx_ferry_down", ""], "hathe:orrin": ["rvx_orrin", ""], "hathe:k3": ["rvx_k3", ""],
	"tide:tii": ["rvx_tii", ""], "tide:reader": ["rvx_reader", ""], "maren_home:maren": ["", "-"],
	"nursery:nolo": ["rvx_nolo", ""], "boatshop:rill": ["rvx_rill", ""], "barge:sael": ["rvx_sael", "sedge==meridian"],
	"measures:thond": ["rvx_thond", ""], "weir:dagh": ["rvx_dagh", ""], "archive:baru": ["rvx_baru", ""], "elder:hesk": ["rvx_hesk", ""],
	"lowtide:sennah": ["", "-"], "lowtide:dab": ["", "-"], "lowtide:mim": ["rvx_mim", ""], "lowtide:orrel": ["rvx_orrel", ""],
	"lowtide:o1": ["rvx_oumi1", ""], "lowtide:o2": ["rvx_oumi2", ""], "lowtide:o3": ["rvx_oumi3", ""],
	"school:tavi": ["rvx_tavi", ""], "keshtent:kesh": ["", "-"], "weaver:ishe": ["rvx_ishe", ""],
	"anvil:v2": ["rvx_vey2", ""], "anvil:v3": ["rvx_vey3", ""], "anvil:d_ngate": ["rvx_ngate", "kiln==names | kiln==reading | kiln==year"],
	"speakers:halane": ["rvx_halane", ""], "foundry:brannoc": ["rvx_brannoc", ""], "foundry:worker": ["rvx_vey2", ""],
	"kschool:ime": ["rvx_ime", ""], "kschool:pell": ["rvx_pell", ""], "archive_k:coss": ["rvx_coss", ""],
	"glass:brannoc": ["", "-"], "glass:surveyor": ["rvx_surveyor", ""],
	"refuge:dren": ["rvx_dren", ""], "refuge:luma": ["", "-"], "refuge:ket": ["rvx_ket", ""], "refuge:sw": ["rvx_sw", ""], "memhall:asha": ["", "-"],
	"halcyon:quillon": ["rvx_quillon", ""], "halcyon:pipit": ["", "-"], "halcyon:sorrel": ["rvx_sorrel", ""], "halcyon:noor": ["", "-"],
	"halcyon:orlo": ["rvx_orlo", ""], "halcyon:a1": ["rvx_auren1", ""], "halcyon:a3": ["rvx_auren3", ""], "dome:ovessa": ["", "-"],
	"loft:corrin": ["rvx_corrin", ""], "hoffice:tuck": ["rvx_tuck", ""], "bell:noor": ["", "-"], "bell:hatch": ["rvx_bellhatch", ""],
	"fair:bolo": ["", "-"], "fair:dot": ["rvx_dot", ""], "fair:j2": ["rvx_jubb2", ""], "fair:j4": ["rvx_jubb4", ""], "arena:j5": ["rvx_jubb4", ""],
	"judges:wamba": ["rvx_wamba", ""], "kitchen:odo": ["rvx_odo", ""], "kitchen:bix": ["rvx_bix", ""], "garage:tully": ["rvx_tully", ""],
	"caravan:vesh": ["rvx_vesh", "gala==lost | gala==lease"], "burrows:n3": ["rvx_nim3", ""], "burrows:n5": ["rvx_nim1", ""],
	"burrowhall:tik": ["", "-"], "burrowhall:n1": ["rvx_nim1", ""], "workshop:fenn": ["rvx_fenn", ""],
	"comms:ansah": ["", "-"], "mess:bao": ["", "-"], "lab:okafor": ["rvx_okafor", ""], "quarters:lindholm": ["rvx_lindholm", ""],
	"vtent:thane": ["", "-"], "fern:d_vtent": ["rvx_tent", "rv_never"],
}

static func rv_world(s: Dictionary, map_id: String) -> String:
	var loc := str(s.get("loc", ""))
	if not loc.begins_with("r_"):
		return ""
	var w := loc.substr(2)
	if RV_MAPS.get(w, Again.MAPS.get(w, Round.MAPS.get(w, []))).has(map_id):
		return w
	return ""


static func rv_ent(s: Dictionary, map_id: String, e: Dictionary) -> Dictionary:
	if rv_world(s, map_id) == "":
		return e
	var key := map_id + ":" + str(e.get("id", ""))
	var r: Array = RV_ENT.get(key, Again.ENT.get(key, Round.ENT.get(key, [])))
	if r.is_empty() and not e.get("auto", false):
		return e
	var e2 := e.duplicate()
	if e.get("auto", false):
		e2["if"] = "rv_never"
		return e2
	if str(r[0]) != "":
		e2["node"] = r[0]
	if str(r[1]) == "-":
		e2["if"] = "rv_never"
	elif str(e.get("kind", "")) == "door" and str(r[1]) != "":

		e2["if"] = r[1]
	else:
		e2["if"] = r[1]
	return e2

static func nodes() -> Dictionary:
	var n := { }

	n["rv_fly"] = { "who": "sys", "t": "The star map, with the old lights steady. No requests. Only places.", "ch": [
		{ "t": "Sedge.", "if": "sedge_done", "to": "rv_go_sedge" },
		{ "t": "Oum.", "if": "oum_done", "to": "rv_go_oum" },
		{ "t": "Kiln.", "if": "kiln_done", "to": "rv_go_kiln" },
		{ "t": "Halcyon Deep.", "if": "halcyon_done", "to": "rv_go_halcyon" },
		{ "t": "Gala.", "if": "gala_done", "to": "rv_go_gala" },
		{ "t": "Verdance.", "if": "verdance_done", "to": "rv_go_verdance" },
		{ "t": "Not now.", "to": "" }] }
	var go := {
		"sedge": ["Sedge again. Eleven days. No request this time; I looked twice. I find I am glad to be going somewhere without being asked for something.", "sedge_arrival"],
		"oum": ["Oum. Four days. They have not written. I take that as either very good or not good at all. We shall see which.", "oum_arrival"],
		"kiln": ["Kiln. Nine days. Nobody there asked us back, Ambassador. I mention it so that we arrive knowing it.", "kiln_arrival"],
		"halcyon": ["Halcyon Deep. Six days. I have kept a recording, you know. I play it in the alcove. Quietly.", "halcyon_arrival"],
		"gala": ["Gala. Eleven days. The Fair is over for thirty years, so naturally it is still going. They are calling it 'practice'. I have been asked to bring my rosette.", "gala_arrival"],
		"verdance": ["Verdance. Nine days. No ruling is required of you this time. I checked the wording.", "verdance_arrival"] }
	for w in WORLDS:
		n["rv_go_" + w] = { "who": "quill", "t": go[w][0], "ch": [
			{ "t": "Set the course.", "to": "rv_arr_" + w },
			{ "t": "Not now.", "to": "" }] }
		var hch := [{ "t": "Step out onto the landing ground.", "to": "!warp:r_%s,16,22.3,d" % w }]
		for wk in RV_WALK[w]:
			hch.append({ "t": wk[0], "if": wk[2], "to": wk[1] })
		hch.append({ "t": "Stay aboard.", "to": "" })
		n["rv_hatch_" + w] = { "who": "sys", "t": RV_HATCH[w], "ch": hch }
	n["rv_helm"] = { "who": "quill", "t": "Shall we go, Ambassador? Nobody will mind. Nobody asked us to come.", "ch": [
		{ "t": "Lift off.", "set": ["loc=space"], "to": "rv_left" },
		{ "t": "Stay a while.", "to": "" }] }
	n["rv_left"] = { "who": "sys", "bg": "space_transit", "t": "The Wren climbs. Nobody waves; nobody was asked to. It is, you think, the most ordinary departure of your career. You find you like it.", "to": "" }
	n["rv_starmap"] = { "who": "sys", "t": "The star map. The light for this world is steady. You are standing on it.", "to": "" }
	n["rv_comms"] = { "who": "sys", "t": "The long-range set. Nothing urgent. A weather report, in a language you can nearly read now.", "to": "" }
	n["rv_qs"] = { "who": "quill", "t": "Ambassador. I have no itinerary. I made one, from habit, and then I deleted it.", "ch": [
		{ "t": "What should I do here?", "to": "_hint" },
		{ "t": "Nothing. Carry on.", "to": "" }] }
	n["rv_plot"] = { "who": "sys", "t": "Open ground, a little apart. Nothing is built here. Nothing has been asked for.", "to": "" }
	# Things to stop at on the landing grounds.
	n["evr_sedge_1"] = { "who": "sys", "t": "River fish, split and drying. Somebody has hung them in two rows with a polite gap between. The gap is exactly one fish wide.", "to": "" }
	n["evr_sedge_2"] = { "who": "sys", "t": "The rope starts with a knot from upriver and finishes with a knot from down. Either one would do. It seems nobody wanted to be the one to say so.", "to": "" }
	n["evr_oum_1"] = { "branch": [["oum==wrong", "evr_oum_1b"], ["", "evr_oum_1a"]] }
	n["evr_oum_1a"] = { "who": "sys", "t": "A tide pool, no deeper than a hand. When you lean over, it dims, the way a room goes quiet when someone comes in. Then it decides you are all right, and carries on.", "to": "" }
	n["evr_oum_1b"] = { "who": "sys", "t": "A tide pool, clear to the bottom, and dim. Something small is moving down there. You watch it for longer than you meant to.", "to": "" }
	n["evr_oum_2"] = { "who": "sys", "t": "A splinter of tideglass, stood on end in the rock by somebody careful. Round it, a ring of shells, laid by somebody with smaller hands.", "to": "" }
	n["evr_kiln_1"] = { "who": "sys", "t": "The stone records the laying of the square, in full, with measurements. Under the last line there is a hand's width of blank basalt. It has been polished. Somebody is leaving room.", "to": "" }
	n["evr_kiln_2"] = { "who": "sys", "t": "A public brazier. You can't feel it through the suit. The readout on your sleeve goes up two degrees, and so, a little, do you.", "to": "" }
	n["evr_halcyon_1"] = { "branch": [["halcyon==silence", "evr_halcyon_1b"], ["", "evr_halcyon_1a"]] }
	n["evr_halcyon_1a"] = { "who": "sys", "t": "One string of the wind harp is a shade flat. The breeze finds it about once a minute, and from somewhere along the raft, every time, somebody hums it the right note.", "to": "" }
	n["evr_halcyon_1b"] = { "who": "sys", "t": "Each string of the wind harp has been wrapped in soft cloth, separately, and tied with a bow. The breeze leans on it. Nothing. It is very neatly done.", "to": "" }
	n["evr_halcyon_2"] = { "who": "sys", "t": "Sea pinks, salt lettuce, and one seedling nobody planted. It has a tag of its own: 'Unknown. Do not eat. Doing very well.'", "to": "" }
	n["evr_gala_1"] = { "who": "sys", "t": "A giant cooking pot, retired with honours. A notice on it says NOT A BATH. Under that, in different handwriting: 'Since when?'", "to": "" }
	n["evr_gala_2"] = { "who": "sys", "t": "A stall selling rules, by weight. The small ones are cheapest. 'No Tuesdays.' 'Hats, But Only Just.' There is a mirror, so that you can try one on.", "to": "" }
	n["evr_verdance_1"] = { "who": "sys", "t": "The solar petals open when the sun finds a gap in the leaves, and close when it loses it. Stand here a minute and you'd swear the camp was breathing.", "to": "" }
	n["evr_verdance_2"] = { "who": "sys", "t": "The sample station. Every tray is labelled, dated and empty. The last entry reads: 'Put it back. It was using that.'", "to": "" }

	# Every outpost has the same window. None of them has the same view.
	n["evr_window"] = { "branch": [["loc==r_sedge", "evr_win_sedge"], ["loc==r_oum", "evr_win_oum"], ["loc==r_kiln", "evr_win_kiln"], ["loc==r_halcyon", "evr_win_halcyon"], ["", "evr_win_gala"]] }
	n["evr_win_sedge"] = { "who": "sys", "t": "Reed roofs below, terraces above, and the river between them, going about its business. The keeper has angled the desk so as to see both cities. It can't have been easy.", "to": "" }
	n["evr_win_oum"] = { "who": "sys", "t": "Violet flats, shell roofs, a long dusk. There are small nose-prints on the outside of the glass, low down, at two different heights.", "to": "" }
	n["evr_win_kiln"] = { "who": "sys", "t": "Black terraces, and the slow red light between them. The glass is as thick as your arm. Even so, somebody has put a chair here.", "to": "" }
	n["evr_win_halcyon"] = { "who": "sys", "t": "Open water, and the rafts strung across it like washing. It was a different view this morning. It will be a different one by supper.", "to": "" }
	n["evr_win_gala"] = { "who": "sys", "t": "Tents, a stone arch, a balloon. Someone has stuck a paper ribbon to the outside of the glass: BEST WINDOW (SMALL).", "to": "" }
	n["rv_found"] = { "who": "sys", "bg": "outpost_founded", "set": ["j:rv_r_outposts"], "t": "Four stakes, a string, a prefab shell lowered out of the Wren's hold. By evening there is a door, and a plate beside it. Somebody local has already knocked, to see what happens.", "to": "" }
	n["eop_keeper"] = { "branch": [["loc==r_sedge & maren==home", "op_k_sedge_m"], ["loc==r_sedge", "op_k_sedge"], ["loc==r_oum", "op_k_oum"], ["loc==r_kiln", "op_k_kiln"], ["loc==r_halcyon", "op_k_halcyon"], ["", "op_k_gala"]] }
	n["op_k_sedge_m"] = { "who": "opk", "t": "Posted here from Concord. Maren left me a notebook. Thirty years of this river, and on the first page: 'Dear whoever. You'll be doing it wrong.' I was. She's always right. I've started writing underneath.", "to": "" }
	n["op_k_sedge"] = { "who": "opk", "t": "Posted here from Concord. Maren comes by every day to tell me what I'm doing wrong. She is always right. I've started writing it down.", "to": "" }
	n["op_k_oum"] = { "who": "opk", "t": "No lamps. I was told twice, by two different people a metre tall. I read by the pool now. It's surprisingly good.", "to": "" }
	n["op_k_kiln"] = { "who": "opk", "t": "People stop outside. They don't come in. They read the plate by the door, and stand a while, and go. I think that may be what it's for.", "to": "" }
	n["op_k_halcyon"] = { "who": "opk", "t": "We drift about four metres a day. I've stopped unpacking. The children ask if my house sings. I've said it's shy.", "to": "" }
	n["op_k_gala"] = { "who": "opk", "t": "We came forty-first in 'Best Small Stall'. There were forty stalls. The Grand Marshal says it is a rounding rule.", "to": "" }
	n["eop_log"] = { "who": "sys", "t": "The outpost log. Today's entry, in full: 'Nobody asked for anything. Good day.'", "to": "" }
	n["eop_board"] = { "who": "sys", "t": "The notice board. One sheet, in two languages: 'This house is here because we were told it could be. Tell us when it shouldn't be.'", "to": "" }


	n["rv_arr_sedge"] = { "branch": [["sedge_joint", "rv_a_sedge5"], ["sedge==shared", "rv_a_sedge1"], ["sedge==meridian", "rv_a_sedge2"], ["sedge==machine", "rv_a_sedge4"], ["", "rv_a_sedge3"]] }
	n["rv_a_sedge1"] = { "who": "sys", "bg": "sedge_shared", "set": ["loc=r_sedge", "rv_sedge"], "t": "The river, in a good season. Barges from both cities are moored at the same quay, pointedly not touching.", "to": "" }
	n["rv_a_sedge2"] = { "who": "sys", "bg": "sedge_weir", "set": ["loc=r_sedge", "rv_sedge"], "t": "The river. There is a blue-and-gold meter house on the weir now. Even from the air, you can tell that it ticks.", "to": "" }
	n["rv_a_sedge3"] = { "who": "sys", "bg": "sedge_arrival", "set": ["loc=r_sedge", "rv_sedge"], "t": "The river. You can tell from the air which city it favoured. You could have told from orbit.", "to": "" }
	n["rv_a_sedge4"] = { "who": "sys", "bg": "sedge_source_c", "set": ["loc=r_sedge", "rv_sedge"], "t": "The river, running to the hour. Nobody is standing on the weir. Nobody needs to.", "to": "" }
	n["rv_a_sedge5"] = { "who": "sys", "bg": "sedge_shared", "set": ["loc=r_sedge", "rv_sedge"], "t": "The river, running to the hour. On the weir, one Korr and one Ilu stand at the same pole with the same slate, arguing.", "to": "" }
	n["rv_m_sedge5"] = { "who": "maren", "set": ["rv_met_sedge"], "t": "They go up the mountain every season now, one of each, to read the glass. They come back arguing about what it said. It's the best sound on this river. I didn't make it.", "to": "rv_hub_sedge" }
	n["rv_mh_sedge"] = { "who": "maren", "t": "I came down the ramp behind you, in case you'd forgotten I was aboard. Thirty years on this river and I left it to them. Give me an hour to ask around.", "to": "rv_mh_b" }
	n["rv_mh_b"] = { "branch": [["sedge_joint", "rv_mh_5"], ["sedge==shared", "rv_mh_1"], ["sedge==meridian", "rv_mh_2"], ["sedge==machine", "rv_mh_4"], ["", "rv_mh_3"]] }
	n["rv_mh_1"] = { "who": "maren", "set": ["rv_met_sedge"], "t": "They argue in one room now, both cities, every tenth day. I sat in on one. Each blames you for the compromise. That's how you know it's holding.", "to": "rv_hub_sedge" }
	n["rv_mh_2"] = { "who": "maren", "set": ["rv_met_sedge"], "t": "Sael's clock keeps perfect time. They pay by the hour for their own river. I left, so I'm not sure I'm allowed to mind. I mind.", "to": "rv_hub_sedge" }
	n["rv_mh_3"] = { "who": "maren", "set": ["rv_met_sedge"], "t": "One city has its river, and one has what was left. Half the people I asked wouldn't talk to me. That's fair. I left too.", "to": "rv_hub_sedge" }
	n["rv_mh_4"] = { "who": "maren", "set": ["rv_met_sedge"], "t": "The regulator runs itself. Nobody on this river could mend it, and nobody thinks they'll have to. I used to wear that look.", "to": "rv_hub_sedge" }
	n["rv_mh_5"] = { "who": "maren", "set": ["rv_met_sedge"], "t": "One of each, every season, up the mountain to read the glass. I asked three people about it and all three were arguing. I nearly cried.", "to": "rv_hub_sedge" }
	n["erv_sedge_a"] = { "branch": [["rv_met_sedge", "rv_hub_sedge"], ["maren==home", "rv_mh_sedge"], ["sedge_joint", "rv_m_sedge5"], ["sedge==shared", "rv_m_sedge1"], ["sedge==meridian", "rv_m_sedge2"], ["sedge==machine", "rv_m_sedge4"], ["", "rv_m_sedge3"]] }
	n["rv_m_sedge1"] = { "who": "maren", "set": ["rv_met_sedge"], "t": "You. Hah. They argue in one room now, both cities, every tenth day. It is unbearable. I go to all of them. Each blames you for the compromise. That's how you know it's holding.", "to": "rv_hub_sedge" }
	n["rv_m_sedge2"] = { "who": "maren", "set": ["rv_met_sedge"], "t": "Sael's clock keeps perfect time. They pay by the hour for their own river. Nobody is thirsty. Nobody is happy. I've stopped being able to tell which of those matters more.", "to": "rv_hub_sedge" }
	n["rv_m_sedge3"] = { "who": "maren", "set": ["rv_met_sedge"], "t": "One city has its river, and one has what was left. They've stopped writing to you. They write to me. I don't forward it. That's the one kindness I have to give you.", "to": "rv_hub_sedge" }
	n["rv_m_sedge4"] = { "who": "maren", "set": ["rv_met_sedge"], "t": "The regulator runs itself. Nobody on this river could mend it. Nobody thinks they'll have to. I have seen that look before. In a mirror, about thirty years ago.", "to": "rv_hub_sedge" }
	n["rv_hub_sedge"] = { "who": "maren", "t": "Well? You didn't come eleven days to look at reeds.", "ch": [
		{ "t": "Would Sedge have an outpost? A door to knock on.", "if": "!opa_sedge & !earth==withdraw", "set": ["opa_sedge"], "to": "rv_ask_sedge" },
		{ "t": "Build it.", "if": "opa_sedge & opy_sedge & !op_sedge", "set": ["op_sedge"], "to": "rv_found" },
		{ "t": "Still here. Still wrong about the river?", "if": "!maren==home", "to": "rv_m_sedge_w" },
		{ "t": "I only came to look at reeds.", "to": "" }] }
	n["rv_m_sedge_w"] = { "who": "maren", "t": "Still here. Less wrong, annually. Tell that floating kettle of yours I got its messages. All of them. It could have come to the door.", "to": "" }
	n["rv_ask_sedge"] = { "branch": [["sedge==shared", "rv_yes_sedge"], ["sedge==machine", "rv_yes_sedge"], ["", "rv_no_sedge"]] }
	n["rv_yes_sedge"] = { "who": "maren", "set": ["opy_sedge"], "t": "There's been an ambassador living on this river for thirty years, unofficially. Me. An outpost would make me official. I'd hate that. ...They said yes, both cities. In writing. Separately. In the same words.", "to": "" }
	n["rv_no_sedge"] = { "who": "maren", "t": "I asked them for you. No. One city because you failed it. The other because it would rather not be reminded how it won. Leave it. I'm outpost enough.", "to": "" }
	n["erv_sedge_b"] = { "who": "ilu", "t": "You're the one from the sky. My grandmother says you mended the river. My other grandmother says you broke it. They live on different banks.", "to": "" }


	n["rv_a_oum6"] = { "who": "sys", "bg": "woven_light", "set": ["loc=r_oum", "rv_oum"], "t": "Lowtide at dusk. Some lamps are hooded and some are not. The school pool glows at about half strength.", "to": "" }
	n["rv_m_oum6"] = { "who": "sennah", "set": ["rv_met_oum"], "t": "Half the hoods hold. The pool glows half as bright as it should, and half the village knots with care. I am trying to be grateful for halves.", "to": "rv_hub_oum" }
	n["rv_m_oum7"] = { "who": "sennah", "set": ["rv_met_oum"], "t": "We did what you told us. The pool dimmed anyway, and when the Meridian's filters came, nobody argued. I do not blame you. I blame how quickly we listened.", "to": "rv_hub_oum" }
	n["rv_arr_oum"] = { "branch": [["oum==hood_half", "rv_a_oum6"], ["oum==wrong", "rv_a_oum3"], ["oum==own", "rv_a_oum1"], ["oum==hood", "rv_a_oum1"], ["oum==gift", "rv_a_oum2"], ["oum==kesh", "rv_a_oum3"], ["oum==dark", "rv_a_oum4"], ["", "rv_a_oum5"]] }
	n["rv_a_oum1"] = { "who": "sys", "bg": "woven_light", "set": ["loc=r_oum", "rv_oum"], "t": "Lowtide at dusk. The school pool is the brightest thing on the flats.", "to": "" }
	n["rv_a_oum2"] = { "who": "sys", "bg": "lowtide_night", "set": ["loc=r_oum", "rv_oum"], "t": "Lowtide. There is a new sound under the sound of the tide: a machine, humming, very evenly.", "to": "" }
	n["rv_a_oum3"] = { "who": "sys", "bg": "lowtide_night", "set": ["loc=r_oum", "rv_oum"], "t": "Lowtide, lit white from end to end. The lamps are on. The lamps are always on.", "to": "" }
	n["rv_a_oum4"] = { "who": "sys", "bg": "far_pool", "set": ["loc=r_oum", "rv_oum"], "t": "Lowtide, dark again. The pools glow. The school is a shape against the sky.", "to": "" }
	n["rv_a_oum5"] = { "who": "sys", "bg": "woven_light", "set": ["loc=r_oum", "rv_oum"], "t": "Lowtide. One pool is a ring of dry stones now. Beside it, somebody has dug another.", "to": "" }
	n["erv_oum_a"] = { "branch": [["rv_met_oum", "rv_hub_oum"], ["oum==hood_half", "rv_m_oum6"], ["oum==wrong", "rv_m_oum7"], ["oum==own", "rv_m_oum1"], ["oum==hood", "rv_m_oum1"], ["oum==gift", "rv_m_oum2"], ["oum==kesh", "rv_m_oum3"], ["oum==dark", "rv_m_oum4"], ["", "rv_m_oum5"]] }
	n["rv_m_oum1"] = { "who": "sennah", "set": ["rv_met_oum"], "t": "The pool is bright. The young ones sing at dusk. Badly. I have stopped correcting them. It was never the song, and I am old enough now to say so.", "to": "rv_hub_oum" }
	n["rv_m_oum2"] = { "who": "sennah", "set": ["rv_met_oum"], "t": "Your machine gives sweet water. Nobody tends the moss now. Why would they? On the day it stops, we will have forgotten how to be thirsty properly.", "to": "rv_hub_oum" }
	n["rv_m_oum3"] = { "who": "sennah", "set": ["rv_met_oum"], "t": "We rent our light by the season. Kesh's cousin collects. He is very polite. That is the worst of it.", "to": "rv_hub_oum" }
	n["rv_m_oum4"] = { "who": "sennah", "set": ["rv_met_oum"], "t": "The dark came back, and the moss with it. The lamps are out at the school. Tavi teaches at dusk, until the light goes, and then sends them home with half a story. I hear them on the path, guessing the rest.", "to": "rv_hub_oum" }
	n["rv_m_oum5"] = { "who": "sennah", "set": ["rv_met_oum"], "t": "The pool died. We dug another. It turns out that we did not need you for that. I say it kindly.", "to": "rv_hub_oum" }
	n["rv_hub_oum"] = { "who": "sennah", "t": "Sit. You are tall and it is tiring.", "ch": [
		{ "t": "Would Lowtide have an outpost of ours? A small house.", "if": "!opa_oum & !earth==withdraw", "set": ["opa_oum"], "to": "rv_ask_oum" },
		{ "t": "Build it.", "if": "opa_oum & opy_oum & !op_oum", "set": ["op_oum"], "to": "rv_found" },
		{ "t": "I only came to see the pools.", "to": "" }] }
	n["rv_ask_oum"] = { "branch": [["oum==own", "rv_yes_oum"], ["oum==hood", "rv_yes_oum"], ["oum==hood_half", "rv_yes_oum"], ["oum==dark", "rv_yes_oum"], ["", "rv_no_oum"]] }
	n["rv_yes_oum"] = { "who": "sennah", "set": ["opy_oum"], "t": "A house of yours, on the salt. ...Small. Away from the pools. And no lamps. I will say that part again: no lamps.", "to": "" }
	n["rv_no_oum"] = { "who": "sennah", "t": "No. You were kind. Be kind from further away.", "to": "" }
	n["erv_oum_b"] = { "who": "dab", "t": "I'm bigger! You can't tell. But I am. I'm going to be a keeper. Or a pilot. Is pilot better? Don't tell Sennah I asked.", "to": "" }


	n["rv_a_kiln5"] = { "who": "sys", "bg": "sealed", "set": ["loc=r_kiln", "rv_kiln"], "t": "Anvil. Where the Glass Field was, a foundry stands, smaller than the plans. The people from the tunnels live in the city now.", "to": "" }
	n["rv_arr_kiln"] = { "branch": [["kiln==names", "rv_a_kiln1"], ["kiln==sealed", "rv_a_kiln2"], ["kiln==assembly", "rv_a_kiln2"], ["kiln==alone", "rv_a_kiln5"], ["kiln==exodus", "rv_a_kiln3"], ["", "rv_a_kiln4"]] }
	n["rv_a_kiln1"] = { "who": "sys", "bg": "the_names", "set": ["loc=r_kiln", "rv_kiln"], "t": "Anvil. Across the Glass Field a line has been cut into the black: names, a hand high, a kilometre long.", "to": "" }
	n["rv_a_kiln2"] = { "who": "sys", "bg": "sealed", "set": ["loc=r_kiln", "rv_kiln"], "t": "Anvil. Where the Glass Field was, there is a foundry, lit orange, working three shifts.", "to": "" }
	n["rv_a_kiln3"] = { "who": "sys", "bg": "kiln_arrival", "set": ["loc=r_kiln", "rv_kiln", "rv_kiln_gone"], "t": "Anvil. The tunnels under the highlands are empty. Somebody has swept them.", "to": "" }
	n["rv_a_kiln4"] = { "who": "sys", "bg": "glass_field", "set": ["loc=r_kiln", "rv_kiln"], "t": "Anvil. The Glass Field is still there. So is the fence around it.", "to": "" }
	n["erv_kiln_a"] = { "branch": [["rv_met_kiln", "rv_hub_kiln"], ["kiln==names", "rv_m_kiln1"], ["kiln==sealed", "rv_m_kiln2"], ["kiln==exodus", "rv_m_kiln3"], ["kiln==assembly & kiln_heard==read", "rv_m_kiln5"], ["kiln==assembly & kiln_heard==sanction", "rv_m_kiln5s"], ["kiln==assembly & kiln_heard==withdrawn", "rv_m_kiln5w"], ["kiln==assembly", "rv_m_kiln5n"], ["kiln==year", "rv_m_kiln6"], ["kiln==alone", "rv_m_kiln7"], ["", "rv_m_kiln4"]] }
	n["rv_m_kiln7"] = { "who": "asha", "set": ["rv_met_kiln"], "t": "They gave us houses. Warm ones. They are very kind, and they do not ask. I walk out here every day, to be where I chose to be. You may stand beside me. I have not forgiven you. Both of those are true.", "to": "rv_hub_kiln" }
	n["rv_m_kiln1"] = { "who": "asha", "set": ["rv_met_kiln"], "t": "They walk the line and read it aloud. Children, mostly. They get the old names wrong. I correct them. It is the best work I have ever had.", "to": "rv_hub_kiln" }
	n["rv_m_kiln2"] = { "who": "asha", "set": ["rv_met_kiln"], "t": "You did what I asked. You saw. It is under a foundry floor now, and in your record, and in me. Three places. It used to be one.", "to": "rv_hub_kiln" }
	n["rv_m_kiln3"] = { "who": "asha", "set": ["rv_met_kiln"], "t": "The others are safe, and far, and somebody else's guests. I came back. Somebody must be standing here on the day they finally cut the glass.", "to": "rv_hub_kiln" }
	n["rv_m_kiln4"] = { "who": "asha", "set": ["rv_met_kiln"], "t": "You read it aloud in their city. Some of them have not forgiven either of us. Some of them bring their children to me. Both are because of you.", "to": "rv_hub_kiln" }
	n["rv_m_kiln5s"] = { "who": "asha", "set": ["rv_met_kiln"], "t": "Your Assembly has our record, and it has sent Anvil a list of things that Anvil may no longer buy. Nobody has been punished for us before. I had thought that it would feel like something.", "to": "rv_hub_kiln" }
	n["rv_m_kiln5w"] = { "who": "asha", "set": ["rv_met_kiln"], "t": "You took it all the way to your elders, and then you asked for it back. The letter was very short. I have read it more often than the long ones. It is the only one that says it was mine.", "to": "rv_hub_kiln" }
	n["rv_m_kiln5n"] = { "who": "asha", "set": ["rv_met_kiln"], "t": "Your Assembly has our record. They have not written. It is nineteen days each way, and then I suppose they must find a room. I have waited sixty years. I am not good at it. People think that I must be.", "to": "rv_hub_kiln" }
	n["rv_m_kiln5"] = { "who": "asha", "set": ["rv_met_kiln"], "t": "Your Assembly has our record. Nineteen days is a long time to wait to learn whether strangers stood up. I am still deciding whether it matters that they did.", "to": "rv_hub_kiln" }
	n["rv_m_kiln6"] = { "who": "asha", "set": ["rv_met_kiln"], "t": "Halane asked for a year. It is not finished. She comes and sits with me at the fence. She does not speak. I let her.", "to": "rv_hub_kiln" }
	n["rv_hub_kiln"] = { "who": "asha", "t": "You came back. Nobody does.", "ch": [
		{ "t": "Would you have an outpost of ours here?", "if": "!opa_kiln & !earth==withdraw", "set": ["opa_kiln"], "to": "rv_ask_kiln" },
		{ "t": "Build it. In Anvil, on the square.", "if": "opa_kiln & opy_kiln & !op_kiln", "set": ["op_kiln"], "to": "rv_found" },
		{ "t": "I came to stand here. That's all.", "to": "rv_m_kiln_s" }] }
	n["rv_m_kiln_s"] = { "who": "asha", "t": "Then stand. It is what a witness does, after.", "to": "" }
	n["rv_ask_kiln"] = { "branch": [["kiln==names", "rv_yes_kiln"], ["", "rv_no_kiln"]] }
	n["rv_yes_kiln"] = { "who": "asha", "set": ["opy_kiln"], "t": "Not here. Not on this ground. In Anvil. On the square, where they must walk past it every morning. Then yes.", "to": "" }
	n["rv_no_kiln"] = { "who": "asha", "t": "No. No more houses on this ground, built by people who mean well. You of all people know what the first one was.", "to": "" }
	n["erv_kiln_b"] = { "who": "luma", "t": "I've seen the sky fourteen times now. I'm counting. It's different every time. Is that normal? Nobody will tell me if that's normal.", "to": "" }


	n["rv_arr_halcyon"] = { "branch": [["halcyon==duet", "rv_a_hal1"], ["halcyon==bridge", "rv_a_hal2"], ["h_silence==asked", "rv_a_hal4"], ["", "rv_a_hal3"]] }
	n["rv_a_hal4"] = { "who": "sys", "bg": "silence_asked", "set": ["loc=r_halcyon", "rv_halcyon"], "t": "Halcyon. Nothing rings the city, and nothing sings to it. It was asked to be quiet, and it is keeping its word. You had not known that a sea could be quiet.", "to": "" }
	n["rv_a_hal1"] = { "who": "sys", "bg": "duet", "set": ["loc=r_halcyon", "rv_halcyon"], "t": "Halcyon. You hear it before you see it. The rafts are singing, and the sea is singing back, very slightly sharp.", "to": "" }
	n["rv_a_hal2"] = { "who": "sys", "bg": "bridge_children", "set": ["loc=r_halcyon", "rv_halcyon"], "t": "Halcyon. Ropes of small bells hang over the side of every raft, down into the water.", "to": "" }
	n["rv_a_hal3"] = { "who": "sys", "bg": "silence", "set": ["loc=r_halcyon", "rv_halcyon"], "t": "Halcyon. Twelve baffle-buoys ring the city. It is very quiet. You had not known that a sea could be quiet.", "to": "" }
	n["erv_halcyon_a"] = { "branch": [["rv_met_halcyon", "rv_hub_halcyon"], ["halcyon==duet", "rv_m_hal1"], ["halcyon==bridge", "rv_m_hal2"], ["", "rv_m_hal3"]] }
	n["rv_m_hal1"] = { "who": "ovessa", "set": ["rv_met_halcyon"], "t": "The adults sing now. We are dreadful. The Choir is patient with us. I did not expect, at my age, to be taught patience by the sea.", "to": "rv_hub_halcyon" }
	n["rv_m_hal2"] = { "who": "ovessa", "set": ["rv_met_halcyon"], "t": "The children go down, and come back. They come back calmer than we are. I have stopped asking what it said. Pipit says I wouldn't have the words.", "to": "rv_hub_halcyon" }
	n["rv_m_hal3"] = { "who": "ovessa", "set": ["rv_met_halcyon"], "t": "It is quiet. I sleep. I did not expect to mind. Some nights Pipit hums under her blanket, and I pretend not to hear. That was not what I asked you for. Was it.", "to": "rv_hub_halcyon" }
	n["rv_hub_halcyon"] = { "who": "ovessa", "t": "Ambassador.", "ch": [
		{ "t": "Would Halcyon have an outpost of ours?", "if": "!opa_halcyon & !earth==withdraw", "set": ["opa_halcyon"], "to": "rv_ask_halcyon" },
		{ "t": "Tie it up alongside.", "if": "opa_halcyon & opy_halcyon & !op_halcyon", "set": ["op_halcyon"], "to": "rv_found" },
		{ "t": "I only came to listen.", "to": "" }] }
	n["rv_ask_halcyon"] = { "branch": [["halcyon==silence", "rv_no_halcyon"], ["", "rv_yes_halcyon"]] }
	n["rv_yes_halcyon"] = { "who": "ovessa", "set": ["opy_halcyon"], "t": "We have no ground to give you. Nobody here has ground. Tie up alongside, like everybody else, and mind the bells.", "to": "" }
	n["rv_no_halcyon"] = { "who": "ovessa", "t": "No. We have had enough from outside. Even our quiet came from outside.", "to": "" }
	n["erv_halcyon_b"] = { "branch": [["halcyon==silence", "erv_hal_b_q"], ["", "erv_hal_b_s"]] }
	n["erv_hal_b_s"] = { "who": "pipit", "t": "I can do the long note now! Listen! ...I'm not allowed before breakfast. Or during. Quillon says it's nearly a word. He won't say which word. He went pink.", "to": "" }
	n["erv_hal_b_q"] = { "who": "pipit", "t": "I can do the long note now! Listen! ...It isn't allowed inside. Or outside. I do it in my head. It's the same in my head. Nearly.", "to": "" }


	n["rv_arr_gala"] = { "branch": [["gala==rules", "rv_a_gala1"], ["gala==own", "rv_a_gala1"], ["gala==champion", "rv_a_gala2"], ["", "rv_a_gala3"]] }
	n["rv_a_gala1"] = { "who": "sys", "bg": "ribbons", "set": ["loc=r_gala", "rv_gala"], "t": "The Fair, between Fairs: half the stalls, twice the noise. At the Ledger there is a step-stool now, bolted down, with an amendment of its own.", "to": "" }
	n["rv_a_gala2"] = { "who": "sys", "bg": "opening_parade", "set": ["loc=r_gala", "rv_gala"], "t": "The Fair. A painted board at the gate shows a very tall figure holding up a very small one. It is not a good likeness of either.", "to": "" }
	n["rv_a_gala3"] = { "who": "sys", "bg": "gala_arrival", "set": ["loc=r_gala", "rv_gala"], "t": "The Fair. Over Nim Canyon flies a neat blue-and-gold pennant. Rent day is the first of the month.", "to": "" }
	n["erv_gala_a"] = { "branch": [["rv_met_gala", "rv_hub_gala"], ["gala==rules", "rv_m_gala1"], ["gala==own", "rv_m_gala2"], ["gala==champion", "rv_m_gala3"], ["", "rv_m_gala4"]] }
	n["rv_m_gala1"] = { "who": "tik", "set": ["rv_met_gala"], "t": "Amendment eleven thousand and one: 'A signatory may stand on something.' We wrote it. We SIGNED it. Standing on something.", "to": "rv_hub_gala" }
	n["rv_m_gala2"] = { "who": "tik", "set": ["rv_met_gala"], "t": "We won it ourselves. Now the young ones enter everything. Dot came ninth in the skiff race. Out of nine. She is insufferable about it.", "to": "rv_hub_gala" }
	n["rv_m_gala3"] = { "who": "tik", "set": ["rv_met_gala"], "t": "You won for us. The little ones ask where our champion is. We say: coming. There are thirty years to go. We have begun to wonder what we shall say in the twenty-ninth.", "to": "rv_hub_gala" }
	n["rv_m_gala4"] = { "who": "tik", "set": ["rv_met_gala"], "t": "We pay Factor Vesh for a wall our grandmothers dug. He is embarrassed. He has lowered the rent. We would rather he had not been kind.", "to": "rv_hub_gala" }
	n["rv_hub_gala"] = { "who": "tik", "t": "Bend down. No. Further. There.", "ch": [
		{ "t": "Would the Fair have an outpost of ours?", "if": "!opa_gala & !earth==withdraw", "set": ["opa_gala"], "to": "rv_ask_gala" },
		{ "t": "Enter it. Stall one thousand and one.", "if": "opa_gala & opy_gala & !op_gala", "set": ["op_gala"], "to": "rv_found" },
		{ "t": "I only came for the fair.", "to": "" }] }
	n["rv_ask_gala"] = { "branch": [["gala==lost", "rv_no_gala"], ["gala==lease", "rv_no_gala"], ["", "rv_yes_gala"]] }
	n["rv_yes_gala"] = { "who": "tik", "set": ["opy_gala"], "t": "Bolo says yes, provided it is entered as a stall. Stall one thousand and one. There is a fee. There is ALWAYS a fee. We shall pay it. Do not argue; we like paying it.", "to": "" }
	n["rv_no_gala"] = { "who": "tik", "t": "On what ground? We rent ours.", "to": "" }
	n["erv_gala_b"] = { "who": "bolo", "t": "AMBASSADOR! TALL AS EVER! There is a rule now that you may not judge the cook-off. Odo requested it. In tears. Naturally.", "to": "" }


	n["rv_arr_verdance"] = { "branch": [["verdance==recognised", "rv_a_vd1"], ["verdance==cleared", "rv_a_vd2"], ["", "rv_a_vd3"]] }
	n["rv_a_vd1"] = { "who": "sys", "bg": "the_garden", "set": ["loc=r_verdance", "rv_verdance"], "t": "Camp Fern, smaller than you left it. Two of the huts have been taken down, and the forest has already begun on the clearing.", "to": "" }
	n["rv_a_vd2"] = { "who": "sys", "bg": "cleared", "set": ["loc=r_verdance", "rv_verdance"], "t": "Verdance. Plot seven is a square of red earth. Plot eight is marked out in tape.", "to": "" }
	n["rv_a_vd3"] = { "who": "sys", "bg": "verdance_arrival", "set": ["loc=r_verdance", "rv_verdance"], "t": "Camp Fern, exactly as you left it. That was the ruling.", "to": "" }
	n["erv_verdance_a"] = { "branch": [["rv_met_verdance", "rv_hub_verdance"], ["verdance==recognised & vd_shaky & !vd_upheld", "rv_m_vd_app"], ["verdance==recognised", "rv_m_vd1"], ["verdance==cleared", "rv_m_vd2"], ["", "rv_m_vd3"]] }
	n["rv_m_vd_app"] = { "who": "ansah", "t": "Your ruling is under appeal; you'll have heard. The panel is here. They want what I wanted: one thing they can't explain away. They go to the stones tomorrow.", "ch": [
		{ "t": "Take them. Say nothing. Let them watch.", "set": ["vd_upheld", "rv_met_verdance"], "to": "rv_m_vd_up" },
		{ "t": "I'll come. I'll say nothing either.", "set": ["vd_upheld", "rv_met_verdance"], "to": "rv_m_vd_up" }] }
	n["rv_m_vd_up"] = { "who": "sys", "bg": "the_vigil", "t": "They watch for six hours. A Lumen carries a river stone two kilometres, sets it down among the others, and makes the sign for 'not here'. The panel's chair has to sit. Upheld.", "to": "rv_hub_verdance" }
	n["rv_m_vd1"] = { "who": "ansah", "set": ["rv_met_verdance"], "t": "It stands. We are guests here now, on paper. The troop has planted a tenth ring. I have not asked what the tenth is for. That is progress, for me.", "to": "rv_hub_verdance" }
	n["rv_m_vd2"] = { "who": "ansah", "set": ["rv_met_verdance"], "t": "I signed what you ruled. The troop moved east, ahead of the cutters. They carried the stones with them. Every one. Explain that to me as 'not people'.", "to": "rv_hub_verdance" }
	n["rv_m_vd3"] = { "who": "ansah", "set": ["rv_met_verdance"], "t": "Still watching. Still not saying 'people'. Lindholm calls me a coward. Thane calls me a scientist. I notice that they mean the same thing.", "to": "rv_hub_verdance" }
	n["rv_hub_verdance"] = { "who": "ansah", "t": "Was there something?", "ch": [
		{ "t": "Would Verdance have an outpost of ours?", "if": "!opa_verdance & !earth==withdraw", "set": ["opa_verdance"], "to": "rv_ask_verdance" },
		{ "t": "Take the camp down to one hut.", "if": "opa_verdance & opy_verdance & !op_verdance", "set": ["op_verdance"], "to": "rv_small_vd" },
		{ "t": "No. I came to see the garden.", "to": "" }] }
	n["rv_ask_verdance"] = { "branch": [["verdance==recognised", "rv_yes_verdance"], ["", "rv_no_verdance"]] }
	n["rv_yes_verdance"] = { "who": "ansah", "set": ["opy_verdance"], "t": "An outpost? We ARE the outpost. If you want to do something for this forest, don't build. Help me make the camp smaller.", "to": "" }
	n["rv_no_verdance"] = { "who": "ansah", "t": "Not while the ruling stands as it does. Another roof here would be one more thing to explain to them, and we have no way to explain anything.", "to": "" }
	n["rv_small_vd"] = { "who": "sys", "bg": "the_garden", "set": ["j:rv_r_outposts"], "t": "It takes a day. Four huts come down; one stays. That night the troop comes to the edge of the clearing and looks at where the lights used to be, for a long time.", "to": "" }
	n["erv_verdance_b"] = { "who": "bao", "t": "They still come for the fruit. Fewer. I leave it a little further out every week. One day I'll leave it so far I shan't see who takes it. That's the idea.", "to": "" }


	n["ms_hub"] = { "who": "quill", "t": "The small things, Ambassador. None of them is anybody's emergency.", "ch": [
		{ "t": "Kiran has a courier run for us.", "if": "loc==space & !kc3", "to": "kc_go" },
		{ "t": "Noor has a wall she can't read.", "if": "loc==space & !ns3 & !ns1 | halcyon_done & !ns2 | quiet_done", "to": "ns_go" },
		{ "t": "The Exchange has written. On very good paper.", "if": "marker_owed & !mf", "to": "mf_1" },
		{ "t": "Put some music on.", "to": "ms_music" },
		{ "t": "Nothing just now.", "to": "" }] }
	n["kc_go"] = { "branch": [["kc2", "kc_3"], ["kc1", "kc_2"], ["", "kc_1"]] }
	n["kc_1"] = { "who": "kiran", "t": "Got a run I can't make, and you're closer. Thirty kilos of seed potatoes, for a mining moon that has never grown anything. They asked. I didn't ask why. Fly it for me?", "ch": [
		{ "t": "I'll fly it.", "to": "!mini:pilot>kc_1b" },
		{ "t": "Not today.", "to": "" }] }
	n["kc_1b"] = { "who": "sys", "bg": "ember_dock", "set": ["kc1"], "t": "A foreman signs for the crate with a thumb that is black to the wrist. A week later a photograph arrives on the short-range: one green shoot, growing in a boot.", "to": "" }
	n["kc_2"] = { "who": "kiran", "t": "Another one. A crate marked FRAGILE: STRINGS. A cello, for a relay keeper who hasn't heard one played in eleven years. Don't brake hard.", "ch": [
		{ "t": "I'll fly it. Gently.", "to": "!mini:pilot>kc_2b" },
		{ "t": "Not today.", "to": "" }] }
	n["kc_2b"] = { "who": "sys", "bg": "tycho_earthrise", "set": ["kc2"], "t": "She plays one note on the open channel. Every ship in the sector hears it. Nobody acknowledges. Nobody changes frequency, either, for most of an hour.", "to": "" }
	n["kc_3"] = { "who": "kiran", "t": "Last one, and it's odd. No cargo. A passenger. A retired Meridian factor who wants to see a world he once sold lamps to, and can't get a berth on his own people's ships.", "ch": [
		{ "t": "I'll take him.", "to": "!mini:pilot>kc_3b" },
		{ "t": "Not today.", "to": "" }] }
	n["kc_3b"] = { "who": "sys", "bg": "woven_light", "set": ["kc3"], "t": "He stands on the salt for an hour and sells nothing. 'What do I owe?' he asks. Kiran, on the short-range, thinks about it. 'Nothing.' The old factor has to sit down.", "to": "" }
	n["ns_go"] = { "branch": [["ns2", "ns_3"], ["ns1", "ns_2"], ["", "ns_1"]] }
	n["ns_1"] = { "who": "noor", "t": "I've a wall I can't read, and you've a robot who has read everything. It's a child's primer from a dead station. Four lines. Help.", "ch": [
		{ "t": "Send it over.", "to": "!mini:translate>ns_1b" },
		{ "t": "Later.", "to": "" }] }
	n["ns_1b"] = { "who": "noor", "set": ["ns1"], "t": "'Guest' and 'stranger' are one word in four of the six languages out here. So are 'leave' and 'flow'. I don't think that's an accident, {name}. I think somebody taught it.", "to": "" }
	n["ns_2"] = { "who": "noor", "t": "Another. The Halcyon recordings. There's a verse nobody sings. I've marked it up; tell me I'm not imagining the grammar.", "ch": [
		{ "t": "Send it over.", "to": "!mini:song2>ns_2b" },
		{ "t": "Later.", "to": "" }] }
	n["ns_2b"] = { "who": "noor", "set": ["ns2"], "t": "There. Nine beats where the whole Choir drops out. It's a rest. It's WRITTEN as a rest. Somebody is supposed to come in there. They haven't, for a very long time.", "to": "" }
	n["ns_3"] = { "who": "noor", "t": "Last one, I promise. A rubbing of a wall on a moon nobody will tell me the name of. Your robot went very quiet when I asked.", "ch": [
		{ "t": "Send it over.", "to": "!mini:vault>ns_3b" },
		{ "t": "Later.", "to": "" }] }
	n["ns_3b"] = { "who": "noor", "set": ["ns3"], "t": "'WE DO NOT COME' is nearer to 'WE WILL NOT COME, UNLESS'. Unless what? ...The stone is worn there. Of course it is. Of course it is exactly there.", "to": "" }
	n["mf_1"] = { "who": "sys", "t": [
		"By courier, from Auctioneer Maris: 'The Exchange calls in the Ambassador's undertaking. Lot 41: first pressing of sap from a forest whose ownership is under dispute.'",
		"'The Ambassador will attend the sale, and will be seen not to object. Nothing more is asked. It is a very small favour. That is why I chose it.'"], "ch": [
		{ "t": "Attend. Say nothing. I gave my word.", "set": ["mf=kept"], "to": "mf_kept" },
		{ "t": "Refuse. Not that. Name another.", "set": ["mf=refused"], "to": "mf_ref_q" },
		{ "t": "Attend. And object, out loud.", "set": ["mf=objected"], "to": "mf_obj" }] }
	n["mf_kept"] = { "who": "sys", "bg": "station_varr", "t": "You stand at the back and say nothing. The lot goes for three times its estimate, because you were there. Maris returns your paper afterwards, torn neatly in two. 'Paid,' she says. 'I am sorry it was that.'", "to": "" }
	n["mf_ref_q"] = { "branch": [["concord_done", "mf_ref"], ["", "mf_ref_n"]] }
	n["mf_ref_n"] = { "who": "sys", "bg": "station_varr", "t": "Your paper comes back uncancelled, with a second sheet: a public notice that the word of Earth's ambassador is 'subject to review'. 'Everybody's is, Ambassador,' says Quill. 'They've only gone to the trouble of printing yours.'", "to": "" }
	n["mf_ref"] = { "who": "sys", "bg": "station_varr", "t": "Your paper comes back uncancelled, with a second sheet: a public notice that the word of Earth's ambassador is 'subject to review'. Thessaly sends one line. 'I would have refused too. It cost me more.'", "to": "" }
	n["mf_obj"] = { "who": "sys", "bg": "station_varr", "t": "You attend. You stand up. The sale is void. So is your word, at the Exchange, for good. Across the room a clerk with too many ledgers catches your eye and, very slightly, bows.", "to": "" }
	n["ms_music"] = { "who": "sys", "t": "The Wren's player: a brass dial and eighty years of other people's taste. It plays until you leave the deck.", "ch": [
		{ "t": "The ship's own hum.", "set": ["mus:ship"], "to": "" },
		{ "t": "Earth: the Academy lawns.", "set": ["mus:earth"], "to": "" },
		{ "t": "Sedge: the delta city.", "if": "sedge_done", "set": ["mus:lume"], "to": "" },
		{ "t": "Oum: Lowtide at dusk.", "if": "oum_done", "set": ["mus:lowtide"], "to": "" },
		{ "t": "Halcyon: the rafts.", "if": "halcyon_done", "set": ["mus:halcyon"], "to": "" },
		{ "t": "Gala: the Fair.", "if": "gala_done", "set": ["mus:gala"], "to": "" },
		{ "t": "Verdance: Camp Fern.", "if": "verdance_done", "set": ["mus:fern"], "to": "" },
		{ "t": "A waltz from Mags' Rest.", "if": "mags_done", "set": ["mus:mags"], "to": "" },
		{ "t": "The kitchen on Wisteria Row.", "if": "earth_done", "set": ["mus:home"], "to": "" },
		{ "t": "Leave it.", "to": "" }] }

	n["rvx_ferry_up"] = { "who": "ilu", "t": "Hathe? Half a day against the current. I'll sing. You don't have to listen. Everyone listens.", "ch": [
		{ "t": "Take me upriver.", "to": "rvx_ferry_up2" },
		{ "t": "Not now.", "to": "" }] }
	n["rvx_ferry_up2"] = { "who": "sys", "t": "The reeds give way to stone banks. The air cools. Ahead, the weir crosses the valley, and above it a city climbs the mountain in steps.", "to": "!warp:hathe,31,45.3,u" }
	n["rvx_ferry_down"] = { "who": "ilu", "t": "Back down to Lume? It's quicker with the current. Everything's quicker downriver.", "ch": [
		{ "t": "Take me to Lume.", "to": "rvx_ferry_down2" },
		{ "t": "Not yet.", "to": "" }] }
	n["rvx_ferry_down2"] = { "who": "sys", "t": "The current takes the boat, and the singing takes the rest of the afternoon.", "to": "!warp:lume,43.5,11.2,d" }
	n["rvx_tii"] = { "branch": [["sedge_joint", "rvx_tii_j"], ["sedge==shared", "rvx_tii_s"], ["sedge==machine", "rvx_tii_m"], ["sedge==flood", "rvx_tii_f"], ["sedge==dry", "rvx_tii_d"], ["", "rvx_tii_v"]] }
	n["rvx_tii_j"] = { "who": "tii", "t": "You came back! I've been up the mountain twice. Thond's been once and says it counts as three, because of the slowness. We read the glass together and understand none of it. Best meetings I've ever run.", "to": "" }
	n["rvx_tii_s"] = { "who": "tii", "t": "Half a gate. Fewer eggs than we wanted, more than we had. I shout at Thond in person every tenth day. He takes notes. I think he likes it. Don't tell him I said so.", "to": "" }
	n["rvx_tii_m"] = { "who": "tii", "t": "The flood came on the day you said. We sang for a week. ...Some of us have started asking who fixes it next time. Nobody has an answer that isn't 'the sky people'.", "to": "" }
	n["rvx_tii_f"] = { "who": "tii", "t": "The gates opened and the eggs woke, and I saw it. Not everyone gets to see the thing they asked for. Hathe doesn't write to us any more. I'd like them to.", "to": "" }
	n["rvx_tii_d"] = { "who": "tii", "t": "You came back. I'm still Speaker; nobody else wanted it. Half the boats have gone to the coast. I don't hate you. I haven't got the years to spare for it.", "to": "" }
	n["rvx_tii_v"] = { "who": "tii", "t": "The water comes when the clerk says. The eggs wake on contract. I've learned to read a Varr ledger. I'd rather have learned anything else.", "to": "" }
	n["rvx_thond"] = { "branch": [["sedge_joint", "rvx_thond_j"], ["sedge==shared", "rvx_thond_s"], ["sedge==machine", "rvx_thond_m"], ["sedge==flood", "rvx_thond_f"], ["sedge==dry", "rvx_thond_d"], ["", "rvx_thond_v"]] }
	n["rvx_thond_j"] = { "who": "thond", "t": "We keep two counts now: the river's, and the machine's. The second is very short so far. I find I enjoy a short count. It is restful to be a beginner.", "to": "" }
	n["rvx_thond_s"] = { "who": "thond", "t": "Half a gate, and a smaller reserve. The Speaker comes every tenth day to shout at me. I have begun to look forward to it. I have not told her.", "to": "" }
	n["rvx_thond_m"] = { "who": "thond", "t": "The floods return to the day. The weir stands open. I walk on it at dawn: a wall built against a fear that turned out to belong to someone else. I keep it swept.", "to": "" }
	n["rvx_thond_f"] = { "who": "thond", "t": "We count days of water remaining. The number is large. It is getting smaller. We are good at slow problems, Ambassador. Ask me again in sixty years.", "to": "" }
	n["rvx_thond_d"] = { "who": "thond", "t": "The reservoir fills. The terraces will live. Some evenings I go down to the weir and look downstream, and count the boats that are not there.", "to": "" }
	n["rvx_thond_v"] = { "who": "thond", "t": "We pay a clerk to open our own gates. The count is perfect, and no longer ours. I did not know a number could feel borrowed.", "to": "" }
	n["rvx_reader"] = { "branch": [["sedge==shared", "rvx_reader_s"], ["sedge==dry", "rvx_reader_d"], ["sedge==meridian", "rvx_reader_v"], ["", "rvx_reader_f"]] }
	n["rvx_reader_s"] = { "who": "ilu", "t": "A Korr reads the pole with me now, every dawn. Same pole, same number, two slates. He takes SO long. I've started bringing breakfast.", "to": "" }
	n["rvx_reader_d"] = { "who": "ilu", "t": "Short job. Shorter every season. I still read it every dawn. Somebody should know.", "to": "" }
	n["rvx_reader_v"] = { "who": "ilu", "t": "Long job again. The water's up past my grandmother's marks. A Varr clerk writes my number down and gives me a receipt for it.", "to": "" }
	n["rvx_reader_f"] = { "who": "ilu", "t": "Long job again. The water's up past my grandmother's marks, and I'm the first in my family to see them wet.", "to": "" }
	n["rvx_nolo"] = { "branch": [["sedge==dry", "rvx_nolo_d"], ["sedge==shared & !sedge_joint", "rvx_nolo_s"], ["", "rvx_nolo_f"]] }
	n["rvx_nolo_f"] = { "who": "ilu2", "t": "They woke! All of them, within an hour. Four years of children, and I had to learn every name at once. I sing them the long songs now. I have time.", "to": "" }
	n["rvx_nolo_s"] = { "who": "ilu2", "t": "Most of them woke. Not all. I sing to the ones still sleeping. Half a gate is a lot of gate, if you're small.", "to": "" }
	n["rvx_nolo_d"] = { "who": "ilu2", "t": "Still sleeping. The far wall's dry, so I've moved them to the near pools. I sing them the short songs. I haven't time for the long ones.", "to": "" }
	n["rvx_rill"] = { "branch": [["sedge==dry", "rvx_rill_d"], ["sedge==meridian", "rvx_rill_v"], ["", "rvx_rill_f"]] }
	n["rvx_rill_f"] = { "who": "rill", "t": "Nothing to jam now. I build boats. Somebody from Hathe ordered one last month. A KORR. In a BOAT. It'll take him a year to decide to get in.", "to": "" }
	n["rvx_rill_d"] = { "who": "rill", "t": "My knots are on boats now, not gates. Boats go downriver. Most of my customers aren't coming back.", "to": "" }
	n["rvx_rill_v"] = { "who": "rill", "t": "There's a Varr seal on gate three now. I looked at it for a long time. I didn't touch it. Write that down somewhere.", "to": "" }
	n["rvx_sael"] = { "who": "sael", "t": "Ambassador. The river runs to schedule and both cities pay on time. I have never been less welcome anywhere. It is, on balance, a very good contract.", "to": "" }
	n["rvx_orrin"] = { "branch": [["gift>=2", "rvx_orrin_y"], ["", "rvx_orrin_n"]] }
	n["rvx_orrin_y"] = { "who": "orrin", "t": "Sisi came up on the ferry! On her own! She's taller than me now. She says I'm slow. I said I'm forty. She said that's what she meant.", "to": "" }
	n["rvx_orrin_n"] = { "who": "orrin", "t": "Nobody's carried anything between us since you left. I'm still counting. I'm good at counting. I'd rather be good at something else.", "to": "" }
	n["rvx_sisi"] = { "branch": [["gift>=2", "rvx_sisi_y"], ["", "rvx_sisi_n"]] }
	n["rvx_sisi_y"] = { "who": "sisi", "t": "I went up to Hathe! Orrin showed me the whole terrace, very slowly. I gave him my float to keep. He'll have it longer than me. That's the point of him.", "to": "" }
	n["rvx_sisi_n"] = { "who": "sisi", "t": "Are you going up to Hathe? Tell the big slow one I said hello. He won't know which one I am. Tell him the blue one.", "to": "" }
	n["rvx_wen"] = { "branch": [["sedge==dry", "rvx_wen_d"], ["", "rvx_wen_f"]] }
	n["rvx_wen_f"] = { "who": "wen", "t": "Still fishing. Still here. Everyone's surprised. Four hundred sleeps and twelve: the river kept the count this year. So did I.", "to": "" }
	n["rvx_wen_d"] = { "who": "wen", "t": "Still fishing. Still here. Four hundred sleeps and twelve. The river's lost the count. I haven't.", "to": "" }
	n["rvx_cit2"] = { "branch": [["maren==home", "rvx_cit2_h"], ["", "rvx_cit2_s"]] }
	n["rvx_cit2_h"] = { "who": "ilu2", "t": "The Old Tide went away with you, they say. Her house is shut. The children leave shells on the step anyway.", "to": "" }
	n["rvx_cit2_s"] = { "who": "ilu2", "t": "The Old Tide's still in the house with the telescope. She says she's retired. She tells everyone how to do their jobs. That's retired, for her.", "to": "" }
	n["rvx_cit3"] = { "branch": [["sedge==meridian", "rvx_cit3_v"], ["", "rvx_cit3_n"]] }
	n["rvx_cit3_v"] = { "who": "ilu", "t": "The Varr clerk pays in metal and charges in metal. At least now we know what the metal's for.", "to": "" }
	n["rvx_cit3_n"] = { "who": "ilu", "t": "The blue barge went downriver the week after you left. The trader said he'd be back. Varr say that. They mean it, which is worse.", "to": "" }
	n["rvx_barge"] = { "who": "sys", "t": "The mooring posts where the blue barge used to tie up. Somebody has hung a shell lantern on one.", "to": "" }
	n["rvx_k3"] = { "branch": [["sedge==dry", "rvx_k3_d"], ["sedge==meridian", "rvx_k3_v"], ["", "rvx_k3_f"]] }
	n["rvx_k3_f"] = { "who": "korr", "t": "I set the last stone of the weir. Now the gates stand open, and in summer Ilu children dive off it. I find I no longer mind the downstream side.", "to": "" }
	n["rvx_k3_d"] = { "who": "korr", "t": "I set the last stone. It holds. I still do not like to stand on the downstream side.", "to": "" }
	n["rvx_k3_v"] = { "who": "korr", "t": "I set the last stone of that weir. A Varr set the last lock. There is a meter house on it now that ticks.", "to": "" }
	n["rvx_dagh"] = { "branch": [["sedge==shared", "rvx_dagh_s"], ["sedge==meridian", "rvx_dagh_v"], ["", "rvx_dagh_n"]] }
	n["rvx_dagh_s"] = { "who": "dagh", "t": "There's an Ilu keeper on the night shift now. She reads my log out loud to me. All forty years. We're on year six. Don't touch the wheels.", "to": "" }
	n["rvx_dagh_v"] = { "who": "dagh", "t": "The Varr have their own keepers. I showed them the log. They nodded and didn't read it. Don't touch the wheels. Not that they're mine.", "to": "" }
	n["rvx_dagh_n"] = { "who": "dagh", "t": "Quiet nights. I've started a new log. It's short. That's a good log. Don't touch the wheels.", "to": "" }
	n["rvx_baru"] = { "who": "baru", "t": "I've cut a new heading on the empty wall: WHAT WE DO NOT KNOW. Young Korr come and stand in front of it. It's the most-read wall in the archive.", "to": "" }
	n["rvx_hesk"] = { "branch": [["sedge==dry", "rvx_hesk_d"], ["", "rvx_hesk_f"]] }
	n["rvx_hesk_f"] = { "who": "hesk", "t": "I said the nine names on Flood Day this year, to a full river. I had to shout. I have not shouted in a century. I recommend it.", "to": "" }
	n["rvx_hesk_d"] = { "who": "hesk", "t": "I said the nine names on Flood Day this year, to the river as it is. Somebody should. I have the time.", "to": "" }
	n["rvx_sellA"] = { "branch": [["sedge==dry", "e_sell_a"], ["sedge==shared & !sedge_joint", "e_sell_a"], ["", "rvx_sellA_f"]] }
	n["rvx_sellA_f"] = { "who": "ilu", "t": "Fish! Fresh this morning. Flood cakes! With flood in them again! Well. Mud. It's mostly mud. Very traditional.", "to": "" }
	n["rvx_dot"] = { "branch": [["gala==rules | gala==own", "rvx_dot_g"], ["", "rvx_dot_o"]] }
	n["rvx_dot_g"] = { "who": "nimkid", "t": "I go through the low windows now. By myself. I bought a ring-toss ticket and lost. I'm buying another one. That's how it works.", "to": "" }
	n["rvx_dot_o"] = { "who": "nimkid", "t": "I still can't see over the counters. I've got a box now. It's a good box. I'm taller on it than you'd think.", "to": "" }
	n["rvx_jubb2"] = { "branch": [["gala==rules | gala==own", "rvx_jubb2_g"], ["", "eg_jubb_2"]] }
	n["rvx_jubb2_g"] = { "who": "jubb2", "t": "The Nim enter EVERYTHING now. I lost the pie-eating to one half my size. Rematch next Fair. I've started training.", "to": "" }
	n["rvx_jubb4"] = { "who": "jubb2", "t": "I had a seat in row ninety for the Claim Match. Couldn't see a thing. Best day of my life. I tell everyone I saw all of it.", "to": "" }
	n["rvx_nim3"] = { "branch": [["gala==lost | gala==lease", "rvx_nim3_v"], ["", "eg_nim_3"]] }
	n["rvx_nim3_v"] = { "who": "nim", "t": "There's a number painted over our door now, in Meridian blue. My little one thinks it's our name.", "to": "" }
	n["rvx_nim1"] = { "who": "nim", "t": "You came back! We rehearsed 'welcome back' at your height. It's longer than 'welcome'. We needed more of us.", "to": "" }
	n["rvx_wamba"] = { "branch": [["gala==rules", "rvx_wa_r"], ["gala==own", "rvx_wa_o"], ["gala==champion", "rvx_wa_c"], ["gala==lease", "rvx_wa_l"], ["", "rvx_wa_x"]] }
	n["rvx_wa_r"] = { "who": "wamba", "t": "Rule 1 is read at every opening now, then forty names, then everyone who has carried a banner since. The opening takes two days. I would not shorten it by a word.", "to": "" }
	n["rvx_wa_o"] = { "who": "wamba", "t": "The rule about stature is still in the book. I read it every night. I have begun to find it embarrassing, which I am told is the first step.", "to": "" }
	n["rvx_wa_c"] = { "who": "wamba", "t": "You won fair, by every rule. I have checked. I check most nights. The rule about stature is still in the book, waiting for the next Fair.", "to": "" }
	n["rvx_wa_l"] = { "who": "wamba", "t": "Ninety-nine years, signed and witnessed. I filed it myself. I filed it very slowly.", "to": "" }
	n["rvx_wa_x"] = { "who": "wamba", "t": "Every rule was followed. I have checked them all. I have begun to wonder who wrote them, and for whom.", "to": "" }
	n["rvx_odo"] = { "branch": [["g_odo", "rvx_odo_y"], ["", "rvx_odo_n"]] }
	n["rvx_odo_y"] = { "who": "odo", "t": "Canyon-root stew, nine hours. Recipe credited, in letters as tall as Bix. She checks the menu every morning to make sure it's still there. It is. I weep. Naturally.", "to": "" }
	n["rvx_odo_n"] = { "who": "odo", "t": "Nine hours a stew, and still they ask for it faster! The Fair is the Fair. I weep. Naturally.", "to": "" }
	n["rvx_bix"] = { "branch": [["g_odo", "rvx_bix_y"], ["", "rvx_bix_n"]] }
	n["rvx_bix_y"] = { "who": "bix", "t": "My grandmother's name is on the menu. I read it every morning. Odo pretends not to see me reading it, and cries anyway.", "to": "" }
	n["rvx_bix_n"] = { "who": "bix", "t": "Thirty bowls a trip. Nobody times it. I time it. I'm getting faster.", "to": "" }
	n["rvx_tully"] = { "who": "tully", "t": "Race season's over. I still take the skiff out at dawn. Best run on the world, that canyon. Don't tell the canyon I said so.", "to": "" }
	n["rvx_vesh"] = { "branch": [["gala==lease", "rvx_ve_l"], ["", "rvx_ve_x"]] }
	n["rvx_ve_l"] = { "who": "vesh", "t": "Ninety-nine years. I signed above the Speaker. I have begun to think the bottom of the page is the better place to sign.", "to": "" }
	n["rvx_ve_x"] = { "who": "vesh", "t": "Ambassador. Every Nim is on fair wages, in writing. I am exact about it. I find I check the figures twice now. I used not to.", "to": "" }
	n["rvx_fenn"] = { "branch": [["gala==own & g_c2==nim", "rvx_fe_w"], ["", "rvx_fe_n"]] }
	n["rvx_fe_w"] = { "who": "fenn", "t": "I've been carried round the ring so often I've designed a seat for it. Tully says it isn't allowed. Tully is wrong. Signed, F.", "to": "" }
	n["rvx_fe_n"] = { "who": "fenn", "t": "Fixed the big top's left guy-line again. It is not a guy-line problem. It is a Jubb-leaning-on-it problem.", "to": "" }
	n["rvx_bellhatch"] = { "who": "sys", "t": "The hatch in the floor of the bell, dogged shut. Beyond the porthole: deep blue, and far below, lights that are not lanterns. Nobody has asked you down.", "to": "" }
	n["rvx_quillon"] = { "branch": [["halcyon==duet", "rvx_qu_d"], ["halcyon==bridge", "rvx_qu_b"], ["", "rvx_qu_s"]] }
	n["rvx_qu_d"] = { "who": "quillon", "t": "Ninety pages, and the council read one sentence. Quite right. I've started a second volume. It is mostly corrections to the first.", "to": "" }
	n["rvx_qu_b"] = { "who": "quillon", "t": "The children bring me phrases like fish. Eleven hundred so far. I understand perhaps forty. Pipit understands all of them and will not explain.", "to": "" }
	n["rvx_qu_s"] = { "who": "quillon", "t": "I have the recordings. I play them at my desk with the door shut, very quietly. I'm told that is not what the quiet was for.", "to": "" }
	n["rvx_sorrel"] = { "branch": [["halcyon==duet", "rvx_so_d"], ["halcyon==bridge & h_sorrel_guide", "rvx_so_g"], ["halcyon==bridge", "rvx_so_b"], ["", "rvx_so_s"]] }
	n["rvx_so_d"] = { "who": "sorrel", "t": "Dock duty at dusk: bells on, a grown-up present. I'm fifteen now, so I count as the grown-up. I'm also the worst singer on the dock.", "to": "" }
	n["rvx_so_g"] = { "who": "sorrel", "t": "You asked if I'd take them, if it were allowed. It's allowed. I've told everyone that you asked first. The council keeps saying that they were about to.", "to": "rvx_so_b" }
	n["rvx_so_b"] = { "who": "sorrel", "t": "I count them down the ladder every morning, and Tuck counts them up. We've never once had a different number. He still checks twice.", "to": "" }
	n["rvx_so_s"] = { "who": "sorrel", "t": "Nobody goes down any more. I still wear the kelp. It doesn't glow now. I wear it anyway.", "to": "" }
	n["rvx_orlo"] = { "branch": [["halcyon==silence & !h_silence==asked", "rvx_or_b"], ["halcyon==silence", "rvx_or_q"], ["", "rvx_or_g"]] }
	n["rvx_or_b"] = { "who": "orlo", "t": "The buoys work exactly as advertised. I switch them on myself each season, and then I stand at the rail for a while. I haven't sold a thing at that rail since.", "to": "" }
	n["rvx_or_q"] = { "who": "orlo", "t": "No buoys needed, it turns out. It was asked, and it kept its word. I'm out of a contract and oddly glad about it. Don't tell my office.", "to": "" }
	n["rvx_or_g"] = { "who": "orlo", "t": "I sell bells now. Small ones, for children's harnesses. The margin is terrible. The demand is extraordinary.", "to": "" }
	n["rvx_auren1"] = { "branch": [["halcyon==duet", "rvx_a1_d"], ["halcyon==bridge", "rvx_a1_b"], ["", "rvx_a1_s"]] }
	n["rvx_a1_d"] = { "who": "auren", "t": "My two go to the dock at dusk, bells on, and I go with them and sing. They're mortified. It's the best part of my day.", "to": "" }
	n["rvx_a1_b"] = { "who": "auren", "t": "My two go down the ladder now. I hold the line. I don't need to hold the line. I hold the line.", "to": "" }
	n["rvx_a1_s"] = { "who": "auren", "t": "My two come straight home at dusk now, every night. I wanted that so badly. I didn't know it would feel like this.", "to": "" }
	n["rvx_auren3"] = { "branch": [["halcyon==duet", "rvx_a3_d"], ["halcyon==bridge", "rvx_a3_b"], ["", "rvx_a3_s"]] }
	n["rvx_a3_d"] = { "who": "auren", "t": "It's still the loveliest sound I've ever heard. I stand at my rail at dusk and I'm not frightened any more. Out of tune, but not frightened.", "to": "" }
	n["rvx_a3_b"] = { "who": "auren", "t": "My eldest talks to it now. I asked her what about. She said 'manners'.", "to": "" }
	n["rvx_a3_s"] = { "who": "auren", "t": "It's very quiet. I sleep. I stand at my rail at dusk anyway, out of habit, listening to nothing.", "to": "" }
	n["rvx_corrin"] = { "branch": [["halcyon==duet", "rvx_co_d"], ["halcyon==bridge", "rvx_co_b"], ["", "rvx_co_s"]] }
	n["rvx_co_d"] = { "who": "corrin", "t": "We go to the dock together now, the whole loft. I sing the four notes, badly. Pipit is very patient with me.", "to": "" }
	n["rvx_co_b"] = { "who": "corrin", "t": "I sleep through the night. I finished the harness. She goes down every morning on its line, and comes back up at noon, and I've stopped counting twice.", "to": "" }
	n["rvx_co_s"] = { "who": "corrin", "t": "Pipit hums under her blanket. I pretend I can't hear. I asked for the quiet. I keep asking myself why.", "to": "" }
	n["rvx_tuck"] = { "branch": [["halcyon==duet", "rvx_tu_d"], ["halcyon==bridge", "rvx_tu_b"], ["", "rvx_tu_s"]] }
	n["rvx_tu_d"] = { "who": "tuck", "t": "The two loops on my chart are back in step. I've stopped drawing the second one in pencil.", "to": "" }
	n["rvx_tu_b"] = { "who": "tuck", "t": "Twenty down. Twenty up. Sorrel counts them down, I count them up, and I check twice. I will always check twice.", "to": "" }
	n["rvx_tu_s"] = { "who": "tuck", "t": "The second loop on my chart drifts a little further out of step every month. I've started drawing it in pencil.", "to": "" }
	n["rvx_ngate"] = { "who": "sys", "t": "The north gate. Beyond it, where the Glass Field was, the North Foundry: forty acres of brass, lit orange, working three shifts. The gate is locked to anyone without a pass.", "to": "" }
	n["rvx_vey2"] = { "branch": [["kiln==names", "rvx_vey2_n"], ["kiln==reading", "rvx_vey2_r"], ["kiln==year", "rvx_vey2_y"], ["kiln==alone", "rvx_vey2_a"], ["", "rvx_vey2_p"]] }
	n["rvx_vey2_n"] = { "who": "vey2", "t": "There's no foundry. There's a field of names. My son cut forty of them. He comes home quiet now. I let him.", "to": "" }
	n["rvx_vey2_r"] = { "who": "vey2", "t": "The pour's 'pending inquiry'. My son's on half wages and won't speak to his grandfather. Everybody in this city is half of something now.", "to": "" }
	n["rvx_vey2_y"] = { "who": "vey2", "t": "The pour's stopped, for 'a fault in the footing'. Everybody knows what the fault is. Nobody says it at dinner. Yet.", "to": "" }
	n["rvx_vey2_a"] = { "who": "vey2", "t": "A smaller foundry, in the end. Fewer places. My son got one. The people from the tunnels live two streets over now. We wave. It's very polite.", "to": "" }
	n["rvx_vey2_p"] = { "who": "vey2", "t": "The North Foundry's open. Two thousand places. My son works the night pour. ...He's stopped calling it empty land. I haven't asked him why.", "to": "" }
	n["rvx_vey3"] = { "branch": [["kiln==names", "rvx_vey3_n"], ["kiln==reading | kiln==year | kiln==alone", "rvx_vey3_r"], ["kiln==assembly", "rvx_vey3_a"], ["kiln==exodus", "rvx_vey3_x"], ["", "ek_vey_3"]] }
	n["rvx_vey3_n"] = { "who": "vey", "t": "There are two steles in the square now. I lay a stone at both. I've started reading the second one first.", "to": "" }
	n["rvx_vey3_r"] = { "who": "vey", "t": "I laid my stone on Flow Day, same as ever. Under the old words, somebody had painted: ASK THEM. I didn't wash it off.", "to": "" }
	n["rvx_vey3_a"] = { "who": "vey", "t": "A letter from your Coalition says there were people under the Glass Field. I laid my stone anyway. I didn't know what else to do with my hands.", "to": "" }
	n["rvx_vey3_x"] = { "who": "vey", "t": "I saw them walk out of the cliff. Two hundred of them, in daylight. I laid my stone at the stele afterwards, and then I took it back. It felt like a lie.", "to": "" }
	n["rvx_halane"] = { "branch": [["kiln==names", "rvx_hal_n"], ["kiln==reading", "rvx_hal_r"], ["kiln==alone", "rvx_hal_a"], ["kiln==year", "rvx_hal_y"], ["kiln==assembly", "rvx_hal_s"], ["kiln==exodus", "rvx_hal_x"], ["", "rvx_hal_w"]] }
	n["rvx_hal_n"] = { "who": "halane", "t": "Four thousand one hundred and twelve names. I have read every one of them aloud. It took nine days. Go and read them, Ambassador. It is what they are for.", "to": "" }
	n["rvx_hal_r"] = { "who": "halane", "t": "Half my city calls it forgery. The other half calls me a coward for letting them. Both are right about something. I am still Speaker. I am trying to deserve it.", "to": "" }
	n["rvx_hal_a"] = { "who": "halane", "t": "They live in our houses now, cared for. Their Keeper does not visit me. I understand why. I would like not to.", "to": "" }
	n["rvx_hal_y"] = { "who": "halane", "t": "I go north every morning with bread. Dren comes out. We do not say much. I asked for a year. I think I shall need longer, and I think I shall be given it.", "to": "" }
	n["rvx_hal_s"] = { "who": "halane", "t": "Your Assembly's finding came. We held the inquiry. There was nothing left to inspect. I find I cannot stop thinking about what 'nothing left' means.", "to": "" }
	n["rvx_hal_x"] = { "who": "halane", "t": "Two hundred people walked out of our cliff and onto a Coalition ship. We had been told they were gone. I still lay the wreath. I no longer know whom it is for.", "to": "" }
	n["rvx_hal_w"] = { "who": "halane", "t": "Ambassador! The North Foundry runs three shifts. Two thousand places. You must come and see a pour. It is the finest thing we have ever made.", "to": "" }
	n["rvx_brannoc"] = { "branch": [["kiln==exodus", "rvx_bran_x"], ["kiln==names | kiln==reading | kiln==year", "rvx_bran_o"], ["", "rvx_bran_p"]] }
	n["rvx_bran_x"] = { "who": "brannoc", "t": "They're gone. Off-world, on your people's ship. I took bread to the cliff on the usual day anyway, and stood there a while.", "to": "" }
	n["rvx_bran_o"] = { "who": "brannoc", "t": "I still take bread north after every shift. These days I don't have to hide the sack.", "to": "" }
	n["rvx_bran_p"] = { "who": "brannoc", "t": "I still take bread north after every shift. The walk's longer now. You go the long way round the foundry fence.", "to": "" }
	n["rvx_pell"] = { "who": "pell", "t": "You came BACK. Is your sky still blue? Did you bring any? Tutor Ime says I can't ask that. I asked anyway.", "to": "" }
	n["rvx_ime"] = { "branch": [["kiln==names", "rvx_ime_n"], ["k_ime==teach", "rvx_ime_t"], ["", "rvx_ime_c"]] }
	n["rvx_ime_n"] = { "who": "ime", "t": "I wrote the lesson for the second stele. The children are asked which one they believe, and why. Most get it wrong the first time. So did I.", "to": "" }
	n["rvx_ime_t"] = { "who": "ime", "t": "I teach the map with the line moved now. The children ask why it moved. I tell them. It takes a whole term, and it should.", "to": "" }
	n["rvx_ime_c"] = { "who": "ime", "t": "I still teach 'chose'. Some days I say the word more quietly than others. The beads are still on the shelf at home.", "to": "" }
	n["rvx_coss"] = { "branch": [["k_order", "rvx_coss_o"], ["", "rvx_coss_s"]] }
	n["rvx_coss_o"] = { "who": "coss", "t": "The Order is under glass by the door now. People come in and read it. I sit beside it. Somebody should.", "to": "" }
	n["rvx_coss_s"] = { "who": "coss", "t": "The sealed shelf is still sealed. I dust it. For sixty years I dusted it without thinking. I think now.", "to": "" }
	n["rvx_surveyor"] = { "branch": [["kiln==names", "rvx_sur_n"], ["kiln==year", "rvx_sur_y"], ["", "rvx_sur_r"]] }
	n["rvx_sur_n"] = { "who": "vey2", "t": "Mind the cuts! Every one's a name. I came out here to level this field. Now I check the spelling.", "to": "" }
	n["rvx_sur_y"] = { "who": "vey2", "t": "The stakes are still in. Nobody's pulled them and nobody's poured. I come out and count them, mornings. Same number every time.", "to": "" }
	n["rvx_sur_r"] = { "who": "vey2", "t": "'Pending inquiry', says the notice. I've been pending for months. It's a lovely field to stand in, if you don't think about what's under it.", "to": "" }
	n["rvx_dren"] = { "branch": [["kiln==names", "rvx_dren_n"], ["kiln==year", "rvx_dren_y"], ["", "rvx_dren_r"]] }
	n["rvx_dren_n"] = { "who": "dren", "t": "I cut my grandmother's name myself. Asha checked the spelling. Twice. I'm choosing to find that funny.", "to": "" }
	n["rvx_dren_y"] = { "who": "dren", "t": "The Speaker comes every morning. I go out. We don't say much. I haven't decided anything. She hasn't asked me to. That's the only reason I keep going out.", "to": "" }
	n["rvx_dren_r"] = { "who": "dren", "t": "Some of them bring bread now. Some of them spit. Most nights I don't open the head-gate in my head any more. Most nights.", "to": "" }
	n["rvx_ket"] = { "who": "ket", "t": "I told it once, and you wrote it down. Now their children come and ask me for it. I tell them to go and read it. That was the point.", "to": "" }
	n["rvx_sw"] = { "who": "sw", "t": "You again. The Keeper says you may sit. So sit.", "to": "" }
	n["rvx_mim"] = { "who": "mim", "t": "I write one line on the big slate every morning now. Short ones. My hand still shakes. The words don't.", "to": "" }
	n["rvx_orrel"] = { "branch": [["oum==wrong & u_wrong==salt", "rvx_orrel_c"], ["", "rvx_orrel_o"]] }
	n["rvx_orrel_c"] = { "who": "orrel", "t": "The new pans are closed. I rake the old ones anyway, mornings. Habit. The hands want something to do.", "to": "" }
	n["rvx_orrel_o"] = { "who": "orrel", "t": "The new pans are full. I sell salt to the next shore now, and I've raised the price. I'm told that's what traders do. I still sit on the third bench in the evenings.", "to": "" }
	n["rvx_oumi1"] = { "who": "oumi", "t": "You came back! I told everyone you would. Nobody bet against me, which was disappointing.", "to": "" }
	n["rvx_oumi2"] = { "branch": [["oum==hood | oum==own", "rvx_oumi2_g"], ["oum==dark", "rvx_oumi2_d"], ["", "rvx_oumi2_o"]] }
	n["rvx_oumi2_g"] = { "who": "oumi2", "t": "My neighbour and I dry our fish in the middle of the rack again. Now we argue about whose hood is straighter. A much better argument.", "to": "" }
	n["rvx_oumi2_d"] = { "who": "oumi2", "t": "The Keeper won, they say. My neighbour won't say who lost. We still dry our fish at opposite ends of the rack.", "to": "" }
	n["rvx_oumi2_o"] = { "who": "oumi2", "t": "We share the rack again. Nobody's for anybody now. The water's fine. Something's missing and I can't say what.", "to": "" }
	n["rvx_oumi3"] = { "branch": [["oum==dark", "rvx_oumi3_d"], ["", "eu_oumi_3"]] }
	n["rvx_oumi3_d"] = { "who": "oumi", "t": "The lamps are down. The fish are back to their old manners, so I'm back to mine. It's a fair fight again.", "to": "" }
	n["rvx_tavi"] = { "branch": [["oum==hood | oum==own", "rvx_tavi_g"], ["oum==dark", "rvx_tavi_d"], ["oum==gift", "rvx_tavi_p"], ["oum==hood_half", "rvx_tavi_h"], ["", "rvx_tavi_v"]] }
	n["rvx_tavi_g"] = { "who": "tavi", "t": "Eleven readers became thirty. Under the hoods the light falls on the slates and nowhere else, and the pool behind the school is bright again. I can see both from my desk.", "to": "" }
	n["rvx_tavi_d"] = { "who": "tavi", "t": "We meet at dusk while the light lasts. A quarter of an hour, at midsummer. Eleven readers. Eleven is not nothing. I tell them that every day, and some days I believe it.", "to": "" }
	n["rvx_tavi_p"] = { "who": "tavi", "t": "The lamps burn all night and nobody minds. Forty readers. The pool behind the school has gone dark. I don't look at it. I know I should look at it.", "to": "" }
	n["rvx_tavi_h"] = { "who": "tavi", "t": "Half the hoods slip, and half my students blame the other half. We read anyway. Reading is the one thing in Lowtide nobody argues about.", "to": "" }
	n["rvx_tavi_v"] = { "who": "tavi", "t": "We read under the Meridian's lamps now. The light is rented. The words aren't. I keep telling them that.", "to": "" }
	n["rvx_ishe"] = { "who": "ishe", "t": "I tell the story of the cloth to anyone who'll sit still. It gets better every time. You come off very well in some versions. Not all.", "to": "" }
	n["rvx_kesh"] = { "who": "sys", "t": "Factor Kesh's tent, folded and roped. A card on the pole: 'Gone to a better margin. Do write.'", "to": "" }
	n["rvx_okafor"] = { "branch": [["verdance==recognised & vd_shaky & !vd_upheld", "rvx_ok_a"], ["verdance==recognised", "rvx_ok_r"], ["", "rvx_ok_s"]] }
	n["rvx_ok_a"] = { "who": "okafor", "t": "Under appeal. I've gone back to the very first file and started again. Clean data this time. Nobody in frame. Nobody.", "to": "" }
	n["rvx_ok_r"] = { "who": "okafor", "t": "Thirty-four patterns. The newest one they made up themselves, for Ansah. I recorded it once and then deleted it. Some things you just learn.", "to": "" }
	n["rvx_ok_s"] = { "who": "okafor", "t": "Ten years, undetermined. I'd like to get there before somebody else decides for me. I've gone back to the first file.", "to": "" }
	n["rvx_lindholm"] = { "branch": [["verdance==recognised", "rvx_li_r"], ["", "rvx_li_s"]] }
	n["rvx_li_r"] = { "who": "lindholm", "t": "Guests, on paper. I keep my sample kit packed and I never open it. It's a strange kind of discipline. I'm told it's called manners.", "to": "" }
	n["rvx_li_s"] = { "who": "lindholm", "t": "'Undetermined. Do not disturb.' I've had it printed on a card for my bunk. Efua didn't laugh. Then she asked for one.", "to": "" }
	n["rvx_tent"] = { "who": "sys", "t": "Squares in the grass where the blue tent stood. The Meridian's surveyor has gone.", "to": "" }
	return n
