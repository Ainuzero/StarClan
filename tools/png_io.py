#!/usr/bin/env python3
"""Helper baca/tulis PNG murni Python (stdlib struct + zlib, tanpa dependensi eksternal).

Mendukung pembacaan PNG non-interlaced (Gray, RGB, Indexed/PLTE, Gray+Alpha, RGBA)
dan penulisan RGBA8 deterministik. Dipakai bersama oleh alat pipeline aset Fase 02.
"""

from __future__ import annotations

import struct
import zlib
from pathlib import Path
from typing import List, Sequence, Tuple

RGBA = Tuple[int, int, int, int]
ImageData = Tuple[int, int, List[RGBA]]  # (width, height, pixels row-major)

PNG_SIG = b"\x89PNG\r\n\x1a\n"


def _paeth(a: int, b: int, c: int) -> int:
    p = a + b - c
    pa = abs(p - a)
    pb = abs(p - b)
    pc = abs(p - c)
    if pa <= pb and pa <= pc:
        return a
    if pb <= pc:
        return b
    return c


def _unfilter(raw: bytes, width: int, height: int, bpp: int, stride: int) -> bytearray:
    out = bytearray(height * stride)
    pos = 0
    for y in range(height):
        ftype = raw[pos]
        pos += 1
        row_start = y * stride
        prev_start = (y - 1) * stride
        for x in range(stride):
            val = raw[pos + x]
            left = out[row_start + x - bpp] if x >= bpp else 0
            up = out[prev_start + x] if y > 0 else 0
            up_left = out[prev_start + x - bpp] if (y > 0 and x >= bpp) else 0
            if ftype == 0:
                recon = val
            elif ftype == 1:
                recon = (val + left) & 0xFF
            elif ftype == 2:
                recon = (val + up) & 0xFF
            elif ftype == 3:
                recon = (val + ((left + up) >> 1)) & 0xFF
            elif ftype == 4:
                recon = (val + _paeth(left, up, up_left)) & 0xFF
            else:
                raise ValueError(f"Filter PNG tidak dikenal: {ftype}")
            out[row_start + x] = recon
        pos += stride
    return out


def _unpack_indices(row_bytes: bytes, width: int, bit_depth: int) -> List[int]:
    if bit_depth == 8:
        return list(row_bytes[:width])
    mask = (1 << bit_depth) - 1
    out: List[int] = []
    for byte in row_bytes:
        for shift in range(8 - bit_depth, -1, -bit_depth):
            out.append((byte >> shift) & mask)
            if len(out) == width:
                return out
    return out


