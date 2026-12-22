#!/usr/bin/env python3
"""Validator modular Fase 03: data/ship_layout.json, data/ship_doors.json,
data/interactables.json, dan data/rooms/<room_id>.json.

Memeriksa: room id sesuai NAMING E-3, door id sesuai E-4, legenda peta,
prop dalam batas & tidak bertumpuk (solid), pintu walkable bertetangga dinding,
spawn/slot walkable, kunci Loc interactables ada di id.json & en.json.
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any, Dict, List, Set, Tuple

ROOM_IDS = [
    "kokpit", "ruang_tengah", "ruang_meeting", "kamar_ryu", "kamar_mandi_ryu",
    "kamar_kru", "kamar_mandi_kru", "pentri", "storage", "ruang_mesin",
]
DOOR_IDS = [
    "d_kokpit_tengah", "d_tengah_meeting", "d_tengah_pentri", "d_tengah_kamar_ryu",
    "d_tengah_kamar_kru", "d_kamar_ryu_mandi", "d_kamar_kru_mandi", "d_tengah_storage",
    "d_storage_mesin",
]
REQUIRED_LAYOUTS = ["kokpit", "ruang_tengah"]
FLOOR_LEGEND = {".", ",", " "}
WALL_LEGEND = {"#", " "}
NEIGHBORS = [(1, 0), (-1, 0), (0, 1), (0, -1)]


def _load(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8"))


def _rows(path: Path, root: Path) -> List[Dict[str, Any]]:
    if not path.exists():
        return []
    data = _load(path)
    rows = data.get("rows", [])
    return rows if isinstance(rows, list) else []


def _cell(v: Any) -> Tuple[int, int]:
    if isinstance(v, list) and len(v) >= 2:
        return int(v[0]), int(v[1])
    return -999, -999


def validate(root: Path) -> List[str]:
    problems: List[str] = []
    layout_rows = _rows(root / "data" / "ship_layout.json", root)
    if not layout_rows:
        problems.append("rooms: data/ship_layout.json kosong/tidak ada")
    room_ids = [str(r.get("id", "")) for r in layout_rows]
    if sorted(room_ids) != sorted(ROOM_IDS):
        problems.append("rooms: daftar room_id harus persis 10 room NAMING E-3")

    door_rows = _rows(root / "data" / "ship_doors.json", root)
    door_ids = [str(r.get("id", "")) for r in door_rows]
    if sorted(door_ids) != sorted(DOOR_IDS):
        problems.append("doors: daftar door_id harus persis 9 door NAMING E-4")
    door_map = {str(r.get("id", "")): r for r in door_rows}

    inter_rows = _rows(root / "data" / "interactables.json", root)
    inter_map = {str(r.get("id", "")): r for r in inter_rows}
    inter_rooms = {str(r.get("id", "")): str(r.get("room", "")) for r in inter_rows}

    id_loc = _load(root / "data" / "loc" / "id.json") if (root / "data" / "loc" / "id.json").exists() else {}
    en_loc = _load(root / "data" / "loc" / "en.json") if (root / "data" / "loc" / "en.json").exists() else {}

    for row in inter_rows:
        iid = str(row.get("id", ""))
        room = str(row.get("room", ""))
        if room not in ROOM_IDS:
            problems.append(f"interactables '{iid}': room tak valid '{room}'")
        if not str(row.get("action", "")).strip():
            problems.append(f"interactables '{iid}': action kosong")
        for key_field in ("prompt_key", "examine_key"):
            key = str(row.get(key_field, ""))
            if not key:
                problems.append(f"interactables '{iid}': {key_field} kosong")
            elif key not in id_loc or key not in en_loc:
                problems.append(f"interactables '{iid}': kunci Loc '{key}' tidak ada di id.json & en.json")

    layouts: Dict[str, Dict[str, Any]] = {}
    for room_id in ROOM_IDS:
        path = root / "data" / "rooms" / f"{room_id}.json"
        if not path.exists():
            if room_id in REQUIRED_LAYOUTS:
                problems.append(f"rooms: layout wajib tidak ada: {room_id}")
            continue
        lay = _load(path)
        layouts[room_id] = lay
        problems.extend(_validate_layout(room_id, lay, door_map, inter_rooms))

    # Sisi seberang pintu harus punya pintu yang cocok bila kedua layout ada
    for room_id, lay in layouts.items():
        for door in lay.get("doors", []):
            did = str(door.get("door", ""))
            other = _other_room(door_map.get(did, {}), room_id)
            if other and other in layouts:
                others = [str(d.get("door", "")) for d in layouts[other].get("doors", [])]
                if did not in others:
                    problems.append(f"doors: '{did}' ada di {room_id} tapi tidak di {other}")
    return problems


def _other_room(row: Dict[str, Any], here: str) -> str:
    a, b = str(row.get("room_a", "")), str(row.get("room_b", ""))
    if a == here:
        return b
    if b == here:
        return a
    return ""


def _validate_layout(room_id: str, lay: Dict[str, Any], door_map: Dict[str, Any], inter_rooms: Dict[str, str]) -> List[str]:
    out: List[str] = []
    size = lay.get("size", [0, 0])
    w, h = int(size[0]), int(size[1])
    floor_rows = lay.get("floor", [])
    wall_rows = lay.get("walls", [])
    if len(floor_rows) != h or any(len(str(r)) != w for r in floor_rows):
        out.append(f"{room_id}: floor harus {h} baris x {w} karakter")
        return out
    if len(wall_rows) != h or any(len(str(r)) != w for r in wall_rows):
        out.append(f"{room_id}: walls harus {h} baris x {w} karakter")
        return out
    for y, row in enumerate(floor_rows):
        for x, ch in enumerate(str(row)):
            if ch not in FLOOR_LEGEND:
                out.append(f"{room_id}: floor[{x},{y}] legenda tak sah '{ch}'")
    for y, row in enumerate(wall_rows):
        for x, ch in enumerate(str(row)):
            if ch not in WALL_LEGEND:
                out.append(f"{room_id}: walls[{x},{y}] legenda tak sah '{ch}'")

    def walkable(x: int, y: int) -> bool:
        if x < 0 or y < 0 or x >= w or y >= h:
            return False
        return str(floor_rows[y])[x] in (".", ",")

    def is_wall(x: int, y: int) -> bool:
        if x < 0 or y < 0 or x >= w or y >= h:
            return False
        return str(wall_rows[y])[x] == "#"

    used_solid: Set[Tuple[int, int]] = set()
    for prop in lay.get("props", []):
        pid = str(prop.get("id", ""))
        cx, cy = _cell(prop.get("cell"))
        fp = prop.get("footprint", [1, 1])
        fw, fh = int(fp[0]), int(fp[1])
        if cx < 0 or cy < 0 or cx + fw > w or cy + fh > h:
            out.append(f"{room_id}: prop '{pid}' di luar batas")
            continue
        if bool(prop.get("solid", False)):
            for dy in range(fh):
                for dx in range(fw):
                    c = (cx + dx, cy + dy)
                    if not walkable(*c):
                        out.append(f"{room_id}: prop solid '{pid}' di sel bukan lantai {c}")
                    if c in used_solid:
                        out.append(f"{room_id}: prop solid '{pid}' bertumpuk di {c}")
                    used_solid.add(c)
        inter = prop.get("interact", None)
        if inter not in (None, ""):
            if str(inter) not in inter_map_ok(inter_rooms):
                out.append(f"{room_id}: prop '{pid}' interact '{inter}' tak terdaftar")
            elif inter_rooms.get(str(inter)) != room_id:
                out.append(f"{room_id}: prop '{pid}' interact '{inter}' milik ruangan lain")

    spawns = lay.get("spawns", {})
    for name, val in spawns.items():
        c = _cell(val)
        if not walkable(*c):
            out.append(f"{room_id}: spawn '{name}' tidak walkable {c}")
    for slot in lay.get("slots", []):
        c = _cell(slot.get("cell"))
        if not walkable(*c):
            out.append(f"{room_id}: slot '{slot.get('id', '')}' tidak walkable {c}")
    for light in lay.get("lights", []):
        c = _cell(light.get("cell"))
        if c[0] < 0 or c[1] < 0 or c[0] >= w or c[1] >= h:
            out.append(f"{room_id}: lampu di luar batas {c}")

    seen_doors: Set[str] = set()
    for door in lay.get("doors", []):
        did = str(door.get("door", ""))
        if did in seen_doors:
            out.append(f"{room_id}: pintu ganda '{did}'")
        seen_doors.add(did)
        if did not in door_map:
            out.append(f"{room_id}: pintu '{did}' tak ada di ship_doors")
            continue
        drow = door_map[did]
        if room_id not in (str(drow.get("room_a", "")), str(drow.get("room_b", ""))):
            out.append(f"{room_id}: pintu '{did}' bukan milik ruangan ini")
        cx, cy = _cell(door.get("cell"))
        width = int(door.get("width", 2))
        touches_wall = False
        for i in range(width):
            c = (cx + i, cy)
            if not walkable(*c):
                out.append(f"{room_id}: pintu '{did}' sel {c} tidak walkable")
            for nx, ny in NEIGHBORS:
                if is_wall(c[0] + nx, c[1] + ny):
                    touches_wall = True
        if not touches_wall:
            out.append(f"{room_id}: pintu '{did}' tidak bertetangga dinding")
        sp = str(door.get("spawn", ""))
        if sp not in spawns:
            out.append(f"{room_id}: pintu '{did}' spawn '{sp}' tak ada di spawns")
    return out


def inter_map_ok(inter_rooms: Dict[str, str]) -> Dict[str, str]:
    return inter_rooms
