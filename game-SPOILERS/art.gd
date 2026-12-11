extends RefCounted


static func _img(w: int, h: int) -> Image:
	return Image.create(w, h, false, Image.FORMAT_RGBA8)

static func _tex(img: Image) -> ImageTexture:
	return ImageTexture.create_from_image(img)

static func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)

static func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			_px(img, xx, yy, c)

static func from_rows(rows: Array, pal: Dictionary, flip: bool = false) -> ImageTexture:
	var h: int = rows.size()
	var w: int = 0
	for r in rows:
		w = max(w, r.length())
	var img := _img(w, h)
	for y in h:
		var r: String = rows[y]
		for x in r.length():
			var ch: String = r[x]
			if pal.has(ch):
				img.set_pixel(x, y, pal[ch])
	if flip:
		img.flip_x()
	return _tex(img)

static func flat(seed_i: int, cracks: bool) -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_i
	var img := _img(16, 16)
	for y in 16:
		for x in 16:
			var c := Color("b3a2d0")
			var r := rng.randf()
			if r < 0.06:
				c = Color("c7b9e0")
			elif r < 0.11:
				c = Color("a593c6")
			img.set_pixel(x, y, c)
	if cracks:
		var x := rng.randi_range(3, 12)
		for y in 16:
			img.set_pixel(clampi(x, 0, 15), y, Color("9a88bd"))
			x += rng.randi_range(-1, 1)
		var y2 := rng.randi_range(4, 11)
		for x2 in range(0, 9):
			img.set_pixel(x2, clampi(y2, 0, 15), Color("9a88bd"))
			y2 += rng.randi_range(-1, 1)
	return _tex(img)

static func water(frame: int) -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var img := _img(16, 16)
	for y in 16:
		for x in 16:
			var c := Color("2b6781")
			if rng.randf() < 0.08:
				c = Color("2f7089")
			img.set_pixel(x, y, c)
	var off := 0 if frame == 0 else 5
	for row in [3, 8, 13]:
		var sx: int = (row * 3 + off) % 16
		for i in 5:
			img.set_pixel((sx + i) % 16, row, Color("4c93aa"))
		img.set_pixel((sx + 2) % 16, row - 1, Color("78bfce"))
	return _tex(img)

static func pool() -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	var img := _img(16, 16)
	for y in 16:
		for x in 16:
			var c := Color("1c475d")
			if rng.randf() < 0.12:
				c = Color("22546b")
			img.set_pixel(x, y, c)
	return _tex(img)

static func rock(seed_i: int) -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_i
	var img := _img(16, 16)
	for y in 16:
		for x in 16:
			var c := Color("46365f")
			var r := rng.randf()
			if x + y < 12 and r < 0.5:
				c = Color("65538a")
			elif x + y > 22 and r < 0.6:
				c = Color("2e2346")
			elif r < 0.1:
				c = Color("54426f")
			img.set_pixel(x, y, c)
	for i in 16:
		if rng.randf() < 0.7:
			img.set_pixel(i, 0, Color("7a68a0"))
		img.set_pixel(i, 15, Color("251b3a"))
	return _tex(img)

static func path() -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var img := _img(16, 16)
	for y in 16:
		for x in 16:
			var c := Color("8c83a5")
			if rng.randf() < 0.1:
				c = Color("9a91b3")
			var row := y / 8
			var ox := 0 if row == 0 else 4
			if y % 8 == 7 or (x + ox) % 8 == 7:
				c = Color("6c638c")
			img.set_pixel(x, y, c)
	return _tex(img)

static func salt() -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var img := _img(16, 16)
	for y in 16:
		for x in 16:
			var c := Color("e4def0")
			if x == 0 or y == 0 or x == 15 or y == 15:
				c = Color("b9b0d6")
			elif rng.randf() < 0.08:
				c = Color("ffffff")
			elif rng.randf() < 0.06:
				c = Color("cfc7e6")
			img.set_pixel(x, y, c)
	return _tex(img)

static func stone() -> ImageTexture:
	var img := _img(16, 16)
	for y in 16:
		for x in 16:
			var dx := (x - 7.5) / 6.0
			var dy := (y - 9.0) / 5.0
			var d := dx * dx + dy * dy
			if d <= 1.0:
				var c := Color("8a7fa8")
				if dy < -0.3:
					c = Color("aba0c8")
				if dy > 0.45:
					c = Color("5c5278")
				if d > 0.8:
					c = Color("453c5e")
				img.set_pixel(x, y, c)
	return _tex(img)