def read_png(path: Path) -> ImageData:
    """Baca berkas PNG menjadi (width, height, list[(r, g, b, a)])."""
    data = path.read_bytes()
    if data[:8] != PNG_SIG:
        raise ValueError(f"Bukan file PNG valid: {path}")
    pos = 8
    width = 0
    height = 0
    bit_depth = 0
    color_type = 0
    interlace = 0
    plte: List[Tuple[int, int, int]] = []
    trns = b""
    idat_parts: List[bytes] = []

    while pos < len(data):
        length = struct.unpack(">I", data[pos:pos + 4])[0]
        ctype = data[pos + 4:pos + 8]
        chunk = data[pos + 8:pos + 8 + length]
        pos += 12 + length
        if ctype == b"IHDR":
            width, height, bit_depth, color_type, _comp, _filt, interlace = struct.unpack(
                ">IIBBBBB", chunk
            )
        elif ctype == b"PLTE":
            plte = [
                (chunk[i], chunk[i + 1], chunk[i + 2])
                for i in range(0, len(chunk), 3)
            ]
        elif ctype == b"tRNS":
            trns = chunk
        elif ctype == b"IDAT":
            idat_parts.append(chunk)
        elif ctype == b"IEND":
            break

    if interlace != 0:
        raise ValueError(f"PNG interlaced belum didukung: {path}")
    if width <= 0 or height <= 0:
        raise ValueError(f"Dimensi PNG tidak valid: {path}")

    channels_map = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}
    if color_type not in channels_map:
        raise ValueError(f"color_type PNG tidak didukung: {color_type}")
    channels = channels_map[color_type]
    bits_per_pixel = channels * bit_depth
    bpp = max(1, (bits_per_pixel + 7) // 8)
    stride = (width * bits_per_pixel + 7) // 8
    raw = zlib.decompress(b"".join(idat_parts))
    unfilt = _unfilter(raw, width, height, bpp, stride)

    pixels: List[RGBA] = []
    for y in range(height):
        row = bytes(unfilt[y * stride:(y + 1) * stride])
        if color_type == 6 and bit_depth == 8:
            for x in range(width):
                o = x * 4
                pixels.append((row[o], row[o + 1], row[o + 2], row[o + 3]))
        elif color_type == 2 and bit_depth == 8:
            trns_rgb = struct.unpack(">HHH", trns) if len(trns) == 6 else None
            for x in range(width):
                o = x * 3
                r, g, b = row[o], row[o + 1], row[o + 2]
                a = 0 if (trns_rgb and (r, g, b) == trns_rgb) else 255
                pixels.append((r, g, b, a))
        elif color_type == 3:
            idxs = _unpack_indices(row, width, bit_depth)
            for idx in idxs:
                r, g, b = plte[idx]
                a = trns[idx] if idx < len(trns) else 255
                pixels.append((r, g, b, a))
        elif color_type == 4 and bit_depth == 8:
            for x in range(width):
                o = x * 2
                v, a = row[o], row[o + 1]
                pixels.append((v, v, v, a))
        elif color_type == 0:
            idxs = _unpack_indices(row, width, bit_depth)
            scale = 255 // max(1, (1 << bit_depth) - 1)
            trns_v = struct.unpack(">H", trns)[0] if len(trns) == 2 else None
            for idx in idxs:
                v = idx * scale
                a = 0 if (trns_v is not None and idx == trns_v) else 255
                pixels.append((v, v, v, a))
        else:
            raise ValueError(f"Kombinasi bit_depth={bit_depth}, color_type={color_type} belum didukung")
    return width, height, pixels


def _chunk(ctype: bytes, data: bytes) -> bytes:
    crc = zlib.crc32(ctype + data) & 0xFFFFFFFF
    return struct.pack(">I", len(data)) + ctype + data + struct.pack(">I", crc)


def write_png(path: Path, width: int, height: int, pixels: Sequence[RGBA]) -> None:
    """Tulis RGBA8 PNG secara deterministik."""
    if len(pixels) != width * height:
        raise ValueError(f"Jumlah piksel {len(pixels)} != {width}x{height}")
    path.parent.mkdir(parents=True, exist_ok=True)
    raw = bytearray()
    for y in range(height):
        raw.append(0)  # filter None
        row_start = y * width
        for x in range(width):
            r, g, b, a = pixels[row_start + x]
            raw.extend((r & 0xFF, g & 0xFF, b & 0xFF, a & 0xFF))
    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    idat = zlib.compress(bytes(raw), level=6)
    encoded = PNG_SIG + _chunk(b"IHDR", ihdr) + _chunk(b"IDAT", idat) + _chunk(b"IEND", b"")
    path.write_bytes(encoded)


def new_canvas(width: int, height: int, color: RGBA = (0, 0, 0, 0)) -> List[RGBA]:
    return [color] * (width * height)


def set_px(pixels: List[RGBA], w: int, h: int, x: int, y: int, color: RGBA) -> None:
    if 0 <= x < w and 0 <= y < h:
        pixels[y * w + x] = color


def get_px(pixels: Sequence[RGBA], w: int, h: int, x: int, y: int) -> RGBA:
    if 0 <= x < w and 0 <= y < h:
        return pixels[y * w + x]
    return (0, 0, 0, 0)


def fill_rect(
    pixels: List[RGBA], w: int, h: int, x0: int, y0: int, rw: int, rh: int, color: RGBA
) -> None:
    for y in range(y0, y0 + rh):
        for x in range(x0, x0 + rw):
            set_px(pixels, w, h, x, y, color)


def blit(
    dst: List[RGBA], dw: int, dh: int, src: Sequence[RGBA], sw: int, sh: int, dx: int, dy: int
) -> None:
    for y in range(sh):
        for x in range(sw):
            c = src[y * sw + x]
            if c[3] > 0:
                set_px(dst, dw, dh, dx + x, dy + y, c)


def resize_nearest(
    src: Sequence[RGBA], sw: int, sh: int, dw: int, dh: int
) -> List[RGBA]:
    out = new_canvas(dw, dh)
    for y in range(dh):
        sy = min(sh - 1, (y * sh) // dh)
        for x in range(dw):
            sx = min(sw - 1, (x * sw) // dw)
            out[y * dw + x] = src[sy * sw + sx]
    return out


def hex_to_rgba(hx: str, alpha: int = 255) -> RGBA:
    s = hx.strip().lstrip("#")
    if len(s) != 6:
        raise ValueError(f"Format hex tak valid: {hx}")
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16), alpha)


def load_palette(path: Path) -> List[Tuple[int, int, int]]:
    colors: List[Tuple[int, int, int]] = []
    for raw_line in path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip().lstrip("#")
        if not line or line.startswith(";"):
            continue
        r, g, b, _ = hex_to_rgba(line)
        colors.append((r, g, b))
    return colors
