#!/usr/bin/env python3
"""Masukkan satu paket aset (zip) dari _inbox ke assets_raw/<pack_id>/.

Ini adalah skeleton Fase 01: ekstraksi + PACK_INFO.json.
Implementasi penuh (verifikasi lisensi, update CSV, impor Godot) dikerjakan Fase 02.

Usage:
    python3 tools/ingest_asset_pack.py assets_raw/_inbox/<zip> --id <pack_id>
"""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
import zipfile
from datetime import datetime, timezone
from pathlib import Path

WORKSPACE = Path(__file__).resolve().parent.parent
INBOX = WORKSPACE / "assets_raw" / "_inbox"
RAW = WORKSPACE / "assets_raw"
CSV = WORKSPACE / "docs" / "ASSET_LICENSES.csv"


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(65536), b""):
            digest.update(chunk)
    return digest.hexdigest()


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Ekstrak zip paket aset ke assets_raw/<pack_id>/ dan buat PACK_INFO.json"
    )
    parser.add_argument("zip", help="Path berkas zip di assets_raw/_inbox/")
    parser.add_argument("--id", required=True, help="pack_id (harus cocok baris di ASSET_LICENSES.csv)")
    parser.add_argument("--mark-downloaded", action="store_true", help="Set downloaded=yes di ASSET_LICENSES.csv")
    args = parser.parse_args(argv)

    zip_path = Path(args.zip)
    if not zip_path.exists():
        print(f"ERROR: berkas zip tidak ditemukan: {zip_path}", file=sys.stderr)
        return 1

    if not zipfile.is_zipfile(zip_path):
        print(f"ERROR: bukan berkas zip yang valid: {zip_path}", file=sys.stderr)
        return 1

    pack_id = args.id
    dest = RAW / pack_id
    dest.mkdir(parents=True, exist_ok=True)

    with zipfile.ZipFile(zip_path) as archive:
        archive.extractall(dest)

    pack_info = {
        "pack_id": pack_id,
        "source_zip": str(zip_path),
        "sha256": sha256_file(zip_path),
        "ingested_at": datetime.now(timezone.utc).isoformat(),
        "license": "TERTULIS manual dari halaman sumber sebelum paket dipakai",
    }
    (dest / "PACK_INFO.json").write_text(
        json.dumps(pack_info, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )

    print(f"OK: {pack_id} diekstrak ke {dest}")
    if CSV.exists():
        import csv

        rows = list(csv.DictReader(CSV.open(encoding="utf-8", newline="")))
        fieldnames = list(rows[0].keys()) if rows else []
        matched = False
        for row in rows:
            if (row.get("pack_id") or "").strip() == pack_id:
                matched = True
                if args.mark_downloaded:
                    row["downloaded"] = "yes"
                break
        if not matched:
            print(f"PERINGATAN: pack '{pack_id}' belum ada di {CSV.relative_to(WORKSPACE)}", file=sys.stderr)
        elif args.mark_downloaded and fieldnames:
            with CSV.open("w", encoding="utf-8", newline="") as fh:
                writer = csv.DictWriter(fh, fieldnames=fieldnames)
                writer.writeheader()
                writer.writerows(rows)
            print(f"OK: downloaded=yes diperbarui untuk {pack_id} di {CSV.relative_to(WORKSPACE)}")
    print("CATATAN: pastikan lisensi terverifikasi di PACK_INFO.json dan ASSET_LICENSES.csv.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
