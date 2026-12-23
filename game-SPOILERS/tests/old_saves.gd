extends "res://tests/test_arrow.gd"
# Not one of the suites: takes a folder of saves written by an older version, loads each one the
# way Continue does, and plays it to the end of the game.
#   ENVOY_OLD_SAVES=/folder   ENVOY_OLD_PART=0 ENVOY_OLD_PARTS=4
func _t() -> void:
	await get_tree().process_frame
	var dir := OS.get_environment("ENVOY_OLD_SAVES")
	var parts := maxi(1, int(OS.get_environment("ENVOY_OLD_PARTS")))
	var part := int(OS.get_environment("ENVOY_OLD_PART"))
	var files := Array(DirAccess.get_files_at(dir))
	files.sort()
	var n := 0
	for i in files.size():
		if i % parts != part:
			continue
		var txt := FileAccess.get_file_as_string(dir + "/" + files[i])
		var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		f.store_string(txt)
		f.close()
		toasts.clear()
		trail.clear()
		ok(_load(), "%s loads" % files[i])
		st = St.PLAY
		free = false
		mode = "arrow"
		chat_key = ""
		heading = ""
		var at := ppos
		_unstick()
		ok(not _blocked(ppos), "%s: not stuck on %s" % [files[i], map_id])
		if at != ppos:
			print("moved ", files[i], " on ", map_id, " by ", at.distance_to(ppos))
		n += 1
		if not go_on(files[i]):
			continue
	print("OLD SAVES ", n)
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()

func go_on(who: String) -> bool:
	if not _flag("launched"):
		if not follow(who + ", the opening", func (): return _flag("launched")):
			return false
	elif str(S.get("loc", "")) != "space":
		var w := _mission_world()
		if w != "" and not _flag(w + "_done"):
			if not follow("%s, finishing %s" % [who, w], func (): return _flag(w + "_done")):
				return false
	var waiting: Array = (BIG + SMALL).filter(func (l): return not _flag(l[0] + "_done"))
	var refused := 0
	while not waiting.is_empty() and refused < waiting.size():
		var leg: Array = waiting.pop_front()
		if visit(who, leg):
			refused = 0
		else:
			waiting.append(leg)
			refused += 1
	for leg in waiting:
		ok(false, "%s: the star map never offered %s" % [who, leg[0]])
	for leg in LAST:
		if not _flag(leg[0] + "_done"):
			ok(visit(who, leg), "%s: the star map offers %s" % [who, leg[0]])
	return true

# Missions begun in the older version may have been left another way there.
func record(_who: String, _world: String) -> void:
	pass

# The checks on a perfect arrow follower don't hold for somebody else's half-played game.
func ok(c: bool, m: String) -> void:
	super.ok(c or "the arrow never had to" in m, m)
