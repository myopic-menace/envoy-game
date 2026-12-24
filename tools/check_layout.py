"""Look for words that are off the screen, cut short, on top of each other, or too close to an edge.

Makes a throwaway copy of the game in which all drawing goes through tests/ink.gd,
then walks every screen in it (tests/layout_walk.gd). Nothing in the real game changes.

  python3 tools/check_layout.py            every screen, normal and large text
  python3 tools/check_layout.py --keep DIR leave the copy in DIR, to run something else in it
"""
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

PROJECT = Path(__file__).resolve().parents[1] / "game-SPOILERS"
GODOT = os.environ.get("GODOT", "godot")
CALLS = {"draw_string": "put", "draw_multiline_string": "many", "draw_style_box": "box",
         "draw_rect": "rect", "draw_set_transform": "turn", "draw_set_transform_matrix": "turn_by"}
CALL = re.compile(r"(?<![\w.])((?:\w+\.)*\w+)\.(" + "|".join(sorted(CALLS, key=len, reverse=True)) + r")\(")
PARTS = ("0", "1", "2", "3")


def copy_to(folder):
    def link(src, dst):
        try:
            os.link(src, dst)
        except OSError:
            shutil.copy2(src, dst)
    shutil.copytree(PROJECT, folder, copy_function=link, dirs_exist_ok=True)
    for f in folder.glob("*.gd"):
        text = f.read_text()
        new = CALL.sub(lambda m: f"Ink.{CALLS[m[2]]}({m[1]}, ", text)
        if new != text:
            f.unlink()  # it may be the same file as the real one
            f.write_text(new)
    ink = folder / "tests" / "ink.gd"
    text = ink.read_text()
    ink.unlink()
    ink.write_text("class_name Ink\n" + text)
    subprocess.run([GODOT, "--headless", "--path", str(folder), "--import"],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=600, check=False)


def walk(folder):
    runs = []
    for part in PARTS:
        home = tempfile.mkdtemp()
        env = dict(os.environ, HOME=home, XDG_DATA_HOME=home, XDG_CONFIG_HOME=home, XDG_CACHE_HOME=home,
                   ENVOY_TEST="1", ENVOY_PART=part, ENVOY_PARTS=str(len(PARTS)))
        runs.append((home, subprocess.Popen(
            [GODOT, "--headless", "--fixed-fps", "60", "--path", str(folder), "res://tests/layout_walk.tscn"],
            env=env, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)))
    bad = False
    for home, run in runs:
        try:
            out = run.communicate(timeout=600)[0]
        except subprocess.TimeoutExpired:
            run.kill()
            out = run.communicate()[0] + "\nTimeout"
        shutil.rmtree(home, ignore_errors=True)
        lines = [x for x in out.splitlines() if re.match(r"LAYOUT|FAIL|SCRIPT ERROR|ERROR|Timeout|WALK", x)]
        print("\n".join(lines), flush=True)
        bad |= not any(x.startswith("WALK DONE") for x in lines) or any(not x.startswith("WALK") for x in lines)
    return bad


def main():
    if len(sys.argv) == 3 and sys.argv[1] == "--keep":
        copy_to(Path(sys.argv[2]))
        return
    with tempfile.TemporaryDirectory() as tmp:
        folder = Path(tmp) / "game-SPOILERS"
        copy_to(folder)
        if walk(folder):
            raise SystemExit("Layout: something needs a look")
    print("Layout: all clear")


if __name__ == "__main__":
    main()
