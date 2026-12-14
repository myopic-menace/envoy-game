extends SceneTree

const Game = preload("res://main.gd")
const PATH := "user://envoy_save.json"
var failures := 0
var checked := 0

func _initialize() -> void:
	_run.call_deferred()

func _expect(value: bool, message: String) -> void:
	checked += 1
	if not value:
		failures += 1
		push_error(message)

func _write(path: String, data: Dictionary) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("Fixture could not be written: " + path)
		quit(2)
		return
	f.store_string(JSON.stringify(data))
	f.close()

func _run() -> void:
	var game := Game.new()
	game.maps = {"fixture": {"name": "Fixture room"}}
	var valid := {"S": {}, "map": "fixture", "px": 24.5, "py": 46, "name": "Recoverable"}
	var dir := DirAccess.open("user://")
	for tail in ["", ".bak", ".old", ".tmp", ".new"]:
		dir.remove(PATH.get_file() + tail)

	_write(PATH + ".bak", valid)
	var invalids := [
		{"S": {}, "map": "fixture", "py": 46},
		{"S": {}, "map": "fixture", "px": 24, "py": null},
		{"S": {}, "map": "fixture", "px": 24, "py": "46"},
		{"S": {}, "map": "fixture", "px": 24, "py": 46, "face": null},
	]
	for bad in invalids:
		_write(PATH, bad)
		var source := game._read_slot(PATH)
		_expect(source.get("path") == PATH + ".bak", "Should use the valid backup, not an unreadable position")
		_expect(game._slot_info(0).get("name") == "Recoverable", "Load menu should show the recoverable generation")

	var before := FileAccess.get_file_as_string(PATH + ".bak")
	_expect(not game._replace_slot(0, JSON.stringify(invalids[0])), "Incomplete import must not replace the slot")
	_expect(FileAccess.get_file_as_string(PATH + ".bak") == before, "Incomplete import must leave backup bytes unchanged")
	_write(PATH + ".old", valid)
	_expect(game._read_slot(PATH).get("path") == PATH + ".old", "Prior valid recovery should still precede backup")
	var primary := {"S": {}, "map": "fixture", "px": 0, "py": -1.25, "name": "Newer"}
	_expect(game._commit_save(PATH, JSON.stringify(primary)), "Commit accepts numeric coordinates, including zero and fractional")
	_expect(game._read_slot(PATH).get("path") == PATH, "Good primary still wins over older generations")
	_expect(game._slot_info(0).get("name") == "Newer", "Load menu uses the newest healthy generation")
	game.free()
	print("Save generation validation: %d checks, %d failures" % [checked, failures])
	quit(1 if failures else 0)
