#!/usr/bin/env python3
"""Inspect a character-art drop and create a labelled contact sheet + manifest draft.

Usage:
  python tools/inspect_character_art.py path/to/art_drop --character soadgirl

This does not guess animation semantics from pixels. It inventories every PNG,
detects transparent bounds, and creates numbered visual sheets so the frames can
be grouped accurately without manually moving files into folders.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROLE_WORDS = {
    "head": "head", "face": "head", "legs": "legs", "feet": "legs",
    "body": "body", "torso": "body", "stairs": "stairs", "climb": "stairs",
    "ice": "ice_legs",
}
STATE_WORDS = {
    "idle": "idle", "stand": "idle", "fall": "falling", "falling": "falling",
    "jump": "jumping", "jumping": "jumping", "rise": "rising", "rising": "rising",
    "run": "running", "running": "running", "walk": "running",
}

def infer_tags(path: Path) -> tuple[str | None, str | None]:
    tokens = re.split(r"[^a-z0-9]+", path.stem.lower())
    role = next((ROLE_WORDS[t] for t in tokens if t in ROLE_WORDS), None)
    state = next((STATE_WORDS[t] for t in tokens if t in STATE_WORDS), None)
    return role, state

def image_info(path: Path, root: Path, index: int) -> dict:
    raw = path.read_bytes()
    with Image.open(path) as source:
        im = source.convert("RGBA")
        alpha = im.getchannel("A")
        bbox = alpha.getbbox()
        role, state = infer_tags(path)
        return {
            "index": index,
            "file": path.relative_to(root).as_posix(),
            "sha256": hashlib.sha256(raw).hexdigest(),
            "width": im.width,
            "height": im.height,
            "aspect": round(im.width / max(im.height, 1), 4),
            "alpha_bbox": list(bbox) if bbox else None,
            "role_guess": role,
            "state_guess": state,
            "frame": None,
            "pivot": None,
        }

def make_sheet(items: list[dict], root: Path, output: Path, page: int,
               per_page: int, columns: int, cell_w: int, cell_h: int) -> None:
    subset = items[page * per_page:(page + 1) * per_page]
    rows = (len(subset) + columns - 1) // columns
    sheet = Image.new("RGBA", (columns * cell_w, rows * cell_h), (42, 44, 50, 255))
    draw = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype("arial.ttf", 14)
    except OSError:
        font = ImageFont.load_default()

    for slot, item in enumerate(subset):
        x = (slot % columns) * cell_w
        y = (slot // columns) * cell_h
        draw.rectangle((x + 5, y + 5, x + cell_w - 5, y + cell_h - 5),
                       outline=(100, 104, 115, 255), width=1)
        path = root / item["file"]
        with Image.open(path) as src:
            sprite = src.convert("RGBA")
            sprite.thumbnail((cell_w - 24, cell_h - 52), Image.Resampling.LANCZOS)
        px = x + (cell_w - sprite.width) // 2
        py = y + 8 + (cell_h - 52 - sprite.height) // 2
        sheet.alpha_composite(sprite, (px, py))
        label = f'#{item["index"]:03d}  {item["width"]}x{item["height"]}'
        draw.text((x + 10, y + cell_h - 38), label, fill="white", font=font)
        draw.text((x + 10, y + cell_h - 21), item["file"][:34],
                  fill=(190, 196, 208, 255), font=font)
    sheet.convert("RGB").save(output, quality=92)

def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="Folder containing exported PNG pieces")
    parser.add_argument("--character", required=True,
                        help="Stable id, e.g. soadgirl or oozeboy")
    parser.add_argument("--output", type=Path, default=None,
                        help="Output folder (default: source/_inspection)")
    parser.add_argument("--columns", type=int, default=5)
    parser.add_argument("--per-page", type=int, default=30)
    args = parser.parse_args()

    root = args.source.resolve()
    if not root.is_dir():
        parser.error(f"not a directory: {root}")
    output = (args.output or root / "_inspection").resolve()
    output.mkdir(parents=True, exist_ok=True)

    files = sorted(p for p in root.rglob("*")
                   if p.is_file() and p.suffix.lower() == ".png"
                   and output not in p.parents)
    if not files:
        parser.error(f"no PNG files found under {root}")

    items = []
    for number, path in enumerate(files, 1):
        try:
            items.append(image_info(path, root, number))
        except Exception as exc:
            print(f"SKIP {path}: {exc}")

    if not items:
        parser.error("no readable PNG images found")

    manifest = {
        "schema": 1,
        "character": args.character,
        "source_root": str(root),
        "notes": "Review contact sheets, then assign role/state/frame and pivot. "
                 "Paths are relative to source_root.",
        "parts": items,
    }
    (output / "manifest.draft.json").write_text(
        json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
    )

    pages = (len(items) + args.per_page - 1) // args.per_page
    for page in range(pages):
        target = output / f"contact_sheet_{page + 1:02d}.jpg"
        make_sheet(items, root, target, page, args.per_page, args.columns, 190, 190)
        print(f"Wrote {target}")

    print(f"Indexed {len(items)} PNG files.")
    print(f"Manifest draft: {output / 'manifest.draft.json'}")
    print("Role/state guesses come from filenames only; blank guesses need visual review.")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
