# Integrasi Universal LPC ke StarClan

## Keputusan arsitektur

StarClan memakai **aset dan mekanisme penyusunan layer Universal LPC**, bukan menjalankan aplikasi web Vite + Mithril di dalam game. Vite/Mithril adalah antarmuka generator berbasis web; game Godot membutuhkan renderer sprite native. Karena itu:
- sprite sheets, sheet definitions, dan credits diambil dari upstream Universal LPC;
- layer dipilih dan ditumpuk dengan urutan yang ditentukan metadata;
- variasi NPC dibuat deterministik dari seed agar karakter yang sama tetap konsisten;
- hasil sprite diimpor Godot sebagai aset game, bukan memuat browser/web app saat runtime.

## Mengambil sumber

Jalankan dari root repository:

```bash
bash tools/fetch_universal_lpc.sh
```

Script memakai sparse checkout pada repo upstream resmi, hanya mengambil data sprite, definisi sheet, dan atribusi yang dibutuhkan. Ia tidak menyalin keseluruhan arsip generator web ke repository StarClan.

Default cache: `.cache/universal-lpc/` (tidak untuk di-commit). Bisa diganti dengan `LPC_DIR=/path/ke/Universal-LPC`.

## Data sumber

Folder `assets_raw/user/` menyimpan lembar aset kapal Apollo milik pengguna. Lembar-lembar ini adalah **aset produksi**, bukan hanya referensi:
- cockpit, engine, bath, bed, lounge, pantry, cargo, tiles/floors, dan hull/frame;
- `tools/slice_user_assets.py` memotong komponen dari sheet ke `assets/art/ships/apollo/` dan `assets/art/tiles/ship/`;
- jangan hapus sheet sumber atau hasil potongan yang masih dirujuk `data/asset_catalog.json`.

Jalankan pipeline pemotongan dari root repository:

```bash
python3 tools/slice_user_assets.py
```

Hasilnya harus diverifikasi dengan `python3 tools/validate_data.py`, `python3 tools/check_registry.py`, dan `bash tools/verify.sh`.

## Katalog opsi layer dan kredit

Setelah mengambil sumber LPC, bangun katalog metadata opsi yang kompatibel:

```bash
python3 tools/build_lpc_layer_catalog.py \
  --lpc-root .cache/universal-lpc \
  --profile male \
  --out build/lpc_layer_catalog.json
```

Katalog membaca seluruh `sheet_definitions/**/*.json`. Field `category` berasal dari folder kategori definisi (misalnya `hair`, `torso`, atau `legs`), sedangkan `type_name` mempertahankan klasifikasi spesifik dari upstream (misalnya `chainmail`). Keduanya sengaja dipisah agar UI wardrobe dapat mengelompokkan opsi tanpa kehilangan metadata asli. Setiap opsi membawa `z_pos`, jalur sprite per profil, animasi, serta atribusi kredit.

Opsi hanya dimasukkan bila berkas `idle.png` dan `walk.png` tersedia untuk profil yang dipilih. Jalur sprite absolut atau yang mencoba keluar dari folder `spritesheets/` ditolak. File keluaran adalah metadata, bukan sprite runtime; file sprite tetap harus dikemas oleh pipeline kompositor sebelum dipakai Godot.

## Aturan retensi aset

1. Pertahankan semua tile/prop kapal Apollo yang berasal dari sheet pengguna dan masih digunakan oleh scene atau katalog.
2. Pertahankan semua ikon dan efek visual (`assets/art/icons/`, `assets/art/fx/`).
3. Portrait boleh dihapus hanya setelah seluruh referensi katalog/scene diuji; jangan hapus otomatis dalam pipeline ini.
4. Pertahankan sheet sumber pengguna di `assets_raw/user/` agar potongan dapat dibuat ulang.
5. Jangan menghapus aset lain sebelum audit referensi scene, script, katalog, dan lisensinya selesai.

## Mix-and-match NPC

Layer LPC tidak boleh dipilih secara acak tanpa pemeriksaan. Generator harus:
- membaca `sheet_definitions/**/*.json` untuk grup, urutan layer, animasi, offset, dan metadata kredit;
- hanya menggabungkan layer yang punya kanvas, grid, dan animasi kompatibel;
- mempertahankan arah dan frame animasi asli;
- memilih body, head, eyes, hair, torso, legs, feet, arms, armor, dan aksesori sesuai kompatibilitas;
- menyimpan seed + pilihan layer pada data NPC untuk pemuatan ulang;
- menulis kredit per aset terpilih ke manifest dan layar kredit.

