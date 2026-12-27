#!/usr/bin/env python3
"""Tes unit untuk placeholder minimum S1 dan kepatuhan palet starclan_50."""

from __future__ import annotations

import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / "tools"))

import audit_palette  # noqa: E402
import png_io  # noqa: E402
import stylize_pixelart as sty  # noqa: E402
import build_character_lpc as lpc_builder  # noqa: E402

REQUIRED_IDS = {
    "tileset.ship",
    "prop.ship.bed_a",
    "prop.ship.console_a",
    "prop.ship.table_a",
    "prop.ship.chair_a",
    "prop.ship.crate_a",
    "prop.ship.locker_a",
    "char.ryu",
    "char.crew_generic",
    "portrait.ryu.netral",
    "icon.item.scrap",
    "fx.light_cone",
    "fx.shadow_blob",
    "fx.dust",
}


class TestPlaceholders(unittest.TestCase):
    def test_lpc_builder_matches_runtime_sheet_contract(self) -> None:
        self.assertEqual((lpc_builder.FRAME_W, lpc_builder.FRAME_H), (64, 64))
        self.assertEqual((lpc_builder.OUT_W, lpc_builder.OUT_H), (768, 256))
        self.assertEqual(lpc_builder.LPC_ROW_TO_STARCLAN, {2: 0, 0: 1, 1: 2, 3: 3})

    def test_lpc_builder_accepts_two_column_idle_but_requires_walk_cycle(self) -> None:
        import tempfile
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            idle = root / "idle.png"
            walk = root / "walk.png"
            png_io.write_png(idle, 128, 256, [(0, 0, 0, 0)] * (128 * 256))
            png_io.write_png(walk, 128, 256, [(0, 0, 0, 0)] * (128 * 256))
            self.assertEqual(lpc_builder.load(idle)[:2], (128, 256))
            with self.assertRaises(ValueError):
                lpc_builder.load(walk)

    def test_all_required_ids_exist_and_palette_clean(self) -> None:
        catalog = json.loads((ROOT / "data" / "asset_catalog.json").read_text(encoding="utf-8"))
        palette = set(png_io.load_palette(sty.DEFAULT_PALETTE))
        by_id = {str(r["id"]): r for r in catalog.get("rows", [])}
        self.assertTrue(REQUIRED_IDS.issubset(set(by_id.keys())))

        for rid in sorted(REQUIRED_IDS):
            row = by_id[rid]
            path = ROOT / str(row["src"]).replace("res://", "")
            self.assertTrue(path.exists(), f"Placeholder hilang: {path}")
            w, h, pixels = png_io.read_png(path)
            if row["kind"] == "character":
                self.assertEqual((w, h), (768, 256), f"Sheet {rid} wajib 12 frame x 4 arah, tiap frame 64x64")
            if rid == "char.ryu":
                n_path = path.with_name(f"{path.stem}_n.png")
                self.assertTrue(n_path.exists(), "char.ryu wajib punya normal map _n.png")
                self.assertEqual(png_io.read_png(n_path)[:2], (768, 256))
            if row["kind"] == "fx":
                continue
            # Character sheets berasal dari LPC/aset produksi dengan palet sumbernya
            # sendiri; audit palet ketat hanya berlaku untuk placeholder non-karakter.
            if row["kind"] == "character":
                continue
            rel_path = path.relative_to(ROOT).as_posix()
            if audit_palette.is_allowed(rel_path, audit_palette.load_allowlist()):
                continue
            for r, g, b, a in pixels:
                if a > 0:
                    self.assertIn((r, g, b), palette, f"{rid}: warna {(r, g, b)} di luar palet")


if __name__ == "__main__":
    unittest.main()
