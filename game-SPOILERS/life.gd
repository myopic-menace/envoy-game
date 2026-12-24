extends RefCounted

# The living part of a place: lamps that breathe, water that moves, shadows on
# the ground, plants in the wind, footprints, and small creatures that would
# rather you didn't step on them. None of it changes what the player can do.
# Positions of lights and pools were read off the paintings (life.json).

const TS := 24.0
# Plants bend this far, in pixels at the top; kelp and reeds the most.
const SWAY := { "tree_flowering": 1.6, "tree_flowering_b": 1.6, "tree_flowering_c": 1.6, "tree_olive": 1.3, "tree_olive_b": 1.3, "tree_olive_c": 1.3,
	"tree_cypress": 1.6, "tree_cypress_b": 1.6, "tree_cypress_c": 1.6, "tree_mid_a": 1.5, "tree_mid_b": 1.8, "tree_mid_c": 1.8, "moss_pine_a": 1.4, "moss_pine_b": 1.4,
	"reed_clump_a": 3.0, "reed_clump_b": 3.0, "fern_a": 1.6, "fern_b": 1.6, "glow_bloom_a": 1.4, "kelp_a": 5.0, "kelp_b": 5.0, "kelp_c": 5.0,
	"ash_tree_a": 0.9, "ash_tree_b": 0.9, "desert_palm": 1.6, "alpine_shrub_a": 0.8, "alpine_shrub_b": 0.8, "mangrove_a": 1.0, "mangrove_b": 1.0,
	"tessera_tree_a": 1.4, "tessera_tree_b": 1.4, "giant_tree_a": 1.0, "giant_tree_b": 1.0, "banner": 1.0, "vine_curtain": 1.6, "glow_flowers": 0.8, "light_jelly": 4.0 }
# Flat things, and things that are part of the ground, throw no shadow.
const FLAT := ["council_stones", "crater_small", "landing_pad", "stone_stair", "bridge", "canal_bridge", "channel_bridge", "lava_canal", "lava_canal_ns", "rope_bridge", "rope_bridge_ew",
	"snow_drift", "swept_pile", "wren_ladder", "pier", "lumen_garden", "garden_ring_cut", "garden_ring_small", "singing_dock", "light_jelly", "lantern_buoy", "net_float", "boat_small", "boat_long",
	"pool_bright", "salt_pans", "choir_limb", "stream_rocks", "terrace_wall", "aqueduct", "hedge", "hedge_b", "hedge_c", "the_weir", "ice_block_wall", "vine_curtain", "raft_rail", "reed_railing", "tunnel_mouth"]
# Which way the light falls outdoors, how dark a shadow is, and what lives there.
const PLACE := {
	"campus": { "sun": 0.55, "dark": 0.20, "air": 1, "zoo": ["butterfly", "bird"] },
	"lume": { "sun": 0.5, "dark": 0.20, "air": 1, "zoo": ["dragonfly", "fish"] }, "r_sedge": { "sun": 0.8, "dark": 0.22, "air": 1, "zoo": ["dragonfly"] },
	"hathe": { "sun": 0.35, "dark": 0.20, "air": 1, "zoo": ["moth"], "glow": 1.2 }, "source": { "sun": 0.7, "dark": 0.18, "air": 1, "zoo": ["bird"] },
	"lowtide": { "sun": 0.6, "dark": 0.17, "air": 1, "zoo": ["crab", "fish"] }, "r_oum": { "sun": 0.9, "dark": 0.18, "air": 1, "zoo": ["crab"] },
	"anvil": { "sun": 0.3, "dark": 0.28, "air": 0, "zoo": [], "glow": 1.6 }, "glass": { "sun": 0.3, "dark": 0.25, "air": 0, "zoo": [], "glow": 1.6 }, "r_kiln": { "sun": 0.3, "dark": 0.28, "air": 0, "zoo": [], "glow": 1.6 },
	"halcyon": { "sun": 0.5, "dark": 0.20, "air": 1, "zoo": ["gull", "fish"] }, "r_halcyon": { "sun": 0.9, "dark": 0.20, "air": 1, "zoo": ["gull"] },
	"deep": { "sun": 0.0, "dark": 0.0, "air": 2, "zoo": ["shoal"], "glow": 1.6 },
	"fair": { "sun": 0.55, "dark": 0.22, "air": 1, "zoo": ["lizard", "butterfly"] }, "burrows": { "sun": 0.55, "dark": 0.24, "air": 1, "zoo": ["lizard"] }, "r_gala": { "sun": 0.9, "dark": 0.22, "air": 1, "zoo": ["lizard"] },
	"fern": { "sun": 0.3, "dark": 0.20, "air": 0, "zoo": ["firefly", "moth"], "glow": 1.3 }, "wild": { "sun": 0.2, "dark": 0.18, "air": 0, "zoo": ["firefly", "butterfly"], "glow": 1.5 }, "r_verdance": { "sun": 0.3, "dark": 0.2, "air": 0, "zoo": ["firefly"], "glow": 1.4 },
	"tycho": { "sun": 0.9, "dark": 0.42, "air": 0, "zoo": [] }, "quiet": { "sun": 0.9, "dark": 0.42, "air": 0, "zoo": [], "glow": 1.4 }, "brink": { "sun": 0.5, "dark": 0.18, "air": 3, "zoo": [], "glow": 1.2 }, "ember": { "sun": 0.7, "dark": 0.32, "air": 0, "zoo": [], "glow": 1.1 },
	"tessera": { "sun": 0.5, "dark": 0.18, "air": 1, "zoo": ["butterfly"] } }
