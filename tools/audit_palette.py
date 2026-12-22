#!/usr/bin/env python3
"""audit_palette.py: pastikan semua PNG di assets/art/ (di luar tools/palette_allowlist.txt)
hanya memakai warna dari palet tools/palettes/starclan_50.hex. Peta normal (_n.png) dilewati."""

from __future__ import annotations

import sys
from pathlib import Path
from typing import List, Set, Tuple

sys.path.insert(0, str(Path(__file__).resolve().parent))
import png_io  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
ART_DIR = ROOT / "assets" / "art"
PALETTE_PATH = ROOT / "tools" / "palettes" / "starclan_50.hex"
ALLOWLIST_PATH = ROOT / "tools" / "palette_allowlist.txt"


def load_allowlist() -> List[str]:
    if not ALLOWLIST_PATH.exists():
        return []
    out: List[str] = []
    for raw in ALLOWLIST_PATH.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        out.append(line.rstrip("/"))
    return out


def is_allowed(rel_posix: str, allowlist: List[str]) -> bool:
    for prefix in allowlist:
        if rel_posix == prefix or rel_posix.startswith(prefix + "/"):
            return True
    return False


def audit(art_dir: Path = ART_DIR, palette_path: Path = PALETTE_PATH) -> Tuple[int, List[str]]:
    palette: Set[Tuple[int, int, int]] = set(png_io.load_palette(palette_path))
    allowlist = load_allowlist()
    checked = 0
    violations: List[str] = []
    if not art_dir.exists():
        return 0, []
    for png in sorted(art_dir.rglob("*.png")):
        rel = png.relative_to(ROOT).as_posix()
        if is_allowed(rel, allowlist):
            continue
        if png.stem.endswith("_n"):
            continue
        if png.stem.startswith("fx_"):
            continue
        checked += 1
        _w, _h, pixels = png_io.read_png(png)
        bad: Set[Tuple[int, int, int]] = set()
        for r, g, b, a in pixels:
            if a == 0:
                continue
            if (r, g, b) not in palette:
                bad.add((r, g, b))
        if bad:
            sample = ", ".join(f"#{c[0]:02x}{c[1]:02x}{c[2]:02x}" for c in sorted(bad)[:5])
            violations.append(f"{rel}: {len(bad)} warna di luar palet (contoh: {sample})")
    return checked, violations


def main() -> int:
    checked, violations = audit()
    if violations:
        for v in violations:
            print(v)
        print(f"audit_palette: GAGAL ({len(violations)} berkas melanggar)", file=sys.stderr)
        return 1
    print(f"audit_palette: OK ({checked} PNG diperiksa, 0 pelanggaran)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
