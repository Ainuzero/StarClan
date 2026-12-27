#!/usr/bin/env python3
"""Potong sheet Apollo milik pengguna (assets_raw/user) menjadi ubin & prop game.

Koordinat kotak memakai lebar acuan tiap sheet (2212 px; cargo 1152 px).
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageOps

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "assets_raw" / "user"
ART = ROOT / "assets" / "art" / "ships" / "apollo"
TILE_DIR = ROOT / "assets" / "art" / "tiles" / "ship"
FX_DIR = ROOT / "assets" / "art" / "fx"

# sheet -> {nama: (x0, y0, x1, y1, lebar_dunia_px)}
PROPS = {
    "cockpit": {
        "seat_right": (1078, 278, 1188, 434, 26), "console_left": (1828, 456, 1964, 622, 40),
        "console_front": (600, 455, 888, 622, 84), "nav_pedestal": (694, 642, 794, 788, 30),
        "radar_table": (668, 812, 818, 950, 56), "locker": (688, 980, 800, 1140, 30),
        "crate": (672, 1176, 816, 1292, 32), "shelf": (672, 1324, 818, 1484, 44),
        "plant": (1098, 1510, 1172, 1614, 20), "sconce": (1238, 1522, 1298, 1600, 16),
        "keypad": (696, 1524, 756, 1600, 18),
    },
    "engine": {
        "reactor": (510, 274, 680, 452, 46), "coolant": (540, 472, 674, 660, 34),
        "generator": (492, 680, 696, 836, 60), "diag_console": (454, 858, 734, 1012, 74),
        "bench": (498, 1022, 692, 1166, 52), "tool_cabinet": (536, 1184, 664, 1324, 30),
        "thruster": (522, 1354, 674, 1482, 72), "extinguisher": (536, 1508, 600, 1614, 14),
    },
    "bath": {
        "shower": (672, 274, 814, 442, 40), "toilet": (662, 456, 826, 614, 40),
        "sink": (688, 628, 800, 794, 30), "recycler": (672, 810, 818, 964, 36),
        "medicine": (686, 978, 802, 1140, 30), "towel_rack": (682, 1158, 804, 1312, 30),
        "washer": (686, 1328, 802, 1486, 30),
    },
    "bed": {
        "bed": (678, 274, 810, 440, 40), "desk_pc": (640, 456, 848, 618, 58),
        "swivel_chair": (692, 634, 796, 786, 24), "wardrobe": (686, 800, 800, 964, 30),
        "book_shelf": (682, 980, 806, 1142, 34), "nightstand": (688, 1158, 800, 1308, 24),
        "footlocker": (660, 1332, 828, 1478, 34), "rug_roll": (1206, 1512, 1352, 1592, 40),
    },
    "lounge": {
        "sofa": (616, 292, 870, 424, 72), "eva_rack": (686, 456, 832, 626, 40),
        "coffee_table": (658, 648, 830, 778, 40), "armchair": (686, 804, 800, 956, 28),
        "tv": (670, 982, 820, 1144, 38), "dispenser": (692, 1330, 794, 1482, 30),
        "guitar": (758, 1506, 862, 1616, 24), "rug": (1202, 1532, 1348, 1594, 52),
    },
    "pantry": {
        "galley": (620, 286, 866, 436, 74), "bar": (618, 456, 868, 616, 70),
        "fridge": (692, 636, 794, 796, 30), "coffee_maker": (690, 818, 798, 958, 26),
        "kitchen_sink": (678, 976, 810, 1140, 32), "dining": (644, 1162, 842, 1308, 62),
        "bar_shelf": (670, 1326, 814, 1484, 40), "trash": (1374, 1508, 1448, 1614, 16),
    },
    "cargo": {
        "container": (332, 146, 442, 228, 56), "rack": (334, 238, 440, 324, 52),
        "workshop": (342, 336, 434, 410, 48), "cabinet": (356, 418, 418, 504, 28),
        "stacked_boxes": (344, 516, 432, 592, 40), "tool_chest": (354, 602, 420, 682, 30),
        "gas_rack": (348, 694, 424, 774, 32), "barrel": (530, 786, 566, 842, 18),
    },
}
TX = (87, 359, 631, 903, 1175, 1447, 1719, 1991)
# nama -> (kolom, y, ukuran) pada sheet tiles
TILES = {
    "face_plain": (0, 968, (32, 48)), "face_panel": (1, 968, (32, 48)), "face_cable": (2, 968, (32, 48)),
    "face_vent": (4, 968, (32, 48)), "face_keypad": (5, 968, (32, 48)), "face_port": (7, 968, (32, 48)),
    "face_box": (3, 1117, (32, 48)), "door": (0, 1474, (32, 40)),
}


def load(name: str) -> Image.Image:
    img = Image.open(RAW / f"{name}.jpg").convert("RGB")
    ref = 1152 if name == "cargo" else 2212
    if img.width != ref:
        img = img.resize((ref, round(img.height * ref / img.width)), Image.LANCZOS)
    return img


def cut(img: Image.Image, width: int) -> Image.Image:
    """Buang latar hitam (flood fill dari tepi), pangkas, lalu skala."""
    img = img.convert("RGBA")
    w, h = img.size
    edge = [(x, y) for x in range(0, w, 4) for y in (0, h - 1)]
    edge += [(x, y) for y in range(0, h, 4) for x in (0, w - 1)]
    for p in edge:
        px = img.getpixel(p)
        if px[3] and sum(px[:3]) < 45:
            ImageDraw.floodfill(img, p, (0, 0, 0, 0), thresh=40)
    img = img.crop(img.getbbox())
    return img.resize((width, max(1, round(img.height * width / img.width))), Image.LANCZOS)


# tileset_ship.png (8 x 3 sel): nama tile ada di data/asset_catalog.json, isinya (kolom, y) sheet
TILESET = (
    ((0, 254), (1, 254), (2, 254), (0, 403), (7, 403), (3, 403), (3, 759), (0, 968)),
    ((1, 968), (7, 759), (2, 968), (0, 1474), (6, 1474), (7, 968), (6, 254), (1, 403)),
)


def tile(img: Image.Image, col: int, y: int, size: tuple[int, int]) -> Image.Image:
    return img.crop((TX[col] + 1, y + 1, TX[col] + 132, y + 132)).resize(size, Image.LANCZOS)


def glass(piece: Image.Image) -> Image.Image:
    """Isi lubang bingkai dengan kaca gelap berbintang."""
    img = piece.copy()
    px = img.load()
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = px[x, y]
            if a > 200 and r + g + b < 45:
                star = (x * 37 + y * 91) % 211 == 0
                shine = 0 <= (x + y) % 90 < 7
                px[x, y] = (210, 228, 255, 255) if star else (
                    (30, 52, 86, 255) if shine else (10, 18, 40, 255))
    return img


def build_prow(frame: Image.Image) -> Image.Image:
    """Moncong kokpit: pelat lambung bersudut + dua panel miring + satu panel tegak."""
    prow = Image.new("RGBA", (192, 320), (0, 0, 0, 0))
    d = ImageDraw.Draw(prow)
    outline = [(0, 0), (112, 0), (184, 88), (184, 232), (112, 319), (0, 319)]
    d.polygon(outline, fill=(199, 211, 223, 255), outline=(31, 45, 66, 255), width=4)
    diagonal = cut(frame.crop((80, 560, 345, 825)), 150)
    top = glass(ImageOps.mirror(diagonal).resize((150, 108), Image.LANCZOS))
    front = glass(cut(frame.crop((822, 262, 1006, 530)), 80).resize((84, 144), Image.LANCZOS))
    prow.alpha_composite(top, (4, 4))
    prow.alpha_composite(ImageOps.flip(top), (4, 208))
    # dua panel tegak berdampingan: kaca depan penuh dari ambang atas sampai bawah
    prow.alpha_composite(front, (12, 88))
    prow.alpha_composite(front, (94, 88))
    return prow


def main() -> None:
    ART.mkdir(parents=True, exist_ok=True)
    for sheet, items in PROPS.items():
        src = load(sheet)
        for name, (x0, y0, x1, y1, width) in items.items():
            cut(src.crop((x0, y0, x1, y1)), width).save(ART / f"{name}.png")
    tiles = load("tiles")
    for name, (col, y, size) in TILES.items():
        tile(tiles, col, y, size).save(ART / f"{name}.png")
    sheet = Image.new("RGBA", (256, 96), (0, 0, 0, 0))
    for row, cells in enumerate(TILESET):
        for i, (col, y) in enumerate(cells):
            sheet.paste(tile(tiles, col, y, (32, 32)), (i * 32, row * 32))
    TILE_DIR.mkdir(parents=True, exist_ok=True)
    sheet.save(TILE_DIR / "tileset_ship.png")
    frame = load("frame")
    frame.crop((88, 928, 294, 1086)).resize((32, 32), Image.LANCZOS).save(ART / "hull.png")
    build_prow(frame).save(ART / "prow.png")
    cut(frame.crop((790, 1404, 918, 1582)), 26).save(ART / "dish.png")
    FX_DIR.mkdir(parents=True, exist_ok=True)
    cockpit = load("cockpit")
    lamp = cockpit.crop((1222, 1508, 1312, 1598)).convert("RGBA")
    lamp.putalpha(lamp.convert("L"))
    lamp.resize((64, 64), Image.LANCZOS).save(FX_DIR / "light_cone.png")
    lamp.resize((8, 8), Image.LANCZOS).save(FX_DIR / "dust.png")
    shadow = cut(cockpit.crop((1810, 1530, 1990, 1600)), 24)
    shadow.putalpha(shadow.getchannel("A").point(lambda v: v * 2 // 5))
    shadow.save(FX_DIR / "shadow_blob.png")


if __name__ == "__main__":
    main()
