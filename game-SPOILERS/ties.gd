extends RefCounted
# A card index of things from old Earth that nobody can explain. Each is a wave to another of
# the studio's games; none of it matters to the story. It can be read in the library, and
# aboard, on the small table in the observation room.

const CARDS := [
	"'A hat, brown, felt. Found with a magnifying glass, a great many cracker crumbs, and four metres of red string. The wearer was looking for something. To judge by the string, he found all of it.'",
	"'A room key on a plastic tag. One side says YAWNING GAP. The other says CHECKOUT IS AT ELEVEN. Three archivists have nodded off beside it. All three say that they had a lovely time.'",
	"'A small brass bell, for a desk, from a place called the Last Inn. Whoever rings it, everybody else feels that they ought to be carrying something. Kept in a drawer. Still goes off, a little before breakfast.'",
	"'A road sign, green: NEXT EXIT. Found with a paper map that had been folded wrongly by several people, and a list of whose turn it was to choose the music.'",
	"'A folder, red, marked THE CLAUS FILE. Contents: some glitter, half a biscuit, and one sheet with the word ALLEGEDLY on it, underlined.'",
	"'A cloth patch, off a pilot's sleeve: a little fleet, flying in close. On the back, in pen: everybody home. We don't know who they were. We know that somebody counted.'",
	"'A sheet of squared paper, with some of the squares filled in. The archivist filled in the rest, over one quiet afternoon. It made a picture of a moon. He has asked whether there are any more.'"]
const LAST := "The last card isn't a thing at all. 'All of the above were handed in on the same day, by the same person, who couldn't find the door without their glasses, and was grinning. Signed for: M. MENACE.' The signature's enormous."

func move_in(maps: Dictionary) -> void:
	maps["library"]["ents"].append({ "id": "ties", "kind": "zone", "x": 6.2, "y": 4.9, "w": 1.6, "h": 6.8, "node": "tie_box", "label": "Browse" })
	maps["wobs"]["ents"].append({ "id": "ties", "kind": "zone", "x": 4.0, "y": 6.6, "w": 1.2, "h": 0.4, "node": "tie_box", "label": "Look" })

func nodes() -> Dictionary:
	var n := { }
	n["tie_box"] = { "who": "sys", "t": "A box of cards, copied out by the Archive for anybody who has a guess. 'OLD EARTH. PROVENANCE UNKNOWN. PLEASE DON'T WRITE ON THE CARDS.' Somebody's written 'sorry' on the box.", "ch": [
		{ "t": "Take out a card.", "to": "tie_next" }, { "t": "Leave them in order.", "to": "" }] }
	var b := []
	for i in CARDS.size() + 1:
		b.append(["tie==%d" % i, "tie_%d" % i])
		n["tie_%d" % i] = { "who": "sys", "t": CARDS[i] if i < CARDS.size() else LAST, "set": ["tie=%d" % ((i + 1) % (CARDS.size() + 1))], "ch": [
			{ "t": "Another." if i < CARDS.size() else "Start again.", "to": "tie_next" }, { "t": "Put it back.", "to": "" }] }
	b.append(["", "tie_0"])
	n["tie_next"] = { "branch": b }
	return n
