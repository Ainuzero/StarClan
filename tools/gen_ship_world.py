#!/usr/bin/env python3
"""gen_ship_world.py: SATU peta kapal StarClan (dunia menyatu) + lorong.

MODEL TILE (32x32):
  - Ruangan = RECT. Ring 1 sel tepi = DINDING, sel dalam = LANTAI.
  - Lorong  = rect sel LANTAI (2 sel = 64 px).
  - Pintu   = sel DINDING yang dilobok jadi lantai; pemain berjalan menembusnya.
  - Sel void yang bertetangga lantai = dinding (otomatis).

Koordinat prop di dalam ruangan = LOKAL terhadap INTERIOR (0,0 = interior kiri-atas).
Spawn dihitung otomatis dari sisi pintu (1 sel ke dalam ruangan).

Output: data/ship_world.json
"""

from __future__ import annotations

import json
from collections import deque
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "data" / "ship_world.json"

GLOBAL_W = 44
GLOBAL_H = 24

# (room_id, rect_x, rect_y, rect_w, rect_h, ambient)
ROOMS: list[tuple[str, int, int, int, int, str]] = [
    ("kokpit", 14, 0, 10, 6, "#1e1436"),
    ("ruang_tengah", 9, 8, 14, 6, "#2a1e42"),
    ("ruang_meeting", 24, 8, 9, 6, "#241a3c"),
    ("pentri", 15, 16, 8, 6, "#1e3326"),
    ("storage", 24, 16, 8, 6, "#20202c"),
    ("ruang_mesin", 33, 16, 10, 6, "#2e1e1e"),
    ("kamar_ryu", 1, 8, 7, 6, "#1e1e34"),
    ("kamar_mandi_ryu", 1, 1, 5, 5, "#182430"),
    ("kamar_kru", 8, 16, 7, 6, "#1e1e34"),
    ("kamar_mandi_kru", 1, 16, 5, 5, "#182430"),
]

# Lorong (x, y, w, h) - semua sel = LANTAI
CORRIDORS: list[tuple[int, int, int, int]] = [
    (1, 6, 33, 2),    # Lorong A (utara)
    (1, 14, 42, 2),   # Lorong B (selatan)
    (6, 16, 2, 4),    # kamar_kru <-> kamar_mandi_kru
    (32, 16, 1, 4),   # storage <-> ruang_mesin
]

# Pintu: id -> daftar sisi. sisi = (room, sel dinding, arah ke dalam ruangan, region lain)
# Arah (dx, dy) mengarah dari sel dinding ke sel interior ruangan.
DOOR_SIDES: dict[str, list[tuple[str, list[tuple[int, int]], tuple[int, int], str]]] = {
    "d_kokpit_tengah": [("kokpit", [(18, 5)], (0, -1), "ruang_tengah")],
    "d_tengah_luar_a": [("ruang_tengah", [(18, 8)], (0, 1), "kokpit")],
    "d_tengah_luar_b": [("ruang_tengah", [(12, 13)], (0, -1), "pentri")],
    "d_tengah_meeting": [("ruang_meeting", [(27, 8)], (0, 1), "ruang_tengah")],
    "d_meeting_luar_b": [("ruang_meeting", [(28, 13)], (0, -1), "ruang_tengah")],
    "d_tengah_kamar_ryu": [("kamar_ryu", [(4, 8)], (0, 1), "ruang_tengah")],
    "d_kamar_ryu_luar_b": [("kamar_ryu", [(3, 13)], (0, -1), "ruang_tengah")],
    "d_kamar_ryu_mandi": [("kamar_mandi_ryu", [(2, 5)], (0, -1), "ruang_tengah")],
    "d_tengah_pentri": [("pentri", [(18, 16)], (0, 1), "ruang_tengah")],
    "d_tengah_storage": [("storage", [(27, 16)], (0, 1), "ruang_tengah")],
    "d_tengah_kamar_kru": [("kamar_kru", [(13, 16)], (0, 1), "ruang_tengah")],
    "d_kamar_kru_mandi": [
        ("kamar_kru", [(8, 19)], (1, 0), "kamar_mandi_kru"),
        ("kamar_mandi_kru", [(5, 19)], (-1, 0), "kamar_kru"),
    ],
    "d_kamar_mandi_kru_luar": [("kamar_mandi_kru", [(2, 16)], (0, 1), "ruang_tengah")],
    "d_storage_mesin": [
        ("storage", [(31, 18)], (1, 0), "ruang_mesin"),
        ("ruang_mesin", [(33, 18)], (-1, 0), "storage"),
    ],
    "d_mesin_luar": [("ruang_mesin", [(37, 16)], (0, 1), "ruang_tengah")],
}


