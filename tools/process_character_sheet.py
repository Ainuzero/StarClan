#!/usr/bin/env python3
"""process_character_sheet.py: proses sprite sheet karakter (hapus latar magenta #FF00FF,
ubah grid 8x4 ke 128x128 frame 16x32 nearest, lalu snap ke palet starclan_50)."""

from __future__ import annotations

import argparse
import sys
from pathlib import Path
from typing import List, Optional, Sequence, Tuple

sys.path.insert(0, str(Path(__file__).resolve().parent))
import png_io  # noqa: E402
import stylize_pixelart as sty  # noqa: E402

RGBA = Tuple[int, int, int, int]


def strip_magenta(pixels: Sequence[RGBA], tolerance: int = 32) -> List[RGBA]:
    out: List[RGBA] = []
    for r, g, b, a in pixels:
        if a > 0 and r >= 255 - tolerance and g <= tolerance and b >= 255 - tolerance:
            out.append((0, 0, 0, 0))
        else:
            out.append((r, g, b, a))
    return out


def process_sheet(
    src: Path, dst: Path, cols: int = 8, rows: int = 4, make_normal: bool = True
) -> None:
    palette = png_io.load_palette(sty.DEFAULT_PALETTE)
    w, h, pixels = png_io.read_png(src)
    pixels = strip_magenta(pixels)
    cw, ch = max(1, w // cols), max(1, h // rows)
    out_w, out_h = cols * 16, rows * 32
    sheet = png_io.new_canvas(out_w, out_h)

    for row in range(rows):
        for col in range(cols):
            cell = png_io.new_canvas(cw, ch)
            for y in range(ch):
                for x in range(cw):
                    cell[y * cw + x] = png_io.get_px(pixels, w, h, col * cw + x, row * ch + y)
            frame = png_io.resize_nearest(cell, cw, ch, 16, 32)
            frame = sty.quantize_palette(16, 32, frame, palette, False)
            frame = sty.apply_selective_outline(16, 32, frame, palette)
            png_io.blit(sheet, out_w, out_h, frame, 16, 32, col * 16, row * 32)

    png_io.write_png(dst, out_w, out_h, sheet)
    if make_normal:
        n_path = dst.with_name(f"{dst.stem}_n.png")
        png_io.write_png(n_path, out_w, out_h, sty.generate_normal_map(out_w, out_h, sheet))


def main(argv: Optional[Sequence[str]] = None) -> int:
    parser = argparse.ArgumentParser(description="Proses sprite sheet karakter ke 128x128")
    parser.add_argument("input")
    parser.add_argument("output")
    parser.add_argument("--cols", type=int, default=8)
    parser.add_argument("--rows", type=int, default=4)
    parser.add_argument("--no-normal", action="store_true")
    args = parser.parse_args(argv)
    process_sheet(Path(args.input), Path(args.output), args.cols, args.rows, not args.no_normal)
    print(f"process_character_sheet: OK -> {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
