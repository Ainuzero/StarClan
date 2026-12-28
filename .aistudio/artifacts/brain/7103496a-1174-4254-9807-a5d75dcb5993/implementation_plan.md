# StarClan Fase 08B: Mesin Narasi, Event Teks Bercabang, Pemilih Event & Pity, Quest Log, dan Lore "Mercusuar Kejora"

Implementasi mesin narasi fleksibel berbasis DSL (Domain Specific Language) untuk evaluasi kondisi dan eksekusi efek, 44 event narasi bercabang lintas 8 kategori peristiwa antariksa, sistem pemilih event dengan proteksi anti-sial (*BadLuckTracker*) dan batas aman kerugian (*EventFloor*), pelacak misi (*QuestLog*) beserta alur lore utama "Mercusuar Kejora" (8 babak) dan 4 misi sampingan, antarmuka `EventPanel` dan `QuestPanel`, serta handler `QuestBoardHandler`.

## User Review & Critical Decisions

> [!IMPORTANT]
> Keputusan desain antarmuka dan interaksi telah disepakati bersama pengguna:

- **Confirmed Decision 1 (Penyajian Teks Cerita & Dialog)**: Efek mesin tik (*typewriter effect*) bertahap yang dinamis sesuai `Settings.text_speed`, dilengkapi kemampuan ketuk (*tap-to-skip*) untuk langsung menampilkan seluruh teks secara instan.
- **Confirmed Decision 2 (Indikator Risiko Pilihan)**: Persentase angka peluang sukses ditampilkan secara transparan dan langsung pada tombol pilihan (misalnya "[60% Sukses] Buka paksa pintu kargo").
- **Confirmed Decision 3 (Organisasi Papan Misi / Quest Panel)**: Antarmuka tab terpisah yang bersih dan mudah dinavigasi antara "Misi Utama" (*Mercusuar Kejora*) dan "Misi Sampingan" (*Dapur Hidup*, *Panggilan Pertama*, *Jejak Penyelamat*, *Kapal yang Sehat*).

---

## 1. Overview & Core Concept

- **What It Does**: Menghidupkan galaksi StarClan melalui narasi interaktif bergaya *Out There* dan RPG petualangan teks luar angkasa klasik. Setiap kali Ryu tiba di sistem bintang baru atau berpatroli, sistem dapat memicu kejadian acak dengan narasi dramatis, pilihan konsekuensi nyata, uji keberuntungan berisiko (*risk roll*), dan imbalan/kerugian sumber daya.
- **Target Audience / Persona**: Pemain yang menyukai cerita sci-fi naratif yang mendalam, eksplorasi misteri kosmik, dan konsekuensi pilihan moral/taktis di luar angkasa.
- **Key Value**: Mengintegrasikan seluruh subsistem game (Vitals, Stats, Cargo, Upgrades, Navigation, Flags, Time) ke dalam satu loop penceritaan yang kohesif, serta membuka misteri eksistensial Ryu melalui quest lore "Mercusuar Kejora".

---

## 2. User Experience & Visual Design

### Key User Flows
1. **Pemicu Kedatangan Antarbintang**: Saat kapal Saber tiba di sistem bintang (`EventBus.system_arrived`), `EventSelector` mengevaluasi probabilitas kemunculan event (55% kedatangan normal, 80% kunjungan pertama, maksimal 3 event per hari).
2. **Penyajian Event (`EventPanel`)**: Layar membeku aman (*pause*), menampilkan frame sci-fi navy pekat (`#101C2B`), nama pembicara/situasi, dan narasi bertahap dengan efek mesin tik.
3. **Pengambilan Keputusan & Uji Risiko**: Pemain disajikan 2 hingga 4 pilihan aksi. Pilihan berisiko menampilkan probabilitas sukses secara eksplisit. Pilihan yang belum memenuhi syarat (misal: butuh perkakas tertentu atau level skill) ditampilkan redup dengan keterangan syarat.
4. **Hasil & Umpan Balik Instan**: Memilih opsi menjalankan rantai efek atomik (penambahan/pemotongan Fuel, O2, Hull, Stamina, Moral, Stres, Item, atau Flag). Ringkasan perubahan stat ditampilkan melalui toast notifikasi, dan hasil negatif dicatat ke `BadLuckTracker`.
5. **Akses Papan Misi (`QuestBoardHandler` -> `QuestPanel`)**: Berinteraksi dengan `papan_misi` di kokpit membuka antarmuka misi ber-tab untuk memantau progres babak lore "Mercusuar Kejora" dan tujuan misi sampingan.

