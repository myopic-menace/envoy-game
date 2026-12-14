"""Run the 13 Envoy suites, each with a separate, disposable Linux profile."""
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

PROJECT = Path(__file__).resolve().parents[1] / "game-SPOILERS"
SCENES = ("test_134", "test_135", "test_135b", "test_136", "test_rv",
          "test_rv2", "test_wardrobe", "widths")
SCRIPTS = ("test_choice_paging", "test_map_touch", "test_map_exits",
           "test_pause_navigation", "test_player_edges")
GODOT = os.environ.get("GODOT", "godot")


def passed(name, status, output):
    if status or re.search(r"ERROR:|^FAIL\b|ObjectDB instances were leaked", output, re.M):
        return False
    if name in SCRIPTS:
        marker = r".*\b[1-9]\d* checks\b.*\bfailures=0"
    elif name == "widths":
        marker = "WIDTH DONE bad=0"
    elif name == "test_wardrobe":
        marker = "WARDROBE DONE fails=0"
    else:
        marker = "DONE fails=0"
    return re.search("^" + marker + "$", output, re.M) is not None


def main():
    if not sys.platform.startswith("linux"):
        raise SystemExit("Run on Linux for isolated user:// storage")
    failed = []
    for name in SCENES + SCRIPTS:
        with tempfile.TemporaryDirectory() as tmp:
            env = dict(os.environ, HOME=tmp, XDG_DATA_HOME=tmp, XDG_CONFIG_HOME=tmp,
                       XDG_CACHE_HOME=tmp, ENVOY_TEST="1", ENVOY_EDGE_ROOT=tmp, ENVOY_SIM="")
            args = (["--fixed-fps", "60", f"res://tests/{name}.tscn"] if name in SCENES
                    else ["--script", f"tests/{name}.gd"])
            try:
                result = subprocess.run(
                    [GODOT, "--headless", "--path", str(PROJECT), *args],
                    env=env, timeout=240, text=True, stdout=subprocess.PIPE,
                    stderr=subprocess.STDOUT,
                )
            except subprocess.TimeoutExpired:
                print("Timeout", name, flush=True)
                failed.append(name)
                continue
            if passed(name, result.returncode, result.stdout):
                print("Passed", name, flush=True)
            else:
                print("Failed", name, flush=True)
                if os.environ.get("GITHUB_ACTIONS") != "true":
                    print(result.stdout)
                failed.append(name)
    if failed:
        raise SystemExit("Failed suites: " + ", ".join(failed))


if __name__ == "__main__":
    main()