const WINGS := { "campus": ["fff3c4", "ffd0e4", "cfe6ff"], "fair": ["ffd36b", "ff9d6b"], "wild": ["8ff5ff", "d6a8ff"], "tessera": ["f4fbef", "d9c8ff"] }

class Lights extends Node2D:
	var life
	func _draw() -> void:
		life.draw_lights(self)

var main
var data := { }
var dot: GradientTexture2D
var lights: Lights
var air: Polygon2D
var air_mat: ShaderMaterial
var room: Polygon2D
var room_mat: ShaderMaterial
var info := { } # the room's entry in life.json
var place := { }
var tint_img: Image
var zoo := []
var prints := []
var puffs := []
var last_step := Vector2.INF
var left_foot := false
var bolt := 0.0
var bolt_wait := 6.0
var rng := RandomNumberGenerator.new()

func setup(m) -> void:
	main = m
	rng.seed = 41
	data = JSON.parse_string(FileAccess.get_file_as_string("res://life.json"))
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.18, 0.45, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.62), Color(1, 1, 1, 0.20), Color(1, 1, 1, 0)])
	dot = GradientTexture2D.new()
	dot.gradient = g
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(1.0, 0.5)
	dot.width = 96
	dot.height = 96
	room = Polygon2D.new()
	room.polygon = PackedVector2Array([Vector2.ZERO, Vector2(576, 0), Vector2(576, 384), Vector2(0, 384)])
	room_mat = ShaderMaterial.new()
	room_mat.shader = preload("res://room.gdshader")
	room.material = room_mat
	room.show_behind_parent = true
	room.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	main.world.add_child(room)
	air = Polygon2D.new()
	air_mat = ShaderMaterial.new()
	air_mat.shader = preload("res://air.gdshader")
	air.material = air_mat
	main.world.add_child(air)
	lights = Lights.new()
	lights.life = self
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	lights.material = add
	main.world.add_child(lights)

func quiet() -> bool:
	return main.fx_off or main._c("flash") == 0

func enter() -> void:
	if main == null:
		return
	var id: String = main.map_id
	var M: Dictionary = main.M
	place = PLACE.get(id, { })
	info = { }
	prints = []
	puffs = []
	zoo = []
	last_step = Vector2.INF
	bolt = 0.0
	tint_img = null
	room.visible = M.has("bg")
	if M.has("bg"):
		info = data["rooms"].get(str(M["bg"]), { })
		var t: Texture2D = main._img("room/%s.jpg" % M["bg"])
		room.texture = t
		var sz := t.get_size()
		room.uv = PackedVector2Array([Vector2.ZERO, Vector2(sz.x, 0), sz, Vector2(0, sz.y)])
		var pools := PackedVector4Array()
		var sq := PackedFloat32Array()
		for p in info.get("w", []):
			pools.append(Vector4(p[0], p[1], p[2], p[3]))
			sq.append(float(p[4]))
		room_mat.set_shader_parameter("pools", mini(8, pools.size()))
		pools.resize(8)
		sq.resize(8)
		room_mat.set_shader_parameter("pool", pools)
		room_mat.set_shader_parameter("square", sq)
		room_mat.set_shader_parameter("still", 1.0 if quiet() else 0.0)
		if not main.fx_off:
			tint_img = t.get_image()
			if tint_img:
				if tint_img.is_compressed():
					tint_img.decompress()
				tint_img.resize(24, 16, Image.INTERPOLATE_LANCZOS)
	var kind := int(place.get("air", 0))
	var wash := Color(0, 0, 0, 0)
	if str(info.get("air", "")) == "storm":
		kind = 4
	air.visible = not quiet() and kind in [1, 2, 3]
	if air.visible:
		var w := float(M["w"]) * TS
		var h := float(M["h"]) * TS
		air.polygon = PackedVector2Array([Vector2.ZERO, Vector2(w, 0), Vector2(w, h), Vector2(0, h)])
		air_mat.set_shader_parameter("kind", kind)
		air_mat.set_shader_parameter("strength", { 1: 0.16, 2: 0.42, 3: 0.40 }.get(kind, 0.0))
		air_mat.set_shader_parameter("wash", wash)
	if not main.fx_off:
		_fill_zoo()

# ---- creatures ----

