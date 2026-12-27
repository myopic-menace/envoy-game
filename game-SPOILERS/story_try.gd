extends RefCounted

# Finding things out for yourself: something to look at before the first interview, a guess
# to make and then test, and two people who'd sooner be shown than told. Nothing here decides
# anything. Every flag is new (tr_*), so a journey that's already past a place carries on
# without it, and nobody has to be right to go on.

# What each way of looking would settle, for each guess about the pool.
const WOULD := {
	"salt": {
		"ditch": "That would do it. If it runs to the pools then you're right, and if it runs to the sea then you aren't. Either way we'd know something that we don't know now. I'm very fond of those.",
		"far": "It's a long way from the salt works, so it ought to be bright if you're right. It might be bright if you're wrong, too. It's a nice walk, Ambassador, but it wouldn't settle it.",
		"cloth": "A cloth won't keep salt out. So if that corner got better, it wouldn't be the salt. That would tell us, but it takes a night. The ditch takes about a minute." },
	"sick": {
		"ditch": "I don't think that you can catch anything from a ditch. It'd tell us about the salt. It wouldn't tell us about this.",
		"far": "It'd show us a well one. We've got a well one. What we'd need is something that an illness would do, and nothing else would.",
		"cloth": "An illness doesn't mind whether it's under a cloth. So if one corner got better by itself, it wouldn't be an illness. Yes. That would tell us." },
	"song": {
		"ditch": "It would only tell us about the salt. The ditch hasn't got a view on singing.",
		"far": "Nobody sings to that one. If it's dim, you may well be right. If it's bright, then you can't be. That's exactly the sort of place to go and look.",
		"cloth": "It could hear perfectly well through a cloth. If it can hear. So it'd tell us about something else." },
	"light": {
		"ditch": "It might cross the salt off, and that's worth having. It wouldn't put you on the list, though.",
		"far": "There aren't any lamps out there, so it ought to be bright. But there isn't a village out there either, or a school, or any fishing. I'd like only one thing to be different.",
		"cloth": "One pool, and one corner of it dark, and everything else just the same. If that corner's different in the morning, there's only one thing it can be. Ambassador, that's a proper experiment." },
	"none": {
		"ditch": "It would tell us whether it's the salt. One thing crossed off is a perfectly good start.",
		"far": "It would tell us how one gets on when nobody's looking after it. I'd like to know that. I'd like to know that about most things.",
		"cloth": "It would tell us whether the light has anything to do with it, and nothing else. That's what's good about it." },
}
# what each guess is, and what has to be still unknown for it to be worth making
const GUESS := [["It's the salt. The works are right there.", "salt", "!u_obs_salt"], ["It's caught something.", "sick"], ["Nobody sings to it any more.", "song", "!u_obsC"], ["It's the light. It never gets any dark.", "light"], ["I haven't got one yet.", "none"]]

static func nodes() -> Dictionary:
	var n := { }
	_early(n)
	_pool(n)
	_hats(n)
	_river(n)
	_trough(n)
	return n

static func _q(n: Dictionary, id: String, who: String, t, to := "", more := { }) -> void:
	n[id] = { "who": who, "t": t, "to": to }
	n[id].merge(more)

