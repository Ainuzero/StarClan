# Rencana Fase 03 - Fondasi Dunia Interior, Ryu, Kontrol Sentuh, Kokpit & Ruang Tengah

## Urutan PART
- PART A (logika murni + data): RoomLayout, RoomGrid, PlayerData, CameraRig, TouchGestureClassifier;
  data/ship_layout.json, data/ship_doors.json, data/interactables.json, data/rooms/{kokpit,ruang_tengah}.json,
  balance (+player/camera/touch), validator tools/validators/rooms.py, 6 tes GDScript.
- PART B (dunia): RoomBase, RoomBuilder, DoorNode, Interactable, scene tipis ruangan, ShipWorld, FadeLayer.
- PART C (Ryu & sentuh): Ryu + ryu.tscn, VirtualJoystick, ActionButton, TouchControls, PauseOverlay, game_root.
- PART D (konten): prop baru (11), kunci Loc (ruangan, prompt/examine, jeda), menu Mulai Baru -> ShipWorld.

## Peta ruangan (16 px per sel)
kokpit 20x12: dinding atas (baris 0) + jendela 6x1 di [7,0]; 3 konsol di baris 2 (radar [3,2], navigasi [9,2], status [15,2]);
kursi pilot [9,4]; pintu selatan d_kokpit_tengah di [9,11] (2 sel); spawn default [9,9], from_tengah [9,10].

ruang_tengah 24x14: hub; pintu utara d_kokpit_tengah [11,0], timur d_tengah_meeting [22,4] & d_tengah_storage [22,8],
selatan d_tengah_pentri [11,13], barat d_tengah_kamar_ryu [0,4] & d_tengah_kamar_kru [0,8] (nonaktif di Fase 03 karena
ruangan tujuan belum punya layout). Furnitur: sofa [3,6], meja rendah [7,6], papan misi [17,0] (dinding), konsol hiburan [20,3],
2 tanaman/lampu. Slot: sofa [4,7] cap 3, meja [7,7] cap 2, papan_misi [17,1] cap 1.

## Interactables
kokpit: konsol_navigasi (navigasi), konsol_radar (radar), konsol_status (status_kapal), kursi_pilot (duduk_pilot), jendela_kokpit (pandang_luar).
ruang_tengah: sofa (duduk), papan_misi (papan_misi), konsol_hiburan (hiburan).
Fase 03 belum punya handler fungsional -> semua action menampilkan toast examine_key.

## Risiko
- Y-sort: prop & Ryu ditaruh di node Objects (y_sort_enabled); titik y-sort = kaki/bawah footprint.
- Pintu: orientasi bukaan dideteksi dari tetangga dinding (atas/bawah dinding -> bukaan horizontal).
- Multitouch: joystick mengklaim satu index; tap dunia hanya dari event yang tidak dikonsumsi GUI.
- load_threaded_request di headless: dipoll singkat lalu fallback load() bila belum siap.
- Godot lokal tidak tersedia -> validasi GDScript lewat CI (lint_gd, check_registry lokal).
