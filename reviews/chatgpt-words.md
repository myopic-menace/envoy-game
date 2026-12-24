# Envoy — dialogue and player-facing text edit

**SPOILERS BELOW.** For the writing/implementation team. Do not present the source lines or proposed late-game examples to an unspoiled player.

Reviewed main at `799584ee2369f778f32fc305eefb1edd022c0907`, 1.27.3. The separately committed design critique was finished before this pass; main was rechecked and had not changed. I retrieved all 225 scoped text-source/doc files without read failures and systematically scanned 11,533 candidate visible literals from production GDScript and JSON, including story dialogue, all per-world files and return trips, Codex records, missions, hints, choices, asides, living-world observations, repeat inspect strings, menu and controller activity instructions. I cross-read surrounding nodes and associated flags/response for selected edits. Not all generated permutations were rendered; I did not play each route on hardware, measure actual font wrapping, inspect text baked into art, or listen to the audio. This is an editorial source review, not a bug review. External factual claims weren't independently researched; continuity comparisons below are internal to the game. I kept deliberate character speech, children's stylized writing, special lore phrasing and intended British editorial voice unless meaning was unclear.

## 101 proposed lines, worst first

Start with continuity and the clear transcription error, then player-facing instructions, repetition and character voice, then dense small-screen lines. All are exact decoded literals from the pinned source (line numbers link to that commit), not GDScript syntax. Use escaped quotes/newlines when implementing. Leave node IDs, all option/condition/effect flags, minigame score and difficulty rules, names, speaker identities, exact legal/ritual terms, major choice semantics and plot events unchanged. Preserve placeholders and dynamic button tokens. The proposal to shorten intro text is not a proposal to make the mini easier; the existing feedback, timing and controls still apply. For actual screen height, test normal and largest text on a 1280×800 Deck. The dialogue already wraps and paginates; shortening a last-page question helps prevent needing smaller text. Don't remove the deliberate quiet of grief, first contact, consent, or final emotional moments in the name of speed.

### 1. [game-SPOILERS/story_verdance.gd:333](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_verdance.gd#L333)

- **Current:** `Four years of fruit on a sill. They come where the food is, and they've learned which noise opens the window. I'm sorry. So does my cat. It stands, since you've signed. I must file an appeal; and on that ground it won't stand long.`
- **Problem:** Continuity/readability: literal signing follows this line at 347. Preserve conditioning evidence, cat comparison and appeal.
- **Replacement:** `Four years of fruit on a sill. They learned the noise that opens the window; so has my cat. Once you sign, it stands for now. I'll appeal on that ground.`

### 2. [game-SPOILERS/story_verdance.gd:334](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_verdance.gd#L334)

- **Current:** `I believe that you believe it. So did I, about several things, before I measured them. You've signed; it stands. The appeal will take perhaps five years. I'd use them, Ambassador. 'I know what I saw' has never yet survived a tribunal.`
- **Problem:** Continuity/readability: line 347 performs the signature after this speech. Keep the five-year appeal and distinction between conviction and measurement.
- **Replacement:** `I don't doubt your conviction, Ambassador. I've been wrong before measuring, too. Once signed, it stands. Appeal may take five years. 'I know what I saw' won't survive it.`

### 3. [game-SPOILERS/story_reach.gd:193](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_reach.gd#L193)

- **Current:** `We could go. The tug has a line, and the Hadal have eleven days. It would be slow, and dull, and nobody would come to harm. They'd get home. They only wouldn't know what happened to them.`
- **Problem:** Continuity: the route is available after rc_met_muro; Captain Muro explicitly says eleven days of heat at initial call, eight remaining after three days (line 226). Avoid reintroducing the original count.
- **Replacement:** `We could go. The tug has a line, and the Hadal have eight days of warmth left. Slow, dull, safe. They'd get home. They just wouldn't know what happened.`

### 4. [game-SPOILERS/story_weekend.gd:114](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_weekend.gd#L114)

- **Current:** `Forty-one sockets, forty-one names, in forty-one kinds of handwriting. GERALD. LUNCH. MAGNIFICENT, which goes over the edge. TEA AT LAST. SUSAN. THE OTHER SUSAN. At the end there's a socket with a lamp blinking in it, and no name at all.`
- **Problem:** Continuity: forty-one named retired units (lines 9,14,37); this description explicitly includes an unnamed blinking position too. Describe the spare socket separately instead of asserting all forty-one sockets are named.
- **Replacement:** `Forty-one names in forty-one hands: GERALD. LUNCH. MAGNIFICENT (over the edge). TEA AT LAST. SUSAN. THE OTHER SUSAN. At the end a socket blinks, unnamed.`

### 5. [game-SPOILERS/story_verdance.gd:332](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_verdance.gd#L332)

- **Current:** `You've signed, so it stands; for now. But I must file an appeal, and on that ground I'll win it. I take no pleasure in telling you so.`
- **Problem:** Continuity: the visible signing occurs in vd_ru_seal at line 347, after the surveyor's reply. The player has confirmed the finding, not yet performed that depicted signature. Keep appeal and temporary effect.
- **Replacement:** `Once you sign, it stands for now. I must appeal, and on that ground I'll win it. I take no pleasure in telling you.`

### 6. [game-SPOILERS/story_small.gd:208](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_small.gd#L208)

- **Current:** `You and I have met the one who was left behind when they decided that, Ambassador. I don't think that anybody read it this wall. I should like to go back, one day, and do it.`
- **Problem:** Typo: stray 'it' creates an ungrammatical sentence on the Tessera-aware branch. Preserve Quill's wish to revisit.
- **Replacement:** `You and I met the one they left behind, Ambassador. I don't think anybody read this wall. I'd like to go back one day and see to that.`

### 7. [game-SPOILERS/story.gd:657](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story.gd#L657)

- **Current:** `It ended ten minutes ago. The examination is the last morning: what a candidate does when the marks are in, the ship is spoken for, and nobody is watching.`
- **Problem:** Clarity and repetition: the reveal is strong, but repeating ‘examination’ immediately after the previous examination sentence belabors it.
- **Replacement:** `It ended ten minutes ago. We were watching what you did when the marks were in and the ship seemed spoken for.`

### 8. [game-SPOILERS/story.gd:237](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story.gd#L237)

- **Current:** `The cradle aft was built for exactly one thing, and it's in your pocket.`
- **Problem:** Clarity: this is Quill's directional hint, not a riddle. The mission already says relic_set and the player has the fragment; name its destination without solving another puzzle.
- **Replacement:** `Put the fragment in the cradle aft. It's made for it.`

### 9. [game-SPOILERS/story.gd:154](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story.gd#L154)

- **Current:** `Tomas Adeyemi's thesis specimens are in the greenhouse, east of the fountain. One of three beds is dying and he doesn't know why.`
- **Problem:** Clarity: the mission says east, while hint at line 226 says south-east; use the more specific direction shared by arrival to the greenhouse.
- **Replacement:** `Tomas Adeyemi's thesis specimens are in the greenhouse, south-east of the fountain. One of three beds is dying.`

### 10. [game-SPOILERS/story_sedge.gd:10](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_sedge.gd#L10)

- **Current:** `Both cities have told you what they want. Neither has told you why the river behaves as it does. Walk. Look. Ask the old and the patient.`
- **Problem:** Clarity: Quill's line about three independent measurements at line 62 supplies an actual goal. The mission text says only ‘walk, look, ask’. Keep exploration open.
- **Replacement:** `Both cities have spoken. Find at least three independent measurements, and ask First Measurer Thond. What makes the river behave this way?`

### 11. [game-SPOILERS/story_oum.gd:54](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_oum.gd#L54)

- **Current:** `One sample is an anecdote. I count three pools: beside the school, east of the stones; beside the weaver's awning, west; and one far out on the flats, south-west, past the last lantern. We've scanned %d.`
- **Problem:** Clarity: the hint holds four pieces of information, including progress. Make it scannable and preserve %d.
- **Replacement:** `Three pools: school east of the stones, weaver west, flats south-west past the last lantern. Scanned: %d of 3.`

### 12. [game-SPOILERS/story_gala.gd:55](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_gala.gd#L55)