# ---------------------------------------------------------------- the greenhouse, before the Hall
static func _early(n: Dictionary) -> void:
	n["tr_look_q"] = { "branch": [["met_friends & !tr_look & !met_tomas & !sawB", "tr_look"], ["", ""]] }
	_q(n, "tr_look", "noor", [
		"That's quite enough numbers. Do you want to see something that doesn't add up?",
		"Tomas has got three beds of flowers in the greenhouse. Same seed, same water. Two of them are doing beautifully, and one's shut, in broad daylight, in the best spot in the room. He's been up half the night with it."], "", {
		"set": ["tr_look"], "ch": [
			{ "t": "Show me.", "to": "tr_look_go" },
			{ "t": "After the Board, maybe.", "to": "tr_look_no" }] })
	_q(n, "tr_look_go", "kiran", "Go on in, then. Ask the flowers before you ask Tomas. He'll only apologise to you.", "!warp:greenhouse,12,14.4,u")
	_q(n, "tr_look_no", "noor", "It'll keep. The greenhouse is just down the path, if you want something to do with your hands first. Nobody's timing you.")
	n["tr_pair_q"] = { "branch": [["sawB & sawLog & !tr_pair & !tomas", "tr_pair"], ["", ""]] }
	_q(n, "tr_pair", "sys", "So two things were done to the white bed yesterday that weren't done to the others. It was moved into the best light, and it was given new soil. Before that it was only tired. Now it's shut.", "", { "set": ["tr_pair"] })

# ---------------------------------------------------------------- why the pool's gone dim
static func _pool(n: Dictionary) -> void:
	_q(n, "tr_u_ask", "quill", "One dim pool, Ambassador, and one that isn't. I've got some ideas, but I'd like yours first, before mine get in the way of it. What's your guess? It doesn't have to be right.", "", { "urgent": true, "set": ["tr_ask"], "ch": _guesses() })
	_q(n, "tr_u_ask2", "quill", "Of course. I change mine every time somebody hands me a new number. What is it now?", "", { "ch": _guesses() })
	n["tr_u_how_q"] = { "branch": [["tr_hyp==song & u_obsC", "tr_u_song_no"], ["tr_hyp==salt & u_obs_salt", "tr_u_salt_no"], ["tr_hyp==none", "tr_u_how_n"], ["", "tr_u_how"]] }
	_q(n, "tr_u_how", "quill", "Good. I've written it down. So what could we look at that would tell us?", "", { "ch": [
		{ "t": "The salt works' ditch, and which way it runs.", "if": "!u_obs_salt", "set": ["tr_try=ditch"], "to": "tr_u_w_q" },
		{ "t": "The far pool, where nobody goes.", "if": "!u_obsC", "set": ["tr_try=far"], "to": "tr_u_w_q" },
		{ "t": "The dim one, with a cloth over a corner for a night.", "set": ["tr_try=cloth"], "to": "tr_u_w_q" },
		{ "t": "Could I have a nudge?", "to": "tr_u_nudge" },
		{ "t": "Let's just look round.", "to": "" }] })
	n["tr_u_how_n"] = { "who": "quill", "t": "That's allowed. I've put down a question mark, and left some room after it. So what could we look at that might give us one?", "ch": n["tr_u_how"]["ch"] }
	_q(n, "tr_u_nudge", "quill", "A small one. Don't look for something that agrees with you. Look for something that would come out differently if you were wrong.", "tr_u_how")
	var rows := []
	for g in WOULD:
		for w in WOULD[g]:
			var id := "tr_u_%s_%s" % [g, w]
			rows.append(["tr_hyp==%s & tr_try==%s" % [g, w], id])
			_q(n, id, "quill", WOULD[g][w], "", { "ch": [
				{ "t": "Then let's try that.", "to": "tr_u_ok" },
				{ "t": "What else could we look at?", "to": "tr_u_how" },
				{ "t": "I'd like to change my guess.", "to": "tr_u_ask2" }] })
	rows.append(["", "tr_u_how"])
	n["tr_u_w_q"] = { "branch": rows }
	n["tr_u_ok"] = { "branch": [["tr_try==cloth & !u_cloth", "tr_u_ok_c"], ["", ""]] }
	_q(n, "tr_u_ok_c", "quill", "We haven't got a cloth. Somebody in Lowtide must have, though. Somebody always has.")
	# and then the answer comes in
	n["tr_u_salt_q"] = { "branch": [["tr_hyp==salt & !u_test & !oum", "tr_u_salt_no"], ["", "tr_o_hint_q"]] }
	_q(n, "tr_u_salt_no", "quill", "So it isn't the salt. It was a good guess, and I'm a little sorry about it. We do know something now, though. Have you got another?", "", { "ch": _another() })
	n["tr_u_far_q"] = { "branch": [["tr_hyp==song & !u_test & !oum", "tr_u_song_no"], ["tr_hyp==light & !u_test & !oum", "tr_u_far_l"], ["", ""]] }
	_q(n, "tr_u_song_no", "quill", "Nobody sings to the far one, and it's brighter than any of them. So it can't be the song. I shouldn't mention it to the Keeper just yet. Have you got another guess?", "", { "ch": _another() })
	_q(n, "tr_u_far_l", "quill", "No lamps, and it's bright. That's one for you, Ambassador. It isn't proof. There's no village out here either. But it's one for you.")
	# all of it, or a corner of it
	_q(n, "tr_u_all", "quill", "We could. And if it's brighter in the morning, I shan't know if it was the dark, or the tide, or that everybody had a nice quiet night. I'd want a bit left over to hold it up against.", "u_poolA_cloth")
	_q(n, "tr_u_pred", "quill", "Ambassador. It's been a night. Before you lift the cloth, though: what do you expect?", "", { "ch": [
		{ "t": "It'll be brighter.", "set": ["tr_pred=up"], "to": "u_poolA_result" },
		{ "t": "The same as the rest of it.", "set": ["tr_pred=same"], "to": "u_poolA_result" },
		{ "t": "Worse, if anything.", "set": ["tr_pred=down"], "to": "u_poolA_result" }] })
	n["tr_u_mean_q"] = { "branch": [["tr_pred==up", "tr_u_mean_y"], ["", "tr_u_mean_n"]] }
	var means := [
		{ "t": "It needed the dark.", "to": "tr_u_m_dark" },
		{ "t": "It needed a rest from all of us.", "to": "tr_u_m_rest" },
		{ "t": "It's one night. It could be luck.", "to": "tr_u_m_luck" }]
	_q(n, "tr_u_mean_y", "quill", "Just as you said. So what do we say it means?", "", { "ch": means })
	_q(n, "tr_u_mean_n", "quill", "That isn't what you said. I love it when that happens. It's the only time that anybody learns anything. So what do we say it means?", "", { "ch": means })
	_q(n, "tr_u_m_dark", "quill", "I'd been getting ready to say that. I had a whole sentence. You say it much better.", "u_poolA_result3")
	_q(n, "tr_u_m_rest", "quill", "That corner had just as much of us as the rest did. The school, the fishing, me. The only thing it didn't have was the light.", "u_poolA_result3")
	_q(n, "tr_u_m_luck", "quill", "It could, and I'd like a hundred pools and a year. But the whole pool had the same luck, and only one corner of it had the cloth.", "u_poolA_result3")
	n["tr_u_had_q"] = { "branch": [["tr_hyp==light & !tr_had", "tr_u_had"], ["", ""]] }
	_q(n, "tr_u_had", "quill", "And it's what you guessed. I wrote that down at the time, so you can show people.", "", { "set": ["tr_had"] })