def prop(pid: str, cell: tuple[int, int], fp: tuple[int, int], solid: bool = False,
         interact: str | None = None) -> dict:
    return {"id": pid, "cell": list(cell), "footprint": list(fp), "solid": solid, "interact": interact}


def slot(sid: str, cell: tuple[int, int], activities: list[str], capacity: int) -> dict:
    return {"id": sid, "cell": list(cell), "activities": activities, "capacity": capacity}


def light(cell: tuple[int, int], color: str, energy: float, radius: int, flicker: bool = False) -> dict:
    return {"cell": list(cell), "color": color, "energy": energy, "radius": radius, "flicker": flicker}


# Isi ruangan. Koordinat LOKAL terhadap INTERIOR (0,0 = interior kiri-atas).
# Props pada dinding bolehBerada di ring dinding (koordinat -1 / w-1) jika non-solid.
ROOM_CONTENT: dict[str, dict] = {
    "kokpit": {
        "default": [1, 2],
        "props": [
            prop("prop.ship.console_nav", [3, 0], [2, 1], True, "konsol_navigasi"),
            prop("prop.ship.console_radar", [0, 0], [2, 1], True, "konsol_radar"),
            prop("prop.ship.console_status", [6, 0], [2, 1], True, "konsol_status"),
            prop("prop.ship.pilot_chair", [6, 2], [1, 1], True, "kursi_pilot"),
            prop("prop.ship.window_cockpit", [1, -1], [6, 1], False, "jendela_kokpit"),
            prop("prop.ship.light_bar", [3, -1], [4, 1], False),
            prop("prop.ship.plant_a", [0, 3], [1, 1]),
            prop("prop.ship.crate_a", [7, 3], [1, 1], True),
        ],
        "slots": [],
        "lights": [light((1, 2), "#8ef0ff", 0.8, 4), light((7, 2), "#8ef0ff", 0.8, 4), light((4, 0), "#8ef0ff", 0.7, 3)],
    },
    "ruang_tengah": {
        "default": [5, 2],
        "props": [
            prop("prop.ship.sofa_a", [1, 1], [2, 1], True, "sofa"),
            prop("prop.ship.table_low", [4, 1], [1, 1], True),
            prop("prop.ship.board_mission", [10, 0], [2, 1], True, "papan_misi"),
            prop("prop.ship.game_console", [8, 1], [1, 1], True, "konsol_hiburan"),
            prop("prop.ship.plant_a", [11, 3], [1, 1]),
            prop("prop.ship.lamp_floor", [11, 2], [1, 1]),
            prop("prop.ship.rug_a", [4, 2], [2, 1]),
            prop("prop.ship.light_bar", [5, -1], [3, 1]),
        ],
        "slots": [
            slot("sofa_slot", [2, 2], ["santai"], 3),
            slot("meja_slot", [5, 2], ["santai"], 2),
            slot("papan_misi_slot", [11, 1], ["kerja"], 1),
        ],
        "lights": [light((2, 1), "#ffeaa0", 0.7, 4), light((10, 1), "#ffeaa0", 0.7, 4)],
    },
    "ruang_meeting": {
        "default": [3, 2],
        "props": [
            prop("prop.ship.holo_table", [2, 1], [2, 1], True, "meja_holo"),
            prop("prop.ship.chair_a", [2, 0], [1, 1]),
            prop("prop.ship.chair_a", [4, 0], [1, 1]),
            prop("prop.ship.chair_a", [2, 2], [1, 1]),
            prop("prop.ship.chair_a", [4, 2], [1, 1]),
            prop("prop.ship.wall_screen", [-1, -1], [2, 1], False, "layar_diplomasi"),
            prop("prop.ship.wall_screen", [6, -1], [2, 1], False, "layar_armada"),
            prop("prop.ship.wall_screen", [-1, 3], [2, 1], False, "layar_kebijakan"),
            prop("prop.ship.wall_screen", [6, 3], [2, 1], False, "layar_perang"),
            prop("prop.ship.podium", [5, 1], [1, 1], True),
            prop("prop.ship.plant_a", [0, 3], [1, 1]),
            prop("prop.ship.light_bar", [2, -1], [3, 1]),
        ],
        "slots": [
            slot("kursi_1", [2, 0], ["rapat"], 1), slot("kursi_2", [4, 0], ["rapat"], 1),
            slot("kursi_3", [2, 2], ["rapat"], 1), slot("kursi_4", [4, 2], ["rapat"], 1),
            slot("kursi_5", [1, 1], ["rapat"], 1), slot("kursi_6", [6, 1], ["rapat"], 1),
        ],
        "lights": [light((1, 0), "#ffeaa0", 0.8, 4), light((6, 0), "#ffeaa0", 0.8, 4),
                   light((1, 3), "#ffeaa0", 0.8, 4), light((6, 3), "#ffeaa0", 0.8, 4)],
    },
    "pentri": {
        "default": [2, 2],
        "props": [
            prop("prop.ship.stove", [1, 1], [2, 1], True, "kompor"),
            prop("prop.ship.fridge", [0, 0], [1, 2], True, "kulkas"),
            prop("prop.ship.dining_table", [3, 1], [2, 2], True, "meja_makan"),
            prop("prop.ship.chair_a", [3, 0], [1, 1]),
            prop("prop.ship.chair_a", [5, 0], [1, 1]),
            prop("prop.ship.chair_a", [3, 3], [1, 1]),
            prop("prop.ship.chair_a", [5, 3], [1, 1]),
            prop("prop.ship.spice_rack", [5, -1], [1, 1], False, "rak_bumbu"),
            prop("prop.ship.plant_a", [5, -1], [1, 1], False, "tanaman_hidro"),
            prop("prop.ship.crate_a", [0, 3], [1, 1], True),
            prop("prop.ship.lamp_floor", [5, 2], [1, 1]),
        ],
        "slots": [
            slot("meja_makan", [2, 3], ["makan"], 4),
            slot("kompor", [1, 2], ["masak"], 1),
            slot("kulkas", [1, 2], ["makan"], 1),
        ],
        "lights": [light((1, 0), "#ffd08a", 0.7, 3), light((4, 1), "#ffd08a", 0.7, 3),
                   light((2, 3), "#ffd08a", 0.7, 3)],
    },
    "storage": {
        "default": [3, 2],
        "props": [
            prop("prop.ship.shelf_a", [0, 0], [2, 1], True),
            prop("prop.ship.shelf_a", [0, 2], [2, 1], True),
            prop("prop.ship.crate_a", [1, 1], [1, 1], True),
            prop("prop.ship.crate_a", [1, 3], [1, 1], True),
            prop("prop.ship.crate_a", [5, 3], [1, 1], True),
            prop("prop.ship.cargo_console", [4, 0], [2, 1], True, "konsol_kargo"),
            prop("prop.ship.pipes_a", [-1, 3], [2, 1]),
            prop("prop.ship.hazard_lamp", [-1, -1], [1, 1]),
            prop("prop.ship.plant_a", [5, 2], [1, 1]),
            prop("prop.ship.light_bar", [2, -1], [3, 1]),
        ],
        "slots": [
            slot("konsol_kargo", [3, 0], ["kerja"], 1),
            slot("rak", [2, 2], ["kerja"], 1),
        ],
        "lights": [light((0, 0), "#e8e0a0", 0.7, 4), light((5, 0), "#e8e0a0", 0.7, 4),
                   light((2, 3), "#e8e0a0", 0.7, 4)],
    },
    "ruang_mesin": {
        "default": [6, 2],
        "props": [
            prop("prop.ship.reactor", [3, 1], [2, 2], True, "inti_daya"),
            prop("prop.ship.panel_fuel", [0, 0], [1, 2], True, "panel_fuel"),
            prop("prop.ship.panel_oxygen", [7, 0], [1, 2], True, "panel_oxygen"),
            prop("prop.ship.panel_hull", [0, 2], [1, 1], True, "panel_hull"),
            prop("prop.ship.workbench", [0, 3], [2, 1], True, "bangku_kerja"),
            prop("prop.ship.upgrade_bench", [5, 3], [2, 1], True, "bangku_upgrade"),
            prop("prop.ship.pipes_a", [2, 4], [2, 1]),
            prop("prop.ship.hazard_lamp", [5, -1], [1, 1]),
            prop("prop.ship.lamp_floor", [6, 3], [1, 1]),
            prop("prop.ship.light_bar", [3, -1], [3, 1]),
        ],
        "slots": [
            slot("reaktor", [5, 1], ["kerja"], 2),
            slot("bangku_kerja", [2, 3], ["kerja"], 2),
            slot("panel_fuel", [1, 0], ["kerja"], 1),
        ],
        "lights": [light((0, 0), "#ff9a70", 0.8, 4), light((7, 0), "#ff9a70", 0.8, 4),
                   light((2, 4), "#ff9a70", 0.8, 4), light((5, 2), "#ff9a70", 0.9, 4)],
    },
    "kamar_ryu": {
        "default": [2, 2],
        "props": [
            prop("prop.ship.bed_a", [0, 0], [2, 2], True, "kasur_ryu"),
            prop("prop.ship.bunk_a", [0, 2], [2, 2], True, "kasur_tamu"),
            prop("prop.ship.wardrobe", [5, -1], [1, 2], True, "lemari_ryu"),
            prop("prop.ship.desk_small", [3, 0], [2, 1], True, "meja_jurnal"),
            prop("prop.ship.chair_a", [4, 1], [1, 1]),
            prop("prop.ship.window_small", [5, 3], [1, 1], False, "jendela_kamar"),
            prop("prop.ship.rug_a", [2, 2], [2, 1]),
            prop("prop.ship.photo_rack", [5, 1], [1, 1]),
            prop("prop.ship.plant_a", [-1, -1], [1, 1]),
            prop("prop.ship.lamp_floor", [-1, 3], [1, 1]),
        ],
        "slots": [
            slot("bed_slot", [2, 2], ["tidur"], 1),
            slot("bunk_slot", [2, 3], ["tidur"], 1),
        ],
        "lights": [light((1, 1), "#a8b4ff", 0.7, 3), light((4, 1), "#a8b4ff", 0.7, 3),
                   light((2, 3), "#a8b4ff", 0.7, 3)],
    },
    "kamar_mandi_ryu": {
        "default": [1, 2],
        "props": [
            prop("prop.ship.shower", [0, 0], [1, 2], True, "shower_ryu"),
            prop("prop.ship.sink", [2, 0], [1, 1], True, "wastafel_ryu"),
            prop("prop.ship.mirror", [2, 1], [1, 1], True, "cermin_ryu"),
            prop("prop.ship.plant_a", [-1, 2], [1, 1]),
            prop("prop.ship.lamp_floor", [2, 2], [1, 1]),
        ],
        "slots": [
            slot("shower", [1, 0], ["mandi"], 1),
            slot("wastafel", [1, 1], ["mandi"], 1),
        ],
        "lights": [light((0, 0), "#b0e8ff", 0.7, 3), light((2, 1), "#b0e8ff", 0.7, 3)],
    },
    "kamar_kru": {
        "default": [2, 2],
        "props": [
            prop("prop.ship.bunk_a", [0, 0], [2, 2], True, "bed_1"),
            prop("prop.ship.bunk_a", [0, 2], [2, 2], True, "bed_2"),
            prop("prop.ship.wardrobe", [5, -1], [1, 2], True, "lemari_kru"),
            prop("prop.ship.desk_small", [2, 0], [2, 1], True, "meja_kru"),
            prop("prop.ship.chair_a", [4, 1], [1, 1]),
            prop("prop.ship.photo_rack", [5, 2], [1, 1], False, "rak_foto"),
            prop("prop.ship.rug_a", [4, 2], [1, 1]),
            prop("prop.ship.plant_a", [5, 3], [1, 1]),
            prop("prop.ship.lamp_floor", [-1, -1], [1, 1]),
            prop("prop.ship.light_bar", [0, 3], [2, 1]),
        ],
        "slots": [
            slot("bed_1", [2, 2], ["tidur"], 1),
            slot("bed_2", [2, 3], ["tidur"], 1),
            slot("meja", [3, 1], ["santai"], 1),
        ],
        "lights": [light((1, 1), "#a8b4ff", 0.7, 3), light((3, 2), "#a8b4ff", 0.7, 3),
                   light((1, 3), "#a8b4ff", 0.7, 3)],
    },
    "kamar_mandi_kru": {
        "default": [1, 2],
        "props": [
            prop("prop.ship.shower", [0, 0], [1, 2], True, "shower_kru"),
            prop("prop.ship.sink", [2, 0], [1, 1], True, "wastafel_kru"),
            prop("prop.ship.plant_a", [-1, 2], [1, 1]),
            prop("prop.ship.lamp_floor", [2, 2], [1, 1]),
        ],
        "slots": [
            slot("shower", [1, 0], ["mandi"], 1),
            slot("wastafel", [1, 1], ["mandi"], 1),
        ],
        "lights": [light((0, 0), "#b0e8ff", 0.7, 3), light((2, 1), "#b0e8ff", 0.7, 3)],
    },
}


