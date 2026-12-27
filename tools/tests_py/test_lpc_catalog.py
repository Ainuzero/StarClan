from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / "tools"))

from build_lpc_layer_catalog import build_catalog


class TestLpcLayerCatalog(unittest.TestCase):
    def test_catalog_filters_missing_animations_and_preserves_credits(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            definitions = root / "sheet_definitions" / "hair"
            sprites = root / "spritesheets" / "hair"
            definitions.mkdir(parents=True)
            (sprites / "bob" / "adult").mkdir(parents=True)
            (sprites / "buzz" / "adult").mkdir(parents=True)
            for anim in ("idle", "walk"):
                (sprites / "bob" / "adult" / f"{anim}.png").write_bytes(b"fixture")
            (sprites / "buzz" / "adult" / "idle.png").write_bytes(b"fixture")

            definition = {
                "name": "Test Hair",
                "type_name": "hair",
                "layer_1": {"zPos": 120, "male": "hair/bob/adult/"},
                "layer_2": {"zPos": 110, "male": "hair/buzz/adult/"},
                "animations": ["idle", "walk"],
                "credits": [{"authors": ["Test Author"], "licenses": ["CC0"]}],
            }
            (definitions / "test_hair.json").write_text(
                json.dumps(definition), encoding="utf-8"
            )

            catalog = build_catalog(root, "male")
            self.assertEqual(catalog["option_count"], 1)
            option = catalog["options"][0]
            self.assertEqual(option["name"], "Test Hair")
            self.assertEqual(option["sprite_path"], "hair/bob/adult")
            self.assertEqual(option["z_pos"], 120)
            self.assertEqual(option["credits"][0]["authors"], ["Test Author"])

    def test_catalog_is_deterministic_and_profile_aware(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            definition_dir = root / "sheet_definitions" / "body"
            sprite_dir = root / "spritesheets" / "body" / "bodies" / "male"
            definition_dir.mkdir(parents=True)
            sprite_dir.mkdir(parents=True)
            for anim in ("idle", "walk"):
                (sprite_dir / f"{anim}.png").write_bytes(b"fixture")
            (definition_dir / "body.json").write_text(json.dumps({
                "name": "Body", "type_name": "body",
                "layer_1": {"zPos": 10, "male": "body/bodies/male/"},
                "animations": ["idle", "walk"], "credits": []
            }), encoding="utf-8")

            first = build_catalog(root, "male")
            second = build_catalog(root, "male")
            self.assertEqual(first, second)
            self.assertEqual(build_catalog(root, "female")["option_count"], 0)


if __name__ == "__main__":
    unittest.main()
