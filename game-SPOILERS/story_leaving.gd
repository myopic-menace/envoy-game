extends RefCounted

# The walk back to the ship. When a big world has been decided, you're set down a little way
# from the Wren, and a few of the people it matters to are standing about. They say what they
# make of it, now, before the pictures of what came later. Nothing here changes how it ends:
# "!end:<world>" starts the walk, and going aboard says "!end:<world>" again and means it.
# S["lv"] is the world being left, for as long as the walk lasts.

# map, and where you're put down
const AT := {
	"sedge": ["lume", 55.5, 38.6, "d"], "oum": ["lowtide", 37.0, 38.0, "d"], "kiln": ["anvil", 37.0, 41.0, "d"],
	"halcyon": ["halcyon", 32.0, 39.8, "d"], "gala": ["fair", 39.0, 40.0, "d"], "verdance": ["fern", 33.0, 31.0, "d"],
}
# who's there: id, sprite, x, y, facing, conversation, and when
const WHO := {
	"sedge": [["tii", "tii_vess", 57.6, 44.6, "l", "lv_tii", ""], ["sisi", "sisi", 54.6, 43.4, "u", "lv_sisi", "p_sisi"], ["maren", "maren", 59.6, 41.8, "l", "lv_maren", "met_maren"], ["cit", "ilu_citizen", 47.6, 45.6, "r", "lv_ilu", ""]],
	"oum": [["sennah", "sennah", 33.6, 41.8, "r", "lv_sennah", ""], ["tavi", "tavi", 40.6, 42.6, "l", "lv_tavi", ""], ["mim", "mim", 36.6, 46.4, "l", "lv_mim", "u_met_mim"], ["kesh", "kesh", 26.4, 45.4, "r", "lv_kesh", "u_met_kesh"]],
	"kiln": [["halane", "halane", 33.6, 44.4, "r", "lv_halane", ""], ["vey", "concord_citizen", 38.0, 48.2, "l", "lv_vey", ""], ["pell", "pell", 38.4, 51.8, "l", "lv_pell", "k_met_pell"]],
	"halcyon": [["ovessa", "ovessa", 28.4, 41.6, "r", "lv_ovessa", ""], ["pipit", "pipit", 37.0, 43.4, "l", "lv_pipit", "h_met_pipit"], ["quillon", "quillon", 27.4, 46.0, "r", "lv_quillon", "h_met_quillon"], ["orlo", "orlo", 37.2, 47.8, "l", "lv_orlo", "h_met_orlo"]],
	"gala": [["tik", "elder_nim", 35.4, 41.2, "r", "lv_tik", "g_met_tik"], ["bolo", "grand_marshal", 41.0, 47.6, "l", "lv_bolo", ""], ["dot", "nim_child", 28.4, 48.0, "r", "lv_dot", "g_p_dot"], ["vesh", "rival", 43.6, 42.0, "l", "lv_vesh", "g_met_vesh"]],
	"verdance": [["ansah", "dr_ansah", 30.0, 33.6, "r", "lv_ansah", ""], ["okafor", "okafor", 35.6, 35.4, "l", "lv_okafor", "vd_met_okafor"], ["bao", "old_bao", 25.6, 36.6, "r", "lv_bao", "vd_met_bao"], ["thane", "varr_surveyor", 34.6, 39.4, "l", "lv_thane", ""]],
}

# Does saying that this world is over begin the walk, or end it?
static func begins(s: Dictionary, world: String) -> bool:
	return AT.has(world) and not s.has("lv")

static func over(s: Dictionary) -> void:
	s.erase("lv")
	s.erase("lv_said")

static func extra(s: Dictionary, map_id: String) -> Array:
	var w := str(s.get("lv", ""))
	if w == "" or AT[w][0] != map_id:
		return []
	var out := []
	for p in WHO[w]:
		out.append({ "id": "lv_" + str(p[0]), "kind": "npc", "spr": p[1], "x": p[2], "y": p[3], "face": p[4], "node": p[5], "if": p[6], "wander": 0, "label": "Talk" })
	return out

