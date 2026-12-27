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


if __name__ == "__main__":
    main()