static func flowers(seed_i: int) -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_i
	var img := _img(16, 16)
	for i in 3:
		var x := rng.randi_range(2, 13)
		var y := rng.randi_range(4, 13)
		_px(img, x, y, Color("58786a"))
		_px(img, x, y - 1, Color("58786a"))
		_px(img, x, y - 2, Color("fff2a8"))
		_px(img, x - 1, y - 2, Color("7ff0d8"))
		_px(img, x + 1, y - 2, Color("7ff0d8"))
		_px(img, x, y - 3, Color("7ff0d8"))
	return _tex(img)

static func hut(seed_i: int) -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_i
	var tint := rng.randf_range(-0.06, 0.06)
	var img := _img(32, 28)
	for y in 28:
		for x in 32:
			var dx := (x - 15.5) / 15.5
			var dy := (y - 27.0) / 26.0
			var d := sqrt(dx * dx + dy * dy)
			if d <= 1.0:
				var band := int(d * 6.0)
				var c := Color("b8694b") if band % 2 == 0 else Color("9f573f")
				c = c.lightened(max(0.0, tint)).darkened(max(0.0, -tint))
				if dx < -0.15 and dy < -0.45:
					c = c.lightened(0.18)
				if dx > 0.55:
					c = c.darkened(0.2)
				if d > 0.93:
					c = Color("46262c")
				img.set_pixel(x, y, c)

	for y in range(15, 28):
		for x in range(11, 21):
			var ax := (x - 15.5) / 5.0
			var ay := (y - 20.0) / 5.5
			if y >= 20 or ax * ax + ay * ay <= 1.0:
				var edge := x == 11 or x == 20 or (y < 20 and ax * ax + ay * ay > 0.62)
				img.set_pixel(x, y, Color("3a2030") if edge else Color("f0b45e"))
	_rect(img, 13, 22, 6, 6, Color("d99443"))
	return _tex(img)

static func ship() -> ImageTexture:
	var img := _img(64, 42)

	for i in 12:
		_rect(img, 12 - i / 3, 28 + i, 2, 1, Color("6b6478"))
		_rect(img, 50 + i / 3, 28 + i, 2, 1, Color("6b6478"))
	_rect(img, 6, 40, 8, 2, Color("4a4458"))
	_rect(img, 50, 40, 8, 2, Color("4a4458"))

	for i in 14:
		_rect(img, 27 - i / 5, 28 + i, 10 + (i / 5) * 2, 1, Color("8f8799"))
		_px(img, 31, 28 + i, Color("ffd27a"))
		_px(img, 32, 28 + i, Color("ffd27a"))

	for y in 42:
		for x in 64:
			var dx := (x - 31.5) / 29.0
			var dy := (y - 21.0) / 10.5
			var d := dx * dx + dy * dy
			if d <= 1.0:
				var c := Color("e6dcc6")
				if dy > 0.25:
					c = Color("bdb198")
				if dy < -0.5:
					c = Color("f6efde")
				if y >= 20 and y <= 21:
					c = Color("d9a441")
				if d > 0.86:
					c = Color("3a3348")
				img.set_pixel(x, y, c)

	for y in 42:
		for x in 64:
			var dx := (x - 31.5) / 10.0
			var dy := (y - 12.0) / 7.0
			var d := dx * dx + dy * dy
			if d <= 1.0 and y <= 14:
				var c := Color("5fc7c0")
				if dx < -0.2 and dy < -0.2:
					c = Color("aef0e6")
				if d > 0.78:
					c = Color("3a3348")
				img.set_pixel(x, y, c)
	for wx in [12, 19, 43, 50]:
		_rect(img, wx, 17, 2, 2, Color("ffd27a"))
	return _tex(img)

static func lamp() -> ImageTexture:
	var img := _img(10, 26)
	_rect(img, 4, 9, 2, 16, Color("7a808c"))
	_rect(img, 3, 24, 4, 2, Color("555a66"))
	_rect(img, 1, 0, 8, 9, Color("474c58"))
	_rect(img, 2, 1, 6, 7, Color("ffe49a"))
	_rect(img, 3, 2, 4, 5, Color("fff8dc"))
	_rect(img, 0, 0, 10, 1, Color("353945"))
	return _tex(img)

