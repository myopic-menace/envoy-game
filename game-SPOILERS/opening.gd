extends RefCounted
# What comes before the game, after the studio's intro (studio/): "for Megan",
# written as you watch, then the title screen, where the sun goes down over the
# bay and comes up again.

const PEN := 3.9 # how long "for Megan" takes
const DAY := 30.0 # one dusk to the next, in seconds
const MENU_AT := 2.6 # when the menu comes in under the name
const NAME := "ENVOY"
const NAME_SIZE := 59
const NAME_GAP := 17.0
const SHIP_AT := Vector2(546, 66) # clear of the name, flames and all

class Burn extends Node2D: # flames and shooting stars, which add their light
	var opening
	func _draw() -> void:
		opening.draw_burn(self)

var main
var t := 0.0 # since the title came up
var paint: ColorRect
var mat: ShaderMaterial
var burn: Burn
var letters: Font
var pool: GradientTexture2D

func setup(m, layer: CanvasLayer) -> void:
	main = m
	paint = ColorRect.new()
	paint.size = Vector2(640, 400)
	paint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mat = ShaderMaterial.new()
	mat.shader = preload("res://title.gdshader")
	mat.set_shader_parameter("dusk", m._img("title/dusk.jpg"))
	mat.set_shader_parameter("moves", m._img("title/moves.png"))
	mat.set_shader_parameter("lights", m._img("title/lights.png"))
	paint.material = mat
	paint.visible = false
	layer.add_child(paint)
	burn = Burn.new()
	burn.opening = self
	burn.visible = false
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	burn.material = add
	burn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	layer.add_child(burn)
	letters = load("res://font/jost_light.ttf") if ResourceLoader.exists("res://font/jost_light.ttf") else m.font
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.55, Color(1, 1, 1, 0.75))
	pool = GradientTexture2D.new()
	pool.gradient = g
	pool.fill = GradientTexture2D.FILL_RADIAL
	pool.fill_from = Vector2(0.5, 0.5)
	pool.fill_to = Vector2(0.5, 0.0)

# The painting is behind the title, the list of saves and the notes over them.
func shown() -> bool:
	return main.st in [main.St.TITLE, main.St.SAVES] or main.st == main.St.NOTE and not main.ingame

func update(d: float) -> void:
	var on := shown()
	paint.visible = on
	burn.visible = on
	if not on:
		return
	t += d
	var bare: bool = main.st == main.St.TITLE
	var p := fposmod(t, DAY) / DAY
	mat.set_shader_parameter("t", t)
	mat.set_shader_parameter("night", night(p))
	mat.set_shader_parameter("gold", 0.95 * maxf(1.0 - _smooth(p, 0.02, 0.3), _smooth(p, 0.74, 0.92)))
	# "Flashes and shake" off also keeps the painting from swaying
	mat.set_shader_parameter("cam", cam())
	mat.set_shader_parameter("rise", clampf(t / 1.8, 0.0, 1.0))
	mat.set_shader_parameter("dim", 0.0 if bare else 0.6)
	burn.modulate.a = 1.0 if bare else 0.4
	burn.queue_redraw()

func cam() -> Vector2:
	return Vector2(sin(t * 0.16) * 0.012, cos(t * 0.13) * 0.008) * float(main._c("flash"))

# How dark it is, p of the way from one dusk to the next.
func night(p: float) -> float:
	return _smooth(p, 0.22, 0.42) * (1.0 - _smooth(p, 0.72, 0.9))

func _smooth(v: float, a: float, b: float) -> float:
	return smoothstep(a, b, v)

func _rnd(i: float) -> float:
	var s := sin(i * 127.1 + 11.7) * 43758.5453
	return s - floorf(s)

# The menu is there and can be used.
func ready() -> bool:
	return t >= MENU_AT + 0.35

func hurry() -> void:
	t = maxf(t, MENU_AT + 0.7)

