#!/usr/bin/env python3
"""Validator modular untuk data/ship_world.json (peta kapal SATU area).

Memeriksa:
- Grid global: panjang baris == size.x, jumlah baris == size.y, legenda sah.
- Region: rect/origin valid, spawn & slot di sel lantai, prop tidak keluar batas.
- Slot: solid prop tidak bertumpuk; kapasitas minimum per aktivitas.
- Pintu: sel bukaan ada di grid, sel itu lantai (lubuk) & terjangkau dari kokpit.
- Interactable: punya ruangan yang dikenal; kunci Loc prompt & examine ada di id+en.
- Seluruh ruangan & pintu saling terhubung (flood fill dari spawn default kokpit).
"""

from __future__ import annotations

import json
from collections import deque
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


def validate(root: Path) -> List[str]:
    problems: List[str] = []
    world_path = root / "data" / "ship_world.json"
    if not world_path.exists():
        return ["data/ship_world.json tidak ada"]
    world = _load_json(world_path)
    if "_error" in world:
        return [f"data/ship_world.json: {world['_error']}"]

    size = world.get("size", [])
    if not isinstance(size, list) or len(size) != 2:
        return ["data/ship_world.json: 'size' harus [w, h]"]
    w, h = int(size[0]), int(size[1])

    floor = world.get("floor", [])
    walls = world.get("walls", [])
    if len(floor) != h:
        problems.append(f"ship_world.json: floor baris {len(floor)} != {h}")
    if len(walls) != h:
        problems.append(f"ship_world.json: walls baris {len(walls)} != {h}")
    for y, row in enumerate(floor):
        if not isinstance(row, str) or len(row) != w:
            problems.append(f"ship_world.json: floor baris {y} panjang != {w}")
        else:
            for x, ch in enumerate(row):
                if ch not in FLOOR_LEGEND:
                    problems.append(f"ship_world.json: floor[{y}][{x}] karakter tak sah '{ch}'")
    for y, row in enumerate(walls):
        if not isinstance(row, str) or len(row) != w:
            problems.append(f"ship_world.json: walls baris {y} panjang != {w}")
        else:
            for x, ch in enumerate(row):
                if ch not in WALL_LEGEND:
                    problems.append(f"ship_world.json: walls[{y}][{x}] karakter tak sah '{ch}'")

    regions = world.get("regions", [])
    if not isinstance(regions, list):
        return problems + ["ship_world.json: 'regions' harus array"]

    # kumpulkan sel solid (prop) + validasi region
    solid: set[tuple[int, int]] = set()
    origin_of: dict[str, tuple[int, int]] = {}
    for reg in regions:
        if not isinstance(reg, dict):
            continue
        room_id = str(reg.get("room_id", ""))
        rect = reg.get("rect", [0, 0, 0, 0])
        origin = reg.get("origin", [0, 0])
        ox, oy = int(origin[0]), int(origin[1])
        origin_of[room_id] = (ox, oy)
        if len(rect) != 4:
            problems.append(f"region '{room_id}': rect harus [x,y,w,h]")
            continue
        rx, ry, rw, rh = int(rect[0]), int(rect[1]), int(rect[2]), int(rect[3])
        if ox != rx + 1 or oy != ry + 1:
            problems.append(f"region '{room_id}': origin harus = rect + 1 (ring dinding 1 sel)")
        if rw < 3 or rh < 3:
            problems.append(f"region '{room_id}': rect minimal 3x3")
        for p in reg.get("props", []):
            if not isinstance(p, dict):
                continue
            cell = p.get("cell", [0, 0])
            fp = p.get("footprint", [1, 1])
            if not isinstance(cell, list) or len(cell) < 2:
                continue
            if not isinstance(fp, list) or len(fp) < 2:
                continue
            cx, cy = int(cell[0]) + ox, int(cell[1]) + oy
            fw, fh = int(fp[0]), int(fp[1])
            if cx < 0 or cy < 0 or cx + fw > w or cy + fh > h:
                problems.append(f"prop '{p.get('id', '')}' region '{room_id}' keluar batas")
                continue
            if p.get("solid"):
                for dy in range(fh):
                    for dx in range(fw):
                        pos = (cx + dx, cy + dy)
                        if pos in solid:
                            problems.append(f"prop solid bertumpuk di {pos}")
                        solid.add(pos)
        for sname, s in reg.get("spawns", {}).items():
            if not isinstance(s, list) or len(s) < 2:
                problems.append(f"spawn '{sname}' region '{room_id}' format harus [x,y]")
                continue
            cx, cy = int(s[0]) + ox, int(s[1]) + oy
            if not (0 <= cx < w and 0 <= cy < h):
                problems.append(f"spawn '{sname}' region '{room_id}' di luar batas")
            elif floor[cy][cx] != ".":
                problems.append(f"spawn '{sname}' region '{room_id}' bukan lantai")
            elif (cx, cy) in solid:
                problems.append(f"spawn '{sname}' region '{room_id}' di prop solid")
        for sl in reg.get("slots", []):
            if not isinstance(sl, dict):
                continue
            cell = sl.get("cell", [0, 0])
            if not isinstance(cell, list) or len(cell) < 2:
                continue
            cx, cy = int(cell[0]) + ox, int(cell[1]) + oy
            if not (0 <= cx < w and 0 <= cy < h):
                problems.append(f"slot '{sl.get('id', '')}' region '{room_id}' di luar batas")
            elif floor[cy][cx] != ".":
                problems.append(f"slot '{sl.get('id', '')}' region '{room_id}' bukan lantai")
            elif (cx, cy) in solid:
                problems.append(f"slot '{sl.get('id', '')}' region '{room_id}' di prop solid")

    # kapasitas slot per aktivitas
    totals: dict[str, int] = {}
    for reg in regions:
        if not isinstance(reg, dict):
            continue
        for sl in reg.get("slots", []):
            if not isinstance(sl, dict):
                continue
            cap = int(sl.get("capacity", 0))
            for activity in sl.get("activities", []):
                totals[activity] = totals.get(activity, 0) + cap
    for activity, need in MIN_SLOT_CAPACITY.items():
        have = totals.get(activity, 0)
        if have < need:
            problems.append(f"kapasitas slot aktivitas '{activity}' = {have}, minimal {need}")

    # konektivitas dari spawn default kokpit
    start = None
    for reg in regions:
        if isinstance(reg, dict) and str(reg.get("room_id", "")) == "kokpit":
            ox, oy = origin_of["kokpit"]
            s = reg.get("spawns", {}).get("default")
            if isinstance(s, list) and len(s) >= 2:
                start = (int(s[0]) + ox, int(s[1]) + oy)
    if start is None:
        problems.append("ship_world.json: tidak ada spawn default di kokpit")
        return problems
    seen = {start}
    q = deque([start])
    while q:
        cx, cy = q.popleft()
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = cx + dx, cy + dy
            if not (0 <= nx < w and 0 <= ny < h):
                continue
            if floor[ny][nx] != "." or (nx, ny) in solid or (nx, ny) in seen:
                continue
            seen.add((nx, ny))
            q.append((nx, ny))
    for reg in regions:
        if not isinstance(reg, dict):
            continue
        room_id = str(reg.get("room_id", ""))
        ox, oy = origin_of.get(room_id, (0, 0))
        for sname, s in reg.get("spawns", {}).items():
            if not isinstance(s, list) or len(s) < 2:
                continue
            pos = (int(s[0]) + ox, int(s[1]) + oy)
            if pos not in seen:
                problems.append(f"spawn '{sname}' region '{room_id}' tidak terjangkau dari kokpit")
    for door in world.get("doors", []):
        if not isinstance(door, dict):
            continue
        for c in door.get("cells", []):
            if not isinstance(c, list) or len(c) < 2:
                continue
            pos = (int(c[0]), int(c[1]))
            if not (0 <= pos[0] < w and 0 <= pos[1] < h):
                problems.append(f"pintu '{door.get('id', '')}' sel {pos} di luar batas")
                continue
            if floor[pos[1]][pos[0]] != ".":
                problems.append(f"pintu '{door.get('id', '')}' sel {pos} bukan lantai")
            if walls[pos[1]][pos[0]] != " ":
                problems.append(f"pintu '{door.get('id', '')}' sel {pos} masih ada dinding")
            if pos not in seen:
                problems.append(f"pintu '{door.get('id', '')}' sel {pos} tidak terjangkau")

    # interactables: ruangan dikenal + kunci Loc ada
    inter_path = root / "data" / "interactables.json"
    known_rooms = {str(r.get("room_id", "")) for r in regions if isinstance(r, dict)}
    loc_keys: dict[str, set[str]] = {}
    for lang in ("id", "en"):
        p = root / "data" / "loc" / f"{lang}.json"
        data = _load_json(p)
        loc_keys[lang] = set(data.keys()) if isinstance(data, dict) else set()
    if inter_path.exists():
        inter = _load_json(inter_path)
        if "_error" not in inter:
            for row in inter.get("rows", []):
                if not isinstance(row, dict):
                    continue
                rid = str(row.get("id", ""))
                room = str(row.get("room", ""))
                if not rid:
                    problems.append("interactables.json: ada baris tanpa 'id'")
                    continue
                if not room:
                    problems.append(f"interactables.json: '{rid}' tanpa 'room'")
                elif known_rooms and room not in known_rooms:
                    problems.append(f"interactables.json: ruangan '{room}' tidak dikenal")
                for key in (str(row.get("prompt_key", "")), str(row.get("examine_key", ""))):
                    if not key:
                        problems.append(f"interactables.json: '{rid}' tanpa kunci Loc")
                        continue
                    for lang in ("id", "en"):
                        if key not in loc_keys.get(lang, set()):
                            problems.append(f"interactables.json: '{rid}' kunci '{key}' tidak ada di loc/{lang}.json")
    return problems
