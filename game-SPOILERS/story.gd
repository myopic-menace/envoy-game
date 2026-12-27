extends RefCounted





const WHO := {
	"buoy": ["Lane Control", "", 0.9, "r"], "drone": ["Delivery", "", 1.35, "r"], "host": ["Lines Are Open", "", 1.1, "h"], "caravan": ["A Small Old Ship", "", 1.05, "h"],
	"tiny": ["A Very Small Voice", "", 1.7, "h"], "wee": ["Somebody Small", "", 1.6, "h"], "keeperl": ["Farthing Light", "", 0.72, "h"],
	"sys": ["", "", 0.0, ""], "quill": ["Quill", "quill", 1.0, "r"], "pim": ["Pim", "pim", 1.32, "h"],
	"hale": ["Proctor Hale", "hale", 0.74, "h"], "ok": ["Director Okonkwo", "okonkwo", 0.96, "h"],
	"lind": ["Assessor Lindqvist", "lindqvist", 1.08, "h"], "ines": ["Ines Varga", "ines", 1.18, "h"],
	"tomas": ["Tomas Adeyemi", "tomas", 0.9, "h"], "arch": ["Archivist Brandt", "brandt", 0.7, "h"],
	"bex": ["Bex", "bex", 1.12, "h"], "keeper": ["Groundskeeper", "keeper", 0.66, "h"], "dara": ["Dara", "citizen_a", 1.24, "h"],
	"oskar": ["Oskar", "oskar", 0.86, "h"], "juno": ["Juno", "juno", 1.3, "h"], "kid": ["Small Visitor", "citizen_d", 1.7, "h"],
	"parent": ["Visitor", "citizen_b", 1.1, "h"], "cook": ["Cook", "cook", 0.62, "h"], "c1": ["Candidate Reyes", "reyes", 1.2, "h"],
	"c2": ["Candidate Moreau", "moreau", 0.82, "h"], "insp": ["Visitor", "citizen_c", 0.78, "h"],
	"odile": ["Instructor Odile", "odile", 0.98, "h"],
	"kiran": ["Kiran Vale", "peer_man", 0.84, "h"], "noor": ["Noor Halabi", "peer_woman", 1.16, "h"],
	"tii": ["Speaker Tii-Vess", "tii_vess", 1.12, "i"], "wen": ["Old Wen", "old_wen", 0.8, "i"], "rill": ["Rill", "rill", 0.98, "i"],
	"sisi": ["Sisi", "sisi", 1.5, "i"], "ilu": ["Ilu", "ilu_citizen", 1.22, "i"], "ilu2": ["Ilu", "ilu_citizen", 0.92, "i"],
	"thond": ["First Measurer Thond", "thond", 0.78, "k"], "baru": ["Archivist Baru", "baru", 0.92, "k"], "orrin": ["Orrin", "orrin", 1.34, "k"],
	"dagh": ["Keeper Dagh", "dagh", 0.68, "k"], "korr": ["Korr", "korr_citizen", 0.86, "k"], "hesk": ["Elder Hesk", "korr_citizen", 0.6, "k"],
	"maren": ["Maren Ostrow", "maren", 0.72, "h"], "sael": ["Factor Sael", "sael", 0.9, "v"],
	"sennah": ["Keeper Sennah", "sennah", 0.74, "o"], "tavi": ["Tavi", "tavi", 1.1, "o"], "dab": ["Dab", "dab", 1.6, "o"], "ishe": ["Ishe", "ishe", 0.86, "o"],
	"orrel": ["Orrel", "orrel", 0.66, "o"], "mim": ["Mim", "mim", 1.26, "o"], "dabp": ["Dab's parent", "dab_parent", 0.94, "o"],
	"ovessa": ["Matron Ovessa", "ovessa", 0.86, "a"], "corrin": ["Corrin", "corrin", 0.8, "a"], "pipit": ["Pipit", "pipit", 1.75, "a"], "sorrel": ["Sorrel", "sorrel", 1.2, "a"],
	"tuck": ["Harbourmaster Tuck", "tuck", 0.7, "a"], "quillon": ["Scholar Quillon", "quillon", 1.05, "a"], "orlo": ["Factor Orlo", "orlo", 1.18, "v"],
	"auren": ["Auren", "auren_citizen_a", 1.0, "a"], "auren2": ["Auren", "auren_citizen_b", 0.92, "a"], "choir": ["The Choir", "choir", 0.5, "c"],
	"bolo": ["Grand Marshal Bolo", "grand_marshal", 0.6, "j"], "wamba": ["Head Judge Wamba", "judge_wamba", 0.82, "j"], "odo": ["Chef Odo", "chef", 0.7, "j"], "tully": ["Tully", "racer", 1.05, "j"],
	"jubb": ["Jubb", "jubb_citizen_a", 0.8, "j"], "jubb2": ["Jubb", "jubb_citizen_b", 0.92, "j"], "tik": ["Speaker Tik", "elder_nim", 0.8, "n"], "fenn": ["Fenn", "nim_engineer", 1.1, "n"],
	"nimkid": ["Dot", "nim_child", 1.4, "n"], "bix": ["Bix", "nim_citizen_b", 1.0, "n"], "nim": ["Nim", "nim_citizen_a", 1.05, "n"], "nim2": ["Nim", "nim_citizen_b", 0.95, "n"], "vesh": ["Factor Vesh", "rival", 0.94, "v"],
	"ansah": ["Dr Ansah", "dr_ansah", 0.9, "h"], "lindholm": ["Dr Lindholm", "dr_lindholm", 0.8, "h"], "okafor": ["Ngozi Okafor", "okafor", 1.14, "h"], "bao": ["Bao", "old_bao", 0.72, "h"], "thane": ["Surveyor Thane", "varr_surveyor", 0.88, "v"],
	"halima": ["Halima Diallo", "relay_keeper", 0.78, "h"], "tobias": ["Tobias Kell", "brink_founder", 0.64, "h"], "astrid": ["Astrid Kell", "brink_daughter", 1.1, "h"], "ravi": ["Dr Menon", "brink_medic", 0.9, "h"], "sol": ["Sol", "brink_child", 1.6, "h"],
	"dolores": ["Dolores Reyes", "ember_foreman", 0.86, "h"], "lune": ["Factor Lune", "ember_clerk", 1.02, "v"], "kwame": ["Kwame", "ember_miner", 0.95, "h"], "miner": ["Miner", "ember_miner", 0.8, "h"],
	"osei": ["Chief Osei", "station_chief", 0.9, "h"], "petrov": ["Dock Officer Petrov", "dock_officer", 0.74, "h"], "anouk": ["Anouk", "c_botanist", 1.2, "h"], "thessaly": ["Envoy Thessaly", "varr_envoy", 0.8, "v"],
	"maris": ["Auctioneer Maris", "varr_auctioneer", 0.7, "v"], "ilve": ["Clerk Ilve", "varr_clerk", 1.24, "v"], "kesh2": ["Factor Kesh", "kesh", 1.04, "v"],
	"mags": ["Old Mags", "drifter_boss", 0.7, "h"], "tumm": ["Tumm", "drifter_mechanic", 1.3, "j"], "otti": ["Otti", "drifter_cook", 0.84, "h"], "flea": ["Flea", "drifter_kid", 1.6, "h"], "wynn": ["Wynn", "smuggler", 0.92, "h"],
	"speaker": ["Speaker Adeyemi", "speaker_adeyemi", 0.82, "h"], "voss": ["Delegate Voss", "delegate_voss", 0.8, "h"], "tanaka": ["Delegate Tanaka", "delegate_tanaka", 1.1, "h"], "ruiz": ["Delegate Ruiz", "delegate_ruiz", 1.0, "h"],
	"clerk": ["Clerk of the Assembly", "clerk_of_assembly", 1.3, "h"], "press": ["Imogen Reyes", "journalist", 1.14, "h"], "vguard": ["Vault Guard", "vault_guard", 0.72, "h"], "sato": ["Bronagh Sato", "old_ambassador", 0.98, "h"],
	"sefa": ["Sefa Tuilagi", "mentee", 0.88, "h"], "mum": ["Mum", "mother", 1.06, "h"], "dad": ["Dad", "father", 0.78, "h"],
	"tkeeper": ["The Keeper", "t_keeper", 0.5, "c"], "sefa2": ["Sefa Tuilagi", "sefa_field", 0.88, "h"],
	"knocked": ["Knocked", "went_knocked", 1.0, "w"], "swept": ["Swept", "went_swept", 0.72, "w"], "mended": ["Mended", "went_mended", 0.86, "w"], "notyet": ["Not Yet", "went_notyet", 1.5, "w"],
	"muro": ["Captain Muro", "hadal_muro", 0.8, "b"], "ansa": ["Engineer Ansa", "hadal_ansa", 1.15, "b"], "teck": ["Objector Teck", "hadal_teck", 0.96, "b"], "lio": ["Objector Lio", "hadal_lio", 1.06, "b"],
	"gerald": ["Gerald", "tug_gerald", 0.78, "m"], "magn": ["Magnificent", "tug_magnificent", 1.45, "m"], "lunch": ["Lunch", "tug_lunch", 1.12, "m"], "wick": ["Wick", "wick", 1.0, "l"],
	"tuned": ["Stay Tuned", "hb_tuned", 0.8, "d"], "meanwhile": ["Meanwhile", "hb_meanwhile", 1.16, "d"], "asyou": ["As You Know", "hb_asyou", 0.9, "d"], "crackle": ["Crackle", "hb_crackle", 1.5, "d"],
	"luckily": ["Luckily", "ck_luckily", 0.82, "e"], "onlyjust": ["Only Just", "ck_onlyjust", 1.42, "e"], "wellk": ["All Being Well", "ck_well", 0.62, "e"], "newone": ["Someone New", "ck_newone", 1.6, "e"],
	"doris": ["Doris", "wk_doris", 1.22, "m"], "monday": ["Monday", "wk_monday", 0.62, "m"], "nineteen": ["Unit Nineteen", "wk_nineteen", 0.94, "m"],
	"perhaps": ["Perhaps", "wk_nineteen", 0.94, "m"], "onpurpose": ["On Purpose", "ck_newone", 1.6, "e"], "gotit": ["Got It", "ck_newone", 1.68, "e"], "anyway": ["Anyway", "ck_newone", 1.52, "e"],
	"carried": ["Carried", "went_notyet", 1.46, "w"], "maderoom": ["Made Room", "went_notyet", 1.46, "w"], "held": ["Held", "went_notyet", 1.36, "w"],
	"opk": ["Outpost Keeper", "citizen_a", 1.0, "h"],
	"halane": ["Speaker Halane", "halane", 1.0, "y"], "coss": ["Warden Coss", "coss", 0.7, "y"], "ime": ["Tutor Ime", "ime", 1.12, "y"], "pell": ["Pell", "pell", 1.7, "y"],
	"brannoc": ["Brannoc", "brannoc", 0.8, "y"], "vey": ["Vey", "concord_citizen", 1.05, "y"], "vey2": ["Vey", "concord_citizen", 0.88, "y"],
	"asha": ["Keeper Asha", "asha", 0.84, "y"], "dren": ["Dren", "dren", 0.95, "y"], "luma": ["Luma", "luma", 1.8, "y"], "ket": ["Elder Ket", "sootwalker_elder", 0.66, "y"], "sw": ["Sootwalker", "sootwalker_citizen", 0.92, "y"],
	"oumi": ["Oumi", "oumi_citizen", 1.0, "o"], "oumi2": ["Oumi", "oumi_citizen", 0.8, "o"], "kesh": ["Factor Kesh", "kesh", 1.04, "v"],
}

const Sedge = preload("res://story_sedge.gd")
const Oum = preload("res://story_oum.gd")
const Kiln = preload("res://story_kiln.gd")
const Halcyon = preload("res://story_halcyon.gd")
const Gala = preload("res://story_gala.gd")
const Verdance = preload("res://story_verdance.gd")
const Small = preload("res://story_small.gd")
const Stations = preload("res://story_stations.gd")
const Earth = preload("res://story_earth.gd")
const After = preload("res://story_after.gd")
const Tessera = preload("res://story_tessera.gd")
const Went = preload("res://story_went.gd")
const Reach = preload("res://story_reach.gd")
const Weekend = preload("res://story_weekend.gd")
const Clinker = preload("res://story_clinker.gd")
const Harbour = preload("res://story_harbour.gd")
const Leaving = preload("res://story_leaving.gd")
const Way = preload("res://story_way.gd")
const Try = preload("res://story_try.gd")
const Quarter = preload("res://story_quarter.gd")
const Again = preload("res://story_again.gd")
const Round = preload("res://story_round.gd")
const Den = preload("res://story_den.gd")
const Log = preload("res://story_log.gd")
const Kept = preload("res://story_kept.gd")
const Improved = preload("res://story_improved.gd")
const Aside = preload("res://story_aside.gd")
const Gallery = preload("res://story_gallery.gd")
const Supper = preload("res://story_supper.gd")
const Wren = preload("res://story_wren.gd")
const Home = preload("res://story_home.gd")

