#!/usr/bin/env python3
"""gen_apollo_assets.py (v2): aset interior kapal bergaya "Apollo-Era NASA"
2D pixel-art, grid 32x32 flat, top-down 3/4.

Referensi visual (dari pengguna):
  - Floor tiles 32x32: 80% "calm plating" (panel putih/abu terang + sambungan + paku)
    + 20% detail (ventilasi, sambungan silang, strip, hazard kuning-hitam, void).
  - Walls: panel putih + garis aksen navy + strip oranye + kuning.
  - Pintu otomatis futuristik: bingkai navy, hazard diagonal kuning-hitam, tombol hijau.
  - Porthole bulat: bingkai abu, kaca + bintang.
  - Furniture: crew bed, computer desk, office chair, nightstand, locker/wardrobe, rug.
  - Lights & props: wall lamp, desk lamp, ceiling light bar, plant, shelf, crate, trash can.

Semua warna diambil dari palet starclan_50 (tools/palettes/starclan_50.hex) supaya
audit_palette lolos tanpa quantize tambahan.

Output:
  assets/art/tiles/ship/tileset_ship.png   (atlas 8 kolom x 3 baris sel 32x32 = 256x96)
  assets/art/props/ship/<prop>.png
"""

from __future__ import annotations

import argparse
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import png_io  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
TILE = 32

# --------------------------------------------------------------------------- palet
# (nilai diambil dari tools/palettes/starclan_50.hex)
PANEL = (0xEE, 0xF3, 0xFB)       # panel putih
PANEL_MID = (0xC8, 0xD6, 0xEE)   # panel tengah
PANEL_DARK = (0x8E, 0xA4, 0xCC)  # panel gelap / paku / garis
NAVY = (0x24, 0x30, 0x55)        # aksen navy
NAVY_DEEP = (0x15, 0x1D, 0x36)   # bayangan / void
ORANGE = (0xF0, 0xAA, 0x2F)      # aksen oranye
YELLOW = (0xFF, 0xD8, 0x6B)      # aksen kuning / hazard
RED = (0xC4, 0x41, 0x3F)         # aksen merah
CYAN = (0x5F, 0xE0, 0xE0)        # layar
CYAN_DEEP = (0x0F, 0x61, 0x76)
GREEN = (0x66, 0xB8, 0x5A)       # tombol hijau
WHITE = (0xF5, 0xF1, 0xE8)
STAR = (0x0B, 0x10, 0x20)        # ruang bintang
GREY = (0x5B, 0x72, 0xA3)        # frame abu
GREY_DARK = (0x3A, 0x4B, 0x78)
WOOD = (0x8F, 0x5A, 0x36)
BROWN = (0x61, 0x3A, 0x26)
LEAF = (0x34, 0x85, 0x3F)
LEAF2 = (0xA6, 0xDC, 0x7D)
POT = (0xB1, 0x7C, 0x58)
RED_DARK = (0x7C, 0x22, 0x30)
LAMP = (0xFF, 0xF0, 0xB8)
BOOK_R = (0xC4, 0x41, 0x3F)
BOOK_O = (0xF0, 0xAA, 0x2F)
BOOK_C = (0x5F, 0xE0, 0xE0)
BOOK_W = (0xF5, 0xF1, 0xE8)
DEEP_CYAN = (0x1F, 0xA3, 0xB5)
PALE_CYAN = (0xB6, 0xFB, 0xF3)
DARK_TAN = (0x4E, 0x2F, 0x26)


