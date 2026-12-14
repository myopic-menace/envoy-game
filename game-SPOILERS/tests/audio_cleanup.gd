extends RefCounted

# Fixed simulation frames can finish before the dummy driver mixes even once.
# Let playback start, then give the mixer time to release stopped streams.
static func finish(game: Node) -> void:
	game.set_process(false)
	for phase in 2:
		if phase == 1:
			game._stop_audio()
		var until := Time.get_ticks_msec() + 250
		while Time.get_ticks_msec() < until:
			OS.delay_msec(5)
			await game.get_tree().process_frame