- **Current:** `Four contests. For each, somebody on this fairground knows how to win it, and somebody small could very nearly enter it. When you've done what you can, the Grand Marshal will sound the gong.`
- **Problem:** Clarity: the critical advice is finding people who can prepare or compete, not just generic ‘do what you can’. Keep the call to the Marshal.
- **Replacement:** `Ask the people who know the four contests. Find out how the Nim could enter them. Then tell the Grand Marshal you're ready.`

### 13. [game-SPOILERS/story_kiln.gd:47](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_kiln.gd#L47)

- **Current:** `The Speaker is in the great hall at the north end of the city, across the centre bridge. But she didn't send that message. I'd also try the school, west of the square, the records office, east of it, and the foundry in the north-east. Somebody here is waiting for us.`
- **Problem:** Clarity/readability: location list with three alternatives, retain all directions and suspicion.
- **Replacement:** `Speaker: great hall, north across the centre bridge. She didn't send the message. Try the school west of the square, records east, and foundry north-east.`

### 14. [game-SPOILERS/story_halcyon.gd:46](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_halcyon.gd#L46)

- **Current:** `The bell is locked. Matron Ovessa, in the pearl dome at the middle of the city, decides who goes below, and Harbourmaster Tuck, on the west raft, holds the key. I'd ask her first and him second.`
- **Problem:** Clarity: specify the two-step permission then key order in a compact hint.
- **Replacement:** `Ask Matron Ovessa in the central pearl dome for permission, then Harbourmaster Tuck on the west raft for the bell key.`

### 15. [game-SPOILERS/story_verdance.gd:37](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_verdance.gd#L37)

- **Current:** `The director is in the comms hut: the small one under the dish, at the north end of camp. I'd hear what she thinks would count as proof before we go looking for any.`
- **Problem:** Clarity: the first action is finding the director; the last sentence is a long philosophical setup before it.
- **Replacement:** `Director Ansah: north comms hut, under the dish. Ask what would count as proof before we look for it.`

### 16. [game-SPOILERS/story.gd:153](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story.gd#L153)

- **Current:** `The Selection Board sits in the Great Hall, at the north end of campus. Candidates go in when they are ready. Once you go in, the morning is over, so finish anything you want to finish first.`
- **Problem:** Clarity/readability: foreground the only point of no return in the campus morning.
- **Replacement:** `Great Hall, north end of campus. Enter when ready: going in ends the morning. Finish optional errands first.`

### 17. [game-SPOILERS/story_reach.gd:31](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_reach.gd#L31)

- **Current:** `Three people, three theories, and all of them in the engine room, through the lower door of the bridge. The intake is on the right, the heart in the middle, and the log drum on the left. I should look at each.`
- **Problem:** Clarity: the three physical checks need distinct locations and action.
- **Replacement:** `Engine room, lower door of bridge. Check intake (right), heart (middle), log drum (left). Three people, three theories.`

### 18. [game-SPOILERS/story_went.gd:32](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_went.gd#L32)

- **Current:** `She has said no, or she will. The child knows a game about carrying things. I'd ask the child.`
- **Problem:** Clarity: repeated pronouns obscure the optional activity; name its host and task.
- **Replacement:** `She has said no, or she will. Ask the child about the carrying game.`

### 19. [game-SPOILERS/story_stations.gd:53](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_stations.gd#L53)

- **Current:** `The Auctioneer told us how the sale works. Nobody has told us where the lot came from. The clerk in the dock is carrying the consignment papers. And a great deal else.`
- **Problem:** Clarity: current goal asks about provenance; identify clerk and papers first.
- **Replacement:** `Ask the dock clerk for the lot's consignment papers. We know how it will sell, but not where it came from.`

### 20. [game-SPOILERS/story_harbour.gd:36](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_harbour.gd#L36)

- **Current:** `They begin at a quarter to seven, Ambassador, and the one in the dinner jacket says when. I'd tell them that we're ready. ...I'm not, particularly.`
- **Problem:** Clarity: which dinner-jacket character to speak to and when; preserve Quill's gentle uncertainty.
- **Replacement:** `Tell Stay Tuned, in the dinner jacket, you're ready. They begin at quarter to seven. ...I'm not, particularly.`

### 21. [game-SPOILERS/story_oum.gd:448](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_oum.gd#L448)

- **Current:** `Ambassador. What is making our water forget itself?`
- **Problem:** Repetition: this entire question is repeated as the next node's prompt at line 449. Keep the council's invitation, let the question land once with its answers.
- **Replacement:** `Ambassador. We've heard our own voices. Now we'd hear yours.`

### 22. [game-SPOILERS/story.gd:664](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story.gd#L664)

- **Current:** `This morning a classmate asked one of you for help, and was told there wasn't time. There was time. There is nearly always time. I say that without anger; I've said 'not now' myself, and I remember each one.`
- **Problem:** Repetition: the three consecutive statements about time hammer the point. Restore the Director's humility.
- **Replacement:** `A classmate asked for help this morning and was told there wasn't time. I remember saying 'not now' myself. I remember every one.`

### 23. [game-SPOILERS/story_kiln.gd:68](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_kiln.gd#L68)

- **Current:** `Kiln. Nine days. The request is one line: 'We do not need help. We need a witness.' In eighty-one years I have never carried a request that began by refusing us. I don't know what to pack.`
- **Problem:** Repetition: Quill's eighty-one years appears in many unrelated scenes; the ‘witness rather than help’ request itself is a stronger distinctive opening.
- **Replacement:** `Kiln. Nine days. 'We do not need help. We need a witness.' I don't believe we have a packing list for that.`

### 24. [game-SPOILERS/story_reach.gd:290](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_reach.gd#L290)

- **Current:** `That's all three, Ambassador. The ice is too late and the crack is too old. I have been a survey unit for eighty-one years, and I should like very much not to say what I am thinking until you have said it to the Objector.`
- **Problem:** Repetition: Quill's eighty-one years (story.gd:172,431,722 etc.) shouldn't recur when an evidence summary has a stronger character-specific observation.
- **Replacement:** `All three, Ambassador. The ice is too late, the crack too old. I'd like to hear what you make of it before I give the Objector my answer.`

### 25. [game-SPOILERS/story_clinker.gd:49](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_clinker.gd#L49)

- **Current:** `In eighty-one years I have been addressed as 'it', 'that', 'the unit', and once as 'mind your backs'. A person made of rainbows has just called me 'Your Excellency'. I'm going to give it one more hour.`
- **Problem:** Repetition: the age appears in many Quill speeches; the contrasting forms of address are the excellent actual joke.
- **Replacement:** `I've been addressed as 'it', 'that', 'the unit', and once as 'mind your backs'. Somebody made of rainbows called me 'Your Excellency'. I can stay an hour.`

### 26. [game-SPOILERS/story_went.gd:166](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_went.gd#L166)

- **Current:** `We have stood in the middle of that, Ambassador. I don't think they know that we have. I think that they are wondering how to ask whether we wiped our feet.`
- **Problem:** Voice/repetition: three ‘I think’ clauses dilute Quill's specific and dry etiquette observation. Keep the Tessera callback.
- **Replacement:** `We've stood in the middle of that, Ambassador. They don't know it. I suspect they're wondering whether we wiped our feet.`

### 27. [game-SPOILERS/story_reach.gd:192](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_reach.gd#L192)

- **Current:** `They asked for somebody to come and have a look, Ambassador. We've come. I think that we are supposed to do the second half.`
- **Problem:** Voice: this is a concise exit reminder. Let Quill's literal reading of the request do the work without two redundant clauses.
- **Replacement:** `They asked us to come and have a look. We've come. Looking is the other half of the request.`

### 28. [game-SPOILERS/story_sedge.gd:668](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_sedge.gd#L668)

- **Current:** `Four ambassadors carried pieces of that glass. None of them ever found a door. I should like it recorded that I am, for once, not unsettled. I am something else. I'll find the word.`
- **Problem:** Voice/repetition: Quill often requests a record; this moment of astonishment is stronger when it cannot classify its own reaction.
- **Replacement:** `Four ambassadors carried that glass. Not one found a door. Current status: not unsettled. Something else. I'll find the word.`

### 29. [game-SPOILERS/story.gd:660](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story.gd#L660)

- **Current:** `This morning a classmate of yours was in the greenhouse, watching three years' work die and too shy to call out. Nobody in this Hall went in and asked. I don't say it to shame you. The door was open. I say it because out there the door is usually shut.`
- **Problem:** Readability and warmth: this branch knows the player did not meet Tomas, not what every other candidate did. Preserve the warning without universal blame.
- **Replacement:** `A classmate watched three years' work die, too shy to call out. The greenhouse door was open. Out there it often isn't.`

