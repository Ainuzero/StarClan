#!/usr/bin/env python3
"""Susun sprite karakter 64x64 dari Universal LPC (tanpa diperkecil) + setelan astronot.
Pakai: python3 tools/character_generator.py <folder LPC>. Perlu Pillow.
Kolom: idle 2, walk 8, interact 2. Baris: down, up, left, right. Kaki di y=62."""
import sys
from pathlib import Path
from PIL import Image, ImageDraw
LPC = Path(sys.argv[1]) / "spritesheets"
ROWS = [2, 0, 1, 3]  # baris LPC untuk down, up, left, right
SUIT = [(52,60,82), (138,148,170), (196,204,218), (232,236,244), (252,253,255)]
BOOT = [(30,36,54), (64,74,100), (102,114,142), (148,160,186), (190,200,220)]
PRESETS = {
    "ryu": {"accent": (232,120,52), "hair": [(10,12,22),(22,28,48),(38,48,80),(58,72,112),(90,108,150)]},
    "crew_generic": {"accent": (60,160,200), "hair": [(36,22,16),(70,44,28),(108,70,42),(146,102,60),(186,142,90)]},
}
LAYERS = [("body/bodies/male", None), ("head/heads/human/male", None), ("eyes/human/adult/default", None),
          ("legs/pants/male", SUIT), ("feet/boots/basic/male", BOOT),
          ("torso/clothes/longsleeve/longsleeve/male", SUIT), ("arms/hands/gloves/male", BOOT),
          ("hair/messy1/adult", "hair")]

def ramp(im, colors):
    out = im.copy(); px = out.load()
    lum = lambda p: p[0]*3 + p[1]*6 + p[2]
    vals = sorted({lum(px[x, y]) for y in range(out.height) for x in range(out.width) if px[x, y][3]})
    for y in range(out.height):
        for x in range(out.width):
            if px[x, y][3]:
                i = round(vals.index(lum(px[x, y])) / max(1, len(vals)-1) * (len(colors)-1))
                px[x, y] = colors[i] + (px[x, y][3],)
    return out

def build(name, cfg):
    sheets = {}
    for anim in ("idle", "walk"):
        base = None
        for path, pal in LAYERS:
            f = LPC / path / f"{anim}.png"
            if not f.exists():
                print("lewati (tak ada):", f.relative_to(LPC)); continue
            im = Image.open(f).convert("RGBA")
            if pal: im = ramp(im, cfg["hair"] if pal == "hair" else pal)
            if base is None: base = Image.new("RGBA", im.size)
            base.alpha_composite(im)
        sheets[anim] = base
    out = Image.new("RGBA", (64*12, 64*4))
    plan = [("idle", 0), ("idle", 1)] + [("walk", i) for i in range(1, 9)] + [("idle", 0), ("idle", 1)]
    a = cfg["accent"] + (255,)
    for row, src_row in enumerate(ROWS):
        for col, (anim, i) in enumerate(plan):
            fr = sheets[anim].crop((i*64, src_row*64, i*64+64, src_row*64+64))
            bob = fr.getbbox()[1] - sheets["idle"].crop((0, src_row*64, 64, src_row*64+64)).getbbox()[1]
            suit = Image.new("RGBA", (64, 64)); d = ImageDraw.Draw(suit)
            pack, line = (150,162,188,255), (40,48,70,255)
            y = 36 + bob
            if row == 0:    # depan: kotak kontrol di dada
                d.rectangle((28, y+1, 35, y+6), fill=pack, outline=line)
                d.point([(30, y+3)], fill=a); d.point([(33, y+3)], fill=(90,220,230,255))
            elif row == 1:  # belakang: tabung oksigen
                d.rectangle((25, y-2, 38, y+10), fill=pack, outline=line)
                d.line((31, y, 31, y+8), fill=line); d.rectangle((27, y+1, 29, y+2), fill=a)
            frame = fr.copy(); frame.alpha_composite(suit)
            if row >= 2:    # samping: ransel di belakang badan
                x = 36 if row == 2 else 22
                back = Image.new("RGBA", (64, 64))
                ImageDraw.Draw(back).rectangle((x, y-1, x+6, y+10), fill=pack, outline=line)
                back.alpha_composite(frame); frame = back
            fd = ImageDraw.Draw(frame)
            for x in range(64):   # garis warna di lengan
                for yy in (y+2, y+3):
                    p = frame.getpixel((x, yy))
                    if (x < 27 or x > 36) and p[:3] in SUIT[1:]: fd.point((x, yy), fill=a)
            out.paste(frame, (col*64, row*64))
    bottom = out.crop((0, 0, 64, 64)).getbbox()[3]
    final = Image.new("RGBA", out.size)
    for r in range(4):
        final.paste(out.crop((0, r*64, out.width, r*64+64 - max(0, 62-bottom))), (0, r*64 + max(0, 62-bottom)))
    final.save(f"assets/art/characters/{name}/{name}_sheet.png")
    if name == "ryu":
        n = Image.new("RGBA", final.size, (128,128,255,255)); n.putalpha(final.getchannel("A"))
        n.save(f"assets/art/characters/{name}/{name}_sheet_n.png")
    print(name, "kaki asli", bottom)

for n, c in PRESETS.items():
    build(n, c)
