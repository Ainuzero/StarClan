# Rencana Fase 04 - Ruangan Lain, Pintu, Transisi

## Urutan PART
- PART A: 8 layout ruangan (`data/rooms/*.json`), `interactables.json` (+24 baris), kunci Loc ID/EN (+48 kunci),
  validator `tools/validators/rooms.py` mewajibkan 10 layout, tes layout/grid/ShipWorld diperluas.
- PART B: 11 prop placeholder baru (`counter_a`, `fridge_a`, `sink_a`, `shower_a`, `washbasin_a`, `toilet_a`,
  `shelf_a`, `generator_a`, `machine_a`, `workbench_a`, `terminal_a`) di katalog + spec + gambar.
- PART C: tes transisi semua 9 pintu (dua arah) dan semua 10 ruangan.

## Peta 8 ruangan (16 px per sel)
- ruang_meeting 20x12: pintu barat d_tengah_meeting [0,5]; meja rapat 4x2 di [7,4] + 4 kursi; papan strategi [14,0];
  terminal komunikasi [16,9]; tanaman [2,9].
- kamar_ryu 14x10: pintu timur d_tengah_kamar_ryu [12,4]; pintu selatan d_kamar_ryu_mandi [6,9]; kasur 2x3 [2,2];
  lemari [9,2]; meja [8,6] + kursi [9,7]; lampu [11,7].
- kamar_mandi_ryu 10x8: pintu utara d_kamar_ryu_mandi [6,0]; pancuran 2x2 [1,1]; wastafel [7,1]; toilet [1,5].
- kamar_kru 16x10: pintu timur d_tengah_kamar_kru [14,4]; pintu selatan d_kamar_kru_mandi [7,9]; 2 kasur [2,2],[5,2];
  2 lemari [9,2],[10,2]; meja [9,6]; lampu [13,6].
- kamar_mandi_kru 10x8: pintu utara d_kamar_kru_mandi [7,0]; pancuran [1,1]; wastafel [6,1]; toilet [1,5].
- pentri 16x10: pintu utara d_tengah_pentri [7,0]; dapur 3x1 [3,2]; kulkas [11,2]; bak cuci [3,6]; meja makan 4x2 [6,5] + 4 kursi.
- storage 16x10: pintu barat d_tengah_storage [0,4]; pintu selatan d_storage_mesin [7,9]; peti [3,2] dst; 2 rak [10,2],[10,4]; lemari [13,2].
- ruang_mesin 16x12: pintu utara d_storage_mesin [7,0]; inti daya 3x2 [6,4]; 2 mesin 2x2 [2,2],[11,2]; meja teknis [11,7]; terminal [2,7]; lampu [8,9].

Semua pintu memakai sel lebar 2 secara horizontal (x..x+1). Untuk pintu di dinding barat, sel pertama ada di kolom 0
dan sel kedua di kolom 1 (interior). Untuk dinding timur, sel pertama di kolom w-2 dan sel kedua di kolom w-1.
Spawn `from_<asal>` diletakkan 1 sel di dalam dari sel pintu.

## Interactables baru (24)
meja_rapat, papan_strategi, terminal_komunikasi, tempat_tidur, lemari, meja_kamar, pancuran, wastafel, toilet,
tempat_tidur_kru, lemari_kru, meja_kru, pancuran_kru, wastafel_kru, dapur, kulkas, meja_makan, tempat_cuci,
peti_kargo, rak_kargo, inti_daya, perawatan, meja_teknis, konsol_mesin. Semua examine-only (handler fungsional Fase 07).

## Risiko
- Pintu ganda: setiap pintu di ship_doors harus muncul di kedua layout; divalidasi rooms.py + test_room_layout.
- Spawn di sel pintu: spawn diletakkan 1 sel di dalam agar Ryu tidak langsung memicu pintu lagi (DoorNode pasang `_armed`).
- Prop bertumpuk: susunan dicek validator rooms.py.