### 30. [game-SPOILERS/story.gd:661](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story.gd#L661)

- **Current:** `This morning a candidate with every reason to hurry stopped for a classmate's dying plants. And did not hand him the answer. Asked him one question, and let him find it. Mr Adeyemi presented the best thesis this Board has heard in years, and it was his.`
- **Problem:** Readability: the result is the excellent thesis and Tomas's own discovery. Don't explain the same moral twice in the celebration.
- **Replacement:** `A candidate stopped for Mr Adeyemi's plants and asked one good question. He found the answer. The best thesis we've heard in years was his.`

### 31. [game-SPOILERS/story.gd:662](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story.gd#L662)

- **Current:** `This morning a candidate with every reason to hurry stopped for a classmate's dying plants, and saved them. Mr Adeyemi could not tell the Board why the cure worked. The plants will live. We'd have liked the botanist to grow as well.`
- **Problem:** Readability: let the contrast stand without repeating the lesson.
- **Replacement:** `A candidate saved Mr Adeyemi's plants this morning. He couldn't tell us why the cure worked. The plants will live. We'd have liked the botanist to grow as well.`

### 32. [game-SPOILERS/story.gd:663](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story.gd#L663)

- **Current:** `This morning a candidate stopped for a classmate's dying plants, and gave him an answer with great confidence. It was the wrong answer. He believed it because of who said it. Remember how that felt. It is the most dangerous thing you will carry.`
- **Problem:** Readability: retain the consequence and danger of authority, without a second reminder after the wrong answer.
- **Replacement:** `A candidate stopped for Mr Adeyemi's plants and confidently gave the wrong answer. He believed it because of who said it. That is a dangerous thing to carry.`

### 33. [game-SPOILERS/story.gd:671](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story.gd#L671)

- **Current:** `One of you told us, plainly, though it cost a classmate dearly and could be mistaken for ambition. It wasn't ambition. I watched your face. Ms Varga is deferred one year. She has asked me to say she bears no grudge. I'm not sure I believe her yet.`
- **Problem:** Readability: preserve the report, deferment and Ines's reaction while cutting legalistic repetitions.
- **Replacement:** `One of you reported her, at a cost to a classmate. I watched your face. It wasn't ambition. Ms Varga is deferred one year. She says she bears no grudge. I'm not sure yet.`

### 34. [game-SPOILERS/story.gd:674](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story.gd#L674)

- **Current:** `One of you knew, and said nothing. I won't say it was wrong. I'll say that out there nobody will be watching, and you will have to know the difference between mercy and convenience without me.`
- **Problem:** Readability: keep the order-sensitive fact that someone knew and stayed silent, and the moral discomfort, in a concise line.
- **Replacement:** `One of you knew and said nothing. I won't call it wrong. Out there you'll have to distinguish mercy from convenience without me.`

### 35. [game-SPOILERS/story.gd:613](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story.gd#L613)

- **Current:** `Candidate {name}. You're early. I ought to say that once you sit down, the morning's over. There's a young man in the greenhouse having a bad day with a flowerbed, and Candidate Varga didn't sleep, and isn't telling anybody why. We don't mind waiting. The Proctor has brought a sandwich.`
- **Problem:** Readability: a choice prompt with a 287-character question is a lot on a Deck, and the action boundary is key. Preserve both optional pointers and Hale's sandwich.
- **Replacement:** `Candidate {name}. Once you sit, the morning's over. Tomas is in the greenhouse with a dying bed; Varga hasn't slept. We can wait. Hale brought a sandwich.`

### 36. [game-SPOILERS/story.gd:273](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story.gd#L273)

- **Current:** `Rankings went up at dawn, on the board by the fountain. Kiran and Noor are down there already, waiting for you and pretending that they aren't. I haven't looked. I'm ninth, I can feel it. I've always been a ninth sort of person.`
- **Problem:** Readability: retain the fountain, friends, and Pim's ninth-place self-knowledge, but not every explanatory phrase before the first walk.
- **Replacement:** `Rankings are up by the fountain. Kiran and Noor are pretending not to wait for you. I haven't looked. I can FEEL ninth. I'm a ninth sort of person.`

### 37. [game-SPOILERS/story.gd:749](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story.gd#L749)

- **Current:** `The long-range set. Transit time to Earth from here: nothing. From anywhere you're going: nineteen days. There are three messages waiting. Kiran: a route map with one dot circled. Noor: one word in a script you can't read. And Pim: 'TESTING. Is this on? Write back. No hurry. Ha.'`
- **Problem:** Readability: first ship comms inspection has three amusing messages and the key delay; put them in short distinct clauses.
- **Replacement:** `The long-range set. Earth is instant from here, nineteen days away out there. Kiran: one circled dot on a map. Noor: one word you can't read. Pim: 'TESTING. Write back. No hurry. Ha.'`

### 38. [game-SPOILERS/story.gd:498](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story.gd#L498)

- **Current:** `That's my thesis. That's a BETTER thesis. 'Hesper starwort cannot be helped by anyone who thinks it's alone.' I need to rewrite my opening. I have two hours. Go, go, I'm fine!`
- **Problem:** Readability: this is a character-led aha, no need to repeat “I need to rewrite” after the discovery. Preserve his phrased thesis and time-to-Board.
- **Replacement:** `That's a BETTER thesis: 'Hesper starwort cannot be helped by anyone who thinks it's alone.' Two hours to rewrite it. Go, go, I'm fine!`

### 39. [game-SPOILERS/story_sedge.gd:729](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_sedge.gd#L729)

- **Current:** `Ambassador. Once you speak at the weir, it's spoken. Both cities will act on it, and we will leave. If there's anything you still mean to look at, or anyone you mean to ask, now is when.`
- **Problem:** Readability: consequential prompt; preserve the point of no return and permission to look first.
- **Replacement:** `At the weir, both cities will act on what you say. Then we leave. Finish anything you still want to see or ask. Ready?`

### 40. [game-SPOILERS/story_sedge.gd:776](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_sedge.gd#L776)

- **Current:** `You tell them about the socket, and the fragment that fits it, and that you could have set it there yourself and didn't, because it is their river. Then you take it out of your pocket, warm as a hand, and put it down on the stone between the two cities, and step back.`
- **Problem:** Readability: this is an action the player chose; don't re-explain why at such length.
- **Replacement:** `You explain the socket and the fragment. You could have fitted it yourself. Instead, you lay it, warm as a hand, on the stone between the cities and step back.`

### 41. [game-SPOILERS/story_sedge.gd:837](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_sedge.gd#L837)

- **Current:** `You have told the truth to two peoples who had no reason yet to trust you with it, or each other. By full dark there are Ilu boats ramming the lower gate and Korr with poles pushing them off. The fragment sits on the stone, and nobody will touch it first.`
- **Problem:** Readability: preserve the consequence and immediate stakes of premature disclosure, in a quick scene beat.
- **Replacement:** `By full dark, Ilu boats ram the lower gate. Korr push them back with poles. Neither trusts the other enough to touch the fragment on the stone.`

### 42. [game-SPOILERS/story_sedge.gd:36](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_sedge.gd#L36)

- **Current:** `Written by Ambassador Ostrow. Hathe may finish its measuring weir; the floods are guaranteed 'for the lifetime of the signers'. The Ilu signers were all dead within twelve years. The Korr signers are all alive. When the weir was finished, five years ago, nothing in the Accord stopped Hathe closing it.`
- **Problem:** Readability: the timeline and asymmetric lifespans are the critical fact in this Codex record; keep exact timing and quoted clause.
- **Replacement:** `Ostrow's Accord guaranteed floods 'for the lifetime of the signers'. The Ilu signers died within twelve years; the Korr all live. When the weir finished five years ago, the Accord no longer stopped Hathe closing it.`

### 43. [game-SPOILERS/story_oum.gd:11](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_oum.gd#L11)

- **Current:** `Lowtide drinks from glowmoss pools. One is failing. Look at all of them, and at whatever is near them: the school pool east of the stones, the weaver's pool to the west, and one far out on the flats to the south-west.`
- **Problem:** Readability/clarity: name the three pool locations in short actionable clauses, retain the nearby-object instruction.
- **Replacement:** `Inspect all three glowmoss pools and their surroundings: school east of the stones; weaver west; far pool south-west on the flats.`

