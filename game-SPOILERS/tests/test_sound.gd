extends "res://main.gd"

# Is everything about as loud as everything else, and does the music know when to stop,
# when to start again, and where it was?
var fails := 0

func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", what)

# The loudest twentieth of a second of a recording, in decibels, from the file itself.
func _loud(path: String) -> float:
	var raw := FileAccess.get_file_as_bytes(path)
	var at := 12
	var b := PackedByteArray()
	while at + 8 <= raw.size() and b.is_empty():
		var size := raw.decode_u32(at + 4)
		if raw.slice(at, at + 4).get_string_from_ascii() == "data":
			b = raw.slice(at + 8, at + 8 + size)
		at += 8 + size + size % 2
	var step := 2 * raw.decode_u16(22)
	var n := b.size() / step
	var win := mini(n, int(raw.decode_u32(24) * 0.05))
	var sum := 0.0
	var best := 0.0
	for i in n:
		var v := b.decode_s16(i * step) / 32768.0
		sum += v * v
		if i >= win:
			var o := b.decode_s16((i - win) * step) / 32768.0
			sum -= o * o
		best = maxf(best, sum / win)
	return linear_to_db(sqrt(maxf(best, 1e-9)))

func _spin(secs: float) -> void:
	var t := 0.0
	while t < secs:
		_u_music_rest(0.1)
		_u_amb(0.1)
		t += 0.1

func _ready() -> void:
	super._ready()
	var kinds := {}
	for k in Story.WHO:
		if Story.WHO[k][3] != "":
			kinds[Story.WHO[k][3]] = true
	var lo := 0.0
	var hi := -99.0
	for v in kinds:
		ok(_stream("voice_" + str(v), "wav") != null, "voice %s is there" % v)
		var l := _loud("res://audio/voice_%s.wav" % v)
		lo = minf(lo, l)
		hi = maxf(hi, l)
	print("voices ", kinds.size(), " from ", snappedf(lo, 0.1), " to ", snappedf(hi, 0.1))
	ok(hi > -60.0 and hi - lo < 9.0, "nobody shouts over anybody else")
	for k in MUSIC_TRIM:
		ok(ResourceLoader.exists("res://audio/%s.ogg" % k), "%s is a tune" % k)
	for m in maps:
		ok(_stream(str(maps[m]["music"]), "ogg") != null, "%s has music" % m)

	set_process(false)
	ingame = true
	st = St.PLAY
	fx_phase = 0
	_set_map("dorm", 5.2, 9.0, "d")
	_music(M["music"])
	_amb("amb_room")
	_spin(REST_AFTER - 5.0)
	ok(resting == 0.0, "the music plays on for a while")
	_spin(8.0)
	ok(resting > 0.0, "then it takes a rest")
	ok(amb_up > 0.0, "and the place is turned up")
	_spin(REST_FOR + 1.0)
	ok(resting == 0.0 and music_t < 5.0 and mus[mus_i].playing, "and it comes back")
	_spin(REST_AFTER)
	ok(resting > 0.0, "it rests again")
	st = St.DIALOG
	_spin(0.2)
	ok(resting == 0.0 and mus[mus_i].playing, "somebody speaking brings it back at once")
	_spin(REST_AFTER * 2.0)
	ok(resting == 0.0, "it never stops in the middle of a conversation")
	st = St.PLAY
	cfg["rests"] = 0
	_spin(REST_AFTER * 2.0)
	ok(resting == 0.0, "it can be told not to")
	cfg["rests"] = 1

	# Out through a door and straight back in.
	var here := cur_music
	mus[mus_i].seek(12.0)
	music_at[here] = [12.0, Time.get_ticks_msec() / 1000.0]
	var old: AudioStreamPlayer = mus[mus_i]
	old.stop()
	_music("fern")
	_music(here)
	await get_tree().process_frame
	await get_tree().create_timer(0.1).timeout
	ok(mus[mus_i].get_playback_position() >= 11.9, "a tune picks up where it was left")
	print("DONE fails=%d" % fails)
	await preload("res://tests/audio_cleanup.gd").finish(self)
	get_tree().quit()
