#!/usr/bin/env python3
"""Side-by-side and 50% overlay of a Godot render against the approved screen
reference (MOCKUP-002d). A review aid only: the mockup is a reference, not an
asset, and is read from docs/ here, never copied into godot_v2/.

usage: compare_look.py RENDER.png OUT_DIR
"""
import sys
from pathlib import Path
from PIL import Image

REF = Path(__file__).resolve().parents[2] / "docs/art-production/reference/2026-12-09_encounter_mockup_redo_fixed.webp"


def main() -> int:
    render = Image.open(sys.argv[1]).convert("RGB")
    out = Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    ref = Image.open(REF).convert("RGB").resize(render.size, Image.LANCZOS)
    w, h = render.size
    side = Image.new("RGB", (w * 2, h))
    side.paste(ref, (0, 0))
    side.paste(render, (w, 0))
    side.resize((w, h // 2), Image.LANCZOS).save(out / "v2_side_by_side.png")
    Image.blend(ref, render, 0.5).save(out / "v2_overlay_50.png")
    print("wrote", out / "v2_side_by_side.png", out / "v2_overlay_50.png")
    return 0


if __name__ == "__main__":
    sys.exit(main())
