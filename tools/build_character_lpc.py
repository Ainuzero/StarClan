#!/usr/bin/env python3
"""build_character_lpc.py: susun sheet karakter StarClan (768x256, sel 64x64)
dari spritesheet Universal LPC (LPC).

Sumber (LPC, sel 64x64):
  cape/solid/bg                                   -> jubah (latar belakang)
  body/bodies/male                                -> badan (kulit)
  head/heads/human/male                           -> kepala (kulit + mata)
  hair/idol/adult                                 -> rambut idol (CC0)
  torso/clothes/longsleeve/longsleeve/male        -> baju lengan panjang
  legs/pants/male                                 -> celana
  legs/armour/plate/male                          -> armor lutut
  feet/boots/basic/male                           -> sepatu

Urutan baris LPC : 0=up, 1=left, 2=down, 3=right
Urutan baris StarClan (AssetLib.DIRECTIONS): 0=down, 1=up, 2=left, 3=right

Sheet hasil: 12 kolom x 4 baris sel 64x64, sesuai AssetLib.
  kolom 0-1   : idle (2 frame)
  kolom 2-9   : walk (4 frame LPC diulang dua kali agar 8 slot runtime terisi)
  kolom 10-11 : interact (2 frame, memakai idle)

Warna tiap layer dimapping ke palet sendiri agar gaya tetap konsisten.
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import png_io  # noqa: E402

LPC_ROOT = Path(__import__("os").environ.get("LPC_ROOT", ".cache/universal-lpc/spritesheets"))
CELL = 64          # ukuran sel LPC
FRAME_W = 64       # lebar frame hasil; pertahankan grid LPC asli
FRAME_H = 64       # tinggi frame hasil
OUT_W = 768        # 12 kolom x 64 px, sesuai AssetLib
OUT_H = 256        # 4 arah x 64 px

# Baris LPC -> baris StarClan
LPC_ROW_TO_STARCLAN = {2: 0, 0: 1, 1: 2, 3: 3}

# --- palet dasar LPC yang dipakai file di repo ini (dipakai sebagai sumber mapping) ---
BASE = {
    (0x1D, 0x13, 0x1E): (0x1D, 0x13, 0x1E),
    (0x28, 0x18, 0x20): (0x28, 0x18, 0x20),
    (0x4D, 0x4A, 0x5D): (0x4D, 0x4A, 0x5D),
    (0x72, 0x6B, 0x7E): (0x72, 0x6B, 0x7E),
    (0x86, 0x7E, 0x7F): (0x86, 0x7E, 0x7F),
    (0x95, 0x80, 0x80): (0x95, 0x80, 0x80),
    (0xC4, 0xB5, 0x9F): (0xC4, 0xB5, 0x9F),
    (0xE5, 0xE6, 0xC7): (0xE5, 0xE6, 0xC7),
    (0xFF, 0xFF, 0xFF): (0xFF, 0xFF, 0xFF),
}

# --- kulit: palet LPC "light" -> "taupe" (kulit orang Asia) ---
SKIN_SOURCE = {
    (0x27, 0x19, 0x20): (0x27, 0x19, 0x20),
    (0x99, 0x42, 0x3C): (0x99, 0x42, 0x3C),
    (0xCC, 0x86, 0x65): (0xCC, 0x86, 0x65),
    (0xE4, 0xA4, 0x7C): (0xE4, 0xA4, 0x7C),
    (0xF9, 0xD5, 0xBA): (0xF9, 0xD5, 0xBA),
    (0xFA, 0xEC, 0xE7): (0xFA, 0xEC, 0xE7),
}
SKIN_MAP = {
    (0x27, 0x19, 0x20): (0x27, 0x19, 0x20),
    (0x99, 0x42, 0x3C): (0x50, 0x37, 0x34),
    (0xCC, 0x86, 0x65): (0x78, 0x59, 0x46),
    (0xE4, 0xA4, 0x7C): (0x93, 0x68, 0x49),
    (0xF9, 0xD5, 0xBA): (0xBA, 0x84, 0x54),
    (0xFA, 0xEC, 0xE7): (0xC7, 0x93, 0x5F),
}

# --- rambut: palet LPC "orange" -> "black" ---
HAIR_MAP = {
    (0x26, 0x0D, 0x14): (0x00, 0x00, 0x00),
    (0x6A, 0x11, 0x08): (0x08, 0x0A, 0x0A),
    (0xA4, 0x26, 0x00): (0x10, 0x14, 0x14),
    (0xBF, 0x40, 0x00): (0x1C, 0x22, 0x22),
    (0xE5, 0x56, 0x00): (0x31, 0x31, 0x3E),
    (0xFF, 0x8A, 0x00): (0x4A, 0x50, 0x57),
}

# --- hitam (baju & celana) ---
# Palet "steel" LPC memakai warna TERANG sebagai kain dasar dan paling gelap
# sebagai outline. Maka warna paling terang dipetakan ke dasar gelap, dan
# urutan terang->gelap tetap terjaga.
BLACK_TONE = {
    (0x1D, 0x13, 0x1E): (0x08, 0x07, 0x0B),
    (0x28, 0x18, 0x20): (0x0E, 0x0C, 0x12),
    (0x4D, 0x4A, 0x5D): (0x14, 0x12, 0x1A),
    (0x72, 0x6B, 0x7E): (0x1A, 0x18, 0x20),
    (0x86, 0x7E, 0x7F): (0x1E, 0x1C, 0x25),
    (0x95, 0x80, 0x80): (0x24, 0x22, 0x2C),
    (0xC4, 0xB5, 0x9F): (0x2B, 0x29, 0x34),
    (0xE5, 0xE6, 0xC7): (0x33, 0x30, 0x3C),
    (0xFF, 0xFF, 0xFF): (0x55, 0x50, 0x5F),
}

# --- perak (armor lutut & sepatu) ---
SILVER_TONE = {
    (0x1D, 0x13, 0x1E): (0x17, 0x1C, 0x26),
    (0x28, 0x18, 0x20): (0x26, 0x2E, 0x3C),
    (0x4D, 0x4A, 0x5D): (0x44, 0x54, 0x6A),
    (0x72, 0x6B, 0x7E): (0x5E, 0x72, 0x88),
    (0x86, 0x7E, 0x7F): (0x7A, 0x8C, 0x9E),
    (0x95, 0x80, 0x80): (0x92, 0xA2, 0xB4),
    (0xC4, 0xB5, 0x9F): (0xB4, 0xC2, 0xD0),
    (0xE5, 0xE6, 0xC7): (0xDC, 0xE6, 0xF0),
    (0xFF, 0xFF, 0xFF): (0xFF, 0xFF, 0xFF),
}

# --- merah gelap (jubah) ---
DARK_RED_TONE = {
    (0x1D, 0x13, 0x1E): (0x1C, 0x09, 0x0A),
    (0x28, 0x18, 0x20): (0x2A, 0x0F, 0x10),
    (0x4D, 0x4A, 0x5D): (0x45, 0x16, 0x15),
    (0x72, 0x6B, 0x7E): (0x5E, 0x1F, 0x1C),
    (0x86, 0x7E, 0x7F): (0x7A, 0x2A, 0x23),
    (0x95, 0x80, 0x80): (0x8E, 0x33, 0x2A),
    (0xC4, 0xB5, 0x9F): (0xA8, 0x45, 0x39),
    (0xE5, 0xE6, 0xC7): (0xC2, 0x5A, 0x4C),
    (0xFF, 0xFF, 0xFF): (0xE0, 0x8A, 0x76),
}

# Definisi layer (urutan bawah -> atas)
LAYERS = [
    ("cape", "cape/solid/bg", DARK_RED_TONE),
    ("body", "body/bodies/male", SKIN_MAP),
    ("head", "head/heads/human/male", SKIN_MAP),
    ("hair", "hair/idol/adult", HAIR_MAP),
    ("torso", "torso/clothes/longsleeve/longsleeve/male", BLACK_TONE),
    ("legs", "legs/pants/male", BLACK_TONE),
    ("legarmour", "legs/armour/plate/male", SILVER_TONE),
    ("feet", "feet/boots/basic/male", SILVER_TONE),
]


def load(path: Path):
    """Baca PNG LPC. Palet (RGB) dinormalkan jadi RGBA."""
    w, h, px = png_io.read_png(path)
    min_columns = 8 if path.stem == "walk" else 2
    if w < min_columns * CELL or h < 4 * CELL:
        raise ValueError(
            f"Grid LPC tidak kompatibel pada {path}: {w}x{h}; "
            f"minimal {min_columns} kolom x 4 arah, sel 64x64"
        )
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
    """Tumpuk layer LPC pada sel 64x64 (urutan = urutan LAYERS)."""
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


def fit_frame(canvas) -> list[list[tuple]]:
    """Pertahankan frame LPC 64x64 tanpa crop/resize agar selaras dengan runtime."""
    return [row[:] for row in canvas]


def build_layers(anim: str, lpc_root: Path, selected_layers: list[tuple[str, str, dict]]) -> list:
    out = []
    for name, rel, mapping in selected_layers:
        p = lpc_root / rel / f"{anim}.png"
        if not p.exists():
            print(f"ERROR: aset LPC tidak ada: {p}")
            raise SystemExit(1)
        out.append((p, mapping))
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default="assets/art/characters/ryu/ryu_sheet.png")
    ap.add_argument("--preview", default="")
    ap.add_argument("--preview-zoom", type=int, default=5)
    ap.add_argument("--lpc-root", type=Path, default=LPC_ROOT, help="Folder Universal LPC/spritesheets")
    ap.add_argument("--hair", default="hair/idol/adult", help="Folder relatif untuk rambut")
    ap.add_argument("--torso", default="torso/clothes/longsleeve/longsleeve/male", help="Folder relatif pakaian atas")
    ap.add_argument("--legs", default="legs/pants/male", help="Folder relatif celana")
    ap.add_argument("--armor", default="legs/armour/plate/male", help="Folder relatif armor kaki")
    ap.add_argument("--boots", default="feet/boots/basic/male", help="Folder relatif sepatu")
    ap.add_argument("--cape", default="cape/solid/bg", help="Folder relatif jubah; gunakan --no-cape bila tidak dipakai")
    ap.add_argument("--no-cape", action="store_true")
    args = ap.parse_args()

    selected_layers = [
        ("body", "body/bodies/male", SKIN_MAP),
        ("head", "head/heads/human/male", SKIN_MAP),
        ("hair", args.hair, HAIR_MAP),
        ("torso", args.torso, BLACK_TONE),
        ("legs", args.legs, BLACK_TONE),
        ("legarmour", args.armor, SILVER_TONE),
        ("feet", args.boots, SILVER_TONE),
    ]
    if not args.no_cape:
        selected_layers.insert(0, ("cape", args.cape, DARK_RED_TONE))

    idle_layers = build_layers("idle", args.lpc_root, selected_layers)
    walk_layers = build_layers("walk", args.lpc_root, selected_layers)

    sheet = [[(0, 0, 0, 0)] * OUT_W for _ in range(OUT_H)]
    for lpc_row, sc_row in LPC_ROW_TO_STARCLAN.items():
        for i in range(2):  # idle -> kolom 0-1
            frame = fit_frame(compose_frame(idle_layers, lpc_row, i))
            for y in range(FRAME_H):
                for x in range(FRAME_W):
                    sheet[sc_row * FRAME_H + y][i * FRAME_W + x] = frame[y][x]
        walk_source_cols = [0, 2, 4, 6]
        for i in range(8):  # 8 slot runtime; ulang siklus 4 frame LPC dua kali
            lpc_col = walk_source_cols[i % len(walk_source_cols)]
            frame = fit_frame(compose_frame(walk_layers, lpc_row, lpc_col))
            out_col = 2 + i
            for y in range(FRAME_H):
                for x in range(FRAME_W):
                    sheet[sc_row * FRAME_H + y][out_col * FRAME_W + x] = frame[y][x]
        for i in range(2):  # interact -> kolom 10-11 (pakai idle)
            frame = fit_frame(compose_frame(idle_layers, lpc_row, i))
            for y in range(FRAME_H):
                for x in range(FRAME_W):
                    sheet[sc_row * FRAME_H + y][(10 + i) * FRAME_W + x] = frame[y][x]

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
