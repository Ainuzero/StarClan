#!/usr/bin/env python3
"""contact_sheet.py: buat grid before | after berlabel skala x3 nearest di build/contact_sheet.png.

Usage:
    python3 tools/contact_sheet.py BEFORE_PNG AFTER_PNG [BEFORE_PNG AFTER_PNG ...] [--out build/contact_sheet.png]
    python3 tools/contact_sheet.py INPUT_DIR --out build/contact_sheet.png
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path
from typing import Dict, List, Optional, Sequence, Tuple

sys.path.insert(0, str(Path(__file__).resolve().parent))
import png_io  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
RGBA = Tuple[int, int, int, int]

# Font bitmap 3x5 minimal (uppercase + digit + simbol dasar)
FONT_3X5: Dict[str, List[str]] = {
    "A": ["010", "101", "111", "101", "101"], "B": ["110", "101", "110", "101", "110"],
    "C": ["011", "100", "100", "100", "011"], "D": ["110", "101", "101", "101", "110"],
    "E": ["111", "100", "110", "100", "111"], "F": ["111", "100", "110", "100", "100"],
    "G": ["011", "100", "101", "101", "011"], "H": ["101", "101", "111", "101", "101"],
    "I": ["111", "010", "010", "010", "111"], "J": ["001", "001", "001", "101", "010"],
    "K": ["101", "101", "110", "101", "101"], "L": ["100", "100", "100", "100", "111"],
    "M": ["101", "111", "111", "101", "101"], "N": ["101", "111", "111", "111", "101"],
    "O": ["010", "101", "101", "101", "010"], "P": ["110", "101", "110", "100", "100"],
    "Q": ["010", "101", "101", "111", "011"], "R": ["110", "101", "110", "101", "101"],
    "S": ["011", "100", "010", "001", "110"], "T": ["111", "010", "010", "010", "010"],
    "U": ["101", "101", "101", "101", "111"], "V": ["101", "101", "101", "101", "010"],
    "W": ["101", "101", "111", "111", "101"], "X": ["101", "101", "010", "101", "101"],
    "Y": ["101", "101", "010", "010", "010"], "Z": ["111", "001", "010", "100", "111"],
    "0": ["111", "101", "101", "101", "111"], "1": ["010", "110", "010", "010", "111"],
    "2": ["111", "001", "111", "100", "111"], "3": ["111", "001", "111", "001", "111"],
    "4": ["101", "101", "111", "001", "001"], "5": ["111", "100", "111", "001", "111"],
    "6": ["111", "100", "111", "101", "111"], "7": ["111", "001", "010", "010", "010"],
    "8": ["111", "101", "111", "101", "111"], "9": ["111", "101", "111", "001", "111"],
    "_": ["000", "000", "000", "000", "111"], "-": ["000", "000", "111", "000", "000"],
    ".": ["000", "000", "000", "000", "010"], "|": ["010", "010", "010", "010", "010"],
    " ": ["000", "000", "000", "000", "000"],
}


def draw_text(
    canvas: List[RGBA], cw: int, ch: int, x: int, y: int, text: str, color: RGBA
) -> None:
    cx = x
    for ch_raw in text.upper():
        glyph = FONT_3X5.get(ch_raw, FONT_3X5[" "])
        for gy, row in enumerate(glyph):
            for gx, bit in enumerate(row):
                if bit == "1":
                    png_io.set_px(canvas, cw, ch, cx + gx, y + gy, color)
        cx += 4


def build_contact_sheet(
    pairs: Sequence[Tuple[str, Path, Path]], out_path: Path, scale: int = 3
) -> None:
    bg = png_io.hex_to_rgba("090614")
    panel = png_io.hex_to_rgba("151d36")
    text_col = png_io.hex_to_rgba("eef3fb")
    pad = 8
    header_h = 12
    row_items: List[Tuple[str, int, int, List[RGBA], int, int, List[RGBA]]] = []
    max_pair_w = 120
    total_h = pad

    for label, b_path, a_path in pairs:
        bw, bh, bpx = png_io.read_png(b_path)
        aw, ah, apx = png_io.read_png(a_path)
        bsw, bsh = bw * scale, bh * scale
        asw, ash = aw * scale, ah * scale
        row_items.append(
            (
                label,
                bsw,
                bsh,
                png_io.resize_nearest(bpx, bw, bh, bsw, bsh),
                asw,
                ash,
                png_io.resize_nearest(apx, aw, ah, asw, ash),
            )
        )
        max_pair_w = max(max_pair_w, bsw + asw + pad * 3)
        total_h += header_h + max(bsh, ash) + pad * 2

    total_w = max_pair_w + pad * 2
    canvas = png_io.new_canvas(total_w, total_h, bg)
    y = pad
    for label, bsw, bsh, bpx, asw, ash, apx in row_items:
        row_h = max(bsh, ash)
        png_io.fill_rect(canvas, total_w, total_h, pad, y, total_w - pad * 2, row_h + header_h + pad, panel)
        draw_text(canvas, total_w, total_h, pad + 4, y + 3, f"{label} | BEFORE - AFTER", text_col)
        iy = y + header_h + 2
        png_io.blit(canvas, total_w, total_h, bpx, bsw, bsh, pad + 4, iy)
        png_io.blit(canvas, total_w, total_h, apx, asw, ash, pad + 4 + bsw + pad, iy)
        y += header_h + row_h + pad * 2

    png_io.write_png(out_path, total_w, total_h, canvas)


def _pairs_from_inputs(inputs: Sequence[str]) -> List[Tuple[str, Path, Path]]:
    paths = [Path(p) for p in inputs]
    if len(paths) == 1 and paths[0].is_dir():
        pngs = sorted(p for p in paths[0].rglob("*.png") if not p.stem.endswith(("_n", "_e")))
        return [(p.stem, p, p) for p in pngs]
    pairs: List[Tuple[str, Path, Path]] = []
    for i in range(0, len(paths) - 1, 2):
        pairs.append((paths[i + 1].stem, paths[i], paths[i + 1]))
    return pairs


def main(argv: Optional[Sequence[str]] = None) -> int:
    parser = argparse.ArgumentParser(description="Buat contact sheet before/after x3 nearest")
    parser.add_argument("inputs", nargs="+", help="Pasangan BEFORE AFTER PNG atau direktori")
    parser.add_argument("--out", default=str(ROOT / "build" / "contact_sheet.png"))
    parser.add_argument("--scale", type=int, default=3)
    args = parser.parse_args(argv)

    pairs = _pairs_from_inputs(args.inputs)
    if not pairs:
        print("contact_sheet: tidak ada pasangan gambar", file=sys.stderr)
        return 1
    out = Path(args.out)
    build_contact_sheet(pairs, out, scale=args.scale)
    print(f"contact_sheet: OK ({len(pairs)} baris) -> {out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
