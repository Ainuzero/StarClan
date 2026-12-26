#!/usr/bin/env python3
"""stylize_pixelart.py: selaraskan aset PNG ke gaya pixel art StarClan (palet starclan_50,
repixelate, grade OKLab hangat/dingin, sel-out outline, normal map, mask emisif, idempoten).

Pure-Python (tanpa Pillow/numpy) agar berjalan di Android/Termux maupun CI.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import sys
from collections import Counter
from pathlib import Path
from typing import Dict, List, Optional, Sequence, Tuple

sys.path.insert(0, str(Path(__file__).resolve().parent))
import png_io  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_PALETTE = ROOT / "tools" / "palettes" / "starclan_50.hex"

RGB = Tuple[int, int, int]
RGBA = Tuple[int, int, int, int]
OKLab = Tuple[float, float, float]

BAYER_2X2 = ((0, 2), (3, 1))
PRESETS = ("tile16", "prop", "character", "ship", "planet", "ui", "icon")

PRESET_DEFAULTS: Dict[str, Dict[str, object]] = {
    "tile16": {"target_px": 16, "outline": "none", "dither": False},
    "prop": {"target_px": 0, "outline": "sel", "dither": False},
    "character": {"target_px": 0, "outline": "sel", "dither": False},
    "ship": {"target_px": 0, "outline": "sel", "dither": True},
    "planet": {"target_px": 0, "outline": "none", "dither": True},
    "ui": {"target_px": 0, "outline": "sel", "dither": False},
    "icon": {"target_px": 32, "outline": "sel", "dither": False},
}


def _srgb_to_linear(c: int) -> float:
    x = c / 255.0
    return x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4


def rgb_to_oklab(rgb: RGB) -> OKLab:
    r = _srgb_to_linear(rgb[0])
    g = _srgb_to_linear(rgb[1])
    b = _srgb_to_linear(rgb[2])
    l = 0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b
    m = 0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b
    s = 0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b
    l_ = math.copysign(abs(l) ** (1.0 / 3.0), l)
    m_ = math.copysign(abs(m) ** (1.0 / 3.0), m)
    s_ = math.copysign(abs(s) ** (1.0 / 3.0), s)
    L = 0.2104542553 * l_ + 0.7936177850 * m_ - 0.0040720468 * s_
    a = 1.9779984951 * l_ - 2.4285922050 * m_ + 0.4505937099 * s_
    bb = 0.0259040371 * l_ + 0.7827717662 * m_ - 0.8086757660 * s_
    return (L, a, bb)


def _oklab_dist_sq(x: OKLab, y: OKLab) -> float:
    return (x[0] - y[0]) ** 2 + (x[1] - y[1]) ** 2 + (x[2] - y[2]) ** 2


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def detect_pixel_scale(w: int, h: int, pixels: Sequence[RGBA]) -> int:
    """Deteksi apakah gambar merupakan hasil upscale integer n×."""
    max_s = min(8, w, h)
    for scale in range(max_s, 1, -1):
        if w % scale != 0 or h % scale != 0:
            continue
        ok = True
        for by in range(0, h, scale):
            for bx in range(0, w, scale):
                ref = pixels[by * w + bx]
                for dy in range(scale):
                    for dx in range(scale):
                        if pixels[(by + dy) * w + (bx + dx)] != ref:
                            ok = False
                            break
                    if not ok:
                        break
                if not ok:
                    break
            if not ok:
                break
        if ok:
            return scale
    return 1


def downsample_mode(w: int, h: int, pixels: Sequence[RGBA], scale: int) -> Tuple[int, int, List[RGBA]]:
    if scale <= 1:
        return w, h, list(pixels)
    nw, nh = w // scale, h // scale
    out: List[RGBA] = []
    for by in range(nh):
        for bx in range(nw):
            cnt: Counter = Counter()
            for dy in range(scale):
                for dx in range(scale):
                    cnt[pixels[(by * scale + dy) * w + (bx * scale + dx)]] += 1
            out.append(cnt.most_common(1)[0][0])
    return nw, nh, out


def repixelate(
    w: int, h: int, pixels: Sequence[RGBA], target_px: int
) -> Tuple[int, int, List[RGBA]]:
    """Perkecil/sesuaikan ke target_px (sisi terbesar atau persegi jika w==h)."""
    if target_px <= 0 or (w == target_px and h == target_px):
        return w, h, list(pixels)
    if w >= h:
        nw = target_px
        nh = max(1, round(h * (target_px / w)))
    else:
        nh = target_px
        nw = max(1, round(w * (target_px / h)))
    out: List[RGBA] = []
    for y in range(nh):
        y0 = (y * h) // nh
        y1 = max(y0 + 1, ((y + 1) * h) // nh)
        for x in range(nw):
            x0 = (x * w) // nw
            x1 = max(x0 + 1, ((x + 1) * w) // nw)
            opaque: List[RGBA] = []
            total = 0
            for sy in range(y0, min(h, y1)):
                for sx in range(x0, min(w, x1)):
                    total += 1
                    p = pixels[sy * w + sx]
                    if p[3] >= 128:
                        opaque.append(p)
            if len(opaque) * 2 < total:
                out.append((0, 0, 0, 0))
            else:
                cnt = Counter(opaque)
                top_color, top_count = cnt.most_common(1)[0]
                if top_count * 2 >= len(opaque):
                    out.append((top_color[0], top_color[1], top_color[2], 255))
                else:
                    r = sum(p[0] for p in opaque) // len(opaque)
                    g = sum(p[1] for p in opaque) // len(opaque)
                    b = sum(p[2] for p in opaque) // len(opaque)
                    out.append((r, g, b, 255))
    return nw, nh, _clean_orphans(nw, nh, out)


def _clean_orphans(w: int, h: int, pixels: List[RGBA]) -> List[RGBA]:
    out = list(pixels)
    for y in range(1, h - 1):
        for x in range(1, w - 1):
            cur = pixels[y * w + x]
            neighbors = [
                pixels[(y + dy) * w + (x + dx)]
                for dy in (-1, 0, 1)
                for dx in (-1, 0, 1)
                if not (dx == 0 and dy == 0)
            ]
            top_color, top_count = Counter(neighbors).most_common(1)[0]
            if top_count >= 6 and cur != top_color and top_color[3] == cur[3]:
                out[y * w + x] = top_color
    return out


def _grade_oklab(lab: OKLab) -> OKLab:
    L, a, b = lab
    # Kontras ringan di sekitar midtone
    L = max(0.0, min(1.0, 0.5 + (L - 0.5) * 1.06))
    # Saturasi tengah x1.10
    a *= 1.10
    b *= 1.10
    # Cool shadow (hue ~250 deg: -a, -b), warm highlight (hue ~40 deg: +a, +b)
    if L < 0.45:
        t = (0.45 - L) / 0.45
        a -= 0.008 * t
        b -= 0.022 * t
    elif L > 0.55:
        t = (L - 0.55) / 0.45
        a += 0.014 * t
        b += 0.020 * t
    return (L, a, b)


def quantize_palette(
    w: int,
    h: int,
    pixels: Sequence[RGBA],
    palette: Sequence[RGB],
    use_dither: bool,
) -> List[RGBA]:
    pal_labs = [rgb_to_oklab(c) for c in palette]
    out: List[RGBA] = []
    for y in range(h):
        for x in range(w):
            r, g, b, a = pixels[y * w + x]
            if a < 128:
                out.append((0, 0, 0, 0))
                continue
            lab = _grade_oklab(rgb_to_oklab((r, g, b)))
            if use_dither:
                bias = ((BAYER_2X2[y & 1][x & 1] / 4.0) - 0.375) * 0.035
                lab = (max(0.0, min(1.0, lab[0] + bias)), lab[1], lab[2])
            best_idx = 0
            best_d = _oklab_dist_sq(lab, pal_labs[0])
            for i in range(1, len(pal_labs)):
                d = _oklab_dist_sq(lab, pal_labs[i])
                if d < best_d:
                    best_d = d
                    best_idx = i
            pr, pg, pb = palette[best_idx]
            out.append((pr, pg, pb, 255))
    return out


def _pick_dark_outline(neighbor_rgbs: Sequence[RGB], palette: Sequence[RGB]) -> RGB:
    """Pilih warna palet yang lebih gelap dari tetangga namun bukan hitam murni."""
    avg_L = sum(rgb_to_oklab(c)[0] for c in neighbor_rgbs) / max(1, len(neighbor_rgbs))
    target_L = max(0.08, avg_L * 0.48)
    avg_a = sum(rgb_to_oklab(c)[1] for c in neighbor_rgbs) / max(1, len(neighbor_rgbs))
    avg_b = sum(rgb_to_oklab(c)[2] for c in neighbor_rgbs) / max(1, len(neighbor_rgbs))
    candidates = [c for c in palette if c != (5, 4, 10) and c != (0, 0, 0)]
    if not candidates:
        candidates = list(palette)
    best = candidates[0]
    best_d = _oklab_dist_sq((target_L, avg_a * 0.6, avg_b * 0.6 - 0.015), rgb_to_oklab(best))
    for c in candidates[1:]:
        d = _oklab_dist_sq((target_L, avg_a * 0.6, avg_b * 0.6 - 0.015), rgb_to_oklab(c))
        if d < best_d:
            best_d = d
            best = c
    return best


def apply_selective_outline(
    w: int, h: int, pixels: Sequence[RGBA], palette: Sequence[RGB]
) -> List[RGBA]:
    out = list(pixels)
    for y in range(h):
        for x in range(w):
            if pixels[y * w + x][3] > 0:
                continue
            neighbors: List[RGB] = []
            for dx, dy in ((0, -1), (0, 1), (-1, 0), (1, 0)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h:
                    p = pixels[ny * w + nx]
                    if p[3] > 0:
                        neighbors.append((p[0], p[1], p[2]))
            if neighbors:
                oc = _pick_dark_outline(neighbors, palette)
                out[y * w + x] = (oc[0], oc[1], oc[2], 255)
    return out


def generate_normal_map(w: int, h: int, pixels: Sequence[RGBA]) -> List[RGBA]:
    """Tinggi semu = luminans + jarak sederhana ke tepi alfa, lalu gradien Sobel."""
    lum = [0.0] * (w * h)
    dist = [0.0] * (w * h)
    for y in range(h):
        for x in range(w):
            r, g, b, a = pixels[y * w + x]
            if a > 0:
                lum[y * w + x] = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0
                # Jarak aproksimasi Manhattan terbatas (radius 3)
                d_edge = 3.0
                for dy in range(-3, 4):
                    for dx in range(-3, 4):
                        nx, ny = x + dx, y + dy
                        if nx < 0 or nx >= w or ny < 0 or ny >= h or pixels[ny * w + nx][3] == 0:
                            d = abs(dx) + abs(dy)
                            if d < d_edge:
                                d_edge = float(d)
                dist[y * w + x] = d_edge / 3.0
    height = [0.55 * lum[i] + 0.45 * dist[i] for i in range(w * h)]
    out: List[RGBA] = []
    for y in range(h):
        for x in range(w):
            if pixels[y * w + x][3] == 0:
                out.append((128, 128, 255, 0))
                continue
            def h_at(px: int, py: int) -> float:
                cx = max(0, min(w - 1, px))
                cy = max(0, min(h - 1, py))
                return height[cy * w + cx]
            gx = (
                -h_at(x - 1, y - 1) - 2.0 * h_at(x - 1, y) - h_at(x - 1, y + 1)
                + h_at(x + 1, y - 1) + 2.0 * h_at(x + 1, y) + h_at(x + 1, y + 1)
            )
            gy = (
                -h_at(x - 1, y - 1) - 2.0 * h_at(x, y - 1) - h_at(x + 1, y - 1)
                + h_at(x - 1, y + 1) + 2.0 * h_at(x, y + 1) + h_at(x + 1, y + 1)
            )
            nx = -gx * 1.6
            ny = -gy * 1.6
            nz = 1.0
            inv_len = 1.0 / math.sqrt(nx * nx + ny * ny + nz * nz)
            out.append((
                max(0, min(255, round((nx * inv_len * 0.5 + 0.5) * 255.0))),
                max(0, min(255, round((ny * inv_len * 0.5 + 0.5) * 255.0))),
                max(0, min(255, round((nz * inv_len * 0.5 + 0.5) * 255.0))),
                255,
            ))
    return out


def generate_emissive_mask(w: int, h: int, pixels: Sequence[RGBA]) -> List[RGBA]:
    """Ekstrak piksel terang dari ramp amber/cyan untuk lampu & konsol."""
    amber_cyan = {
        (240, 170, 47), (255, 216, 107), (255, 240, 184),
        (31, 163, 181), (95, 224, 224), (182, 251, 243),
    }
    out: List[RGBA] = []
    for r, g, b, a in pixels:
        if a > 0 and (r, g, b) in amber_cyan:
            out.append((r, g, b, 255))
        else:
            out.append((0, 0, 0, 0))
    return out


def stylize_file(
    src_path: Path,
    dst_path: Path,
    preset: str,
    target_px: Optional[int] = None,
    palette_path: Path = DEFAULT_PALETTE,
    outline: Optional[str] = None,
    make_normal: bool = False,
    make_emissive: bool = False,
    seed: int = 1,
    dry_run: bool = False,
) -> bool:
    """Jalankan stylize. Mengembalikan True bila menulis output, False bila dilewati (idempoten)."""
    pconf = PRESET_DEFAULTS[preset]
    eff_target = int(target_px if target_px is not None else pconf["target_px"])
    eff_outline = str(outline if outline is not None else pconf["outline"])
    eff_dither = bool(pconf["dither"])

    in_hash = sha256_file(src_path)
    pal_hash = sha256_file(palette_path)
    meta_path = dst_path.with_suffix(".meta.json")
    expected_meta = {
        "source": str(src_path.as_posix()),
        "preset": preset,
        "target_px": eff_target,
        "outline": eff_outline,
        "normal": make_normal,
        "emissive": make_emissive,
        "seed": seed,
        "input_sha256": in_hash,
        "palette_sha256": pal_hash,
    }
    if meta_path.exists() and dst_path.exists():
        try:
            old_meta = json.loads(meta_path.read_text(encoding="utf-8"))
            if old_meta == expected_meta:
                return False
        except json.JSONDecodeError:
            pass

    if dry_run:
        return True

    palette = png_io.load_palette(palette_path)
    w, h, pixels = png_io.read_png(src_path)
    scale = detect_pixel_scale(w, h, pixels)
    if scale > 1:
        w, h, pixels = downsample_mode(w, h, pixels, scale)
    if eff_target > 0:
        w, h, pixels = repixelate(w, h, pixels, eff_target)
    pixels = quantize_palette(w, h, pixels, palette, eff_dither)
    if eff_outline == "sel":
        pixels = apply_selective_outline(w, h, pixels, palette)

    png_io.write_png(dst_path, w, h, pixels)
    if make_normal:
        n_path = dst_path.with_name(f"{dst_path.stem}_n.png")
        png_io.write_png(n_path, w, h, generate_normal_map(w, h, pixels))
    if make_emissive:
        e_path = dst_path.with_name(f"{dst_path.stem}_e.png")
        png_io.write_png(e_path, w, h, generate_emissive_mask(w, h, pixels))
    meta_path.write_text(json.dumps(expected_meta, indent=2) + "\n", encoding="utf-8")
    return True


def main(argv: Optional[Sequence[str]] = None) -> int:
    parser = argparse.ArgumentParser(description="Stylize aset PNG ke palet StarClan HD-2D")
    parser.add_argument("input", help="Path PNG sumber")
    parser.add_argument("output", help="Path PNG keluaran")
    parser.add_argument("--preset", required=True, choices=PRESETS)
    parser.add_argument("--target-px", type=int, default=None)
    parser.add_argument("--palette", default=str(DEFAULT_PALETTE))
    parser.add_argument("--outline", choices=("sel", "none"), default=None)
    parser.add_argument("--normal", action="store_true")
    parser.add_argument("--emissive", action="store_true")
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args(argv)

    src = Path(args.input)
    dst = Path(args.output)
    pal = Path(args.palette)
    if not src.exists():
        print(f"ERROR: input tidak ditemukan: {src}", file=sys.stderr)
        return 1
    if not pal.exists():
        print(f"ERROR: palet tidak ditemukan: {pal}", file=sys.stderr)
        return 1

    wrote = stylize_file(
        src,
        dst,
        preset=args.preset,
        target_px=args.target_px,
        palette_path=pal,
        outline=args.outline,
        make_normal=args.normal,
        make_emissive=args.emissive,
        seed=args.seed,
        dry_run=args.dry_run,
    )
    status = "DRY-RUN" if args.dry_run else ("OK" if wrote else "SKIP (idempoten)")
    print(f"stylize_pixelart: {status} -> {dst}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
