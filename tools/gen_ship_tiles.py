#!/usr/bin/env python3
"""Dinding, lantai, dan jendela kokpit pixel art dengan satu palet. Perlu Pillow."""
import json
from PIL import Image, ImageDraw
T = "assets/art/tiles/ship/"
INK, TRIM, TRIM2 = (38,48,74), (112,126,156), (154,168,196)
W0, W1, W2 = (184,194,214), (214,221,234), (232,237,246)
for name, h in (("wall_face", 56), ("wall_low", 32)):
    im = Image.new("RGB", (32, h), W1); d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 31, 6), fill=TRIM); d.line((0, 0, 31, 0), fill=TRIM2); d.line((0, 7, 31, 7), fill=INK)
    d.line((0, 8, 31, 9), fill=W2); d.line((0, 8, 0, h-7), fill=W0)
    s = h // 2 - 1
    for i, c in enumerate([(62,88,128), (62,88,128), (62,88,128), (238,182,72), (238,182,72), (196,76,70)]):
        d.line((0, s+i, 31, s+i), fill=c)
    d.rectangle((0, h-6, 31, h-1), fill=TRIM); d.line((0, h-6, 31, h-6), fill=W0); d.line((0, h-1, 31, h-1), fill=INK)
    d.point([(4, 3), (27, 3)], fill=INK)
    im.save(T + name + ".png")
rows = json.load(open("data/asset_catalog.json"))["rows"]
tiles = next(r for r in rows if r["id"] == "tileset.ship")["tiles"]
atlas = Image.open(T + "tileset_ship.png").convert("RGBA")
for name in ("floor_a", "floor_b", "floor_vent", "floor_grid"):
    t = Image.new("RGBA", (32, 32), (196,204,220,255)); d = ImageDraw.Draw(t)
    d.line((0, 0, 31, 0), fill=(166,176,198)); d.line((0, 0, 0, 31), fill=(166,176,198))
    d.line((1, 1, 31, 1), fill=(212,219,232))
    if name != "floor_a": d.point([(4,4), (28,4), (4,28), (28,28)], fill=TRIM)
    if name == "floor_vent":
        for y in range(10, 23, 3): d.line((8, y, 23, y), fill=TRIM)
    atlas.paste(t, (tiles[name][0]*32, tiles[name][1]*32))
atlas.save(T + "tileset_ship.png")
w = Image.new("RGBA", (64, 30)); d = ImageDraw.Draw(w)
d.rounded_rectangle((0, 0, 63, 29), 9, fill=TRIM2, outline=INK)
d.rounded_rectangle((4, 4, 59, 25), 6, fill=(14,20,42), outline=INK)
for p in [(12,9),(22,18),(31,8),(44,14),(52,21),(39,22)]: d.point(p, fill=(230,240,255))
d.line((21, 4, 21, 25), fill=TRIM); d.line((42, 4, 42, 25), fill=TRIM)
w.save("assets/art/props/ship/window_cockpit.png")
