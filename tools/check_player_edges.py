"""Run from the repo with python3 tools/check_player_edges.py. Requires Godot 4.
Isolated characterization probes for Envoy 1.3.8. Expected red before fixes.
Uses production methods with stub dependencies, synthetic data and copied UI
rectangles. Revisit those fixtures when layout or method dependencies change.
"""
import os
from pathlib import Path
import re
import subprocess
import tempfile
import sys

METHODS = """
_just _commit_save _ask _u_confirm _slot_path _read_json _read_slot _slot_info
_refresh_saves _slot_text _replace_slot _copy_slot _notification _save_gallery
_hit _input _map_wayfinding_tap _music _vol_db _apply_volume
""".split()

FIXTURE = """extends Node
enum St { PLAY, DIALOG, PAUSE, MAP, SAVES, CREATE, JOT, CARDS, SUMMARY, NOTE, OPEN, LOG, PHOTO }
var st = St.SAVES
var maps = {"fixture":{"name":"Fixture"}}
var fail_saves := false
var fail_install := false
var saves_info = []
const SLOTS=3
var gal_dirty = true
var gal = {"scenes":["item"],"music":[]}
var hits = []
var confirm = {}
var conf_i := 1
var conf_no = Callable()
var saves_i := 0
var kb_mode = false
var fx_phase = 0
var name_edit = false
var kb_frame = 0
var jot_text = ""
var virt = []
var tap_frame = -1
var dmode = ""
var dsel = 0
var menu_i = 0
var travel_i = 0
var opt_i = 0
var menu_sel = 0
var create_row = 0
var map_exits_tab = false
var map_exit_i = 0
var wd_run = true
var fx_off = false
var accepted = false
func _key_name(_k): pass
func _jot_save(): pass
func _sfx(_s,_v=0): pass
func _save(): pass
func _open_pause(_p): st = St.PAUSE
var mus := []
var mus_i := 0
var cur_music := ""
var vol_music := 8
func _stream(_n,_ext): return null # Exercise gain automation without audio output.
func _gal_add(_kind,_n): pass
var failures := 0
func check(ok, label):
\tif not ok:
\t\tfailures += 1
\tprint("PASS " if ok else "FAIL ",label)
func _ready():
\tfor a in ["left","right","up","down","back","ok","esc"]:
\t\tInputMap.add_action(a)
\tfor i in 3:
\t\t_hit(Rect2(70,62+i*98,500,88),"slot",i)
\tfor i in 2:
\t\t_hit(Rect2(190+i*140,240,120,30),"conf",i)
\tfor trial in [[250,255,1],[390,245,0],[100,190,0],[250,255,0],[390,265,0],[390,255,0]]:
\t\taccepted = false
\t\tsaves_i = 0
\t\t_ask("Test",func(): accepted=true)
\t\tconf_i = trial[2]
\t\tvar ev = InputEventMouseButton.new()
\t\tev.button_index = MOUSE_BUTTON_LEFT
\t\tev.pressed = true
\t\tev.position = Vector2(trial[0],trial[1])
\t\t_input(ev)
\t\t_u_confirm()
\t\tcheck(accepted == (trial[0]==250) and saves_i==0 and confirm.is_empty()==(trial[0]!=100),str(trial))
\tfor state in [St.PLAY,St.DIALOG]:
\t\tst=state
\t\t_notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
\t\tcheck(st==St.PAUSE,"pause on focus loss "+str(state))
\tvar gdpath = "user://envoy_gallery.json"
\tDirAccess.make_dir_absolute(gdpath)
\t_save_gallery()
\tDirAccess.remove_absolute(gdpath)
\t_save_gallery()
\tcheck(FileAccess.file_exists(gdpath),"Gallery retry")
\tvar path = _slot_path(0)
\tvar good = JSON.stringify({"S":{},"map":"fixture","px":2,"py":4})
\tvar bad = JSON.stringify({"S":{},"map":"fixture"})
\tcheck(_replace_slot(0,good),"valid install")
\tfail_install=true
\tcheck(not _replace_slot(0,good+" ") and _slot_text(0)==good,"install rollback")
\tfail_install=false
\tcheck(not _replace_slot(0,bad) and _slot_text(0)==good,"reject missing coordinates")
\tvar chapter="user://envoy_ch_1_test.json"
\tvar target="user://envoy_ch_2_test.json"
\t_replace_slot(0,JSON.stringify({"S":{"snaps":["test"]},"map":"fixture","px":2,"py":4}))
\t_commit_save(chapter,good)
\tDirAccess.make_dir_absolute(target)
\tcheck(not _copy_slot(0,1) and not FileAccess.file_exists(_slot_path(1)),"failed chapter copy rolls back")
\tfor i in 2:
\t\tvar player := AudioStreamPlayer.new()
\t\tadd_child(player)
\t\tmus.append(player)
\t_music("fixture")
\tawait get_tree().create_timer(0.2).timeout
\tvol_music=0
\t_apply_volume()
\tawait get_tree().create_timer(2.2).timeout
\tprint("Music after fade (dB) ",mus[mus_i].volume_db)
\tcheck(mus[mus_i].volume_db<=-79,"mute survives crossfade")
\tprint("DONE failures=",failures)
\tget_tree().quit(1 if failures else 0)
"""


def main():
    source = (Path(__file__).resolve().parents[1] / "game-SPOILERS/main.gd").read_text()
    for geometry in ("Rect2(70, 62 + i * 98, 500, 88)", "Rect2(190 + i * 140, 240, 120, 30)"):
        if geometry not in source:
            raise ValueError("Recheck the save and confirmation hit rectangles")
    methods = []
    for name in METHODS:
        match = re.search(rf"^func {name}\(.*(?:\n(?:\t.*|(?=\n)))*", source, re.M)
        if not match:
            raise ValueError(f"Update fixture for {name}")
        methods.append(match.group())
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        (root / "project.godot").write_text(
            '[application]\nconfig/name="EnvoyFixture"\nrun/main_scene="res://probe.tscn"\n'
        )
        (root / "probe.tscn").write_text(
            '[gd_scene load_steps=2 format=3]\n'
            '[ext_resource path="res://probe.gd" type="Script" id="1"]\n'
            '[node name="Probe" type="Node"]\nscript = ExtResource("1")\n'
        )
        (root / "probe.gd").write_text(FIXTURE + "\n\n".join(methods) + "\n")
        env = dict(os.environ, HOME=tmp, XDG_DATA_HOME=tmp, APPDATA=tmp)
        if not sys.platform.startswith("linux"):
            raise SystemExit("Use Linux for isolated user:// paths")
        result = subprocess.run(
            ["godot", "--headless", "--path", tmp], env=env, timeout=20,
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
        )
        print(result.stdout)
        return int(result.returncode != 0 or "DONE failures=0" not in result.stdout
                   or "SCRIPT ERROR" in result.stdout)


if __name__ == "__main__":
    raise SystemExit(main())
