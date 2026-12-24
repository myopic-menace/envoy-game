extends RefCounted

# Quill's other log. The report has the decisions in it. This has the rest: the small things
# that were said and done on the way, which nothing else in the game remembers, and what came
# of each of them afterwards. It's the last tab of the Codex.
#
# Nothing here is stored but which entries have been seen. The entries are worked out from what
# is in the save, so a journey that's half done already has its log written up to date.
#
# [id, the place, when it can be told, title, [[condition, text], ...]]: the first that holds.

const TAB := "Quill's log"
const SEEN := "qlog"

const ENTRIES := [
	# ---------------------------------------------------------------- Before the ship
	["fr", "Earth", "launched", "A hedge, by night", [
		["fr==bold", "I'm told that three students were lost in the Academy maze, and that one of them said it was a survey. I have since watched the Ambassador look for the galley. I'm recording this so that there's a baseline."],
		["fr==warm", "The Ambassador told two friends that one would have starved without them. It's not often said at the time. Courier Vale has it written on the inside of a locker door. I wasn't meant to see that, and I've only put it here."]]],
	["ck", "Earth", "launched", "Keeping a second book", [
		["", "The report has a box for what was decided. There isn't a box for the rest of it. I've sent in reports for eighty years, and I can't find any of the people in them. So I've ruled up another book. It isn't official. It's just what happened."]]],

	# ---------------------------------------------------------------- Oum
	["u_mim", "Oum", "oum_done", "A slate", [
		["u_mim==carried", "The Ambassador carried a child's slate across a square, very carefully, by the edges. The old one held it upside down first. She has asked since for the other way up to be marked. There's a small moss star now, in one corner."],
		["u_mim==self", "The Ambassador could have carried that slate, and didn't. So a child walked across a square alone, and it was forty steps, and I counted them. Mim has told everybody that it was a hundred."],
		["u_mim==wait", "We told a child to wait until things were calmer. I've looked back through my records for a time when things were calmer. I have found one. It was a Tuesday, before my first posting, and I was in a crate."]]],
	["u_promised", "Oum", "oum_done", "Hearing Tavi out", [
		["u_promised", "Tavi was promised a hearing before anything was decided. It's a small promise, and it took most of an evening to keep. Tavi has a rule in class now: nobody's wrong until they've finished. Lessons run late. No one's complained but the kettle."]]],
	["u_told_cores", "Oum", "oum_done", "The small print", [
		["u_told_cores", "The Ambassador read out the part of our own offer that made it sound worse. I've checked with the Service. It isn't against the rules. It's simply that nobody had thought to ask."]]],
	["u_parent", "Oum", "oum_done", "Borrowed, one child", [
		["u_parent", "We gave a child back at the end of our stay, in the same condition, but with a hat. I found a drawing afterwards, under the chart table. It's the ship. I'm in it. I have got eyelashes."]]],
	["u_frag", "Oum", "oum_done", "On the dais", [
		["u_frag_left", "There was a piece of glass that the Service has wanted for two hundred years. The Ambassador looked at it, and left it where it was. I wrote down 'item not collected'. I've gone back and underlined it."],
		["u_frag_took", "We took a piece of glass off a dais, because there was nobody there to say no. It's quite safe. I dust it. I have started saying where it's from, out loud, when I do."]]],

	# ---------------------------------------------------------------- Sedge
	["tii", "Sedge", "sedge_done", "What Tii was told", [
		["tii_promise", "The Ambassador promised a child-sized Speaker her flood back, before we'd so much as seen the river. I made a note of the time, in case it should be wanted later. She'd made one too. Hers was on the wall, and a good deal larger."],
		["tii_honest", "Tii-Vess asked for a promise, and the Ambassador said, 'I can't.' She has told that story to everybody in Lume, I hear. In her version she's furious for a whole minute. A minute's a long time, there."]]],
	["baru_miss", "Sedge", "sedge_done", "A wrong answer", [
		["baru_miss", "The Ambassador read three walls, and got it wrong, and was asked to go and read them again; and did. Baru has had that put on the wall. It isn't unkind. It says that in the year of the visit someone counted twice."]]],
	["gate_miss", "Sedge", "sedge_done", "Dagh's log", [
		["gate_miss", "Dagh stopped the Ambassador from drowning a city, and wrote it in the log as 'visitor asked a question'. I have read back through that log a little way. A good many visitors have asked questions."],
		["", "Dagh writes everything in a log: every wheel, every morning, for as long as the weir has stood. There's a line in it now about us. It says, 'Listened.' There's another line about me. It says, 'Dripped.'"]]],
	["offer", "Sedge", "sedge_done & offer", "Set down on the ground", [
		["offer==gift", "It was put on the ground in front of two cities, and the Ambassador took a step back from it. It was one step. I've measured a lot of ground in my time, and I don't know that I've seen anybody cover more."],
		["offer==loan", "The Ambassador lent two cities a key, and asked to have it back. They were astonished. A present's a thing that you're given, and there's an end of it. A loan means that somebody's expecting to see you again."]]],
	["sedge_up", "Sedge", "sedge_done & sedge_up", "The way up the mountain", [
		["sedge_up==fly", "Thond of Hathe flew. I'm not to mention for a century how that went, and I shan't. I only record that Courier Vale has bought a new bucket, and that there's a small flag pinned up in the hold: the only one of its kind."],
		["sedge_up==walk", "They walked, the two of them, nine days, one on the other's shoulders. She complained as far as the third cairn. After that, Thond says, she sang. After that he asked her to go back to complaining."]]],

	# ---------------------------------------------------------------- Kiln
	["k_luma", "Kiln", "kiln_done", "Holes in the dark", [
		["k_luma==sky", "A child saw the sky, for the first time, from a rock. She said nothing at all for an hour. I've a very good record of that hour. There's nothing on it. I haven't been able to throw it away."],
		["k_luma==told", "The Ambassador described the sky to a child who'd never seen it, and took a long time over it, and left nothing out. I've been looking at that sky for eighty years. I went out afterwards and had another look."]]],
	["k_wall", "Kiln", "kiln_done", "At the wall", [
		["k_w_hall", "Four thousand one hundred and twelve. The Ambassador was there for the reading. I'd offered to bring a chair, and I'm glad now that nobody heard me."]]],
	["k_w_ket", "Kiln", "kiln_done", "A loom-comb", [
		["k_w_ket", "Ket told the Ambassador about a comb, and I set it down exactly as it was said. It's a wooden one, with a tooth gone. It isn't evidence of anything. I have filed it with the evidence."]]],
	["k_ime", "Kiln", "kiln_done & k_ime", "Beads on a shelf", [
		["k_ime==teach", "The Ambassador asked a teacher a question, and didn't answer it for her. I've had word that there's a string of beads on the desk now, in front, where forty children can reach it. She lets them ask."],
		["k_ime==told", "The Ambassador told a teacher the truth, straight out, in her own classroom. She took the next day off. It's the only one in twenty years. The day after, she went in early, and cleaned the board, and began again."]]],
	["k_dren", "Kiln", "kiln_done & k_dren", "Dren, two nights off", [
		["k_dren==calm", "Dren was told something that he didn't care for, and he stopped, and asked to have it said again. I'd like it noted that this is extremely rare. In my experience people ask to have it said again so that they can shout over it."],
		["k_dren", "The Ambassador heard a thing in a tunnel that would have been simpler not to hear. I don't know that there was a right answer to it. I was watching, and I couldn't see one, and I've got very good eyes."]]],
	["k_coss", "Kiln", "kiln_done & k_order", "Three seals", [
		["k_coss_stand", "Coss asked what we meant to do with what was behind the seals. The Ambassador said, 'Witness it.' I've looked that word up again. It means to see. It also means to stay until it's over."],
		["k_w_order", "Coss was afraid of the word 'justice', and gave us the papers all the same. I have thought since that this may have been the braver thing. I've put it here because I hadn't noticed it at the time."]]],

	# ---------------------------------------------------------------- Halcyon
	["h_harness", "Halcyon", "halcyon_done", "Something kind", [
		["h_harness", "A sailmaker had a harness on his table, and didn't dare to finish it. He was told to finish it. It has a bell on the shoulder. When the wind's in the right quarter, I'm told, you can hear every one of them on the raft, and count."]]],
	["h_pi_hum", "Halcyon", "halcyon_done", "Nearly", [
		["h_pi_hum", "Pipit has taught the Ambassador four notes, and then two more. The verdict was 'nearly'. I've kept a recording. I play it on slow nights, on the outside speaker, very low. So far nobody's written in to correct it."]]],
	["h_pipit", "Halcyon", "halcyon_done", "A hum, in council", [
		["h_pipit_speaks", "It was the Ambassador who asked Pipit to speak in the dome, with the bells. Pipit hummed. There's no way to write that down in the minutes. The clerk drew a wavy line, and everyone has agreed that it's correct."]]],
	["h_so", "Halcyon", "halcyon_done", "The other way round", [
		["h_so_asked", "Everyone had asked Sorrel what she'd told the sea. The Ambassador asked what the sea had asked HER. It took nine seconds before she answered. I believe that she'd been saving it up for somebody."]]],
	["h_tu", "Halcyon", "halcyon_done", "Roll-call", [
		["h_tu_ok", "The Ambassador told Tuck that he cared about the right thing. He doesn't get told that. He counts them all in, every night, and people say that he fusses. He's written to say that they were all present again last night. He writes most weeks. It's always the same letter."]]],

	# ---------------------------------------------------------------- Gala
	["g_dot", "Gala", "gala_done & g_dot", "One ring-toss, please", [
		["g_dot==lift", "The Ambassador lifted a very small person up to a very high window. It's a nice thing to do. She did point out that she'd be the same size tomorrow. I have put a folding step in the hatch locker. We've used it four times."],
		["g_dot==round", "The Ambassador didn't lift the child up. The Ambassador had the booth come down. There's a lower window in it now. I'm told that it's also very popular with anyone who's sitting."]]],
	["g_bo", "Gala", "gala_done", "The matter of the hat", [
		["g_bo_asked & g_bo_hat", "The Ambassador admired a hat, and then asked who really ran the Fair. The Grand Marshal hadn't an answer ready. I hear that the programme's been printed again. Under his own name there's a list, in small type, and it goes on for six pages."],
		["g_bo_hat", "The Ambassador admired the Grand Marshal's hat. He's sent us one. It's in the forward hold. It IS the forward hold."],
		["g_bo_asked", "The Ambassador asked who ran the Fair, only to be polite, and a very large man stopped talking and thought. It was quiet for three streets. I looked round to see what had broken."]]],
	["g_od", "Gala", "gala_done", "Why Odo took it", [
		["g_od_why", "Chef Odo was asked why he'd taken the job. He'd never been asked. He told us, and then he heard himself, and then he burned a sauce. He says that it was the best sauce he ever burned. He's kept the pan."]]],
	["g_lease", "Gala", "gala_done", "Ninety-nine years", [
		["g_lease_no", "Tik asked for advice, and the Ambassador gave it in three words, and two of them were 'don't sign'. She's got it on the wall of the pump-house. It's in with the instructions for the valves."]]],

	# ---------------------------------------------------------------- Verdance
	["vd_bright", "Verdance", "verdance_done & vd_bright", "A bootlace", [
		["!vd_lured", "One of them tied the Ambassador's bootlace. I've been over the film. It isn't a knot that we have. The Ambassador has never undone it. There's a good deal of hopping on one foot in the mornings, and it isn't discussed."],
		["vd_lured", "We held out some fruit, and it took the fruit. I wrote, 'Contact made.' Then I watched its face again, and I crossed that out, and wrote, 'Lunch.'"]]],
	["vd_stone", "Verdance", "verdance_done", "River stones", [
		["vd_stone", "We took a stone off a heap, to prove a thing. It was proof. All the lights went out. I have put many samples in many boxes, and this is the only one that I can't tell you the weight of. I know the figure. I don't care to say it."],
		["vd_ok_stone", "Somebody wanted a stone off the top of a heap. Only one, and it would have settled the matter. The Ambassador left it there. I'd like to put that down as a measurement. I don't know what the units would be."]]],
	["vd_bao", "Verdance", "verdance_done", "What isn't data", [
		["vd_ba_think", "Bao was asked what she thought. It isn't data; she said so herself. Someone left a flower on a sill. I have ninety-one categories in my cabinet, and I've had to start another."]]],
	["vd_an", "Verdance", "verdance_done", "Before the answer", [
		["vd_an_count", "The Ambassador asked Dr Ansah what would count, before asking what she thought. She has put it in the front of the camp's handbook. I looked for our names. It says, 'as someone once had the sense to ask'. I'm nearly sure that it means us."]]],

	# ---------------------------------------------------------------- Smaller lights
	["ty_pref", "Tycho Relay", "tycho_done & msg_pref", "A tick, in ink", [
		["msg_pref==all", "The Ambassador wants hard news at once. It's set down in ink, up at the relay. I've made a note of my own, to have the kettle on first. It isn't tampering. It's tea."],
		["msg_pref==held", "The Ambassador will have hard news when the work's done. So sometimes there may be a thing that I know, and that the Ambassador doesn't, and I'll be asked how I am. I've been practising. 'Very well, thank you.' It needs work."],
		["msg_pref==sender", "The Ambassador said, 'Whatever the sender asks.' I've seen a great many people fill that form in, and they all ask what would be best for them. I had to look for the box."]]],
	["ty_alone", "Tycho Relay", "tycho_done", "Four thousand letters", [
		["ty_quill_letter", "The Ambassador read me a letter that was never delivered. It was about a dog, and a roof. I had supposed that I'd got everything of hers. I've put this entry in by hand. I wanted to go slowly."],
		["ty_alone", "Halima was asked if it was lonely, out on the relay. She said that she'd never been so crowded in her life. She writes to us now, about other people's gardens. I've become quite worried about somebody's beans."]]],
	["quiet", "The Quiet Moon", "quiet_done & quiet", "One glove-print", [
		["quiet==left", "There's a glove-print in the dust on that pedestal, where a hand came down and then went away again. There's no weather there. It will be there when all of us are gone, me included. I'm glad that it's the left one. It's the kinder of the two."],
		["quiet==took", "It came away as lightly as a leaf. I'd have thought that it would be harder. I think the Ambassador had thought so, too. We flew for two days before either of us mentioned the weather."]]],
	["bk_astrid", "Brink", "brink_done", "Nobody's say but hers", [
		["bk_astrid_own", "Tobias asked the Ambassador what should happen to his daughter, and was told that it wasn't his to ask. I have been on a lot of worlds where they'd have been thrown off a roof for that. He made us soup."],
		["bk_bean", "The Ambassador told a young woman that Earth had nothing like her bean. It was quite true; I had looked it up. She said 'Hah' twice. I've found that I can tell from the second one whether a person's going to be all right."]]],
	["em_tune", "Ember Dock", "ember_done", "The wrong one", [
		["em_kw_tune", "Kwame had two tunes, a right one and a wrong one, and the Ambassador asked for the wrong one. They play it at the shift change now. New people are told that it's traditional. It's been going on for about five weeks."]]],
	["em_ledger", "Ember Dock", "ember_done", "Two numbers on a page", [
		["em_ledger", "Factor Lune had been waiting six months for somebody to ask what a thing cost. Not one person had. The Ambassador got there in under an hour. It was meant as small talk, I think. I shan't tell anyone."]]],

	# ---------------------------------------------------------------- Stations
	["th", "Concord", "concord_done", "Six replies", [
		["th_honest", "Envoy Thessaly had six replies ready, and the Ambassador said something that she hadn't got one for. She sent me a note about it afterwards. It said, 'Is it always like this?' I wrote back that it was mostly worse."],
		["th_accuse", "The Ambassador told Envoy Thessaly exactly what she did for a living. She said that she didn't resent it, and poured the tea. I noticed that she'd filled her own cup twice, and drunk neither."]]],
	["cs_seed", "Concord", "concord_done", "One finger at a time", [
		["cs_seed", "The Ambassador showed Anouk how to press down the soil round a seed: one finger, and then the next. It's how the old one showed the small one, in the third ring. So that's four of them who do it like that. I'm watching to see how far it gets."]]],
	["mx_jar", "The Exchange", "exchange_done", "Exact change", [
		["mx_il_jar", "We asked about a visitor with a jar, and the First Desk had to lie down. It has got up again since. There's a form now, for people who don't owe anybody anything. It's blank. They're very proud of it."]]],
	["mr_asked", "Mags' Rest", "mags_done", "Why not ask?", [
		["mags==legit", "Mags had asked eleven times, in writing, and she'd kept the letters. The Ambassador put a name to the twelfth. I've been sending in forms for eighty years. I hadn't known that you could simply mean one."],
		["mr_asked", "The Ambassador asked a smuggler why she didn't just ask for things. She sent us to look in a toolbox. I've thought of that toolbox a good deal. Ours is very full. I've begun leaving it open."]]],

	# ---------------------------------------------------------------- Stranger lights
	["wn_greet", "The String", "went_done & !went==secret", "A hand, taken back", [
		["wn_greet", "On the String you hold out your hand, and then you take it back, and that's how you say that somebody's strong. The Ambassador did it without being told. I've no hand to speak of. I did it with a scoop."]]],
	["wn_table", "The String", "went_done & !went==secret", "One spoon too many", [
		["wn_s_table", "The Ambassador said that the table was laid crooked. It was meant as a remark. It turned out to be the most important thing on forty ships. I've left a spoon out on our own table since, to see how it feels. It feels as if someone's coming."]]],
	["wd", "Weekend", "weekend_done", "A question for me", [
		["wd_quill==asked", "On the way home I was asked what I wanted. I've had that sentence said to me nine hundred and four times, and it was always about the tea. I said I'd need to look. I'm still looking. I'm finding all sorts of things."],
		["wd_quill==kept", "I was told that somebody didn't want to do this without me. It isn't in the regulations, and I don't know which form it would go on. So it's gone in here. I look it up sometimes. It's on this page."],
		["wd_quill==freed", "I was told that I'd earned it, and that I could stop. It was kindly meant. So I'm on holiday. It's going very well. I get up at the same time, and I do all of the same things, and then I remember that I needn't have. I like that part. I do it slowly."]]],
	["wd_hook", "Weekend", "weekend_done", "An empty hook", [
		["wd_hook", "There's a hook at Weekend with nothing on it. The Ambassador asked whose it was, and then didn't tell me for two days, and then told me while looking at something else. I'd already seen it. It's a very good height."]]],
	["wd_count", "Weekend", "weekend_done", "Forty-one cards", [
		["wd_count", "Monday rings a bell, and they all shout at him, and that's how he knows. The Ambassador found that out by asking about a board. I've started saying good morning rather louder than I need to. The Ambassador shouts back. One shout, one card."]]],
	["rc_bun", "The Third Opinion", "reach_done", "A very good bun", [
		["rc_lp_bun", "Lunch has made eleven thousand buns, and has never tasted one. The Ambassador said it was the bread. It was also the first thing that anybody had ever told him about the bread. He's written it on his side, in chalk, where he can see it in windows."]]],
	["rc_flower", "The Third Opinion", "reach_done", "Rated for paper", [
		["rc_mp_fl", "Magnificent can lift sixty tonnes, and what the Ambassador remarked on was the flower. She's made us one. It came by the ordinary post, in a crate, with a label: 'THIS WAY UP. NOT HEAVY.'"]]],
	["rc_gerald", "The Third Opinion", "reach_done", "Good morning, Gerald", [
		["rc_gp_name", "The Ambassador told a lift that he had a good name. He'd picked it himself, for a man who used to say good morning. I looked the building up. The gentleman on the ninth floor was called Ravindra. I've written to Gerald. He's decided to keep it as a middle name."]]],
	["rc_wv", "The Third Opinion", "reach_done & rc_wv", "Nine minutes, six days", [
		["rc_wv==days", "Wick was worrying about nine minutes, and the Ambassador said that it was the six days. Wick can't write, and asked us to remember it for it. So here it is: it was the six days. I'm to read it out if asked."],
		["rc_wv==yes", "The Ambassador told somebody a great deal cleverer than either of us that it might have called first. It agreed. It's a strange thing to see somebody that old find out something new. It went very small, and then it went a good deal brighter."],
		["rc_wv==no", "The Ambassador told Wick that it had done nothing wrong. I believed that, too. It didn't look any easier. I've turned this over a good many times, and I think that we were being asked for something else."]]],
	["ck_pet", "Clinker", "clinker_done & ck_pet", "Which of us has the other", [
		["ck_pet==yes", "They took the Ambassador for my pet, and the Ambassador did a trick. I should have put a stop to it at once. I put a stop to it in four seconds. I have been back over those four seconds many times. I regret none of them."],
		["ck_pet==no", "They took the Ambassador for my pet, and were told otherwise, and were very nice about it. A parcel has come. It's a bowl. It says 'PUDDLE' on it. I've put it away until I can think of how to bring it up."],
		["ck_pet==quill", "They took me for the ambassador. The Ambassador looked at me, and said, 'You take this one.' It was a very short job. I'd like it put down somewhere that I had it, and so I have put it down."]]],
	# ---------------------------------------------------------------- On the way
	["wy_buoy", "On the way", "wy_buoy2", "Number one in the queue", [
		["wq_buoy==held", "The Ambassador stayed on hold for a lane that has been shut for three hundred and forty years, and hummed along. I've worked with people who couldn't manage that for a lift."],
		["wq_buoy==stop", "We told a buoy that its work was over, and I worried about it for some time. I needn't have. There ought to be a word for what it did next. I don't think that it's 'malfunction'."],
		["", "I have explained soup to a navigational aid. It's not in my list of duties. I've put it in."]]],
	["wy_bottle", "On the way", "wy_bottle2", "Arthur", [
		["", "It took a hundred and twenty years, and a good many ships, to tell a man that he'd been right about a tap. I've been over the sums. I make it worth the fuel."]]],
	["wy_flag", "On the way", "wy_flag2", "A sitting tenant", [
		["wq_flag==given", "There's a nation on our port landing lamp. The Ambassador gave it to them, without so much as a form, inside a minute. I've seen it done with whole moons and a great deal more shouting."],
		["wq_flag==rent", "We're landlords. I've told nobody at the Service. One grain of salt a year, and a song. I've got the salt in an envelope, and the date on it."],
		["", "There's a railway on the galley fern. I'm not to water it at half past eight. I have been asked to open a bridge."]]],
	["wy_whale", "On the way", "wy_whale2", "Not on any list", [
		["", "I'm obliged to report anything over a mile long. I wrote out the report, and read it through. Then I thought of all the ships that would come to look; and I've filed it here instead, between the soup and the spoons."]]],
	["wy_nan", "On the way", "wy_nan2", "The wrong number", [
		["", "I kept that line open for four hundred light years and eleven nights. It's down in the accounts as 'survey'. If anybody asks me what we surveyed, I shall say that we were finding out how far it was."]]],

	["hb_red", "Harbour Street", "harbour_done & hb_red", "What red is", [
		["hb_red==warm", "The Doctor had wondered for a lifetime what red was. 'It's warm,' said the Ambassador. I've looked into it, and it's quite wrong, and I shouldn't dream of correcting it. He goes home to that door every night with his hand out."],
		["hb_red==loud", "The Doctor had wondered for a lifetime what red was. 'It's loud,' said the Ambassador. I've checked that against every red thing we've got aboard. I have to say that I can hear it now."],
		["hb_red==owned", "The Doctor had wondered for a lifetime what red was, and the Ambassador said, 'I don't know how to say it.' It's the only time that I've seen anybody thanked for that. I've read back over the four ambassadors before this one. Not one of them ever said it at all."]]],
	["hb_gate", "Harbour Street", "harbour_done & hb_q_does", "A small part", [
		["hb_q_does", "I was asked to be a gate. I'd been one before, but that was only in the galley. The Ambassador said that they'd be honoured. I was on for four seconds. I've had it put on the ship's papers, under 'Experience'."]]],
	["ck_same", "Clinker", "clinker_done", "A cousin", [
		["ck_same", "We're listed on Clinker as relations. They've asked for a likeness, for the wall. I sent a photograph of the sea."]]],

	# ---------------------------------------------------------------- The Recall, and after it
	["ea_q1", "Earth, again", "earth_done", "On the uncomfortable chair", [
		["ea_own", "They asked the Ambassador for the worst thing in the year, and got it, with nothing wrapped round it. Director Okonkwo wouldn't let anyone tidy the wording. I've read a great many of those records. It's the only one with nobody else's name in it."],
		["ea_firm", "They asked, and the Ambassador said, 'I would do the same again.' Proctor Hale wrote something down. I saw it. It wasn't a mark. It was the name of a river."]]],
	["ea_q2", "Earth, again", "earth_done", "Not for the record", [
		["ea_over_own", "The Ambassador owned up to going beyond the rules. The Assessor said that she'd have signed it. She also said that this wasn't for the record. This isn't the record."]]],
	["ea_rel", "Earth, again", "earth_done & ea_rel_motion", "The oldest letter we had", [
		["ea_rel_motion==return", "The Ambassador moved that it should go back to where we'd taken it from. I once carried it across a room. I was told not to drop it. Nobody told me that it was a letter."],
		["ea_rel_motion==keep", "The Ambassador moved to have the glass bell taken off, and the thing read aloud. I've been to see it. There's a chair beside it now. Children read it out for a dare, and then they go rather quiet, and then they read it again."]]],
	["tz_sefa", "Tessera", "tessera_done & tz_table", "Sefa's place at the table", [
		["tz_sefa==led", "At the table on Tessera the Ambassador said to a young man, 'Go on. It's yours,' and then stood with both hands behind their back, holding on. I was behind them. I could see the hands."],
		["tz_sefa==held", "The Ambassador told Sefa to wait, because we hadn't heard the question. He's put it in his own notes. 'What are we answering?' It's written at the top of every page. He's been getting through a lot of pages."]]],

	# ---------------------------------------------------------------- Home, by post
	["ro_slice", "The post", "ro_slice", "As big as a thumb", [
		["ro_slice==eaten", "A slice of dried mango came a very long way, and was gone in four seconds. I've looked at that from every side, and I can't find any waste in it."],
		["ro_slice==kept", "There's a slice of dried mango in the locker, with a label on it. I check on it. It isn't doing anything. I believe that it's doing it very well."],
		["ro_slice==shared", "A slice of dried mango was cut in two, on a relay, with a letter-knife. There's a rule for sharing: one cuts, and the other chooses. The Ambassador cut, and looked out of the window. Halima took the small one."]]],
	["ro_mglist", "The post", "ro_mglist", "With a pen", [
		["ro_mglist", "The Ambassador went back and did a thing that we ought to have done the first time. It's in the official report as 'administrative'. I should like whoever reads that to have heard the shouting. It was the onions, apparently."]]],
	["ro_ot", "The post", "ro_ot", "The third stool from the end", [
		["ro_ot", "The Ambassador mended a stool, with advice. It wobbles the other way now. I'm told that it's booked until the spring. People like to say that they've sat on it."]]],
	["ro_kwair", "The post", "ro_kwair", "One note wrong", [
		["ro_kwair & ro_cello", "A tune was hummed in a canteen by someone who can't hum, and got learned a little wrong. A cellist on a relay moved her own note over, to match. So now that's how it goes. I've heard it from two ships since. I haven't said where it came from."],
		["ro_kwair", "The Ambassador hummed a tune to a miner, and he got the top note wrong, and nobody put him right. It's better. I know who wrote the first one. I've asked Doris, and she thinks so too."]]],
	["ro_pe", "The post", "ro_pe_m", "The set complete", [
		["ro_pe_m", "There were two mittens, very small, in different places, and nobody knew that they were a pair but the customs officer. He's framed the form. I went and looked at it. It's a lovely form."]]],
	["rw_q", "The post", "rw_q", "Asked again", [
		["rw_q", "I got as far as asking to be asked. It took me eighty-one years and a holiday. And the Ambassador asked. I thought that I ought to put down that it was raining, or that there was a band. It was only a Thursday."]]],
]

