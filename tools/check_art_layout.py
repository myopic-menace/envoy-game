#!/usr/bin/env python3
"""Check Envoy art layout before a brief is handed back."""
import argparse
from pathlib import Path

from PIL import Image


def inspect(path, kind, cell_width=256, cell_height=256, baseline_tolerance=2):
    """Return (summary, errors). Measurements are in source-image pixels."""
    with Image.open(path) as im:
        w, h = im.size
        size = f"{w}x{h}"
        if kind == "scene":
            failures = []
            if w * 5 != h * 8:
                failures.append("scene must have an exact 16:10 aspect ratio")
            if w < 1280 or h < 800:
                failures.append("scene must be at least 1280x800")
            return size, failures

        want = (cell_width * 4, cell_height * 2)
        failures = []
        if im.format != "PNG":
            failures.append("walking sheet must be a PNG")
        if im.size != want:
            return size, failures + [f"expected {want[0]}x{want[1]} for a 4x2 grid"]
        if "A" not in im.getbands() and "transparency" not in im.info:
            return size, failures + ["walking sheet has no alpha transparency"]
        alpha = im.convert("RGBA").getchannel("A")
        if alpha.getextrema()[0] != 0:
            failures.append("walking sheet has no fully transparent pixels")
        solid = alpha.point([0] * 128 + [255] * 128)
        baselines = []
        for row in range(2):
            for col in range(4):
                x, y = col * cell_width, row * cell_height
                bounds = solid.crop((x, y, x + cell_width, y + cell_height)).getbbox()
                cell = f"row {row + 1}, column {col + 1}"
                if bounds is None:
                    failures.append(f"{cell}: no visible figure")
                    continue
                left, top, right, bottom = bounds
                baselines.append(bottom - 1)
                if left == 0 or top == 0 or right == cell_width or bottom == cell_height:
                    failures.append(f"{cell}: figure touches a cell edge")
        if baselines and max(baselines) - min(baselines) > baseline_tolerance:
            failures.append(
                f"foot baseline varies by {max(baselines) - min(baselines)} px "
                f"(allowed: {baseline_tolerance})"
            )
        if baselines:
            size += " | cell baselines: " + ", ".join(map(str, baselines))
        return size, failures


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kind", choices=("sheet", "scene"))
    parser.add_argument("paths", nargs="+", type=Path)
    parser.add_argument("--cell-width", type=int, default=256)
    parser.add_argument("--cell-height", type=int, default=256)
    parser.add_argument("--baseline-tolerance", type=int, default=2)
    args = parser.parse_args()
    if min(args.cell_width, args.cell_height) < 1 or args.baseline_tolerance < 0:
        parser.error("cell dimensions must be positive and tolerance cannot be negative")
    failed = False
    for path in args.paths:
        try:
            summary, errors = inspect(path, args.kind, args.cell_width, args.cell_height,
                                      args.baseline_tolerance)
        except OSError as exc:
            summary, errors = "", [str(exc)]
        failed |= bool(errors)
        print(f"{'FAIL' if errors else 'PASS'} {path}: {summary}")
        for error in errors:
            print(f"  {error}")
    return int(failed)


if __name__ == "__main__":
    raise SystemExit(main())
