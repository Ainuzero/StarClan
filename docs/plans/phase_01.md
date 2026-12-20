# StarClan - Plan Fase 01: Setup Proyek Godot 4.8

## Tujuan
Proyek Godot 4.8 valid: viewport Android 480x270 landscape pixel art, autoload inti (8), autoload logic core
(SeededRng, FlagStore, SystemBootstrap), kerangka tes headless, skrip verifikasi python + Godot, CI
GitHub Actions (verify + android-debug APK), scenes boot/menu/game_root, data JSON + lokalisasi id/en.

## Ruang lingkup (Fase 01 HANYA ini)
- PART A: kerangka & alat (project.godot, icon.svg, tools/*.py, verify.sh, test_case.gd, run_tests.gd, test_runner.tscn,
  tes yang tidak butuh autoload)
- PART B: inti (autoload 8 file, src/logic/core/{seeded_rng,flag_store,system_bootstrap}.gd, data/manifest.json,
  balance.json, asset_catalog.json, audio_catalog.json, loc/id.json & en.json, tes S2-S12)
- PART C: UI & CI (scenes/boot/boot.tscn + script, scenes/menu/main_menu.tscn + script, scenes/game/game_root.tscn
  + script, .github/workflows/ci.yml, tools/ci/install_godot.sh, tools/ci/setup_android.sh, export_presets.cfg)

## Daftar file (relatif repo)
1. project.godot
2. icon.svg
3. export_presets.cfg
4. .github/workflows/ci.yml
5. tools/verify.sh
6. tools/lint_gd.py
7. tools/validate_data.py
8. tools/check_registry.py
9. tools/check_licenses.py
10. tools/gen_manifest.py
11. tools/ci/install_godot.sh
12. tools/ci/setup_android.sh
13. tests/test_runner.tscn
14. tests/run_tests.gd
15. tests/test_case.gd
16. tests/test_project_settings.gd
17. tests/test_all_scripts_parse.gd
18. tests/test_seeded_rng.gd
19. tests/test_flag_store.gd
20. tests/test_data_db.gd
21. tests/test_loc.gd
22. tests/test_settings.gd
23. tests/test_game_state.gd
24. tests/test_save_manager.gd
25. tests/fixtures/manifest_min.json (fixture DataDB)
26. src/autoload/event_bus.gd
27. src/autoload/data_db.gd
28. src/autoload/loc.gd
29. src/autoload/settings.gd
30. src/autoload/game_state.gd
31. src/autoload/scene_router.gd
32. src/autoload/audio_manager.gd
33. src/autoload/save_manager.gd
34. src/logic/core/seeded_rng.gd
35. src/logic/core/flag_store.gd
36. src/logic/core/system_bootstrap.gd
37. scenes/boot/boot.tscn (+boot.gd)
38. scenes/menu/main_menu.tscn (+main_menu.gd)
39. scenes/game/game_root.tscn (+game_root.gd)
40. data/manifest.json
41. data/balance.json
42. data/asset_catalog.json
43. data/audio_catalog.json
44. data/loc/id.json
45. data/loc/en.json

## Urutan kerja (PART -> B -> C)
1. PART A: buat project.godot + icon.svg + folder + tools python + verify.sh + test_case/run_tests/test_runner
   + test_project_settings & test_all_scripts_parse. Verif python-side (`bash tools/verify.sh --no-godot`).
2. PART B: buat autoload + logic core + data JSON + tests S2-S12. Verif python-side dan Godot bila ada.
3. PART C: buat scenes + ci.yml + tools/ci/*.sh + export_presets.cfg. Verif python-side. Lalu commit + push + tag.

## Risiko & mitigasi
- Godot lokal unavailable -> verif python-side (`--no-godot`), lanjut CI-only; tulis "GODOT_LOCAL=unavailable" di PROGRESS.md.
- Android SDK build-tools 35.0.1 [CEK ULANG] -> bila CI gagal, sesuaikan di setup_android.sh sesuai pesan error.
- Nama editor_settings-*.tres [CEK ULANG] -> setup_android.sh mencari pola lalu buat bila tak ada.
- Filter ekspor include "*.json,*.txt,*.cfg" -> JSON bukan resource Godot, wajib ada di APK; verifikasi log ekspor.
- Rust/tool: lint_gd & check_registry & validate_data & check_licenses harus lolos sebelum langkah Godot.

## Konfirmasi sebelum mulai
- [x] Python3 tersedia (3.14.10)
- [x] Godot lokal unavailable -> CI-only, catat di PROGRESS.md
- [ ] Remote GitHub siap (user perlu buat repo Ibnu/starclan lalu push)
