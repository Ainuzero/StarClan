# Rencana Perbaikan Kepala Pesawat, Kokpit & Siluet Apollo Saber S-STR01

## Ringkasan Tujuan
1. **Mengekstrak aset resmi dari tileset Anda** (`Spaceship Hull & Cockpit Window Set`) secara bersih (latar hitam dijadikan transparan) menjadi potongan sprite siap pakai: kanopi moncong kokpit, bevel sudut miring hull, parabola radar atas/bawah, kisi ventilasi lantai, serta lampu suar merah & kuning.
2. **Menyusun ulang kepala pesawat, kokpit, dan ujung lorong** agar menyerupai gambar preview Apollo yang Anda berikan — lengkap dengan rangka kanopi kaca tembus bintang, strip tiga warna Apollo (biru–merah–emas), rel kursi pilot kembar, dan tata letak prop yang seimbang.
3. **Menelaah ulang bentuk keseluruhan pesawat** dan menambahkan **outer line siluet model Apollo** yang menyatukan seluruh 10 ruangan menjadi satu badan kapal luar angkasa yang aerodinamis dan kokoh (tanpa merusak koneksi 10 pintu, slot kru, maupun posisi simpanan).

---

## Telaah Bentuk Pesawat Saat Ini vs. Siluet Model Apollo

### Kondisi Saat Ini
Pada peta `65 × 18`, setiap ruangan masih digambar dengan bingkai persegi sederhana di sekeliling ubin lantai sehingga kapal terlihat seperti **kotak-kotak terpisah yang menempel pada pipa tipis**:
- **Buritan (Barat)**: `ruang_mesin` sudah berada di sumbu tengah seperti modul propulsi, namun belum memiliki bahu miring (*fairing*) yang menyatu ke badan tengah.
- **Badan Tengah (Utara & Selatan)**: Dek utara (`x=13..47`) lebih panjang ke timur dibanding dek selatan (`x=13..41`), meninggalkan ruang kosong tidak simetris tepat di depan `pentri` dan di barat daya `kokpit`.
- **Haluan / Kepala Pesawat (Timur)**: `kokpit` (`10 × 5`) terlihat kotak kaku dan gambar moncong lama (`prow.png`) menempel dengan offset terpisah sehingga tidak menyambung mulus dengan dinding maupun kaca jendela.

### Usulan Siluet Outer Line Model Apollo
Seluruh badan **Saber S-STR01** dibungkus oleh satu kontur siluet berlapis (*outer line* gelap `#161E2E` → pinggiran baja terang `#CBD7E5` → pelat lambung putih-perak Apollo `#E2E7EE`) dengan garis bevel 45° yang menyambung mulus dari ekor ke moncong:

```
                              _____________________________
                             /  KM   |  Kamar  |  R.Tengah | Pentri \
      _____[Thruster]_______/   Ryu  |   Ryu   |           |         \    (Parabola Atas)
     |                     /---------+---------+-----------+----------\   [Suar Merah]
    =|   Ruang Mesin     |  <====== LORONG TENGAH (Pintu Geser) =====> |====/  \
    =|   (Modul Propulsi)|  \                                          |   |    \  Kanopi
    =|___________________|   \-------+---------+-----------+----------/    |     | Moncong
                              \ Storage| KM Kru | Kmr Kru  | R.Meeting \  [Suar] | Apollo
                               \_______|________|__________|___[Radiator]_/      /
                                                                          (Parabola Bawah)
```

- **Bahu Miring Haluan & Buritan**: Sudut 45° rapi yang menyatukan `ruang_mesin` → Badan Tengah → `lorong` → `kokpit` tanpa patah siku 90°.
- **Ruang Kosong Tenggara (samping `ruang_meeting`)**: Diisi panel *radiator/service fairing* eksterior berbingkai baja agar siluet kiri-kanan (utara-selatan) tampak **simetris dan kokoh** seperti wahana Apollo sungguhan.
- **Outer Line Tegas**: Kontur luar kapal berlapis (*double silhouette stroke*) dengan bayangan lembut dan aksen paku keling serta lampu navigasi sudut.
- **Posisi Ruangan Tetap Aman**: Seluruh 10 ruangan, 10 pintu geser belah dua, slot aktivitas kru, serta koordinat simpanan pemain tetap utuh dan dapat dilalui tanpa benturan baru.

---

## Rincian Pembaruan Kepala Pesawat, Kokpit & Ujung Lorong

