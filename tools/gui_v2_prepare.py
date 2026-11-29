"""Trim, downscale and measure 9-slice insets for the GUI v2 kit.

Reads assets/gui/v2/raw/*.png, writes assets/gui/v2/ready/<name>.png (max side 1024, the Roblox image limit)
and assets/gui/v2/ready/slices.json: {name: {w, h, slice: [left, top, right, bottom]}} in ready-image pixels.
Rect for Roblox SliceCenter = Rect.new(left, top, w - right, h - bottom).

Inset = how far from each edge the frame reaches before the plain center fill starts, measured along the
center lines and the diagonals (corner knots reach further in), plus a small margin.
"""

import json
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent / "assets" / "gui" / "v2"
EXTRA_FIXED = {"hud_xp_track": [60, 40, 60, 40], "hud_quest_header": [130, 55, 50, 55]}  # fully rounded bar: only the end caps stretch-proof
FIT = {"close_x", "slider_knob", "hud_round", "hud_round_active", "hud_badge_dot"}  # drawn whole (ScaleType Fit), no slice
MARGIN = 4
TOL = 28
# Pieces whose decoration sits past the measured border (it would stretch across the centre), checked in Studio:
EXTRA = {
    "shell_panel": (0, 16, 0, 0),  # header band's lower bamboo pole sits on the measured line; keep it in the top row
    "item_cell": (75, 75, 75, 75),  # corner knots sit inside the white rim
    "detail_pane": (0, 40, 0, 0),  # the leaf at the top-right corner hangs below the top border
}


def near(a, b):
    return a[3] > 200 and all(abs(a[i] - b[i]) <= TOL for i in range(3))


def run_to_fill(im, fill, start, step, n):
    """Steps from start until 6 pixels in a row match the fill; returns steps taken."""
    x, y = start
    streak = 0
    for i in range(n):
        if near(im.getpixel((x, y)), fill):
            streak += 1
            if streak == 6:
                return i - 5
        else:
            streak = 0
        x += step[0]
        y += step[1]
    return n // 4


def insets(im):
    w, h = im.size
    fill = im.getpixel((w // 2, h // 2))
    left = run_to_fill(im, fill, (0, h // 2), (1, 0), w // 2)
    right = run_to_fill(im, fill, (w - 1, h // 2), (-1, 0), w // 2)
    top = run_to_fill(im, fill, (w // 2, 0), (0, 1), h // 2)
    bottom = run_to_fill(im, fill, (w // 2, h - 1), (0, -1), h // 2)
    d = min(w, h) // 2
    corners = [
        run_to_fill(im, fill, (0, 0), (1, 1), d),
        run_to_fill(im, fill, (w - 1, 0), (-1, 1), d),
        run_to_fill(im, fill, (0, h - 1), (1, -1), d),
        run_to_fill(im, fill, (w - 1, h - 1), (-1, -1), d),
    ]
    c = max(corners)
    left, right = max(left, c), max(right, c)
    top, bottom = max(top, c), max(bottom, c)
    return [left + MARGIN, top + MARGIN, right + MARGIN, bottom + MARGIN]


def main():
    out = ROOT / "ready"
    out.mkdir(exist_ok=True)
    result = {}
    for f in sorted((ROOT / "raw").glob("*.png")):
        im = Image.open(f).convert("RGBA")
        im = im.crop(im.getbbox())
        scale = min(1.0, 1024 / max(im.size))
        if scale < 1:
            im = im.resize((round(im.width * scale), round(im.height * scale)), Image.LANCZOS)
        im.save(out / f.name, optimize=True)
        entry = {"w": im.width, "h": im.height}
        if f.stem not in FIT:
            s = [a + b for a, b in zip(insets(im), EXTRA.get(f.stem, (0, 0, 0, 0)))]
            # self-check: the center must keep at least 2 px each way, or the slice is wrong
            assert s[0] + s[2] < im.width - 2 and s[1] + s[3] < im.height - 2, (f.stem, s, im.size)
            entry["slice"] = EXTRA_FIXED.get(f.stem, s)
        result[f.stem] = entry
        print(f.stem, entry)
    (out / "slices.json").write_text(json.dumps(result, indent=1))


if __name__ == "__main__":
    main()