### 44. [game-SPOILERS/story_oum.gd:58](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_oum.gd#L58)

- **Current:** `A hypothesis is cheap. To test it we'd change one thing, for one patch of moss, and nothing else. The weaver, west of the stones, makes cloth that light can't get through.`
- **Problem:** Readability: one instruction matters, stated in the mission as well. Preserve controlled variable and location.
- **Replacement:** `Change one thing for one patch of moss. The weaver west of the stones makes lightproof cloth.`

### 45. [game-SPOILERS/story_oum.gd:364](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_oum.gd#L364)

- **Current:** `A tide marker hung with shells. The highest shell is a double-tide. Someone has tied a strip of red cloth just below it: the tide when the school pool began to fail. It is also, give or take a night, when the lamps went up.`
- **Problem:** Readability: direct comparison between start of failure and installation of lights is the evidence; retain double-tide, cloth and same-night estimate.
- **Replacement:** `Shell tide marker, highest at double-tide. Red cloth marks when the school pool began to fail — within a night of the lamps going up.`

### 46. [game-SPOILERS/story_oum.gd:462](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_oum.gd#L462)

- **Current:** `Ambassador. We hung a cloth over one of those lamps for a night, and in the morning the moss underneath was shining. I'd thought that was going to be the answer. I'd rather it were said now than on the way home.`
- **Problem:** Readability: a warning shown after a consequential selection must be simple and gentle; preserve test result and chance to reconsider.
- **Replacement:** `Ambassador. We covered one lamp for a night. The moss under it shone next morning. Before this goes on the record, shouldn't we mention that?`

### 47. [game-SPOILERS/story_oum.gd:463](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_oum.gd#L463)

- **Current:** `Ambassador, before that's written down. You stood under those lamps, and counted how long they've been lit. We haven't told anybody here about it. I think that they'd want to know.`
- **Problem:** Readability: preserve evidence of lamp duration and the fact that the council has not heard it.
- **Replacement:** `Ambassador, one thing before it's written. You counted how long those lamps are lit. They haven't heard those readings. I think they'd want to.`

### 48. [game-SPOILERS/story_gala.gd:14](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_gala.gd#L14)

- **Current:** `The Claim Match: the Great Pot, the Canyon Run, Tumble, and the Speaking. The burrow must win three; a tie goes to the claimant. Worth seeing first: Head Judge Wamba (pavilion, west side), Chef Odo and Bix (cook tent, east), Tully (skiff garage, south-east), Fenn (workshop in the canyon wall), Factor Vesh (blue caravan, south-west). When you're ready, tell the Grand Marshal.`
- **Problem:** Readability: a 377-character quest description buries locations and the three-win rule. Keep each location and the match rules; use compact sentences.
- **Replacement:** `Pot, Run, Tumble, Speaking: win three; ties go to Vesh. Prep: Wamba (west pavilion), Odo/Bix (east cook tent), Tully (SE garage), Fenn (canyon workshop), Vesh (SW blue caravan). Tell the Marshal when ready.`

### 49. [game-SPOILERS/story_gala.gd:24](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_gala.gd#L24)

- **Current:** `The canyon wall was never registered: the Fair Ledger must be signed 'in the claimant's own hand, unassisted', and it stands on a lectern two paces high. Factor Vesh read this, and registered a claim. A claim is settled by a match of four contests. A party must be represented by a champion 'of regulation stature'.`
- **Problem:** Readability: simplify the record while retaining registration, lectern, match and stature rules.
- **Replacement:** `The Fair Ledger is signed 'in the claimant's own hand, unassisted', on a two-pace lectern. The canyon wall was unregistered; Vesh filed a claim. Four contests settle it, with a champion 'of regulation stature'.`

### 50. [game-SPOILERS/story_gala.gd:137](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_gala.gd#L137)

- **Current:** `Rule 212. 'Each contestant shall cook at a station.' Sub-rule: 'A contestant may furnish their own.' Nobody has, in four centuries. The station provided is a pace and a half high. It is the same height for everyone.`
- **Problem:** Readability: preserve exact legal quote and measurements, shorten redundant phrasing.
- **Replacement:** `Rule 212: 'Each contestant shall cook at a station.' Sub-rule: 'A contestant may furnish their own.' Never used in four centuries. The supplied station is a pace and a half high.`

### 51. [game-SPOILERS/story_gala.gd:138](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_gala.gd#L138)

- **Current:** `Rule 3,340. 'A skiff shall be no longer than nine paces, stem to stern.' ...No. There is no minimum. I have checked. I checked again while you were blinking. Nobody ever thought to want a smaller one.`
- **Problem:** Readability/voice: keep Wamba's distinctive speed and exact rule number, omit redundantly stating the smaller-skiff point twice.
- **Replacement:** `Rule 3,340: 'A skiff shall be no longer than nine paces, stem to stern.' No minimum. I checked again while you blinked.`

### 52. [game-SPOILERS/story_gala.gd:146](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_gala.gd#L146)

- **Current:** `I cannot move a motion; I am the judge. But if the Grand Marshal puts one, from the floor, in session, I will rule on it. I have already written the ruling. I wrote it while I was reading.`
- **Problem:** Readability: preserve legal distinction and warm, dry revelation that the ruling is already written.
- **Replacement:** `I can't move a motion. I'm the judge. If the Grand Marshal does, from the floor in session, I'll rule. I've written it already.`

### 53. [game-SPOILERS/story_gala.gd:374](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_gala.gd#L374)

- **Current:** `Admitted, as argument. It cannot change the law; nobody with standing has moved that it should. But on this motion, on this evidence, the point is the burrow's.`
- **Problem:** Readability: a legal ruling reads better with short operative lines; preserve why ledger does not alter the law and who gets the point.
- **Replacement:** `Admitted as argument. Nobody with standing has moved to change the law. On this motion, on this evidence: point to the burrow.`

### 54. [game-SPOILERS/story_kiln.gd:13](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_kiln.gd#L13)

- **Current:** `Keeper Asha asks for nothing but that you see. The names, in the Memory Hall. The house under the glass. The glass itself, out on the field. And the paper that ordered it, which the Warden of Anvil keeps behind three seals.`
- **Problem:** Readability: precise evidence checklist is present but buried in a long sentence. Preserve every target and who holds the order.
- **Replacement:** `Witness the names (Memory Hall), house under glass, Glass Field, and the Removal Order the Warden keeps behind three seals. Asha asks only that you see.`

### 55. [game-SPOILERS/story_kiln.gd:429](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_kiln.gd#L429)

- **Current:** `Ambassador. Asha has not agreed to this. If you read it, four hundred people who are hidden will stop being hidden, tonight, and not by their own choice. I'll say it once.`
- **Problem:** Readability: this is a major-choice warning and the key fact is lack of consent. Don't add rhetorical guilt after the plain consequence.
- **Replacement:** `Ambassador. Asha hasn't agreed. Read it aloud, and four hundred hidden people will be exposed tonight, without choosing it.`

### 56. [game-SPOILERS/story_halcyon.gd:11](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_halcyon.gd#L11)

- **Current:** `Talk to the people this is happening to. A father in the sail loft, south of the dome. The harbourmaster on the west raft. An old scholar of the wind-harps, by the dome. And the children, who are at the Singing Dock on the east side, where they are not supposed to be.`
- **Problem:** Readability: four actual conversation destinations need to scan, especially on a small mission panel.
- **Replacement:** `Speak to the father (sail loft, south of dome), harbourmaster (west raft), scholar (wind-harps by dome), and children (Singing Dock, east).`

### 57. [game-SPOILERS/story_halcyon.gd:258](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_halcyon.gd#L258)

- **Current:** `'We have helped too much. We will listen now.' You've met them. That's what I can't get over. One of them, anyway, with a table laid. I'd wondered what it would sound like if they'd ever learned to stop. {name}, I think it sounds like this. I'm not going to sleep for a week.`
- **Problem:** Readability/voice: Noor's discovery can be breathless and excited without repeating ‘one of them’ and the final explanation. Keep the branching reference and name.
- **Replacement:** `'We have helped too much. We will listen now.' You've met one of them, with a table laid. {name}, I wondered what it would sound like if they'd learned to stop. This is it. I'm not sleeping tonight.`