static func _guesses() -> Array:
	var out := []
	for g in GUESS:
		out.append({ "t": g[0], "if": g[2] if g.size() > 2 else "", "set": ["tr_hyp=" + g[1]], "to": "tr_u_how_q" })
	return out

static func _another() -> Array:
	return [{ "t": "Yes, I think so.", "to": "tr_u_ask2" }, { "t": "Not yet. Let's keep looking.", "set": ["tr_hyp=none"], "to": "" }]

# ---------------------------------------------------------------- three hats and a ditch
static func _hats(n: Dictionary) -> void:
	_q(n, "tr_o_1", "orrel", [
		"Show TAVI? She's my teacher. You don't show your teacher. They show you.",
		"...She'd have to come and stand in it, I suppose. You can't argue with a ditch when you're standing in it. Go on, then. You ask her. I'll get some hats."], "tr_o_2")
	_q(n, "tr_o_t", "tavi", "The ditch? I haven't got time to go and look at a DITCH. ...Will Orrel be there? Is he very cross? ...I've got until the next slate.", "tr_o_2")
	n["tr_o_hint_q"] = { "branch": [["u_obs_salt & u_heard_theory & !tr_hat & !tr_o_hint & !u_test & !oum", "tr_o_hint"], ["", ""]] }
	_q(n, "tr_o_hint", "quill", "It's a funny thing, Ambassador. One of them's certain about that ditch, and the other one dug it, and I don't believe that they've ever stood next to it together.", "", { "set": ["tr_o_hint"] })
	_q(n, "tr_o_2", "sys", "Tavi comes, between slates, with chalk on her sleeves and her arms folded. Orrel has found three old hats from somewhere, and won't look at her.", "tr_o_3")
	_q(n, "tr_o_3", "tavi", "It's runoff. It has to run off to somewhere, and the pools are right there. I've drawn it on the board. There's an arrow.", "tr_o_4")
	_q(n, "tr_o_4", "orrel", "So put a hat in it, and we'll walk along and see where it gets to. One each. If they get to the pools, then I dug it wrong, and I'll say so.", "tr_o_5")
	_q(n, "tr_o_5", "tavi", "And if they don't?", "tr_o_6")
	_q(n, "tr_o_6", "orrel", "Then you say so. In class. From the front.", "", { "ch": [
		{ "t": "Three hats, one ditch. Let's go.", "if": "!u_rested", "to": "!mini:drift>tr_o_after" },
		{ "t": "Three hats, one ditch. Let's go.", "if": "u_rested", "set": ["tr_late"], "to": "!mini:drift>tr_o_after" },
		{ "t": "Another time.", "to": "" }] })
	n["tr_o_after"] = { "branch": [["mg_drift>=3", "tr_o_a1"], ["mg_drift>=2", "tr_o_a2"], ["", "tr_o_a3"]] }
	var got := { "set": ["tr_hat", "u_tt+1"] }
	_q(n, "tr_o_a1", "orrel", "The Ambassador's was first. I'd like to look at that hat. After somebody's been and got it.", "tr_o_b", got)
	_q(n, "tr_o_a2", "orrel", "Second's good. Second's a good hat. They're all going to need drying out, mind.", "tr_o_b", got)
	_q(n, "tr_o_a3", "orrel", "Last. Well, somebody's got to see how the others did. That's a job.", "tr_o_b", got)
	_q(n, "tr_o_b", "tavi", [
		"They went right past the turning. All three of them. They didn't even slow down.",
		"I've told thirty people that it was you, Orrel. I drew an ARROW."], "tr_o_c")
	_q(n, "tr_o_c", "orrel", "I know. Third bench. I copied it down.", "tr_o_d")
	_q(n, "tr_o_d", "tavi", "I'll say so. Tonight. From the front, and I'll rub it out where everybody can see me doing it. ...But then what IS it?", "tr_o_e")
	_q(n, "tr_o_e", "quill", "I believe that's the first time anybody here has asked that without knowing the answer already.")
	# She says it that night, so that's when it has been said. After the only night there is, it stays a promise.
	n["tr_o_again"] = { "branch": [["tr_o_said", "u_orrel_2b"], ["u_rested & !tr_late", "tr_o_did"], ["tr_o_soon", "u_orrel_2c"], ["", "tr_o_soon1"]] }
	_q(n, "tr_o_soon1", "orrel", "Tonight. From the front. She said so, and she was standing in the ditch when she said it. I'm going to get there early, and sit where I can see the arrow.", "u_orrel_2c", { "set": ["tr_o_soon"] })
	_q(n, "tr_o_did", "orrel", "She did it. From the front, like she said. She rubbed the arrow out, and she looked at it for a bit, and she said, 'That's better.' I got to hold the cloth.", "u_orrel_2b", { "set": ["tr_o_said"] })
	# at the council, she's already given up on the salt
	_q(n, "tr_o_lamps", "tavi", "The lamps? I GAVE you the salt. I stood in a ditch for you. And now it's my lamps?", "u_c_lamps2", { "bg": "oum_council" })
	_q(n, "tr_o_salt_q", "quill", "Ambassador, a correction, before this goes further. We raced three hats down it. They're in the sea. I don't think the data could be much wetter.", "", { "bg": "oum_council" })
	_q(n, "tr_o_wrong", "tavi", "But it isn't! I was THERE! I watched my own hat go out to sea!", "tr_o_wrong2", { "bg": "oum_council", "set": ["u_wrong=salt"] })
	_q(n, "tr_o_wrong2", "sennah", "You had a hat, Tavi. The ambassador has a ship. If the ship says that it's the salt, then the new pans are closed. Tonight.", "u_end", { "bg": "oum_council", "set": ["oum=wrong"] })
	_q(n, "tr_o_done", "orrel", "Tavi's put a new line up on the board, for copying. 'It was not Orrel's pans.' I've copied it nine times. I think I've got the hang of it, but I'm going to do a few more.")

