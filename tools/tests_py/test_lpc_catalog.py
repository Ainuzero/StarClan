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
            definitions = root / "sheet_definitions" / "torso" / "armour"
            sprites = root / "spritesheets" / "torso" / "chainmail" / "male"
            missing = root / "spritesheets" / "torso" / "incomplete" / "male"
            definitions.mkdir(parents=True)
            sprites.mkdir(parents=True)
            missing.mkdir(parents=True)
            for animation in ("idle", "walk"):
                (sprites / f"{animation}.png").write_bytes(b"fixture")
            (missing / "idle.png").write_bytes(b"fixture")

            definition = {
                "name": "Chainmail",
                "type_name": "chainmail",
                "layer_1": {"zPos": 50, "male": "torso/chainmail/male/"},
                "layer_2": {"zPos": 40, "male": "torso/incomplete/male/"},
                "animations": ["idle", "walk"],
                "credits": [{"authors": ["Test Author"], "licenses": ["CC0"]}],
            }
            (definitions / "chainmail.json").write_text(
                json.dumps(definition), encoding="utf-8"
            )

            catalog = build_catalog(root, "male")
            self.assertEqual(catalog["option_count"], 1)
            option = catalog["options"][0]
            self.assertEqual(option["name"], "Chainmail")
            self.assertEqual(option["category"], "torso_armor")
            self.assertEqual(option["type_name"], "chainmail")
            self.assertEqual(option["sprite_path"], "torso/chainmail/male")
            self.assertEqual(option["z_pos"], 50)
            self.assertEqual(option["credits"][0]["authors"], ["Test Author"])

    def test_catalog_is_deterministic_and_profile_aware(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            definition_dir = root / "sheet_definitions" / "body"
            sprite_dir = root / "spritesheets" / "body" / "bodies" / "male"
            definition_dir.mkdir(parents=True)
            sprite_dir.mkdir(parents=True)
            for animation in ("idle", "walk"):
                (sprite_dir / f"{animation}.png").write_bytes(b"fixture")
            (definition_dir / "body.json").write_text(json.dumps({
                "name": "Body",
                "type_name": "human",
                "layer_1": {"zPos": 10, "male": "body/bodies/male/"},
                "animations": ["idle", "walk"],
                "credits": [],
            }), encoding="utf-8")

            first = build_catalog(root, "male")
            second = build_catalog(root, "male")
            self.assertEqual(first, second)
            self.assertEqual(first["options"][0]["category"], "body")
            self.assertEqual(first["options"][0]["type_name"], "human")
            self.assertEqual(build_catalog(root, "female")["option_count"], 0)


    def test_root_level_glove_and_leg_armor_definitions_get_separate_categories(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            fixtures = [
                (
                    "arms",
                    "arms_gloves.json",
                    "arms/hands/gloves/male",
                    "Gloves",
                    "gloves",
                ),
                (
                    "legs",
                    "legs_armour.json",
                    "legs/armour/plate/male",
                    "Leg Armour",
                    "leg_armor",
                ),
            ]
            for folder, filename, sprite_path, name, _category in fixtures:
                definition_dir = root / "sheet_definitions" / folder
                sprite_dir = root / "spritesheets" / sprite_path
                definition_dir.mkdir(parents=True, exist_ok=True)
                sprite_dir.mkdir(parents=True, exist_ok=True)
                for animation in ("idle", "walk"):
                    (sprite_dir / f"{animation}.png").write_bytes(b"fixture")
                (definition_dir / filename).write_text(json.dumps({
                    "name": name,
                    "type_name": "gloves" if folder == "arms" else "legs",
                    "layer_1": {"zPos": 70, "male": sprite_path + "/"},
                    "animations": ["idle", "walk"],
                    "credits": [],
                }), encoding="utf-8")

            catalog = build_catalog(root, "male")
            categories = {item["name"]: item["category"] for item in catalog["options"]}
            self.assertEqual(categories["Gloves"], "gloves")
            self.assertEqual(categories["Leg Armour"], "leg_armor")

    def test_catalog_rejects_parent_directory_sprite_paths(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            definition_dir = root / "sheet_definitions" / "hair"
            definition_dir.mkdir(parents=True)
            (root / "spritesheets").mkdir()
            (definition_dir / "unsafe.json").write_text(json.dumps({
                "name": "Unsafe",
                "layer_1": {"zPos": 1, "male": "../../outside/"},
                "animations": ["idle", "walk"],
                "credits": [],
            }), encoding="utf-8")
            with self.assertRaises(ValueError):
                build_catalog(root, "male")


if __name__ == "__main__":
    unittest.main()
