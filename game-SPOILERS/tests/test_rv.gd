extends "res://tests/test_134.gd"
const OUT := {
	"sedge": [{ "sedge": "shared", "sedge_joint": true, "reg": "left", "maren": "stays", "gift": 2 }, { "sedge": "shared", "maren": "home" }, { "sedge": "dry" }, { "sedge": "flood" }, { "sedge": "machine" }, { "sedge": "meridian", "collapse": true }],
	"oum": [{ "oum": "hood" }, { "oum": "own" }, { "oum": "dark" }, { "oum": "gift" }, { "oum": "hood_half" }, { "oum": "wrong", "u_wrong": "salt" }, { "oum": "kesh" }],
	"kiln": [{ "kiln": "names" }, { "kiln": "reading" }, { "kiln": "alone" }, { "kiln": "year" }, { "kiln": "assembly" }, { "kiln": "exodus" }, { "kiln": "sealed" }],
	"halcyon": [{ "halcyon": "duet" }, { "halcyon": "bridge" }, { "halcyon": "silence", "h_silence": "asked" }, { "halcyon": "silence" }],
	"gala": [{ "gala": "rules" }, { "gala": "own" }, { "gala": "champion" }, { "gala": "lease" }, { "gala": "lost" }],
	"verdance": [{ "verdance": "recognised" }, { "verdance": "stay" }, { "verdance": "cleared" }],
}
var lines_out := []
func _t() -> void:
	await frames(5)
	pname = "Ev"
	st = St.PLAY
	ingame = true
	var only := OS.get_environment("RV_WORLD")
	for w in OUT:
		if only != "" and only != w:
			continue
		for v in OUT[w]:
			_new_state()
			S["name"] = "Ev"
			S[w + "_done"] = true
			S["worlds"] = 6
			for k in v:
				S[k] = v[k]
			S["loc"] = "r_" + w
			var m_before: Dictionary = S["m"].duplicate()
			var o_before := str(S.get(w, ""))
			lines_out.append("=== %s %s" % [w, str(v)])
			for mp in Story.After.RV_MAPS[w]:
				_set_map(mp, 10.0, 10.0, "d")
				await frames(1)
				for a in actors:
					var e: Dictionary = a["e"]
					if not _vis(e) or str(e.get("node", "")) == "" or e["kind"] == "door":
						continue
					var p := await dl(str(e["node"]))
					if map_id != mp:
						_set_map(mp, 10.0, 10.0, "d")
						await frames(1)
					if e["kind"] == "npc":
						var t := ""
						for nid in p:
							var nd: Dictionary = nodes.get(nid, {})
							if nd.has("t"):
								t = str(nd["t"][0] if nd["t"] is Array else nd["t"])
								break
						lines_out.append("%s:%s [%s] %s" % [mp, e["id"], str(p[0]) if p.size() > 0 else "", t.substr(0, 150)])
			ok(str(S.get(w, "")) == o_before, "%s %s: outcome unchanged" % [w, str(v)])
			ok(S["m"].size() == m_before.size(), "%s %s: no mission reopened" % [w, str(v)])
			ok(not bool(S.get(w + "_done", false)) == false, "%s still done" % w)
	var f := FileAccess.open("user://rv_lines.txt", FileAccess.WRITE)
	f.store_string("\n".join(lines_out))
	f.close()
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