static func world_ending(w: String, s: Dictionary) -> Dictionary:
	if w == "oum":
		return Oum.ending(s)
	if w == "kiln":
		return Kiln.ending(s)
	if w == "halcyon":
		return Halcyon.ending(s)
	if w == "gala":
		return Gala.ending(s)
	if w == "verdance":
		return Verdance.ending(s)
	if w in Small.PLACES:
		return Small.ending(w, s)
	if w in Stations.PLACES:
		return Stations.ending(w, s)
	if w in Earth.PLACES:
		return Earth.ending(w, s)
	if w in Tessera.PLACES:
		var e: Dictionary = Tessera.ending(w, s)
		# The big worlds and then the small ones, just before the last two cards.
		var cards: Array = e["cards"]
		for bit in Kept.cards(s) + Supper.echo(s) + Again.echo(s) + Quarter.echo(s):
			cards.insert(cards.size() - 2, bit)
		return e
	if w in Went.PLACES:
		return Went.ending(w, s)
	if w in Reach.PLACES:
		return Reach.ending(w, s)
	if w in Weekend.PLACES:
		return Weekend.ending(w, s)
	if w in Clinker.PLACES:
		return Clinker.ending(w, s)
	if w in Harbour.PLACES:
		return Harbour.ending(w, s)
	return Sedge.ending(s)

const INTRO := [
	["It is the year 2731. Earth has been at peace for three centuries, and has decided that peace is not something to keep to itself.", "title"],
	["The United Human Coalition's Outreach Service sends ambassadors to worlds that ask for one. One ambassador. One ship. No fleet behind them.", "title"],
	["A message home takes nineteen days. An answer takes nineteen more. So the Service does not send instructions. It sends people it trusts, and lets them decide.", "space_transit"],
	["Twelve candidates have finished four years at the Cradle Campus, in the Rift Valley, where people first stood up and looked at the sky.", "campus_dawn"],
	["Today is Selection Day. You are one of the twelve.", "campus_dawn"],
]

const HOME := { "earth": "the Mississippi wetlands", "mars": "Tharsis, on Mars", "belt": "a hauler in the Belt", "luna": "Tycho, on Luna" }

static func fmt(t: String, s: Dictionary) -> String:
	if t.find("{") < 0:
		return t
	if t.find("{line}") >= 0:
		t = t.replace("{line}", "'" + str(Wren.LINES.get(str(s.get("sup_line", "")), "")) + "'")
	if t.find("{hb_who}") >= 0:
		t = t.replace("{hb_who}", str(Again.Friday.WHO.get(str(s.get("hb_who", "goose")), ["", "a goose"])[1]))
	if t == "{star_big}":
		return Kept.star_big(s)
	if t == "{star_small}":
		return Kept.star_small(s)
	if t.begins_with("{slate:"):
		return Den.slate(s, t.substr(7).trim_suffix("}"))
	if t.find("{pack_note}") >= 0:
		t = t.replace("{pack_note}", " There's a second locker, next to it. The notice on the door says 'DO NOT', in very neat capitals." if int(s.get("mg_pack", 0)) >= 9 else "")
	return t.replace("{home}", HOME.get(str(s.get("origin", "earth")), "Earth")).replace("{name}", str(s.get("name", "Ev")))

static func missions() -> Dictionary:
	return {
		"rankings": { "title": "Selection Day", "text": "The final rankings are posted on the board by the fountain, in the middle of campus. Everyone will be there." },
		"hall": { "title": "Stand before the Board", "text": "The Selection Board sits in the Great Hall, at the north end of campus. Candidates go in when they are ready. Once you go in, the morning is over, so finish anything you want to finish first." },
		"tomas": { "opt": true, "steps": ["sawB", "sawLog"], "title": "Tomas's dying bed", "text": "Tomas Adeyemi's thesis specimens are in the greenhouse, south-east of the fountain. One of three beds is dying and he doesn't know why." },
		"ines": { "opt": true, "steps": ["knows_ines"], "done": "ines | vault_told", "until": "interviewed", "title": "Two in the morning", "text": "Someone used a candidate's key to enter the Archive vault last night. Archivist Brandt hasn't reported it yet." },
		"wren": { "title": "The Wren", "text": "Your ship is on the landing field, in the south-east corner of campus. Quill is waiting. So is everything else." },
		"launch": { "steps": ["relic_set"], "title": "First light", "text": "Look around your ship. When you're ready, take the helm." },
	}

# People who are written up in the Codex the first time they speak, wherever that is.
const KNOWN := { "bolo": "g_p_bolo", "ovessa": "h_p_ovessa", "dagh": "p_dagh", "baru": "p_baru", "ok": "p_ok", "hale": "p_hale", "kiran": "p_kiran", "noor": "p_noor", "lind": "p_lind", "anouk": "cs_p_anouk", "flea": "mr_p_flea", "otti": "mr_p_otti", "sol": "bk_p_sol", "nimkid": "g_p_dot" }

static func journal() -> Dictionary:
	return {
		"w_earth": { "cat": "Worlds", "world": "Sol", "title": "Earth", "text": "Home. At peace for three hundred years. The Cradle Campus in the Rift Valley trains the Outreach Service's ambassadors: twelve candidates a year, and never as many ships as candidates." },
		"p_pim": { "cat": "People", "world": "Earth", "title": "Pim", "text": "Your roommate for four years. Ranked ninth of twelve and entirely at peace with it. Plans to teach." },
		"p_hale": { "cat": "People", "world": "Earth", "title": "Proctor Hale", "text": "Teaches field ethics. Served eleven years as an ambassador. Believes the Service's first duty is to people in danger, whoever governs them." },
		"p_ok": { "cat": "People", "world": "Earth", "title": "Director Okonkwo", "text": "Director of the Outreach Service. Tends the flowers at the Quiet Wall herself. Believes an ambassador should arrive slowly, and say less than they know. Thinks better with her hands in a flowerbed." },
		"p_lind": { "cat": "People", "world": "Earth", "title": "Assessor Lindqvist", "text": "The Assembly's assessor. Reads everything, including the footnotes, and asks what isn't in it. Hard to please, and harder to fool. Has been known to approve of people, off the record." },
		"p_ines": { "cat": "People", "world": "Earth", "title": "Ines Varga", "text": "Brilliant, exacting, and certain the Service's public history of Asterion leaves something out.", "more": [["seen_board", "Ranked first of twelve."]] },
		"p_tomas": { "cat": "People", "world": "Earth", "title": "Tomas Adeyemi", "text": "Ranked seventh. A xenobotanist who talks to his plants and apologises to them when they die." },
		"p_quill": { "cat": "People", "world": "Wren", "title": "Quill", "text": "A survey unit, eighty-one years in service. Has flown with four ambassadors before you. Dry. Observant. Has opinions about topiary." },
		"p_bex": { "cat": "People", "world": "Earth", "title": "Bex", "text": "Flight technician. Has rebuilt the Wren's drive twice and refers to the ship as 'her' and to ambassadors as 'cargo that talks'." },
		"r_rank": { "cat": "Records", "world": "Earth", "title": "Final rankings", "text": "1. Varga, I.   2. You.   3. Moreau, E.   4. Reyes, C.   ...   7. Adeyemi, T.   9. Pim.   Posted beneath: 'Postings available this year: ONE.'" },
		"r_asterion": { "cat": "Records", "world": "Asterion", "title": "The Asterion Contact", "text": "Public record. Two hundred years ago the Coalition met another people for the first time, on Asterion, and gave them everything it could carry. It did not go well. The Outreach Service was founded in the years after. One section of the record is sealed." },
		"r_asked": { "cat": "Records", "world": "Asterion", "title": "Asterion: the sealed line", "text": "Told to every ambassador on the day they are sworn, and to no one else: 'In the ninth year, the Asterians asked us to go. We stayed, because we believed we were helping.'" },
		"r_wall": { "cat": "Records", "world": "Earth", "title": "The Quiet Wall", "text": "A memorial on campus. It carries no human names. It lists the cities of Asterion, in their own script, as they were before we came." },
		"r_requests": { "cat": "Records", "world": "Wren", "title": "Open requests", "text": "OUM (Lowtide): 'Our water is forgetting how to be water.'\nSEDGE: 'Two cities share one river. Each has asked you to tell the other to stop.'\nGALA: 'We are told we may win if we are taller. Please send someone tall.'\nKILN: 'We do not need help. We need a witness.'\nHALCYON DEEP: 'Something below us is singing. Our children have started singing back.'" },
		"a_rubbing": { "cat": "Artifacts", "world": "Earth", "title": "Ines's rubbing", "text": "A thesis page signed I.V. On the back, a charcoal rubbing of a carved glyph: a spiral that closes into something like an eye. A note in the margin: 'NOT Asterian. Older. Why is it in OUR vault?'" },
		"a_relic": { "cat": "Artifacts", "world": "Asterion", "title": "Asterion fragment", "text": "A thumb-sized piece of dark glass, cut from the relic humanity carried home from Asterion. One travels with every ambassador. It is carved with part of a spiral. Director Okonkwo: 'We have never found what it belongs to. One of you might.'" },
		"p_kiran": { "cat": "People", "world": "Earth", "title": "Kiran Vale", "text": "Your friend since the first week, when the three of you got lost in the hedge garden together. Ranked fifth. Calm, quietly funny, and happiest with his hands on a ship's controls. Bound for the Courier Corps." },
		"p_noor": { "cat": "People", "world": "Earth", "title": "Noor Halabi", "text": "Your friend since the first week. Ranked sixth. A linguist who says exactly what she thinks, usually before she's finished thinking it. The Survey Office wants her for first-contact follow-up." },
		"s_human": { "cat": "Species", "world": "Sol", "title": "Humans", "text": "Bipedal, social, stubborn. Three centuries without a war. Still argue about almost everything, which the Coalition's founders considered the point." },
	}

static func hint(s: Dictionary) -> String:
	if s.has("lv"):
		return Leaving.hint(s)
	if str(s.get("loc", "")) == "sedge":
		return Sedge.hint(s)
	if str(s.get("loc", "")) == "oum":
		return Oum.hint(s) + (" And Dab's down by the landing, in rather a lot of hats, hoping to be asked." if s.get("u_greeted", false) and not s.has("mg_hats") and (s.get("u_dab_shore", false) or not s.get("u_rested", false)) else "")
	if str(s.get("loc", "")) == "kiln":
		return Kiln.hint(s) + (" And the child at the school has chalk up to both elbows, and would like somebody to ask why." if s.get("k_met_pell", false) and not s.has("mg_floor") and not s.has("kiln") else "")
	if str(s.get("loc", "")) == "halcyon":
		return Halcyon.hint(s)
	if str(s.get("loc", "")) == "gala":
		return Gala.hint(s)
	if str(s.get("loc", "")) == "verdance":
		return Verdance.hint(s)
	if str(s.get("loc", "")) in Small.PLACES:
		return Small.hint(s)
	if str(s.get("loc", "")) in Stations.PLACES:
		return Stations.hint(s)
	if str(s.get("loc", "")) in Earth.PLACES:
		return Earth.hint(s)
	if str(s.get("loc", "")) in Tessera.PLACES:
		return Tessera.hint(s)
	if str(s.get("loc", "")) in Went.PLACES:
		return Went.hint(s)
	if str(s.get("loc", "")) in Reach.PLACES:
		return Reach.hint(s)
	if str(s.get("loc", "")) in Weekend.PLACES:
		return Weekend.hint(s)
	if str(s.get("loc", "")) in Clinker.PLACES:
		return Clinker.hint(s)
	if str(s.get("loc", "")) in Harbour.PLACES:
		return Harbour.hint(s)
	if str(s.get("loc", "")).begins_with("r_"):
		return After.hint(s)
	if s.get("sim", false):
		return "Five stations: the round window (flight), the desk (spacewalk), the armchair (debate), the bookshelves (translation), and the chair by the desk (sound check)."
	if not s.get("seen_board", false):
		return "The rankings are posted by the fountain, in the middle of campus. Leave the dormitory and follow the paving east to the fountain."
	if not s.get("interviewed", false):
		var open := []
		if not s.get("tomas", ""):
			open.append("Tomas is in the greenhouse, south-east of the fountain")
		if not s.get("ines", "") and not s.get("knows_ines", false):
			open.append("the library is east of the fountain, and Archivist Brandt likes to talk")
		if open.is_empty():
			return "The Great Hall is at the north end of campus. The Board is waiting whenever you're ready."
		return "There's no hurry to reach the Hall. If you want to look around first: " + "; and ".join(PackedStringArray(open)) + "."
	if not s.get("on_ship", false) and str(s.get("here", "")) == "ship":
		return "That's all of her, Ambassador. I'm forward, by the helm. Come and say hello, and I'll tell you where things are."
	if not s.get("on_ship", false):
		return "The landing field is in the south-east corner of campus, past the greenhouse. The gate should be open now."
	if not s.get("relic_set", false):
		return "Put the fragment in the cradle aft. It was built for exactly that."
	return "The helm is forward, under the big screens. I'll be here. I'm always here."

