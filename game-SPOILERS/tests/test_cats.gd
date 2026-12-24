extends "res://main.gd"
# The five cats: each has something to say everywhere it turns up, twice over; Ash comes when
# somebody else is made a fuss of; and meeting all five is written down, once.

var fails := 0

func ok(b: bool, what: String) -> void:
	print("ok   " if b else "FAIL ", what)
	if not b:
		fails += 1

func _ready() -> void:
	super._ready()
	_t.call_deferred()

# Reads a conversation to its end, and says what it was.
func hear(a: Dictionary) -> String:
	st = St.PLAY
	_talk_to(a)
	var said := ""
	var guard := 0
	while st == St.DIALOG and guard < 40:
		said += dnode_id + " "
		dchars = 9999
		_dialog_ok()
		guard += 1
	return said

func cat(who: String) -> Dictionary:
	for a in actors:
		if a["e"]["id"] == "cat_" + who:
			return a
	return { }

# How much of the open floor of this place it can be said hello to from: on the ground that
# can be walked on from the middle of the biggest clear space.
func reach(a: Dictionary) -> int:
	var seen := { }
	var best: Array = []
	for y in range(3, int(M["h"]) * 3):
		for x in range(1, int(M["w"]) * 3):
			var s := Vector2i(x, y)
			if seen.has(s) or _blocked(Vector2(s) * 8.0):
				continue
			var got := [s]
			seen[s] = true
			var i := 0
			while i < got.size():
				for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
					var n: Vector2i = got[i] + d
					if not seen.has(n) and not _blocked(Vector2(n) * 8.0):
						seen[n] = true
						got.append(n)
				i += 1
			if got.size() > best.size():
				best = got
	var from := 0
	var was := ppos
	for p in best:
		ppos = Vector2(p) * 8.0
		var n = _nearest()
		if n != null and is_same(n, a):
			from += 1
	ppos = was
	return from

func _t() -> void:
	_new_state()
	pname = "Ev"
	S["launched"] = true
	S["has_quill"] = true
	var fives := 0
	var spots := 0
	for m in cats.SPOTS:
		for s in cats.SPOTS[m]:
			_set_map(m, s[1] + 1.0, s[2] + 1.0, "l")
			var a := cat(s[0])
			ok(_vis(a["e"]), "%s is at %s" % [s[0], m])
			var from := reach(a)
			ok(from >= 6, "%s at %s can be walked up to (from %d spots)" % [s[0], m, from])
			spots += 1
			var first := hear(a)
			var second_time := hear(a)
			var third := hear(a)
			var fourth := hear(a)
			fives += (first + second_time + third + fourth).count("ct_five")
			ok("_f0" in first and "_f1" in first, "%s at %s: a first meeting" % [s[0], m])
			ok("_l0" in second_time and "_l1" in third and "_l0" in fourth, "and two things after it, in turn")
			ok(st == St.PLAY, "and it ends")
			var img := _img("cats/%s.png" % s[0]).get_image()
			for t in 200:
				var f: int = cats.frame(s[4], t * 0.1, t % 2 == 0, t % 5 == 0)
				if f < 0 or f > 17 or img.get_region(Rect2i(f % 6 * 96, f / 6 * 96, 96, 96)).is_invisible():
					ok(false, "a picture for %s doing %s" % [s[0], s[4]])
	ok(spots >= 14, "%d places" % spots)
	ok(fives == 1 and S["j"].has("rv_r_cats"), "all five are written down once (%d)" % fives)
	# the box of cards goes all the way round
	var read := ""
	start_dialog("tie_box")
	for i in 9:
		while dmode == "text":
			dchars = 9999
			_dialog_ok()
		dsel = 0
		_goto(dchoices[0]["to"])
		read += dnode_id + " "
	ok(read.strip_edges() == "tie_0 tie_1 tie_2 tie_3 tie_4 tie_5 tie_6 tie_7 tie_0", "every card, then the first again (%s)" % read)
	_end_dialog()
	# Ash can't have Chip getting all of it
	_new_state()
	S["has_quill"] = true
	_set_map("campus", 34.6, 37.0, "l")
	ok(not _vis(cat("ash")["e"]), "no Ash yet")
	fx_off = false
	cats.tick(0.6)
	hear(cat("chip"))
	cats.tick(0.01)
	ok(_vis(cat("ash")["e"]) and cat("ash").get("off", Vector2.ZERO) != Vector2.ZERO, "and here he comes")
	for i in 200:
		cats.tick(0.02)
	ok(cat("ash")["off"] == Vector2.ZERO, "and here he is")
	wd_run = false
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit(1 if fails > 0 else 0)