func _ship_at() -> Vector2:
	return SHIP_AT + Vector2(sin(t * 0.15) * 22.0, sin(t * 0.8) * 3.0)

func _ship_lean() -> float:
	return sin(t * 0.5) * 0.03

func draw_burn(c: CanvasItem) -> void:
	var a0 := clampf(t / 1.8, 0.0, 1.0)
	var turn := Transform2D(_ship_lean(), _ship_at())
	for e in [Vector2(-22, 6), Vector2(-4.5, 16.5)]:
		var at: Vector2 = turn * (e as Vector2)
		var far := 64.0 + 8.0 * sin(t * 9.0 + e.x * 2.0)
		c.draw_set_transform(at, 2.98 + _ship_lean())
		c.draw_texture_rect(main._img("title/flame.png"), Rect2(0, -4.5, far, 9), false, Color(1, 1, 1, a0))
		c.draw_set_transform(Vector2.ZERO)
		_glow(c, at, 8.5 + sin(t * 23.0 + e.x * 2.0), Color(1.0, 0.78, 0.48, 0.75 * a0))
	# a shooting star now and then, once it is dark
	var dark := night(fposmod(t, DAY) / DAY)
	for i in 3:
		var q := fposmod(t * 0.5 + i * 3.7, 9.0)
		if q >= 0.8 or dark <= 0.0:
			continue
		var a := dark * (1.0 - q / 0.8)
		var k := _rnd(i + floorf((t * 0.5 + i * 3.7) / 9.0) * 7.0)
		var x := Vector2(260.0 + k * 300.0 + q * 130.0, 30.0 + _rnd(k * 9.0) * 65.0 + q * 45.0)
		c.draw_polygon(PackedVector2Array([x + Vector2(0, -0.7), x + Vector2(0.4, 0.6), x - Vector2(55, 19)]), PackedColorArray([Color(1, 1, 1, a), Color(1, 1, 1, a), Color(1, 1, 1, 0)]))

func _glow(c: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	c.draw_texture_rect(main.life.dot, Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), false, col)

func _pool(c: CanvasItem, at: Vector2, r: Vector2, a: float) -> void:
	c.draw_texture_rect(pool, Rect2(at - r, r * 2.0), false, Color(0.05, 0.08, 0.17, a))

# The ship and the petals, over the painting.
func draw_near(c: CanvasItem) -> void:
	var a0 := clampf(t / 1.8, 0.0, 1.0)
	var dark := night(fposmod(t, DAY) / DAY)
	main.cats.on_the_wall(c, t, cam(), Color(1, 0.95, 0.9, a0).lerp(Color(0.6, 0.65, 0.9, a0), dark))
	c.draw_set_transform(_ship_at(), _ship_lean())
	c.draw_texture_rect(main._img("title/ship.png"), Rect2(-28, -23.5, 56, 47), false, Color(1, 1, 1, a0).lerp(Color(0.62, 0.68, 0.86, a0), dark))
	for i in 12:
		var span := 11.0 + _rnd(i) * 9.0
		var p := fposmod(t + _rnd(i + 20) * span, span) / span
		var near := 0.5 + _rnd(i + 5) * 1.1
		var at := Vector2(-15.0 + _rnd(i + 9) * 190.0 + p * 575.0 * (0.6 + near * 0.4) + sin(t * 1.1 + i) * 13.0, 10.0 + _rnd(i + 3) * 85.0 + p * (215.0 + 165.0 * near) + sin(t * 1.7 + i * 2.0) * 11.0)
		c.draw_set_transform(at, t * (0.5 + _rnd(i)) + i, Vector2(near, near * (0.35 + 0.65 * absf(sin(t * 1.6 + i)))))
		var hue := Color("fff4ee") if i % 4 else Color("f3c9dc")
		c.draw_texture_rect(main._img("title/petal.png"), Rect2(-6, -6, 12, 12), false, Color(hue, minf(1.0, minf(p * 8.0, (1.0 - p) * 5.0)) * 0.92 * a0))
	c.draw_set_transform(Vector2.ZERO)