func _fill_zoo() -> void:
	var kinds: Array = place.get("zoo", [])
	if kinds.is_empty():
		return
	var w := float(main.M["w"]) * TS
	var h := float(main.M["h"]) * TS
	var area := w * h / (640.0 * 400.0)
	for k in kinds:
		var n := int(ceil(area * float({ "butterfly": 1.6, "bird": 1.0, "dragonfly": 1.8, "fish": 1.8, "moth": 1.3, "crab": 1.8, "gull": 0.5, "shoal": 0.9, "lizard": 1.4, "firefly": 7.0 }.get(k, 1.0))))
		for i in mini(n, 44):
			var p := Vector2(rng.randf() * w, rng.randf() * h)
			if k in ["fish"]:
				p = _find(p, true)
			elif k in ["crab", "lizard", "bird"]:
				p = _find(p, false)
			if p == Vector2.INF:
				continue
			var c := { "k": k, "p": p, "v": Vector2.ZERO, "home": p, "t": rng.randf() * 4.0, "s": rng.randf(), "f": 1.0, "fly": 0.0 }
			if k == "gull":
				c["v"] = Vector2(26.0 + rng.randf() * 16.0, -6.0 + rng.randf() * 12.0)
			zoo.append(c)

func _wet(p: Vector2) -> bool:
	return str(main._gch(int(p.x / TS), int(p.y / TS))) in main.WATER_GROUND

func _find(p: Vector2, wet: bool) -> Vector2:
	for i in 24:
		var tx := int(p.x / TS)
		var ty := int(p.y / TS)
		var ok: bool = _wet(p) == wet
		if ok and not wet:
			ok = not main._solid_at(tx, ty)
		if ok:
			return p
		p = Vector2(rng.randf() * float(main.M["w"]) * TS, rng.randf() * float(main.M["h"]) * TS)
	return Vector2.INF

func tick(d: float) -> void:
	if main == null or main.fx_off:
		return
	_steps(d)
	var cam: Vector2 = main._cam()
	var near_view := Rect2(cam, Vector2(640, 400)).grow(60)
	for c in zoo:
		if c["k"] != "gull" and not near_view.has_point(c["p"]):
			continue
		_creature(c, d)
	for p in puffs:
		p["t"] += d
	if puffs.size() > 0 and float(puffs[0]["t"]) > 0.7:
		puffs.pop_front()
	if str(info.get("air", "")) == "storm":
		bolt = maxf(0.0, bolt - d * 2.6)
		bolt_wait -= d
		if bolt_wait <= 0.0:
			bolt_wait = (0.16 if rng.randf() < 0.4 else 4.0 + rng.randf() * 9.0)
			bolt = 0.5 + 0.5 * rng.randf()

func _creature(c: Dictionary, d: float) -> void:
	var k: String = c["k"]
	var p: Vector2 = c["p"]
	var away: Vector2 = p - main.ppos
	c["t"] -= d
	match k:
		"butterfly", "moth", "dragonfly", "firefly":
			var quick := 90.0 if k == "dragonfly" else (16.0 if k == "firefly" else 34.0)
			if c["t"] <= 0.0:
				c["t"] = 0.4 + rng.randf() * (0.9 if k != "firefly" else 2.5)
				var to: Vector2 = (c["home"] - p) * 0.02 + Vector2.from_angle(rng.randf() * TAU)
				c["v"] = to.normalized() * quick * (0.5 + rng.randf())
				if k == "dragonfly" and rng.randf() < 0.45:
					c["v"] = Vector2.ZERO
			var v: Vector2 = c["v"]
			if away.length() < 34.0 and k != "firefly":
				v += away.normalized() * 70.0
			c["p"] = p + v * d
			if absf(v.x) > 4.0:
				c["f"] = signf(v.x)
		"bird", "lizard", "crab":
			if float(c["fly"]) > 0.0:
				c["fly"] += d
				c["p"] = p + (c["v"] as Vector2) * d
				if k != "bird" and float(c["fly"]) > 0.5:
					c["fly"] = 0.0
					c["v"] = Vector2.ZERO
				elif k == "bird" and float(c["fly"]) > 3.0:
					var q := _find(c["home"], false)
					c["p"] = q if q != Vector2.INF else c["home"]
					c["fly"] = 0.0
					c["t"] = 1.0
				return
			if away.length() < (46.0 if k == "bird" else 38.0):
				var dir := away.normalized() if away.length() > 1.0 else Vector2.RIGHT
				if k == "bird":
					c["v"] = (dir + Vector2(0, -0.9)).normalized() * 150.0
				else:
					c["v"] = (Vector2(signf(dir.x) if dir.x != 0.0 else 1.0, dir.y * 0.4) if k == "crab" else dir) * (80.0 if k == "crab" else 130.0)
					if _wet(p + c["v"] * 0.5) or main._solid_at(int((p.x + c["v"].x * 0.5) / TS), int((p.y + c["v"].y * 0.5) / TS)):
						c["v"] = Vector2(-c["v"].y, c["v"].x) * 0.7
				c["f"] = signf(c["v"].x) if c["v"].x != 0.0 else c["f"]
				c["fly"] = 0.01
			elif c["t"] <= 0.0:
				c["t"] = 0.8 + rng.randf() * 2.6
				var hop := Vector2(rng.randf_range(-7, 7), rng.randf_range(-3, 3))
				if not _wet(p + hop) and (p + hop).distance_to(c["home"]) < 40.0:
					c["p"] = p + hop
					c["f"] = signf(hop.x) if hop.x != 0.0 else c["f"]
		"fish":
			if c["t"] <= 0.0:
				c["t"] = 1.2 + rng.randf() * 2.5
				c["v"] = Vector2.from_angle(rng.randf() * TAU) * Vector2(1.0, 0.5) * (8.0 + rng.randf() * 14.0)
			if away.length() < 52.0:
				c["v"] = away.normalized() * 46.0
			var np: Vector2 = p + (c["v"] as Vector2) * d
			if _wet(np + (c["v"] as Vector2).normalized() * 9.0):
				c["p"] = np
			else:
				c["v"] = -(c["v"] as Vector2)
		"shoal":
			if c["t"] <= 0.0:
				c["t"] = 3.0 + rng.randf() * 4.0
				c["v"] = Vector2.from_angle(rng.randf() * TAU) * Vector2(1.0, 0.45) * 26.0
			if away.length() < 80.0:
				c["v"] = (c["v"] as Vector2).lerp(away.normalized() * 95.0, minf(1.0, d * 5.0))
			c["p"] = (p + (c["v"] as Vector2) * d).clamp(Vector2(20, 20), Vector2(float(main.M["w"]), float(main.M["h"])) * TS - Vector2(20, 20))
			if absf(c["v"].x) > 2.0:
				c["f"] = signf(c["v"].x)
		"gull":
			c["p"] = p + (c["v"] as Vector2) * d
			var w := float(main.M["w"]) * TS
			if c["p"].x > w + 80.0:
				c["p"] = Vector2(-80.0, rng.randf() * float(main.M["h"]) * TS)