### 58. [game-SPOILERS/story_halcyon.gd:256](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_halcyon.gd#L256)

- **Current:** `I'd like it noted that I identified structure first. I'd also like it noted that I couldn't have done the rest. The Matron should hear this. And then, I think, we should go and say hello properly.`
- **Problem:** Readability: preserve Quill's professional pride, modesty and next action.
- **Replacement:** `For the record, I spotted structure first. I couldn't do the rest. Tell the Matron. Then let's go and say hello properly.`

### 59. [game-SPOILERS/story_verdance.gd:14](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_verdance.gd#L14)

- **Current:** `Look for yourself. The lab (Okafor and six years of recordings), the quarters (Dr Lindholm), the mess (Bao). East of camp: the observation hide by the ringed garden, the platform tree, a heap of stones at the foot of a great tree, and whatever is in the roots to the north-east. Surveyor Thane is camped across the stream, south of the landing pad. He is waiting for you.`
- **Problem:** Readability: the longest mission instruction names seven things. Retain all actual destinations, use compact geographic clusters.
- **Replacement:** `Camp: lab (Okafor), quarters (Lindholm), mess (Bao). East woods: garden hide, platform tree, stones at the great tree, roots north-east. Thane waits across the stream, south of the landing pad.`

### 60. [game-SPOILERS/story_verdance.gd:329](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_verdance.gd#L329)

- **Current:** `A good ground. One good ground. Ambassador, I believe you; but my factors will say one observation is an anecdote, and the Convention lets them say it. I shall have to file. You have until the appeal is heard. Find it some company.`
- **Problem:** Readability: a legal consequence should be plain, but don't remove the character's supportive nuance.
- **Replacement:** `One good ground. I believe you, Ambassador, but my factors will argue it's an anecdote. I must appeal. Find corroboration before it is heard.`

### 61. [game-SPOILERS/story_verdance.gd:346](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_verdance.gd#L346)

- **Current:** `Then the finding is: not persons. The concession is open. ...I'll say one thing, off the record, since there is about to be no record but this. I had hoped you would find something. I looked. I don't think I knew how.`
- **Problem:** Readability: retain the final finding and sincere regret; the off-record phrasing repeats itself.
- **Replacement:** `Finding: not persons. The concession is open. Off the record, Ambassador, I had hoped you'd find something. I looked. I don't think I knew how.`

### 62. [game-SPOILERS/story.gd:678](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story.gd#L678)

- **Current:** `{name}. Stand up. You were chosen on merit; I want that understood. Not because someone else fell. The Board marked this morning as it has marked every morning for four years, and the answer was the same.`
- **Problem:** Readability: the name call and merit are the reward. Preserve the selection reason, don't deliver another exam lecture.
- **Replacement:** `{name}. Stand up. The Board has marked this morning as it marked the last four years. You were chosen on your own merit, not because someone else fell.`

### 63. [game-SPOILERS/story_reach.gd:174](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_reach.gd#L174)

- **Current:** `This one's a proper distress call, Ambassador, and the calmest I ever heard. 'Good evening. This is the Hadal survey ship Third Opinion. We have stopped. We have eleven days of warmth, and a list. Item one: would somebody come and have a look?' Three days out, between the lanes.`
- **Problem:** Readability: the calm list is the hook; preserve remaining warmth and travel time.
- **Replacement:** `The Hadal survey ship Third Opinion. 'Good evening. We have stopped. Eleven days of warmth, and a list. Item one: would somebody come and look?' Three days out.`

### 64. [game-SPOILERS/story_reach.gd:69](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_reach.gd#L69)

- **Current:** `Wick. First-year. Older than your sun looks. We Hadal and you people are about level, I'd say: we've the better pumps, and you've the better sandwiches. Wick's lot are so far up the road that they can't see either of us. And it came here to take Introductory Listening. I think about that a great deal.`
- **Problem:** Readability: keep character, scale, comparative technologies and course name; the wondering is the payoff.
- **Replacement:** `Wick. First-year. Older than your sun looks. Hadal and humans are about level: better pumps, better sandwiches. Wick's people are far ahead of us. It came here to take Introductory Listening.`

### 65. [game-SPOILERS/story_reach.gd:303](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_reach.gd#L303)

- **Current:** `And then they were frightened, and it was me. I was going to say so. I got as far as the window. They were all so busy being wrong. ...I didn't ask them. It's the first thing we're taught. I had nine minutes, and I didn't ask.`
- **Problem:** Readability: Wick's remorse should be heard immediately without saying the same admission twice; retain nine minutes, fear and lesson.
- **Replacement:** `They were frightened, and it was me. I'd meant to tell them; I got as far as the window. They were so busy being wrong. I'd had nine minutes. I didn't ask. It's the first thing we're taught.`

### 66. [game-SPOILERS/story_went.gd:86](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_went.gd#L86)

- **Current:** `Something on the long-range set, Ambassador. It isn't a call. It has only stopped being quiet. 'You may come. You need not.' Four days, to a place on the chart where there isn't anything. Couriers talk about dark ships out there. I had always put it down to the hour.`
- **Problem:** Readability: first call is wonderfully understated, preserve invitation and four-day travel. Reduce circuitous narration.
- **Replacement:** `A signal, not a call: 'You may come. You need not.' Four days to an empty point on the chart. Couriers talk of dark ships out there. I'd put it down to the hour.`

### 67. [game-SPOILERS/story_went.gd:225](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_went.gd#L225)

- **Current:** `When you come in, there's a very small person at the far end of the passage with your water flask in both arms. It is as big as they are. They have come forty ships. In every doorway, somebody is standing with their hands behind their back, looking at the ceiling, not helping as hard as they can.`
- **Problem:** Readability: preserve the water flask, forty ships and wonderful refusal to help, but fewer clauses.
- **Replacement:** `A tiny person in the passage holds your water flask in both arms. It is as big as they are. They've come forty ships. At every door, someone looks at the ceiling, not helping as hard as they can.`

### 68. [game-SPOILERS/story_stations.gd:336](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_stations.gd#L336)

- **Current:** `Tow's rigged! Here's the Shoals: ice and rock, all drifting, no two the same way. Find the Marigold, hold still beside her, and I'll throw the line. Three legs: out, in close, and home again dragging her. You fly. Or I call the rocks and you only steer.`
- **Problem:** Readability: dialogue before a detailed mini intro repeats all its controls. Keep the pilot choice, three legs, and tow objective.
- **Replacement:** `Tow's rigged. Out through the drifting Shoals, hold beside the Marigold to take the line, then bring her back. You fly. Or I call the rocks and you steer.`

### 69. [game-SPOILERS/story_stations.gd:165](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_stations.gd#L165)

- **Current:** `The Went. Yes. There are a handful of peoples out here with ships, and only one of them wants nothing. We sent them a factor once. He was gone a year. He came back with a bowl he had made himself, and he will not tell us what it cost. I think of them when I cannot sleep. I believe they sleep very well.`
- **Problem:** Readability: preserve the Went's cultural refusal, factor and own-made bowl. Keep the final thought.
- **Replacement:** `The Went want nothing. We sent a factor; he came back a year later with a bowl he'd made himself. He won't say what it cost. I think of them when I can't sleep. I expect they sleep well.`

### 70. [game-SPOILERS/story_earth.gd:100](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_earth.gd#L100)

- **Current:** `The Assembly votes on the future of the Outreach Service. The Review Board hears you first, in the hearing room, out along the colonnade. Then the Speaker will call you to the floor, through the double doors of the antechamber. The rest of the hill is yours to visit, or not.`
- **Problem:** Readability: long objective contains two essential directions. Keep the optional hill visit as separate short sentence.
- **Replacement:** `Review Board first: hearing room along the colonnade. Then answer the Assembly through the antechamber's double doors. The rest of the hill is yours to visit.`

### 71. [game-SPOILERS/story_earth.gd:296](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_earth.gd#L296)

- **Current:** `For the record, that is what the Ambassador told this Board on Selection Day, almost to the word. I had assumed that a year would change it. I have been an assessor for a long time, and I do like to be wrong now and then. It keeps the wrists supple.`
- **Problem:** Readability/voice: Lindqvist's dry pleasure at being wrong matters more than explaining it. Preserve callback to Selection Day.
- **Replacement:** `For the record, almost word for word what the Ambassador told us on Selection Day. I'd assumed a year would change it. Being wrong occasionally keeps the wrists supple.`

