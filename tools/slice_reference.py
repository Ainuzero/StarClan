#!/usr/bin/env python3
"""Potong aset game dari sheet referensi (perlu Pillow)."""
import json, sys
from collections import deque
from PIL import Image
src = Image.open(sys.argv[1]).convert("RGBA")
P = "assets/art/props/ship/"

def cut(box, k=4.6):
    im = src.crop(box); w, h = im.size; px = im.load()
    bg = px[1, 1]
    q = deque([(x, y) for x in range(w) for y in (0, h-1)] + [(x, y) for y in range(h) for x in (0, w-1)])
    seen = set()
    while q:
        x, y = q.popleft()
        if (x, y) in seen or not (0 <= x < w and 0 <= y < h): continue
        seen.add((x, y))
        if sum(abs(px[x, y][i] - bg[i]) for i in range(3)) > 34: continue
        px[x, y] = (0, 0, 0, 0)
        q.extend([(x+1, y), (x-1, y), (x, y+1), (x, y-1)])
    im = im.crop(im.getbbox())
    im = im.resize((max(1, round(im.width/k)), max(1, round(im.height/k))), Image.BOX)
    im.putalpha(im.getchannel("A").point(lambda a: 255 if a > 110 else 0))
    return im

for names, box in [
    ("bed_a bunk_a", (80,918,304,1296)), ("desk_small console_a console_nav console_radar console_status", (328,886,584,1120)),
    ("office_chair pilot_chair chair_a", (604,924,756,1118)), ("nightstand", (782,970,894,1116)),
    ("locker_a wardrobe", (924,884,1058,1136)), ("rug_a", (370,1186,776,1342)), ("plant_a", (1168,1058,1266,1198)),
    ("shelf_a", (1276,1066,1486,1184)), ("wall_screen panel_hull panel_oxygen panel_fuel", (1512,1062,1602,1182)),
    ("crate_a", (1164,1226,1340,1352)), ("trash_a", (1368,1230,1464,1352)), ("wall_lamp", (1176,914,1250,1014)),
    ("light_bar", (1420,902,1604,966)), ("window_small", (2194,428,2402,638))]:
    im = cut(box)
    for n in names.split(): im.save(P + n + ".png")



atlas = Image.open("assets/art/tiles/ship/tileset_ship.png").convert("RGBA")
door = src.crop((1922,420,2124,698)).resize((32,32), Image.LANCZOS)
atlas.paste(door, (96,32))
opened = atlas.crop((0,0,32,32))
opened.paste(door.crop((0,0,5,32)), (0,0)); opened.paste(door.crop((27,0,32,32)), (27,0))
atlas.paste(opened, (128,32))
atlas.save("assets/art/tiles/ship/tileset_ship.png")