# ---- feet ----

func _steps(d: float) -> void:
	if main.M.has("bg"):
		return
	for p in prints:
		p[3] += d
	while prints.size() > 0 and float(prints[0][3]) > 9.0:
		prints.pop_front()
	if last_step == Vector2.INF:
		last_step = main.ppos
	var moved: Vector2 = main.ppos - last_step
	if moved.length() < 13.0:
		return
	last_step = main.ppos
	left_foot = not left_foot
	var ch: String = main._gch(int(main.ppos.x / TS), int((main.ppos.y - 2.0) / TS))
	var dir := moved.normalized()
	if ch in "s4312NAfuEP5FM":
		prints.append([main.ppos + Vector2(-dir.y, dir.x * 0.6) * (3.0 if left_foot else -3.0) + Vector2(0, -1), dir.angle(), ch in "s43", 0.0])
		if prints.size() > 60:
			prints.pop_front()
	if ch in "NAE512PF" and puffs.size() < 14:
		puffs.append({ "p": main.ppos, "t": 0.0, "c": { "N": "f0a060", "A": "9a9490", "E": "e8c090", "5": "d07050", "1": "d0d0d4", "2": "606068", "P": "c0a080", "F": "9ab0e8" }.get(ch, "ffffff") })
	elif ch in "ercHq0" and puffs.size() < 14:
		puffs.append({ "p": main.ppos, "t": 0.0, "c": "", "ring": true })

# ---- drawing ----

func shadow(c: CanvasItem, t: Texture2D, r: Rect2, img: String) -> void:
	var dark := float(place.get("dark", 0.0))
	if dark <= 0.0 or img in FLAT:
		return
	var lean := float(place.get("sun", 0.5))
	var flat := 0.30
	# Stand the picture on its base, lay it down away from the sun, and black it out.
	var base := r.end.y - r.size.y * 0.045
	c.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(-lean, flat), Vector2(r.position.x + r.size.y * 0.02, base)))
	c.draw_texture_rect(t, Rect2(0, -r.size.y, r.size.x, r.size.y), false, Color(0.02, 0.03, 0.10, dark * 0.62))
	c.draw_texture_rect(t, Rect2(2, -r.size.y + 3, r.size.x, r.size.y), false, Color(0.02, 0.03, 0.10, dark * 0.62))
	c.draw_set_transform_matrix(Transform2D.IDENTITY)

func stand(c: CanvasItem, t: Texture2D, r: Rect2, img: String) -> void:
	var amt := float(SWAY.get(img, 0.0))
	if amt == 0.0 or quiet():
		c.draw_texture_rect(t, r, false)
		return
	var time: float = main.time
	var gust := 0.6 + 0.4 * sin(time * 0.31 + r.position.x * 0.004)
	var bend := amt * gust * (sin(time * (1.1 if amt < 4.0 else 0.8) + r.position.x * 0.021 + r.position.y * 0.013) + 0.35 * sin(time * 2.3 + r.position.x * 0.05))
	c.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(-bend / r.size.y, 1), Vector2(r.position.x, r.end.y)))
	c.draw_texture_rect(t, Rect2(0, -r.size.y, r.size.x, r.size.y), false)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)

