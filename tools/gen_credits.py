#!/usr/bin/env python3
"""gen_credits.py: baca docs/ASSET_LICENSES.csv -> tulis docs/CREDITS.md dan data/credits.json."""

from __future__ import annotations

import csv
import json
from pathlib import Path
from typing import Dict, List

ROOT = Path(__file__).resolve().parent.parent
CSV_PATH = ROOT / "docs" / "ASSET_LICENSES.csv"
CREDITS_MD = ROOT / "docs" / "CREDITS.md"
CREDITS_JSON = ROOT / "data" / "credits.json"


def build_credits() -> List[Dict[str, str]]:
    if not CSV_PATH.exists():
        return []
    rows: List[Dict[str, str]] = []
    with CSV_PATH.open(encoding="utf-8", newline="") as fh:
        for row in csv.DictReader(fh):
            rows.append({k: (v or "").strip() for k, v in row.items()})
    return rows


def main() -> int:
    rows = build_credits()
    used = [r for r in rows if r.get("downloaded", "").lower() == "yes"]
    required = [r for r in rows if r.get("credit_required", "").lower() == "yes"]

    lines: List[str] = [
        "# Kredit StarClan",
        "",
        "Halaman ini dibuat otomatis oleh `tools/gen_credits.py` dari `docs/ASSET_LICENSES.csv`.",
        "",
        "## Engine",
        "",
        "- Godot Engine (lisensi MIT) - https://godotengine.org",
        "",
        "## Paket Aset Terpakai (`downloaded=yes`)",
        "",
    ]
    if used:
        for r in used:
            lines.append(
                f"- **{r['pack_id']}** — {r.get('credit_text', '')} ({r.get('license', '')}) — {r.get('source_url', '')}"
            )
    else:
        lines.append("- Saat ini memakai aset placeholder internal StarClan (belum ada paket eksternal aktif).")

    lines.extend(["", "## Kredit Wajib (CC-BY)", ""])
    if required:
        for r in required:
            lines.append(f"- **{r['pack_id']}**: {r.get('credit_text', '')} ({r.get('source_url', '')})")
    else:
        lines.append("- Tidak ada paket CC-BY wajib saat ini.")

    lines.extend([
        "",
        "## Catatan Lisensi",
        "",
        "- Aset tanpa lisensi jelas tidak digunakan (diganti placeholder).",
        "- CC-BY: kredit dalam game + berkas ini wajib.",
        "- OGA CC-BY-SA dihindari (efek share-alike pada game).",
        "",
    ])
    CREDITS_MD.write_text("\n".join(lines), encoding="utf-8")

    payload = {
        "engine": "Godot Engine (MIT)",
        "used": used,
        "required": required,
        "total_catalog_packs": len(rows),
    }
    CREDITS_JSON.parent.mkdir(parents=True, exist_ok=True)
    CREDITS_JSON.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"gen_credits: OK ({len(used)} aktif, {len(required)} CC-BY) -> docs/CREDITS.md, data/credits.json")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
