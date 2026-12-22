#!/usr/bin/env python3
"""gen_placeholders.py: buat placeholder pixel art deterministik (hanya warna starclan_50)
dari tools/placeholder_specs.json ke path katalog yang pack-nya 'placeholder'."""

from __future__ import annotations

import hashlib
import json
import math
import sys
from pathlib import Path
from typing import Dict, List, Sequence, Tuple

sys.path.insert(0, str(Path(__file__).resolve().parent))
import png_io  # noqa: E402
import stylize_pixelart as sty  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
SPECS_PATH = ROOT / "tools" / "placeholder_specs.json"
CATALOG_PATH = ROOT / "data" / "asset_catalog.json"
PALETTE_PATH = ROOT / "tools" / "palettes" / "starclan_50.hex"

RGBA = Tuple[int, int, int, int]
RGB = Tuple[int, int, int]


def _c(colors: Dict[str, str], key: str, fallback: str) -> RGBA:
    return png_io.hex_to_rgba(colors.get(key, fallback))


def _id_hash(item_id: str) -> int:
    return int(hashlib.sha256(item_id.encode("utf-8")).hexdigest()[:8], 16)


def _draw_tileset_ship(w: int, h: int, colors: Dict[str, str], _item_id: str) -> List[RGBA]:
    """Atlas 4x2 tile 16x16: floor_a, floor_b, wall_top, wall_front, wall_corner, door_closed, door_open, void."""
    px = png_io.new_canvas(w, h)
    dark = _c(colors, "dark", "0b1020")
    main = _c(colors, "main", "243055")
    accent = _c(colors, "accent", "3a4b78")
    steel = png_io.hex_to_rgba("5b72a3")
    trim = _c(colors, "trim", "1fa3b5")
    warm = _c(colors, "warm", "c8761f")
    deep = png_io.hex_to_rgba("151d36")

    def tile(col: int, row: int) -> Tuple[int, int]:
        return col * 16, row * 16

    # (0,0) floor_a: panel dek baja rapi
    x0, y0 = tile(0, 0)
    png_io.fill_rect(px, w, h, x0, y0, 16, 16, main)
    png_io.fill_rect(px, w, h, x0, y0, 16, 1, accent)
    png_io.fill_rect(px, w, h, x0, y0, 1, 16, accent)
    png_io.fill_rect(px, w, h, x0, y0 + 15, 16, 1, deep)
    png_io.fill_rect(px, w, h, x0 + 15, y0, 1, 16, deep)
    png_io.set_px(px, w, h, x0 + 2, y0 + 2, steel)
    png_io.set_px(px, w, h, x0 + 13, y0 + 13, deep)

    # (1,0) floor_b: panel dek dgn aksen garis
    x0, y0 = tile(1, 0)
    png_io.fill_rect(px, w, h, x0, y0, 16, 16, deep)
    png_io.fill_rect(px, w, h, x0 + 1, y0 + 1, 14, 14, main)
    png_io.fill_rect(px, w, h, x0 + 2, y0 + 7, 12, 2, accent)
    png_io.set_px(px, w, h, x0 + 3, y0 + 3, steel)
    png_io.set_px(px, w, h, x0 + 12, y0 + 3, steel)
    png_io.set_px(px, w, h, x0 + 3, y0 + 12, steel)
    png_io.set_px(px, w, h, x0 + 12, y0 + 12, steel)

    # (2,0) wall_top
    x0, y0 = tile(2, 0)
    png_io.fill_rect(px, w, h, x0, y0, 16, 16, dark)
    png_io.fill_rect(px, w, h, x0 + 1, y0 + 1, 14, 14, deep)
    png_io.fill_rect(px, w, h, x0 + 2, y0 + 12, 12, 2, accent)

    # (3,0) wall_front (sisi depan dinding berdimensi)
    x0, y0 = tile(3, 0)
    png_io.fill_rect(px, w, h, x0, y0, 16, 3, steel)
    png_io.fill_rect(px, w, h, x0, y0 + 3, 16, 9, accent)
    png_io.fill_rect(px, w, h, x0, y0 + 12, 16, 3, main)
    png_io.fill_rect(px, w, h, x0, y0 + 15, 16, 1, dark)
    png_io.fill_rect(px, w, h, x0 + 2, y0 + 6, 12, 1, trim)
    png_io.fill_rect(px, w, h, x0 + 2, y0 + 9, 4, 2, deep)
    png_io.fill_rect(px, w, h, x0 + 10, y0 + 9, 4, 2, deep)

    # (0,1) wall_corner
    x0, y0 = tile(0, 1)
    png_io.fill_rect(px, w, h, x0, y0, 16, 16, dark)
    png_io.fill_rect(px, w, h, x0 + 1, y0 + 1, 14, 14, deep)
    png_io.fill_rect(px, w, h, x0 + 2, y0 + 2, 12, 3, steel)
    png_io.fill_rect(px, w, h, x0 + 2, y0 + 5, 3, 9, accent)
    png_io.fill_rect(px, w, h, x0 + 11, y0 + 5, 3, 9, accent)

    # (1,1) door_closed
    x0, y0 = tile(1, 1)
    png_io.fill_rect(px, w, h, x0, y0, 16, 16, dark)
    png_io.fill_rect(px, w, h, x0 + 1, y0 + 1, 14, 14, accent)
    png_io.fill_rect(px, w, h, x0 + 7, y0 + 1, 2, 14, dark)
    png_io.fill_rect(px, w, h, x0 + 3, y0 + 4, 3, 2, warm)
    png_io.fill_rect(px, w, h, x0 + 10, y0 + 4, 3, 2, warm)
    png_io.fill_rect(px, w, h, x0 + 2, y0 + 13, 12, 1, steel)

    # (2,1) door_open
    x0, y0 = tile(2, 1)
    png_io.fill_rect(px, w, h, x0, y0, 16, 16, main)
    png_io.fill_rect(px, w, h, x0, y0, 2, 16, accent)
    png_io.fill_rect(px, w, h, x0 + 14, y0, 2, 16, accent)
    png_io.fill_rect(px, w, h, x0 + 2, y0 + 1, 12, 2, trim)
    png_io.fill_rect(px, w, h, x0 + 2, y0 + 14, 12, 2, deep)

    # (3,1) void
    x0, y0 = tile(3, 1)
    png_io.fill_rect(px, w, h, x0, y0, 16, 16, png_io.hex_to_rgba("090614"))
    png_io.set_px(px, w, h, x0 + 4, y0 + 5, png_io.hex_to_rgba("281b4d"))
    png_io.set_px(px, w, h, x0 + 11, y0 + 10, png_io.hex_to_rgba("3f2a78"))
    return px