def interior_origin(rect: tuple[int, int, int, int]) -> tuple[int, int]:
    return rect[0] + 1, rect[1] + 1


def build_grid() -> tuple[list[str], list[str]]:
    floor = [[" "] * GLOBAL_W for _ in range(GLOBAL_H)]
    walls = [[" "] * GLOBAL_W for _ in range(GLOBAL_H)]

    for (_rid, x, y, w, h, _amb) in ROOMS:
        for yy in range(y + 1, y + h - 1):
            for xx in range(x + 1, x + w - 1):
                floor[yy][xx] = "."
    for (x, y, w, h) in CORRIDORS:
        for yy in range(y, y + h):
            for xx in range(x, x + w):
                floor[yy][xx] = "."

    for y in range(GLOBAL_H):
        for x in range(GLOBAL_W):
            if floor[y][x] == ".":
                continue
            touch = False
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    if dx == 0 and dy == 0:
                        continue
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < GLOBAL_W and 0 <= ny < GLOBAL_H and floor[ny][nx] == ".":
                        touch = True
                        break
                if touch:
                    break
            if touch:
                walls[y][x] = "#"

    for sides in DOOR_SIDES.values():
        for (_room, cells, _inw, _other) in sides:
            for (x, y) in cells:
                floor[y][x] = "."
                walls[y][x] = " "

    for x in range(GLOBAL_W):
        walls[0][x] = "#"
        walls[GLOBAL_H - 1][x] = "#"
    for y in range(GLOBAL_H):
        walls[y][0] = "#"
        walls[y][GLOBAL_W - 1] = "#"
    return ["".join(r) for r in floor], ["".join(r) for r in walls]