### Visual Identity & Theme
- **EventPanel**:
  - Panel semi-transparan bertepi teal (`#68B8C4`) dengan aksen kartu narasi.
  - Tipografi terbaca jelas dengan warna teks `#E7F0FA` dan kontras tajam.
  - Tombol pilihan berukuran besar (tinggi minimal 40px) dengan indikator risiko warna kuning emas (`#FFD94D`) atau merah bata (`#EF5350`).
- **QuestPanel**:
  - Dua tab utama: "Misi Utama" (ikon mercusuar kosmik) dan "Misi Sampingan" (ikon perkakas/kompas).
  - Kartu langkah misi menampilkan indikator status (Belum, Aktif, Selesai) dan petunjuk arah sistem bintang yang relevan.

---

## 3. Key Product Decisions & Trade-Offs

### Decision 1: Mesin DSL Kondisi & Efek Terpadu
- **Pendekatan**: Membuat parser token `EffectToken` dan evaluator kondisi `ConditionEvaluator` yang seragam untuk event, item, quest, dan dialog masa depan.
- **Rasional**: Mencegah fragmentasi kode logika antara efek item kargo (Fase 06) dan event narasi. Token yang baru didukung di fase masa depan (seperti `recruit`, `affection`, `battle`) tetap valid secara sintaksis dan dilewati secara aman saat runtime (*graceful fallback*).

### Decision 2: Proteksi Kerugian Ganda (Anti-Sial & EventFloor)
- **Pendekatan**:
  1. *BadLuckTracker*: Menghitung streak event negatif beruntun. Pada streak >= 3, bobot event negatif dipotong 50%. Pada streak >= 5, generator secara mutlak hanya memicu event positif (*windfall*).
  2. *EventFloor*: Memastikan kerugian vital kapal (Fuel, Oxygen, Hull) tidak pernah menembus batas bawah darurat (`floor_min = 5.0`), kecuali pada pilihan yang secara eksplisit ditandai berisiko tinggi (`risky: true`).
- **Rasional**: Menjaga ketegangan naratif tanpa membuat pemain frustrasi atau terjebak dalam kondisi *soft-lock* yang tak terhindarkan.

### Decision 3: Struktur Konten Modular 44 Event & 8 Lore
- **Pendekatan**: Membagi 44 event ke dalam file JSON tematik di folder `data/events/`:
  - `derelict.json` (10 event reruntuhan kapal dan anomali ruang hampa)
  - `merchant.json` (8 event pedagang pengelana dan barter antariksa)
  - `distress.json` (8 event panggilan darurat dan penyelamatan awak kapal lain)
  - `hostile.json` (6 event ancaman bajak laut / patroli non-tempur)
  - `planet.json` (4 event survei permukaan dan fenomena atmosfer)
  - `pity.json` (2 event narasi bantuan darurat "Klan Bintang" saat krisis Fuel/O2)
  - `lore.json` (8 event babak utama rantai Mercusuar Kejora)
- **Rasional**: Memudahkan penulisan, penelaahan paritas dua bahasa (ID & EN), dan validasi integritas graf cerita tanpa satu file raksasa yang rentan konflik git.

---

## 4. Technical Architecture & Data Strategy

### Component Hierarchy & Interaction Flow