# ---------------------------------------------------------------- a river that's too good at it
static func _river(n: Dictionary) -> void:
	_q(n, "tr_s_ask", "quill", "We've got more than one record of this river now, Ambassador, and I've got a feeling about them. I'd sooner hear yours first. What do you think is wrong with it?", "", { "urgent": true, "set": ["tr_s_ask"], "ch": _river_guesses() })
	_q(n, "tr_s_ask2", "quill", "Go on. I've left room in the margin.", "", { "ch": _river_guesses() })
	_q(n, "tr_s_how", "quill", "I've made a note of it. What would tell us whether you're right?", "", { "ch": [
		{ "t": "A record from before the weir.", "to": "tr_s_old" },
		{ "t": "Asking them both again, nicely.", "to": "tr_s_nice" },
		{ "t": "Could I have a nudge?", "to": "tr_s_nudge" },
		{ "t": "Let's just keep looking.", "to": "" }] })
	n["tr_s_how_n"] = { "who": "quill", "t": "Nor do I, and I've got a processor for it. I've written down 'not yet'. What could we look at that might tell us?", "ch": n["tr_s_how"]["ch"] }
	n["tr_s_old"] = { "branch": [["tr_s_hyp==weir", "tr_s_old_w"], ["tr_s_hyp==sky", "tr_s_old_s"], ["tr_s_hyp==tidy", "tr_s_old_t"], ["", "tr_s_old_n"]] }
	_q(n, "tr_s_old_w", "quill", "Yes. If it went wrong before there was a wall, then it wasn't the wall. And if it was perfectly all right until the morning they finished it, I'll be very quiet for a while.")
	_q(n, "tr_s_old_s", "quill", "That's good. Weather's different every year, so a long enough record ought to be untidy. If it isn't untidy, then it isn't weather.")
	_q(n, "tr_s_old_t", "quill", "The longer the better. Anybody can be tidy for a year or two. I should like to see how long it kept it up.")
	_q(n, "tr_s_old_n", "quill", "It would show us what it was like when nobody was cross with anybody about it. That's always worth seeing.")
	_q(n, "tr_s_nice", "quill", "It would certainly tell us who's right about each other. I was hoping for something that couldn't see which of them was asking.", "tr_s_how")
	n["tr_s_nudge"] = { "branch": [["!ev_tally", "tr_s_n_tally"], ["!ev_cores", "tr_s_n_cores"], ["", "tr_s_n_pole"]] }
	_q(n, "tr_s_n_tally", "quill", "A small one. If I wanted to know how long something had been going on, I'd go and find the people who never stop counting.", "tr_s_how")
	_q(n, "tr_s_n_cores", "quill", "A small one. Every flood leaves a bit of mud behind it. I'd ask somebody who's kept some.", "tr_s_how")
	_q(n, "tr_s_n_pole", "quill", "A small one. Lume writes it down in wood, and it sings it. Neither of those has any reason to flatter anybody.", "tr_s_how")
	n["tr_s_see_a"] = { "who": "quill", "t": "Not by a day. I went through it four times, looking for one that was late. I've never been so worried by good manners.", "to": "tr_s_rev" }
	n["tr_s_see_b"] = { "who": "quill", "t": "You've seen it. It's hardly anything, and it's only near the end. I nearly put it down as a smudge.", "to": "tr_s_rev" }
	n["tr_s_see_c"] = { "who": "quill", "t": "I'd hoped that you'd say it first. It's rather a lot to be the only one who's noticed.", "to": "tr_s_rev" }
	n["tr_s_said_q"] = { "branch": [["tr_s_hyp==tidy", "tr_s_said"], ["", "q_third_k"]] }
	_q(n, "tr_s_said", "quill", "You did say that it was too tidy. I've thought about that a good deal since.", "q_third_k")

