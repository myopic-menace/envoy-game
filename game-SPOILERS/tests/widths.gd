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
	print("WIDTH DONE bad=%d" % bad)
	get_tree().quit()
