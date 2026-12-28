# Rencana Struktur Aset (Fase 01)

Ringkasan apa saja yang dibuat pada fase ini, berdasarkan
`01_ASSET_STRUCTURE_PROMPT.txt` bagian 1-8.

## Berkas yang dibuat

1. `docs/ASSET_LICENSES.csv` — header `pack_id,source_url,license,credit_text,credit_required,verified_status,downloaded,notes` +
   satu baris per pack_id dari bagian 1 prompt (22 paket).
   - `verified_status`: `[TERVERIFIKASI]` atau `[CEK ULANG]` sesuai penanda prompt.
   - `credit_required=yes` hanya untuk `oga_drifting_beyond_the_stars` (CC-BY 3.0).
   - `downloaded=no` untuk semua paket (belum ada yang diunduh).
2. `docs/CREDITS.md` — template halaman kredit minimal; isian otomatis oleh
   `tools/gen_credits.py` (Fase 02).
3. `assets_raw/.gdignore` — mengabaikan folder mentah dari impor Godot.
4. `assets_raw/_inbox/README.txt` — instruksi unggah 3 baris untuk Ibnu.
5. `tools/palettes/starclan_50.hex` — 50 warna unik, 6 digit per baris, tanpa `#` (versi 1).
6. `tools/ingest_asset_pack.py` — skeleton skrip ingest zip (Fase 02 melengkapi).
7. `docs/plans/asset_structure.md` — berkas ini.

## Folder standar (dari bagian 3 prompt, .gitkeep masing-masing)

- `assets_raw/_inbox/<pack_id>/` — zip mentah sebelum ingest.
- `assets/art/tiles/{ship,planet,colony}/` — tileset 16 px hasil stylize.
- `assets/art/props/{ship,planet,colony}/` — objek (kasur, meja, konsol, peti, dll).
- `assets/art/characters/<id>/<id>_sheet.png` — sheet 128x128, frame 16x32 (8 kolom x 4 baris).
- `assets/art/portraits/<id>_<emosi>.png` — 64x64 (netral, senang, malu, marah, sedih).
- `assets/art/ships/`, `assets/art/planets/`, `assets/art/ui/`, `assets/art/icons/`, `assets/art/fx/`.
- `assets/audio/{music,sfx}/`
- `assets/fonts/`

Aturan: `assets/` HANYA berisi hasil pipeline atau placeholder buatan sendiri. Aset mentah tidak masuk `assets/`.

## Palet terkunci

`tools/palettes/starclan_50.hex` (50 warna, versi 1). Perubahan hanya lewat keputusan tertulis di
`docs/PROGRESS.md` + regenerasi seluruh aset (`tools/rebuild_assets.sh`, Fase 02).

## Skala & konsistensi

- 1 tile = 16 px. Ryu ~30 px (1.9 tile). Lebar jalan/pintu = 2 tile (32 px).
- Acuan objek: kasur 2x3 tile | meja meeting 4x2 | konsol kokpit 2x1 | kursi 1x1 | peti 1x1 | pintu geser 2x2.
- Aset 16x16 langsung preset tile16/prop. Aset 32x32 (Foozle Lab) repixelate ke 16 px atau prop besar utuh.
- Ikon 128x128 -> 32/24 px. Planet besar tetap palet selaras. Kapal besar hanya tampilan luar.
- Aturan akhir: palet terkunci | cahaya kiri-atas | bayangan dingin, sorotan hangat |
  outline selektif 1 px (turunan gelap, bukan hitam murni) | tanpa anti-alias | latar transparan.

## Paket yang masih [CEK ULANG] (lapor ke Ibnu sebelum unduh)

foozle_void_fleet_1/2/3 (parsial), foozle_void_pickups, kenney_pixel_shmup,
kenney_space_shooter_redux, haroldguidry_space_station, aquumgifts_cozy_space_lite,
foozle_scifi_lab, johnisking_mars_outpost_free, free_game_assets_20_icons,
kenney_ui_pack_scifi, buch_scifi_ui, kenney_scifi_sounds, kenney_interface_sounds,
oga_space_music_out_there, oga_spacelife_14, cosmic_navigation, starfield_romance,
interstellar_fleet_1, oga_8bit_slay_the_evil.

Paket [TERVERIFIKASI]: foozle_void_main_ship, oga_8bit_epic_space_shooter,
oga_drifting_beyond_the_stars.

## Langkah berikutnya (Fase 02)

- Lengkapi `tools/ingest_asset_pack.py` (update CSV, verifikasi lisensi manual).
- Buat `tools/stylize_pixelart.py`, `tools/contact_sheet.py`, `tools/rebuild_assets.sh`,
  `tools/gen_credits.py`, `tools/gen_placeholders.py`.
- Buat `docs/ASSET_PIPELINE.md` (ringkasan prompt bagian 2-8).
- Commit: `git add -A && git commit -m "docs(aset): tabel lisensi, struktur aset, palet starclan_50, spesifikasi pipeline stylize" && git tag asset-structure-done`.