# Everything else on the map has had its say, except what's only there to be seen.
static func ent(s: Dictionary, e: Dictionary) -> Dictionary:
	if str(e.get("kind", "")) == "prop":
		return e
	var e2 := e.duplicate()
	e2["if"] = "lv_never"
	if str(e.get("kind", "")) == "door":
		e2["node"] = "lv_go" if str(e.get("to", "")) == "ship" else "lv_shut"
	return e2

static func hint(_s: Dictionary) -> String:
	return "It's done, Ambassador. The ship's just there, when you're ready. One or two people would like a word first. You don't have to. I would."

static func _b(n: Dictionary, id: String, who: String, rows: Array) -> void:
	var to := []
	for i in rows.size():
		var k := id + "_" + str(i)
		n[k] = { "who": who, "t": rows[i][1], "to": "" }
		to.append([rows[i][0], k])
	n[id] = { "branch": to }

static func nodes() -> Dictionary:
	var n := { }
	n["lv_shut"] = { "who": "sys", "t": "That door can keep. You came to say one thing here, and you've said it.", "to": "" }
	n["lv_go"] = { "branch": AT.keys().map(func(w): return ["lv==" + w, "lv_go_" + w]) + [["", ""]] }
	n["lv_start"] = { "branch": AT.keys().map(func(w): return ["lv==" + w, "lv_start_" + w]) + [["", ""]] }
	var start := {
		"sedge": "The Wren's just there, Ambassador. I haven't started her up. I thought that you might like to walk.",
		"oum": "It isn't far to the ship. I'll go slowly, if you will.",
		"kiln": "We can go now. Nobody would mind. Or we can walk.",
		"halcyon": "There's a little while yet. The deck's quite full of people pretending that they aren't waiting for you.",
		"gala": "I make it forty paces to the ship. I'd allow an hour.",
		"verdance": "The tea's still warm, Ambassador, and the ship isn't going anywhere.",
	}
	var go := {
		"sedge": [["", "Whenever you're ready, Ambassador. I've warmed the engines. I've also told them to take their time."]],
		"oum": [["oum==own", "They're still at it, up at the stones. I'd like to hear how it comes out. We could stand at the back. After that, the ship's ready."], ["", "The tide's turning, Ambassador. We can go with it, or we can wait for the next. There's always a next. I'm told that that's the point of them."]],
		"kiln": [["", "The record's filed. I've read it through again, to be certain that it was all there. It was. Shall we?"]],
		"halcyon": [["halcyon==duet | halcyon==bridge", "It's nearly time, Ambassador. I believe that we're expected at the water first. After that, the ship's ready."], ["", "The ship's ready, Ambassador. I've turned the engines down as far as they'll go. It seemed polite."]],
		"gala": [["gala==rules | gala==own | gala==champion", "It's the last night of the Fair. I'm told that one doesn't leave before the end. I've been told it by eleven people. After that, the ship's ready."], ["", "The ship's ready, Ambassador. Somebody's left a pie on the ramp. There isn't a note."]],
		"verdance": [["", "The ship's ready. There's a river stone on the ramp. I haven't moved it, Ambassador. I thought that you'd want to step over it yourself."]],
	}
	for w in AT:
		n["lv_start_" + w] = { "who": "quill", "set": ["lv_said"], "t": start[w], "to": "" }
		var to := []
		for i in go[w].size():
			var k := "lv_go_%s_%d" % [w, i]
			n[k] = { "who": "quill", "t": go[w][i][1], "ch": [{ "t": "I'm ready.", "to": "!end:" + w }, { "t": "A little longer.", "to": "" }] }
			to.append([go[w][i][0], k])
		n["lv_go_" + w] = { "branch": to }
	_sedge(n)
	_oum(n)
	_kiln(n)
	_halcyon(n)
	_gala(n)
	_verdance(n)
	return n