static func stall() -> ImageTexture:
	var img := _img(40, 30)
	_rect(img, 2, 8, 2, 22, Color("5b4034"))
	_rect(img, 36, 8, 2, 22, Color("5b4034"))
	for x in 40:
		var c := Color("b5453c") if (x / 5) % 2 == 0 else Color("ecdcc0")
		for y in range(0, 9):
			img.set_pixel(x, y, c.darkened(0.12) if y >= 7 else c)
		if (x / 5) % 2 == 0:
			img.set_pixel(x, 9, c.darkened(0.2))
	_rect(img, 3, 18, 34, 12, Color("704c3b"))
	_rect(img, 3, 18, 34, 2, Color("8e6650"))

	for gx in [7, 13, 19]:
		_rect(img, gx, 13, 4, 5, Color("474c58"))
		_rect(img, gx + 1, 14, 2, 3, Color("ffe49a"))
	_rect(img, 26, 12, 7, 6, Color("9aa7b4"))
	_rect(img, 28, 13, 3, 3, Color("5fd0c8"))
	return _tex(img)

static func cloth() -> ImageTexture:
	var img := _img(12, 10)
	for y in 10:
		for x in 12:
			var c := Color("b89a6a") if (x / 2 + y / 2) % 2 == 0 else Color("8f744c")
			if x == 0 or y == 0 or x == 11 or y == 9:
				c = Color("6a5536")
			img.set_pixel(x, y, c)
	return _tex(img)

static func shard() -> ImageTexture:
	return from_rows([
		"...oo...",
		"..oLlo..",
		".oLLlLo.",
		".oLLLLo.",
		"..oLLo..",
		"...oo...",
	], { "o": Color("2f7f86"), "L": Color("6fe0d0"), "l": Color("c8fff4") })

static func jars() -> ImageTexture:
	return from_rows([
		"..rrr....ccc..",
		".occco..occco.",
		"oCCCCCooCCCCCo",
		"oCRRRCooCCCCCo",
		"oCCCCCooCCCCCo",
		"oCCCCCooCCCCCo",
		".oCCCo..oCCCo.",
		"..ooo....ooo..",
	], { "o": Color("4a2c22"), "C": Color("b0704a"), "c": Color("8a5236"), "R": Color("d0443a"), "r": Color("d0443a") })

static func sign() -> ImageTexture:
	return from_rows([
		"oooooooooo",
		"oBBBBBBBBo",
		"oBwwBwwwBo",
		"oBBBBBBBBo",
		"oooooooooo",
		"....pp....",
		"....pp....",
		"....pp....",
		"....pp....",
		"....pp....",
	], { "o": Color("46302a"), "B": Color("9a7458"), "w": Color("e8dcc8"), "p": Color("6a4a3a") })

static func bench() -> ImageTexture:
	return from_rows([
		"oooooooooooooo",
		"oBBBBBBBBBBBBo",
		"oooooooooooooo",
		".o..........o.",
		".o..........o.",
	], { "o": Color("46302a"), "B": Color("9a7458") })



const P_DOWN := [
	"....oooo....",
	"..ooSSSSoo..",
	".oSSSSSSSSo.",
	".oSVVVVVVSo.",
	".oSVvVVVVSo.",
	".oSVVVVVVSo.",
	".oSSSSSSSSo.",
	"..oooooooo..",
	".PoSSSSSSoP.",
	".PoSSssSSoP.",
	".PoSSSSSSoP.",
	"..oSSSSSSo..",
	"..oSSooSSo..",
]
const P_UP := [
	"....oooo....",
	"..ooSSSSoo..",
	".oSSSSSSSSo.",
	".oSSSSSSSSo.",
	".oSSSSSSSSo.",
	".oSSSSSSSSo.",
	".oSSSSSSSSo.",
	"..oooooooo..",
	"..oPPPPPPo..",
	"..oPPppPPo..",
	"..oPPPPPPo..",
	"..oSSSSSSo..",
	"..oSSooSSo..",
]
const P_SIDE := [
	"....oooo....",
	"..ooSSSSoo..",
	".oSSSSSSSSo.",
	".oSSSSVVVVo.",
	".oSSSSVvVVo.",
	".oSSSSVVVVo.",
	".oSSSSSSSSo.",
	"..oooooooo..",
	".PPoSSSSo...",
	".PPoSSsSo...",
	".PPoSSSSo...",
	"...oSSSSo...",
	"...oSooSo...",
]
const LEGS_A := ["..oSo..oSo..", "..obo..obo..", "..ooo..ooo.."]
const LEGS_B := ["..oSo..obo..", "..obo..ooo..", "..ooo......."]
const LEGS_C := ["..obo..oSo..", "..ooo..obo..", ".......ooo.."]
const SLEGS_A := ["...oSooSo...", "...oboobo...", "...oooooo..."]
const SLEGS_B := ["..oSo..oSo..", "..obo..obo..", "..ooo..ooo.."]

