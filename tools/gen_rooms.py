#!/usr/bin/env python3
"""gen_rooms.py: bangun 8 layout ruangan Saber S-STR01 (Fase 04) + ship_layout.json
+ 8 scene tipis. Idempoten, bisa dijalankan ulang.

Pola grid sama dengan data/rooms/kokpit.json (Fase 03):
  floor: '.' interior, ' ' tepi, '.' pada sel pintu
  walls: '#' tepi, ' ' interior, ' ' pada sel pintu (lubuk)

Pintu PAS dengan ruang_tengah (Phase 03) dan antar-ruangan baru:
  d_kokpit_tengah     tengah [10,0]  <-> kokpit     [10,10]
  d_tengah_meeting    tengah [22,6]  <-> meeting    [0,6]
  d_tengah_pentri     tengah [22,10] <-> pentri     [0,10]
  d_tengah_kamar_ryu  tengah [0,6]   <-> kamar_ryu  [10,6]
  d_tengah_kamar_kru  tengah [0,10]  <-> kamar_kru  [12,10]
  d_tengah_storage    tengah [10,12] <-> storage    [10,0]
  d_kamar_ryu_mandi   kamar_ryu [3,0]  <-> mandi_ryu [3,5]
  d_kamar_kru_mandi   kamar_kru [3,0]  <-> mandi_kru [3,5]
  d_storage_mesin     storage  [6,11] <-> mesin     [6,0]
"""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ROOMS_DIR = ROOT / "data" / "rooms"
SCENES_DIR = ROOT / "scenes" / "ship" / "rooms"


def grid(w: int, h: int, door_cells: list[tuple[int, int]]):
    doors = set(door_cells)
    floor: list[str] = []
    walls: list[str] = []
    for y in range(h):
        f: list[str] = []
        v: list[str] = []
        for x in range(w):
            if (x, y) in doors:
                f.append(".")
                v.append(" ")
            elif x == 0 or x == w - 1 or y == 0 or y == h - 1:
                f.append(" ")
                v.append("#")
            else:
                f.append(".")
                v.append(" ")
        floor.append("".join(f))
        walls.append("".join(v))
    return floor, walls


def prop(pid: str, cell: tuple[int, int], fp: tuple[int, int], solid: bool = False,
         interact: str | None = None) -> dict:
    return {"id": pid, "cell": list(cell), "footprint": list(fp), "solid": solid, "interact": interact}


def slot(sid: str, cell: tuple[int, int], activities: list[str], capacity: int) -> dict:
    return {"id": sid, "cell": list(cell), "activities": activities, "capacity": capacity}


def light(cell: tuple[int, int], color: str, energy: float, radius: int, flicker: bool = False) -> dict:
    return {"cell": list(cell), "color": color, "energy": energy, "radius": radius, "flicker": flicker}


def door(did: str, cell: tuple[int, int], spawn: str, width: int = 2) -> dict:
    return {"door": did, "cell": list(cell), "spawn": spawn, "width": width}


def room(w: int, h: int, door_cells: list[tuple[int, int]], props: list[dict],
         spawns: dict, slots: list[dict], lights: list[dict], ambient: str,
         door_entries: list[dict]) -> dict:
    floor, walls = grid(w, h, door_cells)
    return {
        "size": [w, h],
        "tileset": "tileset.ship",
        "floor": floor,
        "walls": walls,
        "props": props,
        "doors": door_entries,
        "spawns": spawns,
        "slots": slots,
        "lights": lights,
        "ambient": ambient,
    }


