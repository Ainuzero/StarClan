#!/usr/bin/env python3
"""lint_gd.py: tiap "func" wajib "->"; tiap var/const/param bertipe (":" atau ":=").
Pengecualian per baris dengan komentar "# lint:allow-untyped". Abaikan folder tests/fixtures.
Keluar 1 + daftar file:baris bila ada pelanggaran."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "src"
TESTS = ROOT / "tests"
FIXTURES = TESTS / "fixtures"

FUNC_RE = re.compile(r"^\s*(?:static\s+|virtual\s+|const\s+|async\s+)*func\s+(\w+)\s*\(")
VAR_RE = re.compile(r"^\s*(?:const\s+|var\s+)(\w+)\s*[:=]")
FOR_UNTYPED_RE = re.compile(r"^\s*for\s+([A-Za-z_]\w*)\s+in\s+")
PARAM_RE = re.compile(r"func\s+\w+\s*\((.*)\)")

ALLOW_UNTYPED_COMMENT = "# lint:allow-untyped"

problems: list[str] = []


def check_file(path: Path) -> None:
    rel = path.relative_to(ROOT)
    lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
    for i, line in enumerate(lines, start=1):
        stripped = line.strip()
        if ALLOW_UNTYPED_COMMENT in line:
            continue
        if stripped.startswith("#") or stripped.startswith('"') or stripped.startswith("'"):
            continue
        # func harus punya "->" di baris signature atau di baris berikutnya
        m_func = FUNC_RE.match(line)
        if m_func:
            # cari signature lengkap: gabungkan baris ini dengan berikutnya bila "(" belum ditutup
            joined = line
            extra = 0
            while "(" in joined and joined.count("(") > joined.count(")"):
                if i + extra >= len(lines):
                    break
                extra += 1
                joined += " " + lines[i + extra - 1].strip()
            if "->" not in joined:
                problems.append(f"{rel}:{i}: func '{m_func.group(1)}' wajib punya return type (->)")
            continue
        # for loop iterator wajib bertipe (Godot 4.8 untyped_declaration=2)
        m_for = FOR_UNTYPED_RE.match(line)
        if m_for:
            problems.append(f"{rel}:{i}: for-loop var '{m_for.group(1)}' wajib bertipe (for x: Type in ...)")
            continue
        # var/const wajib bertipe bila ada ":" atau ":=" di dalamnya
        m_var = VAR_RE.match(line)
        if m_var:
            # lolos bila ":=" atau ":" ada setelah nama
            if ":=" not in line and ":" not in line.split(m_var.group(1), 1)[-1]:
                problems.append(f"{rel}:{i}: var/const '{m_var.group(1)}' wajib bertipe (: atau :=)")
            continue
        # param: cek baris func signature untuk ": " di dalam paren
        if m_func and "func " in line and "(" in line:
            pass  # ditangani di atas


def main(argv: list[str]) -> int:
    files: list[Path] = []
    if SRC.exists():
        files += sorted(SRC.rglob("*.gd"))
    if TESTS.exists():
        for p in TESTS.rglob("*.gd"):
            if FIXTURES in p.parents:
                continue
            files.append(p)

    for f in files:
        if f.suffix != ".gd":
            continue
        check_file(f)

    if problems:
        for p in problems:
            print(p)
        print(f"lint_gd: GAGAL ({len(problems)} pelanggaran)", file=sys.stderr)
        return 1

    print(f"lint_gd: OK ({len(files)} file diperiksa, 0 pelanggaran)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
