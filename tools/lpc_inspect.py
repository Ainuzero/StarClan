#!/usr/bin/env python3
"""Alat bantu: baca sel (cell) dari spritesheet Universal LPC, perbesar (nearest),
dan tulis PNG untuk inspeksi visual. Dipakai saat menyiapkan sheet karakter.

Cell LPC = 64x64 px. idle.png = 2 kolom x 4 baris (down/up/left/right),
walk.png = 36 kolom x 4 baris.
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import png_io  # noqa: E402

CELL = 64


def crop_cell(src: Path, col: int, row: int, cell: int = CELL) -> tuple[int, int, list]:
    w, h, pixels = png_io.read_png(src)
    x0 = col * cell
    y0 = row * cell
    if x0 + cell > w or y0 + cell > h:
        raise ValueError(f"sel ({col},{row}) di luar {w}x{h}")
    out = []
    for y in range(y0, y0 + cell):
        for x in range(x0, x0 + cell):
            out.append(pixels[y * w + x])
    return cell, cell, out


def scale(src: tuple[int, int, list], factor: int) -> tuple[int, int, list]:
    w, h, pixels = src
    out = []
    for y in range(h * factor):
        row = []
        for x in range(w * factor):
            row.append(pixels[(y // factor) * w + (x // factor)])
        out.extend(row)
    return w * factor, h * factor, out


def bounding_box(pixels: list, w: int, h: int) -> tuple[int, int, int, int]:
    min_x, min_y, max_x, max_y = w, h, -1, -1
    for y in range(h):
        for x in range(w):
            r, g, b, a = pixels[y * w + x]
            if a > 8:
                if x < min_x:
                    min_x = x
                if x > max_x:
                    max_x = x
                if y < min_y:
                    min_y = y
                if y > max_y:
                    max_y = y
    if max_x < 0:
        return 0, 0, 0, 0
    return min_x, min_y, max_x - min_x + 1, max_y - min_y + 1


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("src")
    ap.add_argument("--col", type=int, default=0)
    ap.add_argument("--row", type=int, default=0)
    ap.add_argument("--cell", type=int, default=CELL)
    ap.add_argument("--zoom", type=int, default=3)
    ap.add_argument("--out", default="")
    ap.add_argument("--bbox", action="store_true")
    args = ap.parse_args()

    src = Path(args.src)
    w, h, pixels = png_io.read_png(src)
    print(f"{src.name}: {w}x{h}  grid {w // args.cell}x{h // args.cell} sel {args.cell}px")
    cw, ch, cell_px = crop_cell(src, args.col, args.row, args.cell)
    bb = bounding_box(cell_px, cw, ch)
    print(f"  sel({args.col},{args.row}) isi karakter: x={bb[0]} y={bb[1]} w={bb[2]} h={bb[3]}")
    zw, zh, zoomed = scale((cw, ch, cell_px), args.zoom)
    out = Path(args.out) if args.out else Path("build") / f"lpc_{src.stem}_{args.col}_{args.row}.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    png_io.write_png(out, zw, zh, zoomed)
    print(f"  ditulis: {out} ({zw}x{zh})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