func draw_name(c: CanvasItem, tall: float) -> float:
	var still: bool = main.fx_off
	var m := 1.0 if still else clampf((t - MENU_AT) / 0.7, 0.0, 1.0)
	_pool(c, Vector2(320, 176.0 + tall / 2.0), Vector2(170, 40.0 + tall / 2.0 + 30.0), 0.72 * m)
	_pool(c, Vector2(320, 112), Vector2(215, 65), (0.34 if not still else 0.5) * clampf(t / 1.8, 0.0, 1.0))
	var full := NAME_GAP * (NAME.length() - 1)
	for l in NAME:
		full += letters.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE).x
	var x := 320.0 - full / 2.0
	for i in NAME.length():
		var a := 1.0 if still else clampf((t - 0.6 - i * 0.28) / 0.7, 0.0, 1.0)
		var at := Vector2(x, 130.0 + (1.0 - a) * 6.0)
		for o in [14, 9, 4]:
			c.draw_string_outline(letters, at, NAME[i], HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE, o, Color(0.03, 0.05, 0.13, 0.11 * a))
		c.draw_string(letters, at, NAME[i], HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE, Color(main.C_TEXT, a))
		# every so often a light runs along the name
		var s := fposmod(t, 9.0) - 4.2 - i * 0.16
		if not still and s > 0.0 and s < 1.1:
			var q := sin(s / 1.1 * PI)
			for o in [10, 6, 3]:
				c.draw_string_outline(letters, at, NAME[i], HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE, o, Color(0.5, 0.88, 1.0, 0.07 * q))
			c.draw_string(letters, at, NAME[i], HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE, Color(0.75, 0.95, 1.0, q))
		x += letters.get_string_size(NAME[i], HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE).x + NAME_GAP
	return m

# A line of widely spaced letters in the middle of the screen.
func letter(c: CanvasItem, s: String, y: float, size: int, gap: float, col: Color) -> void:
	var x := -gap
	for l in s:
		x += letters.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + gap
	x = 320.0 - x / 2.0
	for l in s:
		c.draw_string(letters, Vector2(x, y), l, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
		x += letters.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + gap

# "for Megan", as if by a pen of light.
func draw_megan(c: CanvasItem, at: float) -> void:
	c.draw_rect(Rect2(0, 0, 640, 400), Color(0.02, 0.02, 0.06))
	var a := minf(clampf((at - 0.4) / 0.6, 0.0, 1.0), clampf((3.75 - at) / 0.6, 0.0, 1.0))
	if a <= 0.0:
		return
	var hand: Font = main.hand_font if main.hand_font != null else main.font
	var w := hand.get_string_size("for Megan", HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x
	var x := 320.0 - w / 2.0
	c.draw_string(hand, Vector2(x, 210), "for Megan", HORIZONTAL_ALIGNMENT_LEFT, -1, 46, Color(main.C_TEXT, a))
	var pen := smoothstep(0.45, 1.95, at)
	if pen < 1.0:
		# what the pen has not reached yet is still dark
		var px := x - 5.0 + (w + 15.0) * pen
		c.draw_rect(Rect2(px, 150, 640.0 - px, 100), Color(0.02, 0.02, 0.06))
		if pen > 0.0:
			_glow(c, Vector2(px, 198.0 + sin(at * 21.0) * 10.0), 10.0, Color(1.0, 0.82, 0.55, 0.8 * a))
	var g := 1.0 - pow(1.0 - clampf((at - 1.95) / 0.65, 0.0, 1.0), 3.0)
	if g > 0.0:
		c.draw_line(Vector2(x, 226), Vector2(x + w * g, 226.0 - 2.0 * g), Color(main.C_AMBER, a * 0.9), 1.5, true)