class Canvas:
    def __init__(self, w: int, h: int, bg=(0, 0, 0, 0)):
        self.w = w
        self.h = h
        self.px = [bg] * (w * h)

    def set(self, x: int, y: int, c) -> None:
        if 0 <= x < self.w and 0 <= y < self.h:
            if len(c) == 3:
                self.px[y * self.w + x] = (c[0], c[1], c[2], 255)
            else:
                self.px[y * self.w + x] = c

    def get(self, x: int, y: int):
        return self.px[y * self.w + x]

    def rect(self, x: int, y: int, w: int, h: int, c) -> None:
        for yy in range(y, y + h):
            for xx in range(x, x + w):
                self.set(xx, yy, c)

    def frame(self, x: int, y: int, w: int, h: int, c) -> None:
        for xx in range(x, x + w):
            self.set(xx, y, c)
            self.set(xx, y + h - 1, c)
        for yy in range(y, y + h):
            self.set(x, yy, c)
            self.set(x + w - 1, yy, c)

    def hline(self, x: int, y: int, w: int, c) -> None:
        for xx in range(x, x + w):
            self.set(xx, y, c)

    def vline(self, x: int, y: int, h: int, c) -> None:
        for yy in range(y, y + h):
            self.set(x, yy, c)

    def circle(self, cx: float, cy: float, r: float, c, filled: bool = True) -> None:
        for yy in range(int(cy - r) - 1, int(cy + r) + 2):
            for xx in range(int(cx - r) - 1, int(cx + r) + 2):
                d = math.hypot(xx - cx, yy - cy)
                if filled and d <= r:
                    self.set(xx, yy, c)
                elif not filled and abs(d - r) <= 1.0:
                    self.set(xx, yy, c)

    def save(self, path: Path) -> None:
        path.parent.mkdir(parents=True, exist_ok=True)
        png_io.write_png(path, self.w, self.h, self.px)