static func _sedge(n: Dictionary) -> void:
	_b(n, "lv_tii", "tii", [
		["sedge==dry", "You told us to wait. We live for fifteen years, Ambassador. ...I'll tell them myself. I'm good at telling them. Go on, before I think of what I'd like to say to you."],
		["sedge==flood", "SPRING! The gates open in SPRING! I've told eleven people, and they've each told eleven people, and that's nearly everybody! Why are you walking? Somebody ought to be CARRYING you!"],
		["sedge==machine", "It's GOING! I went and put my ear against the pole! You can't hear anything! I'm going to go and do it again!"],
		["sedge==shared & sedge_joint", "We carried it up! BOTH of us! Thond was so slow that I'd been up and down three times before he got there. I've decided that he's a mountain. You can be fond of a mountain."],
		["sedge==shared", "HALF a gate! I wanted a whole one. I'm going to go up there every ten days and say so, to his FACE. I've never had a face to say it to before."],
		["", "It's signed. The eggs will wake. That's what I was for, so I've done it. ...I keep looking at the ink on my thumb. It doesn't come off."]])
	_b(n, "lv_sisi", "sisi", [
		["gift>=2", "I've got a stone from the big slow one, and it FLOATS! I've tried it nine times! I'm going to go all the way up there and ask him how he did it. On my own. When I'm nearly three."],
		["", "Are you going? ALREADY? You've only been here for AGES!"]])
	_b(n, "lv_maren", "maren", [
		["maren==home", "I said an hour. I've been hugged by two hundred people, and I think that some of them were going round twice. I've nothing packed. It turns out that there isn't anything to pack. ...Go on ahead. I know the way up that ramp."],
		["sedge==shared", "Hear that? They're arguing. All of them, at once, and not one of them has come to ask me what I think. I've waited thirty years for that."],
		["", "Don't say goodbye. I've gone off it. Say, 'See you at the pole.' That's what they say here. You won't, and nobody minds. ...See you at the pole, {name}."]])
	_b(n, "lv_ilu", "ilu", [
		["sedge==dry", "We're thinking of the coast. My cousin went. She says that there's a great deal of water there, and that it's the wrong sort."],
		["sedge==meridian", "There's somebody measuring our boardwalk. He was very polite. He asked me how long I was expecting to use it."],
		["", "Nolo's sweeping out the nursery. She's done it twice. She's doing it AGAIN. She says that they're not waking up to a mess."]])