static func _river_guesses() -> Array:
	return [
		{ "t": "It's the weir. It was fine until they built it.", "set": ["tr_s_hyp=weir"], "to": "tr_s_how" },
		{ "t": "It's the weather, up on the mountain.", "set": ["tr_s_hyp=sky"], "to": "tr_s_how" },
		{ "t": "It's too tidy. Rivers aren't like that.", "set": ["tr_s_hyp=tidy"], "to": "tr_s_how" },
		{ "t": "I don't know yet.", "set": ["tr_s_hyp=none"], "to": "tr_s_how_n" }]

# ---------------------------------------------------------------- the same thing, in a trough
static func _trough(n: Dictionary) -> void:
	_q(n, "tr_r_1", "rill", [
		"What, small? ...I've got a trough. It's where I see if a hull's any good, before it's got anybody in it. There's a board across the top, and mud in the bottom, same as ours.",
		"That's my boat, on the stand. If she floats, it's worked. And we'll have beads for the eggs. Eight. Sisi won't miss eight."], "tr_r_2")
	_q(n, "tr_r_2", "rill", "You'll see. It'll go WHOOSH, and she'll be off. Best thing you ever saw.", "", { "ch": [
		{ "t": "Then let's see it go whoosh.", "to": "!mini:slip>tr_r_after" },
		{ "t": "Let me think first.", "to": "tr_r_no" }] })
	n["tr_r_no"] = { "branch": [["rill==calm", ""], ["", "rill_decide"]] }
	n["tr_r_after"] = { "branch": [["mg_slip>=8", "tr_r_a8"], ["mg_slip>=5", "tr_r_a5"], ["", "tr_r_a0"]] }
	var got := { "set": ["tr_slip"] }
	_q(n, "tr_r_a8", "rill", "Eight. All eight. And she FLOATED. I didn't know that you could have both.", "tr_r_b_q", got)
	_q(n, "tr_r_a5", "rill", "Most of them. And she floated. I'd have to be better at it than that, though. I'd have to be a LOT better at it.", "tr_r_b_q", got)
	_q(n, "tr_r_a0", "rill", "Hardly any. And that was us being CAREFUL. With a trough.", "tr_r_b_q", got)
	n["tr_r_b_q"] = { "branch": [["rill==calm & !tr_wait", "tr_r_b3"], ["rill==calm", "tr_r_b2"], ["", "tr_r_b"]] }
	var saw := "The first time, though. When I pulled... when you pulled it. There weren't any. They were all down the other end, and I was looking at the boat. I was CHEERING."
	var swear := "If anybody ever opens that gate, they're doing it a hand at a time, and I'm going to stand there and watch them do it."
	_q(n, "tr_r_b", "rill", [saw, "My sister's in that pool. She isn't born yet. All right. All right. I'll go and get the others back. " + swear], "", { "set": ["rill=calm", "ti+1", "md:s_rill"] })
	_q(n, "tr_r_b2", "rill", [saw, "My sister's in that pool. She isn't born yet. ...I'd only said three days. I'll tell the others that it's never. " + swear])
	_q(n, "tr_r_b3", "rill", [saw, "You SAID it would do that. I believed you. I didn't know, though. I'll tell the others, and I'll tell them properly. " + swear])
	_q(n, "tr_r_more", "rill", "I'm waiting. I'm bad at it. Whatever you're doing, do it faster.", "", { "ch": [
		{ "t": "While you wait: show me it small. Have you got a trough?", "to": "tr_r_1" },
		{ "t": "I'm doing it as fast as I can.", "to": "" }] })
	_q(n, "tr_r_wait", "rill", "I went and counted them. The eggs. You can't get to four hundred without starting to like them. ...I'm waiting. I'm bad at it. Do it faster.")
	_q(n, "tr_r_nolo", "ilu2", "Rill came by. Rill never comes by. He sat down on the edge there and counted all of them, and then he said sorry to them, and he went. His sleeves were soaking. Do you know what that was about?")
	_q(n, "tr_r_flood", "rill", "SLOWLY! You've got to do it slowly! A hand at a time! I've got a trough, I can SHOW you!", "tr_r_flood2", { "bg": "sedge_council" })
	_q(n, "tr_r_flood2", "thond", "A hand at a time. Young one, that is the first thing anybody from Lume has ever asked of us that we already know how to do.", "c_flood2", { "bg": "sedge_council" })
	_q(n, "tr_r_half", "rill", "And do the half SLOWLY!", "c_shared3", { "bg": "sedge_council" })