# A long soft shadow behind a figure, the way the furniture throws one.
func figure_shadow(c: CanvasItem, t: Texture2D, pos: Vector2, src: Rect2, dst: Rect2, flip: float) -> void:
	var dark := float(place.get("dark", 0.0))
	if dark <= 0.0 or main.fx_off:
		return
	c.draw_set_transform_matrix(Transform2D(Vector2(flip, 0), Vector2(-float(place.get("sun", 0.5)), 0.30), pos + Vector2(0, -3)))
	main._fig(c, t, dst, src, Color(0.02, 0.03, 0.10, dark * 0.9))
	c.draw_set_transform_matrix(Transform2D.IDENTITY)

# People take on a little of the colour of the room round them.
func tint(pos: Vector2) -> Color:
	if tint_img == null:
		return Color.WHITE
	var x := clampf(pos.x / 24.0 - 0.5, 0.0, 22.99)
	var y := clampf((pos.y - 16.0) / 24.0 - 0.5, 0.0, 14.99)
	var ix := int(x)
	var iy := int(y)
	var fx := x - ix
	var fy := y - iy
	var a := tint_img.get_pixel(ix, iy).lerp(tint_img.get_pixel(ix + 1, iy), fx)
	var b := tint_img.get_pixel(ix, iy + 1).lerp(tint_img.get_pixel(ix + 1, iy + 1), fx)
	var col := a.lerp(b, fy)
	var top := maxf(0.08, maxf(col.r, maxf(col.g, col.b)))
	var hue := Color(col.r / top, col.g / top, col.b / top)
	return Color.WHITE.lerp(hue, 0.18)