static func _oum(n: Dictionary) -> void:
	_b(n, "lv_sennah", "sennah", [
		["oum==hood", "For forty-one nights I have sung to that pool, and nobody was in. Tonight I think that I shall sing it a little louder. Go well, sky person."],
		["oum==own", "They are still arguing. Do you hear? It is the best sound on this shore. Nobody has asked where you went. I hope that you are as pleased about that as I am."],
		["oum==dark", "The pool will thank you. I do not know about the children. I asked for the dark, and I have it. I had not thought about the benches."],
		["oum==gift", "I shall go and sing, presently. The water does not need it now. That is an odd sort of reason to sing. It may turn out to be the best one."],
		["oum==hood_half", "They are knotting. Listen. You can hear it when a knot is pulled tight by somebody who is cross. ...It is still a hood. Better things have begun on less."],
		["oum==wrong", "We will do as you say. You were certain, and we were tired. I hope that you were not tired as well."],
		["", "Nobody decided. So now it has been decided. ...You held something out to us, sky person, and we had our arms full of each other."]])
	_b(n, "lv_tavi", "tavi", [
		["oum==hood", "They want to hang the hoods themselves. I've eleven students, and a ladder that holds two. Don't look round. If you look round, they'll all wave."],
		["oum==own", "I only came out for some air. Half of them say that the lamps are the trouble, and the other half say that the lamps are all we've got. And I've just had a thought. I've got to go back in and SAY it."],
		["oum==dark", "We'll meet at dusk, while there's light. I've been working out what you can teach in a quarter of an hour. It's one word. It'll have to be a good one."],
		["oum==gift", "So the water's all right, and the school stays. I ought to be dancing. ...I keep thinking that nobody asked the pool."],
		["oum==hood_half", "My lot say that it's a Keeper's blanket on a school's lamp. Her lot say that it's wasted on us. They're all making them, though! They're all making them BADLY!"],
		["oum==wrong", "So that's what it was. I'd never have guessed. ...I did guess, as it happens. I guessed something else. But you've got the instruments."],
		["", "I'm putting our half down for the filters. Somebody has got to put us down for something. I'd rather that it had been all of us."]])
	_b(n, "lv_mim", "mim", [
		["u_mim==self", "I stood up. Did you see? I held it up, and my hand shook, and nobody laughed. Orrel moved along the bench for me. He didn't say anything. He just moved along."],
		["u_mim==carried", "You showed them for me. I was so cross that I nearly came out and told you so. In front of everybody. ...Next time, I'll be the one who's holding it."],
		["", "There's a thing that I might have told you, if you'd been stopping. It'll keep. It has kept for a good while."]])
	_b(n, "lv_kesh", "kesh", [
		["oum==hood | oum==own", "I sell them lamps, and they go and learn to READ by them. And now they'd like string. I don't stock string, Ambassador. I've sent for some."],
		["oum==dark", "Eleven lamps, returned. All clean. One of them has a drawing of me on it. It's an excellent likeness. I find that I can't resell that one."],
		["oum==gift & u_told_cores", "They asked me what a core costs, before they signed for yours. You'd TOLD them. I was really very impressed. It has rather spoiled my evening."],
		["oum==gift", "An excellent machine. I couldn't match it. What does it cost to run? ...You needn't say. I only ask because nobody else did."],
		["oum==hood_half", "Loose knots. I'll leave a card with somebody. I find that people do call."],
		["oum==wrong", "They did it on your word! Just like that! I've been here for two seasons, and they still count their change."],
		["", "They'll be wanting filters. I'd have liked a better argument, you know. One does enjoy winning one."]])

static func _kiln(n: Dictionary) -> void:
	_b(n, "lv_halane", "halane", [
		["kiln==names", "I stood at the back. One hears more there; I had forgotten. ...I am to speak today. I believe that I shall begin by not saying anything."],
		["kiln==reading", "Half of them want me to say that it is false. The other half want me to say that I knew. I have sent for the foundry keys. It was the only thing that I was sure of."],
		["kiln==alone", "They have been found, Ambassador. They will be looked after. There are blankets. ...You are not looking at me as though that were good news."],
		["kiln==year", "I have the bread. I have carried it as far as this, and I find that I do not know what one says. I had thought of 'good morning'."],
		["k_hal_read", "You will have your record, Ambassador, and I shall have mine. The foundry pours in three days. Everybody has asked me whether I am ready. You are the only one who would know why I haven't slept."],
		["", "You are leaving us before the pour? I had a chair put out for you, in the second row. It is a pity. I am told that it is a very good speech."]])
	_b(n, "lv_vey", "vey", [
		["kiln==names", "She said a baker's name. I knew that name. I'd have been six. He used to give me the burnt ones. ...I haven't thought of him for sixty years. I was told not to, and I didn't."],
		["kiln==reading", "'Forgery,' he says. That's my brother. I said, 'Then why have you gone and sat down?'"],
		["kiln==alone", "Some constables went by, with lamps. And they'd got blankets. I thought, 'That's kind. Who's cold?'"],
		["kiln==year", "The pour's off. They're saying there's a fault in the footing. My cousin laid that footing. He is FURIOUS."],
		["", "Three days to the pour! You'll miss it! They say that you'll feel it come up through your feet, right the way across the city."]])
	_b(n, "lv_pell", "pell", [
		["kiln==names", "Tutor Ime's crying, and she says that it isn't because she's sad. And then she said that it was. Can you be both? ...I think that I'm both."],
		["kiln==reading", "My friend's dad says that it isn't true. And my friend says that it is. And they're BOTH coming to us for supper, and I've got to sit in the MIDDLE."],
		["kiln==alone", "There's some people come, in a wagon. Everybody's being ever so nice to them. They don't look as if they want nice."],
		["kiln==year", "The Speaker's bought all the bread! ALL of it! I went to get ours, and there wasn't any BREAD!"],
		["kiln==exodus", "Somebody's left some beads out, by the steps. Little ones, in a row. I haven't touched them. ...I moved one. It was crooked."],
		["", "I'm doing a poem at the pour. It's about brass. It's very long. Do you want to hear it? ...You can hear SOME of it."]])

