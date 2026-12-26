#!/usr/bin/env python3
"""Tes unit pure-Python untuk tools/stylize_pixelart.py."""

from __future__ import annotations

import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / "tools"))

import png_io  # noqa: E402
import stylize_pixelart as sty  # noqa: E402


class TestStylizePixelart(unittest.TestCase):
    def setUp(self) -> None:
        self.palette = set(png_io.load_palette(sty.DEFAULT_PALETTE))

    def _make_sample_32(self, path: Path) -> None:
        px = png_io.new_canvas(32, 32)
        png_io.fill_rect(px, 32, 32, 6, 6, 20, 20, (120, 180, 240, 255))
        png_io.fill_rect(px, 32, 32, 10, 10, 10, 6, (255, 220, 120, 255))
        png_io.fill_rect(px, 32, 32, 12, 18, 8, 4, (50, 220, 220, 255))
        png_io.write_png(path, 32, 32, px)

    def test_palette_only_and_32_to_16(self) -> None:
        with tempfile.TemporaryDirectory() as td:
            src = Path(td) / "raw.png"
            dst = Path(td) / "out.png"
            self._make_sample_32(src)
            wrote = sty.stylize_file(src, dst, preset="tile16", target_px=16, outline="none")
            self.assertTrue(wrote)
            w, h, pixels = png_io.read_png(dst)
            self.assertEqual((w, h), (16, 16))
            for r, g, b, a in pixels:
                if a > 0:
                    self.assertIn((r, g, b), self.palette)

    def test_idempotent_meta_skip(self) -> None:
        with tempfile.TemporaryDirectory() as td:
            src = Path(td) / "raw.png"
            dst = Path(td) / "out.png"
            self._make_sample_32(src)
            self.assertTrue(sty.stylize_file(src, dst, preset="prop", outline="sel"))
            self.assertFalse(sty.stylize_file(src, dst, preset="prop", outline="sel"))

    def test_outline_normal_emissive(self) -> None:
        with tempfile.TemporaryDirectory() as td:
            src = Path(td) / "raw.png"
            dst = Path(td) / "out.png"
            self._make_sample_32(src)
            sty.stylize_file(
                src, dst, preset="prop", outline="sel", make_normal=True, make_emissive=True
            )
            w, h, pixels = png_io.read_png(dst)
            # Ada piksel outline tepat di luar kotak (6..25) pada posisi (5, 10)
            self.assertEqual(pixels[10 * w + 5][3], 255)
            nw, nh, _ = png_io.read_png(dst.with_name("out_n.png"))
            ew, eh, _ = png_io.read_png(dst.with_name("out_e.png"))
            self.assertEqual((nw, nh), (w, h))
            self.assertEqual((ew, eh), (w, h))

    def test_deterministic_with_seed(self) -> None:
        with tempfile.TemporaryDirectory() as td:
            src = Path(td) / "raw.png"
            d1 = Path(td) / "a.png"
            d2 = Path(td) / "b.png"
            self._make_sample_32(src)
            sty.stylize_file(src, d1, preset="ship", seed=42)
            sty.stylize_file(src, d2, preset="ship", seed=42)
            self.assertEqual(d1.read_bytes(), d2.read_bytes())


if __name__ == "__main__":
    unittest.main()
