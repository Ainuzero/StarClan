from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / "tools"))

from stage_lpc_runtime import stage_runtime_assets


class TestLpcRuntimeStaging(unittest.TestCase):
    def test_stages_runtime_sheets_and_default_selection(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp) / "lpc"
            output = Path(tmp) / "project"
            definition_dir = root / "sheet_definitions" / "hair"
            sprite_dir = root / "spritesheets" / "hair" / "idol" / "adult"
            definition_dir.mkdir(parents=True)
            sprite_dir.mkdir(parents=True)
            for animation in ("idle", "walk"):
                (sprite_dir / f"{animation}.png").write_bytes(b"fixture")
            definition = {
                "name": "Idol Hair",
                "type_name": "idol",
                "layer_1": {"zPos": 120, "male": "hair/idol/adult/"},
                "animations": ["idle", "walk"],
                "credits": [{"authors": ["LPC contributor"], "licenses": ["CC0"]}],
            }
            (definition_dir / "idol.json").write_text(
                json.dumps(definition), encoding="utf-8"
            )
            result = stage_runtime_assets(root, "male", output, {"hair"}, 5)
            self.assertEqual(result["option_count"], 1)
            option = result["options"][0]
            for animation in ("idle", "walk"):
                runtime_path = output / option["runtime"][animation].replace("res://", "")
                self.assertTrue(runtime_path.is_file())
            defaults = json.loads(
                (output / "data/lpc_layer_defaults.json").read_text(encoding="utf-8")
            )
            self.assertEqual(defaults["selection"]["hair"], option["id"])


if __name__ == "__main__":
    unittest.main()
