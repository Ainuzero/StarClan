#!/usr/bin/env python3
"""Potong 4 arah tiap prop dari sheet Apollo -> assets/art/ships/apollo/<nama>_<arah>.png.

Skala tiap arah mengikuti skala prop lama (slice_user_assets.PROPS).
"""
from PIL import Image, ImageDraw

from slice_user_assets import ART, PROPS, load

VIEWS = ("front", "right", "back", "left")
# pusat kolom (piksel pada lebar acuan sheet) dan setengah lebar jendela potong
COLUMNS = {"cargo": ((388, 589, 791, 993), 78), "engine": ((594, 955, 1318, 1680), 165)}
DEFAULT_COLUMNS = ((743, 1130, 1520, 1907), 140)
# prop yang hanya punya satu gambar di sheet (atau bukan set 4 arah)
SINGLE = {"plant", "sconce", "keypad", "extinguisher", "guitar", "rug", "rug_roll", "trash",
          "thruster", "barrel"}
# label sheet yang panjang menjorok ke kolom depan
MIN_X = {"eva_rack": 668}
# kolom RIGHT di sheet ini sebenarnya menghadap kiri
MIRRORED = {"diag_console", "coffee_maker", "kitchen_sink"}
SMUDGED = {"crate_back", "eva_rack_right"}
BASE = {"console_front": "console", "seat_right": "seat"}


def components(data: bytearray, w: int, h: int) -> list[list[int]]:
    """Kelompok piksel bertetangga (nilai 255)."""
    parts = []
    for start in range(w * h):
        if data[start] != 255:
            continue
        data[start] = 1
        stack, part = [start], [start]
        while stack:
            i = stack.pop()
            x, y = i % w, i // w
            for dx in (-1, 0, 1):
                for dy in (-1, 0, 1):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and data[ny * w + nx] == 255:
                        data[ny * w + nx] = 1
                        stack.append(ny * w + nx)
                        part.append(ny * w + nx)
        parts.append(part)
    return parts


def cut_clean(img: Image.Image, ratio: float) -> Image.Image:
    """Buang latar hitam dan serpihan, pangkas, lalu skala."""
    img = img.convert("RGBA")
    w, h = img.size
    edge = [(x, y) for x in range(0, w, 4) for y in (0, h - 1)]
    edge += [(x, y) for y in range(0, h, 4) for x in (0, w - 1)]
    for p in edge:
        px = img.getpixel(p)
        if px[3] and sum(px[:3]) < 45:
            ImageDraw.floodfill(img, p, (0, 0, 0, 0), thresh=40)
    alpha = img.getchannel("A").point(lambda v: 255 if v else 0)
    parts = components(bytearray(alpha.tobytes()), w, h)
    biggest = max(len(part) for part in parts)
    for part in parts:
        if len(part) < biggest * 0.04:
            for i in part:
                img.putpixel((i % w, i // w), (0, 0, 0, 0))
    img = img.crop(img.getchannel("A").getbbox())
    width = max(1, round(img.width * ratio))
    return img.resize((width, max(1, round(img.height * width / img.width))), Image.LANCZOS)


def main() -> None:
    for sheet, items in PROPS.items():
        src = load(sheet)
        centers, half = COLUMNS.get(sheet, DEFAULT_COLUMNS)
        for name, (x0, y0, x1, y1, width) in items.items():
            if name in SINGLE or name == "console_left":
                continue
            # lebar isi asli prop lama, untuk rasio skala
            box = src.crop((x0, y0, x1, y1)).convert("L").point(lambda v: 255 if v > 30 else 0)
            src_w = box.getbbox()[2] - box.getbbox()[0]
            ratio = width / src_w
            for column, cx in zip(VIEWS, centers):
                view = column
                floor_x = MIN_X.get(name, 332 if sheet == "cargo" else 0)
                left = max(cx - half, floor_x if column == "front" else 0)
                region = src.crop((left, y0, cx + half, y1))
                out = cut_clean(region, ratio)
                if name in MIRRORED and view in ("right", "left"):
                    view = "left" if view == "right" else "right"
                if f"{name}_{view}" in SMUDGED:
                    out = out.point(lambda v: v)
                    px = out.load()
                    for _ in range(12):
                        dark = [(x, y) for x in range(out.width) for y in range(out.height)
                                if px[x, y][3] and sum(px[x, y][:3]) < 70 and any(
                                    not (0 <= x + dx < out.width and 0 <= y + dy < out.height)
                                    or px[x + dx, y + dy][3] < 40
                                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
                        for x, y in dark:
                            px[x, y] = (0, 0, 0, 0)
                    out = out.crop(out.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox())
                out.save(ART / f"{BASE.get(name, name)}_{view}.png")


if __name__ == "__main__":
    main()
