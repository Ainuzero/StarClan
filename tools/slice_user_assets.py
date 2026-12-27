#!/usr/bin/env python3
"""Potong gambar referensi pengguna (assets_raw/user) menjadi aset game."""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "assets_raw" / "user"
PROPS = ROOT / "assets" / "art" / "props" / "ship"
ART = ROOT / "assets" / "art" / "ships" / "apollo"
SCALE = 0.4

# nama prop -> kotak potong (x0, y0, x1, y1) pada tileset_sheet.jpg
SHEET = {
    "pilot_chair": (212, 936, 292, 1054),
    "chair_a": (102, 936, 186, 1054),
    "console_nav": (106, 1108, 176, 1198),
    "wardrobe": (104, 1256, 189, 1389),
    "locker_a": (104, 1256, 189, 1389),
    "crate_a": (424, 1313, 509, 1384),
    "shelf_a": (766, 1278, 872, 1390),
    "plant_a": (1086, 1228, 1152, 1322),
}
# potongan dari ship_layout.jpg: kotak, ukuran dunia, hapus latar
LAYOUT = {
    "kokpit": ((1600, 335, 2478, 1145), (355, 327), True),
    "kamar_ryu": ((383, 480, 878, 1017), (192, 183), False),
    "thrusters": ((98, 470, 345, 1035), (100, 229), True),
}


def cut_bg(img: Image.Image, tol: int) -> Image.Image:
    """Flood fill latar dari tepi potongan menjadi transparan."""
    img = img.convert("RGBA")
    w, h = img.size
    edge = [(x, y) for x in range(0, w, 6) for y in (0, h - 1)]
    edge += [(x, y) for y in range(0, h, 6) for x in (0, w - 1)]
    for p in edge:
        px = img.getpixel(p)
        if px[3] and sum(px[:3]) < 200:  # hanya latar gelap
            ImageDraw.floodfill(img, p, (0, 0, 0, 0), thresh=tol)
    return img


def main() -> None:
    ART.mkdir(parents=True, exist_ok=True)
    sheet = Image.open(RAW / "tileset_sheet.jpg").convert("RGB")
    for name, box in SHEET.items():
        img = cut_bg(sheet.crop(box), 38)
        img = img.crop(img.getbbox())
        size = (round(img.width * SCALE), round(img.height * SCALE))
        img.resize(size, Image.LANCZOS).save(PROPS / f"{name}.png")
    layout = Image.open(RAW / "ship_layout.jpg").convert("RGB")
    for name, (box, size, cut) in LAYOUT.items():
        img = layout.crop(box)
        img = cut_bg(img, 30) if cut else img.convert("RGBA")
        img.resize(size, Image.LANCZOS).save(ART / f"{name}.png")
    bed = layout.crop((392, 632, 517, 860)).resize((48, 88), Image.LANCZOS)
    for name in ("bed_a", "bunk_a"):
        bed.save(PROPS / f"{name}.png")
    tiles()


# ubin lantai/dinding/pintu dari sheet -> dipakai SEMUA ruangan
TILES = {
    "floor_a": ((103, 332, 227, 456), (32, 32)),
    "floor_b": ((390, 332, 514, 456), (32, 32)),
    "floor_vent": ((103, 620, 227, 744), (32, 32)),
    "floor_grid": ((246, 620, 370, 744), (32, 32)),
    "hull": ((246, 332, 370, 456), (32, 32)),
    "door": ((2212, 512, 2308, 662), (32, 40)),
}
FACES = {"face_a": 682, "face_b": 825, "face_c": 968}
# prop lain -> aset pengguna yang paling mendekati
ALIAS = {
    "console_radar": "console", "console_status": "console", "cargo_console": "console",
    "console_a": "console", "workbench": "console", "upgrade_bench": "console",
    "board_mission": "console", "desk_small": "console", "game_console": "console_nav",
    "podium": "console_nav", "panel_fuel": "locker_a", "panel_oxygen": "locker_a",
    "panel_hull": "keypad", "fridge": "locker_a", "spice_rack": "shelf_a",
    "photo_rack": "shelf_a", "lamp_floor": "wall_lamp", "office_chair": "chair_a",
}
EXTRA = {"console": (566, 940, 764, 1062), "keypad": (1016, 1244, 1062, 1297),
         "wall_lamp": (1176, 1238, 1234, 1300)}


def tiles() -> None:
    sheet = Image.open(RAW / "tileset_sheet.jpg").convert("RGB")
    for name, (box, size) in TILES.items():
        sheet.crop(box).resize(size, Image.LANCZOS).save(ART / f"{name}.png")
    for name, x in FACES.items():
        sheet.crop((x + 2, 333, x + 126, 600)).resize((32, 56), Image.LANCZOS).save(ART / f"{name}.png")
    for name, box in EXTRA.items():
        img = cut_bg(sheet.crop(box), 38)
        img = img.crop(img.getbbox())
        img.resize((round(img.width * SCALE), round(img.height * SCALE)), Image.LANCZOS).save(PROPS / f"{name}.png")
    for name, source in ALIAS.items():
        Image.open(PROPS / f"{source}.png").save(PROPS / f"{name}.png")
    port = Image.open(RAW / "ship_layout.jpg").convert("RGB").crop((538, 514, 658, 634)).convert("RGBA")
    mask = Image.new("L", port.size, 0)
    ImageDraw.Draw(mask).ellipse((1, 1, 118, 118), fill=255)
    port.putalpha(mask)
    port.resize((24, 24), Image.LANCZOS).save(PROPS / "window_small.png")


if __name__ == "__main__":
    main()