static func player_set(suit: Color, visor: Color, pack: Color) -> Dictionary:
	var pal := {
		"o": Color("2a2438"), "S": suit, "s": suit.darkened(0.25),
		"V": visor, "v": visor.lightened(0.55), "P": pack, "p": pack.darkened(0.3),
		"b": Color("6b5a4a"),
	}
	var out := { }
	out["d0"] = from_rows(P_DOWN + LEGS_A, pal)
	out["d1"] = from_rows(P_DOWN + LEGS_B, pal)
	out["d2"] = from_rows(P_DOWN + LEGS_C, pal)
	out["u0"] = from_rows(P_UP + LEGS_A, pal)
	out["u1"] = from_rows(P_UP + LEGS_B, pal)
	out["u2"] = from_rows(P_UP + LEGS_C, pal)
	out["r0"] = from_rows(P_SIDE + SLEGS_A, pal)
	out["r1"] = from_rows(P_SIDE + SLEGS_B, pal)
	out["r2"] = from_rows(P_SIDE + SLEGS_A, pal)
	out["l0"] = from_rows(P_SIDE + SLEGS_A, pal, true)
	out["l1"] = from_rows(P_SIDE + SLEGS_B, pal, true)
	out["l2"] = from_rows(P_SIDE + SLEGS_A, pal, true)
	return out

static func oumi(body: Color, hat: Color) -> ImageTexture:
	return from_rows([
		"....hhhh....",
		"..hhhhhhhh..",
		".hhHhhhhHhh.",
		".oooooooooo.",
		"oBBBBBBBBBBo",
		"oBeBBeeBBeBo",
		"oBBBBBBBBBBo",
		"oBBBmmmmBBBo",
		".oBBBBBBBBo.",
		".oBbBBBBbBo.",
		"..oBBBBBBo..",
		"..oBooooBo..",
		"..ooo..ooo..",
	], { "o": Color("2a2438"), "B": body, "b": body.darkened(0.25), "h": hat, "H": hat.lightened(0.3),
		"e": Color("1a1626"), "m": body.darkened(0.4) })

static func oumi_kid(body: Color, hat: Color) -> ImageTexture:
	return from_rows([
		"..hhhh..",
		".hhhhhh.",
		".oooooo.",
		"oeBeeBeo",
		"oBBBBBBo",
		"oBBmmBBo",
		".oBBBBo.",
		".oBooBo.",
		".oo..oo.",
	], { "o": Color("2a2438"), "B": body, "h": hat, "e": Color("1a1626"), "m": body.darkened(0.4) })

static func quill() -> ImageTexture:
	return from_rows([
		"....a.....",
		"....a.....",
		"..oooooo..",
		".oQQQQQQo.",
		"oQQLLlQQQo",
		"oQQLLLQQQo",
		".oQqqqqQo.",
		"..oooooo..",
	], { "o": Color("2a2438"), "Q": Color("d8d2c4"), "q": Color("a8a294"), "L": Color("38c8c0"),
		"l": Color("d0fff8"), "a": Color("8a8494") })

static func varr() -> ImageTexture:
	return from_rows([
		"....cc....",
		"...occo...",
		"..oGGGGo..",
		"..oyGGyo..",
		"..oGGGGo..",
		"...oGGo...",
		"...oGGo...",
		"..oCCCCo..",
		".oCCCCCCo.",
		".oCCttCCo.",
		".oCCttCCo.",
		".oCCttCCo.",
		".oCCttCCo.",
		".oCCCCCCo.",
		".oCCCCCCo.",
		".oCCCCCCo.",
		"..oCooCo..",
		"..oo..oo..",
	], { "o": Color("1e1a2a"), "G": Color("8fa88a"), "y": Color("ffd84a"), "c": Color("c0503a"),
		"C": Color("3a4a6a"), "t": Color("d9a441") })