### 1. Ekstraksi Aset dari Tileset Anda
Memotong dan membersihkan latar belakang hitam secara presisi dari `Spaceship Hull & Cockpit Window Set` menjadi aset piksel transparan di dalam aplikasi:
- **Kanopi Moncong Kokpit Terakit**: bingkai depan & sudut diagonal atas/bawah dengan rongga kaca transparan sehingga bintang/luar angkasa tampak dari dalam kokpit.
- **Armor & Bevel Eksterior**: pelat samping atas/bawah, sudut miring (*bevel*) atas & bawah, serta transisi bertingkat (*step*) dari lorong ke kokpit.
- **Detail Eksterior & Lantai**: antena parabola atas & bawah, kisi ventilasi lantai (*vent grate*), lampu suar merah & kuning (*beacon*), dan pipa sambungan.

### 2. Rangka Kepala Pesawat & Ujung Lorong
- **Sambungan Lorong ke Kokpit**: Menambahkan dinding miring (*bevel*) atas dan bawah di kedua sisi `d_kokpit`, lengkap dengan pintu geser otomatis belah dua di tengah ambang.
- **Strip Tiga Warna NASA Apollo**: Garis horizontal biru tua, merah, dan emas di dinding dalam kokpit serta ujung lorong menuju pintu kokpit.
- **Kanopi Moncong Timur**: Mengganti `prow.png` lama dengan rangka kanopi hasil ekstraksi tileset yang membungkus tepat di ujung timur kokpit, ditambah kaca biru tua transparan (*tinted starlight glass*), pantulan kaca tipis, **dua antena parabola** di bahu atas & bawah, serta **lampu suar merah (atas) & kuning (bawah)** yang berkedip halus.

### 3. Penataan Ulang Interior Kokpit (Sesuai Gambar Preview)

```
  +----------------------------------------------------------+
  |   [Loker] [Rak Alat]    (Lampu)        (Lampu)            \
  |                                      [Kursi] [Konsol]      \  Kanopi
  |   [Kisi Vent]                                        |      | Kaca
  =                                [Radar Tengah]        |      | Depan
  | Pintu Geser                                          |      | Apollo
  =   [Kisi Vent]                        [Kursi] [Konsol]      /
  |                                                           /
  |   (Lampu)      [Tanaman]  [Peti]        (Lampu)          /
  +----------------------------------------------------------+
```

- **Dinding Utara**: Loker putih (`apollo.locker`) dan rak peralatan (`apollo.shelf`) di sisi kiri, serta lampu dinding hangat & panel kabel.
- **Lantai Tengah**: Kisi ventilasi lantai (`vent_grate`) atas & bawah serta **pedestal radar hijau menyala** (`konsol_navigasi`) tepat di tengah kokpit.
- **Area Timur (Menghadap Jendela)**: Dua kursi pilot & kopilot (`kursi_pilot`) di atas **rel lantai kembar**, menghadap dua konsol penerbangan depan (`konsol_radar` & `konsol_status`) tepat di depan panorama kaca kanopi (`jendela_kokpit`).
- **Dinding Selatan**: Tanaman pot hijau (`apollo.plant`) dan peti suplai putih (`apollo.crate`) dengan lampu dinding hangat.
- Seluruh interaksi (`konsol_navigasi`, `konsol_radar`, `konsol_status`, `kursi_pilot`, `jendela_kokpit`) tetap aktif, mudah dijangkau, dan bebas tumpang tindih dengan karakter.

---

## Tahapan Pengerjaan
1. **Ekstraksi & Kurasi Aset Tileset**: Potong aset dari gambar tileset Anda, bersihkan latar hitam menjadi alpha transparan, dan sesuaikan skalanya agar tajam (*nearest-neighbor*).
2. **Penataan Ulang Data Kokpit**: Perbarui posisi prop & lampu kokpit serta tambahkan kisi ventilasi & detail rel lantai agar selaras dengan gambar preview (sambil menjaga validitas spawn, slot, dan batas prop).
3. **Render Siluet Apollo, Kanopi & Bevel Lorong**: Gambar siluet *outer line* kapal Apollo menyeluruh (termasuk fairing penyeimbang dekat `ruang_meeting` dan bahu `ruang_mesin`), bevel ujung lorong, strip Apollo, kanopi kaca transparan, parabola atas/bawah, dan lampu suar berkedip.
4. **Verifikasi & Tes Otomatis**: Perbarui pengujian jika diperlukan, jalankan tes unit JVM untuk memastikan semua 10 ruangan, 10 pintu, slot, dan interaksi tetap valid, lalu pastikan aplikasi terkompilasi tanpa error.

---

## Hal yang Tetap Dipertahankan
- Sistem pintu geser otomatis belah dua, graf topologi 10 pintu, Peta Kapal dengan transisi fade, **Wardrobe Universal LPC** (590 item, 6 tipe tubuh termasuk Child), serta **Generator & Spawner NPC**.
