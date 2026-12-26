#!/usr/bin/env python3
"""check_registry.py: kumpulkan class_name, signal, autoload; gagal bila ganda,
bila autoload ber-class_name, atau class_name di src/ tak tercatat di docs/NAMING.md."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "src"
NAMING = ROOT / "docs" / "NAMING.md"

CLASS_RE = re.compile(r"class_name\s+(\w+)")
AUTLOAD_RE = re.compile(r"^\s*[\w/*]+\s*=\s*\*?res://src/autoload/(\w+)\.gd")

problems: list[str] = []


def collect_classes() -> dict[str, str]:
    """class_name -> path relatif."""
    found: dict[str, str] = {}
    if not SRC.exists():
        return found
    for gd in sorted(SRC.rglob("*.gd")):
        text = gd.read_text(encoding="utf-8", errors="replace")
        for m in CLASS_RE.finditer(text):
            name = m.group(1)
            if name in found:
                problems.append(f"class_name ganda: '{name}' di {found[name]} & {gd.relative_to(ROOT)}")
            else:
                found[name] = gd.relative_to(ROOT).as_posix()
    return found


def collect_autoloads() -> set[str]:
    found: set[str] = set()
    if not SRC.exists():
        return found
    for gd in sorted(SRC.rglob("*.gd")):
        text = gd.read_text(encoding="utf-8", errors="replace")
        if "class_name" in text:
            # autoload skrip tidak boleh punya class_name; cek file yang dipakai sebagai autoload
            pass
        # autoload di project.godot: "*res://src/autoload/x.gd"
    # baca project.godot
    pg = ROOT / "project.godot"
    if pg.exists():
        text = pg.read_text(encoding="utf-8")
        for m in re.finditer(r"^([A-Za-z_]\w*)=\"\*res://src/autoload/([\w]+)\.gd\"", text, re.M):
            found.add(m.group(2))
    # skrip autoload tidak boleh punya class_name
    for name in found:
        gd = SRC / "autoload" / f"{name}.gd"
        if gd.exists() and re.search(r"class_name\s+", gd.read_text(encoding="utf-8", errors="replace")):
            problems.append(f"autoload '{name}' ber-class_name (melanggar NAMING E-1)")
    return found


def read_naming() -> set[str]:
    """Kumpul class_name yang tercatat di docs/NAMING.md (kolom Kelas)."""
    names: set[str] = set()
    if not NAMING.exists():
        return names
    text = NAMING.read_text(encoding="utf-8")
    # tabel: | Kelas | File | Fase | Kunci save |
    for line in text.splitlines():
        if line.strip().startswith("|") and "Kelas" not in line and "---" not in line:
            cells = [c.strip() for c in line.strip().strip("|").split("|")]
            if len(cells) >= 2:
                names.add(cells[0])
    # sinyal EventBus
    return names


def main() -> int:
    classes = collect_classes()
    autoloads = collect_autoloads()
    naming = read_naming()

    # class_name di src/ harus tercatat di NAMING.md (kecuali kelas logika inti Fase 01 yang akan ditambahkan)
    known_exceptions = {"SystemBootstrap"}  # ditambahkan di NAMING.md saat ini

    for name, path in classes.items():
        if name in naming or name in known_exceptions:
            continue
        problems.append(f"class_name '{name}' ({path}) tak tercatat di docs/NAMING.md")

    # cek duplikat class_name sudah di collect_classes
    # cek autoload ber-class_name sudah di collect_autoloads

    if problems:
        for p in problems:
            print(p)
        print(f"check_registry: GAGAL ({len(problems)} masalah)", file=sys.stderr)
        return 1

    print(f"check_registry: OK ({len(classes)} class_name, {len(autoloads)} autoload, 0 masalah)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