### 72. [game-SPOILERS/story_earth.gd:335](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_earth.gd#L335)

- **Current:** `Hold out your hand. There. It's a loan. The rim's stayed lit, look; it's said what it had to say. But you've calls left to make, and I've read your reports. Things out there open for one of these. They've waited two hundred years for it. They can wait until you're done.`
- **Problem:** Readability: keep the loan, still-lit rim, remaining calls and patience; no repeated justification.
- **Replacement:** `Hold out your hand. It's a loan. The rim's still lit, but you've calls left. Things out there open for one of these. They've waited two hundred years. They'll wait.`

### 73. [game-SPOILERS/story_tessera.gd:21](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_tessera.gd#L21)

- **Current:** `The makers of the gardens did everything for the people of Tessera. The people asked them to go. They said: soon, when you are ready. So one evening the Tesserans laid the table themselves, badly, and did not sit; they walked down the street into their minders' own ships, and went. Nobody knows where. That was the point of going.`
- **Problem:** Readability: Codex historical explanation bears heavy repetition; preserve order, plea, reply, badly laid table, escape and unknown destination.
- **Replacement:** `The makers did everything for Tessera. Asked to leave, they said 'soon, when you're ready'. One evening the Tesserans laid the table badly, didn't sit, and departed in their minders' ships. Nobody knows where.`

### 74. [game-SPOILERS/story_small.gd:15](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_small.gd#L15)

- **Current:** `Two messages from one settlement. 'Brink requires nothing. T. Kell.' And: 'Brink requires antibiotics, a pump seal, and for someone to make him say so. R. Menon.' The long hall is north of the landing field; the infirmary is the dome to its west; somebody is welding by the greenhouse, east.`
- **Problem:** Readability: two contradictory requests and three destinations; preserve the actual quoted requests and welding clue.
- **Replacement:** `'Brink requires nothing. T. Kell.' 'Brink requires antibiotics, a pump seal, and for someone to make him say so. R. Menon.' Hall north of pad; infirmary west; welder by greenhouse east.`

### 75. [game-SPOILERS/story_small.gd:119](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_small.gd#L119)

- **Current:** `One. Every spring, in no language I've got. It sounds like somebody counting. It goes by out past the relay, forty little gaps in the stars, nose to tail, no lamps. I flash the dish at them. They've never once flashed back. But they do dip, all forty, one after another. It takes ten minutes.`
- **Problem:** Readability: the recurring forty ships are a good mystery; preserve spring, counting, unreturned dish flash and dipping sequence.
- **Replacement:** `Every spring. Sounds like counting in no language I know. Forty dark gaps, nose to tail, beyond the relay. I flash the dish; they never flash back. They dip in turn. It takes ten minutes.`

### 76. [game-SPOILERS/story_small.gd:136](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_small.gd#L136)

- **Current:** `...A tick-box. 'Hold hard news until I'm done: yes, no.' Eleven years of lying awake, and it could have been a tick-box. Yes. Then it's theirs to choose and not mine to guess. I'll draft it tonight. I'll put my two hundred and fourteen in the annex, so they know why.`
- **Problem:** Readability: keep the actual new consent question and her count of 214; the recognition has already happened.
- **Replacement:** `A tick-box: 'Hold hard news until I'm done? Yes / no.' Eleven years of lying awake. I'll draft it tonight. Their choice, not my guess. Two hundred and fourteen in the annex, so they know why.`

### 77. [game-SPOILERS/story_weekend.gd:200](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_weekend.gd#L200)

- **Current:** `The Office of Equipment found that it had been wrong for sixty years, and that it had the paperwork to prove it. There were nine hundred units in the drawer. They were sent a form each. It was the longest queue that Doris ever put through, and she knew every one of them by the end.`
- **Problem:** Readability: preserve sixty years, nine hundred units, forms and Doris; shorten repeated ‘paperwork’ idea.
- **Replacement:** `Sixty years wrong, and the Office of Equipment had the paperwork to prove it. Nine hundred units in a drawer; one form each. Doris knew every one by the end of the queue.`

### 78. [game-SPOILERS/story_clinker.gd:146](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_clinker.gd#L146)

- **Current:** `A heap of iron and crystal, about as big as a sleeping dog. When the lightning goes, you can see a shoulder in it. It's humming two notes, over and over, with a gap where the third ought to be. There's a hollow in the middle of it the size of your fist, and nothing in the hollow.`
- **Problem:** Readability: an inspection clue should highlight its observable details: shoulder, missing third note, fist-sized hollow.
- **Replacement:** `Iron and crystal, the size of a sleeping dog. Between flashes, a shoulder. Two humming notes, and a gap for the third. A fist-sized hollow, empty.`

### 79. [game-SPOILERS/story_clinker.gd:200](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_clinker.gd#L200)

- **Current:** `They argued over whether it counted. It went on for a year. Then the child in question walked into the middle of the argument, sat down on Luckily's foot, and asked what everybody was cross about. The matter hasn't been raised since. It's called On Purpose. It chose that.`
- **Problem:** Readability: the year-long uncertainty and On Purpose name are sufficient. Preserve the child's chosen name, no imposed answer.
- **Replacement:** `They argued for a year. The child walked in, sat on Luckily's foot and asked why everyone was cross. No one raised it again. It chose its name: On Purpose.`

### 80. [game-SPOILERS/story_harbour.gd:68](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_harbour.gd#L68)

- **Current:** `She didn't open it. She said that there were two sorts of people, the ones who want to know and the ones who want to wonder, and that she'd always been told she was the first sort, and she'd like to give the other a try. She gave it to me to keep. It's in the drawer with the spare fuses. It has been there for fifty-nine years.`
- **Problem:** Readability: a long remembered conversation, keep knowing/wondering, drawer and fifty-nine years.
- **Replacement:** `She didn't open it. Said there were people who want to know and people who want to wonder. She'd always been the first; she wanted to try the other. It's in the spare-fuse drawer. Fifty-nine years.`

### 81. [game-SPOILERS/story_harbour.gd:165](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_harbour.gd#L165)

- **Current:** `The Set goes up nearly to the ceiling. They built it round the place where the wires talked, and polished it, and gave it a front like a cathedral. The dial glows. They don't know that. You could tell them. It's been glowing at an empty room for sixty years, tuned to the exact place on the dial where there isn't anything.`
- **Problem:** Readability: let the physical Set and glowing dial make the eerie scene. Preserve sixty years and empty tuning.
- **Replacement:** `The Set reaches the ceiling, polished like a cathedral. The dial glows. They don't know it. Sixty years, lighting an empty room, tuned to the exact place where there's nothing.`

### 82. [game-SPOILERS/story_quarter.gd:25](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_quarter.gd#L25)

- **Current:** `Somebody at Number Five has bought a trumpet, and it's done the children no end of good. They can all count to eight. Only now nobody up at the top end can hear the sea. They've come to the door about it. They're very quiet people. It took Maud a while to notice that they were there.`
- **Problem:** Readability: preserve comic cause/effect and quiet people at the door; no extra explanation.
- **Replacement:** `Number Five bought a trumpet. Children can all count to eight now, but the far end can't hear the sea. Some very quiet people came to the door. Maud took a while to notice.`

### 83. [game-SPOILERS/story_quarter.gd:126](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_quarter.gd#L126)

- **Current:** `A letter in pencil, from a flat with too many books in it. 'Dear Ambassador. They tell me that it went down well. I've had nine hundred letters. They're string! I've got a neighbour's boy in to feel them for me. I'm ninety-six, and I've a deadline. I can't thank you enough. I. Marsh.'`
- **Problem:** Readability: retain Ida's voice/900 letters, string reading assistance, age and deadline, in fewer clauses.
- **Replacement:** `Pencil letter, from a flat of books: 'Dear Ambassador, nine hundred letters! They're string. A neighbour's boy feels them for me. I'm ninety-six, and I've a deadline. Thank you. I. Marsh.'`

### 84. [game-SPOILERS/story_again.gd:652](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_again.gd#L652)

