# StarClan

StarClan is a 2D pixel-art space-survival game built with Godot 4.8 and statically typed GDScript, targeting Android.

## Project status

The project contains data-driven survival, cargo and crafting, procedural galaxy, navigation, narrative, quest, and ship-interaction systems. The Apollo-inspired Saber interior is playable as a Godot scene with room data, props, Ryu, keyboard controls, and an on-screen touch pad.

See [docs/PROGRESS.md](docs/PROGRESS.md) for implementation and verification status.

## Verify

```bash
bash tools/verify.sh
godot --headless --path . --import
godot --headless --path . res://tests/test_runner.tscn
```

The current checkout has no GitHub Actions workflow configured for Android APK builds. Do not treat a successful data verification or scene import as an APK build or device test.