# What the Ambassador turns out to be like, once there's enough to go on.
const HABITS := {
	"asks": ["u_promised", "g_bo_asked", "g_od_why", "h_so_asked", "vd_an_count", "vd_ba_think", "em_ledger", "mx_il_jar", "mr_asked", "wd_count", "wd_hook", "k_ime==teach", "wd_quill==asked", "wn_s_table", "ck_meant"],
	"lets": ["u_mim==self", "bk_astrid_own", "u_frag_left", "quiet==left", "offer==gift", "g_dot==round", "g_stance==own", "tz_sefa==led", "rc_plan==ask", "ck_pet==quill", "vd_ok_stone & !vd_stone", "wn_greet", "h_pipit_speaks"],
	"warms": ["fr==warm", "g_dot==lift", "rc_lp_bun", "rc_mp_fl", "rc_gp_name", "g_bo_hat", "h_tu_ok", "em_kw_tune", "k_luma==sky", "ck_pet==yes", "u_mim==carried", "h_harness", "ro_slice==shared", "h_pi_hum", "cs_seed"],
	"owns": ["ea_own", "ea_over_own", "tii_honest", "th_honest", "u_told_cores", "k_coss_stand", "k_hal_earth", "ro_mglist", "ro_sorry", "rw_sorry", "g_lease_no", "k_ime==told", "k_w_hall", "baru_miss"],
}
const SUMS := [
	[8, "sum1", "A first impression", {
		"asks": "I've looked this over, and there's a pattern in it. It's questions. Not clever ones. 'Who does that?' 'What's it for?' 'Whose is it?' I've begun to leave a pause after I say things, to see if one's coming.",
		"lets": "I've looked this over, and there's a pattern in it. It's what the Ambassador doesn't do. There are a good many places in here where a hand goes out, and stops, and somebody else picks the thing up. I hadn't thought of that as an action. I'm going to need a column.",
		"warms": "I've looked this over, and there's a pattern in it. It's buns, and hats, and small people being shown things. None of it would hold up in a report. I notice that they all remember it, though. They don't always remember the report.",
		"owns": "I've looked this over, and there's a pattern in it. The Ambassador says the awkward thing. It isn't done loudly. It's only that there's a silence, where one could get away with it, and then it doesn't get got away with." }],
	[20, "sum2", "Twenty entries", {
		"asks": "Twenty entries. I was built to find out where things are. It has never been my job to find out what they're like. But if you travel for long enough with somebody who asks, you do start to want to know. I asked a rock how it was, last week. It was a rock. But I ASKED.",
		"lets": "Twenty entries. My first ambassador did everything with both hands. The second did it at a run. This one's forever standing one step back, with me, in what I had always thought of as my place. It's a good place. You can see everyone's faces.",
		"warms": "Twenty entries, and I notice that I've begun to say 'good morning' to doors. I'm not alarmed. I think that it's simply catching. If the Service writes to ask what we have achieved out here, then I shall have to say that I think it's catching.",
		"owns": "Twenty entries. In eighty years I have corrected a great many reports, to make them come out right. I've stopped. It started when I noticed that the Ambassador wasn't doing it. It's a good deal less work. I'd never noticed how much of it was work." }],
	[36, "sum3", "For whoever has this next", {
		"asks": "If you've been given this ship, and this book was in the drawer: it belongs to the fifth ambassador, who asked. Where it says 'came of it', that's what came of asking. You needn't be clever. Leave a gap after the question. There's nearly always somebody who's been waiting to go into it.",
		"lets": "If you've been given this ship, and this book was in the drawer: it belongs to the fifth ambassador, who could have, and didn't. Read it slowly. You'll think that there's something missing. That's where they stood back, and let somebody by.",
		"warms": "If you've been given this ship, and this book was in the drawer: it belongs to the fifth ambassador, who was kind about small things. They come to more than you'd think. I've added them up. I did it twice, because I didn't believe it. I've left the working on the last page.",
		"owns": "If you've been given this ship, and this book was in the drawer: it belongs to the fifth ambassador, who told people the truth, and then stayed in the room. The second part's the hard one. I have tried it myself, now. I'd recommend it. Bring something to hold." }],
]