func under(c: CanvasItem) -> void:
	if main.fx_off:
		return
	for p in prints:
		var a := clampf(1.0 - float(p[3]) / 9.0, 0.0, 1.0)
		c.draw_set_transform(p[0], float(p[1]), Vector2(1.0, 0.55))
		c.draw_circle(Vector2.ZERO, 2.6, Color(0.28, 0.36, 0.55, 0.30 * a) if p[2] else Color(0.05, 0.03, 0.03, 0.22 * a), true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for p in puffs:
		var q: float = float(p["t"]) / 0.7
		if q >= 1.0:
			continue
		if p.get("ring", false):
			c.draw_set_transform(p["p"], 0.0, Vector2(1.0, 0.45))
			c.draw_arc(Vector2.ZERO, 4.0 + q * 13.0, 0, TAU, 22, Color(1, 1, 1, 0.38 * (1.0 - q)), 1.3, true)
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			for i in 3:
				c.draw_circle(p["p"] + Vector2((i - 1) * (3.0 + q * 6.0), -q * (4.0 + i)), 1.6 + q * 2.6, Color(Color(str(p["c"])), 0.24 * (1.0 - q)), true, -1.0, true)
	for z in zoo:
		if z["k"] == "fish":
			_draw_fish(c, z)
		elif z["k"] in ["bird", "crab", "lizard"] and float(z["fly"]) == 0.0:
			_draw_small(c, z)

func over(c: CanvasItem) -> void:
	if main.fx_off:
		return
	for z in zoo:
		if z["k"] in ["butterfly", "moth", "dragonfly", "shoal", "gull"] or (z["k"] in ["bird", "crab", "lizard"] and float(z["fly"]) > 0.0):
			_draw_small(c, z)
	var time: float = main.time
	for s in info.get("p", []):
		for i in 5:
			var q := fposmod(time * 0.28 + i * 0.2, 1.0)
			var at := Vector2(s[0], s[1]) + Vector2(sin(time * 0.9 + i * 1.9) * 4.0 * q + q * 3.0, -q * 26.0)
			c.draw_circle(at, 1.6 + q * 4.4, Color(1, 1, 1, 0.13 * sin(q * PI)), true, -1.0, true)
	match str(info.get("air", "")):
		"bubbles":
			for i in 26:
				var s1 := fposmod(i * 73.7, 560.0)
				var q := fposmod(time * (0.05 + 0.012 * (i % 5)) + i * 0.137, 1.0)
				var at := Vector2(8.0 + s1 + sin(time * 1.3 + i) * 5.0, 376.0 - q * 360.0)
				var rad := 1.0 + (i % 4) * 0.7
				c.draw_arc(at, rad, 0, TAU, 12, Color(0.85, 1.0, 1.0, 0.42 * sin(q * PI)), 0.8, true)
				c.draw_circle(at + Vector2(-rad * 0.35, -rad * 0.35), 0.5, Color(1, 1, 1, 0.5 * sin(q * PI)), true, -1.0, true)
		"embers":
			for i in 22:
				var q := fposmod(time * (0.06 + 0.01 * (i % 4)) + i * 0.173, 1.0)
				var at := Vector2(20.0 + fposmod(i * 97.3, 536.0) + sin(time * 0.9 + i * 2.0) * 10.0, 370.0 - q * 330.0)
				c.draw_circle(at, 0.9 + 0.3 * (i % 3), Color(1.0, 0.62, 0.28, 0.55 * sin(q * PI) * (0.6 + 0.4 * sin(time * 5.0 + i))), true, -1.0, true)
		"spark", "fire":
			for i in 20:
				var home := Vector2(24.0 + fposmod(i * 113.9, 528.0), 90.0 + fposmod(i * 61.3, 260.0))
				var at := home + Vector2(sin(time * 0.31 + i) * 22.0, cos(time * 0.27 + i * 1.7) * 14.0)
				var l := maxf(0.0, sin(time * 0.8 + i * 2.3))
				c.draw_circle(at, 1.1, Color(1.0, 0.95, 0.6, 0.7 * l) if info["air"] == "fire" else Color(0.85, 0.9, 1.0, 0.55 * l), true, -1.0, true)
	if bolt > 0.0 and not quiet():
		c.draw_rect(Rect2(0, 0, 576, 384), Color(0.80, 0.84, 1.0, 0.20 * bolt))

func _draw_fish(c: CanvasItem, z: Dictionary) -> void:
	var v: Vector2 = z["v"]
	var time: float = main.time
	var a := v.angle()
	var n := Vector2.from_angle(a)
	var s := 3.4 + float(z["s"]) * 2.6
	var p: Vector2 = z["p"]
	var wag := sin(time * 7.0 + float(z["s"]) * 9.0) * 0.5
	var col := Color(0.0, 0.10, 0.18, 0.30)
	c.draw_set_transform(p, a, Vector2(1.0, 0.42))
	c.draw_circle(Vector2.ZERO, s, col, true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var tail := p - n * s * 0.8
	var side := n.rotated(PI + wag) * s * 0.95
	c.draw_colored_polygon(PackedVector2Array([tail, tail + side.rotated(0.5), tail + side.rotated(-0.5)]), col)

func _draw_small(c: CanvasItem, z: Dictionary) -> void:
	var time: float = main.time
	var p: Vector2 = z["p"]
	var f: float = z["f"]
	var s: float = z["s"]
	match str(z["k"]):
		"butterfly", "moth":
			var flap := absf(sin(time * (11.0 if z["k"] == "butterfly" else 16.0) + s * 20.0))
			var bob := sin(time * 3.0 + s * 10.0) * 2.0
			c.draw_circle(p + Vector2(1, 1), 1.6, Color(0, 0, 0, 0.14), true, -1.0, true)
			var pal: Array = WINGS.get(main.map_id, ["e8dcc0"])
			var col := Color(str(pal[int(s * 97.0) % pal.size()]))
			var at := p + Vector2(0, -16.0 + bob)
			for k in [-1.0, 1.0]:
				var w := 1.0 + 3.6 * flap
				c.draw_colored_polygon(PackedVector2Array([at, at + Vector2(k * w, -3.6), at + Vector2(k * w * 1.1, -0.6)]), col)
				c.draw_colored_polygon(PackedVector2Array([at, at + Vector2(k * w * 0.9, 0.4), at + Vector2(k * w * 0.6, 2.8)]), col.darkened(0.12))
			c.draw_line(at + Vector2(0, -1.6), at + Vector2(0, 1.8), Color(0.2, 0.15, 0.15, 0.9), 0.9, true)
		"dragonfly":
			var at2 := p + Vector2(0, -14.0 + sin(time * 5.0 + s * 9.0))
			c.draw_circle(p, 1.4, Color(0, 0, 0, 0.14), true, -1.0, true)
			c.draw_line(at2 - Vector2(f * 4.5, 0), at2 + Vector2(f * 2.0, 0), Color(0.12, 0.55, 0.62), 1.3, true)
			c.draw_circle(at2 + Vector2(f * 2.4, 0), 1.1, Color(0.10, 0.35, 0.42), true, -1.0, true)
			var up := 1.6 if fposmod(time * 24.0, 2.0) < 1.0 else -0.6
			for k in [-1.0, 1.0]:
				c.draw_line(at2, at2 + Vector2(k * 1.6, -4.0 * absf(up)), Color(0.85, 1.0, 1.0, 0.6), 1.0, true)
		"bird":
			var fly := float(z["fly"])
			if fly == 0.0:
				var peck := 1.2 if fposmod(time * 0.9 + s * 7.0, 3.0) < 0.5 else 0.0
				c.draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
				c.draw_circle(Vector2.ZERO, 3.4, Color(0, 0, 0, 0.18), true, -1.0, true)
				c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				_bird_body(c, p + Vector2(0, -3.6), f, peck, s)
			else:
				var high := minf(fly * 60.0, 90.0)
				c.draw_circle(p + Vector2(6, 0), 2.4, Color(0, 0, 0, 0.13 * maxf(0.0, 1.0 - fly / 2.0)), true, -1.0, true)
				_wings(c, p + Vector2(0, -6.0 - high), 6.5, sin(time * 24.0 + s * 8.0), Color("5a4a42") if s < 0.5 else Color("6a7484"), 1.0 - clampf(fly - 2.0, 0.0, 1.0))
		"gull":
			_wings(c, p + Vector2(0, -70), 11.0, 0.35 + 0.35 * sin(time * 1.7 + s * 9.0), Color("f7f8f6"), 0.95)
			c.draw_set_transform(p + Vector2(38, 0), 0.0, Vector2(1.0, 0.35))
			c.draw_circle(Vector2.ZERO, 7.0, Color(0.0, 0.05, 0.15, 0.13), true, -1.0, true)
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"crab":
			var run := float(z["fly"]) > 0.0
			var sc := sin(time * 26.0) * 1.0 if run else 0.0
			c.draw_circle(p + Vector2(0, 1.5), 3.6, Color(0.1, 0.0, 0.1, 0.16), true, -1.0, true)
			var col2 := Color("d8553e") if s < 0.6 else Color("8e5bb8")
			for k in [-1.0, 1.0]:
				for i in 3:
					c.draw_line(p + Vector2(k * 2.0, -1.5 + i), p + Vector2(k * 5.0, -1.0 + i * 1.5 + sc * (1 if i % 2 else -1)), col2.darkened(0.2), 0.9, true)
				c.draw_circle(p + Vector2(k * 4.2, -4.2), 1.4, col2, true, -1.0, true)
				c.draw_line(p + Vector2(k * 1.1, -3.0), p + Vector2(k * 1.1, -4.6), col2.darkened(0.3), 0.7, true)
			c.draw_set_transform(p + Vector2(0, -1.5), 0.0, Vector2(1.0, 0.72))
			c.draw_circle(Vector2.ZERO, 3.3, col2, true, -1.0, true)
			c.draw_circle(Vector2(-0.8, -1.0), 1.4, col2.lightened(0.25), true, -1.0, true)
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"lizard":
			var w := sin(time * 22.0) * 1.6 if float(z["fly"]) > 0.0 else 0.0
			var g := Color("7a4a2e") if s < 0.5 else Color("4f7a58")
			c.draw_polyline(PackedVector2Array([p + Vector2(-f * 8.0, w), p + Vector2(-f * 5.0, -w), p + Vector2(-f * 2.0, w * 0.4), p + Vector2(f * 2.5, 0)]), g, 1.8)
			for k in [-1.0, 1.0]:
				c.draw_line(p + Vector2(-f * 1.6, 0), p + Vector2(-f * 2.6 + w * 0.5, k * 2.6), g, 0.9, true)
				c.draw_line(p + Vector2(f * 1.6, 0), p + Vector2(f * 2.4 - w * 0.5, k * 2.6), g, 0.9, true)
			c.draw_circle(p + Vector2(f * 3.4, 0), 1.7, g.lightened(0.1), true, -1.0, true)
		"shoal":
			for i in 9:
				var o := Vector2(sin(i * 2.4 + s * 6.0) * 15.0, cos(i * 3.7 + s * 4.0) * 8.0) + Vector2(sin(time * 0.8 + i), cos(time * 0.9 + i * 1.3)) * 2.4
				var q := p + o
				var tail2 := sin(time * 9.0 + i) * 0.9
				var sil := Color(0.72, 0.92, 1.0, 0.75) if i % 3 else Color(1.0, 0.86, 0.62, 0.8)
				c.draw_line(q - Vector2(f * 2.2, 0), q + Vector2(f * 2.2, 0), sil, 1.9, true)
				c.draw_line(q - Vector2(f * 2.2, 0), q - Vector2(f * 4.0, tail2), sil, 1.1, true)

func _bird_body(c: CanvasItem, p: Vector2, f: float, peck: float, s: float) -> void:
	var col := Color("6b5648") if s < 0.5 else Color("73809a")
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-f * 2.0, -0.5), p + Vector2(-f * 6.4, 0.8), p + Vector2(-f * 2.4, 1.4)]), col.darkened(0.2))
	c.draw_set_transform(p, 0.0, Vector2(1.0, 0.78))
	c.draw_circle(Vector2.ZERO, 3.1, col, true, -1.0, true)
	c.draw_circle(Vector2(f * 0.8, 1.0), 2.0, col.lightened(0.35), true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var h := p + Vector2(f * (2.6 + peck), -2.3 + peck * 2.4)
	c.draw_circle(h, 1.9, col, true, -1.0, true)
	c.draw_line(h + Vector2(f * 1.6, 0.2), h + Vector2(f * 3.0, 0.5 + peck * 0.6), Color("e0a040"), 0.9, true)
	c.draw_circle(h + Vector2(f * 0.6, -0.4), 0.45, Color.BLACK, true, -1.0, true)
	c.draw_line(p + Vector2(0, 2.2), p + Vector2(0, 3.8), Color("8a6a40"), 0.7, true)

func _wings(c: CanvasItem, p: Vector2, span: float, flap: float, col: Color, a: float) -> void:
	var tip := -flap * span * 0.75
	for k in [-1.0, 1.0]:
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -1), p + Vector2(k * span * 0.5, tip * 0.7 - 1.0), p + Vector2(k * span, tip), p + Vector2(k * span * 0.45, tip * 0.5 + 1.6), p + Vector2(0, 1.6)]), Color(col, a))
	c.draw_circle(p, span * 0.17, Color(col.darkened(0.1), a), true, -1.0, true)