# ------------------------------------------------------------------ ruang_meeting 18x12
MEETING = room(
    18, 12, [(0, 6), (1, 6)],
    [
        prop("prop.ship.holo_table", (7, 5), (4, 2), True),
        prop("prop.ship.chair_a", (7, 4), (1, 1)),
        prop("prop.ship.chair_a", (10, 4), (1, 1)),
        prop("prop.ship.chair_a", (7, 7), (1, 1)),
        prop("prop.ship.chair_a", (10, 7), (1, 1)),
        prop("prop.ship.chair_a", (6, 5), (1, 1)),
        prop("prop.ship.chair_a", (11, 6), (1, 1)),
        prop("prop.ship.wall_screen", (3, 0), (2, 1), True, "layar_diplomasi"),
        prop("prop.ship.wall_screen", (13, 0), (2, 1), True, "layar_armada"),
        prop("prop.ship.wall_screen", (4, 11), (2, 1), True, "layar_kebijakan"),
        prop("prop.ship.wall_screen", (12, 11), (2, 1), True, "layar_perang"),
        prop("prop.ship.podium", (8, 1), (1, 1), True),
        prop("prop.ship.rug_a", (6, 8), (2, 2)),
        prop("prop.ship.plant_a", (1, 1), (1, 1)),
        prop("prop.ship.lamp_floor", (16, 9), (1, 1)),
    ],
    {"default": [3, 6], "from_meeting": [2, 6]},
    [
        slot("kursi_1", (7, 4), ["rapat"], 1),
        slot("kursi_2", (10, 4), ["rapat"], 1),
        slot("kursi_3", (7, 7), ["rapat"], 1),
        slot("kursi_4", (10, 7), ["rapat"], 1),
        slot("kursi_5", (6, 5), ["rapat"], 1),
        slot("kursi_6", (11, 6), ["rapat"], 1),
    ],
    [
        light((4, 2), "#ffffaa", 0.9, 4),
        light((13, 2), "#ffffaa", 0.9, 4),
        light((4, 9), "#ffffaa", 0.9, 4),
        light((13, 9), "#ffffaa", 0.9, 4),
    ],
    "#2a2a40",
    [door("d_tengah_meeting", (0, 6), "from_meeting")],
)

# ------------------------------------------------------------------ pentri 14x12
PENTRI = room(
    14, 12, [(0, 10), (1, 10)],
    [
        prop("prop.ship.stove", (3, 1), (2, 1), True, "kompor"),
        prop("prop.ship.fridge", (1, 1), (1, 2), True, "kulkas"),
        prop("prop.ship.dining_table", (6, 5), (2, 3), True, "meja_makan"),
        prop("prop.ship.chair_a", (5, 6), (1, 1)),
        prop("prop.ship.chair_a", (8, 6), (1, 1)),
        prop("prop.ship.chair_a", (6, 4), (1, 1)),
        prop("prop.ship.chair_a", (7, 8), (1, 1)),
        prop("prop.ship.spice_rack", (12, 1), (1, 1), False, "rak_bumbu"),
        prop("prop.ship.plant_a", (9, 9), (1, 1), False, "tanaman_hidro"),
        prop("prop.ship.plant_a", (10, 9), (1, 1)),
        prop("prop.ship.plant_a", (11, 9), (1, 1)),
        prop("prop.ship.crate_a", (2, 8), (2, 2), True),
        prop("prop.ship.lamp_floor", (12, 4), (1, 1)),
    ],
    {"default": [3, 6], "from_pentri": [2, 10]},
    [
        slot("meja_makan", (5, 5), ["makan"], 4),
        slot("kompor", (3, 2), ["masak"], 1),
        slot("kulkas", (2, 1), ["makan"], 1),
    ],
    [
        light((3, 3), "#ffcc88", 0.8, 3),
        light((9, 5), "#ffcc88", 0.8, 3),
        light((5, 9), "#ffcc88", 0.8, 3),
        light((11, 6), "#ffcc88", 0.8, 3),
    ],
    "#2a3a2a",
    [door("d_tengah_pentri", (0, 10), "from_pentri")],
)

