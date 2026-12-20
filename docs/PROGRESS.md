# StarClan - Progres Pengembangan

## Bootstrap (19 Des 2026)

- Inisialisasi git repo lokal, remote origin -> https://github.com/Ibnu/starclan.git
- Dokumen dibuat: docs/GDD.md, docs/ARCHITECTURE.md, docs/NAMING.md, docs/PHASES.md, docs/PROGRESS.md, docs/ASSET_PIPELINE.md
- AGENTS.md (Part I) dan harness.jsonc dibuat di root
- .gitignore dibuat, struktur folder kosong dengan .gitkeep sesuai Bagian D
- verify.sh dan alat-alat tools akan ditambahkan di FASE_01

## Hasil verify
- FASE_01: `bash tools/verify.sh --no-godot` exit 0 (validate_data OK, check_registry OK 3 class_name/8 autoload, lint_gd OK 22 file, check_licenses OK).
- Commit `0b5917a` "feat(fase-01): proyek Godot 4.8, autoload inti, kerangka tes, verify.sh, CI + APK debug" + tag `phase-01-done` dibuat lokal.
- **Blocker push: repo `Ibnu/starclan` belum ada di GitHub.** `git push origin main` -> "Repository not found".
  Tindakan Ibnu: buat repo privat `starclan` di GitHub (atau pastikan URL benar), lalu `git push -u origin main && git push origin phase-01-done`.
- Godot lokal: unavailable -> CI-only. CI belum bisa dikonfirmasi karena belum ada repo/push.

## Blocker
- Push origin: repo GitHub `Ibnu/starclan` belum ada. Butuh Ibnu buat repo dulu, lalu push (tanpa force).
- CI: belum berjalan karena repo belum ada / belum push.

## Keputusan
- Renderer: Compatibility (gl_compatibility)
- Viewport: 480x270, stretch canvas_items, aspect keep, scale integer
- Tile: 16 px; karakter 16x32 px
- Logika: RefCounted murni di src/logic/, tanpa Node/autoload
- RNG: SeededRng dengan state tersimpan
- Multi-partner: tanpa hardcap, batas fisik dari HOUSING saja
- Godot lokal: unavailable -> CI-only (GODOT_REQUIRED=1 di CI)
