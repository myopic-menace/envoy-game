extends "res://main.gd"
func _ready() -> void:
	super()
	_t.call_deferred()
func _t() -> void:
	await get_tree().process_frame
	var size := 15
	var bad := 0
	for id in nodes:
		var n = nodes[id]
		if not (n is Dictionary):
			continue
		for c in n.get("ch", []):
			var t := str(c.get("t", ""))
			var w := rfont.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
			if w > 530:
				bad += 1
				print("WIDE %d %s: %s" % [int(w), id, t])
			# Large Text (18) wraps instead; no choice may need more than two lines.
			var ls := _fit_lines(rfont, t, CHOICE_W, 18)
			if ls.size() > 2:
				bad += 1
				print("TALL %d lines %s: %s" % [ls.size(), id, t])
			for l in ls:
				if rfont.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x > CHOICE_W + 0.5:
					bad += 1
					print("UNWRAPPABLE %s: %s" % [id, t])
	print("WIDTH DONE bad=%d" % bad)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