# ------------------------------------------------------------------ kamar_ryu 12x10
KAMAR_RYU = room(
    12, 10, [(3, 0), (4, 0), (10, 6), (11, 6)],
    [
        prop("prop.ship.bed_a", (2, 2), (2, 3), True, "kasur_ryu"),
        prop("prop.ship.bunk_a", (2, 6), (2, 3), True, "kasur_tamu"),
        prop("prop.ship.wardrobe", (9, 1), (1, 2), True, "lemari_ryu"),
        prop("prop.ship.desk_small", (5, 1), (2, 1), True, "meja_jurnal"),
        prop("prop.ship.chair_a", (5, 2), (1, 1)),
        prop("prop.ship.window_small", (7, 0), (2, 1), False, "jendela_kamar"),
        prop("prop.ship.rug_a", (5, 6), (2, 2)),
        prop("prop.ship.photo_rack", (10, 4), (1, 1)),
        prop("prop.ship.lamp_floor", (1, 8), (1, 1)),
        prop("prop.ship.plant_a", (10, 8), (1, 1)),
        prop("prop.ship.plant_a", (1, 1), (1, 1)),
    ],
    {"default": [6, 6], "from_kamar_ryu": [9, 6], "from_kamar_ryu_mandi": [3, 1]},
    [
        slot("bed_slot", (4, 5), ["tidur"], 1),
        slot("bunk_slot", (4, 7), ["tidur"], 1),
    ],
    [
        light((3, 3), "#8899ff", 0.7, 3),
        light((8, 3), "#8899ff", 0.7, 3),
        light((6, 7), "#8899ff", 0.7, 3),
    ],
    "#2a2a3a",
    [
        door("d_tengah_kamar_ryu", (10, 6), "from_kamar_ryu"),
        door("d_kamar_ryu_mandi", (3, 0), "from_kamar_ryu_mandi"),
    ],
)

# ------------------------------------------------------------------ kamar_mandi_ryu 6x6
MANDI_RYU = room(
    6, 6, [(3, 5), (4, 5)],
    [
        prop("prop.ship.shower", (1, 1), (1, 2), True, "shower_ryu"),
        prop("prop.ship.sink", (4, 1), (1, 1), True, "wastafel_ryu"),
        prop("prop.ship.mirror", (4, 2), (1, 1), True, "cermin_ryu"),
        prop("prop.ship.rug_a", (2, 3), (2, 1)),
        prop("prop.ship.plant_a", (1, 3), (1, 1)),
        prop("prop.ship.photo_rack", (1, 4), (1, 1)),
        prop("prop.ship.lamp_floor", (3, 3), (1, 1)),
    ],
    {"default": [2, 3], "from_mandi_ryu": [3, 4]},
    [
        slot("shower", (2, 1), ["mandi"], 1),
        slot("wastafel", (3, 1), ["mandi"], 1),
    ],
    [
        light((2, 2), "#99ddff", 0.7, 3),
        light((4, 3), "#99ddff", 0.7, 3),
    ],
    "#20303a",
    [door("d_kamar_ryu_mandi", (3, 5), "from_mandi_ryu")],
)

# ------------------------------------------------------------------ kamar_kru 14x12
KAMAR_KRU = room(
    14, 12, [(3, 0), (4, 0), (12, 10), (13, 10)],
    [
        prop("prop.ship.bunk_a", (2, 2), (2, 3), True, "bed_1"),
        prop("prop.ship.bunk_a", (2, 6), (2, 3), True, "bed_2"),
        prop("prop.ship.wardrobe", (11, 1), (1, 2), True, "lemari_kru"),
        prop("prop.ship.desk_small", (5, 1), (2, 1), True, "meja_kru"),
        prop("prop.ship.chair_a", (5, 2), (1, 1)),
        prop("prop.ship.photo_rack", (6, 3), (1, 1), False, "rak_foto"),
        prop("prop.ship.rug_a", (5, 6), (2, 2)),
        prop("prop.ship.plant_a", (12, 8), (1, 1)),
        prop("prop.ship.lamp_floor", (12, 5), (1, 1)),
        prop("prop.ship.window_small", (8, 0), (2, 1)),
    ],
    {"default": [6, 6], "from_kamar_kru": [11, 10], "from_kamar_kru_mandi": [3, 1]},
    [
        slot("bed_1", (4, 3), ["tidur"], 1),
        slot("bed_2", (4, 7), ["tidur"], 1),
        slot("meja", (7, 1), ["santai"], 1),
    ],
    [
        light((4, 2), "#8899ff", 0.7, 3),
        light((9, 4), "#8899ff", 0.7, 3),
        light((5, 9), "#8899ff", 0.7, 3),
    ],
    "#2a2a3a",
    [
        door("d_tengah_kamar_kru", (12, 10), "from_kamar_kru"),
        door("d_kamar_kru_mandi", (3, 0), "from_kamar_kru_mandi"),
    ],
)