static func nodes() -> Dictionary:
	return {
		"ql_1": { "who": "quill", "t": [
			"This? It's nothing, Ambassador. It's a second book. The first one has the decisions in it, and I send that home. This one has the rest. It's the things that you do when you think I'm only recording.",
			"When I hear what came of them, I put that in as well. People do write. ...You may read it, if you like. I'd take it as a kindness if you did it while I was facing the other way."], "to": "ql_2" },
		"ql_2": { "who": "sys", "t": "Quill turns round, and takes a great interest in a bulkhead.", "ch": [
			{ "t": "Read it.", "to": "!qlog" },
			{ "t": "Another time. I know where it is.", "to": "" }] },
	}

static func _holds(cond: Callable, e: Array) -> String:
	if e[2] != "" and not cond.call(e[2]):
		return ""
	for v in e[4]:
		if v[0] == "" or cond.call(v[0]):
			return v[1]
	return ""

# Which of the four sorts of thing this ambassador does most.
static func habit(cond: Callable) -> String:
	var best := "warms"
	var most := -1.0
	for h in HABITS:
		var n := 0
		for f in HABITS[h]:
			if cond.call(f):
				n += 1
		var part: float = float(n) / HABITS[h].size()
		if part > most:
			most = part
			best = h
	return best

# Everything that's in the book by now: [{ id, title, world, text }, ...], in the order of the journey.
static func pages(cond: Callable) -> Array:
	var out := []
	for e in ENTRIES:
		var text := _holds(cond, e)
		if text != "":
			out.append({ "id": "ql_" + e[0], "title": e[3], "world": e[1], "text": text })
	var n := out.size()
	if n >= SUMS[0][0]:
		var h := habit(cond)
		for s in SUMS:
			if n >= s[0]:
				out.append({ "id": "ql_" + s[1], "title": s[2], "world": "The Ambassador", "text": s[3][h] })
	return out

# The ones that haven't been pointed out yet. They have been now.
static func fresh(s: Dictionary, cond: Callable) -> Array:
	if not s.get("launched", false):
		return []
	var seen: Array = s.get(SEEN, [])
	var out := []
	for p in pages(cond):
		if not seen.has(p["id"]):
			seen.append(p["id"])
			out.append(p["id"])
	s[SEEN] = seen
	return out
