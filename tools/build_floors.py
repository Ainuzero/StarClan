#!/usr/bin/env python3
"""Susun lantai seluruh kapal dari assets_raw/user/floors.jpg.

Output: assets/art/ships/apollo/floor_map.png, seukuran peta (1 sel = 32 px),
transparan di luar sel lantai. ShipArt menggambarnya per sel.
"""
import json
from pathlib import Path

from PIL import Image, ImageOps

ROOT = Path(__file__).resolve().parent.parent
SHEET = ROOT / "assets_raw" / "user" / "floors.jpg"
WORLD = ROOT / "data" / "ship_world.json"
OUT = ROOT / "assets" / "art" / "ships" / "apollo" / "floor_map.png"
T = 32
# posisi ubin pada sheet lebar 2576 px
COLUMNS = ((85, 269, 453, 637), (930, 1113, 1296, 1479), (1772, 1956, 2140, 2323))
ROWS = ((259, 429), (667, 837), (1075, 1245))
# nama kelompok -> (kolom kelompok, baris kelompok)
GROUPS = {
    "lorong": (0, 0), "kokpit": (0, 1), "mesin": (0, 2),
    "kamar": (1, 0), "mandi": (1, 1), "santai": (1, 2),
    "pantry": (2, 0), "gudang": (2, 1), "rapat": (2, 2),
}

_sheet: Image.Image | None = None


def tile(group: str, row: int, col: int, size: int = T) -> Image.Image:
    """Ubin ke-(row, col) sebuah kelompok, dihitung dari 1 seperti label sheet."""
    global _sheet
    if _sheet is None:
        _sheet = Image.open(SHEET).convert("RGBA")
        if _sheet.width != 2576:
            _sheet = _sheet.resize((2576, round(_sheet.height * 2576 / _sheet.width)), Image.LANCZOS)
    gx, gy = GROUPS[group]
    x, y = COLUMNS[gx][col - 1], ROWS[gy][row - 1]
    return _sheet.crop((x + 3, y + 3, x + 165, y + 153)).resize((size, size), Image.LANCZOS)


def nine_slice(corner: Image.Image) -> dict[tuple[int, int], Image.Image]:
    """Dari ubin sudut kiri-atas buat 9 ubin (sudut, tepi, tengah)."""
    h = T // 2
    top = corner.crop((h, 0, T, T)).resize((T, T), Image.NEAREST)
    left = corner.crop((0, h, T, T)).resize((T, T), Image.NEAREST)
    mid = corner.crop((h, h, T, T)).resize((T, T), Image.NEAREST)
    return {
        (-1, -1): corner, (0, -1): top, (1, -1): ImageOps.mirror(corner),
        (-1, 0): left, (0, 0): mid, (1, 0): ImageOps.mirror(left),
        (-1, 1): ImageOps.flip(corner), (0, 1): ImageOps.flip(top),
        (1, 1): ImageOps.flip(ImageOps.mirror(corner)),
    }


def side(i: int, length: int) -> int:
    return -1 if i == 0 else (1 if i == length - 1 else 0)


