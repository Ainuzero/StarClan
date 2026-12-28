#!/usr/bin/env python3
"""Validate the 10-room Saber layout, door graph, interactables, and Apollo assets."""

from __future__ import annotations

import json
import re
from collections import deque
from pathlib import Path

ROOM_IDS = {
    "kokpit", "ruang_tengah", "ruang_meeting", "kamar_ryu", "kamar_mandi_ryu",
    "kamar_kru", "kamar_mandi_kru", "pentri", "storage", "ruang_mesin",
}
DOOR_IDS = {
    "d_kokpit_tengah", "d_tengah_meeting", "d_tengah_pentri",
    "d_tengah_kamar_ryu", "d_tengah_kamar_kru", "d_kamar_ryu_mandi",
    "d_kamar_kru_mandi", "d_tengah_storage", "d_storage_mesin",
}
SIDES = {"top", "bottom", "left", "right"}
APOLLO_ASSETS = {
    "ship.apollo.hull_trim", "ship.apollo.bevel_left", "ship.apollo.bevel_right",
    "ship.apollo.cockpit_nose", "ship.apollo.thruster",
}


def _read(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def _intersects(a: list[int], b: list[int]) -> bool:
    return a[0] < b[0] + b[2] and b[0] < a[0] + a[2] and a[1] < b[1] + b[3] and b[1] < a[1] + a[3]


def _door_fits(door: dict, rooms: dict[str, dict]) -> bool:
    a = rooms[str(door.get("room_a", ""))]["rect"]
    b = rooms[str(door.get("room_b", ""))]["rect"]
    side_a = str(door.get("side_a", ""))
    side_b = str(door.get("side_b", ""))
    x, y = [int(value) for value in door.get("cell", [-1, -1])]
    width = int(door.get("width", 0))
    if side_a == "right" and side_b == "left":
        return a[0] + a[2] == b[0] and x == a[0] + a[2] - 1 and y >= max(a[1], b[1]) and y + width <= min(a[1] + a[3], b[1] + b[3])
    if side_a == "left" and side_b == "right":
        return b[0] + b[2] == a[0] and x == b[0] + b[2] - 1 and y >= max(a[1], b[1]) and y + width <= min(a[1] + a[3], b[1] + b[3])
    if side_a == "bottom" and side_b == "top":
        return a[1] + a[3] == b[1] and y == a[1] + a[3] - 1 and x >= max(a[0], b[0]) and x + width <= min(a[0] + a[2], b[0] + b[2])
    if side_a == "top" and side_b == "bottom":
        return b[1] + b[3] == a[1] and y == b[1] + b[3] - 1 and x >= max(a[0], b[0]) and x + width <= min(a[0] + a[2], b[0] + b[2])
    return False


def validate(root: Path, loc_id: dict, loc_en: dict, catalog_ids: set[str]) -> list[str]:
    errors: list[str] = []
    layout_path = root / "data" / "ship_layout.json"
    doors_path = root / "data" / "ship_doors.json"
    props_path = root / "data" / "interactables.json"
    if not all(path.exists() for path in (layout_path, doors_path, props_path)):
        return ["Ship world data requires ship_layout.json, ship_doors.json, and interactables.json"]

    layout = _read(layout_path)
    map_balance = _read(root / "data" / "balance.json").get("ship_map", {})
    width = int(map_balance.get("width", 0))
    height = int(map_balance.get("height", 0))
    if width != int(layout.get("width", -1)) or height != int(layout.get("height", -1)):
        errors.append("ship_map balance dimensions must match ship_layout.json")
    rooms_list = layout.get("rows", [])
    rooms = {str(row.get("id", "")): row for row in rooms_list if isinstance(row, dict)}
    if len(rooms) != 10 or set(rooms) != ROOM_IDS:
        errors.append("ship_layout.json must contain the ten documented rooms exactly once")

    for room_id, room in rooms.items():
        rect = room.get("rect", [])
        if not isinstance(rect, list) or len(rect) != 4:
            errors.append(f"Room '{room_id}' needs a four-value rect")
            continue
        x, y, w, h = [int(value) for value in rect]
        if w < 3 or h < 3 or x < 0 or y < 0 or x + w > width or y + h > height:
            errors.append(f"Room '{room_id}' has invalid map bounds")
        key = str(room.get("name_key", ""))
        if key not in loc_id or key not in loc_en:
            errors.append(f"Room '{room_id}' missing localized name '{key}'")
    room_values = list(rooms.items())
    for index, (first_id, first) in enumerate(room_values):
        for second_id, second in room_values[index + 1:]:
            first_rect = first.get("rect", [])
            second_rect = second.get("rect", [])
            if (
                isinstance(first_rect, list) and len(first_rect) == 4
                and isinstance(second_rect, list) and len(second_rect) == 4
                and _intersects(first_rect, second_rect)
            ):
                errors.append(f"Rooms '{first_id}' and '{second_id}' overlap")

    doors = _read(doors_path).get("rows", [])
    door_map = {str(row.get("id", "")): row for row in doors if isinstance(row, dict)}
    if len(door_map) != 9 or set(door_map) != DOOR_IDS:
        errors.append("ship_doors.json must contain the nine documented doors exactly once")
    graph: dict[str, set[str]] = {room_id: set() for room_id in rooms}
    for door_id, door in door_map.items():
        a = str(door.get("room_a", ""))
        b = str(door.get("room_b", ""))
        cell = door.get("cell", [])
        if a not in rooms or b not in rooms or a == b:
            errors.append(f"Door '{door_id}' references invalid rooms")
            continue
        if str(door.get("side_a", "")) not in SIDES or str(door.get("side_b", "")) not in SIDES:
            errors.append(f"Door '{door_id}' has invalid wall sides")
        if not isinstance(cell, list) or len(cell) != 2 or int(door.get("width", 0)) < 1:
            errors.append(f"Door '{door_id}' has invalid opening data")
            continue
        if not _door_fits(door, rooms):
            errors.append(f"Door '{door_id}' does not fit its connected room walls")
        graph[a].add(b)
        graph[b].add(a)
    if graph:
        reached: set[str] = set()
        queue = deque([next(iter(graph))])
        while queue:
            room_id = queue.popleft()
            if room_id in reached:
                continue
            reached.add(room_id)
            for neighbor in graph[room_id] - reached:
                queue.append(neighbor)
        if reached != set(rooms):
            errors.append("ship_doors.json must connect all ten rooms")

    props = _read(props_path).get("rows", [])
    prop_ids: set[str] = set()
    router_path = root / "src" / "world" / "interaction_router.gd"
    router = router_path.read_text(encoding="utf-8") if router_path.exists() else ""
    for prop in props:
        prop_id = str(prop.get("id", ""))
        if prop_id in prop_ids:
            errors.append(f"Duplicate interactable id '{prop_id}'")
        prop_ids.add(prop_id)
        room_id = str(prop.get("room_id", ""))
        cell = prop.get("cell", [])
        if room_id not in rooms or not isinstance(cell, list) or len(cell) != 2:
            errors.append(f"Interactable '{prop_id}' has an invalid room or cell")
            continue
        rect = rooms[room_id]["rect"]
        if not (rect[0] <= cell[0] < rect[0] + rect[2] and rect[1] <= cell[1] < rect[1] + rect[3]):
            errors.append(f"Interactable '{prop_id}' is outside room '{room_id}'")
        key = str(prop.get("name_key", ""))
        if key not in loc_id or key not in loc_en:
            errors.append(f"Interactable '{prop_id}' missing localized name '{key}'")
        action = str(prop.get("action", ""))
        if not action or not re.search(rf'&"{re.escape(action)}"', router):
            errors.append(f"Interactable '{prop_id}' action '{action}' is not routed or marked pending")
    if not props:
        errors.append("interactables.json must contain at least one prop")
    for asset_id in APOLLO_ASSETS:
        if asset_id not in catalog_ids:
            errors.append(f"Apollo asset '{asset_id}' is missing from asset_catalog.json")
    for scene in ("scenes/boot/boot.tscn", "scenes/game/game_root.tscn"):
        if not (root / scene).exists():
            errors.append(f"Missing playable scene: {scene}")
    return errors
