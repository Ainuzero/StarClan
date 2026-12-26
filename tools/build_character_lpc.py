#!/usr/bin/env python3
"""build_character_lpc.py: susun sheet karakter StarClan (128x128, sel 16x32)
dari spritesheet Universal LPC (LPC).

Sumber (LPC):
  spritesheets/body/bodies/male/{idle,walk}.png        -> badan
  spritesheets/head/heads/human/male/{idle,walk}.png   -> kepala
  spritesheets/hair/idol/adult/{idle,walk}.png         -> rambut
  spritesheets/torso/armour/plate/male/{idle,walk}.png  -> armor

Urutan baris LPC: 0=up, 1=left, 2=down, 3=right.
Urutan baris StarClan (AssetLib.DIRECTIONS): 0=down, 1=up, 2=left, 3=right.

Sheet hasil: 8 kolom x 4 baris sel 16x32
  kolom 0-1 : idle (2 frame)
  kolom 2-5 : walk (4 frame)
  kolom 6-7 : interact (2 frame, memakai idle)

Warna kulit & rambut dimapping ke palet LPC (taupe = kulit Asia, black = rambut hitam).
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import png_io  # noqa: E402

LPC_ROOT = Path("/storage/emulated/0/Project/Sprite maker/Universal LPC/spritesheets")
CELL = 64          # ukuran sel LPC
FRAME_W = 16       # lebar frame hasil
FRAME_H = 32       # tinggi frame hasil
OUT_W = 128        # lebar sheet hasil (8 kolom)
OUT_H = 128        # tinggi sheet hasil (4 baris)

# Baris LPC -> baris StarClan
LPC_ROW_TO_STARCLAN = {2: 0, 0: 1, 1: 2, 3: 3}

# Pemetaan warna kulit (body + head): palet LPC "light" -> "taupe" (kulit Asia)
SKIN_MAP = {
    (0x27, 0x19, 0x20): (0x27, 0x19, 0x20),
    (0x99, 0x42, 0x3C): (0x50, 0x37, 0x34),
    (0xCC, 0x86, 0x65): (0x78, 0x59, 0x46),
    (0xE4, 0xA4, 0x7C): (0x93, 0x68, 0x49),
    (0xF9, 0xD5, 0xBA): (0xBA, 0x84, 0x54),
    (0xFA, 0xEC, 0xE7): (0xC7, 0x93, 0x5F),
}

# Pemetaan warna rambut: palet LPC "orange" -> "black"
HAIR_MAP = {
    (0x26, 0x0D, 0x14): (0x00, 0x00, 0x00),
    (0x6A, 0x11, 0x08): (0x08, 0x0A, 0x0A),
    (0xA4, 0x26, 0x00): (0x10, 0x14, 0x14),
    (0xBF, 0x40, 0x00): (0x1C, 0x22, 0x22),
    (0xE5, 0x56, 0x00): (0x31, 0x31, 0x3E),
    (0xFF, 0x8A, 0x00): (0x4A, 0x50, 0x57),
}

# Pemetaan warna armor: metal LPC -> baja ruang (biru-keabu)
ARMOUR_MAP = {
    (0x1D, 0x13, 0x1E): (0x1D, 0x13, 0x1E),
    (0x4D, 0x4A, 0x5D): (0x35, 0x45, 0x5C),
    (0x72, 0x6B, 0x7E): (0x53, 0x6B, 0x8A),
    (0x86, 0x7E, 0x7F): (0x7C, 0x93, 0xAB),
    (0xC4, 0xB5, 0x9F): (0xB4, 0xC6, 0xD6),
    (0xFF, 0xFF, 0xFF): (0xFF, 0xFF, 0xFF),
}


def load(path: Path):
    """Baca PNG LPC. Palet (RGB) dinormalkan jadi RGBA."""
    w, h, px = png_io.read_png(path)
    norm = []
    for p in px:
        if len(p) == 3:
            norm.append((p[0], p[1], p[2], 255))
        else:
            norm.append((p[0], p[1], p[2], p[3]))
    return w, h, norm


def recolor(pixel, mapping):
    r, g, b, a = pixel
    if a == 0:
        return pixel
    hit = mapping.get((r, g, b))
    if hit is None:
        return pixel
    return (hit[0], hit[1], hit[2], a)


def compose_frame(layers, row: int, col: int) -> list[list[tuple]]:
    """Tumpuk layer LPC (body, head, hair, armour) pada sel 64x64."""
    canvas = [[(0, 0, 0, 0)] * CELL for _ in range(CELL)]
    for path, mapping in layers:
        w, h, px = load(path)
        x0, y0 = col * CELL, row * CELL
        if x0 + CELL > w or y0 + CELL > h:
            continue
        for y in range(CELL):
            src_row = (y0 + y) * w
            for x in range(CELL):
                p = px[src_row + x0 + x]
                if p[3] > 0:
                    canvas[y][x] = recolor(p, mapping)
    return canvas


def bbox(canvas) -> tuple[int, int, int, int]:
    min_x, min_y, max_x, max_y = CELL, CELL, -1, -1
    for y in range(CELL):
        for x in range(CELL):
            if canvas[y][x][3] > 8:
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


def scale_canvas(canvas, w: int, h: int, factor: float) -> list[list[tuple]]:
    """Perkecil seragam (nearest) dari 64x64 sel ke w x h."""
    out = [[(0, 0, 0, 0)] * w for _ in range(h)]
    for y in range(h):
        sy = min(CELL - 1, int(y / factor))
        for x in range(w):
            sx = min(CELL - 1, int(x / factor))
            out[y][x] = canvas[sy][sx]
    return out


def fit_frame(canvas) -> list[list[tuple]]:
    """Potong area karakter, perkecil ke lebar FRAME_W, letakkan kaki di dasar frame."""
    bx, by, bw, bh = bbox(canvas)
    if bw == 0:
        return [[(0, 0, 0, 0)] * FRAME_W for _ in range(FRAME_H)]
    factor = FRAME_W / float(bw)
    scaled_h = max(1, min(FRAME_H, int(round(bh * factor))))
    frame = [[(0, 0, 0, 0)] * FRAME_W for _ in range(FRAME_H)]
    top = FRAME_H - scaled_h
    for y in range(scaled_h):
        sy = by + min(bh - 1, int(y / factor))
        for x in range(FRAME_W):
            sx = bx + min(bw - 1, int(x / factor))
            frame[top + y][x] = canvas[sy][sx]
    return frame


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default="assets/art/characters/ryu/ryu_sheet.png")
    ap.add_argument("--preview", default="")
    ap.add_argument("--hair", default="idol")
    ap.add_argument("--armour", default="plate")
    ap.add_argument("--preview-zoom", type=int, default=3)
    args = ap.parse_args()

    layers = [
        (LPC_ROOT / "body/bodies/male/idle.png", SKIN_MAP),
        (LPC_ROOT / "body/bodies/male/walk.png", SKIN_MAP),
        (LPC_ROOT / "head/heads/human/male/idle.png", SKIN_MAP),
        (LPC_ROOT / "head/heads/human/male/walk.png", SKIN_MAP),
        (LPC_ROOT / f"hair/{args.hair}/adult/idle.png", HAIR_MAP),
        (LPC_ROOT / f"hair/{args.hair}/adult/walk.png", HAIR_MAP),
        (LPC_ROOT / f"torso/armour/{args.armour}/male/idle.png", ARMOUR_MAP),
        (LPC_ROOT / f"torso/armour/{args.armour}/male/walk.png", ARMOUR_MAP),
    ]
    for p, _ in layers:
        if not p.exists():
            print(f"ERROR: aset LPC tidak ada: {p}")
            return 1

    idle_layers = [(layers[0][0], SKIN_MAP), (layers[2][0], SKIN_MAP),
                   (layers[4][0], HAIR_MAP), (layers[6][0], ARMOUR_MAP)]
    walk_layers = [(layers[1][0], SKIN_MAP), (layers[3][0], SKIN_MAP),
                   (layers[5][0], HAIR_MAP), (layers[7][0], ARMOUR_MAP)]

    sheet = [[(0, 0, 0, 0)] * OUT_W for _ in range(OUT_H)]
    for lpc_row, sc_row in LPC_ROW_TO_STARCLAN.items():
        # idle: kolom 0-1
        for i in range(2):
            frame = fit_frame(compose_frame(idle_layers, lpc_row, i))
            for y in range(FRAME_H):
                for x in range(FRAME_W):
                    sheet[sc_row * FRAME_H + y][i * FRAME_W + x] = frame[y][x]
        # walk: kolom 2-5 (ambil frame 0,2,4,6 dari siklus 9 frame LPC)
        for i, lpc_col in enumerate([0, 2, 4, 6]):
            frame = fit_frame(compose_frame(walk_layers, lpc_row, lpc_col))
            for y in range(FRAME_H):
                for x in range(FRAME_W):
                    sheet[sc_row * FRAME_H + y][(2 + i) * FRAME_W + x] = frame[y][x]
        # interact: kolom 6-7 (pakai idle)
        for i in range(2):
            frame = fit_frame(compose_frame(idle_layers, lpc_row, i))
            for y in range(FRAME_H):
                for x in range(FRAME_W):
                    sheet[sc_row * FRAME_H + y][(6 + i) * FRAME_W + x] = frame[y][x]

    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    flat = []
    for row in sheet:
        flat.extend(row)
    png_io.write_png(out, OUT_W, OUT_H, flat)
    print(f"OK: {out} ({OUT_W}x{OUT_H})")

    if args.preview:
        z = max(1, args.preview_zoom)
        pw, ph = OUT_W * z, OUT_H * z
        zoomed = []
        for Y in range(ph):
            for X in range(pw):
                zoomed.append(sheet[Y // z][X // z])
        png_io.write_png(Path(args.preview), pw, ph, zoomed)
        print(f"OK: preview {args.preview} ({pw}x{ph})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