def _draw_console(
    px: List[RGBA], w: int, h: int, main: RGBA, accent: RGBA, trim: RGBA, dark: RGBA, label: str
) -> None:
    """Konsol kokpit 32x32: badan bawah + layar miring dengan isi berbeda per jenis."""
    png_io.fill_rect(px, w, h, 2, 13, w - 4, h - 17, main)
    png_io.fill_rect(px, w, h, 4, 5, w - 8, 13, dark)
    png_io.fill_rect(px, w, h, 6, 7, w - 12, 9, accent)
    if label == "console_nav":
        for i in range(4):
            png_io.set_px(px, w, h, 8 + i * 5, 11 + (i % 2) * 2, dark)
    elif label == "console_radar":
        png_io.fill_rect(px, w, h, 11, 9, 10, 1, dark)
        png_io.fill_rect(px, w, h, 15, 8, 1, 7, dark)
        png_io.set_px(px, w, h, 19, 11, trim)
    else:
        png_io.fill_rect(px, w, h, 8, 9, 5, 5, trim)
        png_io.fill_rect(px, w, h, 16, 9, 8, 2, dark)
        png_io.fill_rect(px, w, h, 16, 12, 5, 2, dark)
    png_io.fill_rect(px, w, h, 6, 20, 5, 2, trim)
    png_io.fill_rect(px, w, h, 14, 20, 4, 2, accent)
    png_io.fill_rect(px, w, h, 21, 20, 5, 2, trim)


