# StarClan - Progres Pengembangan

## Bootstrap (19 Des 2026)

- Inisialisasi git repo lokal, remote origin -> https://github.com/Ibnu/starclan.git
- Dokumen dibuat: docs/GDD.md, docs/ARCHITECTURE.md, docs/NAMING.md, docs/PHASES.md, docs/PROGRESS.md, docs/ASSET_PIPELINE.md
- AGENTS.md (Part I) dan harness.jsonc dibuat di root
- .gitignore dibuat, struktur folder kosong dengan .gitkeep sesuai Bagian D
- verify.sh dan alat-alat tools akan ditambahkan di FASE_01

## Hasil verify
(Belum ada; akan diisi setelah FASE_01 selesai dan tools/verify.sh dibuat)

## Blocker
(Tidak ada saat ini)

## Keputusan
- Renderer: Compatibility (gl_compatibility)
- Viewport: 480x270, stretch canvas_items, aspect keep, scale integer
- Tile: 16 px; karakter 16x32 px
- Logika: RefCounted murni di src/logic/, tanpa Node/autoload
- RNG: SeededRng dengan state tersimpan
- Multi-partner: tanpa hardcap, batas fisik dari HOUSING saja