def room_tile(room: str, x: int, y: int, w: int, h: int) -> Image.Image:
    """Ubin untuk sel interior (x, y) pada ruangan berukuran w x h."""
    key = (side(x, w), side(y, h))
    if room == "kokpit":
        if x >= w - 3 and y in (1, h - 2):
            return tile("kokpit", 1, 2)          # lampu cyan di area pilot
        if y == h // 2 and x < w - 3:
            return tile("kokpit", 2, 1)          # jalur cahaya menuju kemudi
        return tile("kokpit", 2, 2) if (x + y) % 2 else tile("kokpit", 1, 1)
    if room == "ruang_mesin":
        if y in (1, h - 2):
            return tile("mesin", 1, 2) if x % 3 else tile("mesin", 1, 4)
        if (x, y) in ((1, 0), (w - 2, h - 1)):
            return tile("mesin", 2, 4)           # pipa
        if (x + y) % 5 == 0:
            return tile("mesin", 1, 3)           # kisi pembuangan
        return tile("mesin", 2, 1) if (x + y) % 2 else tile("mesin", 1, 1)
    if room in ("kamar_ryu", "kamar_kru"):
        corner = tile("kamar", 1, 3)
        return nine_slice(corner)[key]
    if room.startswith("kamar_mandi"):
        if (x, y) == (0, 0):
            return tile("mandi", 1, 4)           # alas pancuran
        if (x, y) == (w // 2, h // 2):
            return tile("mandi", 1, 3)           # saluran air
        if (x, y) == (0, h - 1):
            return tile("mandi", 2, 1)
        return tile("mandi", 1, 2) if (x + y) % 2 else tile("mandi", 1, 1)
    if room == "ruang_tengah":
        if (x, y) in ((w // 2 - 1, h // 2), (w // 2, h // 2)):
            return tile("santai", 2, 2)          # medali tengah
        if y in (0, h - 1) or x in (0, w - 1):
            return tile("santai", 1, 3)
        return tile("santai", 1, 1)
    if room == "pentri":
        if y == 1 and 1 <= x <= w - 3:
            return tile("pantry", 1, 2)          # alas anti selip depan dapur
        if (x, y) == (w - 1, 1):
            return tile("pantry", 1, 3)
        if y >= 2:                               # area makan berbingkai kuning
            corner = ImageOps.mirror(tile("pantry", 1, 4))
            return nine_slice(corner)[(side(x, w), side(y - 2, h - 2))]
        return tile("pantry", 1, 1)
    if room == "storage":
        cx, cy = w // 2 - 1, h // 2 - 1
        if cx <= x <= cx + 1 and cy <= y <= cy + 1:
            return tile("gudang", 1, 4)          # zona muat
        if (x, y) in ((0, 1), (w - 1, 1)):
            return tile("gudang", 1, 3)
        if (x * 7 + y * 5) % 11 == 0:
            return tile("gudang", 2, 1)
        return tile("gudang", 1, 2) if (x + y) % 2 else tile("gudang", 1, 1)
    if room == "ruang_meeting":
        return nine_slice(tile("rapat", 1, 1))[key]
    return tile("lorong", 2, 1)


def corridor_tile(x: int, y: int) -> Image.Image:
    """Lorong 2 sel: satu ubin 64 px dibelah agar garis pemandu tepat di tengah."""
    col = 2 if x % 9 == 4 else (3 if x % 2 else 1)   # sesekali ubin berpipa
    big = tile("lorong", 1, col, 64)
    half = (x % 2) * T
    return big.crop((half, (y - 8) * T, half + T, (y - 8) * T + T))


def main() -> None:
    world = json.loads(WORLD.read_text(encoding="utf-8"))
    w, h = world["size"]
    floor = world["floor"]
    out = Image.new("RGBA", (w * T, h * T), (0, 0, 0, 0))
    for y in range(h):
        for x in range(w):
            if floor[y][x] != ".":
                continue
            img = None
            for reg in world["regions"]:
                rx, ry, rw, rh = reg["rect"]
                if rx <= x < rx + rw and ry <= y < ry + rh:
                    ox, oy = reg["origin"]
                    iw, ih = rw - 2, rh - 2
                    # sel pintu di cincin dinding memakai ubin interior terdekat
                    ix = min(max(x - ox, 0), iw - 1)
                    iy = min(max(y - oy, 0), ih - 1)
                    img = room_tile(reg["room_id"], ix, iy, iw, ih)
            if img is None or (y in (8, 9) and x in (12, 48)):
                img = corridor_tile(x, y) if y in (8, 9) else tile("lorong", 2, 1)
            out.paste(img, (x * T, y * T))
    out.save(OUT)


if __name__ == "__main__":
    main()