def _solid_cells() -> set[tuple[int, int]]:
    """Sel yang dipakai prop solid (menghitung overlap juga)."""
    out: set[tuple[int, int]] = set()
    for (_rid, x, y, w, h, _amb) in ROOMS:
        ox, oy = interior_origin((x, y, w, h))
        for p in ROOM_CONTENT[_rid]["props"]:
            if not p["solid"]:
                continue
            for dy in range(p["footprint"][1]):
                for dx in range(p["footprint"][0]):
                    out.add((p["cell"][0] + ox + dx, p["cell"][1] + oy + dy))
    return out


def _find_spawn(cells: list[tuple[int, int]], inward: tuple[int, int], solid: set[tuple[int, int]],
                floor: list[str]) -> tuple[int, int]:
    """Cari sel spawn bebas (LANTAI & bukan prop solid) di dekat bukaan pintu."""
    d = inward
    perp = (-d[1], d[0])
    cands: list[tuple[int, int]] = []
    for (cx, cy) in cells:
        cands.append((cx + d[0], cy + d[1]))
    cands.append((cells[0][0] + perp[0], cells[0][1] + perp[1]))
    cands.append((cells[0][0] - perp[0], cells[0][1] - perp[1]))
    cands.append((cells[0][0] + d[0] * 2, cells[0][1] + d[1] * 2))
    cands.append((cells[0][0], cells[0][1]))
    for (cx, cy) in cands:
        if not (0 <= cx < GLOBAL_W and 0 <= cy < GLOBAL_H):
            continue
        if floor[cy][cx] != ".":
            continue
        if (cx, cy) in solid:
            continue
        return (cx, cy)
    return cells[0]


