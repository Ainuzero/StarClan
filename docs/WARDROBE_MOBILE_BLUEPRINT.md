# Blueprint Wardrobe Mobile — StarClan

Tanggal: 27 Desember 2026  
Target: Infinix GT 30 Pro (6,78 inci, 1.5K 1224×2720, rasio panel 20:9)  
Engine: Godot 4.8, UI berbasis Control/CanvasLayer  
Branch kerja: `feat/mobile-wardrobe-outfit-presets`

## 1. Arah desain

Gunakan screenshot referensi sebagai bahasa visual, bukan sebagai aset yang disalin:
- Panel utama sci-fi navy/slate, garis tepi metalik, aksen teal dan gold.
- Header ringkas dengan judul WARDROBE, nama karakter, dan tombol tutup.
- Area preview karakter terpisah dari area pemilihan.
- Tab SET PAKAIAN dan CUSTOM.
- Kartu item memakai thumbnail sprite LPC aktual, label singkat, dan penanda EQUIPPED.
- Footer memisahkan aksi Batal dan Terapkan.
- Pixel art selalu memakai nearest filtering; tidak memakai smoothing pada sprite.

## 2. Target layar dan orientasi

Logical project viewport saat ini 480×270 dan Android dipaksa landscape. Layar GT 30 Pro secara fisik 1224×2720 portrait; orientasi landscape memberi ruang horizontal panjang yang cocok dengan screenshot.

Landscape (orientasi utama):
- Pertahankan dua panel berdampingan.
- Preview sekitar 33–35% lebar; picker 65–67%.
- Kartu item 3 kolom pada lebar sedang, 4 kolom pada viewport lebar.
- Kategori berupa strip horizontal yang bisa digeser.
- Grid item menjadi area scroll utama; tombol Terapkan/Batal tetap terlihat.

Portrait (fallback bila orientasi portrait diaktifkan kemudian):
- Preview berada di bagian atas dengan tinggi adaptif, bukan panel tinggi tetap yang memakan layar.
- Picker berada di bawah; kategori tetap horizontal-scroll.
- Grid 2 kolom dan area item dapat di-scroll.
- Footer tetap berada di bawah; tidak boleh menutupi item.

Safe layout:
- Gunakan ukuran viewport aktual, bukan resolusi fisik hard-coded.
- Beri margin panel dan jarak sentuh yang memadai.
- Uji rasio 20:9, 16:9, dan viewport pendek; jangan mengasumsikan satu resolusi.

## 3. Integrasi generator karakter dan aset

Sumber karakter tetap `CharacterAppearance` dan katalog runtime Universal LPC:
- Preview komposit memakai `CharacterAppearance.make_texture(look)`.
- Setiap pilihan item memakai ID opsi katalog, bukan nama tampilan.
- Thumbnail item menampilkan frame idle LPC 64×64 dari opsi terpilih.
- Komposisi mengikuti kategori, z_pos, dan layer idle/walk yang sudah disediakan pipeline.
- Jangan membuat gambar pakaian sintetis atau memakai thumbnail generik jika sprite LPC tersedia.
- Preset memilih opsi yang benar-benar ditemukan di katalog; preset harus tetap dapat diedit melalui Custom.
- Kategori ditampilkan dari `get_layer_categories()`; jangan membuat kategori UI statis yang tidak ada di katalog.

Catatan: pipeline CI mengambil Universal LPC, lalu menjalankan `stage_lpc_runtime.py` untuk menghasilkan katalog dan aset runtime sebelum import/export. File katalog hasil staging memang bukan file sumber permanen di branch.

## 4. Interaksi

- Ketuk kategori: muat opsi kategori tersebut dan tandai kategori aktif.
- Ketuk kartu item: ubah layer_selection, refresh preview, dan pindahkan status EQUIPPED.
- Ketuk preset: terapkan kombinasi layer yang tersedia serta palet preset; laporkan jumlah kategori yang cocok.
- Ubah warna: update preview langsung.
- Terapkan: simpan appearance lewat API Ryu yang sudah ada.
- Batal/tutup: pulihkan snapshot appearance saat Wardrobe dibuka.
- Tidak boleh mengubah save data sebelum tombol Terapkan.

## 5. Performa

- Hindari membangun keenam komposit preset secara serentak saat frame pertama.
- Bangun thumbnail preset bertahap (maksimal satu preset per frame) dan simpan hasil selama panel aktif.
- Gunakan cache texture komposit berdasarkan selection + warna; batasi ukuran cache agar tidak tumbuh tanpa batas.
- Resource sprite yang sama tidak boleh dibaca ulang dari disk secara manual; gunakan ResourceLoader.
- Refresh grid hanya ketika kategori/selection berubah.
- Jangan melakukan resize atau filter linear pada sprite 64×64.

## 6. Verifikasi

Otomatis:
- Godot 4.8 headless verification.
- LPC runtime staging + smoke test.
- Android Debug APK export + artifact upload.

Manual yang wajib setelah APK diinstal:
- Tampilan landscape pada GT 30 Pro.
- Ukuran teks/tombol dan keterjangkauan sentuh.
- Thumbnail setiap preset dibanding komposisi preview.
- Semua kategori dan pilihan item.
- Terapkan, keluar-masuk Wardrobe, dan Batal.
- Rotasi/portrait hanya bila orientasi aplikasi nantinya mendukungnya.
- Logcat untuk SCRIPT ERROR, resource hilang, dan crash.

CI tidak membuktikan uji visual pada HP fisik. Jangan menyatakan uji HP selesai sebelum dilakukan.

## 7. Batasan dan keputusan

- Tidak merge PR #8 tanpa persetujuan pengguna.
- Pertahankan HUD minimalis dan palet navy/slate/teal; gold hanya untuk selection/primary action.
- Jangan mengubah gameplay, sistem save, atau pipeline aset di luar kebutuhan Wardrobe tanpa alasan dan tes.
- APK dibuat melalui GitHub Actions karena build Godot lokal pada lingkungan Android/Termux tidak didukung oleh setup saat ini.