- **Current:** `A brown envelope, from the Office of Equipment. Inside is a letter, on official paper: 'Dear Sir or Madam, further to the nine hundred, we have found two more, behind a radiator. They'd like to know if there's a lawn.' Someone has added in pencil: 'I put the box there. For the name. I'm eighty-eight. I'm so glad somebody noticed.'`
- **Problem:** Readability: the Equipment Office's form and the pensioner's penciled note are distinct beats; shorten wrappers while preserving exact number, location and sentiment.
- **Replacement:** `Office of Equipment: 'Further to the nine hundred, we found two behind a radiator. Is there a lawn?' In pencil: 'I put the box there. For the name. I'm eighty-eight. So glad somebody noticed.'`

### 85. [game-SPOILERS/story_again.gd:656](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_again.gd#L656)

- **Current:** `It isn't a letter. It's a flat stone, by courier, thirty kilos, postage due. One side is covered from edge to edge with scratches, all of them the same. Quill holds the lamp to it. 'It says ON PURPOSE,' it tells you. 'Four hundred times. I think that it has just learned how to write its name.'`
- **Problem:** Readability: preserve flat stone, weight, postage due, four hundred scratches and name-learning epiphany.
- **Replacement:** `Not a letter: thirty kilos of flat stone, postage due. Scratches cover one side. Quill tilts a lamp: 'ON PURPOSE. Four hundred times. I think it's learned its name.'`

### 86. [game-SPOILERS/story_round.gd:423](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_round.gd#L423)

- **Current:** `...You came three days out of your way to say that. You could have sent a line. I should have, in your place. I'd have got the wording exactly right, and it wouldn't have been worth half so much. Then we are agreed. Neither of us has any authority. Shake hands. I'm told that one does.`
- **Problem:** Readability: Thessaly's formality and sincere concession matter. Retain three days, no authority, handshake; reduce restatement.
- **Replacement:** `Three days out of your way. I'd have sent a perfectly worded line, and it wouldn't mean half as much. We're agreed. Neither of us has authority. Shake hands? I'm told one does.`

### 87. [game-SPOILERS/story_round.gd:425](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_round.gd#L425)

- **Current:** `I was twenty-six, and I'd been sent to price a well. There was a woman there, drawing water, and she gave me some, in that cup. So I gave her a coin. She looked at the coin. She looked at me. And I saw that I'd said something dreadful, and I dropped the cup. I have never put that in a report.`
- **Problem:** Readability: keep the cup's origin, the attempted payment, and her embarrassment. Preserve her distinct exact, candid voice.
- **Replacement:** `At twenty-six, pricing a well, a woman drew water and gave me that cup. I gave her a coin. She looked at it. I knew I'd said something dreadful. Dropped the cup. Never put it in a report.`

### 88. [game-SPOILERS/story_supper.gd:79](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_supper.gd#L79)

- **Current:** `One page, Ambassador. I've filed treaties that came on a trolley. This one says that it's a place, and that people live in it. They'd been told no eleven times, and it was only that nobody had written down what anyone could see from the window.`
- **Problem:** Readability/voice: Quill's one-page treaty is the concrete payoff; preserve denial eleven times and what the record says.
- **Replacement:** `One page. I've filed treaties by the trolley-load. This says people live there. Eleven refusals, because nobody wrote down what anyone could see from the window.`

### 89. [game-SPOILERS/minigames.gd:42](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/minigames.gd#L42)

- **Current:** 
```text
Bring the ship to rest inside each docking ring.

{steer}: thrust. There is no air, so you keep drifting.
Hold {A}: brake.

Arrive slowly. Hitting rock costs time. Somebody has dropped their parcels: pick one up, and it's two seconds back.
```

- **Problem:** Readability: keep inputs, drift, slow arrival, rock penalty and parcel bonus; trim the preamble.
- **Replacement:** 
```text
Stop inside each docking ring.

{steer}: thrust (you keep drifting).
Hold {A}: brake.

Arrive slowly. Rocks cost time; a parcel gives two seconds back.
```


### 90. [game-SPOILERS/minigames.gd:43](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/minigames.gd#L43)

- **Current:** 
```text
Three hull panels are damaged, each in its own way. Repair them, then return to the airlock.

{steer}: thruster puffs (uses propellant).
Hold {brake}: brake (uses more).
{A} at a panel: start the repair.

Small puffs. Let yourself drift. If you see a spare canister going past, it's ours.
```

- **Problem:** Readability: short steps with all controls, fuel and return objective intact.
- **Replacement:** 
```text
Repair three panels, then return to the airlock.

{steer}: thruster puffs (uses fuel).
Hold {brake}: brake (uses more).
{A} at a panel: repair.

Small puffs. Coast. Pick up spare fuel canisters.
```


### 91. [game-SPOILERS/minigames.gd:45](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/minigames.gd#L45)

- **Current:** 
```text
Kiran's courier, your hands. Bring her to rest inside each marker ring on the way up the valley.

{steer}: thrust. The air is thin: you keep drifting, and she pulls left.
Hold {A}: brake.

Arrive slowly, and watch the snow for gusts. Clipping rock costs time. Any post you pick up on the way gives you two seconds back.
```

- **Problem:** Readability: preserve the sideways pull, gust warning, stop-inside-ring goal and parcel benefit.
- **Replacement:** 
```text
Stop inside each marker ring in Kiran's courier.

{steer}: thrust. She drifts and pulls left.
Hold {A}: brake.

Watch snow for gusts. Rocks cost time; post gives two seconds back.
```


### 92. [game-SPOILERS/minigames.gd:48](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/minigames.gd#L48)

- **Current:** 
```text
Three of Quillon's recorders hang on lines in the kelp. Read each one, then return to the bell.

{steer}: suit jets (uses air).
Hold {brake}: brake (uses more).
{A} at a recorder: see to it. Each one needs something different.

The big bubbles are good air. Swim through them.
```

- **Problem:** Readability: clarify three repairs, return, air and controls; don't bury the refill mechanic.
- **Replacement:** 
```text
Read three of Quillon's recorders, then return to the bell.

{steer}: suit jets (uses air).
Hold {brake}: brake (uses more).
{A} at a recorder: attend to it.

Swim through big bubbles for air.
```


### 93. [game-SPOILERS/minigames.gd:50](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/minigames.gd#L50)

- **Current:** 
```text
Three gates, and the third is the line. First one down wins.

{steer} left and right: steer. You keep drifting.
{steer} up: lean into it. Down: ease off.
Hold {A}: brake hard.

The pale streaks are wind: get into them. Go through a gate too fast and you'll be wearing it. The rocks do not move for anyone.
```

- **Problem:** Readability: preserve steer, accelerate/ease, brake, drifting, three gates, wind and speed penalty.
- **Replacement:** 
```text
Race through three gates to the finish.

{steer} left/right: steer and drift.
{steer} up/down: speed up/ease off.
Hold {A}: brake hard.

Catch pale wind streaks. Brake before a gate. Avoid rocks.
```


### 94. [game-SPOILERS/minigames.gd:51](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/minigames.gd#L51)

- **Current:** 
```text
Nine things that people have given you, and one locker.

{steer}: move what you're holding.
{X}: turn it round. {A}: put it there, or pick it up again.
{L1} and {R1}: hold something else.

Put one thing down on top of another and they'll change places. It does all go in. Quill has done the sum.
```

- **Problem:** Readability: keep all four dynamic input tokens and swapping behavior, keep Quill's dry reassurance.
- **Replacement:** 
```text
Nine gifts, one locker.

{steer}: move held item.
{X}: rotate. {A}: place or pick up.
{L1} / {R1}: select another.

Place on another item to swap them. It all fits. Quill checked.
```


### 95. [game-SPOILERS/minigames.gd:55](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/minigames.gd#L55)

- **Current:** 
```text
Six discs, and a board with numbers on it. The further you slide them, the more they're worth, until they go off the end and aren't worth anything.

Everybody in town has thirty. The thing is to finish with thirty as well.

{steer} up and down: move along.
Hold {A}, and let go: slide it.

They'll knock into one another. If you've got too many, that's how you get rid of some.
```

- **Problem:** Readability: target score of thirty, overshoot and collision strategy need to be visible first.
- **Replacement:** 
```text
Slide six discs to total EXACTLY thirty. Past the far end scores zero.

{steer} up/down: line up.
Hold {A}, release to slide.

Discs can bump each other out. Use that if you have too many points.
```


### 96. [game-SPOILERS/minigames.gd:56](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/minigames.gd#L56)

