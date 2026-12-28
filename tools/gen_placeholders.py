#!/usr/bin/env python3
"""Generate deterministic 16x16 pixel-art placeholder PNG icons from tools/placeholder_specs.json.
Pure Python (stdlib only: struct, zlib, json, pathlib).
"""

from __future__ import annotations

import json
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def _parse_hex(hex_str: str) -> tuple[int, int, int]:
    cleaned = hex_str.lstrip("#")
    if len(cleaned) != 6:
        return (120, 140, 160)
    return (int(cleaned[0:2], 16), int(cleaned[2:4], 16), int(cleaned[4:6], 16))


def _clamp_byte(v: int) -> int:
    return max(0, min(255, v))


def _write_png(path: Path, width: int, height: int, rgba_rows: list[bytes]) -> None:
    def chunk(tag: bytes, data: bytes) -> bytes:
        crc = zlib.crc32(tag + data) & 0xFFFFFFFF
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", crc)

    raw = b"".join(b"\x00" + row for row in rgba_rows)
    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    idat = zlib.compress(raw, level=9)
    png_bytes = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", idat) + chunk(b"IEND", b"")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(png_bytes)


def _render_icon_rows(width: int, height: int, base_rgb: tuple[int, int, int], item_id: str) -> list[bytes]:
    r, g, b = base_rgb
    hi = (_clamp_byte(r + 42), _clamp_byte(g + 42), _clamp_byte(b + 42), 255)
    mid = (r, g, b, 255)
    sh = (_clamp_byte(r - 45), _clamp_byte(g - 45), _clamp_byte(b - 45), 255)
    border = (22, 34, 50, 255)
    transparent = (0, 0, 0, 0)

    seed = sum(ord(ch) * (idx + 1) for idx, ch in enumerate(item_id))
    rows: list[bytes] = []
    for y in range(height):
        row = bytearray()
        for x in range(width):
            if x == 0 or y == 0 or x == width - 1 or y == height - 1:
                px = transparent
            elif x == 1 or y == 1 or x == width - 2 or y == height - 2:
                px = border
            elif (x + y + seed) % 5 == 0 and 3 <= x <= width - 4 and 3 <= y <= height - 4:
                px = hi
            elif x < width // 2 and y < height // 2:
                px = hi if (x + y) % 2 == 0 else mid
            elif x > width - 5 or y > height - 5:
                px = sh
            else:
                px = mid
            row.extend(px)
        rows.append(bytes(row))
    return rows


def main() -> int:
    specs_path = ROOT / "tools" / "placeholder_specs.json"
    specs = json.loads(specs_path.read_text(encoding="utf-8"))
    icons = specs.get("icons", [])
    created = 0
    for entry in icons:
        rel_path = entry["path"]
        w, h = entry.get("size", [16, 16])
        rgb = _parse_hex(entry.get("color", "#68B8C4"))
        rows = _render_icon_rows(int(w), int(h), rgb, entry.get("id", "item"))
        _write_png(ROOT / rel_path, int(w), int(h), rows)
        created += 1
    print(f"Generated {created} placeholder icons.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
