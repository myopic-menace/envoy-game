extends Node2D



const Art = preload("res://art.gd")
const Story = preload("res://story.gd")
const Mini = preload("res://minigames.gd")

const TS := 24.0
const SPEED := 112.0
const CH := 56.0
var SAVE_PATH := "user://envoy_save.json"
var slot := 0
var slot_name := ""

func _set_slot(i: int) -> void:
	slot = i
	SAVE_PATH = _slot_path(i)
	_refresh_saves()
	var inf: Dictionary = saves_info[i]
	has_save = inf["ok"]
	slot_name = str(inf.get("name", "")) if has_save else ""
	if gal_slot != i and gal_slot >= 0:
		_save_gallery()
		_load_gallery()


const C_BG := Color(0.09, 0.13, 0.21, 0.94)
const C_AMBER := Color("a8e4f2")
const C_TEXT := Color("f0f4fa")
const C_DIM := Color("97a5bc")
const C_TEAL := Color("c4bbe8")
const C_INK := Color("17263e")
const C_LINE := Color("4b5984")
const DIRS := { "d": 0, "u": 1, "l": 2, "r": 3 }

const AVATARS := ["Villager", "Villager2", "Villager4", "Villager5", "Woman", "Princess", "SamuraiBlue", "Cavegirl2"]
# Field suits since 1.3.6: four painted designs, kept by a stable id in look["suit_d"].
const SUIT_DESIGNS := [["Moonstone", "suit_moonstone"], ["Blue Hour", "suit_blue_hour"], ["Juniper", "suit_juniper"], ["Garnet Dust", "suit_garnet_dust"]]
# Saves before 1.3.6 hold an index into the six old colours below; each maps to the nearest design.
const SUIT_LEGACY := ["suit_moonstone", "suit_blue_hour", "suit_garnet_dust", "suit_juniper", "suit_moonstone", "suit_blue_hour"]
# Sheets whose front/back stride must not be mirrored (an asymmetric collar would jump shoulders).
const NO_FLIP := ["suit_garnet_dust"]
const STARTER_OUTFITS := [
	["Classic", ""],
	["Daybreak", "daybreak"], ["Fieldnote", "fieldnote"], ["Blue Hour", "blue_hour"],
	["Origami", "origami"], ["Black Iris", "black_iris"], ["Ivory Mantle", "ivory_mantle"],
]
const SUITS := [["Bone", "ece6da"], ["Sky", "9ec9e8"], ["Coral", "e88b6f"], ["Sage", "9fc49a"], ["Violet", "b79be6"], ["Charcoal", "5e5c6c"]]
const VISORS := [["Midnight", "1c2440"], ["Amber", "d9902f"], ["Teal", "2aa7a0"], ["Rose", "c0507a"]]
const PACKS := [["Gold", "d9a441"], ["Red", "c0453a"], ["Blue", "3f6fc0"], ["Grey", "8a8a92"]]
const TRACKS := [
	["xeno", "Xenobiology", "You read living things the way other people read faces."],
	["med", "Mediation", "You hear what people are afraid to say."],
	["eng", "Field Engineering", "You know how things are built, and what they cost to keep."],
]
const TABS := ["Missions", "Worlds", "People", "Species", "Artifacts", "Records", Story.Log.TAB]

enum St { TITLE, CREATE, CARDS, PLAY, DIALOG, CODEX, PAUSE, WARP, SUMMARY, MINI, OPTIONS, INFO, SAVES, LOG, MAP, JOURNEY, GALLERY, PHOTO, ROLL, NOTE, MENU, JOT, OPEN, BINDS }

class WorldNode extends Node2D:
	var main
	func _draw() -> void:
		main.draw_world(self)

class UINode extends Control:
	var main
	func _draw() -> void:
		main.draw_ui(self)

var st: int = St.TITLE
var S := { }
var look := { "avatar": 0, "track": 0, "suit": 0, "visor": 0, "pack": 0, "suit_d": "", "outfit": "" }
var font: Font
var nodes := { }
var jdata := { }
var mdata := { }
var maps := { }
var door_cd := 0.0
var mini = Mini.new()
var mini_next := ""
var sim_mode := false
var sim_build := false
var tex := { }
var ptex := { }
var world: WorldNode
var ground: Polygon2D
var ground_mat: ShaderMaterial
var life = preload("res://life.gd").new()
var sounds = preload("res://sounds.gd").new()
var opening = preload("res://opening.gd").new()
var cats = preload("res://cats.gd").new()
var prod = preload("res://prod.gd").new()
var ties = preload("res://ties.gd").new()
var ui: UINode
var time := 0.0
var virt := []

var map_id := ""
var M := { }
var actors := []
var ppos := Vector2.ZERO
var facing := "d"
var walk_t := 0.0
var step_t := 0.0
var qpos := Vector2.ZERO
var near = null
var talking = null
var door_lock := false

var menu_i := 0
var has_save := false
var create_row := 0
var pname := "Ev"
var name_edit := false
var name_buf := ""
var name_cur := Vector2i(0, 0)
const NAME_ROWS := ["ABCDEFGHIJ", "KLMNOPQRST", "UVWXYZ -'<"]
const NAME_MAX := 12
var create_return := false
var wardrobe_before := {}

var cards := []
var card_i := 0
var card_chars := 0.0
var card_done: Callable

var dnode := { }
var dpages := []
var dpage := 0
var dchars := 0.0
var dchoices := []
var dsel := 0
var dmode := "text"
var tick_n := 0

var tab_i := 0
var j_sel := 0
var toasts := []
var dlg_gap := 0.0 # between the answers and the words they answer
var toast_room := 4 # how many fit above the words in a conversation; the rest wait
var warp_t := 0.0
var warp_to := []
var warp_done := false
var end_info := { }
var stars := []
var motes := []

var mus := []
var music_fade: Tween
var music_duck := 0.0
var mus_i := 0
var cur_music := ""
var sfx_pool := []
var sfx_i := 0
var streams := { }



func _init() -> void:
	binds.main = self
	cats.main = self
	prod.main = self

func _ready() -> void:
	font = ThemeDB.fallback_font
	nodes = Story.nodes()
	jdata = Story.journal()
	mdata = { }
	_add_missions("", Story.missions())
	for pair in [["sedge", Story.Sedge], ["oum", Story.Oum], ["kiln", Story.Kiln], ["halcyon", Story.Halcyon], ["gala", Story.Gala], ["verdance", Story.Verdance],
			["", Story.Small], ["", Story.Stations], ["earth", Story.Earth], ["", Story.After], ["tessera", Story.Tessera], ["went", Story.Went], ["reach", Story.Reach], ["weekend", Story.Weekend], ["clinker", Story.Clinker], ["harbour", Story.Harbour]]:
		jdata.merge(pair[1].journal())
		if pair[1] != Story.After:
			_add_missions(pair[0], pair[1].missions())
	maps = JSON.parse_string(FileAccess.get_file_as_string("res://maps.json"))["maps"]
	cats.move_in(maps)
	nodes.merge(cats.nodes())
	prod.move_in(maps)
	Story.Home.move_in(maps)
	nodes.merge(prod.nodes())
	ties.move_in(maps)
	nodes.merge(ties.nodes())
	jdata.merge(cats.journal())
	_setup_input()
	var qi: Image = Art.quill().get_image()
	qi.resize(qi.get_width() * 5, qi.get_height() * 5, Image.INTERPOLATE_NEAREST)
	tex["quill"] = ImageTexture.create_from_image(qi)
	_make_player()
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for i in 110:
		stars.append([rng.randf() * 640.0, rng.randf() * 400.0, rng.randf()])
	for i in 26:
		motes.append([rng.randf() * 320.0, rng.randf() * 200.0, rng.randf()])
	world = WorldNode.new()
	world.main = self
	world.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ground = Polygon2D.new()
	ground_mat = ShaderMaterial.new()
	ground_mat.shader = preload("res://ground.gdshader")
	ground.material = ground_mat
	ground.show_behind_parent = true
	world.add_child(ground)
	life.setup(self)
	sounds.setup(self)
	add_child(world)
	var layer := CanvasLayer.new()
	add_child(layer)
	ui = UINode.new()
	ui.main = self
	ui.size = Vector2(640, 400)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	opening.setup(self, layer)
	layer.add_child(ui)
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.volume_db = -60
		add_child(p)
		mus.append(p)
	for i in 10:
		var p2 := AudioStreamPlayer.new()
		add_child(p2)
		sfx_pool.append(p2)
	tune = AudioStreamPlayer.new()
	add_child(tune)
	under = AudioStreamPlayer.new()
	add_child(under)
	sim_build = OS.has_feature("sim") or OS.get_environment("ENVOY_SIM") != ""
	for i in SLOTS:
		_recover_chapters(i)
	_set_slot(0)
	_load_settings()
	_boot_extras()
	_new_state()
	if intro == null: # otherwise the tune waits for the studio's own
		_music("title")
	if OS.get_environment("ENVOY_TEST") != "":
		var t = load("res://tests.gd").new()
		t.main = self
		add_child(t)

# Each mission remembers the world it belongs to ("w"), so the game can tell
# which ones the place you are in is about, and settle them when you leave.
# Files that cover several places name the world on each mission themselves.
func _add_missions(world: String, ms: Dictionary) -> void:
	for id in ms:
		var m: Dictionary = ms[id]
		if not m.has("w"):
			m["w"] = world
		mdata[id] = m

func _act(action: String, keys: Array, buttons: Array, axes: Array = []) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.45)
	for k in keys:
		var e := InputEventKey.new()
		e.physical_keycode = k
		e.device = -1
		InputMap.action_add_event(action, e)
	for b in buttons:
		var e2 := InputEventJoypadButton.new()
		e2.button_index = b
		e2.device = -1 # any controller, whatever number it has come back as
		InputMap.action_add_event(action, e2)
	for a in axes:
		var e3 := InputEventJoypadMotion.new()
		e3.axis = a[0]
		e3.axis_value = a[1]
		e3.device = -1
		InputMap.action_add_event(action, e3)

func _setup_input() -> void:
	# Either stick, so that the whole game can be played with either hand.
	_act("left", [], [JOY_BUTTON_DPAD_LEFT], [[JOY_AXIS_LEFT_X, -1.0], [JOY_AXIS_RIGHT_X, -1.0]])
	_act("right", [], [JOY_BUTTON_DPAD_RIGHT], [[JOY_AXIS_LEFT_X, 1.0], [JOY_AXIS_RIGHT_X, 1.0]])
	_act("up", [], [JOY_BUTTON_DPAD_UP], [[JOY_AXIS_LEFT_Y, -1.0], [JOY_AXIS_RIGHT_Y, -1.0]])
	_act("down", [], [JOY_BUTTON_DPAD_DOWN], [[JOY_AXIS_LEFT_Y, 1.0], [JOY_AXIS_RIGHT_Y, 1.0]])
	binds.apply()

var _blank_tex: Texture2D = null

func _img(path: String) -> Texture2D:
	if not tex.has(path):
		var t = load("res://hd/" + path) if ResourceLoader.exists("res://hd/" + path) else null
		if t == null:
			if _blank_tex == null:
				var im := Image.create(4, 4, false, Image.FORMAT_RGBA8)
				im.fill(Color(0, 0, 0, 0))
				_blank_tex = ImageTexture.create_from_image(im)
			t = _blank_tex
			push_warning("missing image: " + path)
		tex[path] = t
	return tex[path]

func _has_her() -> bool:
	return ResourceLoader.exists("res://hd/figs/ev_f.png") and ResourceLoader.exists("res://hd/face/ev_f.jpg")

func _hero() -> String:
	return "ev_f" if int(look.get("avatar", 0)) == 1 and _has_her() else "ev"

var cached_outfit_choices: Array = []

func _outfit_choices() -> Array:
	if not cached_outfit_choices.is_empty():
		return cached_outfit_choices
	cached_outfit_choices = [STARTER_OUTFITS[0]]
	for i in range(1, STARTER_OUTFITS.size()):
		var prefix := "res://hd/figs/outfit_%s_" % STARTER_OUTFITS[i][1]
		if ResourceLoader.exists(prefix + "m.png") and ResourceLoader.exists(prefix + "f.png"):
			cached_outfit_choices.append(STARTER_OUTFITS[i])
	return cached_outfit_choices

func _outfit_index(choices: Array) -> int:
	var id = look.get("outfit", "")
	for i in choices.size():
		if choices[i][1] == id:
			return i
	return 0

func _outfit_name() -> String:
	var choices := _outfit_choices()
	return choices[_outfit_index(choices)][0]

func _cycle_outfit(direction: int) -> void:
	var choices := _outfit_choices()
	look["outfit"] = choices[posmod(_outfit_index(choices) + direction, choices.size())][1]
	_sfx("move", -12)

func _outfit_sheet() -> String:
	var choices := _outfit_choices()
	var id: String = choices[_outfit_index(choices)][1]
	if id.is_empty():
		return _hero()
	return "outfit_%s_%s" % [id, "f" if _hero() == "ev_f" else "m"]

func _player_sheet(needs_suit: bool) -> String:
	return _suit_sheet() if needs_suit else _outfit_sheet()

func _char(n: String) -> Texture2D:
	return _img("figs/%s.png" % n)

func _face(n: String) -> Texture2D:
	return _img("face/%s.jpg" % n)

# The one place that decides which field suit sheet the player wears (creation preview, play, minigames).
func _suit_id() -> String:
	var id := str(look.get("suit_d", ""))
	for sd in SUIT_DESIGNS:
		if sd[1] == id:
			return id
	var i := int(look.get("suit", 0))
	return SUIT_LEGACY[i] if i >= 0 and i < SUIT_LEGACY.size() else SUIT_LEGACY[0]

func _suit_name() -> String:
	var id := _suit_id()
	for sd in SUIT_DESIGNS:
		if sd[1] == id:
			return sd[0]
	return ""

func _suit_sheet() -> String:
	var id := _suit_id()
	return id if ResourceLoader.exists("res://hd/figs/%s.png" % id) else "field_suit"

func _make_player() -> void:
	ptex = Art.player_set(Color(SUITS[clampi(int(look["suit"]), 0, SUITS.size() - 1)][1]), Color(VISORS[look["visor"]][1]), Color(PACKS[look["pack"]][1]))

# Nothing of one save goes along into the next: no news, no half-heard remark, no page left open.
func _leave_behind() -> void:
	toasts = toasts.filter(func(t): return str(t[0]).begins_with("Recovered") or str(t[0]).begins_with("Restored"))
	aside = ""
	aside_who = { }
	aside_gap = 0.0
	banner_t = 0.0
	asked_now = { }
	dnode = { }
	dnode_id = ""
	dterm_id = ""
	talk_src = ""
	serving = ""
	serving_for = ""
	end_world = ""
	music_at = { }
	hud_nw = -1
	for page in ["tab_i", "j_sel", "cx_page", "log_scroll", "jr_tab", "jr_scroll", "jr_key", "gal_i", "gal_tab", "map_exit_i", "travel_i", "photo_cap"]:
		set(page, 0)
	jr_folded = []
	cx_key = ""
	cx_cache = { }
	map_exits_tab = false
	_evening_off()

func _new_state() -> void:
	_leave_behind()
	S = { "j": [], "m": { }, "bg": TRACKS[look["track"]][0], "chapter": 1, "name": pname }
	dlog = []
	shown_loc = ""
	_set_map("dorm", 5.2, 9.0, "d")



func _stream(n: String, ext: String):
	if not streams.has(n):
		var s = load("res://audio/%s.%s" % [n, ext]) if ResourceLoader.exists("res://audio/%s.%s" % [n, ext]) else null
		if ext == "ogg" and s != null:
			s.loop = true
		streams[n] = s
	return streams[n]

# The recordings weren't all made equally loud. This is what each is turned up or
# down by, in decibels, so that going through a door doesn't change the volume.
const MUSIC_TRIM := { "anvil": -2.5, "brink": -1.0, "burrow": -2.0, "choir": -2.0, "clinker": 3.0, "concord": -1.5, "deep": 1.0, "earth": -2.0, "ember": -1.0, "fern": -1.5, "gala": -1.0, "halcyon": -2.0, "harbour": 2.0,
	"hall": -2.5, "hathe": -1.5, "home": 1.5, "lowtide": -1.0, "lume": -1.0, "mags": -3.0, "reach": 3.0, "refuge": 4.5, "ship": -2.0,
	"source": -2.5, "tessera": -1.0, "title": -2.0, "tycho": -1.5, "vault": -1.5, "weekend": 3.5, "went": 4.5, "wild": -2.5 }
# How long a tune plays before it takes a rest, how long the rest is, and how much
# the place itself is turned up while it lasts.
const REST_AFTER := 210.0
const REST_FOR := 34.0
const REST_AMB := 7.0
# A tune come back to within this many seconds picks up where it was left.
const PICK_UP := 240.0

var music_at := { }
var music_t := 0.0
var resting := 0.0

func _music_db(n: String) -> float:
	return -9.0 + float(MUSIC_TRIM.get(n, 0.0))

func _music(n: String) -> void:
	if n == cur_music:
		return
	var now := Time.get_ticks_msec() / 1000.0
	var old: AudioStreamPlayer = mus[mus_i]
	if old.playing and cur_music != "" and resting <= 0.0:
		music_at[cur_music] = [old.get_playback_position(), now]
	cur_music = n
	music_t = 0.0
	resting = 0.0
	_gal_add("music", n)
	if music_fade != null and music_fade.is_valid():
		music_fade.kill()
	mus_i = 1 - mus_i
	var nw: AudioStreamPlayer = mus[mus_i]
	var ms = _stream(n, "ogg")
	if nw.playing:
		nw.stop()
	nw.stream = ms
	nw.volume_db = -30
	if ms != null:
		var from := 0.0
		if ingame and music_at.has(n) and now - float(music_at[n][1]) < PICK_UP:
			from = fmod(float(music_at[n][0]), ms.get_length())
		nw.play(from)
	music_fade = create_tween().set_parallel(true)
	music_fade.tween_property(nw, "volume_db", _music_db(n), 2.0)
	music_fade.tween_property(old, "volume_db", -80.0, 2.2)
	music_fade.chain().tween_callback(old.stop)

# Now and then, while walking about, the tune fades and leaves the place to be
# heard. It starts again from the top, or at once if somebody is spoken to.
func _u_music_rest(d: float) -> void:
	var p: AudioStreamPlayer = mus[mus_i]
	if p.stream == null:
		return
	if resting > 0.0:
		resting -= d
		if resting <= 0.0 or st != St.PLAY or _c("rests") == 0:
			resting = 0.0
			music_t = 0.0
			_fade_music(_music_db(cur_music), 2.5, true)
		return
	if not ingame or _c("rests") == 0:
		return
	music_t += d
	if music_t > REST_AFTER and st == St.PLAY and fx_phase == 0 and cur_amb != "" and _c("amb") > 0:
		resting = REST_FOR
		_fade_music(-60.0, 6.0, false)

func _fade_music(db: float, secs: float, again: bool) -> void:
	if music_fade != null and music_fade.is_valid():
		music_fade.kill()
	var p: AudioStreamPlayer = mus[mus_i]
	mus[1 - mus_i].stop()
	if again:
		p.volume_db = -30
		p.play()
	music_fade = create_tween()
	music_fade.tween_property(p, "volume_db", db, secs)
	if not again:
		music_fade.tween_callback(p.stop)

func _voice(who: String) -> void:
	var w: Array = Story.WHO.get(who, ["", "", 0.0, ""])
	if w[3] == "":
		return
	var now := Time.get_ticks_msec()
	if _c("voice") == 0 or now - voice_last < 95:
		return
	var p: AudioStreamPlayer = _idle_player()
	var vs = _stream("voice_" + w[3], "wav")
	if p == null or vs == null:
		return
	voice_last = now
	if p.stream != vs:
		p.stream = vs
	p.volume_db = -13.0 + _vol_db(_c("voice"))
	p.pitch_scale = clampf(w[2] * randf_range(0.94, 1.07), 0.4, 2.5)
	p.play()

var voice_last := 0

func _load_settings() -> void:
	cfg = CFG_DEF.duplicate()
	binds.restore(null)
	var d := _settings_in(SETTINGS_FILE)
	if d.is_empty(): # cut short by a crash or a flat battery
		d = _settings_in(SETTINGS_FILE + ".bak")
	for k in CFG_DEF:
		if d.has(k):
			cfg[k] = int(d[k])
	binds.restore(d.get("binds"))
	if d.has("voice") and typeof(d["voice"]) == TYPE_BOOL:
		cfg["voice"] = 8 if d["voice"] else 0
	if world != null:
		_apply_cfg()

const SETTINGS_FILE := "user://envoy_settings.json"

func _settings_in(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return { }
	var parser := JSON.new() # quiet about a file that isn't whole
	return parser.data if parser.parse(FileAccess.get_file_as_string(path)) == OK and parser.data is Dictionary else { }

# The new settings are whole and on disk before they take the place of the old ones,
# and the old ones stay behind as a spare.
func _write_settings() -> bool:
	var dir := DirAccess.open("user://")
	if dir == null or dir.dir_exists(SETTINGS_FILE):
		return false
	var all := cfg.duplicate()
	all["binds"] = binds.save()
	var txt := JSON.stringify(all)
	var tmp := SETTINGS_FILE + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(txt)
	f.close()
	if FileAccess.get_file_as_string(tmp) != txt:
		return false
	if not _settings_in(SETTINGS_FILE).is_empty():
		dir.copy(SETTINGS_FILE, SETTINGS_FILE + ".bak")
	return dir.rename(tmp, SETTINGS_FILE) == OK

func _save_settings() -> void:
	if _write_settings():
		return
	if not toasts.any(func (t): return str(t[0]).begins_with("Settings not saved")):
		toasts.append(["Settings not saved. Check space and permissions.", 6.0])

# A sound at a given pitch, in half-steps from the one recorded.
func _pitched(n: String, half: int, db: float = -6.0) -> void:
	var p: AudioStreamPlayer = _idle_player()
	var ss = _stream(n, "wav")
	if p == null or ss == null or vol_sound == 0:
		return
	p.stream = ss
	p.volume_db = db + _vol_db(vol_sound)
	p.pitch_scale = pow(2.0, half / 12.0)
	p.play()

# A tune an activity is played along to. It has a player of its own, so that it
# can stop when the game is paused and take up again on the same beat.
var tune: AudioStreamPlayer

# Keeps an activity's clock and the recording together, and answers with the time
# as it is heard. With no sound to go by, the clock is right.
func tune_sync(n: String, at: float, d: float) -> float:
	var loud := maxi(vol_music, vol_sound)
	var ss = _stream(n, "ogg")
	if ss == null or loud == 0:
		return at
	if tune.stream != ss:
		ss.loop = false
		tune.stream = ss
		tune.volume_db = _vol_db(loud) - 3.0
		tune.stream_paused = false
		tune.play(at)
		return at
	if not tune.playing:
		return at
	var heard := tune.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
	var gap := heard - at
	if absf(gap) > 0.3:
		tune.seek(at)
		return at
	return at + clampf(gap * 0.15, -d * 0.6, d * 0.6)

# Two sounds that go round and round, one behind the other, each as loud as it is
# told to be from 0 to 1. For an activity that is about finding one in the other.
var under: AudioStreamPlayer

func tune_pair(behind: String, lo: float, front: String, hi: float) -> void:
	var loud := maxi(vol_music, vol_sound)
	for q in [[under, behind, lo], [tune, front, hi]]:
		var p: AudioStreamPlayer = q[0]
		var ss = _stream(q[1], "ogg")
		if ss == null:
			continue
		p.volume_db = -80.0 if loud == 0 else _vol_db(loud) - 3.0 + linear_to_db(clampf(q[2], 0.0001, 1.0))
		if p.stream != ss:
			ss.loop = true
			p.stream = ss
			p.stream_paused = false
			p.play()

func _tune_care() -> void:
	if tune.stream == null and under.stream == null:
		return
	var there := st == St.MINI or (st in [St.PAUSE, St.OPTIONS, St.INFO] and pause_back == St.MINI)
	if not there or mini.done or mini.phase == "intro":
		for p in [tune, under]:
			p.stop()
			p.stream = null
	else:
		tune.stream_paused = st != St.MINI
		under.stream_paused = st != St.MINI

func _idle_player() -> AudioStreamPlayer:

	for i in sfx_pool.size():
		var q: AudioStreamPlayer = sfx_pool[(sfx_i + i) % sfx_pool.size()]
		if not q.playing:
			sfx_i = (sfx_i + i + 1) % sfx_pool.size()
			return q
	return null

func _sfx(n: String, db: float = -6.0) -> void:
	var p: AudioStreamPlayer = _idle_player()
	var ss = _stream(n, "wav")
	if p == null or ss == null or vol_sound == 0:
		return
	if p.stream != ss:
		p.stream = ss
	var ui_sound := n in ["move", "tick", "ok", "back"]
	p.volume_db = db + _vol_db(vol_sound) - (2.0 if ui_sound else 0.0)

	p.pitch_scale = randf_range(0.95, 1.06) if (ui_sound and not fx_off) else 1.0
	p.play()



func _set_map(id: String, tx: float, ty: float, face: String) -> void:
	hud_show = 6.0
	talk_src = ""
	map_id = id
	Story.Den.remember(S) # the games table fills up as the journey goes, not only when a save is opened
	M = maps[id]
	ppos = Vector2(tx * TS, ty * TS)
	facing = face
	qpos = ppos + Vector2(-22, -34)
	aside = ""
	actors = []
	var ents: Array = M["ents"].map(func(e0): return Story.Leaving.ent(S, e0)) + Story.Leaving.extra(S, id) if S.has("lv") else M["ents"]
	for e0 in ents:
		var e: Dictionary = Story.After.rv_ent(S, id, e0)
		var a := { "e": e, "pos": Vector2(float(e["x"]) * TS, float(e["y"]) * TS), "face": e.get("face", "d"), "t": randf() * 3.0, "walk": 0.0 }
		a["home"] = a["pos"]
		a["target"] = a["pos"]
		actors.append(a)
	near = null
	door_cd = 0.3
	cam_look = Vector2.ZERO
	marks = { }
	mark_t = 0.0
	obj = { }
	if S.has("j") and not sim_mode:
		var vd: Dictionary = S.get("vis", { })
		vd[id] = 1
		S["vis"] = vd
		if id == "ship":
			_quills_log()
	_map_mood()
	_lay_ground()
	life.enter()
	cats.enter()
	prod.enter()
	if str(M["name"]) != banner_s:
		banner_s = str(M["name"])
		banner_t = 3.2
	S["here"] = id
	_tr("map " + id)

# Hands the shader this map: one texel per tile, and the paintings it uses.
func _lay_ground() -> void:
	if ground == null:
		return
	ground.visible = not M.has("bg")
	if M.has("bg"):
		return
	var w := int(M["w"])
	var h := int(M["h"])
	var used: Array[String] = []
	var kinds := PackedFloat32Array()
	kinds.resize(8)
	var rise := PackedFloat32Array()
	rise.resize(8)
	var mat := PackedFloat32Array()
	mat.resize(8)
	var img := Image.create(w, h, false, Image.FORMAT_R8)
	for ty in h:
		for tx in w:
			var ch := _gch(tx, ty)
			var n := used.find(ch)
			if n < 0:
				n = used.size()
				used.append(ch)
				ground_mat.set_shader_parameter("g%d" % n, _img(GT[ch]))
				kinds[n] = 1.0 if ch in BUILT_GROUND else (2.0 if ch in WATER_GROUND else (3.0 if ch == "L" else 0.0))
				rise[n] = 1.0 if ch in "bDWC6" else (2.0 if ch in "tmp7" else (3.0 if ch == "w" else 0.0))
				mat[n] = 1.0 if ch == "W" else 0.0
			img.set_pixel(tx, ty, Color8(n, 0, 0))
	ground_mat.set_shader_parameter("tiles", ImageTexture.create_from_image(img))
	ground_mat.set_shader_parameter("kind", kinds)
	ground_mat.set_shader_parameter("rise", rise)
	ground_mat.set_shader_parameter("mat", mat)
	ground_mat.set_shader_parameter("dims", Vector2i(w, h))
	ground_mat.set_shader_parameter("still", 1.0 if fx_off or _c("flash") == 0 else 0.0)
	ground.polygon = PackedVector2Array([Vector2.ZERO, Vector2(w * TS, 0), Vector2(w * TS, h * TS), Vector2(0, h * TS)])

func _solid_at(tx: int, ty: int) -> bool:
	if tx < 0 or ty < 0 or tx >= int(M["w"]) or ty >= int(M["h"]):
		return true
	return M["solid"][ty * int(M["w"]) + tx] == "1"

func _revisiting() -> bool:
	return Story.After.rv_world(S, map_id) != ""

func _vis(e: Dictionary) -> bool:
	return _cond(e.get("if", ""))

func _zone(a: Dictionary) -> Rect2:
	var e: Dictionary = a["e"]
	if e["kind"] == "npc":
		return Rect2(a["pos"].x - 8, a["pos"].y - 10, 16, 10)
	return Rect2(float(e["x"]) * TS, float(e["y"]) * TS, float(e.get("w", 1)) * TS, float(e.get("h", 1)) * TS)

func _blocked(p: Vector2, ignore = null) -> bool:
	var box := Rect2(p.x - 6, p.y - 6, 12, 6)
	var corners := [box.position, Vector2(box.end.x, box.position.y), Vector2(box.position.x, box.end.y), box.end]
	if M.has("floor"):
		for c in corners:
			var inside := false
			for f in M["floor"]:
				if c.x >= f[0] * TS and c.x <= f[2] * TS and c.y >= f[1] * TS and c.y <= f[3] * TS:
					inside = true
					break
			if not inside:
				return true
	else:
		for c in corners:
			if _solid_at(int(floor(c.x / TS)), int(floor((c.y - 0.01) / TS))):
				return true
	for r in M["rects"]:
		if box.position.x < r[2] * TS and box.end.x > r[0] * TS and box.position.y < r[3] * TS and box.end.y > r[1] * TS:
			return true
	for a in actors:
		if a == ignore:
			continue
		var k: String = a["e"]["kind"]
		if (k == "npc" or k == "gate" or (k == "prop" and not a["e"].has("sy"))) and _vis(a["e"]) and _zone(a).intersects(box):
			return true
	return false

func _cam() -> Vector2:
	var mw: float = float(M["w"]) * TS
	var mh: float = float(M["h"]) * TS
	var c := ppos - Vector2(320, 215) + cam_look + (photo_off if st == St.PHOTO else Vector2.ZERO)
	c.x = clampf(c.x, 0, mw - 640) if mw > 640 else (mw - 640) / 2.0
	c.y = clampf(c.y, 0, mh - 400) if mh > 400 else (mh - 400) / 2.0
	return (c * 2.0).round() / 2.0

func warp(id: String, tx: float, ty: float, face: String) -> void:
	warp_to = [id, tx, ty, face]
	warp_t = 0.0
	warp_done = false
	var lc := str(S.get("loc", ""))
	warp_travel = (not fx_off) and (not sim_mode) and lc != "" and lc != "space" and lc != shown_loc
	st = St.WARP
	_sfx("door", -8)



# Escape pauses while something is going on, and steps back everywhere else.
func _esc_pauses() -> bool:
	return st in [St.PLAY, St.DIALOG, St.CARDS] or (st == St.MINI and mini.phase != "intro")

# A button being pressed again and again to get through something shouldn't also answer
# the screen that comes up in the middle of it, where the same button starts, quits or skips.
# It's too soon for the first moment, and for as long as the pressing goes on, within reason.
const BREATH := 0.45
const BREATH_MOST := 1.5
var press_gap := 9.0 # since the press before this one
var hush_t := 9.0 # since a small game ended and said how it went

func _too_soon(since: float) -> bool:
	return not fx_off and (since < BREATH or since < BREATH_MOST and press_gap < BREATH)

func _just(a: String) -> bool:
	if fx_phase != 0:
		return false
	if virt.has(a):
		virt.erase(a)
		return true
	if Input.is_action_just_pressed(a):
		return true

	if a == "pause":
		return _esc_pauses() and Input.is_action_just_pressed("esc")
	if a == "back":
		return not _esc_pauses() and Input.is_action_just_pressed("esc")
	if a == "tabl":
		return (st == St.PLAY and Input.is_action_just_pressed("map")) or (st in [St.DIALOG, St.MAP] and Input.is_action_just_pressed("log" if st == St.DIALOG else "map"))
	if a == "tabr":
		return (st == St.PLAY or st == St.LOG) and Input.is_action_just_pressed("log")
	return false

func _flag(k: String) -> bool:
	var v = S.get(k, false)
	if v is bool:
		return v
	if v is int or v is float:
		return v != 0
	if v is String:
		return v != ""
	return v != null

func _tok(t: String) -> bool:
	var neg := t.begins_with("!")
	if neg:
		t = t.substr(1)
	var r := false
	if ">=" in t:
		var a := t.split(">=")
		r = int(S.get(a[0], 0)) >= int(a[1])
	elif "==" in t:
		var a2 := t.split("==")
		r = str(S.get(a2[0], "")) == a2[1]
	else:
		r = _flag(t)
	return r != neg

func _cond(c) -> bool:
	if c == null or c == "":
		return true
	for part in str(c).split("&"):
		var ok := false
		for alt in part.split("|"):
			if _tok(alt.strip_edges()):
				ok = true
				break
		if not ok:
			return false
	return true

var way_plain := false # nothing turns up between places (the tests that count on it)
func _apply(effects: Array) -> void:
	for e in effects:
		var s: String = e
		if s.begins_with("j:"):
			var id := s.substr(2)
			S[id] = true
			if not S["j"].has(id):
				S["j"].append(id)
				toasts.append(["Codex: " + jdata[id]["title"], 3.5])
				_nw(id)
				_sfx("journal", -10)
		elif s.begins_with("mus:"):
			_music(s.substr(4))
		elif s == "tally:earth":
			Story.Earth.tally(S)
		elif s == "tally:way":
			if sim_mode or way_plain:
				S["wy_now"] = "" # a plain journey, the same every time
			else:
				Story.Way.pick(S, _cond)
		elif s == "tally:vote":
			Story.Earth.vote(S)
		elif (s.begins_with("md:") or s.begins_with("m:")) and _revisiting():
			continue
		elif s.begins_with("md:"):
			var id2 := s.substr(3)
			if int(S["m"].get(id2, -1)) != 1:
				S["m"][id2] = 1
				toasts.append(["Mission complete: " + mdata[id2]["title"], 4.0])
				_sfx("sting_done", -9)
				_rumble(0.25, 0.0, 0.18)
		elif s.begins_with("m:"):
			var id3 := s.substr(2)
			# A mission is not handed out once the chance to do it has gone.
			if not S["m"].has(id3) and not (mdata[id3].has("until") and _cond(mdata[id3]["until"])):
				S["m"][id3] = 0
				toasts.append(["New mission: " + mdata[id3]["title"], 4.0])
				_nw(id3)
				_sfx("mission", -10)
		elif "+" in s:
			var a := s.split("+")
			S[a[0]] = int(S.get(a[0], 0)) + int(a[1])
		elif "=" in s:
			var a2 := s.split("=")
			S[a2[0]] = int(a2[1]) if a2[1].is_valid_int() else a2[1]
		else:
			S[s] = true
	if not effects.is_empty():
		mark_t = 0.0 # look again at where the arrow should point
		if not _revisiting():
			_mission_sweep()

func _save_text() -> String:
	return JSON.stringify({ "v": 2, "S": S, "map": map_id, "px": ppos.x, "py": ppos.y, "face": facing, "look": look, "name": pname, "when": int(Time.get_unix_time_from_system()) })

func _chapter_path(i: int, lc: String) -> String:
	return "user://envoy_ch_%d_%s.json" % [i + 1, lc]

func _save() -> bool:
	if sim_mode:
		return true
	S["sl"] = shown_loc
	S["lg"] = dlog.slice(maxi(0, dlog.size() - 30))
	var lc := str(S.get("loc", ""))
	var added := false
	if lc != "" and lc != "space" and not lc.begins_with("r_") and lc.is_valid_filename():
		var sn: Array = S.get("snaps", [])
		var path := _chapter_path(slot, lc)
		# A same-slot replay may revisit a later chapter. Preserve its first visit.
		if not sn.has(lc):
			sn.append(lc)
			S["snaps"] = sn
			added = true
		if _read_json(path) == null and not _commit_save(path, _save_text()):
			if added:
				sn.erase(lc)
			added = false
			if not fail_saves:
				toasts.append(["Chapter replay unavailable. Will retry here.", 4.0])
	if not _commit_save(SAVE_PATH, _save_text()):
		if added:
			S["snaps"].erase(lc)
		_save_failed()
		return false
	saved_t = 1.6
	has_save = true
	slot_name = pname
	_tr("save " + map_id)
	_flush_trace()
	_save_gallery()
	return true

# Writes txt as the save at path without ever losing the last good copy: the text goes to a
# temp file that must read back as a valid save, the old primary becomes the backup, and only
# then does the temp take the primary's place. Returns true only when the new primary reads back.
func _commit_save(path: String, txt: String) -> bool:
	if fail_saves or DirAccess.dir_exists_absolute(path):
		return false
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(txt)
	f.close()
	var dir := DirAccess.open("user://")
	if dir == null or _read_json(tmp) == null:
		if dir != null:
			dir.remove(tmp.get_file())
		return false
	var had := _read_json(path) != null
	var bak_ok := false
	if had:
		bak_ok = dir.copy(path, path + ".bak") == OK and _read_json(path + ".bak") != null
	if dir.rename(tmp, path) != OK:
		# Some systems won't rename over a file. Only clear the old primary when a good backup exists.
		if had and not bak_ok:
			dir.remove(tmp.get_file())
			return false
		dir.remove(path.get_file())
		if dir.rename(tmp, path) != OK:
			if had:
				dir.copy(path + ".bak", path)
			return false
	var installed := _read_json(path) != null
	# Keep the recovery file until both the normal primary and backup are verified.
	if installed and bak_ok and dir.file_exists(path.get_file() + ".old"):
		dir.remove(path.get_file() + ".old")
	return installed

func _save_failed() -> void:
	_tr("save failed")
	for t in toasts:
		if str(t[0]).begins_with("Couldn't save"):
			return
	toasts.append(["Couldn't save. Your last save is unchanged.", 5.0])

func _load() -> bool:
	var source := _read_slot(SAVE_PATH)
	if source.is_empty():
		return false
	var d: Dictionary = source["data"]
	if source["path"] == SAVE_PATH + ".old":
		toasts.append(["Recovered your save after an interrupted replacement", 6.0])
	elif source["path"] == SAVE_PATH + ".bak":
		toasts.append(["Restored from the backup save", 6.0])
	_leave_behind()
	S = d["S"]
	S.merge({"j": [], "m": {}})
	Story.Den.remember(S)
	_settle_missions()
	# Anybody already spoken to, in a save from before they had a page.
	for who in Story.KNOWN:
		if S.get("ppl", { }).has(who) and not S["j"].has(Story.KNOWN[who]):
			S[Story.KNOWN[who]] = true
			S["j"].append(Story.KNOWN[who])
	# Saves from before Noor lent the piece back, with somewhere still to go that needs it.
	if _flag("ea_set") and not S.has("ea_lent") and _cond(Story.Earth.LEND):
		S["ea_lent"] = true
	if str(S.get("tz_out", "")) == "wait" and not S.has("tz_cutting") and _cond(Story.Earth.LEND):
		S["tz_cutting"] = true
	pname = str(d.get("name", S.get("name", "Ev")))
	S["name"] = pname
	var lk = d.get("look", { })
	if not (lk is Dictionary):
		lk = { }
	for k in look.keys():
		if k == "suit_d":
			look[k] = str(lk.get(k, ""))
		elif k == "outfit":
			var value = lk.get(k, "")
			look[k] = value if value is String else ""
		else:
			look[k] = int(lk.get(k, 0))
	_make_player()
	_set_map(d["map"], 0.0, 0.0, d.get("face", "d"))
	ppos = Vector2(d["px"], d["py"])
	qpos = ppos + Vector2(-24, -36)
	shown_loc = str(S.get("sl", S.get("loc", "")))
	last_when = int(d.get("when", 0))
	dlog = S.get("lg", [])
	banner_t = 0.0
	_objective_target()
	_tr("load slot %d" % (slot + 1))
	return true

func _rect_dist(r: Rect2, p: Vector2) -> float:
	var dx: float = maxf(maxf(r.position.x - p.x, 0.0), p.x - r.end.x)
	var dy: float = maxf(maxf(r.position.y - p.y, 0.0), p.y - r.end.y)
	return Vector2(dx, dy).length()



# A stick that rests a little off centre would walk the ambassador about all night. A thumb is never
# perfectly still, so one that leans a little and hasn't moved at all for eight seconds hasn't got a
# thumb on it. Holding a direction right over is never stopped, however long it goes on.
const RESTING := 8.0
const LEAN := 0.65
var sat := { } # "pad:stick" -> [where it was, how long it has been exactly there]

func _still(d: float) -> void:
	var idle := false
	var held := false
	for pad in Input.get_connected_joypads() if joys.is_empty() else joys:
		for i in 2:
			var s := Vector2(Input.get_joy_axis(pad, JOY_AXIS_RIGHT_X if i else JOY_AXIS_LEFT_X), Input.get_joy_axis(pad, JOY_AXIS_RIGHT_Y if i else JOY_AXIS_LEFT_Y))
			var q: Array = sat.get_or_add("%d:%d" % [pad, i], [s, 0.0])
			if s.distance_to(q[0]) > (0.015 if q[1] < RESTING else 0.12):
				q[0] = s
				q[1] = 0.0
			else:
				q[1] += d
			if s.length() < 0.2:
				continue
			if q[1] >= RESTING and s.length() < LEAN:
				idle = true
			else:
				held = true
	if not idle or held:
		return
	for a in ["left", "right", "up", "down"]:
		if not Input.is_action_pressed(a):
			continue
		var pressed := false
		for e in InputMap.action_get_events(a):
			if e is InputEventKey:
				pressed = pressed or Input.is_physical_key_pressed(e.physical_keycode)
			elif e is InputEventJoypadButton:
				for pad in Input.get_connected_joypads() if joys.is_empty() else joys:
					pressed = pressed or Input.is_joy_button_pressed(pad, e.button_index)
		if not pressed:
			Input.action_release(a)

var joys := [] # tests only: controllers to listen to, where there's no real one

func _process(d: float) -> void:
	_still(d)
	_hud_frame(d)
	time += d
	if st != St.PLAY:
		way_on = false
	if pointer_t > 0.0:
		pointer_t -= d
		if pointer_t <= 0.0:
			_pointer(false)
	beat = Time.get_ticks_msec()
	_wake_check()
	for i in toasts.size():
		# News waits until there's somewhere for it to be read. What's only true now doesn't.
		if toasts[i].size() > 2 or (_toasts_shown() and i < (toast_room if st == St.DIALOG else 4)):
			toasts[i][1] -= d
	toasts = toasts.filter(func (t): return t[1] > 0)
	saved_t = maxf(0.0, saved_t - d)
	banner_t = maxf(0.0, banner_t - d)
	photo_msg = maxf(0.0, photo_msg - d)
	if st == St.PLAY:
		obj_show_t = maxf(0.0, obj_show_t - d)
	if fx_phase != 0:
		_u_fx(d)
	if not notices.is_empty() and st == St.TITLE and fx_phase == 0 and confirm.is_empty():
		var nl: Array = notices.pop_front()
		_note(nl, St.TITLE)
	match st:
		St.OPTIONS: _u_options()
		St.INFO: _u_info()
		St.TITLE: _u_title()
		St.CREATE: _u_create()
		St.CARDS: _u_cards(d)
		St.PLAY: _u_play(d)
		St.DIALOG: _u_dialog(d)
		St.CODEX: _u_codex()
		St.PAUSE: _u_pause()
		St.WARP: _u_warp(d)
		St.SUMMARY: _u_summary()
		St.SAVES: _u_saves()
		St.LOG: _u_log()
		St.MAP: _u_map()
		St.JOURNEY: _u_journey()
		St.GALLERY: _u_gallery()
		St.PHOTO: _u_photo(d)
		St.ROLL: _u_roll(d)
		St.NOTE: _u_note(d)
		St.MENU: _u_menu()
		St.JOT: _u_jot()
		St.BINDS: binds.update(d)
		St.OPEN: _u_open(d)
		St.MINI:
			if mini.phase != "intro" and not mini.done and _just("pause"):
				_open_pause(St.MINI)
			elif mini.update(d):
				if mini.cancelled:
					# Cancel on the intro is not an attempt or a skip.
					var at_table := mini_next == "den"
					mini_next = ""
					_evening_off()
					st = St.PLAY
					if at_table: # there's still the rest of the table
						start_dialog("den_hub")
				else:
					if mini_next == "den":
						# At the games table: a game, and nothing that the journey turns on.
						mini_next = _den_after()
					else:
						S["mg_" + mini.kind] = mini.result
						if not sim_mode:
							Story.Den.keep(S, mini.kind, mini.points)
					nodes["_mg"] = { "who": "odile" if sim_mode else "sys", "t": mini.summary, "to": mini_next }
					start_dialog("_mg")
					hush_t = 0.0
	press_gap = 0.0 if Input.is_action_just_pressed("ok") or Input.is_action_just_pressed("back") else press_gap + d
	_u_talk_motion(d)
	if st != prev_st:
		prev_st = st
		st_t = 0.0
	st_t += d
	var ez := 1.0 if (fx_off or not (st in [St.OPTIONS, St.INFO, St.SAVES, St.LOG, St.MAP, St.JOURNEY, St.GALLERY, St.MENU, St.PAUSE, St.CODEX, St.JOT, St.BINDS])) else clampf(st_t / 0.14, 0.0, 1.0)
	ui.self_modulate = Color(1, 1, 1, 0.3 + 0.7 * ez)
	ui.position.y = (1.0 - ez) * 5.0
	if st == St.PLAY:
		ingame = true
		if not fx_off:
			_idle_life(d)
	if st in [St.PLAY, St.DIALOG, St.MINI, St.CODEX] and not sim_mode and S.has("j"):
		S["pt"] = float(S.get("pt", 0.0)) + d
	if st == St.PLAY or st == St.DIALOG:
		_u_actors(d)
		life.tick(d)
		cats.tick(d)
		prod.tick(d)
	if st == St.PLAY:
		mark_t -= d
		if mark_t <= 0.0:
			mark_t = 0.5
			_scan_marks()
			# Looked up even when the arrow is hidden: the "Now:" line names the
			# mission this finds something to do for.
			var aim := _objective_target()
			obj = aim if (_c("compass") == 1 or obj_show_t > 0.0) else { }
			var urgent := _quill_urgent() if fx_phase == 0 else ""
			if urgent != "":
				start_dialog(urgent)
	var want := amb_want if (ingame and not (st in [St.CARDS, St.SUMMARY, St.ROLL, St.MINI, St.TITLE, St.CREATE])) else ""
	if want != cur_amb:
		_amb(want)
	_u_amb(d)
	_u_music_rest(d)
	var bus := AudioServer.get_bus_index("Music")
	if bus >= 0:
		_tune_care()
		var hush := -60.0 if mini.musical() and (st == St.MINI or pause_back == St.MINI and st == St.PAUSE) else 0.0
		music_duck = lerpf(music_duck, -5.0 if st == St.DIALOG else hush, clampf(d * 3.0, 0.0, 1.0))
		AudioServer.set_bus_volume_db(bus, _vol_db(vol_music) + music_duck)
	_u_aside(d)
	var target := ppos + (Vector2(24, -36) if facing == "l" else Vector2(-24, -36))
	if st == St.PLAY and idle_t > 2.5 and not fx_off and _flag("has_quill"):

		var bd := 130.0
		for i in marks:
			if int(i) < actors.size() and actors[i]["e"]["kind"] != "npc":
				var zc: Vector2 = _zone(actors[i]).get_center()
				if zc.distance_to(ppos) < bd:
					bd = zc.distance_to(ppos)
					target = zc + Vector2(0, -28)
	qpos = qpos.lerp(target, clampf(d * 3.5, 0, 1))
	world.visible = st in [St.PLAY, St.DIALOG, St.CODEX, St.PAUSE, St.WARP, St.PHOTO]
	world.position = -_cam()
	world.queue_redraw()
	if world.visible:
		life.lights.queue_redraw()
	hits = []
	opening.update(d)
	ui.queue_redraw()
	if tap_frame >= 0 and Engine.get_process_frames() > tap_frame + 2:
		tap_frame = -1
		virt.erase("ok")


var fx_off := OS.get_environment("ENVOY_TEST") != ""
var fx_phase := 0
var fx_t := 0.0
var fx_hold := 0.2
var fx_beat := 0.0
var fx_mid: Callable = Callable()
var fx_done: Callable = Callable()
var fx_lines: Array = []
var card_in := 9.0
var saved_t := 0.0
var fail_saves := false # tests only: make every save fail
var fail_install := false # tests only: fail a slot replace after the new save has been written and checked
var confirm: Dictionary = { }
var conf_i := 1
var opt_i := 0
var opt_back: int = 0
var menu_keep := 0
var info_title := ""
var info_lines: Array = []
var info_back: int = 0
var rep_t := { }
const TEXT_SPEEDS := [75.0, 150.0, 100000.0]
const TEXT_SPEED_NAMES := ["Normal", "Fast", "Instant"]
const CONTROLS := ["Either stick, D-pad      Move, choose", "A      Talk, look, confirm, next line", "B (hold)      Run", "B      Back; also next line", "X      Codex and missions", "Y      Ask for a hint", "Start      Pause", "L1 / R1      Tabs; other save on title"]
const CREDITS := ["A Myopic Menace game", "Created by Everett", "Story, design and code written with Claude (Anthropic)", "Painted art made with ChatGPT, from the game's art briefs", "Music, voices and sound synthesised for the game", "With Ash, Margot, Magnus, Chip and Alice, as themselves", "", "Made with Godot Engine (godotengine.org), MIT licence.", "Copyright (c) 2014-present Godot Engine contributors.", "Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.", "Godot uses FreeType and other third-party libraries;", "their licences are listed at godotengine.org/license."]

func _fade(mid: Callable, hold: float = 0.15, lines: Array = [], beat: float = 0.0, done: Callable = Callable()) -> void:
	if fx_off:
		if mid.is_valid():
			mid.call()
		if done.is_valid():
			done.call()
		return
	fx_phase = 1
	fx_t = 0.0
	fx_hold = hold
	fx_mid = mid
	fx_lines = lines
	fx_beat = beat
	fx_done = done

func _u_fx(d: float) -> void:
	fx_t += d
	if fx_phase == 1 and fx_t >= 0.4:
		fx_phase = 2
		fx_t = 0.0
		if fx_mid.is_valid():
			fx_mid.call()
	elif fx_phase == 2 and fx_quick and fx_t >= 0.35 and (Input.is_action_just_pressed("ok") or Input.is_action_just_pressed("back")):
		fx_phase = 3
		fx_t = 0.0
		fx_quick = false
		banner_s = str(M.get("name", ""))
		banner_t = 3.2
		obj_show_t = maxf(obj_show_t, 8.0)
	elif fx_phase == 2 and fx_t >= fx_hold:
		fx_quick = false
		fx_phase = 3
		fx_t = 0.0
	elif fx_phase == 3 and fx_t >= 0.5:
		fx_t = 0.0
		fx_phase = 4 if fx_beat > 0.0 else 0
		if fx_phase == 0 and fx_done.is_valid():
			fx_done.call()
	elif fx_phase == 4 and fx_t >= fx_beat:
		fx_phase = 0
		if fx_done.is_valid():
			fx_done.call()

func _fx_alpha() -> float:
	if fx_phase == 1:
		return clampf(fx_t / 0.4, 0.0, 1.0)
	if fx_phase == 2:
		return 1.0
	if fx_phase == 3:
		return 1.0 - clampf(fx_t / 0.5, 0.0, 1.0)
	return 0.0

func _rep(a: String) -> bool:

	if _just(a):
		rep_t[a] = 0.38
		return true
	if fx_phase == 0 and Input.is_action_pressed(a):
		rep_t[a] = float(rep_t.get(a, 0.38)) - get_process_delta_time()
		if rep_t[a] <= 0.0:
			rep_t[a] = 0.11
			return true
	return false

func _vol_db(v: int) -> float:
	return linear_to_db(maxf(float(v), 1.0) / 8.0)

func _apply_volume() -> void:
	var bus := AudioServer.get_bus_index("Music")
	if bus >= 0:
		AudioServer.set_bus_mute(bus, vol_music == 0)
		AudioServer.set_bus_volume_db(bus, _vol_db(vol_music) + music_duck)

func _ask(text: String, yes: Callable, no: Callable = Callable()) -> void:
	virt.clear()
	hits.clear()
	confirm = { "t": text, "yes": yes }
	conf_no = no
	conf_i = 1

func _u_confirm() -> bool:
	if confirm.is_empty():
		return false
	if _just("left") or _just("right") or _just("up") or _just("down"):
		conf_i = 1 - conf_i
		_sfx("move", -12)
	if _just("back"):
		virt.clear()
		confirm = { }
		_sfx("back", -10)
	elif _just("ok"):
		var y: Callable = confirm["yes"]
		var n: Callable = conf_no
		var go := conf_i == 0
		virt.clear()
		confirm = { }
		_sfx("ok")
		if go:
			y.call()
		elif n.is_valid():
			n.call()
	return true

func _open_options(back: int) -> void:
	opt_i = 0
	set_page = 0
	menu_keep = menu_i
	opt_back = back
	st = St.OPTIONS

var info_src := Callable() # when set, the info lines are rebuilt every frame (they name the live input device)

func _open_info(title: String, lines: Array, back: int, src := Callable()) -> void:
	info_src = src
	info_title = title
	info_lines = lines
	info_back = back
	info_action = Callable()
	info_msg = ""
	menu_keep = menu_i if back != St.OPTIONS else menu_keep
	st = St.INFO

func _u_options() -> void:
	var pg := (1 if _just("tabr") else 0) - (1 if _just("tabl") else 0)
	if pg != 0:
		set_page = (set_page + pg + SET_PAGES.size()) % SET_PAGES.size()
		opt_i = 0
		_sfx("move", -12)
		return
	var rows := _set_rows()
	var n := rows.size()
	if _rep("down"):
		opt_i = (opt_i + 1) % n
		_sfx("move", -12)
	if _rep("up"):
		opt_i = (opt_i + n - 1) % n
		_sfx("move", -12)
	opt_i = mini(opt_i, n - 1)
	var row: Array = rows[opt_i]
	var key: String = row[0]
	var dx := (1 if _rep("right") else 0) - (1 if _rep("left") else 0)
	var ok := _just("ok")
	if key.begins_with("@"):
		if ok:
			_sfx("ok", -10)
			match key:
				"@back":
					_leave_options()
					return
				"@reset":
					for r in SET_ROWS[SET_PAGES[set_page]]:
						var rk: String = r[0]
						if not rk.begins_with("@"):
							cfg[rk] = CFG_DEF[rk]
					_apply_cfg()
					_save_settings()
				"@binds":
					binds.open()
					st = St.BINDS
					return
				"@controls":
					_open_info("Controls", _controls(), St.OPTIONS, _controls)
					return
				"@howto":
					_open_info("How to play", _howto(), St.OPTIONS, _howto)
					return
	else:
		var slider: bool = row[2] is int
		var cnt: int = int(row[2]) if slider else (row[2] as Array).size()
		var v := _c(key)
		if ok:
			v = (v + 1) % cnt
		elif dx != 0:
			v = clampi(v + dx, 0, cnt - 1) if slider else (v + dx + cnt) % cnt
		if v != _c(key):
			var was := [binds.button("ok"), binds.button("back")]
			cfg[key] = v
			if key == "swap" and not binds.pad.is_empty():
				binds.pad["ok"] = was[1]
				binds.pad["back"] = was[0]
			_apply_cfg()
			if key == "win":
				_apply_win()
			_save_settings()
			_sfx("ok", -10)
			if key == "voice":
				voice_last = 0
				_voice("pim")
	if _just("back") or _just("pause"):
		_leave_options()

func _d_options(c: CanvasItem) -> void:
	_scene(c, "space_transit", 0.5)
	_ctxt(c, 46, "Settings", 22, C_TEXT)
	var x := 324.0
	for p in SET_PAGES:
		x -= (font.get_string_size(p, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 30.0) / 2.0
	c.draw_string(font, Vector2(x - 46, 77), _gl("L1"), HORIZONTAL_ALIGNMENT_RIGHT, 32, 12, C_DIM)
	for i in SET_PAGES.size():
		var w: float = font.get_string_size(SET_PAGES[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 22
		if i == set_page:
			_box(c, Rect2(x, 60, w, 24), C_AMBER)
		_txt(c, Vector2(x + 11, 77), SET_PAGES[i], 14, C_INK if i == set_page else C_DIM)
		x += w + 8
	_txt(c, Vector2(x + 6, 77), _gl("R1"), 12, C_DIM)
	var rows := _set_rows()
	var step := minf(28.0, 248.0 / rows.size())
	_panel(c, Rect2(120, 92, 400, 14 + rows.size() * step))
	for i in rows.size():
		var row: Array = rows[i]
		var sel := i == opt_i
		var y := 118.0 + i * step
		var key: String = row[0]
		_hit(Rect2(126, y - 19, 388, step - 2.0), "opt", i)
		if sel:
			_ebar(c, "opt", Rect2(126, y - 19, 388, step - 2.0), Color(1, 1, 1, 0.08))
		_txt(c, Vector2(144, y), row[1], 15, C_AMBER if sel else C_TEXT)
		if key.begins_with("@"):
			if key in ["@binds", "@controls", "@howto"]: # opens a page of its own
				c.draw_string(font, Vector2(330, y), ">", HORIZONTAL_ALIGNMENT_CENTER, 180, 15, C_AMBER if sel else C_DIM)
			continue
		if row[2] is int:
			var v := _c(key)
			for k in 10:
				c.draw_rect(Rect2(348 + k * 13, y - 11, 10, 10), (C_AMBER if sel else C_TEAL) if k < v else Color(1, 1, 1, 0.12))
			_txt(c, Vector2(486, y), ("%d" % v) if v > 0 else "off", 13, C_TEXT if sel else C_DIM)
		else:
			var opts: Array = row[2]
			var lab: String = opts[clampi(_c(key), 0, opts.size() - 1)]
			c.draw_string(font, Vector2(330, y), ("<  %s  >" % lab) if sel else lab, HORIZONTAL_ALIGNMENT_CENTER, 180, 15, C_TEXT if sel else C_DIM)
	_ctxt(c, 370, str(SET_ABOUT.get(rows[opt_i][0], "")), 12, C_TEAL)
	_btns(c, 387, [["A", "Select" if str(rows[opt_i][0]).begins_with("@") else "Change"], ["B", "Back"]], "%s / %s: page" % [_gl("L1"), _gl("R1")])

func _u_info() -> void:
	if info_action.is_valid() and _just("ok"):
		_sfx("ok", -10)
		info_action.call()
		return
	if _just("back") or _just("ok") or _just("pause"):
		_sfx("back", -10)
		if info_back != St.OPTIONS and info_back != St.MENU:
			menu_i = menu_keep
		st = info_back

func _d_info(c: CanvasItem) -> void:
	_scene(c, "space_transit", 0.5)
	if info_src.is_valid():
		info_lines = info_src.call()
	_ctxt(c, 46, info_title, 22, C_TEXT)
	var step := minf(23.0, 250.0 / maxi(1, info_lines.size()))
	_panel(c, Rect2(36, 70, 568, 34 + info_lines.size() * step))
	for i in info_lines.size():
		var ln: String = info_lines[i]
		if ln.contains("      "):
			var parts := ln.split("      ")
			_txt(c, Vector2(84, 100 + i * step), parts[0], 14, C_AMBER)
			_txt(c, Vector2(224, 100 + i * step), parts[1], 14, C_TEXT)
		else:
			_ctxt(c, 100 + i * step, ln, 14, C_TEXT)
	if info_msg != "":
		_ctxt(c, 364, info_msg, 12, C_TEAL)
	_btns(c, 384, ([["A", "Save report"]] if info_action.is_valid() else []) + [["B", "Back"]])

func _title_items() -> Array:
	if sim_build:
		return ["Training Simulator", "Quit"]
	if has_save:
		return ["Continue", "New Game", "Load Game", "Settings", "Extras", "Quit"]
	if _any_save():
		return ["New Game", "Load Game", "Settings", "Extras", "Quit"]
	return ["New Game", "Settings", "Extras", "Quit"]

func _nav(n: int) -> void:
	if _rep("down"):
		menu_i = (menu_i + 1) % n
		_sfx("move", -12)
	if _rep("up"):
		menu_i = (menu_i + n - 1) % n
		_sfx("move", -12)

func _u_title() -> void:
	if _u_confirm():
		return
	if not opening.ready() and not fx_off:
		if _just("ok") or _just("back") or _just("pause"):
			opening.hurry()
		return
	var items := _title_items()
	_nav(items.size())
	menu_i = mini(menu_i, items.size() - 1)
	if _just("ok"):
		_sfx("ok")
		match items[menu_i]:
			"Settings":
				_open_options(St.TITLE)
			"Extras":
				_open_extras()
			"Continue":
				_continue_game()
			"Load Game":
				_open_saves("load")
			"Training Simulator":
				sim_mode = true
				S = { "j": [], "m": { }, "bg": "xeno", "sim": true, "seen_campus": true }
				_set_map("sim", 12.0, 13.6, "u")
				st = St.PLAY
				_music("ship")
				start_dialog("sim_intro")
			"New Game":
				_open_saves("new")
			"Quit":
				_ask("Quit Envoy?", func (): _quit())

func _name_add(ch: String) -> void:
	if name_buf.length() >= NAME_MAX:
		_sfx("back", -10)
		return
	var prev := name_buf.substr(name_buf.length() - 1) if name_buf.length() > 0 else " "
	if ch == " " and (name_buf == "" or prev == " "):
		return
	name_buf += ch if (prev == " " or prev == "-" or prev == "'") else ch.to_lower()
	_sfx("tick", -10)

func _name_done() -> void:
	var t := name_buf.strip_edges()
	if t == "":
		_sfx("back", -10)
		return
	pname = t
	S["name"] = pname
	name_edit = false
	_sfx("ok")
	if pname.to_lower() == "megan" and not megan_shown and not create_return:
		megan_shown = true
		_note(["Megan,", "", "I love you so much. You mean the world to me.", "", "There were a lot of choices in this game that I built", "specifically for you, in hopes that you enjoy them.", "", "Ev"], St.CREATE)

func _u_name() -> void:
	var w := 10
	if Engine.get_process_frames() - kb_frame <= 1:
		return
	# Back rubs out a letter; with nothing left to rub out, it steps back to the
	# character screen, and from there to the title.
	if name_buf == "" and _just("back"):
		_sfx("back", -10)
		name_edit = false
		return
	if _just("journal"):
		_name_add(" ")
	if _rep("right"):
		name_cur.x = (name_cur.x + 1) % w
		_sfx("move", -12)
	if _rep("left"):
		name_cur.x = (name_cur.x + w - 1) % w
		_sfx("move", -12)
	if _rep("down"):
		name_cur.y = (name_cur.y + 1) % 4
		_sfx("move", -12)
	if _rep("up"):
		name_cur.y = (name_cur.y + 3) % 4
		_sfx("move", -12)
	if _just("back"):
		if name_buf.length() > 0:
			name_buf = name_buf.substr(0, name_buf.length() - 1)
			_sfx("move", -12)
	if _just("pause"):
		_name_done()
		return
	if _just("ok"):
		if name_cur.y == 3:
			_name_done()
			return
		var ch: String = NAME_ROWS[name_cur.y][name_cur.x]
		if ch == "<":
			if name_buf.length() > 0:
				name_buf = name_buf.substr(0, name_buf.length() - 1)
				_sfx("move", -12)
		else:
			_name_add(ch)

func _show_cards(c: Array, done: Callable) -> void:
	cards = c
	card_i = 0
	card_in = 0.0
	card_chars = 0
	card_done = done
	st = St.CARDS

func _u_cards(d: float) -> void:
	card_in += d
	if card_in > 0.3 or fx_off:
		card_chars += d * maxf(70.0, TEXT_SPEEDS[text_speed])
	if _just("ok") or _just("back"):
		var full: int = cards[card_i][1].length()
		if card_chars < full:
			card_chars = full
		elif card_i < cards.size() - 1:
			var old_scene: String = str(cards[card_i][2]) if cards[card_i].size() > 2 else ""
			card_i += 1
			card_chars = 0
			if (str(cards[card_i][2]) if cards[card_i].size() > 2 else "") != old_scene:
				card_in = 0.0
			_sfx("tick", -6)
		else:
			card_done.call()
	elif _just("pause"):
		_open_pause(St.CARDS)

func _u_actors(d: float) -> void:
	for a in actors:
		var e: Dictionary = a["e"]
		if e["kind"] != "npc" or int(e.get("wander", 0)) == 0 or not _vis(e) or a == talking:
			continue
		var to: Vector2 = a["target"]
		if a["pos"].distance_to(to) > 0.5:
			var step: Vector2 = (to - a["pos"]).normalized() * 30.0 * d
			var np: Vector2 = a["pos"] + step
			# Nobody walks into the player, but anybody may walk away.
			var bump: bool = Rect2(np.x - 10, np.y - 12, 20, 14).intersects(Rect2(ppos.x - 6, ppos.y - 6, 12, 6)) and np.distance_to(ppos) < a["pos"].distance_to(ppos)
			if _blocked(np, a) or bump:
				a["target"] = a["pos"]
			else:
				a["pos"] = np
				a["walk"] += d
		else:
			a["walk"] = 0.0
			a["t"] -= d
			if a["t"] <= 0:
				a["t"] = 2.0 + randf() * 4.0
				var dirs := [["r", Vector2(24, 0)], ["l", Vector2(-24, 0)], ["d", Vector2(0, 24)], ["u", Vector2(0, -24)]]
				var pick = dirs[randi() % 4]
				var np2: Vector2 = a["pos"] + pick[1]
				if np2.distance_to(a["home"]) <= int(e["wander"]) * 24.0 + 1.0 and not _blocked(np2, a):
					a["target"] = np2
					a["face"] = pick[0]

func _u_play(d: float) -> void:
	_unstick()
	door_cd = maxf(0.0, door_cd - d)
	var v := Input.get_vector("left", "right", "up", "down")
	if fx_phase != 0:
		v = Vector2.ZERO
		way_on = false
	elif v.length() > 0.1:
		way_on = false
	elif way_on:
		v = _way(d)
		if st != St.PLAY:
			return
	var moving := v.length() > 0.1
	if moving:
		if absf(v.x) > absf(v.y):
			facing = "r" if v.x > 0 else "l"
		else:
			facing = "d" if v.y > 0 else "u"
		var running: bool = (_held("back") or _held("run")) != (_c("run") == 1)
		var step := v * SPEED * (1.5 if running else 1.0) * d
		var prev := ppos
		_step_by(Vector2(step.x, 0))
		_step_by(Vector2(0, step.y))
		if ppos == prev:
			_nudge(v, step.length())
			push_t += d
			if push_t > 0.25:
				push_t = 0.0
				_make_way(v)
		else:
			push_t = 0.0
		walk_t += d
		step_t -= d
		if step_t <= 0 and ppos != prev:
			step_t = 0.21 if running else 0.3
			_sfx(_step_sfx(), -14)
		if _check_doors(v):
			return
	else:
		walk_t = 0.0
		push_t = 0.0
	idle_t = 0.0 if moving else idle_t + d
	cam_look = cam_look.lerp((v.normalized() * 30.0) if moving else Vector2.ZERO, clampf(d * 1.8, 0.0, 1.0))
	near = _nearest()
	if _just("ok") and near != null:
		_sfx("ok", -10)
		_talk_to(near)
	elif _just("journal"):
		j_sel = 0
		codex_back = St.PLAY
		st = St.CODEX
		_sfx("journal", -12)
	elif _just("hint"):
		_hint_menu()
	elif _just("pause"):
		_open_pause(St.PLAY)
	elif _just("tabl"):
		_open_map()
	elif _just("tabr"):
		_open_log(St.PLAY)

# One step, or as much of it as there is room for, so that a wall is always
# walked right up to, whatever the frame rate and however fast the player goes.
func _step_by(s: Vector2) -> void:
	if not _blocked(ppos + s):
		ppos += s
		return
	var part := s * 0.5
	while part.length() > 0.1:
		if not _blocked(ppos + part):
			ppos += part
		part *= 0.5

func _check_doors(v: Vector2) -> bool:
	if door_cd > 0.0:
		return false
	var box := Rect2(ppos.x - 6, ppos.y - 7, 12, 8)
	# A door is reached for a little ahead of the feet: some of them are set so
	# deep in the wall that only the last pixel of floor touches them.
	box = box.expand(box.get_center() + Vector2(signf(v.x) * 9.0 if absf(v.x) > 0.4 else 0.0, signf(v.y) * 7.0 if absf(v.y) > 0.4 else 0.0))
	for a in actors:
		var e: Dictionary = a["e"]
		if e["kind"] == "door" and _zone(a).intersects(box):
			var want: String = e.get("dir", "u")
			var pushing: bool = (want == "u" and v.y < -0.4) or (want == "d" and v.y > 0.4) or (want == "l" and v.x < -0.4) or (want == "r" and v.x > 0.4)
			if not pushing:
				continue
			if _vis(e):
				warp(e["to"], float(e["tx"]), float(e["ty"]), e.get("face", "d"))
				return true
			if e.get("node", "") != "":
				door_cd = 1.0
				start_dialog(e["node"])
				return true
		elif e.get("auto", false) and _vis(e) and _zone(a).intersects(box):
			start_dialog(e["node"])
			return true
	return false

func _nearest():
	var best = null
	var bd := 13.0
	var p := ppos + Vector2(0, -4)
	for a in actors:
		var e: Dictionary = a["e"]
		if e.get("node", "") == "" or e["kind"] == "door" or e.get("auto", false) or not _vis(e):
			continue
		var zone := _zone(a)
		zone.size.y += float(e.get("over", 0)) # somebody on a table is reached across it
		var dd := _rect_dist(zone, p)
		if dd < bd:
			bd = dd
			best = a
	return best

# Things that have changed since the second look at them was written. These are read as they are.
const NO_SECOND := ["alc_5", "alc_5l", "sup_jars2", "sup_set", "sup_set_1", "sup_set_m"]

func _talk_to(a: Dictionary) -> void:
	talk_src = str(a["e"].get("node", ""))
	if a["e"]["kind"] == "npc":
		talking = a
		var dv: Vector2 = ppos - a["pos"]
		if absf(dv.x) > absf(dv.y):
			a["face"] = "r" if dv.x > 0 else "l"
		else:
			a["face"] = "d" if dv.y > 0 else "u"
	var sn: Dictionary = S.get("sn", { })
	sn[_leaf(str(a["e"]["node"]))] = 1
	S["sn"] = sn
	mark_t = 0.0
	var nid := str(a["e"]["node"])
	if second.has(nid) and a["e"]["kind"] != "npc" and not fx_off and nodes.has(nid) and not _leaf(nid) in NO_SECOND:

		var vc: Dictionary = S.get("vc", { })
		var seen_n := int(vc.get(nid, 0))
		vc[nid] = seen_n + 1
		S["vc"] = vc
		if seen_n % 2 == 1:
			nodes["_2nd"] = { "who": nodes[nid].get("who", "sys"), "t": second[nid], "to": "" }
			start_dialog("_2nd")
			return
	start_dialog(nid)

var how_on := false # how the small game is played, over the pause menu

func _u_pause() -> void:
	if _u_confirm():
		return
	if how_on:
		if _just("back") or _just("ok") or _just("pause"):
			_sfx("back", -10)
			how_on = false
		return
	var items := _pause_items()
	_nav(items.size())
	menu_i = mini(menu_i, items.size() - 1)
	if _just("back") or _just("pause"):
		_sfx("back", -10)
		joy_lost = false
		st = pause_back
		return
	if _just("ok"):
		_sfx("ok", -10)
		joy_lost = false
		match items[menu_i]:
			"Resume":
				st = pause_back
			"How to play":
				how_on = true
			"Leave this activity":
				st = St.MINI
				mini.leave()
			"Save game":
				if _save():
					toasts.append(["Game saved", 3.0])
					st = pause_back
			"Map and travel":
				_open_map()
			"Codex and missions":
				j_sel = 0
				codex_back = St.PAUSE
				st = St.CODEX
			"Journey so far":
				jr_tab = 0
				jr_scroll = 0
				st = St.JOURNEY
			"Conversation log":
				_open_log(St.PAUSE)
			"Photo mode":
				photo_off = Vector2.ZERO
				photo_cap = 0
				photo_msg = 0.0
				st = St.PHOTO
			"Settings":
				_open_options(St.PAUSE)
			"Report a problem":
				_open_report()
			"Leave a note":
				_open_notes()
			"Quit to title":
				# The game was saved as this began, so that's where it carries on.
				_ask("Go back to the title screen? Next time you'll carry on from just before this." if FileAccess.file_exists(SAVE_PATH) else "Go back to the title screen? Nothing has been saved yet, so you'd start again.", _to_title)
			"Save and quit to title":
				var yes := func ():
					if _save():
						_to_title()
					else:
						_ask("The game couldn't be saved. Return to the title without saving?", _to_title)
				_ask("Save and return to the title screen?", yes)

func _u_warp(d: float) -> void:
	warp_t += d
	if warp_t > 0.28 and not warp_done:
		warp_done = true
		_set_map(warp_to[0], warp_to[1], warp_to[2], warp_to[3])
		_music(M["music"])
		if warp_travel:
			shown_loc = str(S.get("loc", ""))
			warp_lines = [str(M["name"]), "Ambassador " + pname]
			banner_t = 0.0
			_sfx("sting_chapter", -10)
			_rumble(0.2, 0.2, 0.3)
	elif warp_travel and warp_t > 0.9 and warp_t < 2.3 and (_just("ok") or _just("back")):
		warp_t = 2.3 # seen it: on with it
	if warp_t > (3.2 if warp_travel else 0.6):
		st = St.PLAY
		if not warp_travel:
			_sfx("door_close", -14)
		warp_travel = false
		_save()
		if not M.has("bg") and not _flag("tip_run") and not sim_mode:
			S["tip_run"] = true
			toasts.append([_run_hint(), 6.0, "run"])
		if map_id == "campus" and not _flag("seen_campus"):
			start_dialog("campus_first")
		elif S.has("lv") and not _flag("lv_said"):
			start_dialog("lv_start")

func start_dialog(id: String) -> void:
	st = St.DIALOG
	asked_now = { }
	_tr("talk " + id)
	_goto(id)

func _end_dialog() -> void:
	_evening_off()
	_mark_after_talk()
	talking = null
	if st == St.DIALOG:
		st = St.PLAY
		_save()

func _goto(id) -> void:
	while true:
		if id == null or id == "":
			_end_dialog()
			return
		if str(id).begins_with("!"):
			_do(str(id).substr(1))
			return
		if str(id) == "den_hub" and evening_owed:
			evening_owed = false
			id = "den_ev"
		if str(id) == "_hint":
			# "Where should I look next?" is asked of Quill in passing as well as
			# from the hint button, so the answer is worked out when it's given.
			nodes["_hint"] = { "who": "quill" if _flag("has_quill") else "sys", "t": Story.hint(S), "to": "" }
		var n = nodes.get(id)
		if n == null:
			push_error("Missing dialogue node: " + str(id))
			_end_dialog()
			return
		if n.has("set"):
			_apply(n["set"])
		if n.has("branch"):
			var nid := ""
			for b in n["branch"]:
				if _cond(b[0]):
					nid = b[1]
					break
			id = nid
			continue
		dnode = n
		if str(n.get("cat", "")) != "":
			cats.greet(str(n["cat"]), n.get("purr", false))
		if n.has("prod"):
			prod.poke(str(n["prod"]))
		break
	var t = dnode.get("t", "")
	dpages = []
	for pg in (t if t is Array else [t]):
		dpages.append(_gtxt(Story.fmt(pg, S)))
	# What it's like outside is for the first time out of the door.
	if str(id).ends_with("_hatch") and dnode.has("ch"):
		if S.has("out_" + str(id)):
			dpages = [_first_sentence(dpages[0])]
		S["out_" + str(id)] = true
	dpage = 0
	dchars = 0
	dmode = "text"
	dnode_id = str(id)
	# Back at a question that has just been asked, with something else to say to it: it's still
	# standing there, so there's no reading it out again.
	if not dpages.is_empty() and asked_now.get(dnode_id, "") == dpages[-1] and _offer():
		_find_terms(dpages[-1])
		return
	_page_start()

func _choices(n: Dictionary) -> Array:
	var out := []
	for c in n.get("ch", []):
		if _cond(c.get("if", "")):
			if str(c["t"]).contains("{"):
				c = c.duplicate()
				c["t"] = _gtxt(Story.fmt(str(c["t"]), S))
			out.append(c)
	return out

# Whatever there is to say to this, if there's anything.
func _offer() -> bool:
	var ch := _choices(dnode)
	if ch.is_empty():
		return false
	dpage = dpages.size() - 1
	dchars = dpages[dpage].length()
	dchoices = ch
	dsel = 0
	dmode = "choice"
	choice_t = 0.0 if fx_off else 0.35
	return true

var asked_now := { } # questions put to the player in this conversation, and how they went

func _dialog_ok() -> void:
	if dmode == "text":
		var full: int = dpages[dpage].length()
		if dchars < full:
			dchars = full
			return
		if dpage < dpages.size() - 1:
			dpage += 1
			dchars = 0
			_page_start()
			return
		if _offer():
			asked_now[dnode_id] = dpages[dpage]
			return
		_goto(dnode.get("to", ""))
	else:
		if choice_t > 0.0:
			return
		var c: Dictionary = dchoices[dsel]
		if _major(c) and not fx_off and not major_ok:
			var yes := func ():
				major_ok = true
				_rumble(0.3, 0.0, 0.15)
				_dialog_ok()
				major_ok = false
			_ask("This is a choice that lasts.\n\n\"%s\"" % str(c["t"]), yes)
			return
		_sfx("ok", -10)
		_log_add("You", str(c["t"]))
		if S.has("j") and not dnode_id.begins_with("_"):
			var ak: Dictionary = S.get("ak", { })
			ak[_ckey(c)] = 1
			S["ak"] = ak
		if c.has("set"):
			_apply(c["set"])
		_goto(c.get("to", ""))

func _u_dialog(d: float) -> void:
	if _u_confirm():
		return
	hush_t += d
	if dpages.is_empty() or dpage >= dpages.size():

		_tr("empty dialogue recovered at " + dnode_id)
		_end_dialog()
		return
	choice_t = maxf(0.0, choice_t - d)
	var before := int(dchars)
	dchars += d * TEXT_SPEEDS[text_speed]
	var full: int = dpages[dpage].length()
	if dmode == "text" and int(dchars) / 4 != before / 4 and dchars < full:
		_voice(dnode.get("who", "sys"))
	if dmode == "choice" and _star_mode():
		for s in [["down", Vector2.DOWN], ["up", Vector2.UP], ["left", Vector2.LEFT], ["right", Vector2.RIGHT]]:
			if _rep(s[0]):
				_star_step(s[1])
	elif dmode == "choice":
		if _rep("down"):
			dsel = (dsel + 1) % dchoices.size()
			_sfx("move", -12)
		if _rep("up"):
			dsel = (dsel + dchoices.size() - 1) % dchoices.size()
			_sfx("move", -12)
	elif _held("tabr"):
		ff_t -= d
		if ff_t <= 0.0:
			ff_t = 0.07
			_dialog_ok()
			return
	elif _c("auto") == 1 and dchars >= full:
		auto_t += d
		if auto_t > 1.2 + full * 0.035:
			_dialog_ok()
			return
	if _too_soon(hush_t) and (_just("ok") or _just("back")):
		pass # still meant for the game that has just ended
	elif _just("ok") or (dmode == "text" and _just("back")):
		_dialog_ok()
	elif _just("tabl"):
		_open_log(St.DIALOG)
	elif _just("pause"):
		_open_pause(St.DIALOG)
	elif _just("hint") and dmode == "text" and dterm_id != "":
		_open_term()

# Three games out of a hat, at the table aboard. Not kept in the save: it's one sitting.
var evening := [] # what's still to come
var evening_done := 0
var evening_won := 0
var evening_owed := false # there's something to say about it before the table comes round again

func _evening_off() -> void:
	evening = []
	evening_done = 0
	evening_owed = false

func _den_after() -> String:
	var k: String = Story.Den.same(mini.kind)
	var on: bool = evening_done > 0 or not evening.is_empty()
	var good := false
	var to := ""
	if mini.twist:
		good = Story.Improved.won(k, mini.result, mini.points)
		to = Story.Improved.after(S, k, good)
		S["den_last"] = k + "+"
	else:
		good = mini.points >= Story.Improved.fair(k, Story.Den.GAMES[k][2])
		Story.Den.keep(S, mini.kind, mini.points)
		to = Story.Den.after(S, mini.kind, mini.points)
	if not on:
		return to
	evening.pop_front()
	evening_done += 1
	evening_won += int(good)
	_evening_next()
	# whatever's said about a record still gets said, on the way back to the hat
	evening_owed = true
	return to if to.ends_with("_w") or to == "den_i_" + k else "den_hub"

func _evening_next() -> void:
	var next: String = "" if evening.is_empty() else str(evening[0])
	nodes["den_ev"] = Story.Improved.between(S, next, Story.Den.GAMES[Story.Improved.trim(next)][0] if next != "" else "", evening_done, evening_won)
	if next == "":
		evening_done = 0

func _do(action: String) -> void:
	talking = null
	if action == "creator":
		create_row = 0
		wardrobe_before = {"look": look.duplicate(), "name": pname}
		create_return = true
		st = St.CREATE
	elif action == "end":
		end_info = Story.ending(S)
		S["launched"] = true
		S["loc"] = "space"
		_close_world("")
		st = St.PLAY
		_save()
		_sfx("launch", -4)
		end_world = ""
		_show_cards(end_info["cards"], func (): st = St.SUMMARY)
	elif action.begins_with("hint:"):
		_hint(int(action.substr(5)))
	elif action.begins_with("end:") and _revisiting():
		_end_dialog()
	elif action.begins_with("end:") and Story.Leaving.begins(S, action.substr(4)):
		# It's decided. First there's the walk back to the ship; going aboard ends it.
		S["lv"] = action.substr(4)
		var at: Array = Story.Leaving.AT[S["lv"]]
		st = St.PLAY
		warp(at[0], at[1], at[2], at[3])
	elif action.begins_with("end:"):
		var world: String = action.substr(4)
		Story.Leaving.over(S)
		end_info = Story.world_ending(world, S)
		S["loc"] = "space"
		S[world + "_done"] = true
		if world in Story.Kept.HEAVY:
			S["star_light"] = "yes" # something lighter is suggested, once
		else:
			S.erase("star_light")
		_close_world(world)
		if not (world in Story.Small.PLACES or world in Story.Stations.PLACES or world in Story.Earth.PLACES or world in Story.Tessera.PLACES or world in Story.Went.PLACES or world in Story.Reach.PLACES or world in Story.Weekend.PLACES or world in Story.Clinker.PLACES or world in Story.Harbour.PLACES):
			S["worlds"] = int(S.get("worlds", 0)) + 1
		st = St.PLAY
		_set_map("ship", 12, 12.2, "u")
		_save()
		_sfx("launch", -4)
		_rumble(0.3, 0.3, 0.4)
		end_world = world
		_show_cards(end_info["cards"], func (): st = St.SUMMARY)
	elif action == "again":
		_do("mini:%s>den" % str(S.get("den_last", "tumble")))
	elif action == "evening":
		_evening_off()
		evening = Story.Improved.hat(S, Story.Den.GAMES.keys())
		evening_won = 0
		_evening_next()
		_goto("den_ev")
	elif action == "evening:on":
		_do("mini:%s>den" % evening[0])
	elif action == "evening:off":
		_evening_off()
		_goto("den_hub")
	elif action.begins_with("mini:"):
		var mk := action.substr(5).split(">")
		mini_next = mk[1] if mk.size() > 1 else ""
		mini.start(mk[0], self)
		st = St.MINI
	elif action == "title":
		_to_title()
	elif action == "qlog":
		_end_dialog()
		tab_i = TABS.find(Story.Log.TAB)
		j_sel = 0
		cx_page = 0
		codex_back = St.PLAY
		st = St.CODEX
	elif action.begins_with("warp:"):
		var a := action.substr(5).split(",")
		st = St.PLAY
		warp(a[0], float(a[1]), float(a[2]), a[3])
	else:
		_end_dialog()





const GT := { "l": "ground/lawn.jpg", "m": "ground/paving_marble.jpg", "p": "ground/paving_plaza.jpg", "w": "ground/water.jpg", "g": "ground/garden_bed.jpg", "d": "ground/ship_deck.jpg",
	"r": "ground/river_water.jpg", "b": "ground/boardwalk.jpg", "u": "ground/mud_bank.jpg", "a": "ground/marsh_grass.jpg", "t": "ground/terrace_stone.jpg",
	"o": "ground/moss_turf.jpg", "v": "ground/gravel_path.jpg", "h": "ground/alpine_heather.jpg", "k": "ground/bare_rock.jpg", "s": "ground/snow.jpg",
	"f": "ground/salt_flat.jpg", "e": "ground/wet_salt.jpg", "c": "ground/shallow_sea.jpg", "y": "ground/shell_path.jpg", "q": "ground/tide_pool_rock.jpg",
	"A": "ground/ash_ground.jpg", "B": "ground/basalt_paving.jpg", "G": "ground/black_glass.jpg", "L": "ground/lava.jpg", "R": "ground/rough_basalt.jpg", "T": "ground/tunnel_floor.jpg",
	"S": "ground/open_sea.jpg", "D": "ground/deck_planks.jpg", "W": "ground/woven_deck.jpg", "X": "ground/deep_water.jpg", "F": "ground/sea_floor.jpg", "K": "ground/kelp_floor.jpg",
	"N": "ground/canyon_sand.jpg", "P": "ground/packed_fairground.jpg", "I": "ground/striped_carpet.jpg", "Z": "ground/sandstone_floor.jpg", "E": "ground/race_track.jpg", "Y": "ground/burrow_clay.jpg",
	"J": "ground/jungle_floor.jpg", "M": "ground/mud.jpg", "O": "ground/moss_carpet.jpg", "H": "ground/shallow_stream.jpg", "C": "ground/camp_decking.jpg", "Q": "ground/glow_moss.jpg",
	"1": "ground/regolith_grey.jpg", "2": "ground/black_dust.jpg", "3": "ground/ice_plain.jpg", "4": "ground/packed_snow.jpg", "5": "ground/rust_ground.jpg", "6": "ground/dock_plating.jpg",
	"7": "ground/jade_paving.jpg", "8": "ground/jade_moss.jpg", "9": "ground/garden_soil.jpg", "0": "ground/tessera_water.jpg", "U": "ground/peak_scree.jpg" }

func _gch(x: int, y: int) -> String:
	if x < 0 or y < 0 or x >= int(M["w"]) or y >= int(M["h"]):
		return M.get("base", "l")
	return M["ground"][y * int(M["w"]) + x]

# Outfit sheets retain their handedness. A third 96 px row, when present,
# supplies an authored second stride rather than mirroring the first stride.
func _walk_sheet_is_outfit(t: Texture2D) -> bool:
	return t.resource_path.get_file().begins_with("outfit_")

# Sheets are painted at two texels to the unit. Everything below counts in units: a
# cell is 96 wide, and 96 or 128 high.
func _sheet_scale(t: Texture2D) -> float:
	return t.get_width() / 384.0

func _walk_sheet_cell(t: Texture2D) -> float:
	var h := t.get_height() / _sheet_scale(t)
	return 96.0 if _walk_sheet_is_outfit(t) or h <= 192.0 else h / 2.0

# One figure from a walking sheet: src is in units.
func _fig(c: CanvasItem, t: Texture2D, dst: Rect2, src: Rect2, col := Color.WHITE) -> void:
	var s := _sheet_scale(t)
	c.draw_texture_rect_region(t, dst, Rect2(src.position * s, src.size * s), col)

func _walk_sheet_row(t: Texture2D, fr: int) -> int:
	if fr == 3 and _walk_sheet_is_outfit(t) and t.get_height() / _sheet_scale(t) == 288.0:
		return 2
	return fr % 2

func _walk_sheet_mirrored(t: Texture2D, face: String, fr: int) -> bool:
	return fr == 3 and face in ["d", "u"] and not _walk_sheet_is_outfit(t) and not NO_FLIP.has(t.resource_path.get_file().get_basename())

# The heaviest and the lightest of the people in the game: drawn larger than their
# sheets, and the second of them never quite touches the ground.
const FIG_SIZE := { "tug_magnificent.png": 1.32, "wick.png": 1.55, "ck_luckily.png": 1.38, "ck_well.png": 1.22, "hb_tuned.png": 1.18, "hb_asyou.png": 1.18, "hb_meanwhile.png": 1.16, "hb_crackle.png": 0.94 }

func _fig_size(t: Texture2D) -> float:
	return float(FIG_SIZE.get(t.resource_path.get_file(), 1.0)) if t else 1.0

# How far above its feet a figure's speech bubble and pointer belong.
func _fig_top(e: Dictionary) -> float:
	if e.get("gfx", "") == "cat":
		return 26.0 * _cs()
	return CH * _cs() * float({ "tug_magnificent": 1.32, "ck_luckily": 1.38, "ck_well": 1.22, "hb_tuned": 1.18, "hb_asyou": 1.18, "hb_meanwhile": 1.16, "hb_crackle": 0.94 }.get(str(e.get("spr", "")), 1.0))

func _draw_char(c: CanvasItem, t: Texture2D, pos: Vector2, face: String, fr: int) -> void:
	# This desk is painted into the room: lower the panel behind its top edge.
	# Leave the shared standing sheets and the scene's interaction anchors alone.
	if map_id == "hearing" and t.resource_path.get_file() in ["hale.png", "okonkwo.png", "lindqvist.png"]:
		var scale := CH * _cs() / 96.0
		_fig(c, t, Rect2(pos.x - 48.0 * scale, pos.y - 53.0 * scale, 96.0 * scale, 53.0 * scale), Rect2(0, 0, 96, 53))
		return

	var k: float = _cs()
	if map_id == "lowtide" and t.resource_path == "res://hd/figs/sennah.png":
		# This pose rests on the council stone; the talk anchor remains on the accessible floor.
		var seated := _img("figs/sennah_seated.png")
		c.draw_texture_rect(seated, Rect2(pos - Vector2(CH / 2.0, CH + 12.0) * k, Vector2(CH, CH) * k), false)
		return
	c.draw_set_transform(pos + Vector2(0, -2), 0.0, Vector2(k, 0.38 * k))
	var size := _fig_size(t)
	for i in 4:
		c.draw_circle(Vector2.ZERO, (12.0 - 2.2 * i) * size, Color(0.04, 0.05, 0.14, 0.10), true, -1.0, true)
	var col: int = { "d": 0, "l": 1, "r": 2, "u": 3 }.get(face, 0)
	var row := _walk_sheet_row(t, fr)
	var flip := _walk_sheet_mirrored(t, face, fr)
	var bob := -1.0 if row != 0 else 0.0
	if t.resource_path.ends_with("/wick.png") and not fx_off:
		bob = sin(time * 1.4) * 2.0

	var breathe: float = 1.0 + (0.012 * sin(time * 2.1 + pos.x * 0.05) if (fr == 0 and not fx_off) else 0.0)
	c.draw_set_transform(pos + Vector2(0, bob), 0.0, Vector2(-k if flip else k, k * breathe) * size)
	var cell := _walk_sheet_cell(t)
	var hh: float = CH * cell / 96.0
	var src := Rect2(col * 96, row * cell, 96, cell)
	life.figure_shadow(c, t, pos, src, Rect2(-CH / 2 * k * size, (-hh + 2) * k * size, CH * k * size, hh * k * size), -1.0 if flip else 1.0)
	c.draw_set_transform(pos + Vector2(0, bob), 0.0, Vector2(-k if flip else k, k * breathe) * size)
	# A soft dark edge, so that nobody pale is lost against pale ground.
	for off in [Vector2(-0.8, 0), Vector2(0.8, 0), Vector2(0, -0.8), Vector2(0, 0.6)]:
		_fig(c, t, Rect2(-CH / 2 + off.x, -hh + 2 + off.y, CH, hh), src, Color(0.04, 0.03, 0.10, 0.34))
	_fig(c, t, Rect2(-CH / 2, -hh + 2, CH, hh), src, life.tint(pos))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# A carpet's woven border. Decks, paving and pools get their edges in ground.gdshader.
func _edge(c: CanvasItem, tx: int, ty: int, ch: String) -> void:
	var at := Vector2(tx, ty) * TS
	var col := Color("d8b877")
	if _gch(tx, ty - 1) != ch:
		c.draw_rect(Rect2(at, Vector2(TS, 2.0)), col)
	if _gch(tx, ty + 1) != ch:
		c.draw_rect(Rect2(at + Vector2(0, TS - 2.0), Vector2(TS, 2.0)), col)
	if _gch(tx - 1, ty) != ch:
		c.draw_rect(Rect2(at, Vector2(2.0, TS)), col)
	if _gch(tx + 1, ty) != ch:
		c.draw_rect(Rect2(at + Vector2(TS - 2.0, 0), Vector2(2.0, TS)), col)

func draw_world(c: CanvasItem) -> void:
	var cam := _cam()
	var view := Rect2(cam, Vector2(640, 400)).grow(8)
	if M.has("bg"):
		_room_under(c)
	else:
		var w := int(M["w"])
		var h := int(M["h"])
		var x0 := maxi(0, int(floor(cam.x / TS)))
		var y0 := maxi(0, int(floor(cam.y / TS)))
		var x1 := mini(w, x0 + 28)
		var y1 := mini(h, y0 + 18)
		for ty in range(y0, y1):
			for tx in range(x0, x1):
				var ch2: String = _gch(tx, ty)
				if not (ch2 in "wg"):
					if ch2 == "I":
						_edge(c, tx, ty, ch2)
					continue
				var px := tx * TS
				var py := ty * TS
				var wd := 3.0 if ch2 == "w" else 2.0
				var col := Color("efe3cc")
				for sd in [[0, -1], [0, 1], [-1, 0], [1, 0]]:
					var o: String = _gch(tx + sd[0], ty + sd[1])
					if o == ch2:
						continue
					var r := Rect2(px, py, TS, wd)
					if sd[1] == 1:
						r = Rect2(px, py + TS - wd, TS, wd)
					elif sd[0] == -1:
						r = Rect2(px, py, wd, TS)
					elif sd[0] == 1:
						r = Rect2(px + TS - wd, py, wd, TS)
					c.draw_rect(r, col)
					var r2 := r
					if sd[1] != 0:
						r2.size.y = 1.0
						if sd[1] == -1:
							r2.position.y += wd - 1.0
					else:
						r2.size.x = 1.0
						if sd[0] == -1:
							r2.position.x += wd - 1.0
					c.draw_rect(r2, Color("c9a561"))
	life.under(c)
	if map_id == "wobs":
		Story.Home.draw(c, S)
	var list := []
	for sp in M["sprites"]:
		var r3 := Rect2(sp["x"], sp["y"], sp["w"], sp["h"])
		if not r3.intersects(view):
			continue
		if int(sp["layer"]) == 0:
			c.draw_texture_rect(_img("spr/%s.png" % sp["img"]), r3, false)
		else:
			list.append([float(sp["sy"]), "spr", _img("spr/%s.png" % sp["img"]), r3, str(sp["img"])])
	for a in actors:
		var e: Dictionary = a["e"]
		if not _vis(e):
			continue
		var pos: Vector2 = a["pos"]
		if e["kind"] == "gate":
			var z := _zone(a)
			var gt := _img("spr/%s.png" % e["img"])
			list.append([z.end.y, "spr", gt, Rect2(z.position.x + z.size.x / 2 - 30, z.end.y - 53, 60, 53)])
		elif e["kind"] == "prop":
			var zp := _zone(a)
			# "sy" (tiles) is for a thing that is on the wall: it is behind anybody standing there.
			list.append([float(e.get("sy", zp.end.y / TS)) * TS, "spr", _img("spr/%s.png" % e["img"]), Rect2(zp.position.x + zp.size.x / 2 - float(e["sw"]) / 2, zp.end.y - float(e["sh"]), float(e["sw"]), float(e["sh"]))])
		elif e.get("gfx", "") == "page":
			var z2 := _zone(a)
			c.draw_set_transform(z2.get_center(), 0.3, Vector2.ONE)
			c.draw_rect(Rect2(-5, -6, 10, 12), Color("f4ecd8"))
			c.draw_rect(Rect2(-3, -3, 6, 1), Color("7a6a58"))
			c.draw_rect(Rect2(-3, 0, 6, 1), Color("7a6a58"))
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif e["kind"] == "npc":
			if e.get("gfx", "") == "quill":
				list.append([pos.y, "quill", pos + Vector2(0, -22 + sin(time * 3.0) * 2.0)])
			elif e.get("gfx", "") == "prod":
				pass # prod.gd draws it, below
			elif e.get("gfx", "") == "cat":
				list.append([pos.y + (a.get("off", Vector2.ZERO) as Vector2).y, "cat", a])
			elif map_id == "hall" and e.get("id", "") in ["b_hale", "b_ok", "b_lind"]:
				list.append([pos.y, "seated_panel", _char(e["spr"]), pos])
			else:
				var fr := 0
				if a["walk"] > 0.0:
					fr = int(a["walk"] / 0.18) % 4
				list.append([pos.y, "char", _char(e["spr"]), pos, a["face"], fr])
	list.append_array(prod.items())
	var pf := 0
	if walk_t > 0.0:
		pf = int(walk_t / 0.13) % 4
	list.append([ppos.y, "char", _char(_player_sheet(M.get("suit", false))), ppos, facing, pf])
	for li in list.size():
		list[li][0] = float(list[li][0]) + li * 0.0001
	list.sort_custom(func (a, b): return a[0] < b[0])
	for it in list:
		if it[1] == "spr" and it.size() > 4:
			life.shadow(c, it[2], it[3], it[4])
	for it in list:
		match it[1]:
			"spr":
				if it.size() > 4:
					life.stand(c, it[2], it[3], it[4])
				else:
					c.draw_texture_rect(it[2], it[3], false)
			"char": _draw_char(c, it[2], it[3], it[4], it[5])
			"seated_panel":
				# The hall painting includes a desk in front of the chairs. Use the
				# front idle frame's upper body only and anchor its crop to the desk.
				var scale := CH * _cs() / 96.0
				var seat: Vector2 = it[3]
				_fig(c, it[2], Rect2(seat.x - 48.0 * scale, seat.y - 53.0 * scale, 96.0 * scale, 53.0 * scale), Rect2(0, 0, 96, 53))
			"quill": _draw_quill(c, it[2])
			"cat": cats.draw(c, it[2])
			"prod": prod.draw(c, it[2])
	life.over(c)
	if map_id == "campus":
		if _flag("sworn"):
			c.draw_rect(Rect2(cam, Vector2(640, 400)), Color(1.0, 0.5, 0.25, 0.15))
		for m in motes:
			var mx: float = fposmod(m[0] * 2.0 + time * (6.0 + m[2] * 9.0), 640.0)
			var my: float = fposmod(m[1] * 2.0 + sin(time * 0.6 + m[0]) * 9.0 - time * 3.0, 400.0)
			c.draw_circle(Vector2(cam.x + mx, cam.y + my), 1.0 + m[2], Color(1, 1, 0.85, 0.22 + 0.25 * m[2]), true, -1.0, true)
	if _quill_along():
		_draw_quill(c, qpos + Vector2(0, sin(time * 3.0) * 2.0))
	_draw_world_fx(c, cam)

# Quill comes along everywhere, except where it's already standing about by itself.
func _quill_along() -> bool:
	return _flag("has_quill") and not actors.any(func (a): return a["e"].get("gfx", "") == "quill" and _vis(a["e"]))

# Stand still for a while, and it may say something about where you are. Nothing waits for
# it: the words go by themselves, or at once if there is anything else to attend to.
const ASIDE_AFTER := 5.0
const ASIDE_GAP := 25.0
var aside := ""
var aside_who: Dictionary = { } # whoever is overheard, or nobody when it's Quill
var aside_t := 0.0
var aside_len := 0.0
var aside_gap := 0.0

func _u_aside(d: float) -> void:
	if st == St.PLAY:
		aside_gap = maxf(0.0, aside_gap - d)
	if aside != "":
		aside_t += d
		if st != St.PLAY or aside_t > aside_len or not (_quill_along() if aside_who.is_empty() else _vis(aside_who["e"])):
			aside = ""
			aside_gap = ASIDE_GAP
		return
	if st != St.PLAY or sim_mode or S.has("lv") or fx_phase != 0 or _c("asides") == 0 or aside_gap > 0.0 or banner_t > 0.0:
		return
	aside_who = { }
	var said := _overheard()
	if said == "" and idle_t >= ASIDE_AFTER and _quill_along():
		said = _next_aside(Story.Aside.rows(S, map_id))
		if said != "":
			_voice("quill")
	if said != "":
		aside = said
		aside_t = 0.0
		aside_len = 3.0 + said.length() * 0.075
		# It's in the conversation log too, for anyone who was looking the other way.
		dlog.append([_aside_name(), said])

func _aside_name() -> String:
	if aside_who.is_empty():
		return "Quill"
	var id := str(aside_who["e"].get("node", ""))
	for step in 6: # through the turnings to the first thing that they'd say
		var n: Dictionary = nodes.get(id, { })
		if n.has("branch"):
			id = str(n["branch"][-1][1])
		elif str(n.get("who", "sys")) == "sys" and str(n.get("to", "")) != "":
			id = str(n["to"])
		elif n.has("who") and str(n["who"]) != "sys":
			return str(Story.WHO.get(n["who"], ["Somebody"])[0])
		else:
			break
	return "Somebody"

# People have things to say to one another, too, and to themselves, as you go by.
const OVERHEAR := 95.0
func _overheard() -> String:
	var here: Dictionary = Story.Aside.OVERHEARD.get(map_id, { })
	for a in actors:
		var rows: Array = here.get(str(a["e"].get("id", "")), [])
		if rows.is_empty() or a == near or not _vis(a["e"]) or ppos.distance_to(a["pos"]) > OVERHEAR:
			continue
		var said := _next_aside(rows)
		if said != "":
			aside_who = a
			return said
	return ""

# The first of these that holds and hasn't been said yet. Each is said once a game.
func _next_aside(rows: Array) -> String:
	var had: Dictionary = S.get("qa", { })
	for r in rows:
		var key := str(str(r[1]).hash())
		if not had.has(key) and _cond(r[0]):
			had[key] = 1
			S["qa"] = had
			return Story.fmt(str(r[1]), S)
	return ""

func _d_aside(c: CanvasItem) -> void:
	if aside == "":
		return
	var a := clampf(minf(aside_t / 0.25, (aside_len - aside_t) / 0.5), 0.0, 1.0)
	var size := _rsize(13)
	var lines := _fit_lines(rfont, aside, 236.0, size)
	var lh := rfont.get_height(size) + 1.0
	var w := 0.0
	for l in lines:
		w = maxf(w, rfont.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x)
	w += 20.0
	var h := lines.size() * lh + 12.0
	var at := qpos - _cam() + Vector2(0, -34.0 * _cs())
	if not aside_who.is_empty():
		at = (aside_who["pos"] as Vector2) - _cam() + Vector2(0, -CH * _cs() - 20.0)
		if not Rect2(-20, 0, 680, 400).has_point(at):
			return
	var up := at.y - h > 26.0
	var x := clampf(at.x - w * 0.5, 8.0, 632.0 - w)
	var y := at.y - h if up else minf(at.y + 104.0, 330.0 - h)
	var r := Rect2(x, y, w, h)
	_box(c, r.grow(1.0), Color(C_LINE, snappedf(a, 0.05)), 8)
	_box(c, r, Color(0.07, 0.1, 0.17, snappedf(a, 0.05)), 7)
	if up:
		var tx := clampf(at.x, r.position.x + 12.0, r.end.x - 12.0)
		c.draw_colored_polygon(PackedVector2Array([Vector2(tx - 6.0, r.end.y - 0.5), Vector2(tx + 6.0, r.end.y - 0.5), Vector2(tx, r.end.y + 7.0)]), Color(C_LINE, a))
	for i in lines.size():
		c.draw_string(rfont, Vector2(r.position.x + 10.0, r.position.y + 6.0 + rfont.get_ascent(size) + i * lh), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(C_TEXT, a))

func _cs() -> float:

	return float(M.get("cs", 1.3 if M.has("bg") else 1.0))

func _draw_quill(c: CanvasItem, p: Vector2) -> void:
	var k: float = _cs()
	c.draw_circle(p + Vector2(0, 8), 11.0 * k, Color(0.5, 0.95, 0.9, 0.12), true, -1.0, true)
	var col: int = { "d": 0, "l": 1, "r": 2, "u": 3 }.get(facing, 0)
	_fig(c, _char("quill"), Rect2(p.x - 24 * k, p.y - 28 * k - (k - 1.0) * 8.0, 48 * k, 48 * k), Rect2(col * 96, (96 if walk_t > 0.0 else 0), 96, 96))



func _txt(c: CanvasItem, pos: Vector2, s: String, size: int = 15, col: Color = C_TEXT) -> void:
	c.draw_string(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

func _ctxt(c: CanvasItem, y: float, s: String, size: int = 15, col: Color = C_TEXT, x: float = 0, w: float = 640) -> void:
	c.draw_string(font, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_CENTER, w, size, col)

const CHOICE_W := 502.0
const CHOICE_FOOTER := 30.0

# Partition by whole rows so moving focus and paging by touch use the same ranges.
func _choice_page(heights: Array[float], available: float, selected: int) -> Vector2i:
	var start := 0
	var used := 0.0
	for i in heights.size():
		if i > start and used + heights[i] > available:
			if selected < i:
				return Vector2i(start, i)
			start = i
			used = 0.0
		used += heights[i]
	return Vector2i(start, heights.size())

# Splits s into lines no wider than w at this font and size, breaking between words.
func _fit_lines(f: Font, s: String, w: float, size: int) -> PackedStringArray:
	var out := PackedStringArray()
	var cur := ""
	for word in s.split(" "):
		var t := word if cur == "" else cur + " " + word
		if cur != "" and f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > w:
			out.append(cur)
			cur = word
		else:
			cur = t
	out.append(cur)
	return out

func _wrap(c: CanvasItem, pos: Vector2, w: float, s: String, size: int = 15, col: Color = C_TEXT) -> void:
	c.draw_multiline_string(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, w, size, -1, col)

const PANEL_R := 7.0
var boxes: Dictionary = { }

# A filled shape with rounded corners. Styles are kept by corner; the colour is set as it's drawn.
func _box(c: CanvasItem, r: Rect2, col: Color, radius := 5) -> void:
	var sb: StyleBoxFlat = boxes.get(col)
	if sb == null:
		if boxes.size() > 300:
			boxes.clear()
		sb = StyleBoxFlat.new()
		sb.bg_color = col
		sb.anti_aliasing_size = 0.5
		boxes[col] = sb
	sb.set_corner_radius_all(radius)
	c.draw_style_box(sb, r)

# Light from above, fading out by the foot of the panel.
func _sheen(c: CanvasItem, r: Rect2, a: float) -> void:
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	for i in 7:
		var q := PI + i * PI / 12.0
		pts.append(r.position + Vector2(PANEL_R, PANEL_R) + Vector2.from_angle(q) * (PANEL_R - 0.5))
	for i in 7:
		var q := PI * 1.5 + i * PI / 12.0
		pts.append(Vector2(r.end.x - PANEL_R, r.position.y + PANEL_R) + Vector2.from_angle(q) * (PANEL_R - 0.5))
	pts.append(Vector2(r.end.x - 0.5, r.end.y - PANEL_R))
	pts.append(Vector2(r.position.x + 0.5, r.end.y - PANEL_R))
	for p in pts:
		cols.append(Color(0.14, 0.21, 0.29, a * clampf(1.0 - (p.y - r.position.y) / maxf(1.0, r.size.y - PANEL_R), 0.0, 1.0)))
	c.draw_polygon(pts, cols)

var frame_sb: StyleBoxFlat
var frame_fill: StyleBoxFlat

func _panel(c: CanvasItem, r: Rect2) -> void:
	_panel_a(c, r, C_BG.a)

func _panel_a(c: CanvasItem, r: Rect2, a: float) -> void:
	if frame_sb == null:
		frame_fill = StyleBoxFlat.new()
		frame_fill.set_corner_radius_all(int(PANEL_R))
		frame_fill.shadow_size = 9
		frame_fill.shadow_offset = Vector2(0, 3)
		frame_sb = StyleBoxFlat.new()
		frame_sb.draw_center = false
		frame_sb.border_color = C_LINE
		frame_sb.set_border_width_all(2)
		frame_sb.set_corner_radius_all(int(PANEL_R))
	frame_fill.bg_color = Color(C_BG, a)
	frame_fill.shadow_color = Color(0.01, 0.01, 0.05, 0.36 * a)
	c.draw_style_box(frame_fill, r)
	_sheen(c, r, 0.32 * a)
	c.draw_style_box(frame_sb, r)
	c.draw_rect(Rect2(r.position.x + PANEL_R, r.position.y, r.size.x - PANEL_R * 2.0, 1.5), Color(C_AMBER, 0.55))

func _scene(c: CanvasItem, n: String, dim: float = 0.0) -> void:
	n = _scene_name(n)
	if st in [St.CARDS, St.DIALOG, St.SUMMARY] and ingame:
		_gal_add("scenes", n)
	c.draw_texture_rect(_img("scene/%s.jpg" % n), Rect2(0, 0, 640, 400), false)
	if dim > 0.0:
		c.draw_rect(Rect2(0, 0, 640, 400), Color(0.05, 0.08, 0.16, dim))

# A row of buttons and what they do, centred on x. A tail is a plain word or two after them.
func _btns(c: CanvasItem, y: float, keys: Array, tail := "", x := 320.0) -> void:
	var at := x - _btns_w(keys, tail) / 2.0 + 9.0
	for k in keys:
		at += _btn(c, Vector2(at, y), k[0], k[1])
	if tail != "":
		_txt(c, Vector2(at - 5.0, y + 5.0), tail, 13, C_DIM)

# One quiet line along the bottom of a small game, over whatever is behind it.
func _foot(c: CanvasItem, s: String, col := C_TEXT) -> void:
	var w: float = font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 26.0
	_box(c, Rect2(320.0 - w / 2.0, 376, w, 21), Color(0.05, 0.08, 0.15, 0.62))
	_ctxt(c, 391, s, 13, col)

func _btns_w(keys: Array, tail := "") -> float:
	var w := 0.0
	for k in keys:
		w += font.get_string_size(k[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		w += _key_w(k[0]) + 12.0
	if tail != "":
		return w + 4.0 + font.get_string_size(tail, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
	return w - 7.0

func _btn_key(letter: String) -> String:
	return "< >" if letter == "<>" else _gl(letter)

func _key_w(letter: String) -> float:
	if not kb_mode and binds.face(letter) in [0, 1, 2, 3]:
		return 18.0
	return maxf(18.0, font.get_string_size(_btn_key(letter), HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 10.0)

# The bright line round whatever is chosen.
func _ring(c: CanvasItem, r: Rect2, width := 2) -> void:
	if ring_sb == null:
		ring_sb = StyleBoxFlat.new()
		ring_sb.draw_center = false
		ring_sb.border_color = C_AMBER
		ring_sb.set_corner_radius_all(int(PANEL_R))
	ring_sb.set_border_width_all(width)
	c.draw_style_box(ring_sb, r)

var ring_sb: StyleBoxFlat

# One button and what it does. Answers how far along the next one goes.
func _btn(c: CanvasItem, pos: Vector2, letter: String, label: String) -> float:
	var kw := _key_w(letter)
	var face: int = -1 if kb_mode else binds.face(letter)
	if face >= 0 and face < 4:
		c.draw_circle(pos, 9.0, C_AMBER, true, -1.0, true)
		if _c("glyph") == 1:
			match face:
				0:
					c.draw_line(pos + Vector2(-4, -4), pos + Vector2(4, 4), C_INK, 2.0, true)
					c.draw_line(pos + Vector2(-4, 4), pos + Vector2(4, -4), C_INK, 2.0, true)
				1:
					c.draw_arc(pos, 4.5, 0, TAU, 16, C_INK, 2.0, true)
				2:
					c.draw_rect(Rect2(pos - Vector2(4, 4), Vector2(8, 8)), C_INK, false, 2.0)
				3:
					c.draw_polyline(PackedVector2Array([pos + Vector2(0, -5), pos + Vector2(5, 4), pos + Vector2(-5, 4), pos + Vector2(0, -5)]), C_INK, 2.0)
		else:
			c.draw_string(font, pos + Vector2(-9, 5), binds.pad_name(face), HORIZONTAL_ALIGNMENT_CENTER, 18, 13, C_INK)
	else:
		var kr := Rect2(pos.x - 9.0, pos.y - 9.0, kw, 18.0)
		_box(c, Rect2(kr.position + Vector2(0, 1.5), kr.size), C_AMBER.darkened(0.45), 4)
		_box(c, kr, C_AMBER, 4)
		c.draw_string(font, Vector2(kr.position.x, pos.y + 4.0), _btn_key(letter), HORIZONTAL_ALIGNMENT_CENTER, kw, 11, C_INK)
	_txt(c, Vector2(pos.x - 4.0 + kw, pos.y + 5.0), label, 13, C_TEXT)
	return kw + font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 12.0

func _stars(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 0, 640, 400), Color("0b0818"))
	for s in stars:
		var a: float = 0.35 + 0.65 * absf(sin(time * (0.4 + s[2]) + s[0]))
		var z := 2 if s[2] > 0.8 else 1
		c.draw_rect(Rect2(s[0], s[1], z, z), Color(1, 0.95, 0.85, a * (0.4 + 0.6 * s[2])))

func draw_ui(c: CanvasItem) -> void:
	match st:
		St.TITLE: _d_title(c)
		St.CREATE: _d_create(c)
		St.CARDS: _d_cards(c)
		St.PLAY:
			_d_talk_scene(c) # one just left, fading back to the room
			_d_hud(c)
		St.DIALOG: _d_dialog(c)
		St.CODEX: _d_codex(c)
		St.PAUSE: _d_pause(c)
		St.WARP: _d_warp(c)
		St.SUMMARY: _d_summary(c)
		St.MINI: mini.draw(c)
		St.OPTIONS: _d_options(c)
		St.INFO: _d_info(c)
		St.SAVES: _d_saves(c)
		St.LOG: _d_log(c)
		St.MAP: _d_map(c)
		St.JOURNEY: _d_journey(c)
		St.GALLERY: _d_gallery(c)
		St.PHOTO: _d_photo(c)
		St.ROLL: _d_roll(c)
		St.NOTE: _d_note(c)
		St.MENU: _d_menu(c)
		St.JOT: _d_jot(c)
		St.BINDS: binds.draw(c)
		St.OPEN: _d_open(c)
	if _toasts_shown():
		var y := 28.0 if st in [St.PLAY, St.DIALOG, St.CREATE] else 2.0 # clear of the heading on a menu
		for t in toasts.slice(0, toast_room if st == St.DIALOG else 4):
			if banner_t > 0.0 and st == St.PLAY and y > 40.0 and y < 96.0:
				y = 98.0 # the name of the place is there
			if t.size() > 2 and t[2] == "run":
				t[0] = _run_hint() # follows a device switch while it shows
			var w: float = font.get_string_size(t[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 20
			var a: float = clampf(t[1], 0, 1)
			c.draw_rect(Rect2(628 - w, y, w, 24), Color(0.07, 0.06, 0.14, 0.9 * a))
			c.draw_rect(Rect2(628 - w, y, 3, 24), Color(C_TEAL, a))
			_txt(c, Vector2(628 - w + 11, y + 17), t[0], 13, Color(C_TEXT, a))
			y += 28
	_d_overlays(c)

func _toasts_shown() -> bool:
	return st in [St.PLAY, St.DIALOG, St.MENU, St.PAUSE, St.OPTIONS, St.BINDS] or (st == St.CREATE and create_return)

func _d_overlays(c: CanvasItem) -> void:
	if not confirm.is_empty():
		c.draw_rect(Rect2(0, 0, 640, 400), Color(0.03, 0.02, 0.08, 0.72))
		_panel(c, Rect2(120, 116, 400, 168))
		_wrap(c, Vector2(144, 148), 352, str(confirm["t"]), 15, C_TEXT)
		for i in 2:
			var r := Rect2(190 + i * 140, 240, 120, 30)
			_hit(r, "conf", i)
			c.draw_rect(r, C_AMBER if conf_i == i else Color(1, 1, 1, 0.1))
			c.draw_string(font, Vector2(r.position.x, r.position.y + 21), ["Yes", "No"][i], HORIZONTAL_ALIGNMENT_CENTER, 120, 15, C_INK if conf_i == i else C_TEXT)
	var fa := _fx_alpha()
	if fa > 0.0:
		c.draw_rect(Rect2(0, 0, 640, 400), Color(0.02, 0.02, 0.06, fa))
		if fx_phase == 2 and fx_lines.size() > 0:
			var la: float = clampf(minf(fx_t / 0.35, (fx_hold - fx_t) / 0.35), 0.0, 1.0)
			c.draw_string(font, Vector2(0, 190), str(fx_lines[0]), HORIZONTAL_ALIGNMENT_CENTER, 640, 26, Color(C_TEXT, la))
			if fx_lines.size() > 1:
				c.draw_string(font, Vector2(0, 220), str(fx_lines[1]), HORIZONTAL_ALIGNMENT_CENTER, 640, 14, Color(C_AMBER, la))
			if fx_lines.size() > 2:
				c.draw_string(font, Vector2(40, 372), str(fx_lines[2]), HORIZONTAL_ALIGNMENT_CENTER, 560, 12, Color(C_DIM, la))


func _d_title(c: CanvasItem) -> void:
	opening.draw_near(c)
	var items := _title_items()
	var ta: float = opening.draw_name(c, items.size() * 28.0)
	if sim_build:
		_ctxt(c, 158, "Training Simulator", 16, Color(C_AMBER, ta))
	elif has_save:
		_ctxt(c, 158, "Ambassador %s" % slot_name, 15, Color(C_AMBER, ta))
		var inf: Dictionary = saves_info[slot] if slot < saves_info.size() else { }
		_ctxt(c, 174, "%s  ·  %s" % [str(inf.get("place", "")), _fmt_time(float(inf.get("pt", 0.0)))], 11, Color(C_DIM, ta))
	if ta <= 0.0:
		return
	_ebar(c, "title", Rect2(210, 188 + menu_i * 28, 220, 26), Color(0.03, 0.06, 0.13, 0.42 * ta))
	for i in items.size():
		var sel := i == menu_i
		_hit(Rect2(210, 188 + i * 28, 220, 26), "menu", i)
		_ctxt(c, 206 + i * 28, items[i], 18, Color(C_AMBER if sel else C_DIM.lerp(C_TEXT, 0.7), ta))
	var pill: float = _btns_w([["A", "Select"]]) + 26.0
	_hud_pill(c, Rect2(320.0 - pill / 2.0, 371, pill, 26))
	_btns(c, 384, [["A", "Select"]])
	if kb_mode and not has_save and not sim_build: # the first time; later the list is in Settings
		c.draw_rect(Rect2(0, 4, 640, 18), Color(0.05, 0.07, 0.14, 0.55))
		_ctxt(c, 17, "Keyboard: arrows move  ·  Enter confirm  ·  Esc back or pause  ·  " + _gtxt("{Run} run  ·  {X} Codex  ·  {Y} hint  ·  {Map} map  ·  {Log} log"), 10, C_DIM)

func _d_cards(c: CanvasItem) -> void:
	var card = cards[card_i]
	if card.size() > 2 and card[2] != "":
		_scene_pan(c, card[2])
	else:
		_stars(c)
	var who: String = card[0]
	var txt: String = Story.fmt(card[1], S)
	var size := _rsize(16)
	# With large text a long one gets a wider box, and comes down a size at a time until it's all on the screen.
	var more := 36.0 if _c("tsize") == 1 else 0.0
	var tw := (384.0 if who != "sys" else 480.0) + more * 2.0
	var pad := 52.0 if who != "sys" else 34.0
	var th := _rich(null, Vector2.ZERO, tw, txt, 0, size, C_TEXT)
	while th + pad > 340.0 and size > 13:
		size -= 1
		th = _rich(null, Vector2.ZERO, tw, txt, 0, size, C_TEXT)
	var bh := maxf(118.0, th + pad)
	var box := Rect2(60.0 - more, 380 - bh, 520.0 + more * 2.0, bh)
	c.draw_rect(box, Color(0.09, 0.13, 0.21, 0.82))
	c.draw_rect(Rect2(box.position.x, box.position.y, box.size.x, 1.5), Color(C_AMBER, 0.6))
	var tx := box.position.x + 20.0
	if who != "sys":
		_portrait(c, who, Rect2(box.position.x + 12.0, box.position.y + 12, 94, 94))
		_txt(c, Vector2(box.position.x + 120.0, box.position.y + 26), Story.WHO[who][0], 14, C_AMBER)
		tx = box.position.x + 120.0
	_rich(c, Vector2(tx, box.position.y + (34.0 if who != "sys" else 16.0)), tw, txt, int(card_chars), size, C_TEXT)
	if card_chars >= card[1].length():
		_btn(c, Vector2(548, 388), "A", "Next")
	if card_in < 0.45 and not fx_off:
		c.draw_rect(Rect2(0, 0, 640, 400), Color(0.02, 0.02, 0.06, 1.0 - clampf(card_in / 0.45, 0.0, 1.0)))

func _portrait(c: CanvasItem, who: String, r: Rect2) -> void:
	var f: String = Story.WHO[who][1]
	if f != "":
		c.draw_texture_rect(_face(f), r, false)
		c.draw_rect(r, C_LINE, false, 1.5)

func _d_hud(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 0, 640, 22), Color(0.09, 0.13, 0.21, 0.6))
	_txt(c, Vector2(10, 16), M["name"], 13, C_TEXT)
	var ob := _objective_line()
	if ob != "" and not sim_mode:
		c.draw_string(font, Vector2(210, 16), "Now: " + ob, HORIZONTAL_ALIGNMENT_CENTER, 280, 12, C_DIM)
	if saved_t > 0.0:
		c.draw_string(font, Vector2(480, 16), "Saved", HORIZONTAL_ALIGNMENT_RIGHT, 150, 12, Color(C_TEAL, clampf(saved_t, 0.0, 1.0) * 0.8))
	if near != null:
		var lab: String = near["e"].get("label", "Look")
		var w := _btns_w([["A", lab]])
		_hud_pill(c, Rect2(320.0 - w / 2.0 - 12.0, 340, w + 24.0, 26))
		_btns(c, 353, [["A", lab]])
	_d_aside(c)
	if banner_t > 0.0 and not sim_mode:
		var ba := clampf(minf(banner_t / 0.9, (3.2 - banner_t) / 0.4), 0.0, 1.0)
		c.draw_rect(Rect2(0, 54, 640, 38), Color(0.05, 0.07, 0.14, 0.42 * ba))
		c.draw_rect(Rect2(220, 88, 200, 1), Color(C_AMBER, 0.7 * ba))
		c.draw_string(font, Vector2(0, 80), str(M["name"]), HORIZONTAL_ALIGNMENT_CENTER, 640, 20, Color(C_TEXT, ba))
	if not obj.is_empty():
		var sp: Vector2 = (obj["pos"] as Vector2) - _cam()
		var pulse := 0.6 + 0.4 * sin(time * 4.0)
		if Rect2(24, 40, 592, 320).has_point(sp):
			c.draw_arc(sp, 17.0 + 2.0 * pulse, 0, TAU, 28, Color(C_TEAL, 0.25 + 0.4 * pulse), 2.0, true)
		else:
			var ctr := Vector2(320, 200)
			var dir := (sp - ctr).normalized()
			var kk := minf(286.0 / maxf(absf(dir.x), 0.001), 150.0 / maxf(absf(dir.y), 0.001))
			var ap := ctr + dir * kk
			if near != null and ap.y > 320.0:
				# beside what the A button would do here, not on top of it
				var clear := font.get_string_size(near["e"].get("label", "Look"), HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x * 0.5 + (52.0 if kb_mode else 38.0)
				if absf(ap.x - 320.0) < clear:
					ap.x = 320.0 + (clear if dir.x >= 0.0 else -clear)
			var sd := Vector2(-dir.y, dir.x)
			var pts := PackedVector2Array([ap + dir * 14.0, ap - dir * 8.0 + sd * 7.0, ap - dir * 3.0, ap - dir * 8.0 - sd * 7.0])
			c.draw_colored_polygon(pts, Color(C_TEAL, 0.6 + 0.35 * pulse))
			pts.append(pts[0])
			c.draw_polyline(pts, Color(C_INK, 0.85), 1.5, true)

# The talk box rises into place when a conversation opens, the choices rise out
# of the box, a new speaker's portrait fades over the last, and a painted scene
# comes up through the room rather than cutting to it.
var talk_in := 1.0
var pick_in := 1.0
var face_in := 1.0
var face_was := ""
var face_now := ""
var scn_now := ""
var scn_was := ""
var scn_in := 1.0

func _ease(t: float) -> float:
	return 1.0 if fx_off else 1.0 - pow(1.0 - clampf(t, 0.0, 1.0), 3.0)

func _u_talk_motion(d: float) -> void:
	var on := st == St.DIALOG
	var bg := str(dnode.get("bg", "")) if on else ""
	if st == St.PAUSE and pause_back == St.DIALOG or st == St.LOG and log_back == St.DIALOG or st == St.MINI:
		return
	if not on:
		talk_in = 0.0
		pick_in = 0.0
		face_now = ""
	else:
		talk_in = minf(1.0, talk_in + d / 0.2)
		pick_in = minf(1.0, pick_in + d / 0.16) if dmode == "choice" else 0.0
		var f := str(Story.WHO.get(str(dnode.get("who", "sys")), ["", ""])[1])
		if f != face_now:
			face_was = face_now
			face_now = f
			face_in = 0.0
		face_in = minf(1.0, face_in + d / 0.18)
	if bg != scn_now:
		scn_was = scn_now
		scn_now = bg
		scn_in = 0.0
	scn_in = minf(1.0, scn_in + d / 0.4)

# The painting behind a conversation, on its way in, out, or over to another.
func _d_talk_scene(c: CanvasItem) -> void:
	if fx_off or scn_in >= 1.0:
		if scn_now != "" and st == St.DIALOG:
			_scene_pan(c, scn_now)
		return
	var k := _ease(scn_in)
	if scn_was != "":
		_scene_pan(c, scn_was, 1.0 if scn_now != "" else 1.0 - k)
	if scn_now != "":
		_scene_pan(c, scn_now, k)

# The star map is a chart rather than a list: each place the menu offers is a
# light, laid out by how many days it is from Earth, and the box underneath
# says who is asking. Everything else on the menu is a tab along the bottom.
const STAR_NODES := ["starmap_fly", "small_fly", "rv_fly"]
const STAR_TO := { "sedge_go": "sedge", "u_go": "oum", "k_go": "kiln", "h_go": "halcyon", "g_go": "gala", "vd_go": "verdance", "ea_go": "earth", "tz_go": "tessera",
	"ty_go": "tycho", "bk_go": "brink", "em_go": "ember", "qm_go": "quiet", "mr_go": "mags", "mx_go": "exchange", "cs_go": "concord", "wn_go": "went", "rc_go": "reach", "wd_go": "weekend", "ck_go": "clinker", "hb_go": "harbour" }
const STAR_AT := { "earth": [72, 160, "8fd0ff"], "tycho": [204, 112, "d9dee8"], "mags": [204, 208, "ffb37a"], "concord": [245, 154, "ffe2a8"], "oum": [269, 195, "d7a8ff"], "brink": [250, 69, "bfe9ff"], "went": [249, 250, "8d86b8"], "reach": [174, 34, "7fe0c8"], "weekend": [168, 262, "ffd27a"], "clinker": [344, 36, "b98cff"], "harbour": [476, 122, "e8c06a"], "ember": [291, 207, "ff9a6b"],
	"exchange": [320, 112, "7fa8ff"], "halcyon": [296, 60, "6fe3dd"], "kiln": [367, 108, "ff7d5a"], "verdance": [362, 238, "9be08a"], "sedge": [404, 177, "a9d8a0"], "gala": [385, 49, "ffc46b"], "quiet": [397, 229, "c9c4ea"], "tessera": [577, 89, "c8f0d8"] }

# What sort of trip it would be, in a word or two, and nothing about how it goes.
const STAR_KIND := { "sedge": "An investigation", "oum": "An investigation, with an experiment in it", "kiln": "A serious one", "halcyon": "A mystery, and some deep water", "gala": "A contest, and a fair", "verdance": "A ruling to make", "earth": "A hearing", "tessera": "Quiet, and a long way",
	"tycho": "A quiet visit", "brink": "A quiet visit", "ember": "An argument, with jokes", "quiet": "A quiet place, and a puzzle", "mags": "A rescue", "exchange": "An auction", "concord": "A meeting", "reach": "A friendly visit", "harbour": "A friendly visit", "weekend": "A day off", "clinker": "A friendly visit", "went": "A quiet visit" }

func _star_kind(ch: Dictionary) -> String:
	return "A visit, with nothing to settle" if str(ch.get("to", "")).begins_with("rv_go_") else str(STAR_KIND.get(_star_world(ch), ""))

func _star_world(ch: Dictionary) -> String:
	var to := str(ch.get("to", ""))
	return to.substr(6) if to.begins_with("rv_go_") else str(STAR_TO.get(to, ""))

func _star_mode() -> bool:
	return dnode_id in STAR_NODES

# Where each choice sits on the chart: lights first, then the row of tabs.
func _star_spots() -> Array:
	var out := []
	var tabs := []
	for i in dchoices.size():
		var w := _star_world(dchoices[i])
		out.append(Vector2(float(STAR_AT[w][0]), float(STAR_AT[w][1])) if STAR_AT.has(w) else Vector2.ZERO)
		if not STAR_AT.has(w):
			tabs.append(i)
	var x := 320.0 - tabs.size() * 97.0
	for i in tabs:
		out[i] = Vector2(x + 97.0, 292.0)
		x += 194.0
	return out

# The stick moves to the nearest light in the direction it is pushed.
func _star_step(dir: Vector2) -> void:
	var spots := _star_spots()
	var from: Vector2 = spots[dsel]
	var best := -1
	var score := INF
	for i in spots.size():
		var to: Vector2 = spots[i] - from
		var along := to.dot(dir)
		if i == dsel or along < 6.0:
			continue
		var s := along + 2.2 * absf(to.dot(dir.orthogonal()))
		if s < score:
			score = s
			best = i
	if best >= 0:
		dsel = best
		_sfx("move", -12)

func _d_starmap(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 0, 640, 400), Color("090b1c"))
	c.draw_texture_rect(_img("scene/space_transit.jpg"), Rect2(-20, -40, 1700, 1062), false, Color(0.55, 0.6, 0.85, 0.35))
	for s in stars:
		var tw: float = 0.35 + 0.35 * sin(time * (0.4 + s[2]) + s[0]) if not fx_off else 0.5
		c.draw_circle(Vector2(s[0], s[1]), 0.5 + 0.6 * float(s[2]), Color(0.85, 0.9, 1.0, tw * 0.7), true, -1.0, true)
	var home := Vector2(float(STAR_AT["earth"][0]), float(STAR_AT["earth"][1]))
	for days in [2, 5, 10, 25]:
		# rings close up as they go out, so that the longest road still fits
		var r := 100.0 * sqrt(float(days))
		c.draw_arc(home, r, -1.2, 1.2, 64, Color(0.6, 0.7, 1.0, 0.12), 1.0, true)
		var up := asin(minf(142.0 / r, 0.98))
		c.draw_string(font, home + Vector2(cos(up) * r + 5.0, -142.0), "%d days" % days, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(C_DIM, 0.6))
	var offered := { }
	if dmode == "choice":
		for i in dchoices.size():
			offered[_star_world(dchoices[i])] = i
	var spots := _star_spots() if dmode == "choice" else []
	if dmode == "choice":
		var w := _star_world(dchoices[dsel])
		if STAR_AT.has(w) and w != "earth":
			# the way there, with the Wren already leaning into it
			var to: Vector2 = spots[dsel]
			var n := int(home.distance_to(to) / 9.0)
			for k in n:
				if k % 2 == 0:
					c.draw_line(home.lerp(to, float(k) / n), home.lerp(to, float(k + 1) / n), Color(C_AMBER, 0.45), 1.0, true)
			var go := home.lerp(to, 0.12 + 0.7 * (0.5 if fx_off else fposmod(time * 0.18, 1.0)))
			var d := (to - home).normalized()
			var side := Vector2(-d.y, d.x)
			c.draw_colored_polygon(PackedVector2Array([go + d * 6.0, go - d * 4.0 + side * 3.5, go - d * 2.0, go - d * 4.0 - side * 3.5]), C_TEXT)
	for w in STAR_AT:
		var p := Vector2(float(STAR_AT[w][0]), float(STAR_AT[w][1]))
		var col := Color(str(STAR_AT[w][2]))
		var done: bool = _flag(w + "_done") or w == "earth"
		var here: bool = offered.has(w)
		if not here and not done:
			continue
		var on: bool = here and int(offered[w]) == dsel
		var beatn := 0.5 if fx_off else 0.5 + 0.5 * sin(time * 2.2 + p.x)
		if w == "went":
			# no light: only a short row of places where there ought to be stars
			for k in 9:
				c.draw_circle(p + Vector2(k * 5.0 - 20.0, sin(k * 0.7) * 3.0), 2.2, Color(0.02, 0.02, 0.06, 0.95), true, -1.0, true)
				c.draw_arc(p + Vector2(k * 5.0 - 20.0, sin(k * 0.7) * 3.0), 2.4, 0, TAU, 10, Color(col, 0.7 if on else 0.35), 0.7, true)
		else:
			var g := 1.0 if here else 0.45
			c.draw_circle(p, 13.0 + (4.0 * beatn if here else 0.0), Color(col, 0.07 * g), true, -1.0, true)
			c.draw_circle(p, 7.5, Color(col, 0.16 * g), true, -1.0, true)
			c.draw_circle(p, 3.6 if here else 2.6, Color(col.lerp(Color.WHITE, 0.45), 1.0 if here else 0.6), true, -1.0, true)
			if w == "tessera":
				c.draw_arc(p, 8.0, 0, TAU, 28, Color(col, 0.6), 1.0, true)
		if on:
			c.draw_arc(p, 17.0 + 1.5 * beatn, 0, TAU, 32, C_AMBER, 1.5, true)
		var name_s := str(WORLD_JNAMES[w][0])
		if not done and w in ["quiet", "went", "clinker", "harbour"]:
			name_s = str({ "quiet": "No request", "clinker": "Someone knocking", "harbour": "A voice, very clear" }.get(w, "No light"))
		if here or w == "earth" or (w in ["sedge", "oum", "kiln", "halcyon", "gala", "verdance"] and dnode_id != "small_fly"):
			var ink := C_AMBER if on else Color(C_TEXT, 0.85 if here else 0.4)
			if w == "kiln": # beside it: there's a long name underneath
				_txt(c, p + Vector2(21, 4), name_s, 12 if on else 11, ink)
			else:
				c.draw_string(font, p + Vector2(-70, 31 if w != "went" else 22), name_s, HORIZONTAL_ALIGNMENT_CENTER, 140, 12 if on else 11, ink)
		if here:
			_hit(Rect2(p - Vector2(24, 20), Vector2(48, 54)), "choice", int(offered[w]))
	if dmode != "choice":
		return
	for i in dchoices.size():
		if STAR_AT.has(_star_world(dchoices[i])):
			continue
		var r := Rect2(spots[i] - Vector2(93, 12), Vector2(186, 24))
		c.draw_rect(r, C_AMBER if i == dsel else Color(0.12, 0.17, 0.3, 0.85))
		_hit(r, "choice", i)
		c.draw_string(font, r.position + Vector2(0, 16), str(dchoices[i]["t"]).split(" (")[0].trim_suffix("."), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 12, C_INK if i == dsel else C_TEXT)
	# who is asking
	var box := Rect2(16, 312, 608, 76)
	_panel_a(c, box, 0.92)
	var ch: Dictionary = dchoices[dsel]
	var size := _rsize(16)
	var ls := _fit_lines(rfont, str(ch["t"]), 560.0, size)
	for k in ls.size():
		c.draw_string(rfont, Vector2(34, 340 + k * (size + 4)), ls[k], HORIZONTAL_ALIGNMENT_LEFT, 580, size, C_TEXT)
	_btn(c, Vector2(44, 374), "A", "Look closer" if STAR_AT.has(_star_world(ch)) else "Choose")
	c.draw_string(font, Vector2(230, 378), _star_kind(ch), HORIZONTAL_ALIGNMENT_RIGHT, 376, 13, C_TEAL)

func _tallest_choice(size: int) -> float:
	var out := 0.0
	for ch in dchoices:
		out = maxf(out, size + 9.0 + (_fit_lines(rfont, str(ch["t"]), CHOICE_W, size).size() - 1) * (size + 4.0))
	return out

func _d_dialog(c: CanvasItem) -> void:
	toast_room = 4
	if _star_mode():
		_d_starmap(c)
		if dmode == "choice":
			return
	var who: String = dnode.get("who", "sys")
	var bgn := str(dnode.get("bg", ""))
	_d_talk_scene(c)
	if bgn != "":
		if not fx_off:
			c.draw_rect(Rect2(0, 0, 640, 26), Color(0.02, 0.02, 0.06, 0.94))
			c.draw_rect(Rect2(0, 374, 640, 26), Color(0.02, 0.02, 0.06, 0.94))
	var size := _rsize(15)
	var has_face: bool = who != "sys" and str(Story.WHO[who][1]) != ""
	var tx := 132.0 if has_face else 34.0
	var tw := 478.0 if has_face else 572.0
	var head := 30.0 if who != "sys" else 14.0
	var full: String = dpages[dpage]
	var th := _rich(null, Vector2.ZERO, tw, full, 0, size, C_TEXT)
	var bh := maxf(108.0, head + th + 12.0)
	# A long speech in large text gives way a little if there'd be no room for even one answer above it.
	while dmode == "choice" and size > 13 and _tallest_choice(size) + CHOICE_FOOTER + 20.0 > 388.0 - bh:
		size -= 1
		th = _rich(null, Vector2.ZERO, tw, full, 0, size, C_TEXT)
		bh = maxf(108.0, head + th + 12.0)
	var box := Rect2(16, 388 - bh, 608, bh)
	var ba: float = BOXA[clampi(_c("boxa"), 0, 3)]
	var lift := Vector2(0, (1.0 - _ease(talk_in)) * 26.0)
	c.draw_set_transform(lift)
	_panel_a(c, box, ba)
	toast_room = clampi(int((box.position.y - 26.0) / 28.0), 0, 4)
	if who != "sys":
		if has_face:
			var pr := Rect2(22, box.position.y + 6, 96, 96)
			_portrait(c, who, pr)
			if face_in < 1.0 and face_was != "" and not fx_off:
				c.draw_texture_rect(_face(face_was), pr, false, Color(1, 1, 1, 1.0 - _ease(face_in)))
		var nm: String = Story.WHO[who][0]
		_txt(c, Vector2(tx, box.position.y + 22), nm, 14, C_AMBER)
		c.draw_rect(Rect2(tx, box.position.y + 26, font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x, 1), Color(C_AMBER, 0.5))
	_rich(c, Vector2(tx, box.position.y + head), tw, full, int(dchars), size, C_TEXT if who != "sys" else Color("cad4e5"), dterm_ranges)
	if not fx_off:
		var lk := _gl("Log" if kb_mode else "L1")
		var hint := lk + " log"
		if dterm_id != "" and dmode == "text":
			hint = "%s: %s    %s log" % [_gl("Y"), str(jdata[dterm_id]["title"]), lk]
		c.draw_string(font, Vector2(box.end.x - 310, box.position.y + 13), hint, HORIZONTAL_ALIGNMENT_RIGHT, 300, 11, Color(C_DIM, 0.75))
	if dmode == "choice":
		var n := dchoices.size()
		var rh := float(size + 9)
		var lh := float(size + 4)
		# A choice too long for one line (Large Text) wraps onto more lines; its row grows to fit.
		var lines := []
		var hs: Array[float] = []
		var h := 12.0
		var tallest := 0.0
		for ch in dchoices:
			var ls := _fit_lines(rfont, str(ch["t"]), CHOICE_W, size)
			lines.append(ls)
			hs.append(rh + (ls.size() - 1) * lh)
			h += hs[-1]
			tallest = maxf(tallest, hs[-1])
		var page := Vector2i(0, n)
		var paged := h > box.position.y - 8.0
		if paged:
			# Keep at least one complete row when the dialogue box leaves little room.
			page = _choice_page(hs, maxf(tallest, box.position.y - 20.0 - CHOICE_FOOTER), dsel)
			h = 12.0 + CHOICE_FOOTER
			for i in range(page.x, page.y):
				h += hs[i]
		var r := Rect2(16, maxf(4.0, box.position.y - 4 - h), 608, h)
		c.draw_set_transform(Vector2(0, (1.0 - _ease(pick_in)) * 12.0))
		_panel_a(c, r, maxf(ba, 0.9))
		toast_room = clampi(int((r.position.y - 26.0) / 28.0), 0, 4)
		dlg_gap = box.position.y - r.end.y
		var ak: Dictionary = S.get("ak", { })
		var y := r.position.y + 6
		for i in range(page.x, page.y):
			var ch: Dictionary = dchoices[i]
			var rhi: float = hs[i]
			_hit(Rect2(r.position.x + 4, y, r.size.x - 8, rhi), "choice", i)
			var asked: bool = ak.has(_ckey(ch))
			if i == dsel:
				var highlight := Rect2(r.position.x + 4, y, r.size.x - 8, rhi)
				if paged:
					_box(c, highlight, Color(C_AMBER, 0.18))
				else:
					_ebar(c, "choice" + dnode_id, highlight, Color(C_AMBER, 0.18))
				_txt(c, Vector2(r.position.x + 12, y + rh - 7), ">", 15, C_AMBER)
			for k in lines[i].size():
				c.draw_string(rfont, Vector2(r.position.x + 28, y + rh - 7 + k * lh), lines[i][k], HORIZONTAL_ALIGNMENT_LEFT, CHOICE_W, size, C_TEXT if i == dsel else (Color(C_DIM, 0.55) if asked else C_DIM))
			var yy := y
			y += rhi
			if _major(ch):
				var dp := Vector2(r.end.x - 20, yy + rhi / 2.0)
				c.draw_colored_polygon(PackedVector2Array([dp + Vector2(0, -6), dp + Vector2(6, 0), dp + Vector2(0, 6), dp + Vector2(-6, 0)]), C_AMBER)
			elif asked:
				c.draw_string(font, Vector2(r.end.x - 70, yy + rh - 8), "asked", HORIZONTAL_ALIGNMENT_RIGHT, 56, 10, Color(C_DIM, 0.6))
		if paged:
			var line_y := r.end.y - CHOICE_FOOTER
			c.draw_line(Vector2(r.position.x + 8, line_y), Vector2(r.end.x - 8, line_y), C_LINE)
			var label := "Choices %d–%d of %d" % [page.x + 1, page.y, n]
			c.draw_string(font, Vector2(r.position.x, line_y + 19), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 12, C_DIM)
			for dir: int in [-1, 1]:
				var target := page.x - 1 if dir == -1 else page.y
				if target < 0 or target >= n:
					continue
				var nav := Rect2(r.position.x + 8 if dir == -1 else r.end.x - 96, line_y + 2, 88, 26)
				_hit(nav, "choice-page", target)
				_box(c, nav, Color(C_AMBER, 0.12))
				c.draw_string(font, nav.position + Vector2(0, 17), "Previous" if dir == -1 else "More", HORIZONTAL_ALIGNMENT_CENTER, nav.size.x, 12, C_AMBER)
	elif dchars >= full.length():
		if int(time * 2.5) % 2 == 0:
			c.draw_colored_polygon(PackedVector2Array([Vector2(600, 372), Vector2(612, 372), Vector2(606, 380)]), C_AMBER)
	c.draw_set_transform(Vector2.ZERO)

func _d_pause(c: CanvasItem) -> void:
	# Whatever was on screen stays there, behind the panel.
	if pause_back == St.MINI:
		mini.draw(c)
		hits.clear()
		if how_on:
			mini.how(c, [["B", "Back"]])
			_hit(Rect2(0, 0, 640, 400), "menu", menu_i)
			return
	elif pause_back == St.CARDS:
		_d_cards(c)
		hits.clear()
	elif pause_back == St.DIALOG and str(dnode.get("bg", "")) != "":
		_scene_pan(c, str(dnode["bg"]))
	c.draw_rect(Rect2(0, 0, 640, 400), Color(0.03, 0.02, 0.08, 0.7))
	var items := _pause_items()
	var h := 86.0 + items.size() * 25.0
	var top := 200.0 - h / 2.0
	_panel(c, Rect2(180, top, 280, h))
	_ctxt(c, top + 30, "Paused", 19, C_TEXT)
	var ob := _objective_line()
	if joy_lost:
		c.draw_string(font, Vector2(190, top + 50), "Controller disconnected", HORIZONTAL_ALIGNMENT_CENTER, 260, 13, C_AMBER)
	elif ob != "":
		c.draw_string(font, Vector2(190, top + 50), "Now: " + ob, HORIZONTAL_ALIGNMENT_CENTER, 260, 12, C_TEAL)
	_ebar(c, "pause", Rect2(190, top + 78.0 + menu_i * 25.0 - 18, 260, 24), Color(1, 1, 1, 0.07))
	for i in items.size():
		var y := top + 78.0 + i * 25.0
		_hit(Rect2(190, y - 18, 260, 24), "menu", i)
		_ctxt(c, y, items[i], 15, C_AMBER if i == menu_i else C_DIM)

const VERSION := "1.29.0"
const SLOTS := 5
const WORLD_ORDER := ["sedge", "oum", "kiln", "halcyon", "gala", "verdance", "tycho", "quiet", "brink", "ember", "concord", "exchange", "mags", "went", "reach", "weekend", "clinker", "harbour", "earth", "tessera"]
const MAJOR_KEYS := ["sedge", "oum", "kiln", "halcyon", "gala", "verdance", "tycho", "quiet", "brink", "ember", "exchange", "mags", "went", "reach", "weekend", "clinker", "harbour", "tz_out"]
const CFG_DEF := { "music": 8, "sound": 8, "voice": 8, "amb": 6, "speed": 0, "auto": 0, "run": 0, "diff": 0, "skipok": 1, "compass": 1, "marks": 1, "asides": 1, "rests": 1,
	"tsize": 0, "font": 0, "boxa": 2, "bright": 5, "flash": 1, "cb": 0, "fps": 0, "swap": 0, "glyph": 0, "win": 0, "dz": 1, "rumble": 1, "hudhint": 0 }
const SET_PAGES := ["Game", "Display", "Sound", "Controls"]
const SET_ROWS := {
	"Game": [["speed", "Text speed", ["Normal", "Fast", "Instant"]], ["auto", "Auto-advance text", ["Off", "On"]], ["run", "Always run", ["Off", "On"]],
		["diff", "Puzzle difficulty", ["Standard", "Relaxed"]], ["skipok", "Offer to skip a puzzle", ["Off", "On"]], ["compass", "Objective arrow", ["Off", "On"]], ["marks", "Mark unexamined things", ["Off", "On"]],
		["asides", "Remarks and chatter", ["Off", "On"]]],
	"Display": [["tsize", "Text size", ["Normal", "Large"]], ["font", "Reading font", ["Standard", "Dyslexia-friendly"]], ["boxa", "Dialogue box", ["Light", "Medium", "Solid", "Opaque"]],
		["bright", "Brightness", 11], ["flash", "Flashes and shake", ["Off", "On"]], ["cb", "Colour-blind cues", ["Off", "On"]], ["fps", "Battery saver (40 fps)", ["Off", "On"]], ["win", "Picture", ["Full screen", "Window"]]],
	"Sound": [["music", "Music", 11], ["sound", "Effects", 11], ["voice", "Voices", 11], ["amb", "Ambience", 11], ["rests", "Music takes rests", ["Off", "On"]]],
	"Controls": [["swap", "Swap confirm and back", ["Off", "On"]], ["glyph", "Button labels", ["Xbox", "PlayStation", "Nintendo"]], ["dz", "Stick deadzone", ["Small", "Normal", "Large"]],
		["rumble", "Rumble", ["Off", "On"]], ["hudhint", "Button hints", ["Fade", "Always", "Off"]], ["@binds", "Change the buttons", 0], ["@controls", "Controls list", 0], ["@howto", "How to play", 0]],
}
const SET_ABOUT := {
	"speed": "How quickly people's words appear.", "auto": "Goes on to the next line by itself, once there's been time to read it.",
	"run": "You run without holding anything. Hold the run button to walk instead.", "diff": "Relaxed gives more time, more room and gentler puzzles. It can be changed whenever you like.",
	"skipok": "After a few tries, a puzzle or activity offers to let you past.", "compass": "The arrow at the edge of the screen that points to your mission.",
	"marks": "A small mark on things that you haven't looked at yet.", "asides": "What Quill says as you walk, and what people say to each other.",
	"tsize": "Bigger words in conversations and the Codex.", "font": "A typeface with heavier feet, that some people find easier.", "boxa": "How much of the picture shows through behind the words.",
	"bright": "The whole picture, lighter or darker.", "flash": "Turn this off if quick changes of light or a shaking picture bother you.", "cb": "Adds shapes and marks wherever colour is carrying the meaning.",
	"fps": "Smooth enough, and kinder to a battery.", "win": "F11 does the same thing at any time.",
	"music": "", "sound": "Footsteps, doors, and the small noises.", "voice": "The voices under people's words.", "amb": "Wind, water, engines, and the birds.", "rests": "The music stops now and then, and lets the place be heard.",
	"swap": "For anybody whose thumb learned it the other way round.", "glyph": "What the buttons are called on the screen.", "dz": "How far the stick moves before it counts. Larger, if you drift.",
	"rumble": "", "hudhint": "The row of buttons in the corner as you walk.", "@binds": "Give any job to a different button or key.", "@controls": "Everything that the buttons do.", "@howto": "The whole game, in nine lines.",
	"@reset": "Only this page. The others stay as they are.",
}
const BOXA := [0.6, 0.8, 0.94, 1.0]
const TIPS := ["Hold {Run} to run.", "{Map} opens the map. Places you have visited can be reached from there.", "If you missed a line, {L1} opens the log while people are talking, and {Log} opens it afterwards.",
	"Hold {R1} during a conversation to fast-forward.", "{Y} asks for a hint: a nudge, a clearer hint, or a straight answer.", "A small diamond marks a choice that will last.",
	"The game saves after every conversation and every door.", "{X} opens the Codex. New entries are marked with a dot.", "Track a mission in the Codex with {A} to point the arrow at it.",
	"Photo mode is in the pause menu.", "Settings has four pages. {L1} and {R1} turn them."]
var cfg: Dictionary = CFG_DEF.duplicate()
var vol_music: int:
	get:
		return _c("music")
	set(v):
		cfg["music"] = v
var vol_sound: int:
	get:
		return _c("sound")
	set(v):
		cfg["sound"] = v
var text_speed: int:
	get:
		return _c("speed")
	set(v):
		cfg["speed"] = v
var voice_on: bool:
	get:
		return _c("voice") > 0
	set(v):
		cfg["voice"] = 8 if v else 0
var rfont: Font
var dys_font: Font = null
var hits: Array = []
var tap_frame := -1
var saves_mode := ""
var saves_prev := ""
var saves_i := 0
var saves_info: Array = []
var saves_src := -1
var chapter_file := ""
var ngp_on := false
var ngp_slot := 0
var ngp_j: Array = []
var shown_loc := ""
var set_page := 0
var menu_items: Array = []
var menu_title := ""
var menu_back: int = 0
var menu_sel := 0
var note_lines: Array = []
var note_back: int = 0
var note_t := 0.0
var note_done: Callable = Callable()
var notices: Array = []
var megan_shown := false
var info_action: Callable = Callable()
var info_msg := ""
var trace: Array = []
var beat := 0
var wd_thread: Thread = null
var wd_run := true
var wd_fired := false
var last_wall := 0.0
var gal: Dictionary = { "scenes": [], "music": [] }
var gal_dirty := false
var ingame := false
var conf_no: Callable = Callable()
var end_world := ""
var kb_mode := false
var binds = preload("res://buttons.gd").new()
var kb_frame := -9






var last_away := 0
var last_when := 0
var hand_font: Font = null
var second: Dictionary = { }

const NOTE_KINDS := ["Something looked wrong", "Text or wording", "Confusing, or I got stuck", "Sound", "Too slow or too fast", "I loved this", "Something else"]
var jot_kind := ""
var jot_text := ""
var jot_img: Image = null
var jot_back: int = 3



var dlog: Array = []
var dnode_id := ""
var choice_t := 0.0
var auto_t := 0.0
var ff_t := 0.0
var major_ok := false
var dterm_id := ""
var dterm_ranges: Array = []
var pause_back: int = 3
var codex_back: int = 3
var log_back: int = 3
var log_scroll := 0
var banner_t := 0.0
var banner_s := ""
var cam_look := Vector2.ZERO
var amb: AudioStreamPlayer = null
var cur_amb := ""
var amb_want := ""
var wx := ""
var mark_t := 0.0
var marks: Dictionary = { }
var eff_where: Dictionary = { }
var talk_warps: Dictionary = { }
var guessing := false   # the arrow points at something that cannot help yet
var skipped := 0        # steps of the tracked mission the arrow had to pass over
var goal_now := { }     # what the arrow is after: the effects that would move the mission on
var pin_idle := false   # nothing can be done yet for the mission the player chose to track
var serving := ""       # the mission the arrow last found something to do for
var serving_for := ""   # ...and the mission that was being tracked when it did
var follows := { }      # mission -> missions handed out by the one line that completes it
var obj: Dictionary = { }
var push_t := 0.0
var obj_show_t := 0.0
var fx_quick := false
var tip_i := 0
var photo_off := Vector2.ZERO
var photo_cap := 0
var photo_msg := 0.0
var photo_path := ""



var warp_travel := false
var warp_lines: Array = []




var prev_st := -1
var st_t := 0.0
var idle_t := 0.0
var ease_y: Dictionary = { }



var map_tex: Dictionary = { }
var gcol: Dictionary = { }
var travel: Array = []
var travel_i := 0
var map_exits: Array[Dictionary] = []
var map_exit_i := 0
var map_exits_tab := false
var jr_tab := 0
var jr_scroll := 0
var gal_tab := 0
var gal_i := 0
var gal_view := false
var roll_t := 0.0
var roll_lines: Array = []
var jworld_tot: Dictionary = { }








var open_t := 0.0
var intro: CanvasLayer = null
var intro_on := false

# Ground that is laid rather than grown keeps straight edges; water gets a shore.
const BUILT_GROUND := "mpwgdbtDWICB67"
const WATER_GROUND := "rcSH0"



func _c(k: String) -> int:
	return int(cfg.get(k, CFG_DEF.get(k, 0)))

func _boot_extras() -> void:
	rfont = font
	_fix_journal()
	if ResourceLoader.exists("res://font/opendyslexic.woff"):
		dys_font = load("res://font/opendyslexic.woff")
	amb = AudioStreamPlayer.new()
	amb.volume_db = -60
	add_child(amb)
	if AudioServer.get_bus_index("Music") < 0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "Music")
	for p in mus:
		var mp: AudioStreamPlayer = p
		mp.bus = "Music"
	for i in 40:
		motes.append([randf() * 320.0, randf() * 200.0, randf()])
	_gal_apart()
	_load_gallery()
	_index_missions()
	_apply_cfg()
	Input.joy_connection_changed.connect(_on_joy)
	kb_mode = Input.get_connected_joypads().is_empty()
	_check_files()
	_check_last_run()
	if ResourceLoader.exists("res://font/caveat.woff"):
		hand_font = load("res://font/caveat.woff")
	if FileAccess.file_exists("res://second.json"):
		var sd = JSON.parse_string(FileAccess.get_file_as_string("res://second.json"))
		if sd is Dictionary:
			second = sd
	if _c("win") == 1:
		_apply_win()
	if not fx_off and not sim_build:
		_studio()
	_tr("boot " + VERSION)
	if not fx_off:
		wd_thread = Thread.new()
		wd_thread.start(_watchdog)
	_latest_slot()

func _apply_cfg() -> void:
	rfont = dys_font if (_c("font") == 1 and dys_font != null) else font
	Engine.max_fps = 40 if _c("fps") == 1 else 0
	var b: float = 0.7 + 0.06 * _c("bright")
	if world != null:
		world.modulate = Color(b, b, b)
		ui.modulate = Color(b, b, b)
	var dz: float = [0.25, 0.45, 0.6][clampi(_c("dz"), 0, 2)]
	for a in ["left", "right", "up", "down"]:
		InputMap.action_set_deadzone(a, dz)
	binds.apply()
	_apply_volume()

func _gl(letter: String) -> String:
	return binds.label(letter)

func _gtxt(s: String) -> String:
	for k in ["A", "B", "X", "Y", "L1", "R1", "Start", "Run", "Map", "Log"]:
		s = s.replace("{" + k + "}", _gl(k))
	return s

func _controls() -> Array:
	if kb_mode:
		return ["Arrow keys      Move, choose", "Enter      Talk, look, confirm, next line", _gl("Run") + " (hold)      Run", "Esc      Pause while playing; back in menus",
			_gl("X") + "      Codex and missions", _gl("Y") + "      Hint; in a conversation, look up a term", _gl("Map") + "      Map and travel", _gl("Log") + "      Conversation log",
			"%s and %s      Turn pages and tabs; hold %s to fast-forward" % [_gl("L1"), _gl("R1"), _gl("R1")],
			"Mouse      Hold to walk; click to talk or choose; right-click: back", "Typing      Names can be typed straight from the keyboard", "F11      Full screen, or a window"]
	return ["Either stick, D-pad      Move, choose", _gl("A") + "      Talk, look, confirm, next line", _gl("Run") + " (hold)      Run", _gl("B") + "      Back; also next line",
		_gl("X") + "      Codex and missions", _gl("Y") + "      Hint; in a conversation, look up a term", _gl("L1") + "      Map and travel; in a conversation, the log",
		_gl("R1") + "      Conversation log; hold in a conversation to fast-forward", _gl("Start") + "      Pause", "Touch screen      Hold to walk; tap to talk and choose"]

func _howto() -> Array:
	return ["You are an ambassador. There is no combat and no way to lose.", "Walk up to people and things and press " + _gl("A") + ".", "Conversations offer choices. Some of them last; those carry a small diamond.",
		"Missions and everything you learn are kept in the Codex (" + _gl("X") + ").", "Stuck? " + _gl("Y") + " offers a nudge, a clearer hint, or the answer.",
		"The arrow at the edge of the screen points to the mission you are tracking.", _gl("Map") + " opens the map. You can travel to places you have already been.",
		"The game saves by itself after every conversation and every door.", "Stop whenever you like. Chapter endings are good places to rest."]

func _rumble(weak: float, strong: float, dur: float) -> void:
	if _c("rumble") == 0 or fx_off:
		return
	for j in Input.get_connected_joypads():
		Input.start_joy_vibration(j, weak, strong, dur)

func _tr(s: String) -> void:
	trace.append("%7.1f %s" % [Time.get_ticks_msec() / 1000.0, s])
	if trace.size() > 80:
		trace = trace.slice(trace.size() - 80)

func _docs_dir() -> String:
	var base := OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
	if base == "":
		var home := OS.get_environment("HOME")
		base = home.path_join("Documents") if home != "" else OS.get_user_data_dir()
	var p := base.path_join("Envoy")
	DirAccess.make_dir_recursive_absolute(p)
	return p

func _fmt_time(pt: float) -> String:
	var mins := int(pt / 60.0)
	return "%dh %02dm" % [mins / 60, mins % 60]

func _fmt_when(unix: int) -> String:
	if unix <= 0:
		return ""
	var bias: int = int(Time.get_time_zone_from_system().get("bias", 0)) * 60
	var dt := Time.get_datetime_dict_from_unix_time(unix + bias)
	var mon: String = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"][int(dt["month"]) - 1]
	return "%d %s, %02d:%02d" % [int(dt["day"]), mon, int(dt["hour"]), int(dt["minute"])]

func _set_rows() -> Array:
	var rows: Array = SET_ROWS[SET_PAGES[set_page]].duplicate()
	rows.append(["@reset", "Reset this page", 0])
	rows.append(["@back", "Back", 0])
	return rows

func _leave_options() -> void:
	_sfx("back", -10)
	menu_i = menu_keep
	st = opt_back

func _note(lines: Array, back: int, done: Callable = Callable()) -> void:
	note_lines = lines
	note_back = back
	note_done = done
	note_t = 0.0
	st = St.NOTE

func _u_note(d: float) -> void:
	note_t += d
	if (note_t > 0.8 or fx_off) and (_just("ok") or _just("back")):
		_sfx("ok", -10)
		st = note_back
		if note_done.is_valid():
			note_done.call()

func _d_note(c: CanvasItem) -> void:
	if not opening.shown():
		_scene(c, "title", 0.62)
	var h := 60.0 + note_lines.size() * 24.0
	var top := 200.0 - h / 2.0
	c.draw_rect(Rect2(70, top, 500, h), Color(0.09, 0.13, 0.21, 0.72))
	c.draw_rect(Rect2(70, top, 500, 1.5), Color(C_AMBER, 0.6))
	c.draw_rect(Rect2(70, top + h - 1.5, 500, 1.5), Color(C_AMBER, 0.6))
	for i in note_lines.size():
		var a: float = clampf((note_t - i * 0.3) / 0.6, 0.0, 1.0) if not fx_off else 1.0
		_ctxt(c, top + 46 + i * 24, str(note_lines[i]), 17 if i == 0 else 15, Color(C_AMBER if i == 0 else C_TEXT, a))
	if note_t > 0.8:
		_btns(c, top + h + 24, [["A", "Continue"]])

const MENU_ROWS := 9
var menu_top := 0

func _open_menu(title: String, items: Array, back: int) -> void:
	menu_top = 0
	menu_title = title
	menu_items = items
	menu_back = back
	menu_sel = 0
	st = St.MENU

func _u_menu() -> void:
	if _u_confirm():
		return
	var n := menu_items.size()
	if _rep("down"):
		menu_sel = (menu_sel + 1) % n
		_sfx("move", -12)
	if _rep("up"):
		menu_sel = (menu_sel + n - 1) % n
		_sfx("move", -12)
	if _just("back") or _just("pause"):
		_sfx("back", -10)
		st = menu_back
		if n > 0 and str(menu_items[n - 1][0]) == "Back": # the button and the row go to the same place
			(menu_items[n - 1][1] as Callable).call()
		return
	if _just("ok"):
		_sfx("ok", -10)
		var cb: Callable = menu_items[mini(menu_sel, n - 1)][1]
		cb.call()

func _d_menu(c: CanvasItem) -> void:
	_scene(c, "space_transit", 0.5)
	_ctxt(c, 46, menu_title, 22, C_TEXT)
	var n := menu_items.size()
	# Long lists scroll: at most MENU_ROWS rows show, the selected one always among them.
	var rows := mini(n, MENU_ROWS)
	menu_top = clampi(menu_top, maxi(0, menu_sel - rows + 1), mini(menu_sel, n - rows))
	_panel(c, Rect2(170, 70, 300, 30 + rows * 28))
	_ebar(c, "list", Rect2(176, 102.0 + (menu_sel - menu_top) * 28.0 - 19, 288, 26), Color(1, 1, 1, 0.08))
	for r in rows:
		var i := menu_top + r
		var y := 102.0 + r * 28.0
		_hit(Rect2(176, y - 19, 288, 26), "list", i)
		_ctxt(c, y, str(menu_items[i][0]), 15, C_AMBER if i == menu_sel else C_DIM)
	if menu_top > 0:
		c.draw_colored_polygon(PackedVector2Array([Vector2(314, 82), Vector2(326, 82), Vector2(320, 75)]), C_DIM)
	if menu_top + rows < n:
		var yb := 70.0 + 30 + rows * 28 - 6
		c.draw_colored_polygon(PackedVector2Array([Vector2(314, yb - 7), Vector2(326, yb - 7), Vector2(320, yb)]), C_DIM)
	_btns(c, 384, [["A", "Select"], ["B", "Back"]])

func _slot_path(i: int) -> String:
	return "user://envoy_save.json" if i == 0 else "user://envoy_save_%d.json" % (i + 1)

func _read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var parsed := JSON.new()
	if parsed.parse(FileAccess.get_file_as_string(path)) != OK:
		return null
	return _validated_save(parsed.data)

func _validated_save(d: Variant) -> Variant:
	if not (d is Dictionary and d.get("S") is Dictionary and maps.has(d.get("map"))):
		return null
	for key in ["px", "py"]:
		if not (d.get(key) is float or d.get(key) is int) or not is_finite(float(d[key])):
			return null
	var state: Dictionary = d["S"]
	for key in ["snaps", "lg", "j"]:
		if not (state.get(key, []) is Array):
			return null
	for key in ["vis", "m", "ak"]:
		if not (state.get(key, {}) is Dictionary):
			return null
	for entry in state.get("lg", []):
		if not (entry is Array) or entry.size() < 2:
			return null
	for entry in state.get("j", []):
		if not (entry is String):
			return null
	for chapter in state.get("snaps", []):
		if not (chapter is String) or chapter.is_empty() or not chapter.is_valid_filename():
			return null
	var appearance = d.get("look", {})
	if not (appearance is Dictionary):
		return null
	var limits := {"avatar": 2, "track": TRACKS.size(), "visor": VISORS.size(), "pack": PACKS.size()}
	for key in limits:
		var v = appearance.get(key, 0)
		if not (v is int or v is float) or not is_finite(float(v)) or v != floor(float(v)) or v < 0 or v >= limits[key]:
			return null
	var legacy = appearance.get("suit", 0)
	if not (legacy is int or legacy is float) or not is_finite(float(legacy)):
		return null
	for pair in [[state, "pt"], [d, "when"]]:
		var value = pair[0].get(pair[1], 0)
		if not (value is int or value is float) or not is_finite(float(value)):
			return null
	if not (state.get("intro_pending", false) is bool) or not DIRS.has(d.get("face", "d")):
		return null
	return d

# .old is a former primary kept for rollback; .new was only staged, never committed.
func _read_slot(path: String) -> Dictionary:
	for ext in ["", ".old", ".bak"]:
		var candidate: String = path + ext
		var d: Variant = _read_json(candidate)
		if d != null:
			return { "path": candidate, "data": d }
	return { }

func _slot_info(i: int) -> Dictionary:
	var source := _read_slot(_slot_path(i))
	if source.is_empty():
		return { "ok": false }
	var d: Dictionary = source["data"]
	var s: Dictionary = d["S"]
	var lk = d.get("look", { })
	var her: bool = (lk is Dictionary) and int(lk.get("avatar", 0)) == 1
	return { "ok": true, "name": str(d.get("name", "")), "her": her, "place": str(maps[d["map"]]["name"]), "pt": float(s.get("pt", 0.0)), "when": int(d.get("when", 0)),
		"done": bool(s.get("earth_done", false)) or bool(s.get("tessera_done", false)), "snaps": s.get("snaps", []), "j": s.get("j", []), "look": lk }

func _refresh_saves() -> void:
	saves_info = []
	for i in SLOTS:
		saves_info.append(_slot_info(i))

func _any_save() -> bool:
	for inf in saves_info:
		if inf["ok"]:
			return true
	return false

func _any_done() -> bool:
	for inf in saves_info:
		if inf["ok"] and inf["done"]:
			return true
	return false

func _latest_slot() -> void:
	_refresh_saves()
	var best := 0
	var bw := -1
	for i in SLOTS:
		var inf: Dictionary = saves_info[i]
		if inf["ok"] and int(inf["when"]) > bw:
			bw = int(inf["when"])
			best = i
	_set_slot(best)

func _delete_slot(i: int) -> bool:
	var dir := DirAccess.open("user://")
	if dir == null:
		return false
	var p := _slot_path(i).get_file()
	# Clear fallbacks first; don't delete a primary and leave a fallback to reappear.
	for ext in [".new", ".tmp", ".bak", ".old", ""]:
		if dir.file_exists(p + ext) and dir.remove(p + ext) != OK:
			_refresh_saves()
			return false
	for fn in dir.get_files():
		if fn.begins_with("envoy_ch_%d_" % (i + 1)):
			dir.remove(fn)
	_refresh_saves()
	return true

# Copy and export should use the same verified file as Load.
func _slot_text(i: int) -> String:
	var source := _read_slot(_slot_path(i))
	return "" if source.is_empty() else FileAccess.get_file_as_string(source["path"])

# Before installation the staging directory holds the old chapters. A verified
# journal records which names are new, so a restart can undo a partial copy.
func _recover_chapters(i: int, rollback := false) -> void:
	var path := _slot_path(i)
	var stage := path + ".chapters"
	if not DirAccess.dir_exists_absolute(stage):
		return
	var dir := DirAccess.open(stage)
	if dir == null:
		return
	var prefix := "envoy_ch_%d_" % (i + 1)
	var journal := stage.path_join("journal")
	var installed := false
	if FileAccess.file_exists(journal):
		var data := JSON.new()
		if data.parse(FileAccess.get_file_as_string(journal)) != OK or not (data.data is Dictionary):
			return
		var record: Dictionary = data.data
		installed = not rollback and FileAccess.file_exists(path) and FileAccess.get_sha256(path) == record.get("hash", "")
		if not installed:
			for fn in record.get("added", []):
				if fn is String and fn.begins_with(prefix) and fn.is_valid_filename():
					var extra: String = "user://" + fn
					if FileAccess.file_exists(extra) and DirAccess.remove_absolute(extra) != OK:
						return
	for fn in dir.get_files():
		if fn.begins_with(prefix) and not installed:
			if dir.rename(fn, "user://" + fn) != OK:
				return
		elif fn.begins_with(prefix) or fn.begins_with("new-") or fn == "pending":
			dir.remove(fn)
	if dir.file_exists("journal"):
		dir.remove("journal")
	DirAccess.remove_absolute(stage)

func _replace_slot(i: int, txt: String, keep_ch := false, copy_from := -1) -> bool:
	if keep_ch:
		return _install_slot(i, txt)
	var dir := DirAccess.open("user://")
	if dir == null or txt == "" or fail_saves:
		return false
	var parsed := JSON.new()
	if parsed.parse(txt) != OK or _validated_save(parsed.data) == null:
		return false
	var prefix := "envoy_ch_%d_" % (i + 1)
	var stage := _slot_path(i) + ".chapters"
	# Recover before staging so a previous interruption cannot erase old snapshots.
	_recover_chapters(i)
	if dir.make_dir(stage) != OK:
		return false
	var incoming := {}
	var ok := true
	if copy_from >= 0:
		var d: Dictionary = parsed.data
		for lc in d["S"].get("snaps", []):
			var src := _chapter_path(copy_from, lc)
			var dst := _chapter_path(i, lc).get_file()
			var temp := stage.path_join("new-" + dst)
			if (dir.dir_exists(dst) or _read_json(src) == null or dir.copy(src, temp) != OK
					or FileAccess.get_file_as_string(temp) != FileAccess.get_file_as_string(src)):
				ok = false
				break
			incoming[dst] = temp
	var moved := []
	if ok:
		for fn in dir.get_files():
			if fn.begins_with(prefix):
				if dir.rename(fn, stage.path_join(fn)) != OK:
					ok = false
					break
				moved.append(fn)
	if ok:
		var added := []
		for fn in incoming:
			if not moved.has(fn):
				added.append(fn)
		var pending := stage.path_join("pending")
		var journal := JSON.stringify({"hash": txt.sha256_text(), "added": added})
		var f := FileAccess.open(pending, FileAccess.WRITE)
		if f == null:
			ok = false
		else:
			f.store_string(journal)
			f.close()
			ok = FileAccess.get_file_as_string(pending) == journal and dir.rename(pending, stage.path_join("journal")) == OK
	if ok:
		for fn in incoming:
			if dir.rename(incoming[fn], fn) != OK:
				ok = false
				break
			if _read_json("user://" + fn) == null:
				ok = false
				break
	ok = ok and _install_slot(i, txt)
	_recover_chapters(i, not ok)
	return ok

func _install_slot(i: int, txt: String) -> bool:
	var path := _slot_path(i)
	var nw := path + ".new"
	var dir := DirAccess.open("user://")
	if dir == null or txt == "" or fail_saves:
		return false
	var f := FileAccess.open(nw, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(txt)
	f.close()
	if _read_json(nw) == null or FileAccess.get_file_as_string(nw) != txt:
		dir.remove(nw.get_file())
		return false
	var p := path.get_file()
	var old := p + ".old"
	var moved_primary := false
	if _read_json(path) != null:
		# The current primary is valid, so a stale rollback can now be discarded.
		if dir.file_exists(old) and dir.remove(old) != OK:
			dir.remove(nw.get_file())
			return false
		if dir.rename(p, old) != OK:
			dir.remove(nw.get_file())
			return false
		moved_primary = true
	elif dir.file_exists(p) and dir.remove(p) != OK:
		# An unreadable primary must not overwrite the only good rollback copy.
		dir.remove(nw.get_file())
		return false
	var ok := not fail_install and dir.rename(nw.get_file(), p) == OK and _read_json(path) != null
	if not ok:
		if dir.file_exists(p):
			dir.remove(p)
		if moved_primary:
			dir.rename(old, p) # If this fails, Load still reads the retained .old.
		if dir.file_exists(nw.get_file()):
			dir.remove(nw.get_file())
		_refresh_saves()
		return false
	# The new save is installed and reads back: only now clear what belonged to the old one.
	for ext in [".old", ".bak", ".tmp"]:
		if dir.file_exists(p + ext):
			dir.remove(p + ext)
	_refresh_saves()
	return true

func _without_history(txt: String) -> String:
	var parser := JSON.new()
	if parser.parse(txt) != OK or _validated_save(parser.data) == null:
		return ""
	var d: Dictionary = parser.data
	if not d["S"].has("snaps") and not d.has("gallery"):
		return txt
	d["S"].erase("snaps")
	d.erase("gallery")
	return JSON.stringify(d)

func _copy_slot(a: int, b: int) -> bool:
	if a == b or not _replace_slot(b, _slot_text(a), false, a):
		return false
	_gal_copy(a, b)
	return true

func _open_saves(mode: String) -> void:
	saves_mode = mode
	_refresh_saves()
	# Something new goes in an empty save if there is one, and never starts out pointing at a game.
	saves_i = _empty_slot() if mode in ["new", "chapter"] else slot
	st = St.SAVES

func _empty_slot() -> int:
	for i in SLOTS:
		if not saves_info[i]["ok"]:
			return i
	return slot

func _saves_title() -> String:
	return { "load": "Load game", "new": "New game: choose a save", "copy": "Copy Save %d to..." % (saves_src + 1), "chapter": "Replay a chapter: choose a save to use",
		"export": "Export a save", "import": "Import a save" }.get(saves_mode, "Saves")

func _continue_game() -> void:
	var mid := func ():
		if _load():
			if S.get("intro_pending", false):
				_show_intro()
				return
			st = St.PLAY
			ingame = true
			_music(M["music"])
			var ob := _objective_line()
			fx_lines = [str(M["name"]), ("Now: " + ob) if ob != "" else "Ambassador " + pname, _tip()]
		else:
			st = St.TITLE
	var after := func ():
		if st != St.PLAY:
			return
		var line := _away_line()
		if line != "":
			var ob := _objective_line()
			var t = line
			if last_away >= 3 and ob != "":
				var place := str(M["name"])
				t = [line, ("We're at %s. " % place if map_id != "ship" else "") + "Where we had got to: %s%s %s" % [ob, "" if ob.right(1) in ["?", "!", "."] else ".", _objective_about()]]
			nodes["_away"] = { "who": "quill", "t": t, "to": "" }
			start_dialog("_away")
	_fade(mid, 2.4, [], 0.0, after)
	fx_quick = not fx_off

func _begin_new() -> void:
	ngp_on = false
	if _any_done():
		var src: Dictionary = { }
		for i in SLOTS:
			var inf: Dictionary = saves_info[i]
			if inf["ok"] and inf["done"] and (src.is_empty() or int(inf["when"]) > int(src["when"])):
				src = inf
				ngp_slot = i
		ngp_j = (src["j"] as Array).duplicate()
		var yes := func ():
			ngp_on = true
			_to_create()
		var no := func ():
			_to_create()
		_ask("New Game Plus: start with the Codex that Ambassador %s filled in? It gives the whole story away. Choose No if this is your first time." % src["name"], yes, no)
	else:
		_to_create()

func _u_saves() -> void:
	if _u_confirm():
		return
	if _rep("down"):
		saves_i = (saves_i + 1) % SLOTS
		_sfx("move", -12)
	if _rep("up"):
		saves_i = (saves_i + SLOTS - 1) % SLOTS
		_sfx("move", -12)
	var inf: Dictionary = saves_info[saves_i]
	var full: bool = inf["ok"]
	var who: String = " (%s)" % inf["name"] if full else ""
	var i := saves_i
	if _just("back"):
		_sfx("back", -10)
		if saves_mode == "copy":
			saves_mode = saves_prev
		elif saves_mode in ["export", "import"]:
			_latest_slot()
			_open_extras()
			menu_sel = 1 + int(_any_done()) + int(saves_mode == "import")
		else:
			var was := saves_mode
			st = St.TITLE
			_latest_slot()
			menu_i = maxi(0, _title_items().find("New Game" if was == "new" else "Load Game"))
			if was == "chapter" and _any_done():
				_open_chapters()
		return
	if (saves_mode == "load" or saves_mode == "new") and full:
		if _just("journal"):
			saves_src = i
			saves_prev = saves_mode
			saves_mode = "copy"
			saves_i = _empty_slot()
			_sfx("ok", -10)
			return
		if _just("hint"):
			_ask("Delete Save %d%s? This cannot be undone." % [i + 1, who], func ():
				if _delete_slot(i):
					_latest_slot()
				else:
					_note(["The save could not be deleted", "", "Check that its files can be written."], St.SAVES))
			return
	if not _just("ok"):
		return
	_sfx("ok", -10)
	match saves_mode:
		"load":
			if full:
				_set_slot(i)
				_continue_game()
		"new":
			var go := func ():
				_set_slot(i)
				_begin_new()
			if full:
				_ask("Start a new game in Save %d? The game there%s will be replaced once you begin." % [i + 1, who], go)
			else:
				go.call()
		"copy":
			if i != saves_src:
				var cp := func ():
					if _copy_slot(saves_src, i):
						saves_mode = saves_prev
					else:
						_note(["The save could not be copied", "", "Save %d was left as it was." % (i + 1)], St.SAVES)
				if full:
					_ask("Replace Save %d%s with a copy of Save %d?" % [i + 1, who, saves_src + 1], cp)
				else:
					cp.call()
		"chapter":
			var ch := func ():
				var txt := FileAccess.get_file_as_string(chapter_file) if _read_json(chapter_file) != null else ""
				# Replaying into the slot the chapter came from keeps that slot's other chapters.
				var same := chapter_file.get_file().begins_with("envoy_ch_%d_" % (i + 1))
				if not _replace_slot(i, txt if same else _without_history(txt), same):
					_note(["The chapter could not be loaded", "", "Save %d was left as it was." % (i + 1)], St.SAVES)
					return
				if not full:
					_gal_copy(clampi(int(chapter_file.get_file().get_slice("_", 2)) - 1, 0, SLOTS - 1), i)
				_set_slot(i)
				_continue_game()
			if full:
				_ask("Replace Save %d%s with this chapter? It uses the look saved with it." % [i + 1, who], ch)
			else:
				ch.call()
		"export":
			if full:
				var dest := _docs_dir().path_join("envoy-save-%d.json" % (i + 1))
				var dir2 := DirAccess.open("user://")
				var source := _read_slot(_slot_path(i))
				var ok2: bool = dir2 != null and not source.is_empty() and dir2.copy(source["path"], dest) == OK
				if ok2:
					# The pictures go in the same file. Without them it's still a good save.
					_save_gallery()
					var whole: Dictionary = source["data"].duplicate()
					whole["gallery"] = _gallery_data(_gal_path(i))
					var words := JSON.stringify(whole)
					var fw := FileAccess.open(dest + ".tmp", FileAccess.WRITE)
					if fw != null:
						fw.store_string(words)
						fw.close()
						if FileAccess.get_file_as_string(dest + ".tmp") == words:
							dir2.rename(dest + ".tmp", dest)
						else:
							dir2.remove(dest + ".tmp")
				_note(["Save exported" if ok2 else "The save could not be exported", "", dest], St.SAVES)
		"import":
			var src := _docs_dir().path_join("envoy-save-%d.json" % (i + 1))
			var d: Variant = _read_json(src)
			if d == null and FileAccess.file_exists(src):
				_note(["This file is incomplete or invalid.", "", "Your save has not changed."], St.SAVES)
			elif d == null:
				_note(["Nothing to import for Save %d" % (i + 1), "", "Put a file with this name here first:", src], St.SAVES)
			else:
				var im := func ():
					if not _replace_slot(i, _without_history(FileAccess.get_file_as_string(src))):
						_note(["The file could not be imported", "", "Save %d was left as it was." % (i + 1)], St.SAVES)
						return
					var pics = d.get("gallery")
					if pics is Dictionary and pics.get("scenes") is Array and pics.get("music") is Array:
						_gal_put(i, pics)
					elif not full:
						_gal_put(i, {})
				if full:
					_ask("Replace Save %d%s with the imported file?" % [i + 1, who], im)
				else:
					im.call()

func _d_saves(c: CanvasItem) -> void:
	_ctxt(c, 29, _saves_title(), 20, C_TEXT)
	for i in SLOTS:
		var r := Rect2(54, 41 + i * 63, 532, 58)
		var sel := i == saves_i
		_hit(r, "slot", i)
		_panel(c, r)
		if sel:
			_box(c, r, Color(C_AMBER, 0.14), 7)
			_ring(c, r)
		var inf: Dictionary = saves_info[i] if i < saves_info.size() else { "ok": false }
		var right := r.end.x - 14.0
		var tag := "Save %d" % (i + 1)
		if not inf["ok"]:
			_txt(c, Vector2(r.position.x + 70, r.position.y + 35), "Empty", 17, C_DIM)
			_rtxt(c, right, r.position.y + 24, tag, 13, C_TEAL)
			continue
		var fc := "ev_f" if (inf["her"] and _has_her()) else "ev"
		c.draw_texture_rect(_face(fc), Rect2(r.position.x + 10, r.position.y + 7, 44, 44), false)
		_txt(c, Vector2(r.position.x + 70, r.position.y + 25), "Ambassador " + str(inf["name"]), 17, C_TEXT)
		_txt(c, Vector2(r.position.x + 70, r.position.y + 46), str(inf["place"]), 13, C_AMBER)
		_rtxt(c, right, r.position.y + 24, ("Story finished      " if inf["done"] else "") + tag, 13, C_TEAL)
		_rtxt(c, right, r.position.y + 46, "%s played, %s" % [_fmt_time(inf["pt"]), _fmt_when(inf["when"])], 12, C_DIM)
	if saves_mode == "chapter":
		_ctxt(c, 371, "A replay uses the outfit and field suit saved with that chapter.", 12, C_TEAL)
	var tidy := [["X", "Copy"], ["Y", "Delete"]] if saves_mode == "load" or saves_mode == "new" else []
	_btns(c, 384, [["A", "Choose"]] + tidy + [["B", "Back"]])

# Text that ends at x.
func _rtxt(c: CanvasItem, x: float, y: float, words: String, size: int, col: Color) -> void:
	c.draw_string(font, Vector2(x - 400.0, y), words, HORIZONTAL_ALIGNMENT_RIGHT, 400, size, col)

func _to_title() -> void:
	_evening_off()
	menu_i = 0
	st = St.TITLE
	ingame = false
	_latest_slot()
	_music("title")

func _quit() -> void:
	wd_run = false
	if st == St.PLAY:
		_save()
	_save_gallery()
	get_tree().quit()

func _open_extras() -> void:
	_refresh_saves()
	var items := [["Gallery  (new on display)" if _gal_any_new() else "Gallery", Callable(self, "_open_gallery")]]
	if _any_done():
		items.append(["Replay a chapter", Callable(self, "_open_chapters")])
	items.append(["Export a save", Callable(self, "_open_saves").bind("export")])
	items.append(["Import a save", Callable(self, "_open_saves").bind("import")])
	items.append(["How to play", Callable(self, "_extras_info").bind(0)])
	items.append(["Credits", Callable(self, "_extras_info").bind(1)])
	items.append(["Back", func (): st = St.TITLE])
	_open_menu("Extras", items, St.TITLE)

func _extras_info(k: int) -> void:
	if k == 0:
		_open_info("How to play", _howto(), St.MENU, _howto)
	else:
		_open_info("Credits", _credits(), St.MENU)

func _open_chapters() -> void:
	var items := []
	for i in SLOTS:
		var inf: Dictionary = saves_info[i]
		if not inf["ok"] or not inf["done"]:
			continue
		for lc in inf["snaps"]:
			var path := _chapter_path(i, lc)
			if _read_json(path) != null:
				items.append(["%s: %s" % [inf["name"], str(lc).capitalize()], Callable(self, "_pick_chapter").bind(path)])
	items.append(["Back", func ():
		_open_extras()
		menu_sel = 1])
	_open_menu("Replay a chapter", items, St.TITLE)

func _pick_chapter(path: String) -> void:
	chapter_file = path
	_open_saves("chapter")

func _flush_trace() -> void:
	var f := FileAccess.open("user://envoy_trace.log", FileAccess.WRITE)
	if f:
		f.store_string("\n".join(PackedStringArray(trace)))

func _watchdog() -> void:

	while wd_run:
		OS.delay_msec(1000)
		var b := beat
		if b > 0 and Time.get_ticks_msec() - b > 8000 and not wd_fired:
			wd_fired = true
			var f := FileAccess.open("user://envoy_hang.txt", FileAccess.WRITE)
			if f:
				f.store_string("Envoy %s stopped responding at %s\nstate %d, map %s, line %s\n" % [VERSION, Time.get_datetime_string_from_system(), st, map_id, dnode_id])
				f.close()

func _stop_audio() -> void:
	if music_fade != null and music_fade.is_valid():
		music_fade.kill()
	for player in mus + sfx_pool + [amb, tune, under, sounds.out if sounds != null else null]:
		if is_instance_valid(player):
			player.stop()
			player.stream = null
	streams.clear()

func _exit_tree() -> void:
	_stop_audio()
	wd_run = false
	if wd_thread != null and wd_thread.is_started():
		wd_thread.wait_to_finish()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		wd_run = false
		if st == St.PLAY or (st == St.PAUSE and pause_back == St.PLAY and ingame):
			_save()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if (st in [St.PLAY, St.DIALOG, St.CARDS] or (st == St.MINI and not mini.done)) and not fx_off:
			if st == St.PLAY:
				_save()
			_open_pause(st)

var joy_lost := false # said on the pause panel until one comes back

func _on_joy(_device: int, connected: bool) -> void:
	if connected:
		if joy_lost:
			joy_lost = false
			toasts.append(["Controller connected", 3.0, "now"])
		return
	# With another controller still attached, a conversation can carry on.
	if st == St.PLAY or (st in [St.DIALOG, St.CARDS, St.MINI] and Input.get_connected_joypads().is_empty()):
		_open_pause(st)
	joy_lost = Input.get_connected_joypads().is_empty()
	if st != St.PAUSE:
		toasts.append(["Controller disconnected", 5.0, "now"])

func _wake_check() -> void:
	var now := Time.get_unix_time_from_system()
	if last_wall > 0.0 and now - last_wall > 5.0 and not fx_off:
		_tr("gap %.0f s" % (now - last_wall))
		if st in [St.PLAY, St.DIALOG, St.CARDS, St.MINI]:
			_open_pause(st)
	last_wall = now
	if wd_fired:

		wd_fired = false
		_tr("recovered from a long hitch")
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://envoy_hang.txt"))

func _check_files() -> void:
	if not FileAccess.file_exists("res://manifest.json"):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://manifest.json"))
	if not (d is Array):
		return
	var missing := 0
	for p in d:
		if not ResourceLoader.exists("res://" + str(p)):
			missing += 1
	if missing > 0:
		notices.append(["Some game files are missing", "", "%d of %d files could not be found." % [missing, (d as Array).size()], "The download may be incomplete. Please copy the game again."])

func _check_last_run() -> void:
	if FileAccess.file_exists("user://envoy_hang.txt"):
		var dir := DirAccess.open("user://")
		if dir != null:
			dir.rename("envoy_hang.txt", "envoy_hang_last.txt")
		notices.append(["Envoy stopped responding last time", "", "Your game is safe. It saves after every conversation and every door.", "A note about what happened has been kept.",
			"If it happens again, choose Report a problem in the pause menu."])

func _report_lines() -> Array:
	return ["Version      " + VERSION, "Save      %d, Ambassador %s" % [slot + 1, pname], "Place      %s [%s]" % [str(M.get("name", "")), map_id],
		"Position      %d, %d" % [int(ppos.x / TS), int(ppos.y / TS)], "Last line      " + dnode_id, "Playtime      " + _fmt_time(float(S.get("pt", 0.0))), "",
		"Take a photo of this screen, or save a report file to send."]

func _open_report() -> void:
	_open_info("Report a problem", _report_lines(), St.PAUSE)
	info_action = func ():
		var stamp := Time.get_datetime_string_from_system().replace(":", "-")
		var path := _docs_dir().path_join("envoy-report-%s.txt" % stamp)
		var txt := "\n".join(PackedStringArray(_report_lines().slice(0, 6))) + "\n\nRecent events:\n" + "\n".join(PackedStringArray(trace)) + "\n"
		for extra in ["user://envoy_hang_last.txt", "user://logs/godot.log"]:
			if FileAccess.file_exists(extra):
				var body := FileAccess.get_file_as_string(extra)
				txt += "\n---- %s ----\n%s\n" % [extra, body.substr(maxi(0, body.length() - 6000))]
		var f := FileAccess.open(path, FileAccess.WRITE)
		if f:
			f.store_string(txt)
			f.close()
			info_msg = "Saved: " + path
		else:
			info_msg = "The report could not be saved. A photo of this screen will do."

# Each save has a gallery of its own, so that nobody is shown what somebody else has seen.
# Until 1.24 there was one for all of them. It stays the first save's, and the others that
# were already being played were each given a copy of it, once (see _gal_apart).
const GALLERY_FILE := "user://envoy_gallery.json"
var gal_slot := -1

func _gal_path(i: int) -> String:
	return GALLERY_FILE if i <= 0 else "user://envoy_gallery_%d.json" % (i + 1)

var gallery_warned := false

func _gallery_data(path: String) -> Dictionary:
	if FileAccess.file_exists(path):
		var parser := JSON.new()
		if parser.parse(FileAccess.get_file_as_string(path)) != OK:
			return {}
		var d = parser.data
		if d is Dictionary and d.get("scenes") is Array and d.get("music") is Array:
			return d
	return {}

# Every game that was being played when the galleries came apart gets its copy straight away,
# before a new game in the first save can start that gallery again.
const GAL_APART := "user://envoy_gallery_apart"
func _gal_apart() -> void:
	if FileAccess.file_exists(GAL_APART):
		return
	var from := GALLERY_FILE
	var d := _gallery_data(from)
	var older := _gallery_data(from + ".bak")
	if not older.is_empty() and (d.is_empty() or older["scenes"].size() > d["scenes"].size()):
		from += ".bak"
		d = older
	if not d.is_empty():
		for i in range(1, SLOTS):
			if _slot_info(i)["ok"] and _gallery_data(_gal_path(i)).is_empty() and _gallery_data(_gal_path(i) + ".bak").is_empty():
				if DirAccess.copy_absolute(from, _gal_path(i)) != OK:
					return # It'll be tried again next time.
	_gal_back()
	var f := FileAccess.open(GAL_APART, FileAccess.WRITE)
	if f != null:
		f.store_string("1")

# 1.25.0 could empty a gallery. What each save shows that it has seen goes back on the wall.
func _gal_back() -> void:
	var back: RefCounted = null
	for i in SLOTS:
		var source := _read_slot(_slot_path(i))
		if source.is_empty():
			continue
		if back == null:
			back = preload("res://gallery_back.gd").new(nodes, maps, _line_key)
		var d: Dictionary = source["data"]
		var states := [d["S"]]
		for lc in d["S"].get("snaps", []):
			var ch = _read_json(_chapter_path(i, lc))
			if ch is Dictionary and ch.get("S") is Dictionary:
				states.append(ch["S"])
		var lk = d.get("look", {})
		var who := "_f" if lk is Dictionary and int(lk.get("avatar", 0)) == 1 and _has_her() else "_m"
		var found: Dictionary = back.seen(states, _cards_seen)
		var wall := _gallery_data(_gal_path(i))
		if wall.is_empty():
			wall = _gallery_data(_gal_path(i) + ".bak")
		if wall.is_empty():
			wall = { "scenes": [], "music": [] }
		var had := JSON.stringify(wall)
		var marked: Array = wall["seen"] if wall.get("seen") is Array else (wall["scenes"].map(func (x): return "s:" + str(x)) + wall["music"].map(func (x): return "m:" + str(x)))
		for kind in ["scenes", "music"]:
			for x in found[kind]:
				var name := str(x)
				if kind == "scenes":
					name = str(SCENE_ALIAS.get(name, name))
					if ResourceLoader.exists("res://hd/scene/%s.jpg" % (name + who)):
						name += who
					if not ResourceLoader.exists("res://hd/scene/%s.jpg" % name):
						continue
				elif not Story.Gallery.MUSIC.has(name):
					continue
				if not wall[kind].has(name):
					wall[kind].append(name)
					marked.append(kind.left(1) + ":" + name)
		if JSON.stringify(wall) != had:
			wall["seen"] = marked
			_gal_put(i, wall)

func _cards_seen(s: Dictionary) -> Array:
	var out := []
	if not s.get("intro_pending", false):
		for t in Story.INTRO:
			out.append(t[1])
	if s.get("launched", false):
		for card in Story.ending(s.duplicate(true)).get("cards", []):
			if card.size() > 2:
				out.append(card[2])
	for w in MAJOR_KEYS:
		if s.get(w + "_done", false):
			for card in Story.world_ending(w, s.duplicate(true)).get("cards", []):
				if card.size() > 2:
					out.append(card[2])
	return out

# Puts a gallery (or an empty one) in a save, whatever was there before.
func _gal_put(i: int, d: Dictionary) -> void:
	_save_gallery()
	var f := FileAccess.open(_gal_path(i), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(d if not d.is_empty() else { "scenes": [], "music": [], "seen": [] }))
		f.close()
	if gal_slot == i:
		gal_dirty = false
		_load_gallery()

func _load_gallery() -> void:
	gal_slot = slot
	var path := _gal_path(slot)
	var d := _gallery_data(path)
	if d.is_empty():
		d = _gallery_data(path + ".bak")
		if d.is_empty():
			gal = { "scenes": [], "music": [] }
			gal_dirty = false
			return
		gal_dirty = true
	else:
		gal_dirty = false
	gal = d
	for bad in ["woven_light"]:
		gal["scenes"].erase(bad)
	if not (gal.get("seen") is Array):
		var sn := []
		for x in gal["scenes"]:
			sn.append("s:" + str(x))
		for x in gal["music"]:
			sn.append("m:" + str(x))
		gal["seen"] = sn
		gal_dirty = true

func _write_gallery() -> bool:
	var path := _gal_path(gal_slot)
	var tmp := path + ".tmp"
	var backup := path + ".bak"
	var dir := DirAccess.open("user://")
	if dir == null or dir.dir_exists(path):
		return false
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	var txt := JSON.stringify(gal)
	f.store_string(txt)
	f.close()
	if _gallery_data(tmp).is_empty() or FileAccess.get_file_as_string(tmp) != txt:
		return false
	if not _gallery_data(path).is_empty():
		if dir.copy(path, backup) != OK or FileAccess.get_file_as_string(backup) != FileAccess.get_file_as_string(path):
			return false
	return dir.rename(tmp, path) == OK and FileAccess.get_file_as_string(path) == txt

# The pictures go along when a save is copied, or its Codex is carried into a new game.
func _gal_copy(a: int, b: int) -> void:
	if a == b:
		return
	_save_gallery()
	_gal_put(b, _gallery_data(_gal_path(a)))

func _save_gallery() -> void:
	if not gal_dirty:
		return
	if _write_gallery():
		gal_dirty = false
		gallery_warned = false
	elif not gallery_warned:
		gallery_warned = true
		toasts.append(["Gallery not saved. Will retry on the next save.", 6.0])

func _gal_new(key: String) -> bool:
	return not (gal.get("seen", []) as Array).has(key)

func _gal_any_new() -> bool:
	for x in gal["scenes"]:
		if ResourceLoader.exists("res://hd/scene/%s.jpg" % str(x)) and _gal_new("s:" + str(x)):
			return true
	for x in gal["music"]:
		if Story.Gallery.MUSIC.has(x) and _gal_new("m:" + str(x)):
			return true
	return false

func _gal_mark(key: String) -> void:
	if not (gal.get("seen") is Array):
		gal["seen"] = []
	if not gal["seen"].has(key):
		gal["seen"].append(key)
		gal_dirty = true

func _gal_add(kind: String, n: String) -> void:
	if sim_mode or n == "" or fx_off:
		return
	var a: Array = gal[kind]
	if not a.has(n):
		a.append(n)
		gal_dirty = true

func _away_line() -> String:
	if not _flag("has_quill") or last_when <= 0 or sim_mode:
		return ""
	var hours := (Time.get_unix_time_from_system() - float(last_when)) / 3600.0
	last_when = 0
	var days := int(hours / 24.0)
	last_away = days
	var pick := randi() % 2
	if hours < 20.0:
		return ""
	if hours < 48.0:
		return ["A day, by my count. I kept the hours, then let them go. It seemed unkind to hold them.", "You were away a day. Nothing moved that should not have. I checked twice, which is once more than I needed to."][pick]
	if days <= 7:
		return ["%d days. I have kept your place in the log, and the kettle at a temperature I would call hopeful.", "%d days, Ambassador. I rehearsed several greetings. This is the short one."][pick] % days
	return ["%d days. I rounded down. Everything is where you left it, including me.", "It has been %d days. I mention it only because I am the one who mentions things."][pick] % days

func _open_notes() -> void:
	var items := []
	items.append(["Just mark this moment (no typing)", Callable(self, "_jot_quick")])
	for k in NOTE_KINDS:
		items.append([k, Callable(self, "_jot_start").bind(k)])
	items.append(["Back", Callable(self, "_jot_cancel")])
	jot_back = pause_back
	_open_menu("Leave a note", items, St.PAUSE)

func _jot_quick() -> void:
	jot_kind = "Marked moment"
	jot_text = ""
	_jot_save()

func _jot_cancel() -> void:
	st = St.PAUSE

func _jot_start(kind: String) -> void:
	jot_kind = kind
	jot_text = ""
	st = St.JOT

func _notes_path() -> String:
	return _docs_dir().path_join("envoy-notes.txt")

func _notes_count() -> int:
	var p := _notes_path()
	if not FileAccess.file_exists(p):
		return 0
	return FileAccess.get_file_as_string(p).count("\n#")

func _jot_save() -> void:
	var n := _notes_count() + 1
	var p := _notes_path()
	var old := FileAccess.get_file_as_string(p) if FileAccess.file_exists(p) else "ENVOY: notes from play. Send this file (and the pictures beside it) back to Claude.\n"
	var pic := ""
	if jot_img != null and not jot_img.is_empty():
		pic = "envoy-note-%d.jpg" % n
		var im: Image = jot_img.duplicate()
		if im.get_width() > 1280:
			im.resize(1280, int(1280.0 * im.get_height() / im.get_width()))
		im.save_jpg(_docs_dir().path_join(pic), 0.82)
	var last := ""
	if dlog.size() > 0:
		last = (str(dlog[-1][0]) + ": " if str(dlog[-1][0]) != "" else "") + str(dlog[-1][1]).left(160)
	var entry := "\n#%d  %s  [%s]  v%s\n" % [n, Time.get_datetime_string_from_system().replace("T", " ").left(16), jot_kind, VERSION]
	entry += "Where: %s [%s] at %d,%d. Save %d, %s, %s played.\n" % [str(M.get("name", "")), map_id, int(ppos.x / TS), int(ppos.y / TS), slot + 1, pname, _fmt_time(float(S.get("pt", 0.0)))]
	entry += "Last line: [%s] %s\n" % [dnode_id, last]
	if jot_text.strip_edges() != "":
		entry += "Note: %s\n" % jot_text.strip_edges()
	if pic != "":
		entry += "Picture: %s\n" % pic
	var f := FileAccess.open(p, FileAccess.WRITE)
	if f:
		f.store_string(old + entry)
		f.close()
		toasts.append(["Note %d saved, in Documents, in the Envoy folder" % n, 5.0])
	else:
		toasts.append(["The note could not be saved", 5.0])
	_tr("note %d %s" % [n, jot_kind])
	st = jot_back

func _u_jot() -> void:
	if Engine.get_process_frames() - kb_frame <= 1:
		return
	if _just("ok"):
		_sfx("ok", -10)
		_jot_save()
	elif _just("back"):
		_sfx("back", -10)
		st = St.PAUSE

func _d_jot(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 0, 640, 400), Color(0.04, 0.05, 0.11, 0.92))
	_panel(c, Rect2(90, 76, 460, 248))
	_ctxt(c, 108, "Leave a note", 20, C_TEXT)
	_ctxt(c, 132, jot_kind, 14, C_AMBER)
	_ctxt(c, 158, "The place, the last line and a picture of the screen are saved with it.", 12, C_DIM)
	_box(c, Rect2(114, 176, 412, 96), Color(1, 1, 1, 0.07))
	if jot_text == "":
		_txt(c, Vector2(124, 196), "Add a few words with a keyboard if you like (Steam + X on a Deck)", 12, C_DIM)
	else:
		_wrap(c, Vector2(124, 196), 392, jot_text + ("_" if int(time * 2.0) % 2 == 0 else ""), 13, C_TEXT)
	_btns(c, 298, [["A", "Save note"], ["B", "Cancel"]])

func _held(a: String) -> bool:
	return fx_phase == 0 and Input.is_action_pressed(a)

func _hit(r: Rect2, kind: String, i: int) -> void:
	hits.append([r, kind, i])

func _key_name(k: InputEventKey) -> void:

	kb_frame = Engine.get_process_frames()
	if k.keycode == KEY_BACKSPACE:
		if name_buf.length() > 0:
			name_buf = name_buf.substr(0, name_buf.length() - 1)
			_sfx("back", -12)
	elif k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER:
		if not k.echo:
			_name_done()
	elif k.keycode == KEY_ESCAPE:
		if not k.echo:
			_sfx("back", -10)
			name_edit = false
	elif k.unicode >= 32 and k.unicode != 127:
		var ch := String.chr(k.unicode)
		if ch == " " or ch == "-" or ch == "'" or ch.to_lower() != ch.to_upper():
			_name_add(ch.to_upper())

func _input(ev: InputEvent) -> void:
	if st == St.BINDS and binds.heard(ev):
		return
	if ev is InputEventKey:
		var k := ev as InputEventKey
		if k.pressed:
			kb_mode = true
			if k.keycode == KEY_F11 and not k.echo:
				cfg["win"] = 1 - _c("win")
				_apply_win()
				_save_settings()
				return
			if st == St.CREATE and name_edit and fx_phase == 0:
				_key_name(k)
			elif st == St.JOT:
				kb_frame = Engine.get_process_frames()
				if k.keycode == KEY_BACKSPACE:
					jot_text = jot_text.substr(0, maxi(0, jot_text.length() - 1))
				elif (k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER) and not k.echo:
					_jot_save()
				elif k.keycode == KEY_ESCAPE and not k.echo:
					st = St.PAUSE
				elif k.unicode >= 32 and k.unicode != 127 and jot_text.length() < 240:
					jot_text += String.chr(k.unicode)
		return
	if ev is InputEventJoypadButton or (ev is InputEventJoypadMotion and absf((ev as InputEventJoypadMotion).axis_value) > 0.5):
		kb_mode = false
		_pointer(false)
		return
	if ev is InputEventMouseMotion:
		_hover(ev as InputEventMouseMotion)
		return
	var mb := ev as InputEventMouseButton
	if mb != null and mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
		way_held = false
	if mb == null or not mb.pressed or fx_phase != 0:
		return
	kb_mode = true
	if not confirm.is_empty():
		# Never let a slot or pause row underneath the prompt queue a confirmation.
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			virt.clear()
			virt.append("back")
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			for h in hits:
				if h[1] == "conf" and h[0].has_point(mb.position):
					conf_i = int(h[2])
					virt.clear()
					virt.append("ok")
					tap_frame = Engine.get_process_frames()
					break
		return
	if mb.button_index == MOUSE_BUTTON_RIGHT:
		virt.append("back")
		return
	if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		if st != St.PLAY:
			virt.append("up" if mb.button_index == MOUSE_BUTTON_WHEEL_UP else "down")
		return
	if mb.button_index != MOUSE_BUTTON_LEFT:
		return
	var p: Vector2 = mb.position
	if st == St.MAP and _map_wayfinding_tap(p):
		return
	for h in hits:
		var r: Rect2 = h[0]
		if r.has_point(p):
			if str(h[1]) == "choice-page":
				if st == St.DIALOG and dmode == "choice" and confirm.is_empty():
					dsel = int(h[2])
					_sfx("move", -12)
					return
				continue
			match str(h[1]):
				"menu": menu_i = int(h[2])
				"choice": dsel = int(h[2])
				"travel":
					if st != St.MAP:
						continue
					travel_i = int(h[2])
				"map-close":
					if st == St.MAP:
						virt.append("back")
						tap_frame = Engine.get_process_frames()
						return
					continue
				"conf": continue
				"create-suit-step":
					if st != St.CREATE or name_edit:
						continue
					create_row = _create_rows().find("suit")
					_cycle_suit(int(h[2]))
					tap_frame = Engine.get_process_frames()
					return
				"opt": opt_i = int(h[2])
				"list": menu_sel = int(h[2])
				"slot": saves_i = int(h[2])
				"hud":
					if st == St.PLAY:
						virt.append(["journal", "hint", "tabl"][int(h[2])])
						tap_frame = Engine.get_process_frames()
						return
					continue
				"bind": binds.sel = int(h[2])
				"bind-tab":
					virt.append("tabr")
					tap_frame = Engine.get_process_frames()
					return
				"create": create_row = int(h[2])
			virt.append("ok")
			tap_frame = Engine.get_process_frames()
			return
	if st == St.PLAY:
		_point_to(p)
		return
	if st in [St.DIALOG, St.CARDS, St.SUMMARY, St.NOTE, St.OPEN] and confirm.is_empty() and not (st == St.DIALOG and dmode == "choice"):
		virt.append("ok")
		tap_frame = Engine.get_process_frames()

# ---------------------------------------------------------------- the mouse, or a finger
# Pressed on the ground, you walk there, and go on walking for as long as it's held. Pressed
# on somebody or something, you walk up to it and talk.
var way_on := false
var way_held := false
var way_at := Vector2.ZERO
var way_who = null
var way_stuck := 0.0
var way_t := 0.0
var way_was := Vector2.ZERO

func _point_to(p: Vector2) -> void:
	var at: Vector2 = world.get_global_transform().affine_inverse() * p
	way_on = true
	way_held = true
	way_at = at
	way_who = null
	way_stuck = 0.0
	way_t = 0.0
	way_was = ppos
	var how := 999.0
	for a in actors:
		var e: Dictionary = a["e"]
		if str(e.get("node", "")) == "" or e["kind"] == "door" or e.get("auto", false) or not _vis(e):
			continue
		var r := _zone(a)
		if e["kind"] == "npc":
			r = Rect2(r.position.x - 4, r.position.y - 26, 24, 38)
		var off := at.distance_to(r.get_center())
		if r.has_point(at) and off < how:
			how = off
			way_who = a
	if way_who != null and way_who == _nearest():
		way_on = false
		virt.append("ok")

# Which way to walk, if the mouse has said so. Anything else that moves you puts a stop to it.
func _way(d: float) -> Vector2:
	if not way_on:
		return Vector2.ZERO
	way_t += d
	if way_who != null:
		way_at = _zone(way_who).get_center()
		if way_who == _nearest():
			way_on = false
			_sfx("ok", -10)
			_talk_to(way_who)
			return Vector2.ZERO
	elif way_held and way_t > 0.2:
		way_at = world.get_global_transform().affine_inverse() * get_viewport().get_mouse_position()
	var off := way_at - ppos
	if off.length() < 5.0:
		way_on = way_held
		return Vector2.ZERO
	way_stuck = way_stuck + d if ppos.distance_to(way_was) < 0.3 else 0.0
	way_was = ppos
	if way_stuck > 0.7 and not way_held:
		way_on = false
	return off.normalized()

func _hover(ev: InputEventMouseMotion) -> void:
	if ev.relative.length() < 0.5:
		return
	_pointer(true)
	if fx_phase != 0:
		return
	for h in hits:
		if not h[0].has_point(ev.position):
			continue
		var i := int(h[2])
		if not confirm.is_empty():
			if h[1] == "conf":
				conf_i = i
			continue
		var was := [menu_i, dsel, opt_i, menu_sel, saves_i, binds.sel]
		match str(h[1]):
			"menu": menu_i = i
			"choice": dsel = i
			"opt": opt_i = i
			"list": menu_sel = i
			"slot": saves_i = i
			"bind": binds.sel = i
		if was != [menu_i, dsel, opt_i, menu_sel, saves_i, binds.sel]:
			_sfx("move", -16)
		return

# The pointer keeps out of the way until it's wanted.
var pointer_t := 3.0
func _pointer(on: bool) -> void:
	pointer_t = 3.0 if on else 0.0
	var want := Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_HIDDEN
	if Input.mouse_mode != want and not fx_off:
		Input.mouse_mode = want

func _apply_win() -> void:
	if fx_off or DisplayServer.get_name() == "headless":
		return
	var full := DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
	if _c("win") == 1 and full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		var room := DisplayServer.screen_get_usable_rect().size
		var size := Vector2i(640, 400) * maxi(1, mini(int(room.x * 0.9) / 640, int(room.y * 0.9) / 400))
		DisplayServer.window_set_size(size)
		DisplayServer.window_set_position(DisplayServer.screen_get_usable_rect().position + (room - size) / 2)
	elif _c("win") == 0 and not full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _tip() -> String:
	tip_i = (tip_i + 1 + randi() % 3) % TIPS.size()
	if TIPS[tip_i] == "Hold {Run} to run.":
		return _run_hint() + "."
	return _gtxt(TIPS[tip_i])

# With Always Run on, the same button walks instead.
func _run_hint() -> String:
	return _gtxt("Hold {Run} to walk" if _c("run") == 1 else "Hold {Run} to run")

func _log_add(who: String, txt: String) -> void:
	dlog.append([who, txt])
	if dlog.size() > 120:
		dlog = dlog.slice(dlog.size() - 120)

func _nw(id: String) -> void:
	var d: Dictionary = S.get("nw", { })
	d[id] = 1
	S["nw"] = d

# Aboard, between one place and the next, Quill writes up the small things.
func _quills_log() -> void:
	var fresh := Story.Log.fresh(S, _cond)
	if fresh.is_empty():
		return
	for id in fresh:
		_nw(id)
	if S[Story.Log.SEEN].size() >= 3:
		S["ql_some"] = true
	toasts.append(["Quill has written something down", 4.0])

func _has_new(tab: String) -> bool:
	var d: Dictionary = S.get("nw", { })
	for id in d:
		if tab == "":
			return true
		if tab == "Missions" and mdata.has(id):
			return true
		if jdata.has(id) and jdata[id]["cat"] == tab:
			return true
		if tab == Story.Log.TAB and str(id).begins_with("ql_"):
			return true
	return false

func _amb(n: String) -> void:
	if n == cur_amb or amb == null:
		return
	cur_amb = n
	amb_in = 0.0
	if amb.playing:
		amb.stop()
	if n == "":
		return
	var s = _stream(n, "ogg")
	if s == null:
		return
	amb.stream = s
	amb.volume_db = -80.0
	amb.play()

# How loud the place itself is: it comes up over a second, and further when the
# music is taking a rest.
var amb_in := 0.0
var amb_up := 0.0

# The beds are recorded some way below the music, and this keeps them there.
const AMB_DB := -18.0

func _u_amb(d: float) -> void:
	sounds.tick(d, st == St.PLAY and cur_amb != "" and _c("amb") > 0, AMB_DB + 3.0 + _vol_db(_c("amb")) + amb_up * 0.5)
	if amb == null or not amb.playing:
		return
	amb_in = minf(1.0, amb_in + d)
	amb_up = move_toward(amb_up, REST_AMB if resting > 0.0 else 0.0, d * 2.0)
	amb.volume_db = AMB_DB + _vol_db(_c("amb")) + amb_up + linear_to_db(maxf(amb_in, 0.02)) if _c("amb") > 0 else -80.0

func _gshare(chars: String) -> float:
	var g: String = M.get("ground", "")
	if g == "":
		return 0.0
	var n := 0
	for ch in chars:
		n += g.count(ch)
	return float(n) / float(g.length())

func _map_mood() -> void:
	_map_weather()
	amb_want = sounds.bed(map_id, amb_want)

func _map_weather() -> void:

	wx = ""
	amb_want = ""
	if M.has("bg"):
		amb_want = "amb_hum" if str(M.get("music", "")) in ["ship", "concord", "exchange", "mags", "went", "reach"] else "amb_room"
		return
	if M.get("suit", false):
		amb_want = "amb_hum"
		return
	if _gshare("s43") > 0.15:
		wx = "snow"
		amb_want = "amb_wind"
	elif _gshare("AL") > 0.1:
		wx = "ember"
		amb_want = "amb_wind"
	elif _gshare("JMOQ") > 0.2:
		wx = "rain"
		amb_want = "amb_rain"
	elif _gshare("wrcSHX0eq") > 0.12:
		wx = "mist"
		amb_want = "amb_water"
	elif _gshare("N5") > 0.2:
		wx = "dust"
		amb_want = "amb_wind"
	else:
		wx = "motes"
		amb_want = "amb_air"
	if map_id == "campus":
		wx = ""

func _step_sfx() -> String:
	if M.has("bg"):
		return sounds.floor_of(str(M["bg"]))
	var ch := _gch(int(ppos.x / TS), int((ppos.y - 2.0) / TS))
	if ch in "wrcSHXe0":
		return "step_wet"
	if ch in "s43":
		return "step_snow"
	if ch in "lgaohJMOQ98uNAfF":
		return "step_soft"
	return "step_hard"

func _d_warp(c: CanvasItem) -> void:
	if not warp_travel:
		c.draw_rect(Rect2(0, 0, 640, 400), Color(0.02, 0.02, 0.06, clampf(1.0 - absf(warp_t - 0.3) / 0.3, 0, 1)))
		return
	var a := clampf(warp_t / 0.3, 0.0, 1.0) if warp_t < 2.8 else clampf((3.2 - warp_t) / 0.4, 0.0, 1.0)
	c.draw_rect(Rect2(0, 0, 640, 400), Color(0.02, 0.02, 0.06, a))
	if warp_done and warp_lines.size() > 1:
		var la := clampf(minf((warp_t - 0.4) / 0.5, (2.8 - warp_t) / 0.5), 0.0, 1.0)
		c.draw_rect(Rect2(250, 204, 140, 1), Color(C_AMBER, la * 0.7))
		c.draw_string(font, Vector2(0, 190), str(warp_lines[0]), HORIZONTAL_ALIGNMENT_CENTER, 640, 26, Color(C_TEXT, la))
		c.draw_string(font, Vector2(0, 228), str(warp_lines[1]), HORIZONTAL_ALIGNMENT_CENTER, 640, 14, Color(C_AMBER, la))

func _nudge(v: Vector2, amt: float) -> void:

	var horiz := absf(v.x) > absf(v.y)
	var fwd := Vector2(signf(v.x) * 10.0, 0) if horiz else Vector2(0, signf(v.y) * 10.0)
	for k in [3.0, 6.0, 9.0, 12.0]:
		for sg in [-1.0, 1.0]:
			var side := Vector2(0, sg * k) if horiz else Vector2(sg * k, 0)
			var stepv := side.normalized() * minf(amt, k)
			if not _blocked(ppos + side + fwd) and not _blocked(ppos + side + fwd * 0.5) and not _blocked(ppos + side) and not _blocked(ppos + stepv):
				ppos += stepv
				return

func _make_way(v: Vector2) -> void:

	var dir := Vector2(signf(v.x), 0) if absf(v.x) > absf(v.y) else Vector2(0, signf(v.y))
	var box := Rect2(ppos.x - 6, ppos.y - 6, 12, 6)
	box.position += dir * 7.0
	for a in actors:
		var e: Dictionary = a["e"]
		if e["kind"] != "npc" or int(e.get("wander", 0)) == 0 or not _vis(e) or not _zone(a).intersects(box):
			continue
		var perp := Vector2(dir.y, dir.x)
		for cand in [a["pos"] + perp * 24.0, a["pos"] - perp * 24.0, a["pos"] + dir * 24.0]:
			var np: Vector2 = cand
			if not _blocked(np, a) and np.distance_to(ppos) > 16.0:
				a["target"] = np
				a["t"] = 4.0
				return

func _hint_menu() -> void:
	if fx_off:
		_hint(1)
		return
	nodes["_hm"] = { "who": "quill" if _flag("has_quill") else "sys", "t": "How much help would you like?", "ch": [
		{ "t": "A nudge", "to": "!hint:0" }, { "t": "A clearer hint", "to": "!hint:1" }, { "t": "Just tell me where to go", "to": "!hint:2" }, { "t": "Never mind", "to": "" }] }
	start_dialog("_hm")

func _hint(level: int) -> void:
	if level == 1:
		start_dialog(_quill_node())
		return
	var p := _serving()
	var t := ""
	if level == 0:
		t = ("Keep this in mind: %s. %s" % [mdata[p]["title"], mdata[p]["text"]]) if p != "" else Story.hint(S)
	else:
		var wh := _where_text()
		# When the next thing to do is to use a hatch, a ferry or a lift, say only
		# that: the wider advice starts on the far side of it.
		t = wh if wh != "" and obj.has("by") else Story.hint(S) + ((" " + wh) if wh != "" else "")
	nodes["_hint_now"] = { "who": "quill" if _flag("has_quill") else "sys", "t": t, "to": "" }
	start_dialog("_hint_now")

# ---------------------------------------------------------------- guidance --
# One mechanism serves the HUD arrow, "Just tell me where to go" and the map's
# list of ways out. It is driven by the story data, not by tables of places:
#   1. What does the tracked mission need next?  (_goal_ladder)
#      Each unmet "steps" condition in order, then its "done" condition, or
#      failing that the md:<mission> effect that completes it.
#   2. What in the world can bring that about?  (eff_where, _walk_talk)
#      Every entity whose conversation can reach such an effect, and first of
#      all the ones that can reach it now, in the state this save is in.
#   3. How do you get there?  (_route_to)
#      Through doors, and through any conversation that ends by taking you
#      somewhere else: the boarding hatch, a ferry, a lift's list of floors.
# The arrow takes the first need that something within reach can meet, so a
# step that can no longer be done never leaves it pointing at a dead end; and
# the first mission that has such a need (_mission_queue), so one with nothing
# to do for now never leaves it blank while another can be got on with.
# Mission data may carry: "w" (the world it belongs to), "opt" (a side
# mission), "steps" (ordered conditions to meet first), "done" (a condition
# that completes it, for missions the story never closes with md:), "then"
# (the mission that starts when "done" is met) and "until" (a condition after
# which it can no longer be done, and is set aside).

func _mission_world() -> String:
	var loc := str(S.get("loc", ""))
	return "" if loc == "space" else loc

# What Quill says when asked for "a clearer hint", by place.
const QUILL_TALK := { "sedge": "e_quill_sedge", "oum": "eu_quill", "kiln": "ek_quill", "halcyon": "eh_quill", "gala": "eg_quill", "verdance": "evd_quill",
	"tycho": "ty_qs", "quiet": "qm_qs", "brink": "bk_qs", "ember": "em_qs", "concord": "cs_qs", "exchange": "mx_qs", "mags": "mr_qs", "earth": "ea_qs", "tessera": "tz_qs", "went": "wn_qs", "reach": "rc_qs", "weekend": "wd_qs", "clinker": "ck_qs", "harbour": "hb_qs",
	"r_sedge": "rv_qs", "r_oum": "rv_qs", "r_kiln": "rv_qs", "r_halcyon": "rv_qs", "r_gala": "rv_qs", "r_verdance": "rv_qs",
	"r_weekend": "rv_qs", "r_clinker": "rv_qs", "r_harbour": "rv_qs", "r_went": "rv_qs", "r_reach": "rv_qs",
	"r_tycho": "rv_qs", "r_brink": "rv_qs", "r_ember": "rv_qs", "r_quiet": "rv_qs", "r_mags": "rv_qs", "r_exchange": "rv_qs", "r_concord": "rv_qs" }

func _quill_node() -> String:
	return str(QUILL_TALK.get(str(S.get("loc", "")), "_hint"))

# Quill does not wait to be asked when the story turns on what it has to say.
# A line of its own marked "urgent" is spoken as soon as its condition holds,
# so nobody is left wandering for want of pressing the hint button.
func _quill_urgent() -> String:
	if sim_mode or not S.has("j") or _revisiting():
		return ""
	var n: Dictionary = nodes.get(_quill_node(), { })
	for b in n.get("branch", []):
		if _cond(b[0]) and bool(nodes.get(str(b[1]), { }).get("urgent", false)):
			return str(b[1])
	return ""

# The missions the arrow can serve, in the order it tries them: the one the
# player chose to track in the Codex while it is still open, then the open
# main missions of the place they are in, oldest first. Side missions stand in
# only when no main one is open: the arrow does not draw anyone off the story
# and onto an errand they did not ask to follow.
func _mission_queue() -> Array:
	var out := []
	if not S.has("m"):
		return out
	var here := _mission_world()
	var side := []
	for id in S["m"]:
		if int(S["m"][id]) != 0 or not mdata.has(id) or str(mdata[id].get("w", "")) != here:
			continue
		if bool(mdata[id].get("opt", false)):
			side.append(id)
		else:
			out.append(id)
	if out.is_empty():
		out = side
	var pin := str(S.get("pin", ""))
	if pin != "" and mdata.has(pin) and int(S["m"].get(pin, -1)) == 0:
		out.erase(pin)
		out.push_front(pin)
	return out

# The mission the player is tracking: the one they chose, otherwise the one
# the place itself puts first.
func _pinned() -> String:
	var queue := _mission_queue()
	return "" if queue.is_empty() else str(queue[0])

# What the place you are in puts first: its oldest open main mission, which is
# the one Quill's own advice is about, and a side mission only when no main
# one is open.
func _own_mission() -> String:
	if not S.has("m"):
		return ""
	var here := _mission_world()
	var side := ""
	for id in S["m"]:
		if int(S["m"][id]) != 0 or not mdata.has(id) or str(mdata[id].get("w", "")) != here:
			continue
		if not bool(mdata[id].get("opt", false)):
			return id
		if side == "":
			side = id
	return side

# The mission the arrow is serving, which is the tracked one unless nothing
# could be done for that when the arrow last looked (see _objective_target).
func _serving() -> String:
	var p := _pinned()
	if p != "" and p == serving_for and serving != "" and S.has("m") and int(S["m"].get(serving, -1)) == 0:
		return serving
	return p

func _objective_line() -> String:
	if S.has("lv"):
		return "Back to the Wren, when you're ready"
	var p := _serving()
	return str(mdata[p]["title"]) if p != "" and mdata.has(p) else ""

# What it's about, in a sentence, for somebody who has been away.
func _objective_about() -> String:
	var p := _serving()
	return _first_sentence(str(mdata[p].get("text", ""))) if p != "" and mdata.has(p) else ""

func _first_sentence(t: String) -> String:
	var quoted := false
	for i in t.length() - 1:
		var after := t[i + 1]
		if t[i] == "'":
			if not quoted:
				quoted = i == 0 or t[i - 1] in [" ", "("]
				continue
			if not after in [" ", ",", ".", ";", ":", ")"]:
				continue # an apostrophe, or a word that starts with one
			quoted = false
			if i == 0 or not t[i - 1] in [".", "!", "?"]:
				continue
		elif quoted or not t[i] in [".", "!", "?"]:
			continue
		# A very short one hasn't said anything yet.
		if after == " " and i >= 30 and (i + 2 >= t.length() or t[i + 2] != t[i + 2].to_lower() or t[i + 2] == "'"):
			return t.left(i + 1)
	return t

# A mission with a "done" condition completes by itself once that is true,
# and can name the mission that follows it ("then"). One with an "until"
# condition is set aside once that is true, if it was not done by then.
func _mission_sweep(quiet: bool = false) -> void:
	if not S.has("m"):
		return
	var handed_on := false
	for id in S["m"].keys():
		if int(S["m"][id]) != 0 or not mdata.has(id):
			continue
		if not (mdata[id].has("done") and _cond(mdata[id]["done"])):
			# Not done, and the chance to do it has gone: set it aside.
			if mdata[id].has("until") and _cond(mdata[id]["until"]):
				S["m"][id] = 2
				mark_t = 0.0
			continue
		S["m"][id] = 1
		mark_t = 0.0
		if not quiet:
			toasts.append(["Mission complete: " + str(mdata[id]["title"]), 4.0])
			_sfx("sting_done", -9)
			_rumble(0.25, 0.0, 0.18)
		var next := str(mdata[id].get("then", ""))
		if next != "" and mdata.has(next) and not S["m"].has(next):
			S["m"][next] = 0
			handed_on = true
			if not quiet:
				toasts.append(["New mission: " + str(mdata[next]["title"]), 4.0])
				_nw(next)
	# A mission handed on just now may already have what it asks for.
	if handed_on:
		_mission_sweep(quiet)

# Leaving a world settles its missions: what was done is complete, and what
# was still open is set aside (2) so it stops being offered as a thing to do.
func _close_world(world: String, quiet: bool = false) -> void:
	_mission_sweep(quiet)
	if not S.has("m"):
		return
	for id in S["m"]:
		if int(S["m"][id]) == 0 and mdata.has(id) and str(mdata[id].get("w", "")) == world:
			S["m"][id] = 2
	if str(S.get("pin", "")) != "" and int(S["m"].get(str(S["pin"]), 0)) != 0:
		S.erase("pin")

# Saves made before 1.3.10 can hold missions the story never closed, and can
# lack a mission that has since been added between two older ones. Such a
# mission is handed out by the same line that completes the one before it
# (`follows`), so a save in which the earlier one is complete and the later
# one was never given is given it now. What follows then settles it as it
# settles the rest: complete if what it asks was done, set aside if its place
# was left behind.
func _settle_missions() -> void:
	for a in follows:
		if int(S["m"].get(a, -1)) != 1:
			continue
		for b in follows[a]:
			if not S["m"].has(b) and not (mdata[b].has("until") and _cond(mdata[b]["until"])):
				S["m"][b] = 0
	_mission_sweep(true)
	if _flag("launched"):
		_close_world("", true)
	for w in WORLD_ORDER:
		if _flag(str(w) + "_done"):
			_close_world(str(w), true)

# The index keys an effect answers to: "md:<mission>", a flag's name, and for
# an assignment also "<flag>=<value>".
func _eff_keys(s: String) -> Array:
	if s.begins_with("md:"):
		return [s]
	if s.begins_with("j:"):
		return [s.substr(2)]
	if s.begins_with("m:") or s.begins_with("mus:") or s.begins_with("tally:"):
		return []
	if "+" in s:
		return [s.split("+")[0]]
	if "=" in s:
		return [s.split("=")[0], s]
	return [s]

func _idx_eff(s: String, mid: String, i: int, depth: int) -> void:
	for k in _eff_keys(s):
		var arr: Array = eff_where.get(k, [])
		var known := false
		for it in arr:
			if it[0] == mid and it[1] == i:
				known = true
				break
		if not known:
			arr.append([mid, i, depth])
			eff_where[k] = arr

# Which missions are handed out by the very line that completes another:
# where one line, and no other, completes mission A and in the same breath
# starts mission B, B always follows A (see _settle_missions).
func _index_follows() -> void:
	follows = { }
	var closers := { }
	for id in nodes:
		var nd = nodes[id]
		if not (nd is Dictionary):
			continue
		var lists := [nd.get("set", [])]
		for ch in nd.get("ch", []):
			lists.append(ch.get("set", []))
		for l in lists:
			var ended := []
			var given := []
			for s in l:
				var e := str(s)
				if e.begins_with("md:"):
					ended.append(e.substr(3))
				elif e.begins_with("m:") and mdata.has(e.substr(2)):
					given.append(e.substr(2))
			for a in ended:
				closers[a] = int(closers.get(a, 0)) + 1
				if not given.is_empty():
					follows[a] = follows.get(a, []) + given
	for a in follows.keys():
		if int(closers[a]) != 1 or mdata.get(a, { }).has("done"):
			follows.erase(a)

# For every entity, note every effect its conversation could ever reach
# (eff_where) and whether it could ever take you to another map (talk_warps).
func _index_missions() -> void:
	eff_where = { }
	talk_warps = { }
	_index_follows()
	for mid in maps:
		var ents: Array = maps[mid]["ents"]
		for i in ents.size():
			var e: Dictionary = ents[i]
			var start := str(e.get("node", ""))
			if start == "":
				continue
			var seen := { }
			var queue := [[start, 0]]
			var n := 0
			while not queue.is_empty() and n < 160:
				var it: Array = queue.pop_front()
				var id: String = str(it[0])
				var dp: int = it[1]
				if id == "" or seen.has(id) or dp > 30:
					continue
				seen[id] = true
				if id.begins_with("!"):
					if id.begins_with("!mini:") and id.contains(">"):
						queue.append([id.split(">")[1], dp + 1])
					elif id.begins_with("!warp:"):
						var tw: Array = talk_warps.get(mid, [])
						if not tw.has(i):
							tw.append(i)
							talk_warps[mid] = tw
					elif id.begins_with("!end:"):
						# Leaving a world sets "<world>_done"; index it like any effect.
						_idx_eff(id.substr(5) + "_done", mid, i, dp)
					continue
				var nd = nodes.get(id)
				if nd == null:
					continue
				n += 1
				for s in nd.get("set", []):
					_idx_eff(str(s), mid, i, dp)
				for b in nd.get("branch", []):
					queue.append([str(b[1]), dp + 1])
				for ch in nd.get("ch", []):
					for s2 in ch.get("set", []):
						_idx_eff(str(s2), mid, i, dp + 1)
					queue.append([str(ch.get("to", "")), dp + 1])
				queue.append([str(nd.get("to", "")), dp + 1])

# The effects that would satisfy the unmet parts of a condition.
func _cond_wants(c: String) -> Dictionary:
	var out := { }
	for part in c.split("&"):
		var alts := part.split("|")
		var met := false
		for alt in alts:
			if _tok(alt.strip_edges()):
				met = true
				break
		if met:
			continue
		for alt in alts:
			var t := alt.strip_edges()
			if t.begins_with("!"):
				continue
			if "==" in t:
				var a := t.split("==")
				out[a[0] + "=" + a[1]] = true
			elif ">=" in t:
				out[t.split(">=")[0]] = true
			else:
				out[t] = true
	return out

# What a mission still needs, most pressing first: each unmet step in order,
# then whatever completes it.
func _goal_ladder(p: String) -> Array:
	var m: Dictionary = mdata.get(p, { })
	var out := []
	for c in m.get("steps", []):
		if not _cond(c):
			out.append(_cond_wants(str(c)))
	out.append(_cond_wants(str(m["done"])) if m.has("done") else { "md:" + p: true })
	return out

func _goal_wants(p: String) -> Dictionary:
	return _goal_ladder(p)[0]

# Conditions during a walk: 1 true, 0 false, -1 can't tell, because the
# conversation being walked may itself have changed a flag the condition reads.
func _tok3(t: String, changed: Dictionary) -> int:
	var flag := t.substr(1) if t.begins_with("!") else t
	if ">=" in flag:
		flag = flag.split(">=")[0]
	elif "==" in flag:
		flag = flag.split("==")[0]
	if changed.has(flag):
		return -1
	return 1 if _tok(t) else 0

func _cond3(c, changed: Dictionary) -> int:
	if c == null or c == "":
		return 1
	var res := 1
	for part in str(c).split("&"):
		var best := 0
		for alt in part.split("|"):
			var v := _tok3(alt.strip_edges(), changed)
			if v == 1:
				best = 1
				break
			if v == -1:
				best = -1
		if best == 0:
			return 0
		if best == -1:
			res = -1
	return res

func _walk_effects(effects: Array, wants: Dictionary, changed: Dictionary, out: Dictionary) -> void:
	for s in effects:
		for k in _eff_keys(str(s)):
			if wants.has(k):
				out["hit"] = true
			if not k.begins_with("md:") and not "=" in k and not changed.has(k):
				changed[k] = true
				out["grew"] = true

# Play a conversation forward from `start` in the state the game is in now,
# taking every choice the player could take. Reports whether any effect in
# `wants` can be reached ("hit") and which maps it can lead to ("warps").
func _walk_talk(start: String, wants: Dictionary) -> Dictionary:
	var out := { "hit": false, "warps": { }, "grew": false }
	var changed := { }
	for _pass in 4:
		out["grew"] = false
		var seen := { }
		var stack := [start]
		var n := 0
		while not stack.is_empty() and n < 140:
			var id: String = stack.pop_back()
			if id == "" or seen.has(id):
				continue
			seen[id] = true
			if id.begins_with("!"):
				if id.begins_with("!warp:"):
					out["warps"][id.substr(6).split(",")[0]] = true
				elif id.begins_with("!mini:") and id.contains(">"):
					var mk := id.substr(6).split(">")
					changed["mg_" + mk[0]] = true
					stack.append(mk[1])
				elif id.begins_with("!end:") and wants.has(id.substr(5) + "_done"):
					out["hit"] = true
				continue
			var nd = nodes.get(id)
			if nd == null:
				continue
			n += 1
			_walk_effects(nd.get("set", []), wants, changed, out)
			if nd.has("branch"):
				for b in nd["branch"]:
					var v := _cond3(b[0], changed)
					if v != 0:
						stack.append(str(b[1]))
					if v == 1:
						break
				continue
			var sure := false
			for ch in nd.get("ch", []):
				var cv := _cond3(ch.get("if", ""), changed)
				if cv == 0:
					continue
				sure = sure or cv == 1
				_walk_effects(ch.get("set", []), wants, changed, out)
				stack.append(str(ch.get("to", "")))
			if not sure:
				stack.append(str(nd.get("to", "")))
		if not out["grew"] or (out["hit"] and not wants.is_empty()):
			break
	return out

# Can this entity's conversation be started at all? A door only speaks while
# it is shut; anything else only while it is there.
func _usable(e: Dictionary) -> bool:
	if str(e.get("node", "")) == "":
		return false
	var shown := _cond(e.get("if", ""))
	return not shown if e["kind"] == "door" else shown

# The map you are standing in is read from its live actors, because a return
# visit swaps some of a map's entities for later ones.
func _ent_count(mid: String) -> int:
	return actors.size() if mid == map_id else maps[mid]["ents"].size()

func _ent_at(mid: String, i: int) -> Dictionary:
	return actors[i]["e"] if mid == map_id else maps[mid]["ents"][i]

# Entities that can bring about one of `wants`, by map, as [able, maybe]:
# those that can do it in the state the game is in now, and all that are
# present and ever could.
func _goal_ents(wants: Dictionary) -> Array:
	var able := { }
	var maybe := { }
	var seen := { }
	for k in wants:
		for it in eff_where.get(k, []):
			var mid: String = it[0]
			var i: int = it[1]
			var key := mid + ":" + str(i)
			if seen.has(key):
				continue
			seen[key] = true
			if i >= _ent_count(mid):
				continue
			var e := _ent_at(mid, i)
			if not _usable(e):
				continue
			if not maybe.has(mid):
				maybe[mid] = []
			maybe[mid].append(i)
			if _walk_talk(str(e["node"]), wants)["hit"]:
				if not able.has(mid):
					able[mid] = []
				able[mid].append(i)
	return [able, maybe]

# Ways off a map as [destination, entity index, by conversation?].
func _exits_of(mid: String) -> Array:
	var out := []
	var count := _ent_count(mid)
	for i in count:
		var e := _ent_at(mid, i)
		if e["kind"] == "door" and _cond(e.get("if", "")):
			out.append([str(e["to"]), i, false])
	for i in talk_warps.get(mid, []):
		if i >= count or not _usable(_ent_at(mid, i)):
			continue
		for dest in _walk_talk(str(_ent_at(mid, i)["node"]), { })["warps"]:
			if dest != mid:
				out.append([str(dest), i, true])
	return out

func _actor_spot(i: int) -> Vector2:
	var a: Dictionary = actors[i]
	return a["pos"] + Vector2(0, -14) if a["e"]["kind"] == "npc" else _zone(a).get_center()

# The first step from here toward the nearest map in `goals`.
func _route_to(goals: Dictionary) -> Dictionary:
	var seen := { map_id: true }
	var queue := []
	for ex in _exits_of(map_id):
		if not seen.has(ex[0]):
			seen[ex[0]] = true
			queue.append([ex[0], ex[1], ex[2], ex[0]])
	while not queue.is_empty():
		var it: Array = queue.pop_front()
		if goals.has(it[0]):
			var e: Dictionary = actors[it[1]]["e"]
			var hop := { "here": false, "pos": _actor_spot(it[1]), "label": str(maps[it[3]]["name"]), "dest": str(maps[it[0]]["name"]), "ent": it[1], "to": it[3], "goal": it[0] }
			if it[2]:
				hop["by"] = str(e.get("way", ""))
				hop["who"] = e["kind"] == "npc"
			return hop
		for ex in _exits_of(it[0]):
			if not seen.has(ex[0]):
				seen[ex[0]] = true
				queue.append([ex[0], it[1], it[2], it[3]])
	return { }

# The nearest of `goals` (entities by map): one in this room, or the first step
# of the way to the nearest room that has one. Empty when none can be reached.
func _target_among(goals: Dictionary) -> Dictionary:
	if goals.has(map_id):
		var best := -1
		var bd := INF
		for i in goals[map_id]:
			if i >= actors.size():
				continue
			var d := ppos.distance_squared_to(_actor_spot(i))
			if d < bd:
				bd = d
				best = i
		if best >= 0:
			return { "here": true, "pos": _actor_spot(best), "label": str(actors[best]["e"].get("label", "it")), "ent": best }
	return _route_to(goals) if not goals.is_empty() else { }

# Where a mission can be moved on right now. Normally that is its first unmet
# step. If nothing that can be reached can bring that about in this state (the
# way was closed off, or the player came at it out of order), take the next
# thing that can be done instead, down to whatever completes the mission. Only
# when nothing at all can be done, point at what could have met the first step.
func _target_for(p: String) -> Dictionary:
	guessing = false
	skipped = 0
	var fallback := { }
	var ladder := _goal_ladder(p)
	for rung in ladder.size():
		var both := _goal_ents(ladder[rung])
		var o := _target_among(both[0])
		if not o.is_empty():
			skipped = rung
			goal_now = ladder[rung]
			return o
		if rung == 0:
			fallback = both[1]
	var guess := _target_among(fallback)
	guessing = not guess.is_empty()
	goal_now = ladder[0]
	return guess

# What the arrow points at: the first mission in the queue that something
# within reach can move on. So a mission with nothing to do yet (a side
# mission tracked before its time, or one whose next step is closed off for
# now) never blanks the arrow while another can be got on with, and the arrow
# comes back to it as soon as there is something to do. Only when none of
# them can be moved on does it offer its best guess for the first.
func _objective_target() -> Dictionary:
	var queue := _mission_queue()
	guessing = false
	skipped = 0
	goal_now = { }
	pin_idle = false
	serving = ""
	serving_for = ""
	if S.has("lv"): # it's decided, and only the ship is left
		goal_now = { str(S["lv"]) + "_done": true }
		for i in actors.size():
			if str(actors[i]["e"].get("to", "")) == "ship":
				return { "here": true, "pos": _actor_spot(i), "label": "Ship", "ent": i }
		return { }
	if queue.is_empty() or sim_mode:
		return { }
	serving_for = str(queue[0])
	for id in queue:
		var o := _target_for(str(id))
		if not o.is_empty() and not guessing:
			serving = str(id)
			pin_idle = serving != serving_for and serving_for == str(S.get("pin", ""))
			return o
	serving = serving_for
	return _target_for(serving)

func _where_text() -> String:
	var o := _objective_target()
	if o.is_empty():
		return ""
	obj = o
	obj_show_t = 45.0
	mark_t = 0.0
	# A guess is said to be one.
	var pre := "I am not sure of this one, but it is my best guess. " if guessing else ""
	if o["here"]:
		return pre + "It is here, in %s. I have marked the spot for you." % _in_prose(map_id)
	var dest := _in_prose(str(o["goal"]))
	if o.has("by"):
		if str(o["by"]) != "":
			return pre + "Make for %s, by the %s. I have marked it for you." % [dest, str(o["by"])]
		if o["who"]:
			return pre + "Make for %s. I have marked who can take you there." % dest
		return pre + "Make for %s. I have marked the way out of here." % dest
	if str(o["goal"]) == str(o["to"]):
		return pre + "Make for %s. I have marked the way." % dest
	return pre + "Make for %s, by way of %s. I have marked the way." % [dest, _in_prose(str(o["to"]))]

# A place's name as it reads in the middle of a sentence: "the Great Hall",
# and "the Hall of Measures" for a map whose title has no article of its own
# but wants one (marked "the" in the map data).
func _in_prose(mid: String) -> String:
	var place := str(maps[mid]["name"])
	if place.begins_with("The "):
		return "the " + place.substr(4)
	return "the " + place if bool(maps[mid].get("the", false)) else place

func _leaf(id: String) -> String:
	var guard := 0
	while guard < 12:
		guard += 1
		var n = nodes.get(id)
		if n == null or not n.has("branch"):
			return id
		var nx := ""
		for b in n["branch"]:
			if _cond(b[0]):
				nx = str(b[1])
				break
		if nx == "" or nx.begins_with("!"):
			return id + ">" + nx
		id = nx
	return id

func _scan_marks() -> void:
	marks = { }
	if sim_mode or not S.has("j"):
		return
	var sn: Dictionary = S.get("sn", { })
	for i in actors.size():
		var e: Dictionary = actors[i]["e"]
		if str(e.get("node", "")) == "" or e["kind"] == "door" or e.get("auto", false) or not _vis(e):
			continue
		if _has_more(str(e["node"]), sn):
			marks[i] = true

func _page_start() -> void:
	auto_t = 0.0
	if dpages.is_empty():
		return
	var who: String = dnode.get("who", "sys")
	var txt: String = dpages[dpage]
	var nm: String = str(Story.WHO[who][0]) if Story.WHO.has(who) else ""
	_log_add(nm, txt)
	if who != "sys" and nm != "" and not sim_mode and S.has("j") and not dnode_id.begins_with("_"):
		var pp: Dictionary = S.get("ppl", { })
		var rec: Array = pp.get(who, [str(M.get("name", "")), ""])
		rec[1] = txt.left(150)
		pp[who] = rec
		S["ppl"] = pp
		if Story.KNOWN.has(who) and not S["j"].has(Story.KNOWN[who]):
			_apply(["j:" + Story.KNOWN[who]])
	_find_terms(txt)

func _find_terms(txt: String) -> void:
	dterm_id = ""
	dterm_ranges = []
	if not S.has("j"):
		return
	for id in S["j"]:
		var e: Dictionary = jdata.get(id, { })
		if not (str(e.get("cat", "")) in ["People", "Worlds", "Species", "Artifacts"]):
			continue
		var t: String = e["title"]
		if t.begins_with("The "):
			t = t.substr(4)
		if t.length() < 3:
			continue
		var at := txt.find(t)
		if at < 0:
			continue
		var before := txt.substr(at - 1, 1) if at > 0 else " "
		var after := txt.substr(at + t.length(), 1) if at + t.length() < txt.length() else " "
		if before.to_lower() != before.to_upper() or after.to_lower() != after.to_upper():
			continue
		dterm_ranges.append([at, at + t.length()])
		if dterm_id == "":
			dterm_id = id

func _open_term() -> void:
	var cat: String = jdata[dterm_id]["cat"]
	tab_i = maxi(0, TABS.find(cat))
	j_sel = 0
	var list := _codex_list()
	for i in list.size():
		if list[i].get("id", "") == dterm_id:
			j_sel = i
	codex_back = St.DIALOG
	st = St.CODEX
	_sfx("journal", -12)

const LOCK_KEYS := ["reg", "rill", "maren", "bk_astrid", "k_dren", "u_mim", "mf", "tz_sefa", "tz_who", "sluice", "offer", "sedge_up"]

func _major(c: Dictionary) -> bool:
	if c.has("last"):
		return _cond(c["last"]) if c["last"] is String else bool(c["last"])
	for s in c.get("set", []):
		var t := str(s)
		var at := t.find("=")
		if at > 0 and (t.substr(0, at) in MAJOR_KEYS or t.substr(0, at) in LOCK_KEYS) and not t.substr(at + 1).is_valid_int():
			return true
	return _settles(str(c.get("to", "")))

# Whether a line runs on to something that can't be undone with no other choice on the way.
func _settles(id: String) -> bool:
	for step in 60:
		if id.begins_with("!mini:"):
			id = id.get_slice(">", 1)
		if not nodes.has(id):
			return false
		var n: Dictionary = nodes[id]
		for s in n.get("set", []):
			var k := str(s).get_slice("=", 0)
			var v := str(s).substr(k.length() + 1)
			if v != "" and (k in MAJOR_KEYS or k in LOCK_KEYS) and not v.is_valid_int() and str(S.get(k, "")) != v:
				return true
		if n.has("ch"):
			return false
		var next := str(n.get("to", ""))
		for b in n.get("branch", []):
			if _cond(str(b[0])):
				next = str(b[1])
				break
		id = next
	return false

func _ckey(c: Dictionary) -> String:
	return _line_key(dnode_id, c)

func _line_key(id: String, c: Dictionary) -> String:
	return str(hash(id + "|" + str(c.get("t", ""))))

func _pause_items() -> Array:
	if pause_back == St.PLAY:
		return ["Resume", "Save game", "Map and travel", "Codex and missions", "Journey so far", "Conversation log", "Photo mode", "Settings", "Leave a note", "Report a problem", "Save and quit to title"]
	if pause_back == St.MINI:
		return ["Resume", "How to play", "Leave this activity", "Settings"] + ([] if sim_mode else ["Quit to title"])
	return ["Resume", "Conversation log", "Leave a note", "Settings", "Quit to title"]

func _open_pause(back: int) -> void:
	if back != St.PLAY:
		# Dropping the prompt leaves the original choice available after resume.
		confirm.clear()
		virt.clear()
		auto_t = 0.0
	pause_back = back
	how_on = false
	menu_i = 0
	if not fx_off and DisplayServer.get_name() != "headless":
		jot_img = get_viewport().get_texture().get_image()
	st = St.PAUSE
	_sfx("move", -12)

func _ebar(c: CanvasItem, key: String, r: Rect2, col: Color) -> void:

	var y: float = float(ease_y.get(key, r.position.y))
	if fx_off or absf(y - r.position.y) > 150.0:
		y = r.position.y
	else:
		y = lerpf(y, r.position.y, clampf(get_process_delta_time() * 26.0, 0.0, 1.0))
	ease_y[key] = y
	_box(c, Rect2(r.position.x, y, r.size.x, r.size.y), col)

func _idle_life(_d: float) -> void:

	for i in actors.size():
		var a: Dictionary = actors[i]
		var e: Dictionary = a["e"]
		if e["kind"] != "npc" or not _vis(e) or a == talking:
			continue
		var wanders: bool = int(e.get("wander", 0)) > 0
		if wanders and (a["pos"] as Vector2).distance_to(a["target"]) > 0.5:
			continue
		var dv: Vector2 = ppos - a["pos"]
		var gt: float = float(a.get("glance", 0.0))
		if dv.length() < 60.0:
			gt += _d
			if not marks.has(i) or gt < 1.4:
				a["face"] = ("r" if dv.x > 0 else "l") if absf(dv.x) > absf(dv.y) else ("d" if dv.y > 0 else "u")
			elif not wanders:
				a["face"] = e.get("face", "d")
			a["glance"] = gt
		elif gt > 0.0:
			a["glance"] = 0.0
			if not wanders:
				a["face"] = e.get("face", "d")

func _credits() -> Array:
	var out: Array = CREDITS.duplicate()
	out.append("Reading font option: OpenDyslexic by Abbie Gonzalez, SIL Open Font License 1.1.")
	out.append("Hand lettering: Caveat by Impallari Type, SIL Open Font License 1.1.")
	out.append("Title lettering: Jost by Indestructible Type, SIL Open Font License 1.1.")
	return out

func _open_log(back: int) -> void:
	log_back = back
	log_scroll = 0
	st = St.LOG
	_sfx("journal", -12)

func _u_log() -> void:
	var n := dlog.size()
	if _rep("up"):
		log_scroll = mini(maxi(0, n - 1), log_scroll + 1)
	if _rep("down"):
		log_scroll = maxi(0, log_scroll - 1)
	if _rep("left"):
		log_scroll = mini(maxi(0, n - 1), log_scroll + 6)
	if _rep("right"):
		log_scroll = maxi(0, log_scroll - 6)
	if _just("back") or _just("ok") or _just("tabl") or _just("tabr") or _just("pause"):
		_sfx("back", -10)
		st = log_back

func _d_log(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 0, 640, 400), Color(0.04, 0.05, 0.11, 1.0))
	_panel(c, Rect2(20, 16, 600, 368))
	_txt(c, Vector2(36, 42), "Conversation log", 18, C_AMBER)
	c.draw_line(Vector2(34, 52), Vector2(606, 52), Color(C_AMBER, 0.5))
	if dlog.is_empty():
		_txt(c, Vector2(40, 84), "Nothing has been said yet.", 15, C_DIM)
	var size := _rsize(14)
	var y := 348.0
	var i := dlog.size() - 1 - log_scroll
	while i >= 0 and y > 70.0:
		var e: Array = dlog[i]
		var who := str(e[0])
		var h := _rich(null, Vector2.ZERO, 440.0, str(e[1]), 0, size, C_TEXT)
		y -= h + 6.0
		if y < 58.0:
			if i < dlog.size() - 1 - log_scroll:
				break
			y = 58.0 # one very long entry still gets shown, from its first line
		_txt(c, Vector2(36, y + 13), who, 13, C_TEAL if who == "You" else C_AMBER)
		_rich(c, Vector2(150, y), 440.0, str(e[1]), 99999, size, C_DIM if who == "" else C_TEXT)
		i -= 1
	_btns(c, 368, [["<>", "Page"], ["B", "Close"]])

func _gc(ch: String) -> Color:
	if not gcol.has(ch):
		var col := Color(0.3, 0.35, 0.42)
		if GT.has(ch):
			var im: Image = _img(GT[ch]).get_image()
			if im != null and not im.is_empty():
				if im.is_compressed():
					im.decompress()
				im.resize(8, 8, Image.INTERPOLATE_BILINEAR)
				var acc := Vector3.ZERO
				for y in 8:
					for x in 8:
						var p := im.get_pixel(x, y)
						acc += Vector3(p.r, p.g, p.b)
				col = Color(acc.x / 64.0, acc.y / 64.0, acc.z / 64.0)
		gcol[ch] = col
	return gcol[ch]

func _map_texture() -> Texture2D:
	if M.has("bg"):
		return _img("room/%s.jpg" % M["bg"])
	if not map_tex.has(map_id):
		var w := int(M["w"])
		var h := int(M["h"])
		# A small painting of the place: its own grounds and buildings, shrunk.
		var px := 8
		var im := Image.create(w * px, h * px, false, Image.FORMAT_RGBA8)
		var small := { }
		for ty in h:
			for tx in w:
				var ch := _gch(tx, ty)
				if not small.has(ch):
					var gi: Image = _img(GT[ch]).get_image()
					gi.convert(Image.FORMAT_RGBA8)
					gi.resize(16 * px, 16 * px, Image.INTERPOLATE_BILINEAR)
					small[ch] = gi
				im.blit_rect(small[ch], Rect2i((tx % 16) * px, (ty % 16) * px, px, px), Vector2i(tx * px, ty * px))
		var order: Array = M["sprites"].duplicate()
		order.sort_custom(func (a, b): return [int(a["layer"]), float(a["sy"])] < [int(b["layer"]), float(b["sy"])])
		var f := px / TS
		for sp in order:
			var sz := Vector2i(maxi(1, int(round(float(sp["w"]) * f))), maxi(1, int(round(float(sp["h"]) * f))))
			var key := "%s %s" % [sp["img"], sz]
			if not small.has(key):
				var si: Image = _img("spr/%s.png" % sp["img"]).get_image()
				si.convert(Image.FORMAT_RGBA8)
				si.resize(sz.x, sz.y, Image.INTERPOLATE_BILINEAR)
				small[key] = si
			im.blend_rect(small[key], Rect2i(Vector2i.ZERO, sz), Vector2i(int(float(sp["x"]) * f), int(float(sp["y"]) * f)))
		map_tex[map_id] = ImageTexture.create_from_image(im)
	return map_tex[map_id]

func _travel_list() -> void:
	travel = []
	var seen := { map_id: true }
	var queue := [map_id]
	var vis: Dictionary = S.get("vis", { })
	while not queue.is_empty():
		var cur: String = queue.pop_front()
		for e in maps[cur]["ents"]:
			if e["kind"] != "door" or not _cond(e.get("if", "")):
				continue
			var to: String = e["to"]
			if seen.has(to) or not vis.has(to):
				continue
			seen[to] = true
			travel.append([to, float(e["tx"]), float(e["ty"]), str(e.get("face", "d")), str(maps[to]["name"])])
			queue.append(to)

# Show only usable exits. A way out that works by conversation (a hatch, a
# ferry, a lift) is listed by its own name; a standard door shows where it
# leads only if the player has been there.
func _map_exit_rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var visited: Dictionary = S.get("vis", {})
	var by_ent := { }
	for ex in _exits_of(map_id):
		if not by_ent.has(ex[1]):
			by_ent[ex[1]] = ex
	var order := by_ent.keys()
	order.sort()
	var openings := [] # a wide way out is several doors side by side: [where to, middles, row]
	for i in order:
		var e: Dictionary = actors[i]["e"]
		var label := "Unexplored exit"
		if by_ent[i][2]:
			# Someone who can take you somewhere is not a way out to list.
			var way := str(e.get("way", ""))
			if way == "":
				continue
			label = way.substr(0, 1).to_upper() + way.substr(1)
		else:
			var destination := str(e.get("to", ""))
			if not destination.is_empty() and visited.has(destination) and maps.has(destination):
				label = str(maps[destination].get("name", label))
		var mid := _zone(actors[i]).get_center()
		var part_of := []
		if not by_ent[i][2]:
			for o in openings:
				if o[0] == str(e.get("to", "")) and (o[1] as Array).any(func (p: Vector2) -> bool: return p.distance_to(mid) < TS * 2.1):
					part_of = o
		if not part_of.is_empty():
			(part_of[1] as Array).append(mid)
			var sum := Vector2.ZERO
			for p in part_of[1]:
				sum += p
			out[part_of[2]]["pos"] = sum / float((part_of[1] as Array).size())
			continue
		if not by_ent[i][2]:
			openings.append([str(e.get("to", "")), [mid], out.size()])
		out.append({"label": label, "pos": mid})
	return out

func _map_wayfinding_tap(point: Vector2) -> bool:
	for h in hits:
		if h[1] not in ["map-tab", "map-exit", "map-exits-close"]:
			continue
		var rect: Rect2 = h[0]
		if not rect.has_point(point):
			continue
		if h[1] == "map-tab":
			map_exits_tab = int(h[2]) == 1
		elif not map_exits_tab:
			continue
		elif h[1] == "map-exits-close":
			virt.append("back")
			tap_frame = Engine.get_process_frames()
			return true
		else:
			map_exit_i = int(h[2])
		_sfx("move", -12)
		return true
	return false

var map_back := St.PLAY

func _open_map() -> void:
	if sim_mode:
		return
	map_back = St.PAUSE if st == St.PAUSE else St.PLAY
	_travel_list()
	travel_i = 0
	map_exits = _map_exit_rows()
	map_exit_i = 0
	map_exits_tab = false
	st = St.MAP
	_sfx("journal", -12)

func _u_map() -> void:
	if _just("tabr"):
		map_exits_tab = not map_exits_tab
		_sfx("move", -12)
		return
	if map_exits_tab:
		var exits_n := map_exits.size()
		if exits_n > 0:
			var move := (1 if _rep("down") else 0) - (1 if _rep("up") else 0)
			if move != 0:
				map_exit_i = (map_exit_i + exits_n + move) % exits_n
				_sfx("move", -12)
		if _just("back") or _just("tabl") or _just("pause"):
			_sfx("back", -10)
			st = map_back
		return
	var n := travel.size()
	if n > 0:
		if _rep("down"):
			travel_i = (travel_i + 1) % n
			_sfx("move", -12)
		if _rep("up"):
			travel_i = (travel_i + n - 1) % n
			_sfx("move", -12)
		if _rep("right"):
			travel_i = mini(n - 1, travel_i + 8)
		if _rep("left"):
			travel_i = maxi(0, travel_i - 8)
		if _just("ok"):
			var t: Array = travel[travel_i]
			st = St.PLAY
			_tr("travel " + str(t[0]))
			warp(t[0], t[1], t[2], t[3])
			return
	if _just("back") or _just("tabl") or _just("pause"):
		_sfx("back", -10)
		st = map_back

func _d_map(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 0, 640, 400), Color(0.04, 0.05, 0.11, 1.0))
	_panel(c, Rect2(14, 14, 612, 372))
	_txt(c, Vector2(30, 40), str(M["name"]), 18, C_AMBER)
	var ws := Vector2(576, 384) if M.has("bg") else Vector2(float(M["w"]) * TS, float(M["h"]) * TS)
	var sc := minf(376.0 / ws.x, 300.0 / ws.y)
	var org := Vector2(30 + (376.0 - ws.x * sc) / 2.0, 56 + (300.0 - ws.y * sc) / 2.0)
	c.draw_texture_rect(_map_texture(), Rect2(org, ws * sc), false)
	c.draw_rect(Rect2(org, ws * sc), C_LINE, false, 1.5)
	if not map_exits_tab:
		for row in map_exits:
			var dp: Vector2 = org + (row["pos"] as Vector2) * sc
			c.draw_rect(Rect2(dp - Vector2(3, 3), Vector2(6, 6)), C_AMBER)
	if not obj.is_empty():
		var op: Vector2 = org + (obj["pos"] as Vector2) * sc
		c.draw_arc(op, 6.0, 0, TAU, 16, C_TEAL, 2.0, true)
	var pp := org + ppos * sc
	c.draw_circle(pp, 4.5, Color(0.05, 0.08, 0.2, 0.9), true, -1.0, true)
	c.draw_circle(pp, 3.0, Color(1, 1, 1, 0.6 + 0.4 * sin(time * 5.0)), true, -1.0, true)
	_txt(c, Vector2(30, 374), "You", 12, C_TEXT)
	c.draw_circle(Vector2(62, 370), 3.0, Color.WHITE, true, -1.0, true)
	c.draw_rect(Rect2(84, 367, 6, 6), C_AMBER)
	_txt(c, Vector2(96, 374), "Ways out", 12, C_DIM)
	if _c("compass") == 1:
		c.draw_arc(Vector2(166, 370), 5.0, 0, TAU, 14, C_TEAL, 2.0, true)
		_txt(c, Vector2(178, 374), "Tracked mission", 12, C_DIM)
	for tab in 2:
		var tab_box := Rect2(420 + tab * 77, 22, 73, 24)
		var active := map_exits_tab == (tab == 1)
		_box(c, tab_box, Color(C_AMBER, 0.18) if active else Color(1, 1, 1, 0.05))
		c.draw_string(font, tab_box.position + Vector2(0, 17), ["Travel", "Exits"][tab], HORIZONTAL_ALIGNMENT_CENTER, tab_box.size.x, 14, C_AMBER if active else C_DIM)
		_hit(tab_box, "map-tab", tab)
	_txt(c, Vector2(579, 39), _gl("R1"), 11, C_DIM)
	c.draw_line(Vector2(424, 48), Vector2(610, 48), Color(C_AMBER, 0.5))
	if map_exits_tab:
		_d_map_exits(c, org, sc)
		return
	if travel.is_empty():
		_wrap(c, Vector2(424, 72), 186, "Places you have visited, and can reach from here, will be listed.", 13, C_DIM)
	var first := maxi(0, travel_i - 9)
	var y := 70.0
	for i in range(first, travel.size()):
		var row := Rect2(420, y - 15, 194, 22)
		_hit(row, "travel", i)
		if i == travel_i:
			_ebar(c, "travel", row, Color(C_AMBER, 0.2))
		c.draw_string(font, Vector2(428, y), str(travel[i][4]), HORIZONTAL_ALIGNMENT_LEFT, 182, 13, C_TEXT if i == travel_i else C_DIM)
		y += 23
		if y > 340:
			break
	var bx := 424.0
	if not travel.is_empty():
		bx += _btn(c, Vector2(bx, 368), "A", "Go")
	_hit(Rect2(bx - 10, 354, 96, 28), "map-close", 0)
	_btn(c, Vector2(bx, 368), "B", "Close")

func _d_map_exits(c: CanvasItem, org: Vector2, sc: float) -> void:
	if map_exits.is_empty():
		_wrap(c, Vector2(424, 72), 184, "No visible exits from this area.", 13, C_DIM)
	var row_size := 31.0
	var first := maxi(0, map_exit_i - 8)
	var end := mini(map_exits.size(), first + 9)
	for i in range(first, end):
		var row := Rect2(420, 54 + (i - first) * row_size, 194, row_size)
		var selected := i == map_exit_i
		if selected:
			_box(c, row, Color(C_AMBER, 0.18))
		_hit(row, "map-exit", i)
		_txt(c, row.position + Vector2(6, 18), str(i + 1), 13, C_AMBER)
		var labels := _fit_lines(font, str(map_exits[i]["label"]), 162.0, 13)
		for line_index in labels.size():
			var baseline := 19 if labels.size() == 1 else 13 + line_index * 13
			c.draw_string(font, row.position + Vector2(28, baseline), labels[line_index], HORIZONTAL_ALIGNMENT_LEFT, 162, 13, C_TEXT if selected else C_DIM)
	# Paint the selected marker last so it remains legible near another exit.
	var pins := _exit_pins(org, sc)
	for i in pins.size():
		if i != map_exit_i:
			_draw_exit_pin(c, pins[i], i, false)
	if map_exit_i < pins.size():
		_draw_exit_pin(c, pins[map_exit_i], map_exit_i, true)
	_txt(c, Vector2(426, 355), "Walk to a numbered exit.", 12, C_DIM)
	_hit(Rect2(414, 358, 92, 26), "map-exits-close", 0)
	_btn(c, Vector2(424, 368), "B", "Close")

# Two doors side by side would put one number on top of the other, so they lean apart.
func _exit_pins(org: Vector2, sc: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for e in map_exits:
		out.append(org + (e["pos"] as Vector2) * sc)
	for go in 4:
		for i in out.size():
			for j in i:
				var gap := out[i] - out[j]
				if gap.length() < 17.0:
					var push := (gap.normalized() if gap.length() > 0.5 else Vector2.RIGHT) * (17.0 - gap.length()) * 0.5
					out[i] += push
					out[j] -= push
	return out

func _draw_exit_pin(c: CanvasItem, point: Vector2, i: int, selected: bool) -> void:
	c.draw_circle(point, 10.0 if selected else 8.0, C_AMBER if selected else C_INK, true, -1.0, true)
	if not selected:
		c.draw_arc(point, 8.0, 0, TAU, 20, C_AMBER, 1.0, true)
	c.draw_string(font, point + Vector2(-11, 4), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 22, 11, C_INK if selected else C_AMBER)

# The raw page with every line folded to the panel's width. Folding is only
# done again when the page itself has changed.
var jr_key := 0
var jr_folded: Array = []

func _journey_lines() -> Array:
	var raw := _journey_raw()
	var key := hash([raw, jr_tab])
	if key != jr_key:
		jr_key = key
		jr_folded = []
		for ln in raw:
			for part in _fit_lines(font, str(ln[0]), 552.0, 16 if ln[1] == 1 else 14):
				jr_folded.append([part, ln[1]])
	return jr_folded

func _journey_raw() -> Array:
	var out := []
	var ob := _objective_line()
	if ob != "":
		out.append(["Now: " + ob, 2])
		if jr_tab == 0:
			out.append([_objective_about(), 0])
		out.append(["", 0])
	if jr_tab == 0:
		if _flag("launched"):
			var e0: Dictionary = Story.ending(S)
			out.append([str(e0.get("title", "The Choosing")), 1])
			for ln in e0.get("lines", []):
				out.append([str(ln), 0])
			out.append(["", 0])
		for w in WORLD_ORDER:
			if _flag(w + "_done"):
				var e: Dictionary = Story.world_ending(w, S)
				out.append([str(e.get("title", str(w).capitalize())), 1])
				for ln2 in e.get("lines", []):
					out.append([str(ln2), 0])
				out.append(["", 0])
		if out.is_empty():
			out.append(["Nothing is settled yet. What you decide will be kept here.", 2])
	elif jr_tab == 1:
		var pp: Dictionary = S.get("ppl", { })
		for who in pp:
			if not Story.WHO.has(who):
				continue
			var rec: Array = pp[who]
			var said := str(rec[1])
			if said.length() >= 150:
				said = said.left(said.rfind(" ")) + "..."
			out.append([str(Story.WHO[who][0]), 1])
			out.append(["Met at " + str(rec[0]), 2])
			out.append(["\"" + said + "\"", 0])
			out.append(["", 0])
		if out.is_empty():
			out.append(["You have not spoken to anyone yet.", 2])
	else:
		if jworld_tot.is_empty():
			for id in jdata:
				var wn: String = str(jdata[id].get("world", ""))
				jworld_tot[wn] = int(jworld_tot.get(wn, 0)) + 1
		var have := { }
		for id2 in S["j"]:
			var wn2: String = str(jdata[id2].get("world", ""))
			have[wn2] = int(have.get(wn2, 0)) + 1
		var done := 0
		for id3 in S["m"]:
			if int(S["m"][id3]) == 1:
				done += 1
		out.append(["Ambassador " + pname, 1])
		out.append(["Time on the road: " + _fmt_time(float(S.get("pt", 0.0))), 0])
		out.append(["Worlds answered: %d" % int(S.get("worlds", 0)), 0])
		out.append(["Missions completed: %d of %d taken on" % [done, S["m"].size()], 0])
		out.append(["Codex: %d of %d entries" % [S["j"].size(), jdata.size()], 0])
		out.append(["", 0])
		out.append(["What you have learned, place by place", 1])
		for wn3 in have:
			if wn3 != "":
				out.append(["%s: %d of %d" % [wn3, have[wn3], int(jworld_tot.get(wn3, 0))], 0])
	return out

func _u_journey() -> void:
	var n := _journey_lines().size()
	var tb := (1 if (_just("tabr") or _just("right")) else 0) - (1 if (_just("tabl") or _just("left")) else 0)
	if tb != 0:
		jr_tab = (jr_tab + tb + 3) % 3
		jr_scroll = 0
		_sfx("move", -12)
	if _rep("down"):
		jr_scroll = mini(maxi(0, n - 12), jr_scroll + 1)
	if _rep("up"):
		jr_scroll = maxi(0, jr_scroll - 1)
	if _just("back") or _just("pause"):
		_sfx("back", -10)
		st = St.PAUSE # Journey is opened only from the Pause menu.

func _d_journey(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 0, 640, 400), Color(0.04, 0.05, 0.11, 1.0))
	_panel(c, Rect2(20, 16, 600, 368))
	var x := 34.0
	var tabs := ["Decisions", "People", "Progress"]
	for i in 3:
		var w: float = font.get_string_size(tabs[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 18
		if i == jr_tab:
			_box(c, Rect2(x, 26, w, 24), C_AMBER)
		_txt(c, Vector2(x + 9, 43), tabs[i], 14, C_INK if i == jr_tab else C_DIM)
		x += w + 6
	c.draw_line(Vector2(34, 54), Vector2(606, 54), Color(C_AMBER, 0.5))
	var lines := _journey_lines()
	var y := 80.0
	for i in range(jr_scroll, lines.size()):
		var ln: Array = lines[i]
		var style: int = ln[1]
		c.draw_string(font, Vector2(44, y), str(ln[0]), HORIZONTAL_ALIGNMENT_LEFT, 552, 16 if style == 1 else 14, C_AMBER if style == 1 else (C_DIM if style == 2 else C_TEXT))
		y += 22
		if y > 350:
			break
	if lines.size() > 12:
		_txt(c, Vector2(44, 372), "Up and down to scroll", 12, C_DIM)
	var bx := 400.0
	bx += _btn(c, Vector2(bx, 368), "<>", "Tabs")
	_btn(c, Vector2(bx, 368), "B", "Close")

func _open_gallery() -> void:
	gal_tab = 0
	gal_view = false
	st = St.GALLERY
	_gal_first_new()

func _gal_first_new() -> void:
	gal_i = 0
	var list := _gal_list()
	for k in list.size():
		if list[k][1] != "" and _gal_new(_gal_key(list[k])):
			gal_i = k
			return

# Every frame on the wall, in the order of the journey: [what it is, which picture is in it].
# A picture may have been painted more than one way; it hangs once.
func _gal_list() -> Array:
	var out := []
	var have: Array = gal["scenes"] if gal_tab == 0 else gal["music"]
	for k in (Story.Gallery.SCENES if gal_tab == 0 else Story.Gallery.MUSIC):
		var got := ""
		if gal_tab == 1:
			got = k if have.has(k) else ""
		else:
			for n in [_scene_name(k), k, k + "_c", k + "_m", k + "_f"]:
				if have.has(n) and ResourceLoader.exists("res://hd/scene/%s.jpg" % n):
					got = n
					break
		out.append([k, got])
	return out

func _gal_key(row: Array) -> String:
	return ("s:" if gal_tab == 0 else "m:") + str(row[1])

func _gal_seen_now(row: Array) -> void:
	if gal_tab == 1:
		_gal_mark("m:" + str(row[1]))
		return
	for n in [row[0], row[0] + "_c", row[0] + "_m", row[0] + "_f"]:
		if gal["scenes"].has(n):
			_gal_mark("s:" + str(n))

func _u_gallery() -> void:
	var list := _gal_list()
	var n := list.size()
	if gal_view:
		if _just("ok") or _just("back"):
			gal_view = false
		var dv := int(_rep("right")) - int(_rep("left"))
		if dv != 0:
			for k in n:
				gal_i = (gal_i + dv + n) % n
				if list[gal_i][1] != "":
					break
			_sfx("move", -12)
		if gal_view:
			_gal_seen_now(list[gal_i])
		return
	if _just("tabl") or _just("tabr"):
		gal_tab = 1 - gal_tab
		_gal_first_new()
		_sfx("move", -12)
		return
	var stepv := 4 if gal_tab == 0 else 1
	if _rep("down"):
		gal_i = mini(n - 1, gal_i + stepv)
	if _rep("up"):
		gal_i = maxi(0, gal_i - stepv)
	if _rep("right"):
		gal_i = mini(n - 1, gal_i + (1 if gal_tab == 0 else 9))
	if _rep("left"):
		gal_i = maxi(0, gal_i - (1 if gal_tab == 0 else 9))
	if _just("ok"):
		if list[gal_i][1] == "":
			_sfx("back", -10)
		else:
			_sfx("ok", -10)
			_gal_seen_now(list[gal_i])
			if gal_tab == 0:
				gal_view = true
			else:
				_music(str(list[gal_i][1]))
	if _just("back") or _just("pause"):
		_sfx("back", -10)
		_music("title")
		_save_gallery()
		if not menu_items.is_empty() and str(menu_items[0][0]).begins_with("Gallery"):
			menu_items[0][0] = "Gallery  (new on display)" if _gal_any_new() else "Gallery"
		st = St.MENU if not menu_items.is_empty() else St.TITLE

func _d_gallery(c: CanvasItem) -> void:
	var list := _gal_list()
	var labels: Dictionary = Story.Gallery.SCENES if gal_tab == 0 else Story.Gallery.MUSIC
	var cur: Array = list[clampi(gal_i, 0, list.size() - 1)]
	var tag: Array = labels[cur[0]]
	if gal_view and gal_tab == 0 and cur[1] != "":
		c.draw_texture_rect(_img("scene/%s.jpg" % str(cur[1])), Rect2(0, 0, 640, 400), false)
		c.draw_rect(Rect2(0, 346, 640, 54), Color(C_BG, 0.86))
		c.draw_rect(Rect2(0, 346, 640, 1.5), Color(C_AMBER, 0.55))
		_ctxt(c, 367, tag[0], 16, C_AMBER)
		_ctxt(c, 388, tag[1], 13, C_TEXT)
		return
	_scene(c, "space_transit", 0.72)
	_ctxt(c, 34, "Gallery" if slot_name == "" or saves_info.filter(func (q): return q["ok"]).size() < 2 else "Ambassador %s's gallery" % slot_name, 20, C_TEXT)
	var x := 240.0
	for i in 2:
		var lab: String = ["Scenes", "Music"][i]
		var w: float = font.get_string_size(lab, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 22
		if i == gal_tab:
			_box(c, Rect2(x, 44, w, 24), C_AMBER)
		_txt(c, Vector2(x + 11, 61), lab, 14, C_INK if i == gal_tab else C_DIM)
		x += w + 8
	var found := list.filter(func(r): return r[1] != "").size()
	if gal_tab == 0:
		var first := (gal_i / 12) * 12
		for k in range(first, mini(list.size(), first + 12)):
			var r := Rect2(44 + ((k - first) % 4) * 140, 76 + ((k - first) / 4) * 84, 126, 78)
			if list[k][1] == "":
				c.draw_rect(r, Color(C_BG, 0.55))
				_txt(c, r.get_center() + Vector2(-font.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x * 0.5, 6), "?", 18, Color(C_DIM, 0.6))
			else:
				c.draw_texture_rect(_img("scene/%s.jpg" % str(list[k][1])), r, false)
			c.draw_rect(r, C_AMBER if k == gal_i else C_LINE, false, 3.0 if k == gal_i else 1.0)
			if list[k][1] != "" and _gal_new(_gal_key(list[k])):
				c.draw_rect(Rect2(r.position.x + 4, r.position.y + 4, 36, 15), C_AMBER)
				_txt(c, Vector2(r.position.x + 9, r.position.y + 16), "NEW", 11, C_INK)
		_ctxt(c, 344, tag[0] if cur[1] != "" else "Not hung yet", 14, C_AMBER if cur[1] != "" else C_DIM)
	else:
		_panel(c, Rect2(60, 80, 230, 246))
		var first2 := clampi(gal_i - 4, 0, maxi(0, list.size() - 9))
		for k in range(first2, mini(list.size(), first2 + 9)):
			var y := 106.0 + (k - first2) * 25.0
			var on: bool = list[k][1] != "" and str(list[k][1]) == cur_music
			if k == gal_i:
				_box(c, Rect2(66, y - 17, 218, 24), Color(C_AMBER, 0.16))
			var name_: String = labels[list[k][0]][0] if list[k][1] != "" else "?"
			_txt(c, Vector2(80, y), name_, 14, C_AMBER if k == gal_i else (C_TEAL if on else (C_TEXT if list[k][1] != "" else C_DIM)))
			if on:
				_eq(c, Vector2(262, y))
			elif list[k][1] != "" and _gal_new(_gal_key(list[k])):
				c.draw_circle(Vector2(268, y - 5), 3.5, C_AMBER, true, -1.0, true)
		_panel(c, Rect2(306, 80, 274, 246))
		if cur[1] != "":
			_wrap(c, Vector2(324, 118), 240, tag[0], 18, C_AMBER)
			_wrap(c, Vector2(324, 164), 240, tag[1], 14, C_TEXT)
			_txt(c, Vector2(324, 308), "Playing" if str(cur[1]) == cur_music else "", 12, C_TEAL)
		else:
			_wrap(c, Vector2(324, 118), 240, "You haven't heard this one yet.", 14, C_DIM)
	_ctxt(c, 362, "%d of %d found" % [found, list.size()], 12, C_DIM)
	var act := [["A", "View" if gal_tab == 0 else "Play"]] if cur[1] != "" else []
	_btns(c, 384, act + [["B", "Back"]], "%s / %s" % [_gl("L1"), _gl("R1")])

# Three small bars that dance beside whatever is playing.
func _eq(c: CanvasItem, at: Vector2) -> void:
	for i in 3:
		var hgt := 7.0 if fx_off else 4.0 + 7.0 * absf(sin(time * (3.1 + i * 1.3) + i))
		c.draw_rect(Rect2(at.x + i * 5, at.y - hgt, 3, hgt), C_TEAL)

func _write_photo(img: Image, folder: String, stamp: String) -> String:
	if img == null or img.is_empty() or DirAccess.make_dir_recursive_absolute(folder) != OK:
		return ""
	var base := folder.path_join("envoy-" + stamp)
	var path := base + ".png"
	var suffix := 2
	while FileAccess.file_exists(path):
		path = base + "-%d.png" % suffix
		suffix += 1
	return path if img.save_png(path) == OK else ""

func _u_photo(d: float) -> void:
	if photo_cap > 0:
		photo_cap -= 1
		if photo_cap == 0:
			var img := get_viewport().get_texture().get_image()
			var dirp := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
			if dirp == "":
				var home := OS.get_environment("HOME")
				dirp = home.path_join("Pictures") if home != "" else OS.get_user_data_dir()
			dirp = dirp.path_join("Envoy")
			photo_path = _write_photo(img, dirp, Time.get_datetime_string_from_system().replace(":", "-"))
			photo_msg = 3.5
			if not photo_path.is_empty():
				_sfx("scan", -8)
		return
	var v := Input.get_vector("left", "right", "up", "down")
	photo_off = (photo_off + v * 170.0 * d).clamp(Vector2(-240, -160), Vector2(240, 160))
	if _just("ok"):
		photo_cap = 3
	elif _just("back") or _just("pause"):
		st = St.PAUSE

func _d_photo(c: CanvasItem) -> void:
	if photo_cap > 0:
		return
	var keys := [["A", "Take photo"], ["B", "Back"]]
	var wide := _btns_w(keys) + 28.0
	_hud_pill(c, Rect2(320.0 - wide / 2.0, 371, wide, 26))
	_btns(c, 384, keys)
	if photo_msg > 0.0:
		c.draw_rect(Rect2(120, 14, 400, 24), Color(0.07, 0.06, 0.14, 0.85))
		_ctxt(c, 31, "Couldn’t save photo. Check space and permissions." if photo_path.is_empty() else "Saved in Pictures, in the Envoy folder", 13, Color(C_TEXT, clampf(photo_msg, 0.0, 1.0)))

func _start_roll(full: bool) -> void:
	var lasting := 0
	for k in MAJOR_KEYS:
		if S.has(k) and S[k] is String:
			lasting += 1
	roll_lines = [["ENVOY", 2], ["", 0], ["Ambassador " + pname, 1], ["", 0],
		["Time on the road: " + _fmt_time(float(S.get("pt", 0.0))), 0], ["Worlds answered: %d" % int(S.get("worlds", 0)), 0],
		["Codex: %d of %d entries" % [S["j"].size(), jdata.size()], 0], ["People spoken to: %d" % (S.get("ppl", { }) as Dictionary).size(), 0],
		["Choices that will last: %d" % lasting, 0], ["", 0], ["", 0]]
	if full:
		for ln in _credits():
			roll_lines.append([str(ln), 0])
		roll_lines.append(["", 0])
		roll_lines.append(["", 0])
	roll_lines.append(["Thank you for playing.", 1])
	if pname.to_lower() == "megan":
		roll_lines.append(["", 0])
		roll_lines.append(["For Megan.", 1])
	roll_t = 0.0
	st = St.ROLL
	_sfx("sting_chapter", -8)

func _u_roll(d: float) -> void:
	roll_t += d * (4.0 if _held("ok") else 1.0)
	var end := (roll_lines.size() * 28.0 + 460.0) / 30.0
	if roll_t > end or (roll_t > 1.5 and (_just("back") or _just("pause"))):
		st = St.PLAY
		_music(M["music"])

func _d_roll(c: CanvasItem) -> void:
	_stars(c)
	for i in roll_lines.size():
		var y := 420.0 - roll_t * 30.0 + i * 28.0
		if y < -20.0 or y > 430.0:
			continue
		var style: int = roll_lines[i][1]
		var a := clampf(minf(y / 60.0, (410.0 - y) / 60.0), 0.0, 1.0)
		if style == 2: # the name, lettered as it is on the title
			opening.letter(c, str(roll_lines[i][0]), y, 46, 16.0, Color(C_TEXT, a))
			continue
		c.draw_string(font, Vector2(0, y), str(roll_lines[i][0]), HORIZONTAL_ALIGNMENT_CENTER, 640, 18 if style == 1 else 14, Color(C_AMBER if style == 1 else C_TEXT, a))
	_txt(c, Vector2(500, 392), "Hold " + _gl("A") + ": faster", 11, Color(C_DIM, 0.6))

func _rsize(base: int) -> int:
	var s := base + (3 if _c("tsize") == 1 else 0)
	if rfont != font:
		s -= 2
	return s

func _rich(c: CanvasItem, pos: Vector2, w: float, s: String, n: int, size: int, col: Color, ranges: Array = []) -> float:

	var lh: float = rfont.get_height(size) + 1.0
	var asc: float = rfont.get_ascent(size)
	var sp: float = rfont.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var x := 0.0
	var y := 0.0
	var i := 0
	for para in s.split("\n"):
		for word in para.split(" "):
			var ww: float = rfont.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
			if x > 0.0 and x + ww > w:
				x = 0.0
				y += lh
			if c != null and i < n and word != "":
				var shown: String = word if i + word.length() <= n else word.substr(0, n - i)
				var wc := col
				for r in ranges:
					if i >= int(r[0]) and i < int(r[1]):
						wc = C_AMBER
				c.draw_string(rfont, pos + Vector2(x, y + asc), shown, HORIZONTAL_ALIGNMENT_LEFT, -1, size, wc)
			x += ww + sp
			i += word.length() + 1
		x = 0.0
		y += lh
	return y

func _scene_pan(c: CanvasItem, n: String, alpha := 1.0) -> void:

	if fx_off:
		_scene(c, n)
		return
	var nn := _scene_name(n)
	if st in [St.CARDS, St.DIALOG, St.SUMMARY] and ingame:
		_gal_add("scenes", nn)
	var t := _img("scene/%s.jpg" % nn)
	var sz := t.get_size()
	var z := 0.05 + 0.02 * sin(time * 0.11)
	var ox := sz.x * z * (0.5 + 0.5 * sin(time * 0.07))
	var oy := sz.y * z * (0.5 + 0.5 * cos(time * 0.09))
	c.draw_texture_rect_region(t, Rect2(0, 0, 640, 400), Rect2(ox, oy, sz.x * (1.0 - z), sz.y * (1.0 - z)), Color(1, 1, 1, alpha))
	if n == "space_transit" and _c("flash") == 1:
		for i in 16:
			var m: Array = motes[i]
			var sx: float = fposmod(float(m[0]) * 2.0 - time * (200.0 + float(m[2]) * 320.0), 720.0) - 40.0
			var sy: float = float(m[1]) * 2.0
			c.draw_line(Vector2(sx, sy), Vector2(sx + 26.0 + float(m[2]) * 40.0, sy), Color(1, 1, 1, 0.1 + 0.16 * float(m[2])), 1.0, true)

# Wayfinding is functional HUD art: keep the shape readable against both pale
# and dark paintings, even at the resting end of the optional movement.
func _door_cue_points(a: Dictionary) -> PackedVector2Array:
	var e: Dictionary = a["e"]
	if e["kind"] != "door" or not _vis(e):
		return PackedVector2Array()
	var z := _zone(a)
	var dv: Vector2 = { "u": Vector2(0, -1), "d": Vector2(0, 1), "l": Vector2(-1, 0), "r": Vector2(1, 0) }.get(e.get("dir", "u"), Vector2(0, -1))
	var bob := 3.0 * sin(time * 3.0) if not fx_off and _c("flash") == 1 else 0.0
	var p := z.get_center() + dv * bob
	var side := Vector2(-dv.y, dv.x)
	return PackedVector2Array([p + dv * 7.0, p - dv * 4.0 + side * 6.0, p - dv * 4.0 - side * 6.0])

func _draw_door_cues(c: CanvasItem) -> void:
	for a in actors:
		var points := _door_cue_points(a)
		if points.is_empty():
			continue
		c.draw_colored_polygon(points, C_AMBER)
		points.append(points[0])
		c.draw_polyline(points, C_INK, 2.0, true)

# A small speech bubble with its tail towards the speaker, dark at the rim so that it
# shows on pale ground.
func _bubble(c: CanvasItem, at: Vector2, r: float) -> void:
	var s := r / 6.5
	var tail := PackedVector2Array([at + Vector2(-5.4, 2.6) * s, at + Vector2(-8.4, 9.2) * s, at + Vector2(-0.8, 6.0) * s])
	var ink := Color(C_INK, 0.55)
	c.draw_circle(at, r + 0.8, ink, true, -1.0, true)
	c.draw_polyline(tail, ink, 1.8, true)
	c.draw_circle(at, r, Color(0.97, 0.98, 1.0), true, -1.0, true)
	c.draw_colored_polygon(tail, Color(0.97, 0.98, 1.0))

func _draw_world_fx(c: CanvasItem, cam: Vector2) -> void:
	var k: float = _cs()
	if st == St.PLAY or st == St.DIALOG:

		_draw_door_cues(c)

		for i in marks:
			if int(i) >= actors.size():
				continue
			var a2: Dictionary = actors[i]
			var e2: Dictionary = a2["e"]
			if e2["kind"] == "npc":
				var bp: Vector2 = a2["pos"] + Vector2(13.0 * k, -_fig_top(e2) + 4.0 + sin(time * 2.0 + float(i)) * 1.5)
				_bubble(c, bp, 6.5)
				for dx in [-3.0, 0.0, 3.0]:
					c.draw_circle(bp + Vector2(dx, 0), 1.0, C_INK, true, -1.0, true)
			elif _c("marks") == 1:
				var zc := _zone(a2).get_center() + Vector2(0, -8)
				var tw := 0.35 + 0.35 * sin(time * 3.0 + float(i) * 1.7)
				c.draw_line(zc + Vector2(-4, 0), zc + Vector2(4, 0), Color(1, 1, 0.9, tw), 1.5, true)
				c.draw_line(zc + Vector2(0, -4), zc + Vector2(0, 4), Color(1, 1, 0.9, tw), 1.5, true)

		if st == St.PLAY and near != null:
			var nz := _zone(near)
			var np: Vector2 = Vector2(nz.get_center().x, nz.position.y) + Vector2(0, (-_fig_top(near["e"]) + 2.0) if near["e"]["kind"] == "npc" else -12.0)
			np.y += sin(time * 5.0) * 2.0
			c.draw_colored_polygon(PackedVector2Array([np + Vector2(-6, -7), np + Vector2(6, -7), np + Vector2(0, 1)]), C_AMBER)
			c.draw_polyline(PackedVector2Array([np + Vector2(-6, -7), np + Vector2(6, -7), np + Vector2(0, 1), np + Vector2(-6, -7)]), C_INK, 1.0)

		if st == St.DIALOG and talking != null and str(dnode.get("who", "sys")) != "sys":
			var tp: Vector2 = talking["pos"]
			c.draw_set_transform(tp + Vector2(0, -2), 0.0, Vector2(k, 0.4 * k))
			c.draw_arc(Vector2.ZERO, 13.0, 0, TAU, 28, Color(C_AMBER, 0.55), 2.0, true)
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			var txt: String = dpages[dpage] if dpage < dpages.size() else ""
			var em := ""
			if txt.ends_with("?"):
				em = "?"
			elif txt.ends_with("!"):
				em = "!"
			elif txt.ends_with("..."):
				em = "..."
			if em != "" and dmode == "text":
				var ep: Vector2 = tp + Vector2(12.0 * k, -_fig_top(talking["e"]) + 6.0)
				_bubble(c, ep, 8.0)
				c.draw_string(font, ep + Vector2(-8, 5), em, HORIZONTAL_ALIGNMENT_CENTER, 16, 13, C_INK)

	if wx != "" and not fx_off:
		var n := 24 if _c("fps") == 1 else 48
		for i in n:
			var m: Array = motes[i % motes.size()]
			var s0: float = float(m[0]) * 2.0 + i * 13.0
			var s1: float = float(m[1]) * 2.0 + i * 7.0
			var s2: float = float(m[2])
			match wx:
				"snow":
					var p1 := Vector2(fposmod(s0 + sin(time * 0.7 + i) * 14.0 + time * 9.0, 640.0), fposmod(s1 + time * (24.0 + s2 * 20.0), 400.0))
					c.draw_circle(cam + p1, 1.3 + s2 * 1.3, Color(1, 1, 1, 0.6), true, -1.0, true)
				"rain":
					var p2 := Vector2(fposmod(s0 - time * 60.0, 640.0), fposmod(s1 + time * (380.0 + s2 * 120.0), 400.0))
					c.draw_line(cam + p2, cam + p2 + Vector2(-2, 9), Color(0.8, 0.9, 1.0, 0.22), 1.0, true)
				"dust":
					var p3 := Vector2(fposmod(s0 + time * (60.0 + s2 * 70.0), 640.0), fposmod(s1 + sin(time + i) * 10.0, 400.0))
					c.draw_circle(cam + p3, 1.2, Color(0.95, 0.85, 0.65, 0.2), true, -1.0, true)
				"ember":
					var p4 := Vector2(fposmod(s0 + sin(time * 0.9 + i) * 12.0, 640.0), fposmod(s1 - time * (18.0 + s2 * 22.0), 400.0))
					c.draw_circle(cam + p4, 1.0 + s2 * 0.6, Color(1.0, 0.6, 0.25, 0.25 + 0.3 * absf(sin(time * 2.0 + i))), true, -1.0, true)
				_:
					if i % 2 == 0:
						var p5 := Vector2(fposmod(s0 + time * (5.0 + s2 * 8.0), 640.0), fposmod(s1 + sin(time * 0.6 + s0) * 9.0 - time * 2.5, 400.0))
						c.draw_circle(cam + p5, 0.9 + s2 * 0.8, Color(1, 1, 0.9, 0.14 + 0.16 * s2) if wx == "motes" else Color(0.9, 0.97, 1.0, 0.1 + 0.12 * s2), true, -1.0, true)

	if str(S.get("loc", "")).begins_with("r_") and not M.has("bg"):
		c.draw_rect(Rect2(cam, Vector2(640, 400)), Color(1.0, 0.55, 0.3, 0.1))

# The studio's intro comes first, on every start, the same in each of its games.
func _studio() -> void:
	st = St.OPEN
	open_t = 0.0
	intro = load("res://studio/intro.gd").new()
	intro.volume_db = _vol_db(vol_sound) if vol_sound > 0 else -80.0
	intro.opening.connect(func ():
		intro_on = true
		_music("title"))
	intro.done.connect(func (): intro = null)
	add_child(intro)

func _u_open(d: float) -> void:
	if intro != null and not intro_on:
		return
	open_t += d
	if intro != null: # still clearing; the buttons are its own until it has
		return
	if open_t > opening.PEN or (open_t > 0.4 and (_just("ok") or _just("back") or _just("pause"))):
		opening.t = 0.0
		st = St.TITLE

func _d_open(c: CanvasItem) -> void:
	opening.draw_megan(c, open_t)

# Framed object/architecture pictures for the Artifacts detail pane. Separate
# from the cinematic gallery, so opening a journal entry does not unlock art there.
const CODEX_ARTIFACT_ART := {
	"a_rubbing": "codex_artifacts/ines_rubbing.jpg",
	"a_relic": "codex_artifacts/asterion_fragment.jpg",
	"a_regulator": "spr/regulator_ruin.png",
	"u_shard": "spr/tideglass_shard.png",
	"u_frag": "codex_artifacts/lowtide_fragment.jpg",
	"k_a_bead": "codex_artifacts/pell_bead.jpg",
	"h_a_stone": "spr/old_anchor_stone.png",
	"vd_a_arch": "spr/old_root_arch.png",
	"qm_a_vault": "scene/quiet_moon_vault.jpg",
}

const CODEX_ART := {
	"a_relic": "@the_relic", "bk_p_astrid": "astrid", "bk_p_ravi": "ravi", "bk_p_tobias": "tobias", "bk_w": "@brink_aurora", "cs_p_osei": "osei",
	"cs_p_petrov": "petrov", "cs_p_thessaly": "thessaly", "cs_w": "@station_coalition", "ea_p_adeyemi": "speaker", "ea_p_ruiz": "ruiz", "ea_p_sato":
	"sato", "ea_p_sefa": "sefa", "ea_p_tanaka": "tanaka", "ea_p_voss": "voss", "ea_w": "@assembly_in_session", "em_p_dolores": "dolores", "em_p_kwame":
	"kwame", "em_p_lune": "lune", "em_w": "@ember_dock", "g_p_bix": "bix", "g_p_bolo": "bolo", "g_p_fenn": "fenn", "g_p_odo": "odo", "g_p_tik": "tik",
	"g_p_tully": "tully", "g_p_vesh": "vesh", "g_p_wamba": "wamba", "g_sp_jubb": "jubb", "g_sp_nim": "nim", "g_w_gala": "@gala_arrival", "h_p_corrin":
	"corrin", "h_p_orlo": "orlo", "h_p_ovessa": "ovessa", "h_p_pipit": "pipit", "h_p_quillon": "quillon", "h_p_sorrel": "sorrel", "h_p_tuck": "tuck",
	"h_sp_auren": "auren", "h_sp_choir": "choir", "h_w_halcyon": "@halcyon_arrival", "k_p_asha": "asha", "k_p_brannoc": "brannoc", "k_p_coss": "coss",
	"k_p_dren": "dren", "k_p_halane": "halane", "k_p_ime": "ime", "k_p_ket": "ket", "k_p_luma": "luma", "k_p_pell": "pell", "k_sp_soot": "sw", "k_sp_vey":
	"vey", "k_w_kiln": "@kiln_arrival", "mr_p_mags": "mags", "mr_p_tumm": "tumm", "mr_p_wynn": "wynn", "mr_w": "@station_drifter", "mx_p_ilve": "ilve",
	"mx_p_maris": "maris", "mx_w": "@station_varr", "p_baru": "baru", "p_bex": "bex", "p_dagh": "dagh", "p_hale": "hale", "p_hesk": "hesk", "p_ines":
	"ines", "p_kiran": "kiran", "p_maren": "maren", "p_noor": "noor", "p_ok": "ok", "p_orrin": "orrin", "p_pim": "pim", "p_quill": "quill", "p_rill":
	"rill", "p_sael": "sael", "p_sisi": "sisi", "p_thond": "thond", "p_tii": "tii", "p_tomas": "tomas", "p_wen": "wen", "qm_w": "@quiet_moon_vault",
	"r_rank": "@campus_dawn", "r_wall": "@quiet_wall", "sp_ilu": "ilu", "sp_korr": "korr", "sp_varr": "ilve", "ty_p_halima": "halima", "ty_w":
	"@tycho_earthrise", "tz_p_keeper": "tkeeper", "tz_w": "@tessera_arrival", "sp_went": "went_knocked", "wn_w": "@string", "wn_p_knocked": "went_knocked", "wn_p_swept": "went_swept", "wn_p_mended": "went_mended", "wn_p_notyet": "went_notyet", "sp_hadal": "hadal_muro", "sp_ahead": "wick", "rc_w": "@reach_adrift", "rc_p_muro": "hadal_muro", "rc_p_ansa": "hadal_ansa", "rc_p_teck": "hadal_teck", "rc_p_lio": "hadal_lio", "rc_p_wick": "wick", "rc_p_crew": "tug_gerald", "sp_happened": "ck_luckily", "ck_w": "@clinker_storm", "ck_p_luckily": "ck_luckily", "ck_p_onlyjust": "ck_onlyjust", "ck_p_well": "ck_well", "ck_r_field": "@clinker_field", "sp_listeners": "hb_tuned", "hb_w": "@harbour_moon", "hb_p_tuned": "hb_tuned", "hb_p_mean": "hb_meanwhile", "hb_p_asyou": "hb_asyou", "hb_p_crackle": "hb_crackle", "hb_r_serial": "@harbour_quarter", "wd_w": "@weekend_town", "wd_p_doris": "wk_doris", "wd_p_monday": "wk_monday", "wd_p_nineteen": "wk_nineteen", "wd_r_12b": "quill", "u_p_dab": "dab", "u_p_ishe": "ishe", "u_p_kesh": "kesh", "u_p_mim": "mim",
	"u_p_orrel": "orrel", "u_p_sennah": "sennah", "u_p_tavi": "tavi", "u_sp_oumi": "oumi", "u_w_oum": "@far_pool", "vd_p_ansah": "ansah", "vd_p_bao":
	"bao", "vd_p_lindholm": "lindholm", "vd_p_okafor": "okafor", "vd_p_thane": "thane", "vd_w_verdance": "@verdance_arrival", "w_earth": "@campus_dawn",
	"w_sedge": "@sedge_arrival", "s_human": "%hero", "u_p_fear": "sennah", "vd_sp_lumen": "%lumen_other_a",
	"ea_p_parents": "@family_table"
}




var talk_src := ""
var hud_node: Control = null
var hud_a := 0.0
var hud_idle := 0.0
var hud_show := 6.0
var hud_nw := -1
var hud_sb: StyleBoxFlat = null
var hud_w := 190.0

func _unstick() -> void:


	if not _blocked(ppos):
		return
	for r in range(2, 80, 2):
		for k in 16:
			var p: Vector2 = ppos + Vector2(float(r), 0.0).rotated(TAU * float(k) / 16.0)
			if not _blocked(p):
				ppos = p
				_tr("unstuck %d px on %s" % [r, map_id])
				return

func _mark_after_talk() -> void:


	var src := talk_src
	talk_src = ""
	if src == "" or sim_mode or not S.has("j"):
		return
	var sn: Dictionary = S.get("sn", { })
	sn[_leaf(src)] = 1
	S["sn"] = sn
	mark_t = 0.0

func _has_more(node: String, sn: Dictionary) -> bool:

	var lf := _leaf(node)
	if not sn.has(lf):
		return true
	if lf.find(">") >= 0:
		return false
	var n = nodes.get(lf)
	if not (n is Dictionary):
		return false
	var ak: Dictionary = S.get("ak", { })
	for ch in _choices(n):
		var to := str(ch.get("to", ""))
		if to == "" or to.begins_with("!"):
			continue
		if not ak.has(str(hash(lf + "|" + str(ch.get("t", ""))))):
			return true
	return false

# A page says only what you've found out, and more is written on it as you go.
func _page_text(e: Dictionary) -> String:
	var t := str(e["text"])
	for m in e.get("more", []):
		if _cond(m[0]):
			t += " " + str(m[1])
	return t

func _codex_plain(c: CanvasItem, e: Dictionary) -> void:
	_txt(c, Vector2(282, 86), e["title"], 18, C_AMBER)
	if e["sub"] != "":
		_txt(c, Vector2(282, 104), str(e["sub"]).to_upper(), 11, C_TEAL)
	_rich(c, Vector2(282, 114), 320.0, str(e["text"]), 99999, _rsize(15), C_TEXT)

func _hud_frame(d: float) -> void:


	if ui == null:
		return
	if hud_node == null:
		hud_node = Control.new()
		hud_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud_node.size = Vector2(640, 400)
		hud_node.draw.connect(func (): _d_hud_hints(hud_node))
		ui.add_child(hud_node)
	var mode := _c("hudhint")
	var want := 0.0
	if st == St.PLAY and not sim_mode:
		var moving := Input.get_vector("left", "right", "up", "down").length() > 0.1
		hud_idle = 0.0 if moving else hud_idle + d
		hud_show = maxf(0.0, hud_show - d)
		var nwc: int = (S.get("nw", { }) as Dictionary).size() if S.get("nw") is Dictionary else 0
		if hud_nw >= 0 and nwc > hud_nw:
			hud_show = maxf(hud_show, 5.0)
		hud_nw = nwc
		if mode == 1 or fx_off:
			want = 1.0
		elif mode == 0 and (hud_show > 0.0 or hud_idle > 3.0):
			want = 1.0
	hud_a = move_toward(hud_a, want, d * (4.0 if want > hud_a else 1.5))
	if fx_phase == 2 and fx_hold > 1.0:
		hud_a = 0.0 # a black screen with something to read on it
	hud_node.visible = hud_a > 0.01
	hud_node.modulate = Color(1, 1, 1, hud_a)
	hud_node.queue_redraw()

func _hud_chip(c: CanvasItem, x: float, key: String, label: String) -> float:
	var w := _btn(c, Vector2(x + 9.0, 384), key, label) - 7.0
	_hit(Rect2(x - 4.0, 370, w + 8.0, 28), "hud", ["X", "Y", "Map"].find(key))
	return w

func _hud_pill(c: CanvasItem, r: Rect2) -> void:
	if hud_sb == null:
		hud_sb = StyleBoxFlat.new()
		hud_sb.bg_color = Color(0.05, 0.07, 0.14, 0.72)
		hud_sb.set_corner_radius_all(13)
		hud_sb.border_color = Color(C_AMBER, 0.3)
		hud_sb.border_width_top = 1
		hud_sb.anti_aliasing = true
	c.draw_style_box(hud_sb, r)

func _d_hud_hints(c: CanvasItem) -> void:
	if st != St.PLAY or hud_a <= 0.01:
		return
	var gap := 16.0
	var x0 := 640.0 - 18.0 - hud_w
	_hud_pill(c, Rect2(x0 - 14.0, 371, hud_w + 28.0, 26))
	var x := x0
	if _has_new(""):
		c.draw_circle(Vector2(x - 6.0, 384), 2.5, C_TEAL, true, -1.0, true)
	x += _hud_chip(c, x, "X", "Codex") + gap
	x += _hud_chip(c, x, "Y", "Hint") + gap
	x += _hud_chip(c, x, "Map", "Map")
	hud_w = x - x0



func _room_under(c: CanvasItem) -> void:

	if map_id == "ship" and _flag("relic_set") and not _flag("frag_gone") and (not _flag("ea_set") or _flag("ea_lent")):
		_draw_cradle_relic(c)
	if _quarters_occupied():
		c.draw_texture_rect(_img("spr/d_quarters_resting.png"), Rect2(50.0, 61.0, 88.0, 54.0), false)

func _quarters_occupied() -> bool:
	return map_id == "dquart" and _flag("mr_rescued")

func _draw_cradle_relic(c: CanvasItem) -> void:
	var gp := Vector2(455.0, 226.0)
	var pulse := 0.5 if fx_off else 0.5 + 0.5 * sin(time * 1.6)
	for i in 5:
		c.draw_circle(gp, 24.0 - i * 4.5 + pulse * 2.0, Color(0.45, 0.95, 0.9, 0.03 + i * 0.022), true, -1.0, true)
	var pts := PackedVector2Array([gp + Vector2(-7, 1), gp + Vector2(-4, -3), gp + Vector2(3, -4), gp + Vector2(7, -1), gp + Vector2(5, 3), gp + Vector2(-3, 4)])
	c.draw_colored_polygon(pts, Color(0.06, 0.09, 0.13))
	var ring := pts.duplicate()
	ring.append(pts[0])
	c.draw_polyline(ring, Color(0.55, 0.92, 0.95, 0.55), 1.0)
	c.draw_arc(gp + Vector2(0.5, 0.0), 2.6, -2.6, 1.7, 12, Color(0.65, 1.0, 0.95, 0.55 + 0.45 * pulse), 1.0, true)
	c.draw_line(gp + Vector2(-3, -2), gp + Vector2(1, -3), Color(1, 1, 1, 0.35), 1.0, true)
	if not fx_off:
		for i in 3:
			var t := fposmod(time * 0.45 + i * 0.33, 1.0)
			var mp := gp + Vector2(sin(time * 1.3 + i * 2.1) * 5.0, -4.0 - t * 18.0)
			c.draw_circle(mp, 0.9, Color(0.75, 1.0, 0.95, 0.55 * (1.0 - t)), true, -1.0, true)





const SCENE_ALIAS := { "woven_light": "woven_light_c" }
const JCAT_FIX := { "u_greet": "Records", "u_weave": "Records" }
const WORLD_JNAMES := { "sedge": ["Sedge"], "oum": ["Oum"], "kiln": ["Kiln"], "halcyon": ["Halcyon Deep"], "gala": ["Gala"], "verdance": ["Verdance"],
	"tycho": ["Tycho Relay"], "quiet": ["The Quiet Moon"], "brink": ["Brink"], "ember": ["Ember Dock"], "concord": ["Concord Station"],
	"exchange": ["The Meridian Exchange"], "mags": ["Mags' Rest"], "earth": ["Earth"], "tessera": ["Tessera"], "went": ["The String"], "reach": ["The Third Opinion"], "weekend": ["Weekend"], "clinker": ["Clinker"], "harbour": ["Harbour Street"] }
const CX_ROWS := 13
const CX_TOP := 78.0
const CX_RH := 22.0
const CX_BOTTOM := 352.0
var cx_page := 0
var cx_key := ""
var cx_cache: Dictionary = { }

func _scene_name(n: String) -> String:
	n = str(SCENE_ALIAS.get(n, n))
	var hv: String = n + ("_f" if _hero() == "ev_f" else "_m")
	if ResourceLoader.exists("res://hd/scene/%s.jpg" % hv):
		n = hv
	return n

func _fix_journal() -> void:
	for id in JCAT_FIX:
		if jdata.has(id):
			jdata[id]["cat"] = JCAT_FIX[id]
	for id in jdata:
		if str(jdata[id].get("world", "")) == "Wren":
			jdata[id]["world"] = "The Wren"



func _codex_list() -> Array:
	var out := []
	var tab: String = TABS[tab_i]
	var nw: Dictionary = S.get("nw", { })
	if tab == "Missions":
		# Marked as tracked: the mission the player chose, or else the one the
		# "Now:" line names.
		var pin := _pinned()
		if pin != str(S.get("pin", "")):
			pin = _serving()
		var names := ["Active", "Optional", "Complete", "Set aside"]
		for want in [0, 1, 2, 3]:
			var part := []
			for id in S["m"]:
				if not mdata.has(id):
					continue
				var state := int(S["m"][id])
				var done: bool = state == 1
				var opt: bool = bool(mdata[id].get("opt", false))
				# 2: still open when you left its world. Kept, but no longer a thing to do.
				var grp := 3 if state == 2 else (2 if done else (1 if opt else 0))
				if grp != want:
					continue
				# Said plainly, so nobody goes back to look for a way to finish it.
				var sub := "Set aside  ·  its moment has passed" if state == 2 else str(names[grp]) + ("  ·  tracked" if id == pin else "")
				var it := { "id": id, "title": str(mdata[id]["title"]), "text": str(mdata[id]["text"]), "sub": sub,
					"new": nw.has(id), "m": state == 0, "grp": names[grp], "done": done, "aside": state == 2, "pin": id == pin }
				if id == pin:
					part.push_front(it)
				else:
					part.append(it)
			out.append_array(part)
		return out
	if tab == Story.Log.TAB:
		for p in Story.Log.pages(_cond) if _flag("launched") else []:
			out.append({ "id": p["id"], "title": p["title"], "text": p["text"], "sub": p["world"], "new": nw.has(p["id"]), "m": false, "grp": p["world"] })
		return out
	var order := []
	var by := { }
	for id in S["j"]:
		if not jdata.has(id):
			continue
		var e: Dictionary = jdata[id]
		if str(e["cat"]) != tab:
			continue
		var g := str(e.get("world", ""))
		if not by.has(g):
			by[g] = []
			order.append(g)
		by[g].append({ "id": id, "title": str(e["title"]), "text": _page_text(e), "sub": g, "new": nw.has(id), "m": false, "grp": "" if tab == "Worlds" else g })
	for g in order:
		out.append_array(by[g])
	return out

func _codex_rows(list: Array) -> Array:
	var rows := []
	var counts := { }
	for e in list:
		var g := str(e.get("grp", ""))
		counts[g] = int(counts.get(g, 0)) + 1
	var last := ""
	for i in list.size():
		var g2 := str(list[i].get("grp", ""))
		if g2 != "" and g2 != last:
			rows.append({ "hdr": g2, "n": int(counts[g2]) })
		last = g2
		rows.append({ "i": i })
	return rows

func _codex_art_for(e: Dictionary) -> Array:
	if bool(e.get("m", false)) or e.has("pin"):
		return []
	var id := str(e.get("id", ""))
	var object_path := str(CODEX_ARTIFACT_ART.get(id, ""))
	if not object_path.is_empty() and ResourceLoader.exists("res://hd/" + object_path):
		return ["artifact", _img(object_path)]
	var v: String = str(CODEX_ART.get(id, ""))
	if v == "" and jdata.has(id) and str(jdata[id].get("cat", "")) == "People":
		for k in Story.WHO:
			if str(Story.WHO[k][0]) == str(e.get("title", "")) and str(Story.WHO[k][1]) != "":
				v = str(k)
				break
	if v == "":
		return []
	if v.begins_with("%"):
		var fn := v.substr(1)
		if fn == "hero":
			fn = _hero()
		if not ResourceLoader.exists("res://hd/face/%s.jpg" % fn):
			return []
		return ["face", _face(fn)]
	if v.begins_with("@"):
		var sname := v.substr(1)
		var nn := _scene_name(sname)
		if id == "a_relic":
			var seen: Array = gal.get("scenes", [])
			if not (seen.has(sname) or seen.has(nn)):
				return []
		if not ResourceLoader.exists("res://hd/scene/%s.jpg" % nn):
			return []
		return ["scene", _img("scene/%s.jpg" % nn)]
	if not Story.WHO.has(v):
		return []
	var f := str(Story.WHO[v][1])
	if f == "" or not ResourceLoader.exists("res://hd/face/%s.jpg" % f):
		return []
	return ["face", _face(f)]

func _cx_layout(e: Dictionary) -> Dictionary:
	var art := _codex_art_for(e)
	var kind: String = "" if art.is_empty() else str(art[0])
	var top := 114.0
	var first := 114.0
	if kind in ["face", "artifact"]:
		top = 162.0
		first = 162.0
	elif kind == "scene":
		first = 222.0
	return { "art": art, "kind": kind, "first": first, "top": top }

func _cx_pages(e: Dictionary) -> Array:
	var lay := _cx_layout(e)
	var size := _rsize(15)
	var text := str(e["text"])
	var key := "%d|%d|%s|%d|%s" % [text.hash(), size, str(lay["kind"]), int(rfont == font), str(e.get("id", ""))]
	if cx_cache.has(key):
		return cx_cache[key]
	var pages := []
	var avail: float = CX_BOTTOM - float(lay["first"])
	var cur := ""
	for word in text.split(" "):
		var cand: String = word if cur == "" else cur + " " + word
		if cur != "" and _rich(null, Vector2.ZERO, 320.0, cand, 0, size, C_TEXT) > avail:
			pages.append(cur)
			cur = word
			avail = CX_BOTTOM - float(lay["top"])
		else:
			cur = cand
	if cur != "" or pages.is_empty():
		pages.append(cur)

	if pages.size() > 1 and _rich(null, Vector2.ZERO, 320.0, str(pages[-1]), 0, size, C_TEXT) <= size * 1.8:
		var prev: String = pages[-2]
		var room: float = CX_BOTTOM - float(lay["top"])
		var cut := prev.rfind(". ")
		var moved: String = ""
		if cut > prev.length() / 3:
			moved = prev.substr(cut + 2) + " " + str(pages[-1])
			if _rich(null, Vector2.ZERO, 320.0, moved, 0, size, C_TEXT) <= room:
				pages[-2] = prev.substr(0, cut + 1)
				pages[-1] = moved
				moved = "ok"
		if moved != "ok":
			var words: PackedStringArray = prev.split(" ")
			var tail: String = str(pages[-1])
			var k := words.size()
			while k > 4 and _rich(null, Vector2.ZERO, 320.0, tail, 0, size, C_TEXT) <= size * 1.8:
				k -= 1
				tail = words[k] + " " + tail
			pages[-2] = " ".join(words.slice(0, k))
			pages[-1] = tail
	cx_cache[key] = pages
	return pages

func _cx_group_jump(list: Array, dir: int) -> void:
	if list.is_empty():
		return
	var g := str(list[j_sel].get("grp", ""))
	var i := j_sel
	if dir > 0:
		while i < list.size() and str(list[i].get("grp", "")) == g:
			i += 1
		j_sel = mini(i, list.size() - 1)
	else:
		while i > 0 and str(list[i].get("grp", "")) == g:
			i -= 1
		var g2 := str(list[i].get("grp", ""))
		while i > 0 and str(list[i - 1].get("grp", "")) == g2:
			i -= 1
		j_sel = i

func _u_codex() -> void:
	var list := _codex_list()
	var n := list.size()
	if _just("tabr") or _just("tabl"):
		tab_i = (tab_i + (1 if _just("tabr") else TABS.size() - 1)) % TABS.size()
		j_sel = 0
		cx_page = 0
		_sfx("move", -12)
		return
	if n > 0:
		j_sel = clampi(j_sel, 0, n - 1)
		var before := j_sel
		if _rep("down"):
			j_sel = (j_sel + 1) % n
			_sfx("move", -12)
		if _rep("up"):
			j_sel = (j_sel + n - 1) % n
			_sfx("move", -12)
		var pages := _cx_pages(list[j_sel])
		var dx := (1 if _rep("right") else 0) - (1 if _rep("left") else 0)
		if dx != 0:
			if pages.size() > 1:
				var np := clampi(cx_page + dx, 0, pages.size() - 1)
				if np != cx_page:
					cx_page = np
					_sfx("move", -12)
			elif TABS[tab_i] != "Worlds":
				_cx_group_jump(list, dx)
				_sfx("move", -12)
		if j_sel != before:
			cx_page = 0
		var e: Dictionary = list[j_sel]
		if e["new"]:
			var nw: Dictionary = S.get("nw", { })
			nw.erase(e["id"])
			S["nw"] = nw
		if _just("ok") and e["m"]:
			S["pin"] = e["id"]
			j_sel = 0
			cx_page = 0
			mark_t = 0.0
			_sfx("ok", -10)
			_objective_target()
			if pin_idle:
				toasts.append(["Nothing to do for that one yet. Still on: " + _objective_line(), 5.0])
	if _just("back") or _just("journal"):
		st = codex_back
		_sfx("back", -10)

func _d_codex(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 0, 640, 400), Color(0.03, 0.02, 0.08, 0.8))
	_panel(c, Rect2(20, 16, 600, 368))
	var x := 34.0
	for i in TABS.size():
		var w: float = font.get_string_size(TABS[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 18
		if i == tab_i:
			_box(c, Rect2(x, 26, w, 24), C_AMBER)
		_txt(c, Vector2(x + 9, 43), TABS[i], 14, C_INK if i == tab_i else C_DIM)
		if _has_new(TABS[i]):
			c.draw_circle(Vector2(x + w - 4, 30), 3.0, C_TEAL, true, -1.0, true)
		x += w + 6
	c.draw_line(Vector2(34, 54), Vector2(606, 54), Color(C_AMBER, 0.5))
	var list := _codex_list()
	if list.is_empty():
		_txt(c, Vector2(40, 84), "Nothing recorded here yet.", 15, C_DIM)
	j_sel = clampi(j_sel, 0, maxi(0, list.size() - 1))
	var rows := _codex_rows(list)
	var sel_row := 0
	for r in rows.size():
		if rows[r].has("i") and int(rows[r]["i"]) == j_sel:
			sel_row = r
	var first := clampi(sel_row - 6, 0, maxi(0, rows.size() - CX_ROWS))
	if sel_row > 0 and first == sel_row - 6 and rows[first].has("i") and first > 0 and rows[first - 1].has("hdr"):
		first -= 1
	var y := CX_TOP
	for r in range(first, mini(rows.size(), first + CX_ROWS)):
		var row: Dictionary = rows[r]
		if row.has("hdr"):
			_txt(c, Vector2(36, y + 1), str(row["hdr"]).to_upper(), 11, C_TEAL)
			c.draw_string(font, Vector2(150, y + 1), str(row["n"]), HORIZONTAL_ALIGNMENT_RIGHT, 100, 11, Color(C_TEAL, 0.7))
			c.draw_line(Vector2(36, y + 6), Vector2(250, y + 6), Color(C_TEAL, 0.22))
		else:
			var i: int = int(row["i"])
			var it: Dictionary = list[i]
			var sel := i == j_sel
			if sel:
				_ebar(c, "codex%d" % tab_i, Rect2(32, y - 14, 222, 21), Color(C_AMBER, 0.2))
			var ix := 46.0 if str(it.get("grp", "")) != "" else 40.0
			if it["new"]:
				c.draw_circle(Vector2(ix - 7, y - 3), 2.5, C_TEAL, true, -1.0, true)
			elif bool(it.get("pin", false)):
				c.draw_colored_polygon(PackedVector2Array([Vector2(ix - 10, y - 7), Vector2(ix - 4, y - 3), Vector2(ix - 10, y + 1)]), C_TEAL)
			elif bool(it.get("done", false)):
				c.draw_polyline(PackedVector2Array([Vector2(ix - 11, y - 3), Vector2(ix - 8, y), Vector2(ix - 3, y - 7)]), Color(C_DIM, 0.8), 1.5)
			var col := C_TEXT if sel else (Color(C_DIM, 0.75) if bool(it.get("done", false)) or bool(it.get("aside", false)) else C_DIM)
			var tz := 14 # a long title is written smaller, not cut off
			while tz > 9 and font.get_string_size(str(it["title"]), HORIZONTAL_ALIGNMENT_LEFT, -1, tz).x > 253.0 - ix:
				tz -= 1
			c.draw_string(font, Vector2(ix, y + 2), str(it["title"]), HORIZONTAL_ALIGNMENT_LEFT, 254 - ix, tz, col)
		y += CX_RH
	if rows.size() > CX_ROWS:
		var th := 290.0
		var bh := maxf(24.0, th * float(CX_ROWS) / float(rows.size()))
		var by := 64.0 + (th - bh) * float(first) / float(rows.size() - CX_ROWS)
		c.draw_rect(Rect2(259, 64, 3, th), Color(1, 1, 1, 0.06))
		c.draw_rect(Rect2(259, by, 3, bh), Color(C_AMBER, 0.55))
	if not list.is_empty():
		var noun := "mission" if TABS[tab_i] == "Missions" else "entry"
		var plural := "missions" if TABS[tab_i] == "Missions" else "entries"
		_txt(c, Vector2(36, 373), "%d %s" % [list.size(), noun if list.size() == 1 else plural], 11, Color(C_DIM, 0.8))
	c.draw_line(Vector2(266, 62), Vector2(266, 372), Color(C_AMBER, 0.3))
	var bx := 290.0
	var pages := []
	if not list.is_empty():
		var e: Dictionary = list[j_sel]
		pages = _cx_pages(e)
		cx_page = clampi(cx_page, 0, pages.size() - 1)
		_d_codex_detail(c, e)
		# the names of keys can be long ones, so the row is measured first and always ends inside the page
		var row: float = _btns_w((([["A", "Track"]] if e["m"] else []) + ([["<>", "Page %d of %d" % [cx_page + 1, pages.size()]]] if pages.size() > 1 else []) + [["B", "Close"]]) as Array) + 12.0
		bx = clampf(604.0 - row - _cx_tabs_w(), 276.0, 290.0)
		if e["m"]:
			bx += _btn(c, Vector2(bx, 368), "A", "Track")
		if pages.size() > 1:
			bx += _btn(c, Vector2(bx, 368), "<>", "Page %d of %d" % [cx_page + 1, pages.size()])
	_txt(c, Vector2(bx - 6, 373), _cx_tabs(), 12, C_DIM)
	bx += _cx_tabs_w()
	_btn(c, Vector2(bx, 368), "B", "Close")

func _cx_tabs() -> String:
	return "%s / %s: tabs" % [_gl("L1"), _gl("R1")]

func _cx_tabs_w() -> float:
	return font.get_string_size(_cx_tabs(), HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 12.0

func _d_codex_detail(c: CanvasItem, e: Dictionary) -> void:
	var lay := _cx_layout(e)
	var pages := _cx_pages(e)
	var pg := clampi(cx_page, 0, pages.size() - 1)
	var tsz := _rsize(15)
	var kind: String = lay["kind"]
	var ty: float = float(lay["first"]) if pg == 0 else float(lay["top"])
	if kind in ["face", "artifact"]:
		var r := Rect2(282, 66, 84, 84)
		c.draw_rect(r.grow(2.0), Color(0.03, 0.04, 0.09, 0.9))
		var t: Texture2D = lay["art"][1]
		if kind == "artifact":
			# Keep the entire object visible: existing sprites and scene art
			# come in different aspect ratios, unlike character portraits.
			var ts := t.get_size()
			var fitted := ts * minf(r.size.x / ts.x, r.size.y / ts.y)
			c.draw_texture_rect(t, Rect2(r.get_center() - fitted * 0.5, fitted), false)
		else:
			c.draw_texture_rect(t, r, false)
		c.draw_rect(r, C_LINE, false, 1.5)
		c.draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 1.5), Color(C_AMBER, 0.55))
		var tl := _rich(null, Vector2.ZERO, 224.0, str(e["title"]), 0, 18, C_AMBER)
		var ty0 := 76.0 if tl > 30.0 else 86.0
		_rich_font(c, Vector2(380, ty0), 224.0, str(e["title"]), 18, C_AMBER)
		if str(e["sub"]) != "":
			_txt(c, Vector2(380, ty0 + tl + 12.0), str(e["sub"]).to_upper(), 11, C_TEAL)
	else:
		_txt(c, Vector2(282, 86), str(e["title"]), 18, C_AMBER)
		if str(e["sub"]) != "":
			_txt(c, Vector2(282, 104), str(e["sub"]).to_upper(), 11, C_TEAL)
		if kind == "scene" and pg == 0:
			var t: Texture2D = lay["art"][1]
			var sz := t.get_size()
			var rr := Rect2(282, 116, 320, 96)
			var src_h := sz.x * rr.size.y / rr.size.x
			c.draw_texture_rect_region(t, rr, Rect2(0, (sz.y - src_h) * 0.45, sz.x, src_h))
			c.draw_rect(rr, C_LINE, false, 1.5)
	_rich(c, Vector2(282, ty), 320.0, str(pages[pg]), 99999, tsz, C_TEXT)
	if pages.size() > 1:
		var dx := 602.0 - pages.size() * 10.0
		for i in pages.size():
			c.draw_circle(Vector2(dx + i * 10.0 + 4.0, 356.0), 2.5 if i == pg else 2.0, C_AMBER if i == pg else Color(C_DIM, 0.5), true, -1.0, true)

func _rich_font(c: CanvasItem, pos: Vector2, w: float, s: String, size: int, col: Color) -> void:
	var lh: float = font.get_height(size) + 1.0
	var line := ""
	var y := pos.y
	for word in s.split(" "):
		var cand: String = word if line == "" else line + " " + word
		if line != "" and font.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > w:
			c.draw_string(font, Vector2(pos.x, y + font.get_ascent(size)), line, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
			y += lh
			line = word
		else:
			line = cand
	if line != "":
		c.draw_string(font, Vector2(pos.x, y + font.get_ascent(size)), line, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)



func _create_rows() -> Array:
	var rows := []
	if _has_her() and not create_return:
		rows.append("look")
	rows.append_array(["name", "track"])
	if _outfit_choices().size() > 1:
		rows.append("outfit")
	rows.append_array(["suit", "done"])
	return rows

func _to_create() -> void:
	sim_mode = false
	create_return = false
	look["outfit"] = ""
	pname = ""
	megan_shown = false
	name_edit = false
	name_buf = ""
	name_cur = Vector2i(0, 0)
	create_row = _create_rows().find("name")
	st = St.CREATE

func _start_name() -> void:
	name_edit = true
	name_buf = pname
	name_cur = Vector2i(0, 0)

func _switch_hero() -> void:
	look["avatar"] = 1 - int(look.get("avatar", 0))
	_sfx("move", -12)

func _discard_wardrobe() -> void:
	look = wardrobe_before["look"]
	pname = wardrobe_before["name"]
	S["name"] = pname
	wardrobe_before = {}
	_make_player()
	st = St.PLAY

func _cycle_suit(dx: int) -> void:
	var si := 0
	for k in SUIT_DESIGNS.size():
		if SUIT_DESIGNS[k][1] == _suit_id():
			si = k
			break
	look["suit_d"] = SUIT_DESIGNS[posmod(si + dx, SUIT_DESIGNS.size())][1]
	_sfx("move", -12)

# Register and draw these before the full row so a chevron click cannot fall through to Confirm.
func _create_suit_arrows(y: float) -> Array[Rect2]:
	return [Rect2(162, y - 23, 32, 32), Rect2(368, y - 23, 32, 32)]

func _register_create_suit_steps(y: float) -> void:
	var arrows := _create_suit_arrows(y)
	_hit(arrows[0], "create-suit-step", -1)
	_hit(arrows[1], "create-suit-step", 1)

func _u_create() -> void:
	if _u_confirm():
		return
	if Engine.get_process_frames() - kb_frame <= 1:
		return
	var rows := _create_rows()
	if name_edit:
		if _has_her() and not create_return and not kb_mode and (_just("tabl") or _just("tabr")):
			_switch_hero()
			return
		_u_name()
		return
	var n := rows.size()
	create_row = clampi(create_row, 0, n - 1)
	if _rep("down"):
		create_row = (create_row + 1) % n
		_sfx("move", -12)
	if _rep("up"):
		create_row = (create_row + n - 1) % n
		_sfx("move", -12)
	var key: String = rows[create_row]
	var dx := (1 if _rep("right") else 0) - (1 if _rep("left") else 0)
	if dx != 0:
		if key == "look":
			_switch_hero()
		elif key == "track" and not create_return:
			look["track"] = (look["track"] + dx + TRACKS.size()) % TRACKS.size()
			_sfx("move", -12)
		elif key == "outfit":
			_cycle_outfit(dx)
		elif key == "suit":
			_cycle_suit(dx)
	if _has_her() and not create_return and (_just("tabl") or _just("tabr")):
		_switch_hero()
	if _just("back"):
		if create_return:
			_ask("Discard changes and go back?", _discard_wardrobe)
			return
		_sfx("back", -10)
		if pname == "":
			_to_title()
		else:
			_ask("Go back to the title? This ambassador hasn't been saved.", _to_title)
		return
	if _just("ok"):
		_sfx("ok")
		if key == "name":
			_start_name()
		elif key == "look":
			_switch_hero()
		elif key == "outfit":
			_cycle_outfit(1)
		elif key == "suit":
			_cycle_suit(1)
		elif key != "done":
			create_row = n - 1
		elif create_return:
			if _save():
				wardrobe_before = {}
				st = St.PLAY
			else:
				_ask("Couldn't save. Discard changes? Choose No to keep editing and retry.", _discard_wardrobe)
		elif pname.strip_edges() == "":
			create_row = rows.find("name")
			_start_name()
		else:
			_fade(_begin_character)

func _begin_character() -> void:
	_new_state()
	if ngp_on:
		S["j"] = ngp_j.duplicate()
		S["ngp"] = true
	var had := has_save
	# Continue can replay the introduction until its first ordinary save.
	S["intro_pending"] = true
	if not _replace_slot(slot, _save_text()):
		_note(["Could not start this game.", "", "Your previous save is unchanged.", "Check storage and try again."], St.CREATE)
		return
	# A new Ambassador in an empty save has seen nothing yet.
	if ngp_on:
		_gal_copy(ngp_slot, slot)
	elif not had:
		gal_slot = slot
		gal = { "scenes": [], "music": [], "seen": [] }
		gal_dirty = true
		_save_gallery()
	_set_slot(slot)
	_show_intro()

func _show_intro() -> void:
	ingame = true
	var after_cards := func ():
		var into := func ():
			st = St.PLAY
			ingame = true
			_music(M["music"])
		var wake := func ():
			S.erase("intro_pending")
			start_dialog("wake")
		_fade(into, 2.2, ["Selection Day", "Cradle Campus, Rift Valley"], 1.0, wake)
	var cc := []
	for t in Story.INTRO:
		cc.append(["sys", t[0], t[1]])
	_show_cards(cc, after_cards)

func _d_create(c: CanvasItem) -> void:
	_scene(c, "space_transit", 0.55)
	_ctxt(c, 40, "Outreach Service: Candidate File", 20, C_TEXT)
	var can_switch := _has_her() and not create_return
	if name_edit:
		_txt(c, Vector2(48, 100), "Name", 16, C_AMBER)
		c.draw_rect(Rect2(110, 80, 250, 30), Color(1, 1, 1, 0.1))
		_txt(c, Vector2(120, 101), name_buf + ("_" if int(time * 2.5) % 2 == 0 and name_buf.length() < NAME_MAX else ""), 18, C_TEXT)
		for ry in 3:
			for rx in 10:
				var ch: String = NAME_ROWS[ry][rx]
				var cell := Rect2(48 + rx * 34, 130 + ry * 38, 30, 32)
				var on := name_cur.y == ry and name_cur.x == rx
				_box(c, cell, C_AMBER if on else Color(1, 1, 1, 0.08))
				var lab := ch
				if ch == " ":
					lab = "_"
				elif ch == "<":
					lab = "Del"
				c.draw_string(font, Vector2(cell.position.x, cell.position.y + 22), lab, HORIZONTAL_ALIGNMENT_CENTER, 30, 12 if ch == "<" else 16, C_INK if on else C_TEXT)
		var don := name_cur.y == 3
		c.draw_rect(Rect2(48, 250, 336, 32), C_AMBER if don else Color(1, 1, 1, 0.1))
		c.draw_string(font, Vector2(48, 272), "Done", HORIZONTAL_ALIGNMENT_CENTER, 336, 16, C_INK if don else C_DIM)
		_wrap(c, Vector2(48, 306), 350, "Enter your name. This is what people will call you. You can change it later at the mirror in your room.", 13, C_DIM)
		var bx := 48.0
		bx += _btn(c, Vector2(bx, 378), "A", "Pick")
		bx += _btn(c, Vector2(bx, 378), "B", "Delete")
		bx += _btn(c, Vector2(bx, 378), "X", "Space")
		_txt(c, Vector2(bx, 383), _gl("Start") + ": done", 13, C_DIM)
		if kb_mode:
			c.draw_rect(Rect2(40, 366, 360, 26), Color(0.09, 0.13, 0.21, 1.0))
			_txt(c, Vector2(48, 383), "Type your name on the keyboard, then press Enter", 13, C_TEXT)
	else:
		var rows := _create_rows()
		var labels := { "look": "Ambassador", "name": "Name", "track": "Training", "outfit": "Outfit", "suit": "Field suit" }
		var y := 92.0
		var desc_y := 0.0
		for i in rows.size():
			var key: String = rows[i]
			if key == "done":
				continue
			var sel := create_row == i
			var locked: bool = create_return and key == "track"
			if sel:
				_box(c, Rect2(36, y - 23, 370, 32), Color(1, 1, 1, 0.07))
			if key == "suit":
				_register_create_suit_steps(y)
			_hit(Rect2(36, y - 23, 370, 32), "create", i)
			_txt(c, Vector2(48, y), labels[key], 16, C_AMBER if sel else C_DIM)
			var v := ""
			match key:
				"look":
					v = "%d of 2" % (int(look.get("avatar", 0)) + 1)
				"name":
					v = pname if pname != "" else "(not chosen yet)"
				"track":
					v = TRACKS[look["track"]][1]
				"outfit":
					v = _outfit_name()
				"suit":
					v = _suit_name()
			if sel and key == "name":
				v = ("%s to %s a name" % [_gl("A"), "type" if kb_mode else "choose"]) if pname == "" else pname + "   (%s: edit)" % _gl("A")
			elif sel and not locked and key != "suit":
				v = "<  " + v + "  >"
			if key == "suit":
				var arrows := _create_suit_arrows(y)
				for a in range(arrows.size()):
					var arrow := arrows[a]
					_box(c, arrow, Color(1, 1, 1, 0.07))
					c.draw_string(font, Vector2(arrow.position.x, y), "<" if a == 0 else ">", HORIZONTAL_ALIGNMENT_CENTER, arrow.size.x, 16, C_AMBER if sel else C_DIM)
				c.draw_string(font, Vector2(194, y), v, HORIZONTAL_ALIGNMENT_CENTER, 174, 16, C_TEXT)
			else:
				_txt(c, Vector2(170, y), v, 16, C_DIM if locked else C_TEXT)
			if key == "track":
				desc_y = y
			y += 36.0
		_wrap(c, Vector2(48, y + 1), 350, TRACKS[look["track"]][2], 14, C_DIM)
		var clothes_hint := "Outfits are cosmetic. Field suits are worn when required." if rows.has("outfit") else "The field suit is for worlds where the air won't have you."
		_wrap(c, Vector2(48, y + 46), 366, clothes_hint, 12, C_DIM)
		var bsel := create_row == rows.size() - 1
		_hit(Rect2(48, 334, 150, 32), "create", rows.size() - 1)
		c.draw_rect(Rect2(48, 334, 150, 32), C_AMBER if bsel else Color(1, 1, 1, 0.1))
		c.draw_string(font, Vector2(48, 356), "Done" if create_return else "Begin", HORIZONTAL_ALIGNMENT_CENTER, 150, 17, C_INK if bsel else C_DIM)
	_panel(c, Rect2(424, 66, 190, 262))
	c.draw_string(font, Vector2(424, 90), "Reference portrait", HORIZONTAL_ALIGNMENT_CENTER, 190, 12, C_DIM)
	c.draw_texture_rect(_face(_hero()), Rect2(459, 98, 120, 120), false)
	if can_switch:
		var hint := "%s / %s: change ambassador" % [_gl("L1"), _gl("R1")]
		if kb_mode:
			hint = "Done, then < > on Ambassador" if name_edit else "< > on Ambassador: change"
		c.draw_string(font, Vector2(424, 344), hint, HORIZONTAL_ALIGNMENT_CENTER, 190, 12, C_DIM)
	var fr := int(time * 3) % 4
	var outfit_tex := _char(_outfit_sheet())
	_fig(c, outfit_tex, Rect2(440, 226, 80, 80), Rect2(0, _walk_sheet_row(outfit_tex, fr) * 96, 96, 96))
	_fig(c, _char(_suit_sheet()), Rect2(520, 226, 80, 80), Rect2(0, (96 if fr % 2 == 1 else 0), 96, 96))
	c.draw_string(font, Vector2(440, 318), "Outfit", HORIZONTAL_ALIGNMENT_CENTER, 80, 12, C_AMBER)
	c.draw_string(font, Vector2(520, 318), "Field suit", HORIZONTAL_ALIGNMENT_CENTER, 80, 12, C_AMBER)
	if not name_edit:
		if create_return:
			_btn(c, Vector2(240, 378), "B", "Discard changes")
		var display_rows := _create_rows()
		var selected: String = display_rows[clampi(create_row, 0, display_rows.size() - 1)]
		var confirm_label := "Change outfit" if selected == "outfit" else ("Change suit" if selected == "suit" else "Next")
		_btn(c, Vector2(430, 378), "A", confirm_label)



func _summary_rows() -> Array:
	var title := str(end_info.get("title", ""))
	var rows := []
	for line in end_info.get("lines", []):
		var s := str(line)
		if s.begins_with("Codex entries"):
			continue
		if title != "" and s.ends_with(": " + title):
			continue
		var at := s.find(": ")
		if at > 0:
			rows.append([s.substr(0, at), s.substr(at + 2)])
		else:
			rows.append(["", s])
	return rows

func _sum_wrap(v: String, sz: int, w: float) -> Array:
	if font.get_string_size(v, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x <= w:
		return [v]
	var out := []
	var cur := ""
	for word in v.split(" "):
		var cand: String = word if cur == "" else cur + " " + word
		if cur != "" and font.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > w:
			out.append(cur)
			cur = word
		else:
			cur = cand
	if cur != "":
		out.append(cur)
	return out

func _summary_extra(rows: Array, sz: int) -> int:
	var n := 0
	for r in rows:
		if str(r[0]) != "":
			n += _sum_wrap(str(r[1]), sz, 280.0).size() - 1
	return n

func _summary_learned() -> String:
	var have := 0
	var tot := 0
	if end_world == "":
		for id in Story.journal():
			tot += 1
			if S["j"].has(id):
				have += 1
	else:
		var names: Array = WORLD_JNAMES.get(end_world.trim_prefix("r_"), [])
		if names.is_empty():
			return ""
		for id in jdata:
			if str(jdata[id].get("world", "")) in names:
				tot += 1
				if S["j"].has(id):
					have += 1
	if tot == 0:
		return ""
	return "Learned here: %d of %d Codex entries" % [have, tot]

func _d_summary(c: CanvasItem) -> void:
	_scene(c, end_info.get("scene", "space_transit"), 0.55)
	c.draw_rect(Rect2(60, 44, 520, 314), Color(0.05, 0.07, 0.14, 0.62))
	c.draw_rect(Rect2(60, 44, 520, 1.5), Color(C_AMBER, 0.6))
	_ctxt(c, 70, str(end_info.get("head", "END OF CHAPTER ONE")), 13, C_TEAL)
	_ctxt(c, 106, str(end_info.get("title", "The Choosing")), 28, C_TEXT)
	_ctxt(c, 128, "Ambassador " + pname, 13, C_AMBER)
	c.draw_line(Vector2(250, 140), Vector2(390, 140), Color(C_AMBER, 0.4))
	var rows := _summary_rows()
	var sz := 14 if rows.size() <= 7 else 13
	var tall := rows.size() + _summary_extra(rows, sz)
	if tall > 8:
		sz = 12
		tall = rows.size() + _summary_extra(rows, sz)
	var lh := 23.0 if tall <= 6 else (20.0 if tall <= 8 else 18.0)
	var y := 166.0 + maxf(0.0, (164.0 - tall * lh) / 2.0)
	for r in rows:
		if str(r[0]) == "":
			_ctxt(c, y, str(r[1]), sz, C_TEXT, 80, 480)
		else:
			c.draw_string(font, Vector2(80, y), str(r[0]), HORIZONTAL_ALIGNMENT_RIGHT, 196, sz, C_AMBER)
			var parts := _sum_wrap(str(r[1]), sz, 280.0)
			for k in parts.size():
				c.draw_string(font, Vector2(290, y + k * (sz + 3)), str(parts[k]), HORIZONTAL_ALIGNMENT_LEFT, -1, sz, C_TEXT)
			y += (parts.size() - 1) * (sz + 3)
		y += lh
	var learned := _summary_learned()
	if learned != "":
		_ctxt(c, 338, learned, 12, C_DIM)
	c.draw_rect(Rect2(60, 358, 520, 42), Color(0.05, 0.07, 0.14, 0.62))
	_ctxt(c, 372, "Your choices travel with you. The game is saved; this is a good place to stop.", 12, C_DIM)
	_btns(c, 388, [["B", "Save and quit to title"], ["A", "Continue"]])

func _u_summary() -> void:
	if _too_soon(st_t):
		return
	if _just("back"):
		var q := func ():
			st = St.PLAY
			end_world = ""
			if _save():
				_to_title()
		_fade(q, 0.3)
		return
	if not _just("ok"):
		return
	var roll := 0
	if not fx_off:
		if end_world in Story.Earth.PLACES and not _flag("rolled"):
			S["rolled"] = true
			roll = 1
		elif end_world in Story.Tessera.PLACES and not _flag("rolled2"):
			S["rolled2"] = true
			roll = 2
	var home := "" if end_world in Story.Earth.PLACES or end_world in Story.Tessera.PLACES else end_world
	var go := func ():
		st = St.PLAY
		_music(M["music"])
		end_world = ""
		_save()
		if roll > 0:
			_start_roll(roll == 1)
		elif not way_plain and home != "":
			# one suggestion for the evening, and "no, thank you" is one of the answers
			S["hm"] = home
			start_dialog("hm_home")
	_fade(go, 0.3)