# --------------------------------------------------------------------------- tiles
def t_floor_plain(c: Canvas, ox: int, oy: int, variant: int) -> None:
    """Panel lantai tenang (80% dari tile lantai)."""
    c.rect(ox, oy, TILE, TILE, PANEL)
    # sambungan tepi (2 px)
    c.hline(ox, oy, TILE, PANEL_MID)
    c.vline(ox, oy, TILE, PANEL_MID)
    c.hline(ox, oy + TILE - 1, TILE, PANEL_MID)
    c.vline(ox + TILE - 1, oy, TILE, PANEL_MID)
    # paku sudut
    for (dx, dy) in ((3, 3), (TILE - 4, 3), (3, TILE - 4), (TILE - 4, TILE - 4)):
        c.set(ox + dx, oy + dy, PANEL_DARK)
    if variant == 1:
        # sambungan silang (2x2 panel)
        c.hline(ox + 1, oy + TILE // 2, TILE - 2, PANEL_MID)
        c.vline(ox + TILE // 2, oy + 1, TILE - 2, PANEL_MID)
    elif variant == 2:
        # panel dengan garis detail + bayangan lembut
        c.hline(ox + 4, oy + TILE // 2, TILE - 8, PANEL_MID)
        c.hline(ox + 4, oy + TILE // 2 + 1, TILE - 8, PANEL_MID)
    elif variant == 3:
        # takik sudut (shape L)
        c.rect(ox + 1, oy + 1, 10, 1, PANEL_MID)
        c.rect(ox + 1, oy + 1, 1, 10, PANEL_MID)
        c.rect(ox + TILE - 11, oy + TILE - 2, 10, 1, PANEL_MID)
        c.rect(ox + TILE - 2, oy + TILE - 11, 1, 10, PANEL_MID)


def t_floor_vent(c: Canvas, ox: int, oy: int) -> None:
    t_floor_plain(c, ox, oy, 0)
    c.rect(ox + 8, oy + 6, 16, 20, PANEL_MID)
    c.frame(ox + 8, oy + 6, 16, 20, PANEL_DARK)
    for i in range(7):
        c.hline(ox + 10, oy + 8 + i * 2, 12, PANEL_DARK)


def t_floor_hazard(c: Canvas, ox: int, oy: int) -> None:
    """Pita hazard kuning-hitam diagonal."""
    c.rect(ox, oy, TILE, TILE, PANEL)
    for i in range(-TILE, TILE * 2, 8):
        for j in range(TILE):
            if 0 <= i + j < TILE:
                c.set(ox + i + j, oy + j, YELLOW if (i + j) % 16 < 8 else NAVY)
    c.hline(ox, oy, TILE, PANEL_MID)
    c.hline(ox, oy + TILE - 1, TILE, PANEL_MID)


def t_floor_strip(c: Canvas, ox: int, oy: int) -> None:
    """Lantai dengan strip navigasi navy di atas."""
    t_floor_plain(c, ox, oy, 0)
    c.rect(ox, oy, TILE, 6, NAVY)
    c.hline(ox, oy + 6, TILE, NAVY_DEEP)


def t_void(c: Canvas, ox: int, oy: int) -> None:
    """Lubang / tangga gelap (gradasi)."""
    c.rect(ox, oy, TILE, TILE, NAVY_DEEP)
    for i in range(0, TILE, 4):
        for j in range(0, TILE, 4):
            if (i + j) % 8 == 0:
                c.set(ox + i, oy + j, NAVY)
    c.hline(ox, oy, TILE, NAVY)


def t_wall(c: Canvas, ox: int, oy: int, front: bool, corner: bool = False) -> None:
    """Dinding: panel putih + aksen navy + strip oranye + kuning + paku."""
    c.rect(ox, oy, TILE, TILE, PANEL)
    # aksen navy (4 px) di atas
    c.rect(ox, oy, TILE, 4, NAVY)
    c.hline(ox, oy + 4, TILE, NAVY_DEEP)
    # strip oranye + kuning
    c.hline(ox, oy + 6, TILE, ORANGE)
    c.hline(ox, oy + 8, TILE, YELLOW)
    # panel bawah
    c.hline(ox, oy + TILE - 1, TILE, PANEL_MID)
    c.vline(ox, oy + 5, TILE - 5, PANEL_MID)
    c.vline(ox + TILE - 1, oy + 5, TILE - 5, PANEL_MID)
    for dx in (5, TILE - 6):
        c.set(ox + dx, oy + 14, PANEL_DARK)
        c.set(ox + dx, oy + TILE - 4, PANEL_DARK)
    if front:
        # sisi depan lebih gelap (menxz早年)
        c.rect(ox, oy + TILE - 6, TILE, 6, PANEL_MID)
        c.hline(ox, oy + TILE - 6, TILE, PANEL_DARK)
        c.hline(ox, oy + TILE - 1, TILE, PANEL_DARK)
    if corner:
        c.rect(ox, oy, 3, TILE, NAVY)
        c.rect(ox, oy, TILE, 3, NAVY)


def t_wall_strip(c: Canvas, ox: int, oy: int) -> None:
    """Dinding dengan strip oranye penuh (aksen dekoratif)."""
    t_wall(c, ox, oy, front=False)
    c.rect(ox + 6, oy + 12, 20, 2, ORANGE)


def t_door(c: Canvas, ox: int, oy: int, open_: bool) -> None:
    """Pintu otomatis futuristik."""
    c.rect(ox, oy, TILE, TILE, NAVY)
    c.rect(ox + 2, oy + 2, TILE - 4, TILE - 4, GREY_DARK)
    if open_:
        # pintu meny slides ke atas -> celah gelap + panel di atas
        c.rect(ox + 4, oy + 8, TILE - 8, TILE - 10, NAVY_DEEP)
        c.rect(ox + 4, oy + 2, TILE - 8, 6, PANEL)
        c.hline(ox + 4, oy + 8, TILE - 8, GREY)
        c.set(ox + TILE - 6, oy + 12, GREEN)
    else:
        # daun pintu + hazard diagonal
        c.rect(ox + 4, oy + 2, TILE - 12, TILE - 4, PANEL)
        for i in range(-TILE, TILE * 2, 6):
            for j in range(TILE):
                if 0 <= i + j < TILE and 4 <= i + j + 4 < TILE - 4:
                    c.set(ox + 4 + (i + j), oy + 2 + j, YELLOW if (i + j) % 12 < 6 else NAVY)
        # panel kontrol + tombol hijau
        c.rect(ox + TILE - 8, oy + 8, 4, 10, NAVY)
        c.rect(ox + TILE - 7, oy + 9, 2, 8, PANEL_DARK)
        c.set(ox + TILE - 6, oy + 11, GREEN)
        c.set(ox + TILE - 6, oy + 13, GREEN)


def t_porthole(c: Canvas, ox: int, oy: int) -> None:
    """Porthole bulat: bingkai abu + kaca + bintang."""
    t_wall(c, ox, oy, front=False)
    cx = ox + TILE / 2
    cy = oy + TILE / 2
    c.circle(cx, cy, 13, GREY)
    c.circle(cx, cy, 11, NAVY)
    c.circle(cx, cy, 10, STAR)
    for (dx, dy) in ((-5, -4), (2, -6), (6, -1), (-3, 4), (3, 5), (-6, 1)):
        c.set(int(cx) + dx, int(cy) + dy, WHITE)
    c.circle(cx, cy, 9, STAR)


def build_tileset(path: Path) -> None:
    """Atlas 8 kolom x 3 baris sel 32x32 = 256x96.

    Baris 0: floor_a, floor_b, floor_c, floor_vent, floor_hazard, floor_strip, void, wall_top
    Baris 1: wall_front, wall_corner, wall_strip, door_closed, door_open, porthole, floor_detail, floor_grid
    Baris 2: (cadangan) 8 tile kosong/fitur tambahan
    """
    c = Canvas(8 * TILE, 3 * TILE)
    # --- baris 0 ---
    t_floor_plain(c, 0, 0, 0)
    t_floor_plain(c, TILE, 0, 1)
    t_floor_plain(c, 2 * TILE, 0, 2)
    t_floor_vent(c, 3 * TILE, 0)
    t_floor_hazard(c, 4 * TILE, 0)
    t_floor_strip(c, 5 * TILE, 0)
    t_void(c, 6 * TILE, 0)
    t_wall(c, 7 * TILE, 0, front=False)
    # --- baris 1 ---
    t_wall(c, 0, TILE, front=True)
    t_wall(c, TILE, TILE, front=False, corner=True)
    t_wall_strip(c, 2 * TILE, TILE)
    t_door(c, 3 * TILE, TILE, open_=False)
    t_door(c, 4 * TILE, TILE, open_=True)
    t_porthole(c, 5 * TILE, TILE)
    t_floor_plain(c, 6 * TILE, TILE, 3)
    t_floor_plain(c, 7 * TILE, TILE, 2)
    # --- baris 2 (dekorasi lantai) ---
    t_floor_plain(c, 0, 2 * TILE, 0)
    t_floor_hazard(c, TILE, 2 * TILE)
    c.save(path)
    print(f"OK: {path} ({8 * TILE}x{3 * TILE})")


# --------------------------------------------------------------------------- props
def draw_bed(c: Canvas, x: int, y: int, w: int, h: int, blanket=NAVY) -> None:
    """Single crew bed: rangka metal, bantal putih, selimut + strip oranye/kuning/merah."""
    c.rect(x, y, w, h, PANEL_MID)          # rangka
    c.frame(x, y, w, h, GREY)
    # kasur
    c.rect(x + 2, y + 3, w - 4, h - 5, WHITE)
    # bantal
    c.rect(x + 4, y + 5, w - 8, 9, PANEL)
    c.frame(x + 4, y + 5, w - 8, 9, PANEL_DARK)
    # selimut
    by = y + 16
    c.rect(x + 2, by, w - 4, h - by - 2, blanket)
    c.hline(x + 2, by, w - 4, PANEL_DARK)
    # strip khas (oranye/kuning/merah) di kaki
    c.hline(x + 2, by + 10, w - 4, ORANGE)
    c.hline(x + 2, by + 12, w - 4, YELLOW)
    c.hline(x + 2, by + 14, w - 4, RED)
    # kaki rangka
    for xx in (x + 2, x + w - 6):
        c.rect(xx, y + h - 4, 4, 4, GREY)
    # sandaran kepala
    c.rect(x + 2, y + 1, w - 4, 3, GREY)


def draw_desk(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    """Computer desk: meja putih + monitor cyan + keyboard + telepon."""
    c.rect(x, y + 12, w, 5, PANEL)        # meja
    c.hline(x, y + 12, w, PANEL_MID)
    c.rect(x + 2, y + 17, 3, h - 17, GREY)      # kaki kiri
    c.rect(x + w - 5, y + 17, 3, h - 17, GREY)  # kaki kanan
    # laci
    c.rect(x + w - 12, y + 17, 8, 9, PANEL_MID)
    c.frame(x + w - 12, y + 17, 8, 9, GREY)
    c.set(x + w - 8, y + 21, NAVY)
    # monitor
    c.rect(x + 4, y, 16, 13, GREY)
    c.frame(x + 4, y, 16, 13, GREY_DARK)
    c.rect(x + 6, y + 2, 12, 9, CYAN)
    c.rect(x + 7, y + 3, 8, 2, PALE_CYAN)
    # keyboard
    c.rect(x + 4, y + 13, 14, 4, PANEL_MID)
    c.frame(x + 4, y + 13, 14, 4, GREY)
    # telepon
    c.rect(x + 20, y + 13, 6, 4, NAVY)
    c.rect(x + 21, y + 12, 4, 2, GREY)


def draw_chair(c: Canvas, x: int, y: int) -> None:
    """Office chair: kursi biru tua + sandaran + roda."""
    c.rect(x + 6, y, 12, 16, NAVY)        # sandaran
    c.frame(x + 6, y, 12, 16, NAVY_DEEP)
    c.rect(x + 4, y + 17, 16, 7, NAVY)    # dudukan
    c.hline(x + 4, y + 17, 16, DEEP_CYAN)
    c.rect(x + 11, y + 24, 3, 6, GREY)    # batang
    c.circle(x + 12, y + 31, 6, GREY_DARK)
    c.circle(x + 12, y + 31, 2, PANEL_MID)


def draw_nightstand(c: Canvas, x: int, y: int) -> None:
    """Nightstand: laci putih + strip oranye."""
    c.rect(x, y, 20, 16, PANEL)
    c.frame(x, y, 20, 16, GREY)
    c.rect(x + 2, y + 3, 16, 7, PANEL_MID)
    c.frame(x + 2, y + 3, 16, 7, GREY)
    c.rect(x + 8, y + 6, 4, 1, NAVY)
    c.rect(x + 2, y + 12, 16, 2, ORANGE)


def draw_locker(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    """Locker / wardrobe: panel putih + pintu + laci + strip oranye."""
    c.rect(x, y, w, h, PANEL)
    c.frame(x, y, w, h, GREY)
    c.vline(x + w // 2, y + 1, h - 2, PANEL_DARK)
    # laci atas
    for yy in (y + 3, y + h - 10):
        c.rect(x + 3, yy, w - 6, 6, PANEL_MID)
        c.frame(x + 3, yy, w - 6, 6, GREY)
        c.rect(x + w // 2 - 3, yy + 2, 6, 1, NAVY)
    # strip oranye
    c.rect(x + 2, y + 12, w - 4, 2, ORANGE)


def draw_rug(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    """Rug navy dengan border merah/kuning."""
    c.rect(x, y, w, h, NAVY)
    c.frame(x, y, w, h, YELLOW)
    c.frame(x + 2, y + 2, w - 4, h - 4, RED)
    c.rect(x + 5, y + 5, w - 10, h - 10, NAVY_DEEP)


def draw_wall_lamp(c: Canvas, x: int, y: int) -> None:
    """Wall lamp: bola hangat + braket."""
    c.circle(x + 8, y + 8, 6, LAMP)
    c.circle(x + 8, y + 7, 4, WHITE)
    c.rect(x + 6, y + 12, 5, 4, GREY)


def draw_desk_lamp(c: Canvas, x: int, y: int) -> None:
    """Desk lamp: lengan + kepala bola."""
    c.rect(x + 2, y + 14, 10, 3, GREY)
    c.rect(x + 9, y + 4, 2, 11, GREY)
    c.circle(x + 12, y + 4, 5, LAMP)
    c.circle(x + 12, y + 3, 3, WHITE)


def draw_light_bar(c: Canvas, x: int, y: int, w: int) -> None:
    """Ceiling light bar."""
    c.rect(x, y, w, 6, GREY)
    c.rect(x + 2, y + 2, w - 4, 4, LAMP)
    c.rect(x + 2, y + 2, w - 4, 1, WHITE)


def draw_plant(c: Canvas, x: int, y: int) -> None:
    """Pot plants."""
    c.rect(x + 5, y + 14, 10, 12, POT)
    c.rect(x + 3, y + 12, 14, 3, BROWN)
    for (dx, dy, r) in ((8, 6, 6), (3, 9, 5), (13, 9, 5), (10, 2, 4)):
        c.circle(x + dx, y + dy, r, LEAF)
    c.circle(x + 8, y + 4, 2, LEAF2)
    c.circle(x + 4, y + 7, 2, LEAF2)


def draw_shelf(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    """Rak buku."""
    c.rect(x, y, w, h, PANEL)
    c.frame(x, y, w, h, GREY)
    c.hline(x + 1, y + h - 3, w - 2, GREY)
    cols = [BOOK_R, BOOK_O, BOOK_C, BOOK_W]
    for i in range(6):
        c.rect(x + 3 + i * 4, y + h - 12, 3, 9, cols[i % len(cols)])
    c.rect(x + 3, y + 2, 6, 5, GREY)


def draw_crate(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    """Storage crate: putih + strip oranye + kunci."""
    c.rect(x, y, w, h, PANEL)
    c.frame(x, y, w, h, GREY)
    c.rect(x + 3, y + 3, w - 6, h - 6, PANEL_MID)
    c.frame(x + 3, y + 3, w - 6, h - 6, GREY)
    c.rect(x + 3, y + h // 2 - 2, w - 6, 4, ORANGE)
    c.rect(x + w // 2 - 3, y + h // 2 - 1, 6, 2, NAVY)


def draw_trash(c: Canvas, x: int, y: int) -> None:
    """Trash can."""
    c.rect(x + 3, y + 4, 12, 14, GREY_DARK)
    c.rect(x + 2, y + 2, 14, 3, GREY)
    c.vline(x + 6, y + 6, 10, PANEL_MID)
    c.vline(x + 9, y + 6, 10, PANEL_MID)


def draw_shadow(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    """Bayangan bulat lembut di bawah karakter/furnitur."""
    c.rect(x, y, w, h, (0x05, 0x04, 0x0A, 90))


def draw_console(c: Canvas, x: int, y: int, w: int, h: int, screen=CYAN) -> None:
    """Konsol kapal: body, layar miring, deretan tombol."""
    c.rect(x, y + 10, w, h - 10, PANEL)
    c.frame(x, y + 10, w, h - 10, GREY)
    c.rect(x + 2, y, w - 4, 11, GREY)
    c.rect(x + 4, y + 2, w - 8, 7, screen)
    for i in range(5):
        c.set(x + 4 + i * 4, y + 14, GREEN if i % 2 == 0 else RED)


def draw_screen(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    """Layar dinding (dinding + display)."""
    t_wall(Canvas(w, h), 0, 0, front=False)
    c.rect(x, y, w, h, NAVY)
    c.frame(x, y, w, h, GREY)
    c.rect(x + 2, y + 2, w - 4, h - 4, NAVY_DEEP)
    for i in range(0, w - 6, 6):
        c.hline(x + 4 + i, y + 5 + (i % 5), w - 8 - i, CYAN)
    c.rect(x + 3, y + h - 5, w - 6, 2, ORANGE)


def draw_table(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y, w, h, PANEL)
    c.frame(x, y, w, h, GREY)
    c.hline(x + 1, y + 1, w - 2, WHITE)
    c.rect(x + 2, y + h, 3, 4, GREY)
    c.rect(x + w - 5, y + h, 3, 4, GREY)


def draw_holo(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    """Meja holo."""
    c.rect(x + 4, y + h - 10, w - 8, 6, GREY)
    c.rect(x + 4, y + h - 10, w - 8, 2, GREY_DARK)
    c.circle(x + w / 2, y + h / 2 - 4, 15, CYAN_DEEP)
    c.circle(x + w / 2, y + h / 2 - 4, 12, DEEP_CYAN)
    c.circle(x + w / 2, y + h / 2 - 4, 7, PALE_CYAN)
    for i in range(8):
        a = i * math.pi / 4
        c.set(int(x + w / 2 + math.cos(a) * 17), int(y + h / 2 - 4 + math.sin(a) * 11), CYAN)


def draw_sofa(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y + 10, w, h - 10, NAVY)
    c.frame(x, y + 10, w, h - 10, NAVY_DEEP)
    c.rect(x, y, 10, 12, NAVY)
    c.rect(x + w - 10, y, 10, 12, NAVY)
    c.frame(x, y, 10, 12, NAVY_DEEP)
    c.frame(x + w - 10, y, 10, 12, NAVY_DEEP)
    c.rect(x + 12, y + 12, w - 24, 7, DEEP_CYAN)
    c.hline(x + 1, y + h - 4, w - 2, ORANGE)


def draw_podium(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x + 2, y + 4, w - 4, h - 4, PANEL)
    c.frame(x + 2, y + 4, w - 4, h - 4, GREY)
    c.rect(x, y, w, 5, NAVY)
    c.hline(x, y, w, CYAN)
    c.rect(x + 4, y + 9, w - 8, 6, CYAN)


def draw_stove(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y, w, h, PANEL)
    c.frame(x, y, w, h, GREY)
    c.rect(x + 3, y + 3, w - 6, h - 11, NAVY)
    for i in range(2):
        c.circle(x + 9 + i * 14, y + 10, 6, (0x24, 0x30, 0x55))
        c.circle(x + 9 + i * 14, y + 10, 4, ORANGE)
        c.circle(x + 9 + i * 14, y + 10, 2, YELLOW)
    c.rect(x + 3, y + h - 7, w - 6, 5, GREY)
    c.hline(x + 3, y + h - 7, w - 6, PANEL_MID)


def draw_reactor(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y, w, h, PANEL_MID)
    c.frame(x, y, w, h, GREY)
    c.circle(x + w / 2, y + h / 2, min(w, h) / 2 - 3, NAVY)
    c.circle(x + w / 2, y + h / 2, min(w, h) / 2 - 5, CYAN_DEEP)
    c.circle(x + w / 2, y + h / 2, min(w, h) / 2 - 9, CYAN)
    c.circle(x + w / 2, y + h / 2, min(w, h) / 2 - 13, PALE_CYAN)
    for i in range(6):
        a = i * math.pi / 3
        c.set(int(x + w / 2 + math.cos(a) * (min(w, h) / 2 - 3)), int(y + h / 2 + math.sin(a) * (min(w, h) / 2 - 3)), ORANGE)


def draw_pipes(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y, w, h, PANEL_DARK)
    for i in range(0, w, 8):
        c.rect(x + i, y, 6, h, GREY)
        c.hline(x + i, y + 3, 6, PANEL_MID)
    c.rect(x, y + h // 2, w, 4, NAVY)
    c.set(x + 3, y + h // 2 + 1, ORANGE)


def draw_mirror(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y, w, h, PANEL)
    c.frame(x, y, w, h, GREY)
    c.rect(x + 2, y + 2, w - 4, h - 4, PALE_CYAN)
    c.hline(x + 3, y + 3, w - 6, WHITE)


def draw_shower(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y, w, h, PANEL)
    c.frame(x, y, w, h, GREY)
    c.rect(x + 2, y + 2, 3, h - 4, CYAN)
    c.rect(x + w - 5, y + 2, 3, h - 4, CYAN)
    for i in range(5):
        c.hline(x + 7, y + 6 + i * 5, w - 14, PALE_CYAN)


def draw_sink(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y, w, h, PANEL)
    c.frame(x, y, w, h, GREY)
    c.rect(x + 2, y + 2, w - 4, h - 6, PANEL_MID)
    c.rect(x + w // 2 - 2, y - 6, 3, 7, GREY)
    c.rect(x + w // 2 - 5, y - 8, 8, 3, GREY)


def draw_window(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    """Jendela porthole: bingkai + kaca bintang."""
    c.rect(x, y, w, h, PANEL_MID)
    c.frame(x, y, w, h, GREY)
    cx = x + w / 2
    cy = y + h / 2
    r = min(w, h) / 2 - 3
    c.circle(cx, cy, r, GREY)
    c.circle(cx, cy, r - 1, NAVY)
    c.circle(cx, cy, r - 2, STAR)
    for (dx, dy) in ((-4, -3), (2, -5), (5, 0), (-2, 4), (3, 4)):
        c.set(int(cx) + dx, int(cy) + dy, WHITE)


# (nama, lebar, tinggi, drawer)
PROPS: list[tuple[str, int, int, object]] = [
    ("bed_a", 48, 64, lambda c: draw_bed(c, 0, 0, 48, 64)),
    ("bunk_a", 48, 64, lambda c: draw_bed(c, 0, 0, 48, 64, blanket=RED_DARK)),
    ("desk_small", 48, 40, lambda c: draw_desk(c, 0, 0, 48, 40)),
    ("chair_a", 24, 32, lambda c: draw_chair(c, 0, 0)),
    ("office_chair", 24, 32, lambda c: draw_chair(c, 0, 0)),
    ("nightstand", 20, 16, lambda c: draw_nightstand(c, 0, 0)),
    ("locker_a", 32, 64, lambda c: draw_locker(c, 0, 0, 32, 64)),
    ("wardrobe", 32, 64, lambda c: draw_locker(c, 0, 0, 32, 64)),
    ("rug_a", 48, 32, lambda c: draw_rug(c, 0, 0, 48, 32)),
    ("photo_rack", 32, 16, lambda c: draw_shelf(c, 0, 0, 32, 16)),
    ("spice_rack", 32, 16, lambda c: draw_shelf(c, 0, 0, 32, 16)),
    ("shelf_a", 32, 16, lambda c: draw_shelf(c, 0, 0, 32, 16)),
    ("wall_lamp", 16, 16, lambda c: draw_wall_lamp(c, 0, 0)),
    ("lamp_floor", 16, 32, lambda c: draw_desk_lamp(c, 0, 0)),
    ("hazard_lamp", 16, 16, lambda c: draw_wall_lamp(c, 0, 0)),
    ("light_bar", 48, 8, lambda c: draw_light_bar(c, 0, 0, 48)),
    ("plant_a", 16, 26, lambda c: draw_plant(c, 0, 0)),
    ("crate_a", 32, 32, lambda c: draw_crate(c, 0, 0, 32, 32)),
    ("trash_a", 16, 20, lambda c: draw_trash(c, 0, 0)),
    ("table_a", 48, 24, lambda c: draw_table(c, 0, 0, 48, 24)),
    ("table_low", 32, 16, lambda c: draw_table(c, 0, 0, 32, 16)),
    ("dining_table", 48, 32, lambda c: draw_table(c, 0, 0, 48, 32)),
    ("workbench", 48, 24, lambda c: draw_table(c, 0, 0, 48, 24)),
    ("holo_table", 64, 48, lambda c: draw_holo(c, 0, 0, 64, 48)),
    ("sofa_a", 64, 32, lambda c: draw_sofa(c, 0, 0, 64, 32)),
    ("podium", 24, 24, lambda c: draw_podium(c, 0, 0, 24, 24)),
    ("pilot_chair", 24, 32, lambda c: draw_chair(c, 0, 0)),
    ("console_a", 48, 48, lambda c: draw_console(c, 0, 0, 48, 48)),
    ("console_nav", 48, 48, lambda c: draw_console(c, 0, 0, 48, 48, screen=PALE_CYAN)),
    ("console_radar", 48, 48, lambda c: draw_console(c, 0, 0, 48, 48, screen=LEAF2)),
    ("console_status", 48, 48, lambda c: draw_console(c, 0, 0, 48, 48, screen=YELLOW)),
    ("cargo_console", 48, 48, lambda c: draw_console(c, 0, 0, 48, 48, screen=ORANGE)),
    ("game_console", 32, 32, lambda c: draw_console(c, 0, 0, 32, 32)),
    ("wall_screen", 48, 32, lambda c: draw_screen(c, 0, 0, 48, 32)),
    ("board_mission", 48, 32, lambda c: draw_screen(c, 0, 0, 48, 32)),
    ("stove", 48, 32, lambda c: draw_stove(c, 0, 0, 48, 32)),
    ("fridge", 32, 64, lambda c: draw_locker(c, 0, 0, 32, 64)),
    ("reactor", 48, 48, lambda c: draw_reactor(c, 0, 0, 48, 48)),
    ("panel_fuel", 32, 32, lambda c: draw_console(c, 0, 0, 32, 32, screen=ORANGE)),
    ("panel_oxygen", 32, 32, lambda c: draw_console(c, 0, 0, 32, 32, screen=CYAN)),
    ("panel_hull", 32, 32, lambda c: draw_console(c, 0, 0, 32, 32, screen=PANEL)),
    ("upgrade_bench", 48, 40, lambda c: (draw_table(c, 0, 8, 48, 24), draw_console(c, 8, 0, 32, 16, screen=ORANGE))),
    ("pipes_a", 48, 16, lambda c: draw_pipes(c, 0, 0, 48, 16)),
    ("mirror", 24, 32, lambda c: draw_mirror(c, 0, 0, 24, 32)),
    ("shower", 24, 48, lambda c: draw_shower(c, 0, 0, 24, 48)),
    ("sink", 24, 20, lambda c: draw_sink(c, 0, 0, 24, 20)),
    ("window_small", 32, 32, lambda c: draw_window(c, 0, 0, 32, 32)),
    ("window_cockpit", 64, 32, lambda c: draw_window(c, 0, 0, 64, 32)),
    ("shadow_blob", 16, 8, lambda c: draw_shadow(c, 0, 0, 16, 8)),
]


def build_props(out_dir: Path) -> None:
    made = 0
    for name, w, h, drawer in PROPS:
        c = Canvas(w, h)
        drawer(c)
        c.save(out_dir / f"{name}.png")
        made += 1
    print(f"OK: {made} prop dibuat di {out_dir}")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out-dir", default=str(ROOT / "assets" / "art"))
    args = ap.parse_args()
    out = Path(args.out_dir)
    build_tileset(out / "tiles" / "ship" / "tileset_ship.png")
    build_props(out / "props" / "ship")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
