#!/usr/bin/env python3
"""Registry checker ensuring no duplicate class_name, autoloads omit class_name, and classes are listed in docs/NAMING.md."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CLASS_RE = re.compile(r"^\s*class_name\s+([A-Za-z0-9_]+)", re.MULTILINE)


def main() -> int:
    naming_path = ROOT / "docs" / "NAMING.md"
    naming_text = naming_path.read_text(encoding="utf-8") if naming_path.exists() else ""
    errors: list[str] = []
    seen_classes: dict[str, Path] = {}

    for base in ("src", "scripts"):
        base_dir = ROOT / base
        if not base_dir.exists():
            continue
        for gd in sorted(base_dir.rglob("*.gd")):
            text = gd.read_text(encoding="utf-8")
            m = CLASS_RE.search(text)
            if "autoload" in gd.parts:
                if m:
                    errors.append(f"Autoload must NOT declare class_name: {gd.relative_to(ROOT)} ({m.group(1)})")
                continue
            if m:
                cname = m.group(1)
                if cname in seen_classes:
                    errors.append(f"Duplicate class_name '{cname}' in {seen_classes[cname]} and {gd.relative_to(ROOT)}")
                seen_classes[cname] = gd.relative_to(ROOT)
                if "src" in gd.parts and cname not in naming_text:
                    errors.append(f"class_name '{cname}' ({gd.relative_to(ROOT)}) not documented in docs/NAMING.md")

    if errors:
        for err in errors:
            print(f"REGISTRY ERROR: {err}", file=sys.stderr)
        return 1
    print("check_registry.py: OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