# ---- light ----

func _glow(c: CanvasItem, p: Vector2, r: float, col: Color, a: float) -> void:
	c.draw_texture_rect(dot, Rect2(p.x - r, p.y - r, r * 2.0, r * 2.0), false, Color(col.r * a, col.g * a, col.b * a, 1.0))

func draw_lights(c: CanvasItem) -> void:
	if main == null or main.fx_off or not main.ingame:
		return
	var time: float = main.time
	var move := 0.0 if quiet() else 1.0
	if main.M.has("bg"):
		var soft := clampf(1.10 - float(info.get("lum", 0.5)) * 1.25, 0.24, 0.9)
		var i := 0
		for l in info.get("l", []):
			i += 1
			var p := Vector2(l[0], l[1])
			var a := soft * 0.34
			var r := float(l[2]) * 1.15
			match str(l[4]):
				"f":
					var fl := 0.55 * sin(time * 9.1 + i * 2.7) + 0.45 * sin(time * 14.7 + i * 5.1) + 0.6 * sin(time * 3.3 + i)
					a = soft * (0.42 + 0.10 * fl * move)
					r *= 1.0 + 0.05 * fl * move
				"c":
					a = soft * (0.30 + 0.12 * sin(time * 1.1 + i * 1.7) * move)
				_:
					a *= 1.0 + 0.13 * sin(time * 1.6 + i * 2.1) * move
			_glow(c, p, r, Color(str(l[3])), a)
		for s in info.get("s", []):
			var n := clampi(int(float(s[2]) * float(s[3]) / 260.0), 5, 46)
			for k in n:
				var q := Vector2(float(s[0]) + fposmod(k * 71.3 + 17.0, float(s[2])), float(s[1]) + fposmod(k * 37.9 + 5.0, float(s[3])))
				var tw := 0.5 + 0.5 * sin(time * (0.7 + (k % 5) * 0.35) * move + k * 1.9)
				_glow(c, q, 1.6 + (k % 3) * 0.9, Color(0.85, 0.92, 1.0), 0.75 * tw * tw)
		for s in info.get("j", []):
			var b := 0.10 + 0.025 * sin(time * 0.5 + float(s[0])) * move
			var at := Vector2(s[0], s[1])
			for w in 3:
				var o := (w - 1) * 17.0
				c.draw_polygon(PackedVector2Array([at + Vector2(o - 7, -8), at + Vector2(o + 7, -8), at + Vector2(o + 62, 150), at + Vector2(o + 30, 150)]),
					PackedColorArray([Color(b, b * 0.92, b * 0.68), Color(b, b * 0.92, b * 0.68), Color(0, 0, 0), Color(0, 0, 0)]))
			for k in 7:
				var q := fposmod(time * 0.045 * move + k * 0.143, 1.0)
				var m := at + Vector2(-14.0 + 46.0 * q + sin(time * 0.6 + k * 2.0) * 9.0 + (k % 3) * 9.0, q * 138.0)
				_glow(c, m, 2.0, Color(1.0, 0.95, 0.78), 0.55 * sin(q * PI))
		for s in info.get("k", []):
			for k in 9:
				var q := fposmod(time * 0.9 * move + k * 0.111, 1.0)
				var ang := -PI * (0.18 + 0.64 * fposmod(k * 0.37 + floor(time * 0.9 + k * 0.111) * 0.29, 1.0))
				var at := Vector2(s[0], s[1]) + Vector2.from_angle(ang) * 38.0 * q + Vector2(0, 26.0 * q * q)
				_glow(c, at, 2.4 * (1.0 - q) + 0.8, Color(1.0, 0.65, 0.25), 0.9 * (1.0 - q))
		return
	var cam: Vector2 = main._cam()
	var view := Rect2(cam, Vector2(640, 400)).grow(40)
	var k0 := float(place.get("glow", 0.55))
	if str(main.S.get("loc", "")).begins_with("r_") or (main.map_id == "campus" and main._flag("sworn")):
		k0 = maxf(k0, 1.15)
	var spr: Dictionary = data["spr"]
	for sp in main.M["sprites"]:
		if not spr.has(sp["img"]):
			continue
		var r := Rect2(sp["x"], sp["y"], sp["w"], sp["h"])
		if not r.intersects(view):
			continue
		var j := 0
		for l in spr[sp["img"]]:
			j += 1
			var p := r.position + Vector2(float(l[0]) * r.size.x, float(l[1]) * r.size.y)
			var seed := p.x * 0.13 + p.y * 0.07 + j
			var hot := float(l[5]) < 0.3
			var fl := (0.10 * sin(time * 8.3 + seed) + 0.08 * sin(time * 13.1 + seed * 1.7)) if hot else 0.07 * sin(time * 1.5 + seed)
			var rad := clampf(float(l[2]) * r.size.x * 1.5, 13.0, 46.0)
			_glow(c, p, rad, Color(l[3], l[4], l[5]), k0 * (0.27 + fl * move))
	for z in zoo:
		if z["k"] == "firefly" and view.has_point(z["p"]):
			var on := maxf(0.0, sin(time * 1.4 + float(z["s"]) * 30.0))
			_glow(c, z["p"] + Vector2(0, -14), 7.0, Color(0.75, 1.0, 0.45), 0.75 * on)
			_glow(c, z["p"] + Vector2(0, -14), 2.2, Color(1.0, 1.0, 0.8), on)