def build_regions(floor: list[str]) -> list[dict]:
    solid = _solid_cells()
    regions: list[dict] = []
    for (rid, x, y, w, h, amb) in ROOMS:
        content = ROOM_CONTENT[rid]
        ox, oy = interior_origin((x, y, w, h))
        spawns: dict[str, list[int]] = {"default": list(content["default"])}
        for door_id, sides in DOOR_SIDES.items():
            for (room, cells, inward, other) in sides:
                if room != rid:
                    continue
                sx, sy = _find_spawn(cells, inward, solid, floor)
                spawns["from_" + other] = [sx - ox, sy - oy]
        regions.append({
            "room_id": rid,
            "rect": [x, y, w, h],
            "origin": [ox, oy],
            "ambient": amb,
            "spawns": spawns,
            "props": content["props"],
            "slots": content["slots"],
            "lights": content["lights"],
        })
    return regions


def check(floor: list[str], walls: list[str], regions: list[dict]) -> list[str]:
    problems: list[str] = []
    solid: set[tuple[int, int]] = set()
    for reg in regions:
        ox, oy = reg["origin"]
        for p in reg["props"]:
            cx, cy = p["cell"][0] + ox, p["cell"][1] + oy
            fw, fh = p["footprint"]
            if cx < 0 or cy < 0 or cx + fw > GLOBAL_W or cy + fh > GLOBAL_H:
                problems.append(f"prop {p['id']} region {reg['room_id']} keluar batas")
                continue
            if p["solid"]:
                for dy in range(fh):
                    for dx in range(fw):
                        cell = (cx + dx, cy + dy)
                        if cell in solid:
                            problems.append(f"prop solid bertumpuk di {cell}")
                        solid.add(cell)
                if floor[cy][cx] != "." and walls[cy][cx] != "#":
                    problems.append(f"prop solid {p['id']} region {reg['room_id']} di void")
            elif floor[cy][cx] not in (".", " "):
                problems.append(f"prop {p['id']} region {reg['room_id']} karakter tak sah")
        for sname, s in reg["spawns"].items():
            cx, cy = s[0] + ox, s[1] + oy
            if floor[cy][cx] != ".":
                problems.append(f"spawn {sname} region {reg['room_id']} bukan lantai")
            elif (cx, cy) in solid:
                problems.append(f"spawn {sname} region {reg['room_id']} di prop solid")
        for s in reg["slots"]:
            cx, cy = s["cell"][0] + ox, s["cell"][1] + oy
            if floor[cy][cx] != ".":
                problems.append(f"slot {s['id']} region {reg['room_id']} bukan lantai")
            elif (cx, cy) in solid:
                problems.append(f"slot {s['id']} region {reg['room_id']} di prop solid")
    # konektivitas
    start = None
    for reg in regions:
        if reg["room_id"] == "kokpit":
            ox, oy = reg["origin"]
            start = (reg["spawns"]["default"][0] + ox, reg["spawns"]["default"][1] + oy)
    if start is None:
        problems.append("tidak ada spawn default kokpit")
        return problems
    blocked = {(x, y) for (x, y) in solid}
    seen = {start}
    q = deque([start])
    while q:
        cx, cy = q.popleft()
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = cx + dx, cy + dy
            if not (0 <= nx < GLOBAL_W and 0 <= ny < GLOBAL_H):
                continue
            if floor[ny][nx] != "." or (nx, ny) in blocked or (nx, ny) in seen:
                continue
            seen.add((nx, ny))
            q.append((nx, ny))
    for reg in regions:
        ox, oy = reg["origin"]
        for sname, s in reg["spawns"].items():
            cell = (s[0] + ox, s[1] + oy)
            if cell not in seen:
                problems.append(f"spawn {sname} region {reg['room_id']} tidak terjangkau dari kokpit")
    for door_id, sides in DOOR_SIDES.items():
        for (_room, cells, _inw, _other) in sides:
            for (cx, cy) in cells:
                if (cx, cy) not in seen:
                    nb = []
                    for dy in (-1, 0, 1):
                        for dx in (-1, 0, 1):
                            n = (cx + dx, cy + dy)
                            if 0 <= n[0] < GLOBAL_W and 0 <= n[1] < GLOBAL_H:
                                nb.append(f"{n}:{'F' if floor[n[1]][n[0]] == '.' else '.'}{'B' if n in blocked else '-'}{'S' if n in seen else '-'}")
                    problems.append(f"pintu {door_id} sel {(cx, cy)} tidak terjangkau | {nb}")
    return problems


def main() -> int:
    floor, walls = build_grid()
    regions = build_regions(floor)
    doors = []
    for door_id, sides in DOOR_SIDES.items():
        cells = []
        rooms = []
        for (room, c, _inw, other) in sides:
            cells.extend([list(x) for x in c])
            rooms.append([room, other])
        doors.append({"id": door_id, "cells": cells, "sides": rooms})

    world = {
        "size": [GLOBAL_W, GLOBAL_H],
        "tile": 32,
        "tileset": "tileset.ship",
        "floor": floor,
        "walls": walls,
        "regions": regions,
        "doors": doors,
    }
    problems = check(floor, walls, regions)
    if problems:
        for p in problems:
            print("MASALAH:", p)
        print("\nPETA LANTAI:")
        for row in floor:
            print("  " + row)
        return 1

    OUT.write_text(json.dumps(world, indent=2) + "\n", encoding="utf-8")
    print(f"OK: {OUT.relative_to(ROOT)} ({GLOBAL_W}x{GLOBAL_H} tile = {GLOBAL_W * 32}x{GLOBAL_H * 32} px)")
    print(f"  {len(regions)} region, {len(doors)} pintu\n")
    for row in floor:
        print("  " + row)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
