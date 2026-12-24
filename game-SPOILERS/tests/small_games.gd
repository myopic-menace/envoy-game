extends SceneTree

# How hard are the small games? This plays each one many times over with slow hands and
# prints what happened. It's for tuning, and it isn't part of the release check.
#   ENVOY_TEST=1 godot --headless --fixed-fps 60 --path . --script tests/small_games.gd
# ENVOY_SMALL=cook,skiff picks the games, _TIMES how often, _LAG the slowness of the hands.

const Player = preload("res://tests/small_player.gd")
var held := {}

func _initialize() -> void:
	_run.call_deferred()

func hold(a: String, how: float) -> void:
	if how > 0.05:
		Input.action_press(a, how)
		held[a] = true
	elif held.has(a):
		Input.action_release(a)
		held.erase(a)

func _run() -> void:
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	for i in 5:
		await process_frame
	g.set_process(false)
	var env := func(k: String, other: String) -> String: return OS.get_environment(k) if OS.has_environment(k) else other
	var lag := float(env.call("ENVOY_SMALL_LAG", "0.2"))
	for k in env.call("ENVOY_SMALL", "pilot,land,shoals,skiff,walk,dive,cook,pack,catch,hats,floor,cues,board,drift,slip").split(","):
		for relaxed in [false, true]:
			g._new_state()
			g.cfg["diff"] = 1 if relaxed else 0
			var res := []
			var secs := []
			var pts := []
			var note := []
			for n in int(env.call("ENVOY_SMALL_TIMES", "10")):
				var m = g.mini
				m.start(k, g)
				m.phase = "play"
				var p := Player.new()
				p.lag = lag
				p.shake = 0.07
				p.blink = 0.036
				var line := []
				var rest := 0
				var t := 0
				var legs := []
				while not m.done and t < 60 * 240:
					if legs.size() <= m.stage:
						legs.append("%d+%d" % [t / 60, m.penalty])
					t += 1
					line.append(p.want(m))
					var w: Array = line.pop_front() if line.size() > int(lag * 60.0) else [Vector2.ZERO, false, false, ""]
					hold("left", -w[0].x)
					hold("right", w[0].x)
					hold("up", -w[0].y)
					hold("down", w[0].y)
					hold("back", 1.0 if w[2] else 0.0)
					rest = maxi(0, rest - 1)
					if w[3] != "" and rest == 0:
						hold(w[3], 1.0)
						rest = 9 + int(lag * 60.0)
					elif w[3] == "" or rest < 6 + int(lag * 60.0):
						hold("ok", 1.0 if w[1] else 0.0)
						if w[3] != "ok" and w[3] != "":
							hold(w[3], 0.0)
					m.update(1.0 / 60.0)
					await process_frame
				for a in held.keys():
					hold(a, 0.0)
				res.append(m.result)
				pts.append(m.points)
				secs.append(t / 60)
				note.append("%s %s" % [m.summary, legs if legs.size() > 1 else (int(m.race.her) if m.kind == "skiff" else "")])
			print("%s %s: %s  secs %s  points %s" % [k, "Relaxed" if relaxed else "Standard", res, secs, pts])
			print("    ", note[0])
	quit()
