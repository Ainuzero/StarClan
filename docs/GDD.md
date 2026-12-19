# StarClan - Game Design Document

**Judul:** StarClan  
**Genre:** Sim kehidupan + eksplorasi + manajemen antariksa 2D pixel art  
**Platform:** Android, landscape, sentuh  
**Bahasa utama:** Indonesia, siap Inggris  
**Engine:** Godot 4.8-stable  
**Versi paket:** v1.0 (19 Des 2026)

## Premis

Ryu, pria tinggi dan tampan, terbangun terdampar di luar angkasa. Pesawatnya ternyata pesawat dari game yang semalam ia mainkan: Saber (S-STR01). Misteri inti: kenapa game itu nyata, dan apa itu "Mercusuar Kejora" (rantai quest lore, dibuka di Fase 08, diselesaikan di Fase 20).

Saber S-STR01 = markas awal + rumah berjalan.

## 10 Area Kapal (semua WAJIB bisa dijelajahi & berfungsi)

1. **kokpit** — peta bintang, lompat sektor, status kapal, radar & komunikasi, pendaratan.
2. **ruang_tengah** — santai, papan misi, hiburan, interaksi kru (keakraban).
3. **ruang_meeting** — rapat, diplomasi, aliansi, strategi perang, armada, kebijakan planet.
4. **kamar_ryu** — tidur/simpan/istirahat.
5. **kamar_mandi_ryu** — pulih stres/kebersihan/status.
6. **kamar_kru** — kamar kru/pasangan.
7. **kamar_mandi_kru** — pulih stres/kebersihan/status.
8. **pentri** — masak, makan bersama, pulih energi & moral.
9. **storage** — kargo berbasis grid (material, modul, barang dagangan).
10. **ruang_mesin** — inti daya, perawatan Fuel/Oxygen/Hull, crafting teknis, perbaikan, upgrade kapal.

## Fitur (dibangun bertahap, semua harus tuntas)

- Rekrutmen kru (stat, peran, kepribadian, dialog unik)
- Eksplorasi sektor prosedural
- Romansa & pernikahan TANPA batas jumlah pasangan (struktur data tanpa cap)
- Base planet
- Tambang & resource
- Crafting & upgrade
- Jual-beli resource & kapal
- Armada
- Pemimpin planet
- Faksi, aliansi, diplomasi, perang

## Referensi rasa

- Out There: Fuel/Oxygen/Hull, kargo grid, event teks bercabang, WAJIB pity system anti-deadlock
- Stardew Valley: ritme harian, hadiah, romansa, masak, kebun hidroponik; SUDUT KAMERA (top-down 3/4)
- No Man's Sky: sektor, bioma, upgrade, base
- Octopath Traveler: LOOK HD-2D, dipendekatkan di Godot 2D

## Konten dewasa

Romansa tanpa adegan seksual eksplisit (fade-to-black / teks implisit). Wajib, demi kebijakan toko aplikasi.

## Latar belakang (ringkasan untuk agen)

Ryu terbangun di dalam Saber S-STR01, pesawat yang sebelumnya hanya ada dalam game yang ia mainkan. Game itu kini nyata. Ia harus menjaga hidup kru, menjelajahi sektor-prosedural, membangun base planet, dan membongkar misteri Mercusuar Kejora sambil mengelola Fuel, Oxygen, dan Hull.