```
┌────────────────────────────────────────────────────────────────────────┐
│                          GAME WORLD & EVENTS                           │
│  [EventBus.system_arrived]                    [Papan Misi Kokpit]      │
└───────────────────┬──────────────────────────────────┬─────────────────┘
                    │                                  │
                    ▼                                  ▼
      ┌───────────────────────────┐      ┌───────────────────────────┐
      │       EventSelector       │      │     QuestBoardHandler     │
      │  (BadLuckTracker Check)   │      └─────────────┬─────────────┘
      └─────────────┬─────────────┘                    │
                    │                                  ▼
                    ▼                    ┌───────────────────────────┐
      ┌───────────────────────────┐      │        QuestPanel         │
      │      NarrativeEngine      │      │  - Tab Utama & Sampingan  │
      │   (start NarrativeSession)│      │  - Evaluasi Langkah Aktif │
      └─────────────┬─────────────┘      └─────────────┬─────────────┘
                    │                                  │
                    ▼                                  │
┌───────────────────────────────────────┐              │
│              EventPanel               │              │
│  - Typewriter Text & Speaker          │              │
│  - Choices with Risk Percentages      │              │
│  - Tap to Skip & Effect Summary       │              │
└───────────────────┬───────────────────┘              │
                    │                                  │
                    ▼                                  ▼
┌────────────────────────────────────────────────────────────────────────┐
│                        NARRATIVE CORE LAYER                            │
│  - ConditionEvaluator: eval(cond, host) -> bool                        │
│  - EffectRunner: apply(token, host) -> EffectResult                    │
│  - GameNarrativeHost: implements NarrativeHost (GameState Bridge)      │
│  - QuestLog: active, completed, auto-advance on world events           │
└────────────────────────────────────────────────────────────────────────┘
```

### Data Schemas & Models
- `EffectToken`: Mem-parse token aksi: `fuel+=10`, `item+=scrap:2`, `flag=met_trader`, `quest=mercusuar:advance`, dll.
- `ConditionEvaluator`: Mengevaluasi ekspresi: `fuel>20`, `item:scrap>=2`, `skill:engineering>=2`, `flag:visited_mercusuar`, dll.
- `EventDef`: Struktur representasi node event dengan `start_node`, peta `nodes`, opsi pilihan, probabilitas risiko, dan tag peristiwa.
- `NarrativeSession`: Mengelola eksekusi sesi cerita aktif, navigasi antar node, riwayat pilihan, dan pemutusan hasil akhir (*outcome*).
- `QuestDef` & `QuestLog`: Model pelacak misi dengan syarat auto-advance pada tiap langkah dan pemberian hadiah atomik.

---

## 5. Verification & Testing Plan

1. **Unit Tests (GDScript)**:
   - `test_effect_token.gd`: Parsing seluruh format token valid, penanganan token tak dikenal, dan verifikasi registri token fase mendatang.
   - `test_condition_evaluator.gd`: Tabel uji komprehensif seluruh kunci kondisi, operator perbandingan (`>`, `<`, `==`, dll.), logika negasi (`!`), dan alternatif (`|`).
   - `test_effect_runner.gd`: Eksekusi efek terhadap stat kapal, inventaris kargo, flag, dan perlindungan batas bawah *EventFloor*.
   - `test_narrative_engine.gd`: Penelusuran alur sesi event dengan seed deterministik, percabangan pilihan, dan batas proteksi loop (maks 200 langkah).
   - `test_event_selector.gd`: Simulasi 20.000 pemilihan event berseed membuktikan penurunan probabilitas event negatif saat streak bad luck tinggi, serta aktivasi windfall.
   - `test_event_data_integrity.gd`: Validasi integritas graf seluruh 44 event (tidak ada node yatim, semua alur dapat mencapai `END`, dan tidak ada jalan buntu).
   - `test_quest_log.gd`: Uji siklus hidup quest (start, auto-advance langkah, penyelesaian, dan penerimaan reward).
   - `test_event_flow_headless.gd`: Pengujian integrasi penuh mulai dari kedatangan di sistem, pembukaan event, pemilihan opsi, hingga penutupan sesi.
2. **Schema & Loc Parity Verification**:
   - `tools/validators/events.py` memeriksa seluruh file event dan quest JSON.
   - `bash tools/verify.sh --no-godot` memastikan tidak ada kesalahan registrasi, pengetikan statis lolos, dan lisensi aman.
