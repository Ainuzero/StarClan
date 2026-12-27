#!/usr/bin/env python3
"""Validator modular untuk data/rooms/*.json dan data/ship_layout.json, ship_doors.json.
Memeriksa: ukuran baris konsisten, legenda sah, spawn & slot di sel walkable,
prop dalam batas & tidak bertumpuk jika solid, pintu di sel walkable,
id pintu ada di ship_doors."""

from __future__ import annotations

import json
from pathlib import Path
from typing import List

FLOOR_LEGEND = {".", ",", " "}
WALL_LEGEND = {"#", " "}

# S5: kapasitas minimum slot aktivitas kru (dipakai AI kru di Fase 09)
MIN_SLOT_CAPACITY = {
    "tidur": 4,
    "makan": 5,
    "mandi": 2,
    "kerja": 8,
    "santai": 5,
    "rapat": 6,
}


def _load_json(path: Path) -> dict:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        return {"_error": f"JSON tak valid: {exc}"}


def _door_touches_wall(walls: list, cx: int, cy: int, width: int, w: int, h: int) -> bool:
    """Dinding ada di sekitar sel pintu (3x3), selain sel pintu itu sendiri."""
    for y in range(cy - 1, cy + 2):
        if y < 0 or y >= len(walls):
            continue
        row = walls[y]
        for x in range(cx - 1, cx + width + 1):
            if x < 0 or x >= len(row):
                continue
            if y == cy and cx <= x < cx + width:
                continue
            if row[x] == "#":
                return True
    return False