static func _halcyon(n: Dictionary) -> void:
	_b(n, "lv_ovessa", "ovessa", [
		["halcyon==duet", "I have been practising. It is only four notes. I went and did it into a bucket, so that nobody should hear. Eleven grandchildren heard."],
		["halcyon==bridge", "I have pulled on every strap of every harness myself. All twenty. Corrin has asked me, very politely, to stop."],
		["h_silence==asked", "It is a strange thing, to ask a favour of something so large, and be told yes. I keep waiting to be told what it costs."],
		["", "It will be quiet tomorrow. I have told the children that it is for the best. I have said those words before. They were true, then."]])
	_b(n, "lv_pipit", "pipit", [
		["halcyon==duet", "I know ALL the words! The Matron only knows four! I'm going to stand next to her and do the rest!"],
		["halcyon==bridge", "There's twenty of us, on strings! And Sorrel's doing the counting! And I'm ONE!"],
		["h_silence==asked", "Is it because we were too loud? ...I can be quiet. I can be ever so quiet. You could tell it that."],
		["", "I went and said goodnight, down the hole. Just in case. You've got to. It's manners."]])
	_b(n, "lv_quillon", "quillon", [
		["halcyon==duet | halcyon==bridge", "It's the whole CITY! The city is the other half of the instrument! I've ninety pages of it! That is, I've a title. But it's a VERY good title!"],
		["h_silence==asked", "I know a hundred and six of its words. I shall keep them in good order. Somebody may want to say something to it, one day, besides 'stop'."],
		["", "I asked the council for one more night to listen. They've given me one more night. I have sharpened everything."]])
	_b(n, "lv_orlo", "orlo", [
		["halcyon==duet | halcyon==bridge", "Twelve buoys, unsold. I ought to be writing to my factors. ...I've asked the harbourmaster where one stands. For the singing."],
		["h_silence==asked", "It's going to stop because somebody ASKED it to? ...I had a brochure, Ambassador. It had a chart in it."],
		["", "Twelve, paid in full. I'll switch them on myself. One usually says that it's been a pleasure. ...Good evening, Ambassador."]])