# ---------------------------------------------------------------- where each of them comes in
static func _to(n: Dictionary, id: String, rows: Array) -> void:
	# whatever a line led on to is still where it goes, once these have been tried
	var q := "tr_to_" + id
	n[q] = { "branch": rows + [["", str(n[id].get("to", ""))]] }
	n[id]["to"] = q

static func _swap(n: Dictionary, id: String, cond: String, other: String) -> void:
	n["tr_as_" + id] = n[id]
	n[id] = { "branch": [[cond, other], ["", "tr_as_" + id]] }

static func weave(n: Dictionary) -> void:
	n.merge(nodes())
	n["wake"]["t"][1] = str(n["wake"]["t"][1]).replace("Kiran and Noor are down there already", "Kiran and Noor are down there now")
	n["wake"]["t"].insert(2, "Tomas has been up longer than me. He's in the greenhouse, with three beds of flowers and one that's sulking, if you want something to look at that isn't a list of names.")
	for id in ["board_1", "kiran_2", "noor_2"]:
		n[id]["to"] = "tr_look_q"
	n["e_log"]["to"] = "tr_pair_q"
	n["bedB_xeno"]["to"] = "tr_pair_q"
	n["bedB_bg"]["branch"] = [["bg==xeno", "bedB_xeno"], ["", "tr_pair_q"]]

	_hub(n, "eu_quill", [["u_obsA & u_obsB & !tr_ask & !u_placed & !u_test & !oum", "tr_u_ask"], ["u_obsA & u_obsC & !tr_ask & !u_placed & !u_test & !oum", "tr_u_ask"]],
		{ "t": "About that guess of mine.", "if": "tr_hyp & !u_test & !oum", "to": "tr_u_ask2" })
	n["u_salt_2"]["to"] = "tr_u_salt_q"
	for id in ["u_poolC_scan1", "u_poolC_scan2", "u_poolC_scan3"]:
		n[id]["to"] = "tr_u_far_q"
	n["u_poolA_cloth"]["ch"].insert(1, { "t": "Cover all of it.", "if": "!u_placed", "to": "tr_u_all" })
	n["eu_poolA"]["branch"][0][1] = "tr_u_pred"
	n["u_poolA_result"]["t"] = "Go on, then. Look under the cloth."
	n["u_poolA_result2"]["to"] = "tr_u_mean_q"
	n["u_poolA_result3"]["to"] = "tr_u_had_q"

	var o: Array = n["u_orrel_2"]["ch"]
	n["u_tavi_hub"]["ch"].push_front({ "t": "Come and see Orrel's ditch with me.", "if": "u_met_orrel & u_obs_salt & !tr_hat & !oum", "to": "tr_o_t" })
	for id in ["u_tavi_fair", "u_tavi_promise"]:
		_to(n, id, [["u_obs_salt", "tr_o_hint_q"]])
	n["u_orrel_2b"] = { "who": "orrel", "t": "We still take our turn with the bad jars. But it's one turn now, same as everyone.", "ch": [o[1].duplicate(true)] }
	n["u_orrel_2c"] = { "who": "orrel", "t": "We're still taking two turns with the bad jars. After tonight it might be one, like everybody.", "ch": [o[1].duplicate(true), { "t": "I'll leave you to it.", "to": "" }] }
	o.push_front({ "t": "I've seen your ditch. Let's show Tavi.", "if": "u_obs_salt & u_heard_theory & !tr_hat", "to": "tr_o_1" })
	n["u_orrel_2b"]["ch"].append({ "t": "I'll leave you to it.", "to": "" })
	_swap(n, "u_orrel_2", "tr_hat", "tr_o_again")
	_swap(n, "u_c_lamps", "tr_hat", "tr_o_lamps")
	n["tr_o_salt_q"]["ch"] = n["u_c_salt_q"]["ch"]
	_swap(n, "u_c_salt_q", "tr_hat", "tr_o_salt_q")
	_swap(n, "u_c_salt_wrong", "tr_hat", "tr_o_wrong")
	n["eu_orrel"]["branch"].push_front(["oum & tr_hat & !oum==wrong", "tr_o_done"])

	n["e_quill_sedge"]["branch"].insert(2, ["ev>=2 & !tr_s_ask & !third & !sedge", "tr_s_ask"])
	var hub: Array = n["q_s_hub"]["ch"]
	hub.insert(2, { "t": "I've had another thought about the river.", "if": "tr_s_hyp & !third & !sedge", "to": "tr_s_ask2" })
	var told: Dictionary = n["q_third"]
	n["tr_s_rev"] = { "who": "quill", "t": told["t"].slice(1), "to": "tr_s_said_q" }
	told["t"] = "Ambassador. I've put the measurements side by side. The pole, the song, the cores, the tallies. Whichever three you like: they agree. Before I say anything: what do you see?"
	told.erase("to")
	told["ch"] = [
		{ "t": "It's never late. Not once.", "to": "tr_s_see_a" },
		{ "t": "It's begun to slip, near the end.", "to": "tr_s_see_b" },
		{ "t": "You tell me.", "to": "tr_s_see_c" }]

	n["rill_decide"]["ch"].insert(0, { "t": "Show me first. Have you got a trough, and some water?", "if": "know_surge & !tr_slip", "to": "tr_r_1" })
	n["rill_wait"]["set"] = n["rill_wait"].get("set", []) + ["tr_wait"]
	_swap(n, "rill_calm2", "know_surge & !tr_slip", "tr_r_more")
	n["rill_calm2"]["branch"].push_front(["tr_slip", "tr_r_wait"])
	_swap(n, "nolo_after", "tr_slip & !sedge", "tr_r_nolo")
	_to(n, "c_flood", [["tr_slip", "tr_r_flood"]])
	_to(n, "c_shared2", [["tr_slip", "tr_r_half"]])

# A place where Quill answers gets rows in front, for what it brings up without being asked.
static func _hub(n: Dictionary, id: String, rows: Array, more: Dictionary) -> void:
	n["tr_hub_" + id] = n[id]
	n["tr_hub_" + id]["ch"].insert(1, more)
	n[id] = { "branch": rows + [["", "tr_hub_" + id]] }