def _draw_prop(w: int, h: int, colors: Dict[str, str], label: str, palette: Sequence[RGB]) -> List[RGBA]:
    px = png_io.new_canvas(w, h)
    main = _c(colors, "main", "3a4b78")
    accent = _c(colors, "accent", "8ea4cc")
    trim = _c(colors, "trim", "151d36")
    dark = png_io.hex_to_rgba("0b1020")

    if label == "bed_a":
        png_io.fill_rect(px, w, h, 3, 4, w - 6, h - 8, trim)
        png_io.fill_rect(px, w, h, 5, 6, w - 10, h - 12, main)
        png_io.fill_rect(px, w, h, 6, 7, w - 12, 9, accent)
        png_io.fill_rect(px, w, h, 5, 18, w - 10, 4, accent)
    elif label == "console_a":
        png_io.fill_rect(px, w, h, 2, 10, w - 4, h - 13, main)
        png_io.fill_rect(px, w, h, 4, 4, w - 8, 12, dark)
        png_io.fill_rect(px, w, h, 6, 6, w - 12, 8, accent)
        png_io.fill_rect(px, w, h, 6, 18, 5, 2, trim)
        png_io.fill_rect(px, w, h, 14, 18, 3, 2, accent)
        png_io.fill_rect(px, w, h, 20, 18, 4, 2, trim)
    elif label == "table_a":
        png_io.fill_rect(px, w, h, 4, 6, w - 8, h - 14, main)
        png_io.fill_rect(px, w, h, 6, 8, w - 12, h - 19, accent)
        png_io.fill_rect(px, w, h, 6, h - 8, 4, 5, trim)
        png_io.fill_rect(px, w, h, w - 10, h - 8, 4, 5, trim)
    elif label == "chair_a":
        png_io.fill_rect(px, w, h, 4, 2, 8, 7, accent)
        png_io.fill_rect(px, w, h, 3, 8, 10, 4, main)
        png_io.fill_rect(px, w, h, 4, 12, 2, 3, trim)
        png_io.fill_rect(px, w, h, 10, 12, 2, 3, trim)
    elif label == "crate_a":
        png_io.fill_rect(px, w, h, 2, 3, 12, 11, main)
        png_io.fill_rect(px, w, h, 3, 4, 10, 3, accent)
        png_io.fill_rect(px, w, h, 2, 7, 12, 2, trim)
        png_io.fill_rect(px, w, h, 6, 6, 4, 4, accent)
    elif label == "locker_a":
        png_io.fill_rect(px, w, h, 2, 3, 12, 26, main)
        png_io.fill_rect(px, w, h, 3, 4, 10, 3, accent)
        png_io.fill_rect(px, w, h, 4, 9, 8, 1, dark)
        png_io.fill_rect(px, w, h, 4, 12, 8, 1, dark)
        png_io.fill_rect(px, w, h, 10, 16, 2, 4, trim)
    elif label in ("console_nav", "console_radar", "console_status"):
        _draw_console(px, w, h, main, accent, trim, dark, label)
    elif label == "pilot_chair":
        png_io.fill_rect(px, w, h, 3, 2, 10, 9, accent)
        png_io.fill_rect(px, w, h, 2, 10, 12, 5, main)
        png_io.fill_rect(px, w, h, 6, 15, 4, 6, trim)
        png_io.fill_rect(px, w, h, 3, 20, 10, 2, trim)
    elif label == "window_cockpit":
        png_io.fill_rect(px, w, h, 1, 1, w - 2, h - 2, main)
        png_io.fill_rect(px, w, h, 4, 4, w - 8, h - 8, accent)
        for i in range(4):
            png_io.set_px(px, w, h, 10 + i * 22, 8 + (i % 2) * 6, trim)
            png_io.set_px(px, w, h, 18 + i * 22, 18 - (i % 2) * 5, trim)
        png_io.fill_rect(px, w, h, w // 2 - 1, 2, 2, h - 4, main)
    elif label == "sofa_a":
        png_io.fill_rect(px, w, h, 2, 9, w - 4, h - 11, main)
        png_io.fill_rect(px, w, h, 3, 4, w - 6, 7, accent)
        png_io.fill_rect(px, w, h, 2, 2, 5, 12, accent)
        png_io.fill_rect(px, w, h, w - 7, 2, 5, 12, accent)
        png_io.fill_rect(px, w, h, 4, h - 4, 4, 3, trim)
        png_io.fill_rect(px, w, h, w - 8, h - 4, 4, 3, trim)
    elif label == "table_low":
        png_io.fill_rect(px, w, h, 2, 7, w - 4, h - 11, main)
        png_io.fill_rect(px, w, h, 4, 9, w - 8, h - 16, accent)
        png_io.fill_rect(px, w, h, 4, h - 5, 4, 4, trim)
        png_io.fill_rect(px, w, h, w - 8, h - 5, 4, 4, trim)
    elif label == "board_mission":
        png_io.fill_rect(px, w, h, 2, 2, w - 4, h - 6, main)
        png_io.fill_rect(px, w, h, 4, 4, w - 8, h - 10, accent)
        png_io.fill_rect(px, w, h, 6, 7, 10, 2, trim)
        png_io.fill_rect(px, w, h, 6, 12, 16, 1, dark)
        png_io.fill_rect(px, w, h, 18, 6, 6, 6, trim)
    elif label == "game_console":
        png_io.fill_rect(px, w, h, 2, 10, w - 4, h - 13, main)
        png_io.fill_rect(px, w, h, 3, 3, w - 6, 9, trim)
        png_io.fill_rect(px, w, h, 5, 5, w - 10, 5, accent)
        png_io.fill_rect(px, w, h, 5, 20, 3, 2, accent)
        png_io.fill_rect(px, w, h, 10, 20, 3, 2, accent)
    elif label == "plant_a":
        png_io.fill_rect(px, w, h, 4, h - 7, 8, 6, trim)
        png_io.fill_rect(px, w, h, 6, 4, 4, 13, main)
        png_io.fill_rect(px, w, h, 3, 7, 4, 4, accent)
        png_io.fill_rect(px, w, h, 9, 9, 4, 4, accent)
        png_io.fill_rect(px, w, h, 5, 3, 6, 3, accent)
    elif label == "lamp_floor":
        png_io.fill_rect(px, w, h, 7, 8, 2, h - 10, trim)
        png_io.fill_rect(px, w, h, 4, h - 4, 8, 3, trim)
        png_io.fill_rect(px, w, h, 4, 2, 8, 7, accent)
        png_io.fill_rect(px, w, h, 6, 4, 4, 3, png_io.hex_to_rgba("fff0b8"))
    elif label == "counter_a":
        png_io.fill_rect(px, w, h, 1, 8, w - 2, h - 10, main)
        png_io.fill_rect(px, w, h, 0, 5, w, 5, accent)
        png_io.fill_rect(px, w, h, 4, 11, 8, 4, trim)
        png_io.fill_rect(px, w, h, 20, 11, 8, 4, trim)
        png_io.fill_rect(px, w, h, 14, 2, 8, 3, trim)
        png_io.fill_rect(px, w, h, 32, 11, 10, 1, dark)
    elif label == "fridge_a":
        png_io.fill_rect(px, w, h, 2, 2, 12, 28, main)
        png_io.fill_rect(px, w, h, 3, 3, 10, 3, accent)
        png_io.fill_rect(px, w, h, 3, 14, 10, 1, dark)
        png_io.fill_rect(px, w, h, 10, 6, 2, 6, trim)
        png_io.fill_rect(px, w, h, 10, 18, 2, 6, trim)
    elif label == "sink_a":
        png_io.fill_rect(px, w, h, 2, 8, w - 4, h - 12, main)
        png_io.fill_rect(px, w, h, 0, 5, w, 5, accent)
        png_io.fill_rect(px, w, h, 8, 9, 16, 8, trim)
        png_io.fill_rect(px, w, h, 10, 11, 12, 4, dark)
        png_io.fill_rect(px, w, h, 15, 3, 2, 4, trim)
    elif label == "shower_a":
        png_io.fill_rect(px, w, h, 2, 2, w - 4, h - 4, main)
        png_io.fill_rect(px, w, h, 4, 4, w - 8, h - 8, accent)
        png_io.fill_rect(px, w, h, 5, 1, 3, 10, trim)
        png_io.fill_rect(px, w, h, 5, 10, 10, 4, trim)
        for i in range(4):
            png_io.fill_rect(px, w, h, 8 + i * 5, 17 + (i % 2) * 3, 2, 5, trim)
    elif label == "washbasin_a":
        png_io.fill_rect(px, w, h, 6, 10, 4, 12, trim)
        png_io.fill_rect(px, w, h, 2, 6, 12, 7, main)
        png_io.fill_rect(px, w, h, 4, 7, 8, 4, accent)
        png_io.fill_rect(px, w, h, 7, 2, 2, 4, trim)
    elif label == "toilet_a":
        png_io.fill_rect(px, w, h, 3, 2, 10, 8, accent)
        png_io.fill_rect(px, w, h, 4, 10, 8, 10, main)
        png_io.fill_rect(px, w, h, 6, 12, 4, 5, trim)
        png_io.fill_rect(px, w, h, 5, 20, 6, 2, trim)
    elif label == "shelf_a":
        png_io.fill_rect(px, w, h, 2, 2, w - 4, h - 4, main)
        png_io.fill_rect(px, w, h, 4, 4, w - 8, 2, accent)
        png_io.fill_rect(px, w, h, 4, 11, w - 8, 2, accent)
        png_io.fill_rect(px, w, h, 4, 17, w - 8, 2, accent)
        png_io.fill_rect(px, w, h, 6, 6, 6, 5, trim)
        png_io.fill_rect(px, w, h, 16, 13, 8, 4, trim)
    elif label == "generator_a":
        png_io.fill_rect(px, w, h, 4, h - 10, w - 8, 8, main)
        png_io.fill_rect(px, w, h, 8, 6, w - 16, 16, trim)
        png_io.fill_rect(px, w, h, 12, 9, w - 24, 10, dark)
        png_io.fill_rect(px, w, h, 16, 11, w - 32, 6, accent)
        png_io.fill_rect(px, w, h, 0, h - 6, 4, 6, main)
        png_io.fill_rect(px, w, h, w - 4, h - 6, 4, 6, main)
    elif label == "machine_a":
        png_io.fill_rect(px, w, h, 3, 4, w - 6, h - 8, main)
        png_io.fill_rect(px, w, h, 5, 6, w - 10, 3, accent)
        png_io.fill_rect(px, w, h, 6, 12, 8, 8, dark)
        png_io.fill_rect(px, w, h, 8, 14, 4, 4, trim)
        png_io.fill_rect(px, w, h, 18, 12, 8, 2, trim)
        png_io.fill_rect(px, w, h, 18, 16, 6, 2, trim)
        png_io.fill_rect(px, w, h, 18, 20, 8, 2, trim)
        png_io.fill_rect(px, w, h, 6, 26, 20, 2, accent)
    elif label == "workbench_a":
        png_io.fill_rect(px, w, h, 1, 9, w - 2, 7, main)
        png_io.fill_rect(px, w, h, 2, 7, w - 4, 4, accent)
        png_io.fill_rect(px, w, h, 4, 16, 4, 7, trim)
        png_io.fill_rect(px, w, h, w - 8, 16, 4, 7, trim)
        png_io.fill_rect(px, w, h, 6, 2, 4, 5, trim)
        png_io.fill_rect(px, w, h, 14, 3, 6, 3, trim)
        png_io.fill_rect(px, w, h, 22, 2, 4, 5, trim)
    elif label == "terminal_a":
        png_io.fill_rect(px, w, h, 3, 3, 10, 10, dark)
        png_io.fill_rect(px, w, h, 4, 4, 8, 8, accent)
        png_io.fill_rect(px, w, h, 6, 6, 4, 1, dark)
        png_io.fill_rect(px, w, h, 6, 8, 5, 1, dark)
        png_io.fill_rect(px, w, h, 6, 13, 4, 8, trim)
        png_io.fill_rect(px, w, h, 4, 21, 8, 2, trim)
    else:
        png_io.fill_rect(px, w, h, 2, 2, w - 4, h - 4, main)
        png_io.fill_rect(px, w, h, 4, 4, w - 8, 3, accent)
    return sty.apply_selective_outline(w, h, px, palette)


def _draw_char_frame(
    direction: int, col: int, height_px: int, colors: Dict[str, str], palette: Sequence[RGB]
) -> List[RGBA]:
    """Gambar 1 frame 16x32. direction: 0=down, 1=up, 2=left, 3=right."""
    fw, fh = 16, 32
    px = png_io.new_canvas(fw, fh)
    hair = _c(colors, "hair", "151d36")
    skin = _c(colors, "skin", "dca47a")
    jacket = _c(colors, "main", "0f6176")
    accent = _c(colors, "accent", "5fe0e0")
    pants = _c(colors, "pants", "0b1020")
    boots = _c(colors, "boots", "3b2318")
    eye = png_io.hex_to_rgba("0b1020")

    # Bob vertikal saat walk (col 2..5) dan pose tangan saat interact (col 6..7)
    bob = -1 if col in (3, 5) else 0
    step = 1 if col == 2 else (-1 if col == 4 else 0)
    reach = 1 if col == 7 else 0

    foot_y = fh - 2
    head_y = max(1, foot_y - height_px) + bob

    # Kepala (lebar 8, tinggi 8)
    hx = 4 + (1 if direction == 3 else (-1 if direction == 2 else 0))
    png_io.fill_rect(px, fw, fh, hx, head_y, 8, 3, hair)
    png_io.fill_rect(px, fw, fh, hx, head_y + 2, 8, 6, skin if direction != 1 else hair)
    if direction == 0:
        png_io.set_px(px, fw, fh, hx + 2, head_y + 5, eye)
        png_io.set_px(px, fw, fh, hx + 5, head_y + 5, eye)
    elif direction == 2:
        png_io.set_px(px, fw, fh, hx + 1, head_y + 5, eye)
        png_io.fill_rect(px, fw, fh, hx + 5, head_y + 2, 3, 5, hair)
    elif direction == 3:
        png_io.set_px(px, fw, fh, hx + 6, head_y + 5, eye)
        png_io.fill_rect(px, fw, fh, hx, head_y + 2, 3, 5, hair)
    # Poni
    png_io.fill_rect(px, fw, fh, hx, head_y + 1, 8, 2, hair)

    # Torso
    ty = head_y + 8
    torso_h = max(8, (foot_y - ty) // 2 + 2)
    png_io.fill_rect(px, fw, fh, 3, ty, 10, torso_h, jacket)
    png_io.fill_rect(px, fw, fh, 6, ty + 1, 4, 2, accent)
    if col >= 6:
        # Lengan berinteraksi
        if direction == 2:
            png_io.fill_rect(px, fw, fh, 1 - reach, ty + 2, 3, 3, skin)
        elif direction == 3:
            png_io.fill_rect(px, fw, fh, 12 + reach, ty + 2, 3, 3, skin)
        else:
            png_io.fill_rect(px, fw, fh, 11, ty + 2 - reach, 3, 3, skin)

    # Kaki & sepatu bot
    ly = ty + torso_h
    leg_h = max(3, foot_y - ly - 2)
    png_io.fill_rect(px, fw, fh, 4, ly + max(0, step), 3, leg_h, pants)
    png_io.fill_rect(px, fw, fh, 9, ly + max(0, -step), 3, leg_h, pants)
    png_io.fill_rect(px, fw, fh, 4, foot_y - 2 + max(0, step), 3, 2, boots)
    png_io.fill_rect(px, fw, fh, 9, foot_y - 2 + max(0, -step), 3, 2, boots)

    return sty.apply_selective_outline(fw, fh, px, palette)


def _draw_character_sheet(spec: Dict[str, object], palette: Sequence[RGB]) -> List[RGBA]:
    sw, sh = 128, 128
    height_px = int(spec.get("height_px", 28))
    colors = spec.get("colors", {})
    sheet = png_io.new_canvas(sw, sh)
    for row in range(4):
        for col in range(8):
            frame = _draw_char_frame(row, col, height_px, colors, palette)
            png_io.blit(sheet, sw, sh, frame, 16, 32, col * 16, row * 32)
    return sheet


def _draw_portrait(w: int, h: int, colors: Dict[str, str], palette: Sequence[RGB]) -> List[RGBA]:
    bg = _c(colors, "bg", "17102e")
    hair = _c(colors, "hair", "151d36")
    skin = _c(colors, "skin", "dca47a")
    jacket = _c(colors, "main", "0f6176")
    accent = _c(colors, "accent", "5fe0e0")
    dark = png_io.hex_to_rgba("0b1020")
    px = png_io.new_canvas(w, h, bg)
    # Bingkai dalam
    png_io.fill_rect(px, w, h, 2, 2, w - 4, h - 4, png_io.hex_to_rgba("281b4d"))
    # Bahu & jaket
    png_io.fill_rect(px, w, h, 10, 44, 44, 18, jacket)
    png_io.fill_rect(px, w, h, 24, 44, 16, 10, dark)
    png_io.fill_rect(px, w, h, 18, 48, 6, 4, accent)
    # Leher & wajah
    png_io.fill_rect(px, w, h, 26, 36, 12, 10, skin)
    png_io.fill_rect(px, w, h, 18, 16, 28, 22, skin)
    # Rambut
    png_io.fill_rect(px, w, h, 15, 10, 34, 10, hair)
    png_io.fill_rect(px, w, h, 15, 18, 5, 12, hair)
    png_io.fill_rect(px, w, h, 44, 18, 5, 12, hair)
    # Mata tenang
    png_io.fill_rect(px, w, h, 22, 25, 6, 3, dark)
    png_io.fill_rect(px, w, h, 36, 25, 6, 3, dark)
    png_io.fill_rect(px, w, h, 24, 26, 2, 2, accent)
    png_io.fill_rect(px, w, h, 38, 26, 2, 2, accent)
    # Mulut netral
    png_io.fill_rect(px, w, h, 28, 33, 8, 1, png_io.hex_to_rgba("7d4f3b"))
    return sty.quantize_palette(w, h, px, palette, False)


def _draw_ship(w: int, h: int, colors: Dict[str, str], palette: Sequence[RGB]) -> List[RGBA]:
    px = png_io.new_canvas(w, h)
    main = _c(colors, "main", "5b72a3")
    accent = _c(colors, "accent", "c8d6ee")
    trim = _c(colors, "trim", "5fe0e0")
    engine = _c(colors, "engine", "ffd86b")
    mid_y = h // 2
    for x in range(6, w - 6):
        span = max(2, int((w - 6 - x) * 0.42))
        if x < 18:
            span = min(11, span)
        png_io.fill_rect(px, w, h, x, mid_y - span, 1, span * 2, main)
    png_io.fill_rect(px, w, h, 16, mid_y - 3, 18, 6, accent)
    png_io.fill_rect(px, w, h, 28, mid_y - 2, 8, 4, trim)
    png_io.fill_rect(px, w, h, 3, mid_y - 5, 4, 3, engine)
    png_io.fill_rect(px, w, h, 3, mid_y + 2, 4, 3, engine)
    return sty.apply_selective_outline(w, h, px, palette)


def _draw_planet(w: int, h: int, colors: Dict[str, str], palette: Sequence[RGB]) -> List[RGBA]:
    px = png_io.new_canvas(w, h)
    main = _c(colors, "main", "c08450")
    accent = _c(colors, "accent", "e3b073")
    shadow = _c(colors, "shadow", "613a26")
    ring = _c(colors, "ring", "ffd86b")
    cx, cy = w / 2.0, h / 2.0
    rad = min(w, h) * 0.36
    for y in range(h):
        for x in range(w):
            dx, dy = x - cx, y - cy
            d = math.sqrt(dx * dx + dy * dy)
            if d <= rad:
                light = (-dx - dy * 0.8) / rad
                if light > 0.35:
                    px[y * w + x] = accent
                elif light < -0.25:
                    px[y * w + x] = shadow
                else:
                    px[y * w + x] = main
            elif abs(dy + dx * 0.25) < 2.2 and rad * 0.9 < abs(dx) < rad * 1.32:
                px[y * w + x] = ring
    return sty.quantize_palette(w, h, px, palette, True)


def _draw_ui_frame(w: int, h: int, colors: Dict[str, str], _palette: Sequence[RGB]) -> List[RGBA]:
    dark = _c(colors, "dark", "0b1020")
    main = _c(colors, "main", "151d36")
    accent = _c(colors, "accent", "1fa3b5")
    hi = _c(colors, "highlight", "b6fbf3")
    px = png_io.new_canvas(w, h, main)
    png_io.fill_rect(px, w, h, 0, 0, w, 1, dark)
    png_io.fill_rect(px, w, h, 0, h - 1, w, 1, dark)
    png_io.fill_rect(px, w, h, 0, 0, 1, h, dark)
    png_io.fill_rect(px, w, h, w - 1, 0, 1, h, dark)
    png_io.fill_rect(px, w, h, 1, 1, w - 2, 1, accent)
    png_io.fill_rect(px, w, h, 1, h - 2, w - 2, 1, accent)
    png_io.fill_rect(px, w, h, 1, 1, 1, h - 2, accent)
    png_io.fill_rect(px, w, h, w - 2, 1, 1, h - 2, accent)
    png_io.set_px(px, w, h, 2, 2, hi)
    png_io.set_px(px, w, h, w - 3, 2, hi)
    png_io.set_px(px, w, h, 2, h - 3, hi)
    png_io.set_px(px, w, h, w - 3, h - 3, hi)
    return px


def _draw_icon(w: int, h: int, colors: Dict[str, str], palette: Sequence[RGB]) -> List[RGBA]:
    px = png_io.new_canvas(w, h)
    main = _c(colors, "main", "5b72a3")
    accent = _c(colors, "accent", "c8d6ee")
    shadow = _c(colors, "shadow", "243055")
    png_io.fill_rect(px, w, h, 5, 8, 14, 10, main)
    png_io.fill_rect(px, w, h, 7, 5, 10, 5, accent)
    png_io.fill_rect(px, w, h, 6, 14, 12, 4, shadow)
    png_io.fill_rect(px, w, h, 9, 9, 6, 3, accent)
    return sty.apply_selective_outline(w, h, px, palette)


def _draw_fx(w: int, h: int, colors: Dict[str, str], label: str) -> List[RGBA]:
    px = png_io.new_canvas(w, h)
    main = _c(colors, "main", "fff0b8")
    if label == "light_cone":
        for y in range(h):
            t = y / max(1, h - 1)
            half = max(2, int(2 + t * (w * 0.45)))
            alpha = int(max(0, (1.0 - t * 0.85) * 140))
            for x in range(w // 2 - half, w // 2 + half):
                edge = 1.0 - abs(x - w / 2.0) / max(1.0, half)
                a = int(alpha * edge)
                if a > 0:
                    png_io.set_px(px, w, h, x, y, (main[0], main[1], main[2], a))
    elif label == "shadow_blob":
        cx, cy = w / 2.0, h / 2.0
        for y in range(h):
            for x in range(w):
                d = ((x - cx) / (w * 0.48)) ** 2 + ((y - cy) / (h * 0.48)) ** 2
                if d <= 1.0:
                    png_io.set_px(px, w, h, x, y, (main[0], main[1], main[2], 140))
    else:  # dust
        png_io.fill_rect(px, w, h, 3, 3, 2, 2, (main[0], main[1], main[2], 220))
        png_io.set_px(px, w, h, 3, 2, (main[0], main[1], main[2], 100))
        png_io.set_px(px, w, h, 2, 3, (main[0], main[1], main[2], 100))
    return px


def generate_item(spec: Dict[str, object], dst: Path, palette: Sequence[RGB]) -> None:
    item_id = str(spec["id"])
    kind = str(spec["kind"])
    size = spec.get("size", [16, 16])
    w, h = int(size[0]), int(size[1])
    colors = spec.get("colors", {})
    label = str(spec.get("label", item_id))
    _ = _id_hash(item_id)  # deterministik hook untuk variasi di fase berikutnya

    if kind == "tileset":
        pixels = _draw_tileset_ship(w, h, colors, item_id)
    elif kind == "prop":
        pixels = _draw_prop(w, h, colors, label, palette)
    elif kind == "character":
        pixels = _draw_character_sheet(spec, palette)
    elif kind == "portrait":
        pixels = _draw_portrait(w, h, colors, palette)
    elif kind == "ship":
        pixels = _draw_ship(w, h, colors, palette)
    elif kind == "planet":
        pixels = _draw_planet(w, h, colors, palette)
    elif kind == "ui":
        pixels = _draw_ui_frame(w, h, colors, palette)
    elif kind == "icon":
        pixels = _draw_icon(w, h, colors, palette)
    elif kind == "fx":
        pixels = _draw_fx(w, h, colors, label)
    else:
        pixels = png_io.new_canvas(w, h, png_io.hex_to_rgba("6b2a5e"))

    png_io.write_png(dst, w, h, pixels)
    if spec.get("normal"):
        n_path = dst.with_name(f"{dst.stem}_n.png")
        png_io.write_png(n_path, w, h, sty.generate_normal_map(w, h, pixels))


def generate_all(
    specs_path: Path = SPECS_PATH,
    catalog_path: Path = CATALOG_PATH,
    palette_path: Path = PALETTE_PATH,
) -> int:
    palette = png_io.load_palette(palette_path)
    specs_data = json.loads(specs_path.read_text(encoding="utf-8"))
    specs_by_id = {str(it["id"]): it for it in specs_data.get("items", [])}
    catalog = json.loads(catalog_path.read_text(encoding="utf-8"))
    count = 0
    for row in catalog.get("rows", []):
        if str(row.get("pack", "")) != "placeholder":
            continue
        item_id = str(row["id"])
        src_res = str(row["src"]).replace("res://", "")
        dst = ROOT / src_res
        spec = specs_by_id.get(item_id)
        if spec is None:
            print(f"PERINGATAN: spec tidak ada untuk '{item_id}', dilewati", file=sys.stderr)
            continue
        generate_item(spec, dst, palette)
        count += 1
    return count


def main() -> int:
    count = generate_all()
    print(f"gen_placeholders: OK ({count} aset placeholder ditulis)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