Jangan menganggap semua aset LPC memiliki satu lisensi. Lisensi/atribusi wajib mengikuti definisi sheet dan file credits upstream. Jangan distribusikan semua spritesheet mentah tanpa audit lisensi per komponen.

## Status implementasi

- [x] Sheet aset Apollo pengguna tersedia di `assets_raw/user/`.
- [x] Pipeline pemotongan aset Apollo tersedia di `tools/slice_user_assets.py`.
- [x] Tool generator karakter dasar LPC sudah ada di `tools/character_generator.py`.
- [x] Dokumen integrasi dan pengambil data LPC selektif.
- [x] Tambahkan editor tampilan native Godot di lemari kamar Ryu: preview, pilihan palet rambut/kulit/seragam/aksen, variasi acak, Terapkan, dan Tutup.
- [x] Selaraskan kontrak ukuran generator LPC dengan `AssetLib`: output 768x256, sel 64x64, empat arah, dan 12 kolom animasi.
- [x] Tambahkan tes kontrak agar ukuran generator tidak kembali berbeda dari runtime.
- [x] Simpan tampilan pemain ke `user://character_appearance.cfg` dan pulihkan saat game dibuka.
- [x] Terapkan hasil kompositor ke animasi pemain tanpa mengubah file sprite sumber.
- [x] Tambahkan katalog metadata layer per kategori, profil, z-order, dan kredit dengan validasi jalur sprite.
- [ ] Bangun kompositor berbasis ID opsi katalog agar wardrobe dapat mengganti layer LPC individual.
- [ ] Hubungkan generator layer penuh ke NPC spawner Godot dan simpan seed + pilihan layer.
- [ ] Jalankan Godot headless + tes visual melalui GitHub Actions.

## Lemari karakter pemain

Di kamar Ryu, dekati `lemari_ryu` lalu tekan tombol Aksi. Jendela melayang menyediakan preview dan kategori rambut, kulit, seragam, serta aksen. `Acak desain` menghasilkan kombinasi palet baru. `Terapkan` mengubah sprite animasi pemain dan menyimpan preferensi; `Tutup` membatalkan perubahan preview yang belum diterapkan.

Builder kini mempertahankan frame LPC 64x64 dan menulis layout 12 kolom yang dibaca `AssetLib`. Empat pose walk sumber diulang dua kali untuk mengisi delapan slot animasi yang diminta runtime; ini solusi kompatibilitas sementara, bukan delapan pose gerak unik. Implementasi saat ini tetap tahap pertama: kompositor palet runtime pada sheet LPC yang sudah dikomposisikan. Pemilihan file layer LPC individual belum tersedia di UI; katalog baru menjadi sumber metadata tervalidasi untuk tahap kompositor modular berikutnya.


## Runtime layer wardrobe (fase modular)

Untuk memasukkan pilihan layer LPC ke build Android, pipeline menyiapkan paket terbatas dari aset Universal LPC:

```bash
bash tools/fetch_universal_lpc.sh
python3 tools/stage_lpc_runtime.py \
  --lpc-root .cache/universal-lpc \
  --output-root . \
  --profile male \
  --max-per-category 16
```

Pipeline menghasilkan:
- `data/lpc_layer_catalog.json`: opsi yang bisa dipilih, ID stabil, kategori, urutan `z_pos`, animasi, jalur runtime, dan atribusi;
- `data/lpc_layer_defaults.json`: kombinasi dasar per kategori;
- `assets/art/characters/lpc_layers/`: PNG idle/walk yang benar-benar dikemas ke aplikasi.

Batas 16 opsi per kategori menjaga ukuran APK tetap terkendali. Kategori yang tersedia bergantung pada aset yang berhasil diambil dan memiliki kedua animasi. CI Android menjalankan tahap staging sebelum impor Godot dan ekspor APK.

Wardrobe membaca katalog saat runtime, menampilkan pemilih per kategori, mengomposisikan layer sesuai `z_pos`, dan mempertahankan empat arah serta layout 12 kolom. Bila katalog/aset tidak tersedia atau validasi grid gagal, renderer kembali ke sheet karakter dasar sehingga game tetap dapat dibuka. Pilihan layer disimpan bersama preferensi warna pemain.


Kategori runtime memisahkan pakaian utama dari layer tambahan: torso/torso armor, legs/leg armor, hands/gloves, headwear/accessories, dan neckwear bila definisi upstream tersedia. Tidak semua kategori memiliki aset untuk setiap profil; UI hanya menampilkan kategori yang benar-benar berhasil dikemas.