static func nodes() -> Dictionary:
	var n := { }


	n["sim_intro"] = { "who": "odile", "t": [
		"Welcome to the simulator deck. Nothing in here is real, and none of it counts.",
		"Five stations. The round window runs the flight sim. The desk runs the spacewalk. The armchair is for debate, the bookshelves for translation, and the chair by the desk is the sound check.",
		"Try each one. Notice what feels good and what feels wrong, and say so afterwards. Leave by the door when you're finished."], "to": "" }
	n["e_sim_pilot"] = { "who": "odile", "t": "Flight simulator. Three docking approaches, each harder than the last.", "ch": [
		{ "t": "Start.", "to": "!mini:pilot" }, { "t": "Not now.", "to": "" }] }
	n["e_sim_walk"] = { "who": "odile", "t": "Spacewalk simulator. Three damaged panels, one tank of propellant.", "ch": [
		{ "t": "Start.", "to": "!mini:walk" }, { "t": "Not now.", "to": "" }] }
	n["e_sim_debate"] = { "who": "odile", "t": "Debate practice. I'll take the side I don't believe. It's good for me.", "ch": [
		{ "t": "Start.", "to": "!mini:debate" }, { "t": "Not now.", "to": "" }] }
	n["e_sim_translate"] = { "who": "odile", "t": "Translation drills. An invented script, so nobody has a head start.", "ch": [
		{ "t": "Start.", "to": "!mini:translate" }, { "t": "Not now.", "to": "" }] }
	n["e_sim_sound"] = { "who": "odile", "t": "Sound check. Pick something to hear.", "ch": [
		{ "t": "Music: title theme", "set": ["mus:title"], "to": "e_sim_sound" },
		{ "t": "Music: Earth", "set": ["mus:earth"], "to": "e_sim_sound" },
		{ "t": "Music: halls and libraries", "set": ["mus:hall"], "to": "e_sim_sound" },
		{ "t": "Music: aboard ship", "set": ["mus:ship"], "to": "e_sim_sound" },
		{ "t": "Voices: three people and a robot", "to": "sim_voices" },
		{ "t": "Done.", "to": "" }] }
	n["sim_voices"] = { "who": "odile", "t": "This is how I sound when I speak. Each person has their own pitch.", "to": "sim_v2" }
	n["sim_v2"] = { "who": "hale", "t": "A lower voice, for someone older and heavier. You should hear the difference as the words appear.", "to": "sim_v3" }
	n["sim_v3"] = { "who": "kid", "t": "And a much higher one! For somebody small! Who talks very fast!", "to": "sim_v4" }
	n["sim_v4"] = { "who": "quill", "t": "And a different kind of voice entirely, for a machine. Alien peoples will each get their own.", "to": "e_sim_sound" }
	n["e_sim_exit"] = { "who": "sys", "t": "Leave the simulator?", "ch": [
		{ "t": "Leave.", "to": "!title" }, { "t": "Stay.", "to": "" }] }


	n["wake"] = { "who": "pim", "set": ["j:w_earth", "j:p_pim", "j:s_human", "m:rankings"], "t": [
		"{name}! You're up. Good. I've been awake since four and I've run out of things to tidy.",
		"Rankings went up at dawn, on the board by the fountain. Kiran and Noor are down there already, waiting for you and pretending that they aren't. I haven't looked. I'm ninth, I can feel it. I've always been a ninth sort of person.",
		"Go and look. Then it's the Board, in the Great Hall, whenever you're ready. They say nobody's ever ready."], "to": "" }
	n["e_pim"] = { "branch": [["seen_board", "pim_2"], ["", "pim_1"]] }
	n["pim_1"] = { "who": "pim", "t": "Fountain. Board. Go. I'll be here pretending to pack.", "to": "" }
	n["pim_2"] = { "who": "pim", "t": [
		"Second! You're SECOND. And one ship. One!",
		"Ines will get it. She's been first since the first week. But second out of twelve, from {home}... your people are going to be unbearable about it."], "to": "" }
	n["e_mirror"] = { "who": "sys", "t": "The mirror has seen four years of early mornings. It shows you as you are.", "ch": [
		{ "t": "Change how you look.", "to": "!creator" },
		{ "t": "Leave it.", "to": "" }] }
	n["e_bed"] = { "who": "sys", "t": "Your bunk. You will not sleep in it again, whichever way today goes.", "to": "" }
	n["e_shelf"] = { "who": "sys", "t": "Four years of field manuals, and one battered paperback of first-contact stories from before anyone had made contact. The stories got almost everything wrong. You've read it six times.", "to": "" }
	n["e_letter"] = { "branch": [["origin", "letter_again"], ["", "letter_1"]] }
	n["letter_1"] = { "who": "sys", "t": "A letter from home, delivered last night. You haven't opened it yet. The return mark reads...", "ch": [
		{ "t": "...the Mississippi wetlands, Earth.", "set": ["origin=earth"], "to": "letter_earth" },
		{ "t": "...Tharsis, Mars.", "set": ["origin=mars"], "to": "letter_mars" },
		{ "t": "...a hauler, somewhere in the Belt.", "set": ["origin=belt"], "to": "letter_belt" },
		{ "t": "...Tycho, Luna.", "set": ["origin=luna"], "to": "letter_luna" }] }
	n["letter_earth"] = { "who": "sys", "t": "'The herons came back to the south marsh this year. Your grandmother says they're waiting to hear how you did. I told her herons don't care. She said these ones do. Whatever happens, come home and see them.'", "to": "" }
	n["letter_mars"] = { "who": "sys", "t": "'The dome crew put your name on the airlock board, under WHERE ARE THEY NOW. It just says UP. Your father cried and blamed the dust. Whatever happens, there's red soil under your nails that's never coming out.'", "to": "" }
	n["letter_belt"] = { "who": "sys", "t": "'By the time this reaches you we'll be sixteen light-minutes further out. Your bunk's still yours; your sister keeps her boots on it. Whatever happens, you already know how to live in a small room with people you didn't choose. That's the whole job.'", "to": "" }
	n["letter_luna"] = { "who": "sys", "t": "'We watched Earthrise from the rim last night and your mother pointed and said, that's where our one is. As if you were a star we'd lent out. Whatever happens, the kettle's on. It takes longer up here. You know that.'", "to": "" }
	n["letter_again"] = { "who": "sys", "t": "The letter from {home}. You fold it into your jacket. It's coming with you, wherever you go.", "to": "" }


	n["hall_locked"] = { "who": "sys", "t": "The Board will ask whether you've seen the rankings. Everyone goes to the fountain first.", "to": "" }
	n["e_board"] = { "branch": [["seen_board", "board_again"], ["", "board_1"]] }
	n["board_1"] = { "who": "sys", "set": ["seen_board", "j:r_rank", "md:rankings", "m:hall"], "t": [
		"FINAL RANKINGS, CLASS OF 2731.   1. Varga, I.   2. ...you.",
		"Second. Of twelve. You read it three times to be sure it stays there.",
		"Then you read the line underneath, in smaller letters: 'Postings available this year: ONE.'"], "to": "" }
	n["board_again"] = { "who": "sys", "t": "1. Varga, I.   2. You.   Postings available this year: ONE. It hasn't changed.", "to": "" }
	n["e_sign"] = { "who": "sys", "t": "NORTH: Great Hall.   WEST: Dormitory, Refectory.   SOUTH: the Lake.   South-west: the Hedge Garden (visitors are advised to bring a snack).", "to": "" }
	n["e_sign2"] = { "who": "sys", "t": "EAST: Library and Archive, the Quiet Wall.   SOUTH: Greenhouse, Landing Field.", "to": "" }
	n["e_fountain"] = { "who": "sys", "t": "Water from the Rift's own aquifer. Candidates throw in a pebble on their first day and are told they may take it back when they leave. Nobody ever remembers which pebble was theirs.", "to": "" }
	n["e_statue"] = { "who": "sys", "t": "A figure with open hands. The plaque reads: 'WE CAME TO HELP.' Underneath, someone long ago added a second line in the same bronze: 'ASK FIRST.'", "to": "" }
	n["e_lake"] = { "who": "sys", "t": "The lake is very still. Somewhere under it are the oldest human footprints anyone has found.", "to": "" }
	n["e_dara"] = { "branch": [["seen_board", "dara_2"], ["", "dara_1"]] }
	n["dara_1"] = { "who": "dara", "t": "Go on, look. Everyone's being very brave about it.", "to": "" }
	n["dara_2"] = { "who": "dara", "t": [
		"Eleventh. I'm eleventh. I'm fine. I'm going to go and be fine in the refectory.",
		"One ship, though. In my mother's year there were five. Either the galaxy's getting quieter or somebody upstairs is getting careful."], "to": "" }
	n["e_oskar"] = { "branch": [["seen_board", "oskar_1"], ["", "oskar_0"]] }
	n["oskar_0"] = { "who": "oskar", "t": "Go on, get to the front. Mind the elbows. I'm not saying a word; you'll want to see it for yourself. Have you seen Ines, though? Everybody's here, and she isn't.", "to": "" }
	n["oskar_1"] = { "who": "oskar", "t": [
		"Have you seen Ines? First place, and she's not even here to look at it.",
		"If I'd come first I'd have had it tattooed by now."], "to": "" }
	n["e_juno"] = { "who": "juno", "t": [
		"Hale's by the Hall doors, looking like a man who's deciding things. The Director's nowhere. She disappears every Selection Day until noon.",
		"My money's on the Quiet Wall. She does the flowers herself. Nobody's allowed to help."], "to": "" }
	n["e_kid"] = { "branch": [["kid_told", "kid_4"], ["", "kid_1"]] }
	n["kid_4"] = { "who": "kid", "t": "I've decided. When I'm an ambassador, I'm going to have a dog. The dog's going to go first.", "to": "" }
	n["kid_1"] = { "who": "kid", "t": "Are you an ambassador? I met an alien! The glass one, by the lake. It asked if I was FINISHED. Have you met the far-away ones? Do they eat ambassadors?", "ch": [
		{ "t": "Not yet. Ask me in a year.", "to": "kid_2" },
		{ "t": "Only the rude ones.", "to": "kid_3" }] }
	n["kid_2"] = { "who": "kid", "set": ["kid_told"], "t": "A YEAR? I'll be seven!", "to": "" }
	n["kid_3"] = { "who": "kid", "set": ["kid_told"], "t": "...I'm going to be SO polite.", "to": "" }
	n["e_parent"] = { "who": "parent", "t": "We came up from Nairobi for the ceremony. My father stood on this spot and watched the first class sworn in. He said they looked very young. They still do.", "to": "" }
	n["e_visitor"] = { "who": "insp", "t": "I teach history in Mombasa. Thirty students, one bus, two hours at the lake where the footprints are. They always ask how big the feet were. Smaller than yours, I tell them. And then every one of them looks down.", "to": "" }
	n["e_keeper"] = { "who": "keeper", "t": [
		"Forty years I've kept this campus. The candidates change. The hedges don't, if you stay on top of them.",
		"There's an old survey unit been living in my maze since Tuesday. Says it's 'between assignments'. Corrects my pruning."], "to": "" }

	n["campus_first"] = { "bg": "campus_dawn", "who": "sys", "set": ["seen_campus"], "t": "The Cradle Campus, an hour after dawn. Four years, and it still stops you on the step. Today it looks like somewhere you're about to leave.", "to": "" }
	n["e_canal"] = { "who": "sys", "t": "The canal runs clear over pale stone. First-years are told the fish are part of the security system. They aren't. Probably.", "to": "" }
	n["e_window"] = { "who": "sys", "t": "The round window looks onto the garden. You have watched four years of weather through it.", "to": "" }
	n["e_pantry"] = { "who": "sys", "t": "Copper pans, jars of lentils, a basket of tomatoes still warm from the terrace beds. Nothing here has travelled more than a mile.", "to": "" }


	n["e_kiran"] = { "branch": [["!met_friends", "fr_1"], ["seen_board", "kiran_2"], ["", "kiran_wait"]] }
	n["e_noor"] = { "branch": [["!met_friends", "fr_1"], ["seen_board", "noor_2"], ["", "noor_wait"]] }
	n["fr_1"] = { "who": "noor", "set": ["met_friends", "j:p_kiran", "j:p_noor"], "t": [
		"There you are, {name}. Kiran bet me you'd walk straight to the Hall without looking at the board. I said you'd look. I know you. You'll look and then pretend you didn't.",
		"Fifth and sixth, since you're too polite to ask. He's fifth. I'm choosing to believe the marking was political."], "to": "fr_2" }
	n["fr_2"] = { "who": "kiran", "t": [
		"It wasn't political. You argued with the examiner. For twenty-six minutes.",
		"Four years since the three of us got lost in that hedge on the first night. Whatever the board says, that part's not on it."], "ch": [
		{ "t": "We weren't lost. I knew exactly where we were.", "set": ["fr=bold"], "to": "fr_bold" },
		{ "t": "I'd have starved in there without you two.", "set": ["fr=warm"], "to": "fr_warm" }] }
	n["fr_bold"] = { "who": "noor", "t": "You walked us into the same dead end three times and called it 'a survey'. Go and read the board, Ambassador-in-waiting.", "to": "" }
	n["fr_warm"] = { "who": "kiran", "t": "You'd have been fine. You'd have made friends with the hedge. Go on. Look at the board. We'll be here.", "to": "" }
	n["kiran_wait"] = { "who": "kiran", "t": "The board's right there. We're not going anywhere.", "to": "" }
	n["noor_wait"] = { "who": "noor", "t": "Look. At. The. Board.", "to": "" }
	n["kiran_2"] = { "who": "kiran", "t": [
		"Second. Out of all of us. I'm not surprised, and I'd like that on record before the ceremony makes it easy to say.",
		"One ship, though. If it isn't you, come and find me. The Courier Corps has said yes. Somebody has to carry the ambassadors' mail, and I'd rather fly than be right."], "to": "" }
	n["noor_2"] = { "who": "noor", "t": [
		"Second! I'm furious on your behalf and delighted on your behalf and I haven't worked out the ratio.",
		"Survey Office has offered me field work. Languages nobody's cracked yet. So whoever gets that ship, they're going to find something they can't read, and then they're going to need me. I intend to be insufferable about it."], "to": "" }
	n["e_hall_kiran"] = { "who": "kiran", "t": "I knew before she said your name. You went very still. You always go still right before something good.", "to": "" }
	n["e_hall_noor"] = { "who": "noor", "t": "I cried. Tell anyone and I'll deny it in nine languages.", "to": "" }
	n["e_kiran_bye"] = { "who": "kiran", "t": [
		"Courier Corps confirmed my route this afternoon, {name}. Your sector. I fly the supply loop.",
		"So every few months a battered little ship is going to turn up wherever you are, with your mail and probably Noor's opinions. Try to be somewhere with a landing field."], "to": "" }
	n["e_noor_bye"] = { "who": "noor", "t": [
		"Survey's attaching me to first-contact follow-up. That's you. You make the contact, I follow it up. We've basically been doing that since first year.",
		"If you find writing nobody can read, you call me. Not the Archive. Me. Thirty-eight days is nothing. Go on, before I say something sincere."], "to": "" }


	n["e_hale"] = { "branch": [["!seen_board", "hale_0"], ["!met_hale", "hale_1"], ["", "hale_hub"]] }
	n["hale_0"] = { "who": "hale", "t": "Candidate. Rankings first. Then me.", "to": "" }
	n["hale_1"] = { "who": "hale", "set": ["met_hale", "j:p_hale"], "t": [
		"Second. Don't look at me like that, I wrote half the exam.",
		"The Board sits when you walk in, not before. Some candidates run straight here. Some take the morning. The Board has never told anyone which is right.",
		"I'll tell you one thing for free. Out there, the exam is never the part with your name on it."], "to": "hale_hub" }
	n["hale_hub"] = { "who": "hale", "t": "Well?", "ch": [
		{ "t": "What was it like? Being out there.", "if": "!hale_story", "to": "hale_story" },
		{ "t": "You and the Director disagree. About what?", "if": "!hale_creed", "to": "hale_creed" },
		{ "t": "I'll go in when I'm ready.", "to": "" }] }
	n["hale_story"] = { "who": "hale", "set": ["hale_story"], "t": [
		"Eleven years. Nine worlds. Terrible food on seven of them. On the sixth there was a dam, and I'd seen the cracks in it.",
		"I told the council. They thanked me and said they would look into it. I wrote them a very respectful note. Four months later a third of that city was gone.",
		"The Director says I did the right thing. She's said it for twenty years. One of us will convince the other eventually."], "to": "hale_hub" }
	n["hale_creed"] = { "who": "hale", "set": ["hale_creed"], "t": [
		"She says go slowly. Learn a place before you touch it.",
		"I say things fall on people while you're learning.",
		"We're both right. That's the trouble with it. You'll find out which of us you are on a day when it matters, and not before."], "to": "hale_hub" }


	n["e_wall"] = { "bg": "quiet_wall", "who": "sys", "set": ["j:r_wall"], "t": [
		"The Quiet Wall. Ten panels of pale stone, cut with thousands of short lines of script. No human reads it easily.",
		"They are the names of cities, in the writing of the people who built them. Asterion: the first world we ever met."], "to": "wall_2" }
	n["wall_2"] = { "branch": [["j_ast_seen", ""], ["", "wall_3"]] }
	n["wall_3"] = { "bg": "quiet_wall", "who": "sys", "set": ["j:r_asterion", "j_ast_seen"], "t": "They taught you to say the first ten in your first week. You still have four. You say them now, under your breath, badly.", "to": "" }
	n["e_okonkwo"] = { "branch": [["!met_ok", "ok_1"], ["", "ok_hub"]] }
	n["ok_1"] = { "who": "ok", "set": ["met_ok", "j:p_ok"], "t": [
		"Mind the marigolds. They've had a hard year.",
		"Yes, I'm hiding. Every Selection Day. If I stand in the Hall all morning, candidates come and perform at me. Out here I can see who walks the long way round.",
		"You walked the long way round. I'll note that. I won't tell you what it's worth."], "to": "ok_hub" }
	n["ok_hub"] = { "who": "ok", "t": "Ask, if you like. The flowers don't mind.", "ch": [
		{ "t": "Can you read the Wall?", "if": "!ok_wall", "to": "ok_wall" },
		{ "t": "Proctor Hale says things fall on people while you're learning.", "if": "hale_creed & !ok_creed", "to": "ok_creed" },
		{ "t": "Why only one ship this year?", "if": "seen_board & !ok_ship", "to": "ok_ship" },
		{ "t": "I'll leave you to the flowers.", "to": "" }] }
	n["ok_wall"] = { "who": "ok", "set": ["ok_wall"], "t": [
		"Nine of the cities. I'm told my accent is dreadful. That one means 'the place with the good bread'.",
		"There's more to say about it than that. I'd sooner not say it to somebody with an examination at noon."], "to": "ok_hub" }
	n["ok_creed"] = { "who": "ok", "set": ["ok_creed"], "t": [
		"Daniel lost a city. I'd be worried about him if it hadn't marked him.",
		"But I've met a great many people who were sure, and quick, and wrong, and most of them were lovely.",
		"If I'm too slow, somebody suffers who needn't have. If he's too quick, the same, and it's his doing. I know which mistake I can live with. You'll have to find your own."], "to": "ok_hub" }
	n["ok_ship"] = { "who": "ok", "set": ["ok_ship"], "t": [
		"Because the Assembly is frightened. There's a people out there called the Varr Meridian who do what we do, faster, and send a bill.",
		"Half the Assembly wants us to send fifty ambassadors and outrun them. The other half wants us to send none, and stop pretending we're any different. So this year they agreed on one.",
		"One ship is what a compromise looks like when nobody's happy."], "to": "ok_hub" }


	n["e_mazebench"] = { "who": "sys", "t": "A bench at the heart of the maze, worn pale. Carved into the back, by many different knives over many years: I GOT LOST ON PURPOSE.", "to": "" }
	n["e_quill_maze"] = { "branch": [["!met_quill", "qm_1"], ["", "qm_2"]] }
	n["qm_1"] = { "who": "quill", "set": ["met_quill", "j:p_quill"], "t": [
		"You found the middle. Most candidates give up at the second dead end and tell people they weren't really trying.",
		"I'm a survey unit. Designation Q-11. The last four ambassadors called me Quill, and I've stopped objecting.",
		"I'm between assignments. I've been studying this hedge. It's been cut the same wrong way for forty years, and it has adapted. There's a lesson in that, and I'm not sure who for."], "ch": [
		{ "t": "Four ambassadors? What happened to them?", "to": "qm_four" },
		{ "t": "What's the lesson?", "to": "qm_lesson" }] }
	n["qm_four"] = { "who": "quill", "t": [
		"Two retired. One teaches here, loudly. One stayed on a world she'd grown fond of, which is against regulations and which I did not report for six years.",
		"I'm told that makes me unreliable. I prefer 'experienced'."], "to": "" }
	n["qm_lesson"] = { "who": "quill", "t": "That if you do a thing wrong for long enough, people travel to see it. I have eighty-one years of service. I'm still waiting for my first visitor.", "to": "" }
	n["qm_2"] = { "who": "quill", "t": "Still here. Still between assignments. I understand that changes at noon, for one of us.", "to": "" }


	n["e_cook"] = { "who": "cook", "t": [
		"Selection Day breakfast: nobody eats it. Twenty years I've made it, twenty years it's gone to the gulls.",
		"Except our visitor in the brass suit, who can't eat it, and has complimented me on it twice.",
		"Sit down, have something. An empty stomach never made a good decision."], "to": "" }
	n["e_counter"] = { "who": "sys", "t": "Flatbread, mango, something involving eggs. You take a piece of flatbread. It is, annoyingly, excellent.", "to": "" }
	n["e_cand1"] = { "who": "c1", "t": [
		"Fourth. I'd make peace with fourth if there were four ships.",
		"Ines wasn't in her room last night, you know. I heard her door at two, and again at four. First in the class, and she doesn't sleep. Maybe that's the trick."], "to": "" }
	n["e_cand2"] = { "branch": [["!seen_board", "cand2_0"], ["", "cand2"]] }
	n["cand2_0"] = { "who": "c2", "t": "Third. I know exactly who's second, and I'm not saying, because you're making the face of somebody who hasn't looked. Go and look! How are you eating BREAKFAST?", "to": "" }
	n["cand2"] = { "who": "c2", "t": [
		"Third. One place behind you. If you fell in the lake this morning I'd be second, and if Ines fell in after you I'd be first.",
		"I'm joking. Mostly. Stay away from the lake."], "to": "" }


	n["e_tomas"] = { "branch": [
		["tomas", "tomas_done"],
		["!met_tomas", "tomas_1"],
		["", "tomas_hub"]] }
	n["tomas_1"] = { "who": "tomas", "set": ["met_tomas", "j:p_tomas", "m:tomas"], "t": [
		"Oh. Hello. Sorry. I'm having a slightly terrible morning.",
		"Three beds of Hesper starwort. My whole thesis. The Board examines it at noon. Red's fine, blue's fine, and white has been dying since yesterday and I don't know why.",
		"Same water, same heat, same seed stock. I even gave white the best spot and fresh soil when it started to look tired. I've done everything for it."], "to": "tomas_hub" }
	n["tomas_hub"] = { "who": "tomas", "t": "If you can see anything I can't, I'd be grateful. Truly.", "ch": [
		{ "t": "I think I know what's wrong.", "if": "sawB & sawLog", "to": "tomas_guess" },
		{ "t": "Let me look around.", "to": "" },
		{ "t": "I'm sorry, Tomas. I have to get to the Hall.", "to": "tomas_leave" }] }
	n["tomas_leave"] = { "who": "tomas", "t": "Of course. Of course you do. Good luck in there.", "ch": [
		{ "t": "Actually... give me a minute.", "to": "" },
		{ "t": "Good luck, Tomas.", "set": ["tomas=left", "md:tomas"], "to": "" }] }
	n["e_bedA"] = { "who": "sys", "set": ["sawA", "sawRed"], "t": "The red bed. Thriving. The soil is dark and smells of forest. Fine pale threads run through it, wrapped around every root.", "to": "" }
	n["e_bedC1"] = { "who": "sys", "set": ["sawA"], "t": "The blue bed. Thriving. The same dark soil as the red bed, laced with the same pale threads.", "to": "" }
	n["e_bedC"] = { "branch": [["sawRed", "e_bedC1"], ["", "e_bedC2"]] }
	n["e_bedC2"] = { "who": "sys", "set": ["sawA"], "t": "The blue bed. Thriving. The soil is dark and smells of forest. Fine pale threads run through it, wrapped around every root.", "to": "" }
	n["e_bedB"] = { "who": "sys", "set": ["sawB"], "t": [
		"The white bed. The leaves are pale and the flowers have closed. It sits in the best light in the greenhouse.",
		"The soil is clean, even, and fresh from the bag. There are no threads in it at all."], "to": "bedB_bg" }
	n["bedB_bg"] = { "branch": [["bg==xeno", "bedB_xeno"], ["", ""]] }
	n["bedB_xeno"] = { "who": "sys", "t": "Your training supplies the word: mycorrhiza. A root fungus. Some plants can't feed themselves without it. Sterile soil wouldn't just lack it. Sterile soil would have thrown it away.", "to": "" }
	n["e_gauge"] = { "who": "sys", "t": "Greenhouse climate: 24 degrees, 60 percent humidity, the same at every bed. It hasn't varied by a degree all month.", "to": "" }
	n["e_log"] = { "who": "sys", "set": ["sawLog"], "t": [
		"Tomas's care log, in very tidy handwriting. All three beds: same water, same schedule, same seed.",
		"Yesterday's entry: 'White bed looking tired. Moved it to the south window (best light). Replaced ALL soil with fresh sterile mix, to give it a clean start.'"], "to": "" }
	n["tomas_guess"] = { "who": "tomas", "t": "You do? What is it?", "ch": [
		{ "t": "Too much light. The south window is burning it.", "to": "tomas_wrong" },
		{ "t": "The temperature's wrong for that bed.", "to": "tomas_wrong2" },
		{ "t": "It's the soil. You threw away something it needed.", "to": "tomas_right" },
		{ "t": "Let me look again.", "to": "" }] }
	n["tomas_wrong"] = { "who": "tomas", "set": ["tomas=wrong", "md:tomas"], "t": [
		"The light! Of course. I'll move it back to the shade right now.",
		"Thank you. Thank you. I'd never have seen it."], "to": "tomas_wrong_s" }
	n["tomas_wrong_s"] = { "who": "sys", "t": "Tomas carries the white bed to a shaded corner, talking to it gently. He believes you completely.", "to": "" }
	n["tomas_wrong2"] = { "who": "tomas", "t": "The gauge says twenty-four, everywhere. It hasn't moved in a month. I don't think it's that.", "to": "tomas_guess" }
	n["tomas_right"] = { "who": "sys", "t": "You're sure of it. The question is how to say it.", "ch": [
		{ "t": "Tell him: the old soil had a root fungus. Mix some red-bed soil in.", "to": "tomas_given" },
		{ "t": "Ask him: what did you change for white, and not for the others?", "to": "tomas_self" }] }
	n["tomas_given"] = { "who": "tomas", "set": ["tomas=given", "md:tomas"], "t": [
		"A fungus? In the old soil? I... all right. Red-bed soil, mixed in. I can do that.",
		"I don't really follow why. But I'll do exactly what you said. Thank you."], "to": "" }
	n["tomas_self"] = { "who": "tomas", "t": [
		"What did I change? The window. And the soil. I gave it clean...",
		"...clean soil. The others are in the old soil. The old soil's full of those threads. I thought they were a contaminant.",
		"They're not a contaminant. They're half the plant. I took away half the plant to help it."], "to": "tomas_self2" }
	n["tomas_self2"] = { "who": "tomas", "set": ["tomas=self", "md:tomas"], "t": "That's my thesis. That's a BETTER thesis. 'Hesper starwort cannot be helped by anyone who thinks it's alone.' I need to rewrite my opening. I have two hours. Go, go, I'm fine!", "to": "" }
	n["tomas_done"] = { "branch": [["tomas==self", "tomas_d_self"], ["tomas==given", "tomas_d_given"], ["tomas==wrong", "tomas_d_wrong"], ["", "tomas_d_left"]] }
	n["tomas_d_self"] = { "who": "tomas", "t": "Can't talk. Rewriting. 'Not alone.' It's so obvious. Everything good is obvious afterwards.", "to": "" }
	n["tomas_d_given"] = { "who": "tomas", "t": "It's perking up already, I think. I hope the Board doesn't ask me to explain it.", "to": "" }
	n["tomas_d_wrong"] = { "who": "tomas", "t": "It likes the shade, I think. It'll come round. It has to.", "to": "" }
	n["tomas_d_left"] = { "who": "tomas", "t": "Still dying. Still don't know. Go on, you'll be late.", "to": "" }


	n["e_archivist"] = { "branch": [["!met_arch", "arch_1"], ["", "arch_hub"]] }
	n["arch_1"] = { "who": "arch", "set": ["met_arch"], "t": [
		"Selection Day. The one day a year the library is empty and I can hear myself think. And here you are.",
		"Oh, sit down, I like the company. Browse if you like. Mind the east stacks, someone's been at them."], "to": "arch_hub" }
	n["arch_hub"] = { "who": "arch", "t": "Something I can find for you?", "ch": [
		{ "t": "What's behind the red door?", "if": "!arch_vault", "to": "arch_vault" },
		{ "t": "'Someone's been at them'?", "if": "!knows_entry", "to": "arch_entry" },
		{ "t": "Will you report the break-in?", "if": "knows_entry & !arch_report", "to": "arch_report" },
		{ "t": "Nothing. Thank you.", "to": "" }] }
	n["arch_vault"] = { "who": "arch", "set": ["arch_vault"], "t": [
		"The Vault. Sealed records, and one object. The thing we carried home from Asterion.",
		"Ambassadors see it on the day they're sworn. Candidates don't. That's the rule, and it's a good rule, and I've been explaining it to clever young people for thirty years."], "to": "arch_hub" }
	n["arch_entry"] = { "who": "arch", "set": ["knows_entry", "m:ines"], "t": [
		"The Vault log shows the door opened at two this morning. A candidate's key. Four minutes inside.",
		"I ought to have told the Proctor at breakfast. But I'm old, and I forget things until after lunch. Ceremony's at noon. Funny how that works.",
		"Whoever it was dropped something in the east stacks on the way out, if the mess is anything to go by. I haven't been down there. My knees."], "to": "arch_hub" }
	n["arch_report"] = { "who": "arch", "set": ["arch_report"], "t": [
		"After lunch. I said. A rule's a rule.",
		"But I've noticed that what a person does in the hours before they're found out tells you rather more than what they did."], "to": "arch_hub" }
	n["e_vault"] = { "who": "sys", "t": "A door of red alloy set into old stone, humming very faintly. It is the only thing in the library that isn't made of wood or paper.", "to": "vault_bg" }
	n["vault_bg"] = { "branch": [["bg==eng & !vault_eng", "vault_eng"], ["", ""]] }
	n["vault_eng"] = { "who": "sys", "set": ["vault_eng", "knows_entry", "m:ines"], "t": "You know this lock. There's a fresh scuff on the override plate, and the status light is amber, not green. It's been opened since its last audit. Recently. By someone who knew what they were doing.", "to": "" }
	n["e_record"] = { "who": "sys", "set": ["j:r_asterion", "j_ast_seen"], "t": [
		"The reading-desk copy of the Asterion record, open where the last reader left it.",
		"'...in the ninth year of contact, [SECTION SEALED: VAULT REF. 9-A]'",
		"Someone has pressed so hard on the page beside that line that their pencil went through."], "to": "" }
	n["e_stacks"] = { "who": "sys", "t": "Field reports, two centuries of them. The early ones are thrilled. The middle ones are careful. The recent ones are short.", "to": "" }
	n["e_stacks2"] = { "who": "sys", "t": "Comparative linguistics. A whole shelf is given to scripts nobody has deciphered, each spine labelled in the same weary hand: 'PROVENANCE UNKNOWN.'", "to": "" }
	n["e_page"] = { "who": "sys", "set": ["page", "j:a_rubbing", "knows_ines", "m:ines"], "t": [
		"A loose page on the floor between the stacks. Thesis paper. The header reads: 'I. VARGA. What the Asterion Record Omits.'",
		"On the back is a charcoal rubbing: a carved spiral, closing into something like an eye. A note beside it: 'NOT Asterian. Older. Why is it in OUR vault?'",
		"The charcoal still smudges. It was made last night."], "to": "" }


	n["e_ines"] = { "branch": [
		["ines", "ines_after"],
		["knows_ines & page & !seen_board", "ines_0p"],
		["knows_ines & !seen_board", "ines_0"],
		["ines_told", "ines_ask"],
		["knows_ines & page", "ines_confront"],
		["knows_ines", "ines_tell"],
		["knows_entry & met_ines", "ines_probe"],
		["!met_ines & !seen_board", "ines_0"],
		["!met_ines", "ines_1"],
		["", "ines_idle"]] }
	n["ines_0"] = { "who": "ines", "set": ["j:p_ines"], "t": "You haven't looked at the board yet, have you? You've got the face. Go and look. I'm not going to be the one who tells you.", "to": "" }
	# Her page in your hand, and the board not read yet.
	n["ines_0p"] = { "who": "ines", "set": ["j:p_ines"], "t": [
		"That's my page. ...And you haven't looked at the board yet, have you? You've got the face.",
		"Then go and look. You're going to have to decide what to do about me, and you ought to know what it's worth to you first. I'll be here. I'm not going anywhere, today of all days."], "to": "" }
	n["ines_1"] = { "who": "ines", "set": ["met_ines", "j:p_ines"], "t": [
		"Second place. Congratulations. I mean that; I've read your field assessments, you should have been closer.",
		"I'd rather be alone, if it's all the same. I'm rehearsing what to say to the Board. It keeps coming out wrong."], "to": "" }
	n["ines_idle"] = { "who": "ines", "t": "Please. I need the quiet.", "to": "" }
	n["ines_probe"] = { "who": "ines", "t": "You're looking at me as if you've been talking to Brandt. Whatever he thinks he knows, he hasn't any proof of it.", "ch": [
		{ "t": "I didn't say anything.", "to": "ines_probe2" },
		{ "t": "You didn't go in there to cheat. What were you looking for?", "if": "bg==med", "set": ["knows_ines"], "to": "ines_tell" }] }
	n["ines_probe2"] = { "who": "ines", "t": "No. You didn't. Thank you for that.", "to": "" }
	n["ines_confront"] = { "who": "sys", "set": ["met_ines", "j:p_ines"], "t": "Ines sees the page in your hand before you say a word. She goes very still, the way people do when they've been expecting something.", "to": "ines_tell" }
	n["ines_tell"] = { "who": "ines", "set": ["ines_told"], "t": [
		"Four minutes. That's all I was in there. I didn't touch the exam files. I'm first without them.",
		"I went to see the relic. We're taught it's Asterian. It isn't. The carving is older than their whole civilisation. Somebody was there before them, and nobody will say who.",
		"And I read the sealed line, since I was there. ...No. They tell it to whoever gets the ship. I won't spoil your morning as well as mine."], "to": "ines_ask" }
	n["ines_ask"] = { "branch": [["page", "ines_choice"], ["", "ines_choice_n"]] }
	for v in [["ines_choice", "So. You have my page. One ship, and you're second. I can do arithmetic. What happens now?"],
			["ines_choice_n", "So. Now you know, and nobody else does. One ship, and you're second. I can do arithmetic. What happens now?"]]:
		n[v[0]] = { "who": "ines", "t": v[1], "ch": [
			{ "t": "Tell the Board yourself, before the ceremony. I'll stand next to you.", "to": "ines_self" },
			{ "t": "I have to report this. The rule protects everyone.", "to": "ines_report" },
			{ "t": "I never saw you. I never saw this.", "to": "ines_silent" },
			{ "t": "I need to think.", "to": "" }] }
	n["ines_self"] = { "who": "ines", "t": [
		"...Tell them myself. And lose it anyway, but on my feet.",
		"I had a speech about truth ready for the Board. I'd have looked a fool giving it with this in my pocket, wouldn't I."], "to": "ines_self2" }
	n["ines_self2"] = { "who": "ines", "set": ["ines=self", "md:ines"], "t": "All right. Before the ceremony. You're either very kind or very clever, and I've been here four years and still can't tell them apart.", "to": "" }
	n["ines_report"] = { "who": "ines", "set": ["ines=report", "md:ines"], "t": [
		"Yes. I suppose you do. I'd have said the same to anyone else, a week ago.",
		"Do it properly, then. Don't soften it. I'd rather be caught by someone who means it."], "to": "" }
	n["ines_silent"] = { "who": "ines", "set": ["ines=silent", "md:ines"], "t": [
		"You'd do that? For the person standing between you and the only ship?",
		"I don't know whether to thank you or to worry about you. Go, before I work out which."], "to": "" }
	n["ines_after"] = { "branch": [["ines==self", "ines_a_self"], ["ines==report", "ines_a_rep"], ["", "ines_a_sil"]] }
	n["ines_a_self"] = { "who": "ines", "t": "I'm going. I'm just... rehearsing a different speech.", "to": "" }
	n["ines_a_rep"] = { "who": "ines", "t": "I'm not going to run. I'll be in the Hall when they call me.", "to": "" }
	n["ines_a_sil"] = { "who": "ines", "t": "We never spoke. Remember?", "to": "" }


	n["e_bex"] = { "branch": [["sworn", "bex_2"], ["", "bex_1"]] }
	n["bex_1"] = { "who": "bex", "set": ["j:p_bex"], "t": [
		"Gate's shut till the Board says whose she is. That's the Wren. Eighty-three years old, two drives, one careful owner after another.",
		"Don't look at her like that. She can tell."], "to": "bex_bg" }
	n["bex_bg"] = { "branch": [["bg==eng & !bex_eng", "bex_eng"], ["", ""]] }
	n["bex_eng"] = { "who": "bex", "set": ["bex_eng"], "t": "You're the engineer, aren't you. Good. Port coolant line sings at half thrust. It's not a fault, she's just pleased. If it ever stops singing, THEN you worry.", "to": "" }
	n["bex_2"] = { "who": "bex", "set": ["j:p_bex"], "t": [
		"So it's you. Right. Rules. One: she's not yours, you're hers. Two: Quill knows where everything is, and pretends not to. Three: bring her back.",
		"That's all the rules. Go on. Hatch is open."], "to": "" }
	n["ship_locked"] = { "who": "sys", "t": "The Wren's hatch is sealed. Nobody boards until the Board has spoken.", "to": "" }
	n["e_pim_bye"] = { "who": "pim", "t": [
		"I'm not crying, {name}. It's the engines. They give off a thing.",
		"Nineteen days for a letter. I'll write every week anyway, so they pile up. Go and be good at it."], "to": "" }
	n["e_ines_bye"] = { "who": "ines", "t": [
		"They've found me a ship. A courier, older than the Wren. I leave in a month. Different sector.",
		"I still have the rubbing. I'm going to find out what that spiral is. If you see it out there before I do, I expect to hear about it at once. I'm told I should learn patience. I've read about it."], "to": "" }


	# Straight up the hill without a word to anyone: she'd sooner say so than let the morning go.
	n["interview_gate"] = { "branch": [["!met_tomas & !met_ines & !iv_early", "iv_early"], ["", "iv_start"]] }
	n["iv_early"] = { "who": "ok", "set": ["iv_early"], "t": "Candidate {name}. You're early. I ought to say that once you sit down, the morning's over. There's a young man in the greenhouse having a bad day with a flowerbed, and Candidate Varga didn't sleep, and isn't telling anybody why. We don't mind waiting. The Proctor has brought a sandwich.", "ch": [
		{ "t": "I'm ready now.", "to": "iv_start" },
		{ "t": "I'll come back.", "to": "" }] }
	n["iv_start"] = { "who": "ok", "t": [
		"Candidate {name}. Come forward.",
		"You know Proctor Hale. This is Assessor Lindqvist, from the Assembly. We have your scores. We wrote them. We'd like to hear what isn't in them."], "to": "iv_origin" }
	n["iv_origin"] = { "branch": [["origin", "iv_origin_known"], ["", "iv_origin_ask"]] }
	n["iv_origin_ask"] = { "who": "lind", "t": "For the record: where is home?", "ch": [
		{ "t": "The Mississippi wetlands. Earth.", "set": ["origin=earth"], "to": "iv_why" },
		{ "t": "Tharsis. Mars.", "set": ["origin=mars"], "to": "iv_why" },
		{ "t": "A hauler in the Belt. Wherever it was that week.", "set": ["origin=belt"], "to": "iv_why" },
		{ "t": "Tycho. Luna.", "set": ["origin=luna"], "to": "iv_why" }] }
	n["iv_origin_known"] = { "who": "lind", "t": "For the record: home is {home}. You had a letter last night. You needn't look surprised, it's a small campus.", "to": "iv_why" }
	n["iv_why"] = { "who": "hale", "t": "Four years ago you could have done anything. Why this?", "ch": [
		{ "t": "I grew up on stories where it goes wrong. I'd like to be in a better one.", "set": ["why=atone"], "to": "iv_why_a" },
		{ "t": "Someone helped my family once, and asked for nothing.", "set": ["why=kind"], "to": "iv_why_k" },
		{ "t": "I want to know who else is out there.", "set": ["why=curious"], "to": "iv_why_c" }] }
	n["iv_why_a"] = { "who": "ok", "t": "Then you'll be careful. Be careful that you're not ONLY careful. Nobody ever wrote a good story about a person who stayed on the step.", "to": "iv_creed" }
	n["iv_why_k"] = { "who": "ok", "t": "Then you know what it's like on the other side of the open hand. Most of us only ever learn the one side.", "to": "iv_creed" }
	n["iv_why_c"] = { "who": "ok", "t": "Honest. Curiosity has done more good than duty ever did, and nearly as much harm. Keep an eye on it.", "to": "iv_creed" }
	n["iv_creed"] = { "who": "hale", "t": [
		"Last question from me. No right answer; the Director and I have argued it for twenty years.",
		"You've seen something that is going to hurt people. You've told the ones in charge. They've heard you, and they've changed nothing. What do you do?"], "ch": [
		{ "t": "I've said it plainly. It's their world. It has to be their answer.", "set": ["creed=guest"], "to": "iv_creed_g" },
		{ "t": "I say it again, louder. People in danger outrank protocol.", "set": ["creed=guardian"], "to": "iv_creed_s" },
		{ "t": "I tell the people it's going to fall on. They can take it from there.", "set": ["creed=bridge"], "to": "iv_creed_b" }] }
	n["iv_creed_g"] = { "who": "hale", "t": "Hm. The Director's answer. I hope you never have to find out what it costs.", "to": "iv_else" }
	n["iv_creed_s"] = { "who": "ok", "t": "Daniel's answer. I hope you never have to find out what it costs.", "to": "iv_else" }
	n["iv_creed_b"] = { "who": "lind", "t": "A third answer. The Assembly will be relieved to hear there is one. It has heard the other two for some time.", "to": "iv_else" }
	n["iv_else"] = { "who": "ok", "t": "Thank you. One more thing, and then we're done. Is there anything else the Board should know?", "ch": [
		{ "t": "Ines Varga entered the Vault last night.", "if": "knows_ines & !ines==self", "set": ["ines=report"], "to": "iv_report" },
		{ "t": "Someone entered the Vault last night. I don't know who.", "if": "knows_entry & !knows_ines", "to": "iv_report_anon" },
		{ "t": "No, Director.", "to": "iv_none" }] }
	n["iv_report"] = { "who": "sys", "t": "Nobody at the table looks surprised. Hale writes one line. The Director watches you for a moment longer than is comfortable.", "to": "iv_close" }
	n["iv_report_anon"] = { "who": "ok", "set": ["vault_told"], "t": "Yes. We know. Thank you for saying so.", "to": "iv_close" }
	n["iv_none"] = { "who": "ok", "t": "Very well.", "to": "iv_close" }
	n["iv_close"] = { "who": "ok", "set": ["interviewed"], "t": "That's all. Stay where you are. You're the last of the twelve, and the Hall has been filling up behind you for some time.", "to": "cer_1" }


	n["cer_1"] = { "bg": "ceremony", "who": "sys", "t": [
		"You turn. Every bench is full: candidates, teachers, families, the cook. You didn't hear a single one of them come in. Somebody hangs the Service's long white robe round your shoulders, and it reaches the floor.",
		"Director Okonkwo stands. The Hall goes quiet the way a held breath is quiet."], "to": "cer_2" }
	n["cer_2"] = { "bg": "ceremony", "who": "ok", "t": [
		"Every year, twelve candidates sit the final examination. And every year they believe it ended yesterday.",
		"It ended ten minutes ago. The examination is the last morning: what a candidate does when the marks are in, the ship is spoken for, and nobody is watching.",
		"Somebody is always watching. That is rather the point of us."], "to": "cer_tomas" }
	n["cer_tomas"] = { "branch": [["tomas==self", "cer_t_self"], ["tomas==given", "cer_t_given"], ["tomas==wrong", "cer_t_wrong"], ["met_tomas", "cer_t_left"], ["", "cer_t_unmet"]] }
	n["cer_t_unmet"] = { "who": "ok", "t": "This morning a classmate of yours was in the greenhouse, watching three years' work die and too shy to call out. Nobody in this Hall went in and asked. I don't say it to shame you. The door was open. I say it because out there the door is usually shut.", "to": "cer_ines" }
	n["cer_t_self"] = { "who": "ok", "t": "This morning a candidate with every reason to hurry stopped for a classmate's dying plants. And did not hand him the answer. Asked him one question, and let him find it. Mr Adeyemi presented the best thesis this Board has heard in years, and it was his.", "to": "cer_ines" }
	n["cer_t_given"] = { "who": "ok", "t": "This morning a candidate with every reason to hurry stopped for a classmate's dying plants, and saved them. Mr Adeyemi could not tell the Board why the cure worked. The plants will live. We'd have liked the botanist to grow as well.", "to": "cer_ines" }
	n["cer_t_wrong"] = { "who": "ok", "t": "This morning a candidate stopped for a classmate's dying plants, and gave him an answer with great confidence. It was the wrong answer. He believed it because of who said it. Remember how that felt. It is the most dangerous thing you will carry.", "to": "cer_ines" }
	n["cer_t_left"] = { "who": "ok", "t": "This morning a classmate asked one of you for help, and was told there wasn't time. There was time. There is nearly always time. I say that without anger; I've said 'not now' myself, and I remember each one.", "to": "cer_ines" }
	n["cer_ines"] = { "branch": [["ines==self", "cer_i_self"], ["ines==report", "cer_i_rep"], ["ines==silent", "cer_i_sil"], ["", "cer_i_unk"]] }
	n["cer_i_self"] = { "who": "ok", "t": [
		"And an hour ago our first-ranked candidate walked into this Hall and told us she had broken into the Vault. Before we asked. I'm told someone suggested it.",
		"Ms Varga broke a rule to learn a truth she was going to be told today. That is a fault. Walking in here to say so is not. The Board has found a second ship. It is old and it rattles. It's hers."], "to": "cer_you" }
	n["cer_i_rep"] = { "who": "ok", "t": [
		"Our first-ranked candidate entered the Vault last night. We knew by dawn. We waited to see who else would learn of it, and what they would do.",
		"One of you told us, plainly, though it cost a classmate dearly and could be mistaken for ambition. It wasn't ambition. I watched your face. Ms Varga is deferred one year. She has asked me to say she bears no grudge. I'm not sure I believe her yet."], "to": "cer_you" }
	n["cer_i_sil"] = { "who": "ok", "t": [
		"Our first-ranked candidate entered the Vault last night. We knew by dawn. She did not tell us. Ms Varga has been dismissed from the Service.",
		"One of you knew, and said nothing. I won't say it was wrong. I'll say that out there nobody will be watching, and you will have to know the difference between mercy and convenience without me."], "to": "cer_you" }
	n["cer_i_unk"] = { "who": "ok", "t": "Our first-ranked candidate entered the Vault last night. We knew by dawn. She did not tell us, and Ms Varga has been dismissed from the Service. I take no pleasure in it. She would have been extraordinary.", "to": "cer_you" }
	n["cer_you"] = { "bg": "ceremony", "who": "ok", "t": [
		"Which leaves one ship, the Wren, and one name.",
		"{name}. Stand up. You were chosen on merit; I want that understood. Not because someone else fell. The Board marked this morning as it has marked every morning for four years, and the answer was the same."], "to": "cer_oath" }
	n["cer_oath"] = { "bg": "ceremony", "who": "ok", "t": "The oath has one line the ambassador supplies. Say yours. 'I go in good faith, and in good company, and I swear...'", "ch": [
		{ "t": "'...to listen before I speak.'", "set": ["oath=listen"], "to": "cer_sworn" },
		{ "t": "'...to leave no one worse for having met me.'", "set": ["oath=harm"], "to": "cer_sworn" },
		{ "t": "'...to leave them freer than I found them.'", "set": ["oath=free"], "to": "cer_sworn" }] }
	n["cer_sworn"] = { "bg": "ceremony", "who": "sys", "set": ["sworn", "md:hall"], "t": "The Hall is on its feet. Somewhere at the back Pim is making a noise like a kettle.", "to": "cer_private" }
	n["cer_private"] = { "who": "ok", "t": [
		"Ambassador {name}. A word, while they're busy. Every one of us is told this on the day, and not before.",
		"You know the history. The first people we ever met, and how badly it went. One line of it is sealed. I'm to read it to you, and then we're to have lunch.",
		"'In the ninth year, the Asterians asked us to go. We stayed, because we believed we were helping.'",
		"That's all of it. I shan't make a lesson of it. You've had four years of lessons."], "to": "cer_relic" }
	n["cer_relic"] = { "who": "ok", "set": ["j:r_asked", "j:a_relic", "has_relic"], "t": [
		"And this. A fragment of the thing we brought home from there. One travels with every ambassador.",
		"It isn't Asterian. We don't know whose it is, or what it's part of. We have never found anything else like it. One of you might."], "to": "cer_quill" }
	n["cer_quill"] = { "branch": [["met_quill", "cer_q_met"], ["", "cer_q_new"]] }
	n["cer_q_met"] = { "who": "quill", "set": ["has_quill", "j:p_quill", "m:wren"], "t": [
		"Ambassador. We've met. You found the middle of the hedge, which I've entered in your file as your principal qualification.",
		"I'm assigned to the Wren, and therefore to you. I'll be the one who mentions things."], "to": "" }
	n["cer_q_new"] = { "who": "quill", "set": ["has_quill", "j:p_quill", "m:wren"], "t": [
		"Ambassador. Survey unit Q-11. The last four called me Quill. I've stopped objecting.",
		"I'm assigned to the Wren, and therefore to you. I'll be the one who mentions things."], "to": "" }
	n["e_ok_after"] = { "who": "ok", "t": [
		"Go on. She's on the field, and Bex gets anxious when ships sit.",
		"You'll write reports. I'll read them nineteen days late and worry about decisions you've long since made. That's the arrangement. I chose you so that I could bear it."], "to": "" }
	n["e_hale_after"] = { "branch": [["creed==guardian", "hale_a_s"], ["creed==guest", "hale_a_g"], ["", "hale_a_b"]] }
	n["hale_a_s"] = { "who": "hale", "t": "You said you'd say it louder. Good. Now learn when not to. I never did, quite.", "to": "" }
	n["hale_a_g"] = { "who": "hale", "t": "You said it has to be their answer. All right. But stay near enough to see what they do with it, and write it down. Someone should.", "to": "" }
	n["hale_a_b"] = { "who": "hale", "t": "Tell the people it's going to fall on. I've been turning that over. In twenty years it never came up. I'm quite annoyed. Write and tell me if it works.", "to": "" }
	n["e_hall_ines"] = { "who": "ines", "t": "A courier that rattles. I've never been so happy to be given second best. Go and see your ship. I'll find you at the field.", "to": "" }
	n["e_hall_tomas"] = { "branch": [["tomas==self", "ht_self"], ["tomas==given", "ht_given"], ["tomas==wrong", "ht_wrong"], ["", "ht_left"]] }
	n["ht_self"] = { "who": "tomas", "t": "They want me to stay and teach it. The starwort. 'Not alone.' You asked one question. I'm going to spend my life on the answer.", "to": "" }
	n["ht_given"] = { "who": "tomas", "t": "It lived. I passed, just. I'm going to find out why it worked, even if it takes all year. I should know that. It's my plant.", "to": "" }
	n["ht_wrong"] = { "who": "tomas", "t": "It died in the shade. I don't blame you. I asked, and I didn't check. That's mine to carry as much as yours.", "to": "" }
	n["ht_left"] = { "branch": [["met_tomas", "ht_left2"], ["", "ht_unmet"]] }
	n["ht_left2"] = { "who": "tomas", "t": "Congratulations. Really. The white bed didn't make it. I'll try again next year.", "to": "" }
	n["ht_unmet"] = { "who": "tomas", "t": "We've sat in the same lecture hall for four years, and I think this is the most I've ever said to you. Congratulations. Tomas. Plants. It's fine, everyone forgets. I lost a bed of starwort this morning and I'm not at my best.", "to": "" }
	n["e_hall_crowd"] = { "who": "sys", "t": "Hands on your shoulder, your back, your arm. Somebody says your name the way people say a place they've been.", "to": "" }
	n["e_hall_pim"] = { "who": "pim", "t": "I KNEW it. I didn't know it. But I'm saying I knew it for the rest of my life.", "to": "" }


	n["e_quill_ship"] = { "branch": [["loc==sedge", "qs_sedge"], ["loc==oum", "u_qs"], ["loc==kiln", "k_qs"], ["loc==halcyon", "h_qs"], ["loc==gala", "g_qs"], ["loc==verdance", "vd_qs"], ["loc==tycho", "ty_qs"], ["loc==quiet", "qm_qs"], ["loc==brink", "bk_qs"], ["loc==ember", "em_qs"], ["loc==concord", "cs_qs"], ["loc==exchange", "mx_qs"], ["loc==mags", "mr_qs"], ["loc==earth", "ea_qs"], ["loc==tessera", "tz_qs"], ["loc==went", "wn_qs"], ["loc==reach", "rc_qs"], ["loc==weekend", "wd_qs"], ["loc==clinker", "ck_qs"], ["loc==harbour", "hb_qs"], ["loc==r_sedge", "rv_qs"], ["loc==r_oum", "rv_qs"], ["loc==r_kiln", "rv_qs"], ["loc==r_halcyon", "rv_qs"], ["loc==r_gala", "rv_qs"], ["loc==r_verdance", "rv_qs"], ["loc==r_weekend", "rv_qs"], ["loc==r_clinker", "rv_qs"], ["loc==r_harbour", "rv_qs"], ["loc==r_went", "rv_qs"], ["loc==r_reach", "rv_qs"], ["loc==r_tycho", "rv_qs"], ["loc==r_brink", "rv_qs"], ["loc==r_ember", "rv_qs"], ["loc==r_quiet", "rv_qs"], ["loc==r_mags", "rv_qs"], ["loc==r_exchange", "rv_qs"], ["loc==r_concord", "rv_qs"], ["!on_ship", "qs_1"], ["", "qs_hub"]] }
	n["qs_1"] = { "who": "quill", "set": ["on_ship", "md:wren", "m:launch"], "t": [
		"Welcome aboard. Bunk to port. Laboratory to starboard. Cargo and the cradle aft. Helm forward, under the screens.",
		"The cradle is for the fragment. Every ambassador puts it there on the first day and then stares at it. I'd get the staring over with.",
		"When you're ready, sit at the helm. I've waited eighty-one years for various things. I can wait for you to look in the cupboards."], "to": "" }
	n["qs_hub"] = { "who": "quill", "t": "Ambassador.", "ch": [
		{ "t": "What were the others like? The four before me.", "if": "!qs_four", "to": "qs_four" },
		{ "t": "What do you make of the fragment?", "if": "relic_set & !qs_relic", "to": "qs_relic" },
		{ "t": "Any advice?", "to": "qs_advice" },
		{ "t": "As you were.", "to": "" }] }
	n["qs_four"] = { "who": "quill", "set": ["qs_four"], "t": [
		"The first talked too much. The second listened so carefully that nobody could tell what she thought, including her. The third was right about nearly everything, and nobody could stand him.",
		"The fourth stayed behind on a world called Sedge. She sends me a message every year. It always says the same thing: 'Still here. Still wrong about the river.'"], "to": "qs_hub" }
	n["qs_relic"] = { "who": "quill", "set": ["qs_relic"], "t": [
		"I've carried four of them. I've scanned each one for years. Glass, of a kind nobody makes. Older than Asterion's first city by a factor I don't enjoy saying out loud.",
		"And each fragment is cut from a different part of the spiral. I have wondered, in my idle cycles, what happens if enough of them are ever in one room. I'm not permitted to find out."], "to": "qs_hub" }
	n["qs_advice"] = { "branch": [["oath==listen", "qs_adv_l"], ["oath==harm", "qs_adv_h"], ["", "qs_adv_f"]] }
	n["qs_adv_l"] = { "who": "quill", "t": "You swore to listen before you speak. Then my advice is the hard half: after listening, speak. I've watched an ambassador listen a city to death.", "to": "" }
	n["qs_adv_h"] = { "who": "quill", "t": "You swore to leave no one worse off. You'll break that. Everyone does. The useful question is what you do the morning after.", "to": "" }
	n["qs_adv_f"] = { "who": "quill", "t": "You swore to leave them freer. Be sure it's their idea of free, and not yours in their clothes. I mention it once. I'll mention it again.", "to": "" }
	n["e_bunk"] = { "branch": [["loc==oum", "u_bunk"], ["", "bunk_home"]] }
	n["bunk_home"] = { "who": "sys", "t": "A narrow bunk, already made. Somebody has left a folded blanket on it, the Service grey, and tucked into the fold is a mango from the refectory.", "to": "" }
	n["e_locker"] = { "who": "sys", "t": "Your field suit hangs in the locker: for the worlds where the air won't have you.{pack_note}", "ch": [
		{ "t": "Change outfit.", "to": "!creator" },
		{ "t": "Close the locker.", "to": "" }] }
	n["e_shipbooks"] = { "who": "sys", "t": "A shelf the last ambassador left full. Poetry, a manual on river engineering with furious notes in the margins, and a children's book in a script you can't read. Yet.", "to": "" }
	n["e_lab"] = { "who": "sys", "t": "Sample trays, a sequencer, a kettle. The kettle has a label in Quill's precise hand: 'NOT LABORATORY EQUIPMENT. NOTED UNDER PROTEST.'", "to": "" }
	n["e_cargo"] = { "who": "sys", "t": "Crates of seed stock, medical stores, tools. And one crate marked 'GIFTS (ASK FIRST)'. ASK FIRST is underlined twice.", "to": "" }
	n["e_alcove"] = { "who": "sys", "t": "Quill's charging alcove. Scratched into the panel beside it, very small, are four names. There's room underneath for a fifth.", "to": "" }
	n["e_shiplog"] = { "who": "sys", "t": "The Wren's log, eighty years of it. The last entry before yours: 'Handing her back. She pulls slightly to starboard when she's happy. Don't correct it.'", "to": "" }
	n["e_comms"] = { "branch": [["loc==sedge", "comms_sedge"], ["loc==oum", "u_comms"], ["loc==kiln", "k_comms"], ["loc==halcyon", "h_comms"], ["loc==gala", "g_comms"], ["loc==verdance", "vd_comms"], ["loc==tycho", "ty_comms"], ["loc==quiet", "qm_comms"], ["loc==brink", "bk_comms"], ["loc==ember", "em_comms"], ["loc==concord", "cs_comms"], ["loc==exchange", "mx_comms"], ["loc==mags", "mr_comms"], ["loc==earth", "ea_comms"], ["loc==tessera", "tz_comms"], ["loc==went", "wn_comms"], ["loc==reach", "rc_comms"], ["loc==weekend", "wd_comms"], ["loc==clinker", "ck_comms"], ["loc==harbour", "hb_comms"], ["loc==r_sedge", "rv_comms"], ["loc==r_oum", "rv_comms"], ["loc==r_kiln", "rv_comms"], ["loc==r_halcyon", "rv_comms"], ["loc==r_gala", "rv_comms"], ["loc==r_verdance", "rv_comms"], ["loc==r_weekend", "rv_comms"], ["loc==r_clinker", "rv_comms"], ["loc==r_harbour", "rv_comms"], ["loc==r_went", "rv_comms"], ["loc==r_reach", "rv_comms"], ["loc==r_tycho", "rv_comms"], ["loc==r_brink", "rv_comms"], ["loc==r_ember", "rv_comms"], ["loc==r_quiet", "rv_comms"], ["loc==r_mags", "rv_comms"], ["loc==r_exchange", "rv_comms"], ["loc==r_concord", "rv_comms"], ["", "comms_home"]] }
	n["comms_home"] = { "who": "sys", "t": "The long-range set. Transit time to Earth from here: nothing. From anywhere you're going: nineteen days. There are three messages waiting. Kiran: a route map with one dot circled. Noor: one word in a script you can't read. And Pim: 'TESTING. Is this on? Write back. No hurry. Ha.'", "to": "" }
	n["cradle_gone"] = { "who": "sys", "t": "The cradle aft, empty. You still glance at it every time you pass.", "to": "" }
	n["e_cradle"] = { "branch": [["frag_gone", "cradle_gone"], ["tz_out==wait & !tz_sefa_fix & !tz_cutting & !frag_lot & !frag_quiet & !frag_oum", "cradle_gone"], ["ea_set & !ea_lent", "cradle_rim"], ["relic_set", "cradle_done"], ["has_relic", "cradle_1"], ["", "cradle_empty"]] }
	n["cradle_rim"] = { "who": "sys", "t": "The cradle aft, empty. What was in it is back in the rim that it came from, on Earth. You still put your hand out as you go by.", "to": "" }
	n["cradle_empty"] = { "who": "sys", "t": "A small cradle of pale alloy on a pillar, shaped to hold something the size of a thumb.", "to": "" }
	n["cradle_1"] = { "who": "sys", "t": "A cradle of pale alloy, shaped for exactly one thing. The fragment is warm in your pocket, which glass shouldn't be.", "ch": [
		{ "t": "Set the fragment in the cradle.", "set": ["relic_set"], "to": "cradle_2" },
		{ "t": "Not yet.", "to": "" }] }
	n["cradle_2"] = { "who": "sys", "t": [
		"The fragment settles into the cradle and, after a moment, begins very faintly to glow.",
		"The carved line on its surface is a short arc: one small piece of a spiral, cut off at both ends, plainly meant to continue."], "to": "cradle_3" }
	n["cradle_3"] = { "who": "quill", "t": "They all do that. Nobody knows why. I've stopped finding it unsettling, which is itself a little unsettling.", "to": "" }
	n["cradle_done"] = { "who": "sys", "t": "The fragment glows in its cradle, patient as a pilot light.", "to": "" }
	n["e_starmap"] = { "branch": [["loc==space & earth==withdraw & !lawn_later", "lawn_later"], ["loc==space & star_light==yes", "star_light"], ["loc==space", "starmap_fly"], ["loc==sedge", "starmap_here"], ["loc==oum", "u_starmap"], ["loc==kiln", "k_starmap"], ["loc==halcyon", "h_starmap"], ["loc==gala", "g_starmap"], ["loc==verdance", "vd_starmap"], ["loc==tycho", "ty_starmap"], ["loc==quiet", "qm_starmap"], ["loc==brink", "bk_starmap"], ["loc==ember", "em_starmap"], ["loc==concord", "cs_starmap"], ["loc==exchange", "mx_starmap"], ["loc==mags", "mr_starmap"], ["loc==earth", "ea_starmap"], ["loc==tessera", "tz_starmap"], ["loc==went", "wn_starmap"], ["loc==reach", "rc_starmap"], ["loc==weekend", "wd_starmap"], ["loc==clinker", "ck_starmap"], ["loc==harbour", "hb_starmap"], ["loc==r_sedge", "rv_starmap"], ["loc==r_oum", "rv_starmap"], ["loc==r_kiln", "rv_starmap"], ["loc==r_halcyon", "rv_starmap"], ["loc==r_gala", "rv_starmap"], ["loc==r_verdance", "rv_starmap"], ["loc==r_weekend", "rv_starmap"], ["loc==r_clinker", "rv_starmap"], ["loc==r_harbour", "rv_starmap"], ["loc==r_went", "rv_starmap"], ["loc==r_reach", "rv_starmap"], ["loc==r_tycho", "rv_starmap"], ["loc==r_brink", "rv_starmap"], ["loc==r_ember", "rv_starmap"], ["loc==r_quiet", "rv_starmap"], ["loc==r_mags", "rv_starmap"], ["loc==r_exchange", "rv_starmap"], ["loc==r_concord", "rv_starmap"], ["", "starmap_look"]] }
	# The Service has been closed, and there are still people waiting for a visit.
	n["star_light"] = { "branch": [["!gala_done", "star_light_g"], ["!tycho_done", "star_light_t"], ["worlds>=1 & !harbour_done", "star_light_h"], ["", "star_light_r"]] }
	n["star_light_g"] = { "who": "quill", "set": ["star_light=said"], "t": "That was a heavy one, Ambassador. I'm not going to say anything wise about it. There's a fair on, at Gala, if you'd care to be shouted at by somebody cheerful.", "to": "starmap_fly" }
	n["star_light_t"] = { "who": "quill", "set": ["star_light=said"], "t": "That was a heavy one, Ambassador. There's a short call on the list from Tycho Relay. They'd like a visitor. That's the whole of the message. I thought that it might be about the right size.", "to": "starmap_fly" }
	n["star_light_h"] = { "who": "quill", "set": ["star_light=said"], "t": "That was a heavy one, Ambassador. Among the smaller lights there's somebody who only says, 'Do come in.' I've listened to it several times. I don't think that they want anything.", "to": "starmap_fly" }
	n["star_light_r"] = { "who": "quill", "set": ["star_light=said"], "t": "That was a heavy one, Ambassador. We might go back to somewhere that we know, before the next. Nobody would need us to settle anything. I find that I should like that.", "to": "starmap_fly" }
	n["lawn_later"] = { "branch": [["sedge_done & oum_done & kiln_done & halcyon_done & gala_done & verdance_done & tycho_done & quiet_done & brink_done & ember_done & concord_done & exchange_done & mags_done & went_done & reach_done & weekend_done & clinker_done & harbour_done", "lawn_later_t"], ["", "lawn_later_1"]] }
	n["lawn_later_t"] = { "who": "quill", "set": ["lawn_later"], "t": [
		"About the Academy lawn, Ambassador. They've cut the bolts to size, and they wrote to ask when it would suit us. I said that we had one more call to make. They asked who from. I said that nobody had called. It was that sort of call.",
		"The Speaker wrote back herself. 'Take as long as you need.' I read it several times. I don't think that it was about the bolts."], "to": "starmap_fly" }
	n["lawn_later_1"] = { "who": "quill", "set": ["lawn_later"], "t": [
		"About the Academy lawn, Ambassador. They've cut the bolts to size, and they wrote to ask when it would suit us. I said that we had some calls to return first. There are people out there who were told that somebody would come.",
		"The Speaker wrote back herself. 'Take as long as they need.' I read it several times. I don't think that it was about the bolts."], "to": "starmap_fly" }
	n["starmap_look"] = { "who": "sys", "set": ["j:r_requests", "saw_map"], "t": [
		"The star map wakes at your touch. Four lights are pulsing: four worlds that have asked the Coalition for an ambassador, and been told one is coming.",
		"OUM: 'Our water is forgetting how to be water.'   SEDGE: 'Two cities share one river. Each has asked you to tell the other to stop.'",
		"KILN: 'We do not need help. We need a witness.'   HALCYON DEEP: 'Something below us is singing. Our children have started singing back.'",
		"And a fifth light, small and new, which has come on since your orders were written. GALA: 'We are told we may win if we are taller. Please send someone tall.'"], "to": "starmap_2" }
	n["starmap_2"] = { "who": "quill", "t": "Five requests, one ambassador. They'll all still be there. Whichever you choose first, the others wait longer because of it. I don't say that to trouble you. It's simply the first decision.", "to": "" }
	n["hatch_sealed"] = { "who": "sys", "t": "The hatch is sealed for flight.", "to": "" }
	n["e_hatch"] = { "branch": [["loc==sedge", "hatch_sedge"], ["loc==oum", "u_hatch"], ["loc==kiln", "k_hatch"], ["loc==halcyon", "h_hatch"], ["loc==gala", "g_hatch"], ["loc==verdance", "vd_hatch"], ["loc==tycho", "ty_hatch"], ["loc==quiet", "qm_hatch"], ["loc==brink", "bk_hatch"], ["loc==ember", "em_hatch"], ["loc==concord", "cs_hatch"], ["loc==exchange", "mx_hatch"], ["loc==mags", "mr_hatch"], ["loc==earth", "ea_hatch"], ["loc==tessera", "tz_hatch"], ["loc==went", "wn_hatch"], ["loc==reach", "rc_hatch"], ["loc==weekend", "wd_hatch"], ["loc==clinker", "ck_hatch"], ["loc==harbour", "hb_hatch"], ["loc==r_sedge", "rv_hatch_sedge"], ["loc==r_oum", "rv_hatch_oum"], ["loc==r_kiln", "rv_hatch_kiln"], ["loc==r_halcyon", "rv_hatch_halcyon"], ["loc==r_gala", "rv_hatch_gala"], ["loc==r_verdance", "rv_hatch_verdance"], ["loc==r_weekend", "rv_hatch_weekend"], ["loc==r_clinker", "rv_hatch_clinker"], ["loc==r_harbour", "rv_hatch_harbour"], ["loc==r_went", "rv_hatch_went"], ["loc==r_reach", "rv_hatch_reach"], ["loc==r_tycho", "rv_hatch_tycho"], ["loc==r_brink", "rv_hatch_brink"], ["loc==r_ember", "rv_hatch_ember"], ["loc==r_quiet", "rv_hatch_quiet"], ["loc==r_mags", "rv_hatch_mags"], ["loc==r_exchange", "rv_hatch_exchange"], ["loc==r_concord", "rv_hatch_concord"], ["launched", "hatch_sealed"], ["", "hatch_ask"]] }
	n["hatch_ask"] = { "who": "sys", "t": "The boarding hatch. The landing field is just below.", "ch": [
		{ "t": "Step outside.", "to": "!warp:campus,53,57.3,d" },
		{ "t": "Stay aboard.", "to": "" }] }
	n["e_helm"] = { "branch": [["loc==sedge", "helm_sedge"], ["loc==oum", "u_helm"], ["loc==kiln", "k_helm"], ["loc==halcyon", "h_helm"], ["loc==gala", "g_helm"], ["loc==verdance", "vd_helm"], ["loc==tycho", "ty_helm"], ["loc==quiet", "qm_helm"], ["loc==brink", "bk_helm"], ["loc==ember", "em_helm"], ["loc==concord", "cs_helm"], ["loc==exchange", "mx_helm"], ["loc==mags", "mr_helm"], ["loc==earth", "ea_helm"], ["loc==tessera", "tz_helm"], ["loc==went", "wn_helm"], ["loc==reach", "rc_helm"], ["loc==weekend", "wd_helm"], ["loc==clinker", "ck_helm"], ["loc==harbour", "hb_helm"], ["loc==r_sedge", "rv_helm"], ["loc==r_oum", "rv_helm"], ["loc==r_kiln", "rv_helm"], ["loc==r_halcyon", "rv_helm"], ["loc==r_gala", "rv_helm"], ["loc==r_verdance", "rv_helm"], ["loc==r_weekend", "rv_helm"], ["loc==r_clinker", "rv_helm"], ["loc==r_harbour", "rv_helm"], ["loc==r_went", "rv_helm"], ["loc==r_reach", "rv_helm"], ["loc==r_tycho", "rv_helm"], ["loc==r_brink", "rv_helm"], ["loc==r_ember", "rv_helm"], ["loc==r_quiet", "rv_helm"], ["loc==r_mags", "rv_helm"], ["loc==r_exchange", "rv_helm"], ["loc==r_concord", "rv_helm"], ["launched", "helm_flying"], ["!on_ship", "helm_early"], ["!pack_seen", "helm_pk"], ["", "helm_1"]] }
	n["helm_pk"] = { "who": "quill", "set": ["pack_seen"], "t": "One small matter, Ambassador, before we go. There's luggage. It's all over the floor of your cabin. I've counted nine things, and every one of them's a present, and there's only the one locker.", "ch": [
		{ "t": "Let's get it packed.", "to": "!mini:pack>helm_pk_a" },
		{ "t": "We can climb over it.", "to": "helm_pk_no" }] }
	n["helm_pk_no"] = { "who": "quill", "t": "Then I'll put it in the hold, and we'll never see any of it again until we need the space. It's how the last ambassador did it. I still don't know what's in there.", "to": "helm_1" }
	n["helm_pk_a"] = { "branch": [["mg_pack>=9", "helm_pk_w"], ["", "helm_pk_l"]] }
	n["helm_pk_w"] = { "who": "quill", "t": "It shut. I've been aboard for four ambassadors, and I've never heard that click before. I'd like to put a notice on the door, if I may. I had thought of 'DO NOT'.", "to": "helm_1" }
	n["helm_pk_l"] = { "who": "quill", "t": "The locker's shut, and the hold has the rest. I think that's fair. I've put my own things in there, too. I've got a cloth.", "to": "helm_1" }
	n["helm_flying"] = { "who": "quill", "t": "We're under way, Ambassador. The star map is to port of the helm. Nothing happens until you choose.", "to": "" }
	n["helm_early"] = { "who": "sys", "t": "The helm. It can wait until you've said hello to your crew.", "to": "" }
	n["helm_1"] = { "who": "sys", "t": "The pilot's seat fits as if it has been waiting. Through the forward screens: the landing field, the lake, the Hall, and a small crowd that will not go home until you've gone.", "ch": [
		{ "t": "Take her up.", "to": "helm_up" },
		{ "t": "Pack the locker first.", "if": "!mg_pack", "to": "!mini:pack>helm_pk_a" },
		{ "t": "Not yet. One more look around.", "to": "" }] }
	n["helm_up"] = { "branch": [["p_bex", "helm_2"], ["", "helm_2n"]] }
	n["helm_2n"] = { "who": "quill", "set": ["md:launch"], "t": "Drive is warm. Field is clear. That's Bex by the fence, who has rebuilt this drive twice. She's waving with both arms, which is either goodbye or a warning; I've chosen to read it as goodbye.", "to": "!end" }
	n["helm_2"] = { "who": "quill", "set": ["md:launch"], "t": "Drive is warm. Field is clear. Bex is waving with both arms, which is either goodbye or a warning; I've chosen to read it as goodbye.", "to": "!end" }
	n.merge(Sedge.nodes())
	n.merge(Oum.nodes())
	n.merge(Kiln.nodes())
	n.merge(Halcyon.nodes())
	n.merge(Gala.nodes())
	n.merge(Verdance.nodes())
	n.merge(Small.nodes())
	n.merge(Stations.nodes())
	n.merge(Earth.nodes())
	n.merge(After.nodes())
	n.merge(Tessera.nodes())
	n.merge(Went.nodes())
	n.merge(Reach.nodes())
	n.merge(Weekend.nodes())
	n.merge(Clinker.nodes())
	n.merge(Harbour.nodes())
	n.merge(Leaving.nodes())
	n.merge(Again.nodes())
	n.merge(Round.nodes())
	n.merge(Den.nodes())
	n.merge(Supper.nodes())
	n.merge(Quarter.nodes())
	for qid in n.keys():
		if (str(qid).ends_with("_qs") or qid == "qs_sedge" or qid == "qs_hub") and n[qid].has("ch"):
			var qch: Array = n[qid]["ch"]
			qch.insert(qch.size() - 1, { "t": "The other rooms. (Below decks.)", "if": "launched", "to": "e_decks" })
			qch.insert(qch.size() - 1, { "t": "Messages and small jobs.", "if": "launched", "to": "ms_hub" })
			qch.push_front({ "t": "What's that you're writing?", "if": "ql_some & !ql_asked", "set": ["ql_asked"], "to": "ql_1" })
	n.merge(Log.nodes())
	n.merge(Wren.nodes(), true)
	n.merge(Home.nodes())
	Try.weave(n)
	Again.weave(n)
	Supper.weave(n)
	Quarter.weave(n)
	Round.weave(n)
	Way.weave(n, Again.WORLDS + Round.WORLDS + After.WORLDS)
	Den.weave(n)
	var hub: Array = n["qs_hub"]["ch"]
	hub.insert(hub.size() - 1, { "t": "Supper, Quill?", "if": "launched", "to": "sup_hub" })
	n["eu_stud"] = { "who": "oumi2", "t": "I can read 'fish' now. I've been reading it to the fish. They don't come any faster, but I feel we understand each other.", "to": "" }
	return n



