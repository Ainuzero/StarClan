# StarClan - Pipeline Aset

## Sumber aset
Hanya dari katalog (data/asset_catalog.json). Aset non-placeholder wajib tercatat di docs/ASSET_LICENSES.csv (id, sumber, lisensi, kredit, wajib_kredit).

## Alur
1. Ibnu menaruh zip unduhan di assets_raw/_inbox/
2. tools/ingest_asset_pack.py memindahkan aset ke assets_raw/ (diabaikan Godot via .gdignore)
3. tools/stylize_pixelart.py merepixelate aset 32x32 ke 16 px untuk tile, atau sebagai objek besar
4. tools/gen_placeholders.py menghasilkan placeholder jika aset belum siap
5. tools/gen_manifest.py menghasilkan data/manifest.json (tidak scan folder saat runtime)
6. AssetLib membaca katalog di runtime

## Palet
Palet terkunci, ditentukan di tools/palettes/

## Filter export Android
include_filter="*.json,*.txt,*.cfg" (JSON bukan resource Godot, tanpa filter tidak ikut APK)