# ------------------------------------------------------------------ kamar_mandi_kru 6x6
MANDI_KRU = room(
    6, 6, [(3, 5), (4, 5)],
    [
        prop("prop.ship.shower", (1, 1), (1, 2), True, "shower_kru"),
        prop("prop.ship.sink", (4, 1), (1, 1), True, "wastafel_kru"),
        prop("prop.ship.rug_a", (2, 3), (2, 1)),
        prop("prop.ship.plant_a", (1, 3), (1, 1)),
        prop("prop.ship.photo_rack", (1, 4), (1, 1)),
        prop("prop.ship.lamp_floor", (3, 3), (1, 1)),
    ],
    {"default": [2, 3], "from_mandi_kru": [3, 4]},
    [
        slot("shower", (2, 1), ["mandi"], 1),
        slot("wastafel", (3, 1), ["mandi"], 1),
    ],
    [
        light((2, 2), "#99ddff", 0.7, 3),
        light((4, 3), "#99ddff", 0.7, 3),
    ],
    "#20303a",
    [door("d_kamar_kru_mandi", (3, 5), "from_mandi_kru")],
)

# ------------------------------------------------------------------ storage 16x12
STORAGE = room(
    16, 12, [(10, 0), (11, 0), (6, 11), (7, 11)],
    [
        prop("prop.ship.shelf_a", (2, 2), (2, 1), True),
        prop("prop.ship.shelf_a", (2, 4), (2, 1), True),
        prop("prop.ship.shelf_a", (2, 6), (2, 1), True),
        prop("prop.ship.crate_a", (5, 2), (2, 2), True),
        prop("prop.ship.crate_a", (5, 6), (2, 2), True),
        prop("prop.ship.crate_a", (12, 8), (2, 2), True),
        prop("prop.ship.cargo_console", (12, 2), (2, 1), True, "konsol_kargo"),
        prop("prop.ship.hazard_lamp", (1, 1), (1, 1)),
        prop("prop.ship.plant_a", (13, 5), (1, 1)),
        prop("prop.ship.lamp_floor", (1, 9), (1, 1)),
        prop("prop.ship.rug_a", (7, 7), (2, 2)),
        prop("prop.ship.pipes_a", (1, 10), (2, 1)),
    ],
    {"default": [8, 6], "from_storage": [10, 1], "from_storage_mesin": [6, 10]},
    [
        slot("konsol_kargo", (11, 2), ["kerja"], 1),
        slot("rak", (4, 4), ["kerja"], 1),
    ],
    [
        light((3, 1), "#cccc88", 0.8, 4),
        light((13, 1), "#cccc88", 0.8, 4),
        light((3, 9), "#cccc88", 0.8, 4),
        light((13, 9), "#cccc88", 0.8, 4),
    ],
    "#26262f",
    [
        door("d_tengah_storage", (10, 0), "from_storage"),
        door("d_storage_mesin", (6, 11), "from_storage_mesin"),
    ],
)

# ------------------------------------------------------------------ ruang_mesin 18x12
RUANG_MESIN = room(
    18, 12, [(6, 0), (7, 0)],
    [
        prop("prop.ship.reactor", (8, 4), (2, 2), True, "inti_daya"),
        prop("prop.ship.panel_fuel", (1, 1), (1, 2), True, "panel_fuel"),
        prop("prop.ship.panel_oxygen", (16, 1), (1, 2), True, "panel_oxygen"),
        prop("prop.ship.panel_hull", (1, 8), (1, 1), True, "panel_hull"),
        prop("prop.ship.workbench", (4, 7), (2, 1), True, "bangku_kerja"),
        prop("prop.ship.upgrade_bench", (12, 7), (2, 1), True, "bangku_upgrade"),
        prop("prop.ship.pipes_a", (7, 9), (2, 1)),
        prop("prop.ship.hazard_lamp", (10, 2), (1, 1)),
        prop("prop.ship.plant_a", (16, 9), (1, 1)),
        prop("prop.ship.lamp_floor", (3, 2), (1, 1)),
        prop("prop.ship.window_small", (12, 0), (2, 1)),
        prop("prop.ship.table_low", (14, 9), (2, 1)),
    ],
    {"default": [9, 6], "from_mesin": [6, 1]},
    [
        slot("reaktor", (7, 4), ["kerja"], 2),
        slot("bangku_kerja", (4, 8), ["kerja"], 2),
        slot("panel_fuel", (2, 1), ["kerja"], 1),
    ],
    [
        light((3, 1), "#ff8866", 0.9, 4),
        light((14, 1), "#ff8866", 0.9, 4),
        light((4, 9), "#ff8866", 0.9, 4),
        light((13, 9), "#ff8866", 0.9, 4),
        light((9, 3), "#ff8866", 0.9, 4),
    ],
    "#3a2626",
    [door("d_storage_mesin", (6, 0), "from_mesin")],
)