static func _gala(n: Dictionary) -> void:
	_b(n, "lv_tik", "tik", [
		["gala==rules", "It fits. My paw. I went back and tried it again, when they had all stopped looking. It still fits."],
		["gala==own", "I must go and sit down. I have been shouting all afternoon, at my age, at the very top of my voice. Did you hear me? ...No? I was just beside your knee."],
		["gala==champion", "They wished to lift me up, so that I could see. I told them that I had seen it. I was at the front. ...Thank you, tall one."],
		["gala==lease", "Ninety-nine years. I have been trying to count it on my paws. I ran out of paws."],
		["", "You lost it fairly, tall one. I was watching. I think that I should be easier in my mind if somebody had cheated."]])
	_b(n, "lv_bolo", "bolo", [
		["gala==rules", "STRUCK! I've been waiting my whole LIFE to shout 'STRUCK'! I've lost my voice! THIS IS ME HAVING LOST IT!"],
		["gala==own", "They won it THEMSELVES! I hadn't a speech for that! I said 'er'! I said 'er' to sixty thousand people! And they CHEERED it!"],
		["gala==champion", "The tall and gracious Ambassador! I've had it painted on a BOARD for you! It's rather a big board! How wide is your DOOR?"],
		["gala==lease", "No match! So I've sixty thousand people, a gong, and a VERY large number of pies! One works with what one's given!"],
		["", "Fair and square. I've had to say it a good many times today. It's got quieter every time."]])
	_b(n, "lv_dot", "nimkid", [
		["gala==rules", "There's a man with a SAW! He's cutting the window down! He told me to stand back! I said, 'I'm ALWAYS back!'"],
		["gala==own", "NIM did it! Small ones! I'm small! I'm MUCH smaller than them!"],
		["gala==champion", "You won it by being TALL! I'm going to be tall. I've started."],
		["gala==lease", "There's going to be pies. I'm too sad for a pie. ...What sort of pie?"],
		["", "Is it still our door, if they put a number on it? ...It's got my lantern on it. I'm leaving the lantern."]])
	_b(n, "lv_vesh", "vesh", [
		["gala==rules", "It isn't in the index, Ambassador. Rule 1. I've looked under every letter. I suppose they never thought that anybody would need telling."],
		["gala==own", "I was beaten today by people whom it hadn't occurred to me to look down for. I'm looking now. It's really quite busy down there."],
		["gala==champion", "Well run. We shall do it again in thirty years. ...No; of course we shan't. I'll send somebody, and so will you. That's rather the trouble with it, isn't it?"],
		["gala==lease", "It's a sound lease. I read it through for traps, and I'm the one who wrote it. I did wish that they'd asked me one more question before they signed."],
		["", "I shall keep every one of them on, in writing. I'd have done it without being asked. ...Nobody did ask. I noticed that."]])

static func _verdance(n: Dictionary) -> void:
	_b(n, "lv_ansah", "ansah", [
		["verdance==recognised & !vd_shaky", "For six years I've written 'it' in my notes. I've found a red pencil, Ambassador. I'm going to be up all night."],
		["verdance==recognised", "It stands, for now. I've collected up every torch in the camp and locked them in the safe. Bao has the key. I'd only have used it."],
		["verdance==stay", "I filled that form in last night, in ink. I never use ink. ...Ten years. I'd better start being careful of my knees."],
		["", "I'm going to go and sit on my log now. I won't be long. I'd just like to be there when the old one comes out. I don't know how one explains it. I thought that I'd start by being there."]])
	_b(n, "lv_okafor", "okafor", [
		["verdance==recognised & !vd_shaky", "Thirty-three patterns, and I've been calling them P-one to P-thirty-three. I ought to ask them what they're CALLED! I've no idea how to ask that! Isn't it wonderful?"],
		["verdance==recognised", "I've gone back to the first file. With everything we spoiled taken out, I've got fewer. A lot fewer. ...They're good ones, though. They were always the good ones."],
		["verdance==stay", "'Do not disturb.' And I thought, 'Well, quite right.' And then I thought, 'Ngozi, you've got a TRIPOD in their garden.' I'm just going to go and get my tripod."],
		["", "It's all backed up. I've put one of the copies in a tree. I know. I know that it's no use to them. It's theirs, that's all."]])
	_b(n, "lv_bao", "bao", [
		["verdance==recognised & !vd_shaky", "I've put another cup out, on the sill. They won't drink it. That's not what it's for."],
		["verdance==recognised", "Five years, then, to find the right words for it. I could have told them over the washing-up. ...I did tell them over the washing-up."],
		["verdance==stay", "'Undetermined.' I like that. It's what I'd put for most people."],
		["", "I've made too much supper. I'll leave the window open, all the same. I shouldn't know what else to do with it."]])
	_b(n, "lv_thane", "thane", [
		["verdance==recognised & !vd_shaky", "I'm leaving my field glass with Dr Okafor. It's a very good one. I spent four months looking through the wrong end of it."],
		["verdance==recognised", "I have the appeal to write tonight. I shall be accurate. I notice that I'm rather hoping somebody else will be more accurate than I am."],
		["verdance==stay", "Ten years. I've asked to be the one whom they send back. I'm told that nobody has ever asked."],
		["", "It's all in order. I've been through it four times, Ambassador. I don't usually have to go through things four times."]])
