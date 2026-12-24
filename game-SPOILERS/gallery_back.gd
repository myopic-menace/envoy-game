extends RefCounted

# Which pictures and tunes a game has certainly been shown, worked out from the save itself:
# what was answered, what was said last, what was settled and where it has been. It's for a
# save whose gallery was lost, so it leaves out anything that it can't be sure of.

var nodes: Dictionary
var maps: Dictionary
var key_of: Callable # the mark that a save keeps for a line that was picked
var by_key := {}     # that mark -> [node, choice]
var by_text := {}    # a page of talk -> the node that says it ("" if several do)
var by_flag := {}    # something that was set -> the nodes that set it ([] if anything else can)

func _init(n: Dictionary, m: Dictionary, key: Callable) -> void:
	nodes = n
	maps = m
	key_of = key
	var elsewhere := JSON.stringify(maps)
	for id in nodes:
		var nd: Dictionary = nodes[id]
		var t = nd.get("t", "")
		for page in (t if t is Array else [t]):
			by_text[str(page)] = "" if by_text.has(str(page)) else id
		for e in nd.get("set", []):
			var had = by_flag.get(str(e), [id])
			if had != []:
				by_flag[str(e)] = had + [id] if had != [id] else had
		for c in nd.get("ch", []):
			by_key[key_of.call(id, c)] = [id, c]
	for id in nodes:
		for c in nodes[id].get("ch", []):
			for e in c.get("set", []):
				by_flag[str(e)] = []
	for e in by_flag:
		if elsewhere.contains("\"%s\"" % str(e).trim_prefix("j:")):
			by_flag[e] = []

# The talk runs on from here by itself, up to the next answer or the next turning.
func _along(id: String, out: Dictionary) -> void:
	while nodes.has(id) and not out.has(id):
		out[id] = true
		if nodes[id].has("ch") or nodes[id].has("branch"):
			return
		id = str(nodes[id].get("to", ""))

func _holds(e: String, s: Dictionary) -> bool:
	if e.begins_with("j:"):
		return (s.get("j", []) as Array).has(e.substr(2)) and not s.get("ngp", false)
	if ":" in e or e.contains("+") or e.contains("-"):
		return false
	var at := e.find("=")
	if at > 0:
		return str(s.get(e.left(at), "")) == e.substr(at + 1) and not e.substr(at + 1).is_valid_int()
	return s.get(e) is bool and s[e]

# states: the save's own, then those of its chapters. cards: a Callable(state) giving the
# pictures of the opening and of every ending that it has been through.
func seen(states: Array, cards: Callable) -> Dictionary:
	var been := {}
	var scenes := {}
	var music := { "title": true }
	for s in states:
		for k in s.get("ak", {}):
			if by_key.has(k):
				been[by_key[k][0]] = true
				var to := str(by_key[k][1].get("to", ""))
				if not to.begins_with("!"):
					_along(to, been)
		for line in s.get("lg", []):
			var id := str(by_text.get(str(line[1]), ""))
			if id != "" and not been.has(id):
				been[id] = true
		for m in s.get("vis", {}):
			if maps.has(m) and str(maps[m].get("music", "")) != "":
				music[str(maps[m]["music"])] = true
		for p in cards.call(s):
			scenes[str(p)] = true
		for e in by_flag:
			var by: Array = by_flag[e]
			if by.is_empty() or not _holds(e, s):
				continue
			var first := str(nodes[by[0]].get("bg", ""))
			if first != "" and by.all(func (id): return str(nodes[id].get("bg", "")) == first):
				scenes[first] = true
	for id in been:
		if str(nodes[id].get("bg", "")) != "":
			scenes[str(nodes[id]["bg"])] = true
		for e in nodes[id].get("set", []):
			if str(e).begins_with("mus:"):
				music[str(e).substr(4)] = true
	return { "scenes": scenes.keys(), "music": music.keys() }
