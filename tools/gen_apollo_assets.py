#!/usr/bin/env python3
"""gen_apollo_assets.py: buat tileset & prop kapal bergaya "Apollo-Era NASA"
(panel putih/abu, jahitan navy, strip oranye+merah, pintu geser hazard, porthole).

Referensi visual: gambar "2D ORTHOGRAPHIC SPACESHIP TILESET & BEDROOM PROPS"
(dikirim pengguna). Gambar itu adalah mockup berlabel, jadi tile & prop di sini
dibuat ulang bersih sebagai pixel art (bukan potongan JPEG).

Output:
  assets/art/tiles/ship/tileset_ship.png   (64x32 = 4 kolom x 2 baris sel 16x16)
  assets/art/props/ship/<prop>.png
"""

from __future__ import annotations

import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import png_io  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
TILE = 16

# --- palet Apollo/NASA (referensi gambar) ---
# Semua warna langsung diambil dari palet starclan_50 (tools/palettes/starclan_50.hex)
# supaya aset lolos audit_palette tanpa perlu quantize ulang.
PANEL = (0xEE, 0xF3, 0xFB)        # panel putih kebiruan
PANEL_MID = (0xC8, 0xD6, 0xEE)    # panel tengah
PANEL_DARK = (0x8E, 0xA4, 0xCC)   # panel gelap / paku
NAVY = (0x24, 0x30, 0x55)         # pita navy atas
NAVY_DEEP = (0x15, 0x1D, 0x36)    # sisi dalam pintu
ORANGE = (0xF0, 0xAA, 0x2F)       # strip oranye
RED = (0xC4, 0x41, 0x3F)          # strip merah
YELLOW = (0xFF, 0xD8, 0x6B)       # hazard kuning
CYAN = (0x5F, 0xE0, 0xE0)         # layar / holo
GREEN = (0x66, 0xB8, 0x5A)        # tombol hijau
WHITE = (0xF5, 0xF1, 0xE8)        # putih hangat
STAR = (0x0B, 0x10, 0x20)         # ruang luar angkasa
GREY = (0x5B, 0x72, 0xA3)         # frameabu
BROWN = (0x61, 0x3A, 0x26)        # coklat tua
WOOD = (0x8F, 0x5A, 0x36)         # kayu meja
GREEN_LEAF = (0x34, 0x85, 0x3F)
GREEN_LEAF2 = (0xA6, 0xDC, 0x7D)
POT = (0xB1, 0x7C, 0x58)
RED_DARK = (0x7C, 0x22, 0x30)
DEEP_BLUE = (0x3A, 0x4B, 0x78)
HOLO_MID = (0x0F, 0x61, 0x76)
HOLO_BRIGHT = (0x1F, 0xA3, 0xB5)
HOLO_PALE = (0xB6, 0xFB, 0xF3)
LAMP_GLOW = (0xFF, 0xF0, 0xB8)
SCREEN_DARK = (0x15, 0x1D, 0x36)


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
                elif not filled and abs(d - r) <= 0.9:
                    self.set(xx, yy, c)

    def speckle(self, x: int, y: int, w: int, h: int, c, step: int = 4) -> None:
        for yy in range(y, y + h, step):
            for xx in range(x, x + w, step):
                self.set(xx, yy, c)

    def save(self, path: Path) -> None:
        path.parent.mkdir(parents=True, exist_ok=True)
        png_io.write_png(path, self.w, self.h, self.px)