- **Current:** 
```text
It's a script, and it's going past. Wherever there's a ring in it, there's a noise missing.

The words will tell you which noise. There are four on the table: one on the left, one at the top, one on the right and one at the bottom.

{steer}: make the noise on that side, as they reach the ring.

If it's the wrong noise, don't worry. They'll manage. They've had sixty years of it.
```

- **Problem:** Readability: missing cue and corresponding direction, timing and low-stakes mistakes are the actual tutorial.
- **Replacement:** 
```text
The script scrolls. Rings mark missing sounds; the words tell you which.

{steer}: make the noise on that side as it reaches the ring.

Four sounds: left, top, right, bottom. If you miss, they'll manage.
```


### 97. [game-SPOILERS/minigames.gd:62](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/minigames.gd#L62)

- **Current:** 
```text
The tug is stronger than she looks, and slow to stop. Three legs: out through the ice, in close beside the ship to take the line, and away with her behind you.

{steer}: thrust. You keep drifting.
Hold {A}: brake.

Come to rest inside each ring. Collisions cost three seconds. What's on the line swings, so turn early.
```

- **Problem:** Readability: keep three legs, drifting, brake, three-second cost and towing turn advice.
- **Replacement:** 
```text
Three legs: through ice, stop beside the ship to tow, then bring her home.

{steer}: thrust (drifts).
Hold {A}: brake.

Stop inside rings. Hits cost 3 seconds. Turn early; the tow swings.
```


### 98. [game-SPOILERS/minigames.gd:63](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/minigames.gd#L63)

- **Current:** 
```text
Ice and rock, all of it drifting. Three legs: out, in close beside the tug, and home with her on the line.

{steer}: thrust. You keep drifting.
Hold {A}: brake.

Come to rest inside each ring. Collisions cost three seconds. She'll swing on the line, so turn early. The blue flares are worth two seconds back.
```

- **Problem:** Readability: keep leg order, 3-second collision penalty and blue flares, not duplicate wording from other flight intros.
- **Replacement:** 
```text
Through the Shoals, stop beside the tug, then tow her home.

{steer}: thrust (drifts).
Hold {A}: brake.

Stop inside rings. Hits cost 3 seconds. Turn early. Blue flares restore 2 seconds.
```


### 99. [game-SPOILERS/minigames.gd:70](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/minigames.gd#L70)

- **Current:** 
```text
Nine darts against Dolores, three at a time. Most points wins.

{steer}: move your aim. It won't keep still, and neither will she.
{A}: throw.

The thin inside ring counts treble, and the thin outside ring counts double. The middle is worth fifty. Loser says something nice about the winner's shift.
```

- **Problem:** Readability: nine darts, three rounds, scoring rings and input must be easy to scan, with the affectionate loser rule.
- **Replacement:** 
```text
Nine darts vs Dolores, three per round. Highest score wins.

{steer}: aim (it wobbles).
{A}: throw.

Inner thin ring: triple. Outer: double. Bull: 50. Loser compliments the winner's shift.
```


### 100. [game-SPOILERS/minigames.gd:72](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/minigames.gd#L72)

- **Current:** 
```text
Make six things into two heaps. She'll take the heap that she'd rather have, and you keep the other. It's at its best when neither of you can choose.

Left and right: touch a thing. Up and down: put it on the blue cloth, or on the gold.
{A}: offer the heaps.

The hearts are how much YOU'D like each thing. She isn't allowed to tell you how much she would. But look at her tea.
```

- **Problem:** Readability: a nontrivial fairness game must explicitly distinguish YOUR preferences from her likely choice. Keep tea clue, all inputs and 6 items.
- **Replacement:** 
```text
Split six things into two heaps. She chooses hers; you keep the other.

Left/right: select. Up/down: blue/gold cloth. {A}: offer.

Hearts show YOUR preferences. Look at her tea for hints about hers. Try to make both heaps equally tempting.
```


### 101. [game-SPOILERS/story_harbour.gd:275](https://github.com/myopic-menace/envoy-game/blob/799584ee2369f778f32fc305eefb1edd022c0907/game-SPOILERS/story_harbour.gd#L275)

- **Current:** `It was their door. ...I've got that letter still. I had it in my hand, just now. I'd told you all about it, and I still didn't say, 'What about the letter?' I think that perhaps I know why.`
- **Problem:** Readability and voice: preserve the unmentioned letter and quiet admission. Existing permission and original decision are unchanged.
- **Replacement:** `It was their door. The letter's still here. I had it in my hand a moment ago; I told you about it and still didn't ask. I think I know why.`

## Ten quieter beats for warmth or light humor

These are single optional lines in existing scenes/inspect opportunities, not new quests, running gags forced into serious speeches, or plotted events. Prefer a short day-to-day observation after an action; keep the relief of silence when a scene calls for it.

1. **The paperback on the dormitory shelf** — existing reference: story.gd:284; second.json:8. When the player inspects the book a second time, one optional observation: 'Inside the cover you've corrected the author's drawing of an alien. In the margin, in smaller writing: ASK FIRST.' Keep the existing second inspection if preferred; this is an alternative short extra observation, not a new object.

2. **The fountain pebble at the end of Selection Day** — existing reference: story.gd:307; second.json:2. When passing the fountain after the rankings: Pim: 'I found mine. It has a chip in it.' Pause. 'So do all the rest, apparently.' One incidental bit before the formal ceremony, not during the oath.

3. **Quill's luggage tally just before launch** — existing reference: story.gd:779–790; games_pack.gd:237. If the player finishes packing, one optional Quill line: 'I shall report the locker closed. Nobody has asked for that report. It will be a very short one.' Don't add a scoring or reward branch.

4. **A galley cupboard between large missions** — existing reference: story_wren.gd:53–55. On a later inspection of the spice jars, Quill: 'I've relabeled this one. It said “mild”. It was an opinion, Ambassador, not a measurement.' A small laugh about the robot's precision; no new items.

5. **A moment on the shore before the Oum investigation** — existing reference: story_oum.gd:113–131. After Dab's existing friendly hat conversation, optionally greet him again: 'A very tall person wore ONE hat. I asked where the others were. That's what they meant by an emergency.' Keep the genuine first meeting and upcoming water concern undisturbed.

6. **Wamba's exhausted paperwork after the fair** — existing reference: story_gala.gd:147. One later look at the rule scrolls: Wamba: 'I bought a second bookmark. There is no rule against it. Page forty.' A brisk character callback after proceedings, not during the disputed outcome.

7. **The pies for visitors on Weekend** — existing reference: story_weekend.gd:115. An optional second inspection: 'The card has a new tick next to APPLE. It also says: FOUR VISITORS WOULD BE IDEAL.' No actual new visitor count or allocation flag; it's the pie maker's hope.

8. **Tea on Concord, outside the serious negotiation** — existing reference: story_stations.gd:126–137. At the market stall after an existing meeting, Quill: 'Take what you need, leave the cup. I took a look at the price list. There wasn't one. Most refreshing.' Keep Thessaly's actual cup conversation and outcome unchanged.

9. **Sol's radio, after a casual listen on Brink** — existing reference: story_round.gd:70,90–91,305–310. At the radio once the tuning visit is over: Sol: 'I found somebody reporting the weather. I haven't got a window here, so I felt that it was meant for me.' Quill can answer 'It is very good weather, by the sound.' No new frequency or score.

10. **A moment before leaving the cats to their own business** — existing reference: cats.gd:123–127. Once the player has greeted both nearby cats, optional Quill observation: 'I've recorded that no treaty was required. I did draft two.' Let Ash/Chip behavior play; this is a one-off warm comment, not another collectible.

## Handoff checks

Use the existing dialogue and width checks, narrative callback and choice paging tests, activity intro controls check, and the story's ordinary order and unusual order tests after applying any accepted edits. Spot-check the selection ceremony with all five Tomas branches and Ines variants; Sedge evidence/commit; Oum council retraction; Verdance appeal branches; the Third Opinion's initial eleven days and post-arrival eight; Weekend board; and the changed mini-game intro pages with remapped controls. Check the longest goal and one dense last-page conversation at maximum text size and with the name at max length. Pay special attention to lines that repeat because an option is reoffered; a repeated *prompt* can be useful, a repeated exposition generally not. Preserve the original partial- and fully-informed outcomes. The file is recommendations only; no changes have been made to the game.
