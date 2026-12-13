"""Run the Godot player regression suite with disposable Linux save data."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile


def main():
    if not sys.platform.startswith("linux"):
        raise SystemExit("Run on Linux for isolated user:// storage")
    project = Path(__file__).resolve().parents[1] / "game-SPOILERS"
    with tempfile.TemporaryDirectory() as tmp:
        env = dict(os.environ, HOME=tmp, XDG_DATA_HOME=tmp, ENVOY_TEST="1",
                   ENVOY_EDGE_ROOT=tmp, ENVOY_SIM="")
        result = subprocess.run(
            ["godot", "--headless", "--path", str(project),
             "--script", "tests/test_player_edges.gd"],
            env=env, timeout=60, stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT, text=True,
        )
        print(result.stdout)
        return int(result.returncode != 0 or "DONE failures=0" not in result.stdout
                   or "ERROR:" in result.stdout)


if __name__ == "__main__":
    raise SystemExit(main())
