#!/usr/bin/env python3
"""Static typing linter for GDScript files in src/ and tests/."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FUNC_RE = re.compile(r"^\s*(?:static\s+)?func\s+([A-Za-z0-9_]+)\s*\((.*)\)\s*(->\s*[^:]+)?\s*:")
VAR_RE = re.compile(r"^\s*(?:@onready\s+|@export[^\s]*\s+)?(?:static\s+)?(var|const)\s+([A-Za-z0-9_]+)(.*)$")


def check_file(path: Path) -> list[str]:
    issues: list[str] = []
    lines = path.read_text(encoding="utf-8").splitlines()
    for lineno, line in enumerate(lines, start=1):
        stripped = line.strip()
        if not stripped or stripped.startswith("#") or "# lint:allow-untyped" in line:
            continue

        fm = FUNC_RE.match(line)
        if fm:
            fname, params_str, ret_part = fm.group(1), fm.group(2).strip(), fm.group(3)
            if not ret_part:
                issues.append(f"{path.relative_to(ROOT)}:{lineno}: func '{fname}' missing return type '->'")
            if params_str:
                for p in params_str.split(","):
                    p_clean = p.strip()
                    if p_clean and ":" not in p_clean:
                        issues.append(f"{path.relative_to(ROOT)}:{lineno}: param '{p_clean}' in '{fname}' untyped")
            continue

        vm = VAR_RE.match(line)
        if vm:
            kind, vname, rest = vm.group(1), vm.group(2), vm.group(3)
            head = rest.split("=", 1)[0]
            if ":" not in head and ":=" not in rest:
                issues.append(f"{path.relative_to(ROOT)}:{lineno}: {kind} '{vname}' missing type annotation")
    return issues


def main() -> int:
    issues: list[str] = []
    for base_name in ("src", "scripts", "tests"):
        base_dir = ROOT / base_name
        if not base_dir.exists():
            continue
        for gd_file in sorted(base_dir.rglob("*.gd")):
            if "fixtures" in gd_file.parts:
                continue
            issues.extend(check_file(gd_file))

    if issues:
        for iss in issues:
            print(f"LINT ERROR: {iss}", file=sys.stderr)
        return 1
    print("lint_gd.py: OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