static func ending(s: Dictionary) -> Dictionary:
	var c: Array = [
		["sys", "The Wren lifts. The Cradle Campus becomes a garden, then a green thumbprint on the Rift, then weather.", "launch"],
		["sys", "Somewhere below, a letter from " + HOME.get(str(s.get("origin", "earth")), "home") + ("," if str(s.get("origin", "")) in ["mars", "luna"] else "") + " is being read again by someone who will pretend they weren't crying.", "launch"],
		["quill", "Five worlds waiting, Ambassador. Nineteen days from anyone who can tell you what to do. I have always thought that was the best thing about this work, and the worst.", "space_transit"],
		["sys", "In its cradle aft, a piece of dark glass glows a little brighter as Earth falls behind. Neither of you notices. Not yet.", "space_transit"],
	]
	var lines := []
	var ines := str(s.get("ines", ""))
	lines.append("Ines Varga: " + { "self": "sworn in beside you", "report": "deferred a year, on your word", "silent": "dismissed; you kept her secret" }.get(ines, "dismissed from the Service"))
	lines.append("Tomas: " + { "self": "found the answer himself", "given": "saved, without knowing why", "wrong": "trusted the wrong answer", "left": "left to it" }.get(str(s.get("tomas", "")), "asked for help, and left to it" if s.get("met_tomas", false) else "never met"))
	lines.append("Your creed: " + { "guest": "their world, their answer", "guardian": "people in danger come first", "bridge": "tell the people it falls on" }.get(str(s.get("creed", "")), "unspoken"))
	var own := journal()
	lines.append("Codex entries: %d of %d" % [s.get("j", []).filter(func (id) -> bool: return own.has(id)).size(), own.size()])
	return { "cards": c, "lines": lines }