# ---------------------------------------------------------------- tiles
def floor_panel(c: Canvas, ox: int, oy: int, variant: int) -> None:
    """Panel lantai putih dengan jahitan navy + paku + garis detail."""
    c.rect(ox, oy, TILE, TILE, PANEL)
    # jahitan
    c.hline(ox, oy, TILE, PANEL_MID)
    c.vline(ox, oy, TILE, PANEL_MID)
    c.hline(ox, oy + TILE - 1, TILE, PANEL_MID)
    c.vline(ox + TILE - 1, oy, TILE, PANEL_MID)
    # paku sudut
    for (dx, dy) in ((2, 2), (TILE - 3, 2), (2, TILE - 3), (TILE - 3, TILE - 3)):
        c.set(ox + dx, oy + dy, PANEL_DARK)
    if variant == 0:
        # panel terbelah dua dengan garis tengah
        c.vline(ox + TILE // 2, oy + 2, TILE - 4, PANEL_MID)
    else:
        # garis detail + bayangan lembut
        c.hline(ox + 2, oy + TILE // 2, TILE - 4, PANEL_MID)
        c.hline(ox + 2, oy + TILE // 2 + 1, TILE - 4, PANEL)


def floor_vent(c: Canvas, ox: int, oy: int) -> None:
    floor_panel(c, ox, oy, 1)
    c.rect(ox + 3, oy + 4, TILE - 6, TILE - 8, PANEL_MID)
    c.frame(ox + 3, oy + 4, TILE - 6, TILE - 8, PANEL_DARK)
    for i in range(5):
        c.hline(ox + 4, oy + 5 + i * 2, TILE - 8, PANEL_DARK)


def floor_hazard(c: Canvas, ox: int, oy: int) -> None:
    """Pita hazard oranye/kuning diagonal (referensi: pita oranye-merah)."""
    c.rect(ox, oy, TILE, TILE, PANEL)
    for i in range(-TILE, TILE * 2, 4):
        for j in range(TILE):
            if 0 <= i + j < TILE:
                c.set(ox + i + j, oy + j, ORANGE if (i + j) % 8 < 4 else YELLOW)
    c.hline(ox, oy, TILE, PANEL_MID)
    c.hline(ox, oy + TILE - 1, TILE, PANEL_MID)


def wall_panel(c: Canvas, ox: int, oy: int, front: bool, corner: bool = False) -> None:
    """Dinding: panel putih + pita navy atas + strip oranye & merah."""
    c.rect(ox, oy, TILE, TILE, PANEL)
    # pita navy atas
    c.rect(ox, oy, TILE, 4, NAVY)
    c.hline(ox, oy + 4, TILE, NAVY_DEEP)
    # strip oranye + merah
    c.hline(ox, oy + 6, TILE, ORANGE)
    c.hline(ox, oy + 7, TILE, RED)
    # panel bawah + paku
    c.hline(ox, oy + TILE - 1, TILE, PANEL_MID)
    c.vline(ox, oy + 5, TILE - 5, PANEL_MID)
    c.vline(ox + TILE - 1, oy + 5, TILE - 5, PANEL_MID)
    for dx in (3, TILE - 4):
        c.set(ox + dx, oy + 10, PANEL_DARK)
        c.set(ox + dx, oy + TILE - 3, PANEL_DARK)
    if front:
        # sisi bawah lebih gelap (dinding depan)
        c.rect(ox, oy + TILE - 3, TILE, 3, PANEL_MID)
        c.hline(ox, oy + TILE - 3, TILE, PANEL_DARK)
    if corner:
        c.rect(ox, oy, 2, TILE, NAVY)
        c.rect(ox, oy, TILE, 2, NAVY)


def door_tile(c: Canvas, ox: int, oy: int, open_: bool) -> None:
    """Pintu geser: bingkai abu + hazard kuning-hitam + panel kontrol."""
    c.rect(ox, oy, TILE, TILE, NAVY)
    c.rect(ox + 1, oy + 1, TILE - 2, TILE - 2, PANEL_DARK)
    if open_:
        # pintu terbuka: celah gelap + panel geser ke samping
        c.rect(ox + 3, oy + 2, TILE - 6, TILE - 4, NAVY_DEEP)
        c.rect(ox + 1, oy + 2, 2, TILE - 4, PANEL_MID)
        c.set(ox + 2, oy + 4, GREEN)
    else:
        # pintu tertutup: hazard diagonal di tengah
        c.rect(ox + 2, oy + 2, TILE - 4, TILE - 4, PANEL)
        for i in range(-TILE, TILE * 2, 4):
            for j in range(TILE):
                if 0 <= i + j < TILE and 2 <= i + j + 0 < TILE:
                    xx = ox + 2 + (i + j)
                    yy = oy + 2 + j
                    if ox + 2 <= xx < ox + TILE - 2:
                        c.set(xx, yy, YELLOW if (i + j) % 8 < 4 else NAVY)
        # panel kontrol kanan
        c.rect(ox + TILE - 4, oy + 3, 2, 3, NAVY)
        c.set(ox + TILE - 3, oy + 4, GREEN)


def void_tile(c: Canvas, ox: int, oy: int) -> None:
    c.rect(ox, oy, TILE, TILE, NAVY_DEEP)
    for i in range(0, TILE, 4):
        for j in range(0, TILE, 4):
            if (i + j) % 8 == 0:
                c.set(ox + i, oy + j, NAVY)


def build_tileset(path: Path) -> None:
    c = Canvas(64, 32)
    # baris 0: floor_a, floor_b, wall_top, wall_front
    floor_panel(c, 0, 0, 0)
    floor_panel(c, 16, 0, 1)
    wall_panel(c, 32, 0, front=False)
    wall_panel(c, 48, 0, front=True)
    # baris 1: wall_corner, door_closed, door_open, void
    wall_panel(c, 0, 16, front=False, corner=True)
    door_tile(c, 16, 16, open_=False)
    door_tile(c, 32, 16, open_=True)
    void_tile(c, 48, 16)
    c.save(path)
    print(f"OK: {path} (64x32)")


# ---------------------------------------------------------------- props
def prop_base(w: int, h: int) -> Canvas:
    return Canvas(w, h)


def draw_bed(c: Canvas, x: int, y: int, w: int, h: int, blanket=NAVY) -> None:
    """Kasur bunk: bingkai putih, bantal, selimut + strip oranye/merah."""
    c.rect(x, y, w, h, PANEL_MID)
    c.frame(x, y, w, h, GREY)
    # kasur
    c.rect(x + 1, y + 1, w - 2, h - 2, WHITE)
    # bantal
    c.rect(x + 2, y + 2, w - 4, 5, PANEL)
    c.frame(x + 2, y + 2, w - 4, 5, PANEL_DARK)
    # selimut
    by = y + 8
    c.rect(x + 1, by, w - 2, h - by - 1, blanket)
    c.hline(x + 1, by, w - 2, PANEL_DARK)
    # strip khas
    c.hline(x + 1, by + 4, w - 2, ORANGE)
    c.hline(x + 1, by + 5, w - 2, RED)
    # kaki tempat tidur
    for xx in (x + 1, x + w - 3):
        c.rect(xx, y + h - 3, 2, 2, GREY)


def draw_desk(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y, w, 4, WOOD)
    c.hline(x, y, w, PANEL_MID)
    c.rect(x + 1, y + 4, w - 2, h - 4, PANEL_DARK)
    c.rect(x + 2, y + 5, 2, h - 7, GREY)
    c.rect(x + w - 4, y + 5, 2, h - 7, GREY)


def draw_computer(c: Canvas, x: int, y: int) -> None:
    c.rect(x, y, 12, 10, GREY)
    c.frame(x, y, 12, 10, PANEL_DARK)
    c.rect(x + 1, y + 1, 10, 7, CYAN)
    c.rect(x + 4, y + 10, 4, 2, GREY)


def draw_chair(c: Canvas, x: int, y: int) -> None:
    c.rect(x + 3, y, 10, 8, NAVY)
    c.frame(x + 3, y, 10, 8, PANEL_DARK)
    c.rect(x + 4, y + 8, 8, 3, NAVY)
    c.rect(x + 6, y + 11, 2, 5, GREY)
    c.rect(x + 3, y + 15, 10, 2, GREY)


def draw_locker(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y, w, h, PANEL)
    c.frame(x, y, w, h, GREY)
    c.vline(x + w // 2, y, h, PANEL_DARK)
    for yy in (y + 4, y + h - 6):
        c.rect(x + 3, yy, 4, 3, PANEL_MID)
        c.rect(x + w - 7, yy, 4, 3, PANEL_MID)
        c.set(x + 5, yy + 1, NAVY)
        c.set(x + w - 5, yy + 1, NAVY)
    c.rect(x + 2, y + 2, w - 4, 2, ORANGE)


def draw_plant(c: Canvas, x: int, y: int) -> None:
    c.rect(x + 4, y + 8, 6, 7, POT)
    c.rect(x + 3, y + 7, 8, 2, BROWN)
    for dx, dy, r in ((5, 3, 3), (2, 5, 3), (8, 5, 3), (6, 1, 2)):
        c.circle(x + dx, y + dy, r, GREEN_LEAF)
    c.circle(x + 5, y + 2, 1.4, GREEN_LEAF2)
    c.circle(x + 2, y + 4, 1.2, GREEN_LEAF2)


def draw_lamp(c: Canvas, x: int, y: int) -> None:
    c.circle(x + 6, y + 6, 4, LAMP_GLOW)
    c.circle(x + 6, y + 6, 2, WHITE)
    c.rect(x + 5, y + 10, 3, 4, GREY)


def draw_crate(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y, w, h, PANEL_MID)
    c.frame(x, y, w, h, GREY)
    c.rect(x + 2, y + 2, w - 4, h - 4, PANEL)
    c.frame(x + 2, y + 2, w - 4, h - 4, PANEL_DARK)
    c.hline(x + 2, y + h // 2, w - 4, YELLOW)
    c.vline(x + w // 2, y + 2, h - 4, PANEL_DARK)


def draw_console(c: Canvas, x: int, y: int, w: int, h: int, screen=CYAN) -> None:
    """Konsol kapal: body abu, layar miring, deretan tombol."""
    c.rect(x, y + 6, w, h - 6, PANEL_DARK)
    c.frame(x, y + 6, w, h - 6, GREY)
    c.rect(x + 2, y + 2, w - 4, 6, GREY)
    c.rect(x + 3, y + 3, w - 6, 4, screen)
    for i in range(4):
        c.set(x + 3 + i * 3, y + 8, GREEN if i % 2 == 0 else RED)


def draw_screen(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    """Layar dinding."""
    c.rect(x, y, w, h, NAVY)
    c.frame(x, y, w, h, GREY)
    c.rect(x + 1, y + 1, w - 2, h - 2, NAVY_DEEP)
    for i in range(0, w - 2, 3):
        c.hline(x + 1 + i, y + 2 + (i % 3), w - 2 - i, CYAN)
    c.rect(x + 2, y + h - 3, w - 4, 1, ORANGE)


def draw_table(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y, w, h, PANEL)
    c.frame(x, y, w, h, GREY)
    c.hline(x + 1, y + 1, w - 2, WHITE)
    c.rect(x + 2, y + h, 2, 3, GREY)
    c.rect(x + w - 4, y + h, 2, 3, GREY)


def draw_reactor(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    """Inti daya: silinder besar + cincin oranye + core cyan."""
    c.rect(x, y, w, h, PANEL_MID)
    c.frame(x, y, w, h, GREY)
    c.circle(x + w / 2, y + h / 2, min(w, h) / 2 - 3, NAVY)
    c.circle(x + w / 2, y + h / 2, min(w, h) / 2 - 5, DEEP_BLUE)
    c.circle(x + w / 2, y + h / 2, min(w, h) / 2 - 8, CYAN)
    c.circle(x + w / 2, y + h / 2, min(w, h) / 2 - 11, WHITE)
    for i in range(6):
        a = i * math.pi / 3
        c.set(int(x + w / 2 + math.cos(a) * (min(w, h) / 2 - 3)), int(y + h / 2 + math.sin(a) * (min(w, h) / 2 - 3)), ORANGE)


def draw_pipes(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y, w, h, PANEL_DARK)
    for i in range(0, w, 4):
        c.rect(x + i, y, 3, h, GREY)
        c.hline(x + i, y + 2, 3, PANEL_MID)
    c.rect(x, y + h // 2, w, 2, NAVY)
    c.set(x + 2, y + h // 2 + 1, ORANGE)


def draw_mirror(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y, w, h, PANEL)
    c.frame(x, y, w, h, GREY)
    c.rect(x + 1, y + 1, w - 2, h - 2, PANEL)
    c.hline(x + 2, y + 2, w - 4, WHITE)


def draw_shower(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y, w, h, PANEL)
    c.frame(x, y, w, h, GREY)
    c.rect(x + 1, y + 1, 2, h - 2, CYAN)
    c.rect(x + w - 3, y + 1, 2, h - 2, CYAN)
    for i in range(3):
        c.hline(x + 4, y + 4 + i * 3, w - 8, HOLO_PALE)


def draw_sink(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y, w, h, PANEL)
    c.frame(x, y, w, h, GREY)
    c.rect(x + 1, y + 1, w - 2, h - 3, PANEL_MID)
    c.rect(x + w // 2 - 1, y - 3, 2, 4, GREY)
    c.rect(x + w // 2 - 3, y - 4, 6, 2, GREY)


def draw_rug(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y, w, h, NAVY)
    c.frame(x, y, w, h, ORANGE)
    c.frame(x + 1, y + 1, w - 2, h - 2, RED)
    c.rect(x + 3, y + 3, w - 6, h - 6, NAVY)


def draw_shelf(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y, w, h, PANEL)
    c.frame(x, y, w, h, GREY)
    for r in range(3):
        yy = y + 2 + r * (h - 4) // 3
        c.hline(x + 1, yy, w - 2, GREY)
        for i in range(4):
            c.rect(x + 2 + i * 3, yy - 3, 2, 3, [RED, ORANGE, CYAN, WOOD][i])


def build_props(out_dir: Path) -> None:
    """Daftar prop: nama -> (drawer, ukuran)."""
    made = 0

    def emit(name: str, w: int, h: int, drawer) -> None:
        nonlocal made
        c = prop_base(w, h)
        drawer(c)
        c.save(out_dir / f"{name}.png")
        made += 1

    # --- kamar & ruang tinggal ---
    emit("bed_a", 32, 48, lambda c: draw_bed(c, 0, 0, 32, 48))
    emit("bunk_a", 32, 48, lambda c: draw_bed(c, 0, 0, 32, 48, blanket=RED_DARK))
    emit("locker_a", 16, 32, lambda c: draw_locker(c, 0, 0, 16, 32))
    emit("wardrobe", 16, 32, lambda c: draw_locker(c, 0, 0, 16, 32))
    emit("chair_a", 16, 16, lambda c: draw_chair(c, 0, 0))
    emit("table_a", 32, 16, lambda c: draw_table(c, 0, 0, 32, 16))
    emit("desk_small", 32, 24, lambda c: (draw_desk(c, 0, 0, 32, 14), draw_computer(c, 8, 0)))
    emit("nightstand", 16, 16, lambda c: (draw_locker(c, 0, 0, 16, 16), c.rect(4, 3, 8, 3, WOOD)))
    emit("rug_a", 32, 16, lambda c: draw_rug(c, 0, 0, 32, 16))
    emit("photo_rack", 16, 16, lambda c: draw_shelf(c, 0, 0, 16, 16))
    emit("window_small", 16, 16, lambda c: draw_window(c, 0, 0, 16, 16))
    emit("window_cockpit", 64, 16, lambda c: draw_window(c, 0, 0, 64, 16, big=True))
    emit("mirror", 16, 24, lambda c: draw_mirror(c, 0, 0, 16, 24))

    # --- konsol & layar ---
    emit("console_a", 32, 32, lambda c: draw_console(c, 0, 0, 32, 32))
    emit("console_nav", 32, 32, lambda c: draw_console(c, 0, 0, 32, 32, screen=CYAN))
    emit("console_radar", 32, 32, lambda c: draw_console(c, 0, 0, 32, 32, screen=GREEN_LEAF2))
    emit("console_status", 32, 32, lambda c: draw_console(c, 0, 0, 32, 32, screen=YELLOW))
    emit("wall_screen", 32, 24, lambda c: draw_screen(c, 0, 0, 32, 24))
    emit("board_mission", 32, 24, lambda c: draw_screen(c, 0, 0, 32, 24))
    emit("game_console", 32, 24, lambda c: draw_console(c, 0, 0, 32, 24))
    emit("cargo_console", 32, 32, lambda c: draw_console(c, 0, 0, 32, 32, screen=YELLOW))

    # --- meja & kursi rapat ---
    emit("holo_table", 64, 32, lambda c: draw_holo(c, 0, 0, 64, 32))
    emit("dining_table", 32, 24, lambda c: draw_table(c, 0, 0, 32, 24))
    emit("table_low", 32, 16, lambda c: draw_table(c, 0, 0, 32, 16))
    emit("sofa_a", 48, 32, lambda c: draw_sofa(c, 0, 0, 48, 32))
    emit("podium", 16, 16, lambda c: draw_podium(c, 0, 0, 16, 16))
    emit("pilot_chair", 16, 16, lambda c: draw_chair(c, 0, 0))

    # --- dapur ---
    emit("stove", 32, 24, lambda c: draw_stove(c, 0, 0, 32, 24))
    emit("fridge", 16, 32, lambda c: draw_locker(c, 0, 0, 16, 32))
    emit("spice_rack", 16, 16, lambda c: draw_shelf(c, 0, 0, 16, 16))

    # --- mesin ---
    emit("reactor", 32, 32, lambda c: draw_reactor(c, 0, 0, 32, 32))
    emit("panel_fuel", 16, 16, lambda c: draw_console(c, 0, 0, 16, 16, screen=ORANGE))
    emit("panel_oxygen", 16, 16, lambda c: draw_console(c, 0, 0, 16, 16, screen=CYAN))
    emit("panel_hull", 16, 16, lambda c: draw_console(c, 0, 0, 16, 16, screen=PANEL))
    emit("workbench", 32, 16, lambda c: draw_table(c, 0, 0, 32, 16))
    emit("upgrade_bench", 32, 24, lambda c: (draw_table(c, 0, 0, 32, 16), draw_console(c, 4, 0, 24, 16, screen=ORANGE)))
    emit("pipes_a", 32, 16, lambda c: draw_pipes(c, 0, 0, 32, 16))
    emit("hazard_lamp", 16, 16, lambda c: draw_lamp(c, 0, 0))

    # --- lain-lain ---
    emit("plant_a", 16, 16, lambda c: draw_plant(c, 0, 0))
    emit("lamp_floor", 16, 16, lambda c: draw_lamp(c, 0, 0))
    emit("crate_a", 32, 32, lambda c: draw_crate(c, 0, 0, 32, 32))
    emit("shelf_a", 32, 16, lambda c: draw_shelf(c, 0, 0, 32, 16))
    emit("shower", 16, 32, lambda c: draw_shower(c, 0, 0, 16, 32))
    emit("sink", 16, 16, lambda c: draw_sink(c, 0, 0, 16, 16))
    print(f"OK: {made} prop dibuat di {out_dir}")


def draw_window(c: Canvas, x: int, y: int, w: int, h: int, big: bool = False) -> None:
    """Jendela porthole: bingkai abu + kaca + bintang."""
    c.rect(x, y, w, h, PANEL_MID)
    c.frame(x, y, w, h, GREY)
    if big:
        cx, cy, r = x + w // 2, y + h // 2, min(w, h) // 2 - 2
    else:
        cx, cy, r = x + w // 2, y + h // 2, min(w, h) // 2 - 2
    c.circle(cx, cy, r, GREY)
    c.circle(cx, cy, r - 1, NAVY)
    c.circle(cx, cy, r - 2, STAR)
    for (dx, dy) in ((-2, -2), (1, -3), (3, 0), (-3, 1), (2, 2), (-1, 3)):
        c.set(cx + dx, cy + dy, WHITE)
    c.circle(cx, cy, r - 3, NAVY_DEEP)


def draw_holo(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    """Meja holo: alas bundar + proyeksi cyan."""
    c.ellipse_row = None  # placeholder attr (tidak dipakai)
    c.rect(x + 2, y + h - 8, w - 4, 4, GREY)
    c.rect(x + 2, y + h - 8, w - 4, 1, PANEL_DARK)
    c.circle(x + w / 2, y + h / 2 - 3, 12, HOLO_MID)
    c.circle(x + w / 2, y + h / 2 - 3, 9, HOLO_BRIGHT)
    c.circle(x + w / 2, y + h / 2 - 3, 5, HOLO_PALE)
    for i in range(8):
        a = i * math.pi / 4
        c.set(int(x + w / 2 + math.cos(a) * 14), int(y + h / 2 - 3 + math.sin(a) * 9), CYAN)


def draw_sofa(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y + 6, w, h - 6, NAVY)
    c.frame(x, y + 6, w, h - 6, PANEL_DARK)
    c.rect(x, y, 8, 8, NAVY)
    c.rect(x + w - 8, y, 8, 8, NAVY)
    c.frame(x, y, 8, 8, PANEL_DARK)
    c.frame(x + w - 8, y, 8, 8, PANEL_DARK)
    c.rect(x + 9, y + 7, w - 18, 5, NAVY)
    c.hline(x + 1, y + h - 3, w - 2, ORANGE)


def draw_podium(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x + 1, y + 2, w - 2, h - 2, PANEL)
    c.frame(x + 1, y + 2, w - 2, h - 2, GREY)
    c.rect(x, y, w, 3, NAVY)
    c.hline(x, y, w, CYAN)
    c.rect(x + 3, y + 6, w - 6, 4, CYAN)


def draw_stove(c: Canvas, x: int, y: int, w: int, h: int) -> None:
    c.rect(x, y, w, h, PANEL)
    c.frame(x, y, w, h, GREY)
    c.rect(x + 2, y + 2, w - 4, h - 8, NAVY)
    for i in range(2):
        c.circle(x + 8 + i * 14, y + 8, 5, DEEP_BLUE)
        c.circle(x + 8 + i * 14, y + 8, 3, ORANGE)
        c.circle(x + 8 + i * 14, y + 8, 1, YELLOW)
    c.rect(x + 2, y + h - 5, w - 4, 3, GREY)
    c.hline(x + 2, y + h - 5, w - 4, PANEL_MID)


def main() -> int:
    import argparse
    ap = argparse.ArgumentParser()
    ap.add_argument("--out-dir", default=str(ROOT / "assets" / "art"))
    args = ap.parse_args()
    out = Path(args.out_dir)
    build_tileset(out / "tiles" / "ship" / "tileset_ship.png")
    build_props(out / "props" / "ship")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
