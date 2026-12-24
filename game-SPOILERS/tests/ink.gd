class_name Ink
extends RefCounted
# Watches where words land. tools/check_layout.py makes a copy of the game in which
# everything that draws a word, a box or a turn of the page goes through here first,
# and then this says what it doesn't like: words off the screen, cut short, on top
# of each other, or closer than they should be to the edge of what they're in.
# Nothing in the game itself uses it.

static var main = null
static var found := {}
static var pages := {} # canvas -> what it has drawn since it was last wiped
static var looked := 0
static var was_at := ""

class Page:
	var frame := -1
	var tr := Transform2D.IDENTITY
	var words := []
	var boxes := []
	var at := ""

static func _page(c: CanvasItem) -> Page:
	var id := c.get_instance_id()
	if not pages.has(id):
		pages[id] = Page.new()
	var p: Page = pages[id]
	var now := Engine.get_process_frames()
	if p.frame != now:
		_read(p)
		p.frame = now
		p.tr = Transform2D.IDENTITY
		p.words = []
		p.boxes = []
		p.at = _where()
	return p

static func turn(c: CanvasItem, pos: Vector2, rot := 0.0, zoom := Vector2.ONE) -> void:
	_page(c).tr = Transform2D(rot, zoom, 0.0, pos)
	c.draw_set_transform(pos, rot, zoom)

static func turn_by(c: CanvasItem, m: Transform2D) -> void:
	_page(c).tr = m
	c.draw_set_transform_matrix(m)

static func box(c: CanvasItem, sb: StyleBox, r: Rect2) -> void:
	var a := 1.0
	if sb is StyleBoxFlat:
		a = sb.bg_color.a if sb.draw_center else 0.0
	_box(c, r, a)
	c.draw_style_box(sb, r)

static func rect(c: CanvasItem, r: Rect2, col: Color, filled := true, width := -1.0, aa := false) -> void:
	if filled:
		_box(c, r, col.a)
	c.draw_rect(r, col, filled, width if not filled else -1.0, aa)

static func _box(c: CanvasItem, r: Rect2, a: float) -> void:
	var p := _page(c)
	if p.tr.get_rotation() != 0.0 or a < 0.05:
		return
	var at: Rect2 = p.tr * r
	if a > 0.55: # hides what was there
		p.words = p.words.filter(func (w): return not at.encloses(w[0]))
	if at.size.y >= 13.0 and at.size.x >= 13.0:
		p.boxes.append([at, a])

static func put(c: CanvasItem, f: Font, pos: Vector2, s: String, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0, size := 16, col := Color.WHITE) -> void:
	_word(c, f, pos, s, al, w, size, col)
	c.draw_string(f, pos, s, al, w, size, col)

static func many(c: CanvasItem, f: Font, pos: Vector2, s: String, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0, size := 16, most := -1, col := Color.WHITE) -> void:
	var para := TextParagraph.new()
	para.width = w
	para.alignment = al
	para.add_string(s, f, size)
	var y := pos.y
	for i in para.get_line_count():
		var span := para.get_line_range(i)
		_word(c, f, Vector2(pos.x, y), s.substr(span.x, span.y - span.x).strip_edges(), al, w + 1.0, size, col)
		y += f.get_height(size)
	c.draw_multiline_string(f, pos, s, al, w, size, most, col)

static func _word(c: CanvasItem, f: Font, pos: Vector2, s: String, al: int, w: float, size: int, col: Color) -> void:
	var p := _page(c)
	if s.strip_edges() == "" or col.a * c.self_modulate.a * c.modulate.a < 0.25 or p.tr.get_rotation() != 0.0:
		return
	var long := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var x := pos.x
	if w > 0.0:
		if long > w + 0.5:
			was_at = p.at
			_say("cut", s, "%d wide in %d" % [ceili(long), int(w)])
		if al == HORIZONTAL_ALIGNMENT_CENTER:
			x += maxf(0.0, (w - long) / 2.0)
		elif al == HORIZONTAL_ALIGNMENT_RIGHT:
			x += maxf(0.0, w - long)
		long = minf(long, w)
	p.words.append([p.tr * Rect2(x, pos.y - size * 0.70, long, size * 0.74), s, size])

static func _read(p: Page) -> void:
	was_at = p.at
	var n := p.words.size()
	looked += n
	for i in n:
		var r: Rect2 = p.words[i][0]
		var s: String = p.words[i][1]
		if r.size.y < 5.0:
			_say("tiny", s, "%.1f high" % r.size.y)
		var gap := minf(minf(r.position.x, 640.0 - r.end.x), minf(r.position.y, 400.0 - r.end.y))
		if gap < 3.0:
			_say("edge", s, "%d from the edge" % int(gap))
		for j in i:
			var o: Rect2 = p.words[j][0].intersection(r)
			if o.size.x > 1.5 and o.size.y > 1.5 and p.words[j][1] != s:
				_say("over", s, "over \"%s\", %d by %d" % [p.words[j][1], int(o.size.x), int(o.size.y)])
		for k in range(p.boxes.size() - 1, -1, -1):
			var b: Rect2 = p.boxes[k][0]
			if not b.has_point(r.get_center()):
				continue
			var side := minf(r.position.x - b.position.x, b.end.x - r.end.x)
			var top := minf(r.position.y - b.position.y, b.end.y - r.end.y)
			if side < 3.0 or top < 1.5:
				_say("box", s, "%d from the side and %d from the top or foot of a box %s" % [int(side), int(top), str(b)])
			break

static func _where() -> String:
	var at := "?"
	if main != null:
		at = main.St.keys()[main.st]
		if at == "DIALOG" or main.dmode == "x":
			at += " " + main.dnode_id
		elif at == "MINI":
			at += " " + main.mini.kind + ("+" if main.mini.twist else "") + " " + str(main.mini.phase)
		if main._c("tsize") == 1:
			at += " (large)"
	return at

static func _say(what: String, s: String, more: String) -> void:
	var at := was_at
	var plain := RegEx.create_from_string("[0-9]+").sub(s, "0", true)
	var key := "%s|%s|%s" % [what, at, plain if at.begins_with("MINI") else plain.left(24)]
	if at.begins_with("DIALOG"):
		key = what + "|" + at
	if found.has(key):
		return
	found[key] = true
	print("LAYOUT %s | %s | %s | %s" % [what, at, s.left(90), more])

static func _read_all() -> void:
	for id in pages:
		_read(pages[id])