NEW_ROOMS = {
    "ruang_meeting": MEETING,
    "pentri": PENTRI,
    "kamar_ryu": KAMAR_RYU,
    "kamar_mandi_ryu": MANDI_RYU,
    "kamar_kru": KAMAR_KRU,
    "kamar_mandi_kru": MANDI_KRU,
    "storage": STORAGE,
    "ruang_mesin": RUANG_MESIN,
}

SCENE_TMPL = """[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://src/world/room_base.gd" id="1_room_base"]

[node name="RoomBase" type="Node2D"]
script = ExtResource("1_room_base")

[node name="Floor" type="TileMapLayer" parent="."]

[node name="Walls" type="TileMapLayer" parent="."]
y_sort_enabled = true

[node name="Objects" type="Node2D" parent="."]
y_sort_enabled = true

[node name="Lights" type="Node2D" parent="."]

[node name="Overlay" type="Node2D" parent="."]
"""


def main() -> int:
    ROOMS_DIR.mkdir(parents=True, exist_ok=True)
    SCENES_DIR.mkdir(parents=True, exist_ok=True)
    for room_id, data in NEW_ROOMS.items():
        path = ROOMS_DIR / f"{room_id}.json"
        path.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
        print(f"OK: {path.relative_to(ROOT)}")
        (SCENES_DIR / f"{room_id}.tscn").write_text(SCENE_TMPL, encoding="utf-8")
        print(f"OK: {(SCENES_DIR / f'{room_id}.tscn').relative_to(ROOT)}")

    # ship_layout.json -> 10 ruangan
    order = [
        "kokpit", "ruang_tengah", "ruang_meeting", "pentri", "kamar_ryu",
        "kamar_mandi_ryu", "kamar_kru", "kamar_mandi_kru", "storage", "ruang_mesin",
    ]
    ambients = {
        "kokpit": "#2a1a40", "ruang_tengah": "#3a2a50", "ruang_meeting": "#2a2a40",
        "pentri": "#2a3a2a", "kamar_ryu": "#2a2a3a", "kamar_mandi_ryu": "#20303a",
        "kamar_kru": "#2a2a3a", "kamar_mandi_kru": "#20303a", "storage": "#26262f",
        "ruang_mesin": "#3a2626",
    }
    layout = {
        "rooms": [
            {
                "room_id": rid,
                "path": f"res://data/rooms/{rid}.json",
                "ambient": ambients[rid],
            }
            for rid in order
        ]
    }
    p = ROOT / "data" / "ship_layout.json"
    p.write_text(json.dumps(layout, indent=2) + "\n", encoding="utf-8")
    print(f"OK: data/ship_layout.json ({len(layout['rooms'])} ruangan)")

    # perbaiki spawn pintu d_kokpit_tengah di ruang_tengah (Phase 03)
    rt_path = ROOMS_DIR / "ruang_tengah.json"
    rt = json.loads(rt_path.read_text(encoding="utf-8"))
    changed = False
    for d in rt.get("doors", []):
        if d.get("door") == "d_kokpit_tengah" and d.get("spawn") != "from_kokpit":
            d["spawn"] = "from_kokpit"
            changed = True
    if changed:
        rt_path.write_text(json.dumps(rt, indent=2) + "\n", encoding="utf-8")
        print("OK: ruang_tengah.json - spawn d_kokpit_tengah -> from_kokpit")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
