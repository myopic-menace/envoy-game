extends "res://main.gd"

# The gallery: every picture and every tune has a frame, a name and a note, whichever way it was painted.
var fails := 0
func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", what)

func _ready() -> void:
	super._ready()
	var sc: Dictionary = Story.Gallery.SCENES
	var bases := {}
	for f in ResourceLoader.list_directory("res://hd/scene"):
		if f.ends_with(".jpg"):
			var b := f.trim_suffix(".jpg")
			for e in ["_f", "_m", "_c"]:
				b = b.trim_suffix(e)
			bases[b] = true
	for b in bases:
		ok(sc.has(b), "a label for %s" % b)
	for b in sc:
		ok(bases.has(b), "a picture for %s" % b)
		ok(font.get_string_size(sc[b][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x < 624, "the note fits: %s" % sc[b][1])
	for m in Story.Gallery.MUSIC:
		ok(ResourceLoader.exists("res://audio/%s.ogg" % m), "a tune for %s" % m)
	for m in maps:
		ok(Story.Gallery.MUSIC.has(maps[m]["music"]), "a name for the music at %s" % m)

	gal = { "scenes": ["campus_dawn", "ceremony_m", "woven_light_c", "string"], "music": ["title", "band_waltz"], "seen": [] }
	_open_gallery()
	var l := _gal_list()
	ok(l.size() == sc.size(), "a frame for every picture")
	ok(l.filter(func(r): return r[1] != "").size() == 4, "four hung, whichever way they were painted")
	ok(_gal_any_new(), "all of them new")
	for r in l:
		if r[1] != "":
			_gal_seen_now(r)
	gal_tab = 1
	for r in _gal_list():
		if r[1] != "":
			_gal_seen_now(r)
	ok(not _gal_any_new(), "and then none of them is")
	print("DONE fails=", fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit(fails)