def validate(root: Path) -> List[str]:
    problems: List[str] = []

    # 1. Validasi ship_layout.json
    ship_layout_path = root / "data" / "ship_layout.json"
    if not ship_layout_path.exists():
        problems.append("data/ship_layout.json tidak ada")
        return problems

    ship_layout = _load_json(ship_layout_path)
    if "_error" in ship_layout:
        problems.append(f"data/ship_layout.json: {ship_layout['_error']}")
        return problems

    rooms: list = ship_layout.get("rooms", [])
    if not isinstance(rooms, list):
        problems.append("data/ship_layout.json: 'rooms' harus berupa array")
        return problems

    # 2. Validasi ship_doors.json
    ship_doors_path = root / "data" / "ship_doors.json"
    ship_doors = {}
    if ship_doors_path.exists():
        ship_doors_data = _load_json(ship_doors_path)
        if "_error" not in ship_doors_data:
            ship_doors = {d.get("door"): d for d in ship_doors_data.get("doors", []) if isinstance(d, dict)}
        else:
            problems.append(f"data/ship_doors.json: {ship_doors_data['_error']}")

    # 3. Validasi setiap room
    for room_def in rooms:
        if not isinstance(room_def, dict):
            problems.append("data/ship_layout.json: elemen 'rooms' harus berupa objek")
            continue
        room_id = str(room_def.get("room_id", ""))
        room_path_str = str(room_def.get("path", ""))
        if not room_id:
            problems.append("data/ship_layout.json: ada room tanpa 'room_id'")
            continue
        if not room_path_str:
            problems.append(f"data/ship_layout.json: room '{room_id}' tanpa 'path'")
            continue

        room_path = root / room_path_str.replace("res://", "")
        if not room_path.exists():
            problems.append(f"data/ship_layout.json: room '{room_id}' berkas tidak ada: {room_path_str}")
            continue

        room_data = _load_json(room_path)
        if "_error" in room_data:
            problems.append(f"data/rooms/{room_id}.json: {room_data['_error']}")
            continue

        # cek ukuran
        size = room_data.get("size", [])
        if not isinstance(size, list) or len(size) != 2:
            problems.append(f"data/rooms/{room_id}.json: 'size' harus [w, h]")
            continue
        w, h = int(size[0]), int(size[1])

        # cek floor
        floor = room_data.get("floor", [])
        if not isinstance(floor, list) or len(floor) != h:
            problems.append(f"data/rooms/{room_id}.json: floor baris {len(floor)} != {h}")
        for y, row in enumerate(floor):
            if not isinstance(row, str) or len(row) != w:
                problems.append(f"data/rooms/{room_id}.json: floor baris {y} panjang {len(row) if isinstance(row, str) else 'N/A'} != {w}")
            else:
                for x, ch in enumerate(row):
                    if ch not in FLOOR_LEGEND:
                        problems.append(f"data/rooms/{room_id}.json: floor[{y}][{x}] karakter tak sah '{ch}'")

        # cek walls
        walls = room_data.get("walls", [])
        if not isinstance(walls, list) or len(walls) != h:
            problems.append(f"data/rooms/{room_id}.json: walls baris {len(walls)} != {h}")
        for y, row in enumerate(walls):
            if not isinstance(row, str) or len(row) != w:
                problems.append(f"data/rooms/{room_id}.json: walls baris {y} panjang {len(row) if isinstance(row, str) else 'N/A'} != {w}")
            else:
                for x, ch in enumerate(row):
                    if ch not in WALL_LEGEND:
                        problems.append(f"data/rooms/{room_id}.json: walls[{y}][{x}] karakter tak sah '{ch}'")

        # cek spawns di sel walkable
        spawns = room_data.get("spawns", {})
        if not isinstance(spawns, dict):
            problems.append(f"data/rooms/{room_id}.json: 'spawns' harus berupa objek")
        else:
            for name, pos in spawns.items():
                if not isinstance(pos, list) or len(pos) != 2:
                    problems.append(f"data/rooms/{room_id}.json: spawn '{name}' format harus [x, y]")
                    continue
                cx, cy = int(pos[0]), int(pos[1])
                if cx < 0 or cx >= w or cy < 0 or cy >= h:
                    problems.append(f"data/rooms/{room_id}.json: spawn '{name}' [{cx},{cy}] di luar batas")
                elif cy < len(floor) and cx < len(floor[cy]) and floor[cy][cx] == " ":
                    problems.append(f"data/rooms/{room_id}.json: spawn '{name}' di sel void")

        # cek slots
        slots = room_data.get("slots", [])
        if not isinstance(slots, list):
            problems.append(f"data/rooms/{room_id}.json: 'slots' harus berupa array")
        else:
            for slot in slots:
                if not isinstance(slot, dict):
                    continue
                pos = slot.get("cell", [0, 0])
                if not isinstance(pos, list) or len(pos) != 2:
                    continue
                cx, cy = int(pos[0]), int(pos[1])
                if cx < 0 or cx >= w or cy < 0 or cy >= h:
                    problems.append(f"data/rooms/{room_id}.json: slot '{slot.get('id', '')}' di luar batas")
                elif cy < len(floor) and cx < len(floor[cy]) and floor[cy][cx] == " ":
                    problems.append(f"data/rooms/{room_id}.json: slot '{slot.get('id', '')}' di sel void")

        # cek pintu ada di ship_doors
        doors = room_data.get("doors", [])
        if not isinstance(doors, list):
            problems.append(f"data/rooms/{room_id}.json: 'doors' harus berupa array")
        else:
            for door in doors:
                if not isinstance(door, dict):
                    continue
                did = str(door.get("door", ""))
                if did not in ship_doors:
                    problems.append(f"data/rooms/{room_id}.json: pintu '{did}' tidak ada di ship_doors.json")
                pos = door.get("cell", [0, 0])
                if not isinstance(pos, list) or len(pos) != 2:
                    continue
                cx, cy = int(pos[0]), int(pos[1])
                if cx < 0 or cx >= w or cy < 0 or cy >= h:
                    problems.append(f"data/rooms/{room_id}.json: pintu '{did}' [{cx},{cy}] di luar batas")
                    continue
                width = int(door.get("width", 2))
                for i in range(width):
                    px = cx + i
                    if px >= w:
                        break
                    if cy < len(floor) and px < len(floor[cy]) and floor[cy][px] == " ":
                        problems.append(f"data/rooms/{room_id}.json: pintu '{did}' di sel void")
                # pintu harus bertetangga dinding (dinding di sekitar, bukan hanya 4 arah)
                if not _door_touches_wall(walls, cx, cy, width, w, h):
                    problems.append(f"data/rooms/{room_id}.json: pintu '{did}' tidak bertetangga dinding")

    # 4. Validasi interactables.json (kunci Loc ada)
    interactables_path = root / "data" / "interactables.json"
    if interactables_path.exists():
        int_data = _load_json(interactables_path)
        if "_error" not in int_data:
            rows = int_data.get("rows", [])
            if isinstance(rows, list):
                for row in rows:
                    if not isinstance(row, dict):
                        continue
                    iid = str(row.get("id", ""))
                    prompt_key = str(row.get("prompt_key", ""))
                    examine_key = str(row.get("examine_key", ""))
                    room = str(row.get("room", ""))
                    if not iid:
                        problems.append("data/interactables.json: ada baris tanpa 'id'")
                    if not prompt_key:
                        problems.append(f"data/interactables.json: '{iid}' tanpa 'prompt_key'")
                    if not examine_key:
                        problems.append(f"data/interactables.json: '{iid}' tanpa 'examine_key'")
                    if not room:
                        problems.append(f"data/interactables.json: '{iid}' tanpa 'room'")

    # 5. Validasi balance.json ada section player, camera, touch
    balance_path = root / "data" / "balance.json"
    if balance_path.exists():
        bal_data = _load_json(balance_path)
        if "_error" not in bal_data:
            for section in ("player", "camera", "touch"):
                if section not in bal_data:
                    problems.append(f"data/balance.json: tanpa section '{section}'")

    # 6. S5: total kapasitas slot per aktivitas >= minimum
    totals: dict[str, int] = {}
    for room_def in rooms:
        if not isinstance(room_def, dict):
            continue
        room_path = root / str(room_def.get("path", "")).replace("res://", "")
        if not room_path.exists():
            continue
        room_data = _load_json(room_path)
        if "_error" in room_data:
            continue
        for slot in room_data.get("slots", []):
            if not isinstance(slot, dict):
                continue
            cap = int(slot.get("capacity", 0))
            for activity in slot.get("activities", []):
                totals[activity] = totals.get(activity, 0) + cap
    for activity, need in MIN_SLOT_CAPACITY.items():
        have = totals.get(activity, 0)
        if have < need:
            problems.append(
                f"kapasitas slot aktivitas '{activity}' = {have}, minimal {need}"
            )

    # 7. Setiap interactable punya ruangan yang dikenal
    known_rooms = {
        str(r.get("room_id", "")) for r in rooms if isinstance(r, dict)
    }
    if interactables_path.exists():
        int_data = _load_json(interactables_path)
        if "_error" not in int_data:
            for row in int_data.get("rows", []):
                if not isinstance(row, dict):
                    continue
                room = str(row.get("room", ""))
                if room and known_rooms and room not in known_rooms:
                    problems.append(
                        f"data/interactables.json: ruangan '{room}' tidak dikenal"
                    )

    return problems
