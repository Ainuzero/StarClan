# StarClan Fase 07 — Sistem Interaksi & Objek Fungsional Saber

Menghadirkan interaksi fungsional penuh pada seluruh objek di kapal *Saber S-STR01*: tidur dengan animasi & ringkasan hari (`DaySummaryPanel`), mandi, masak & makan, kargo konsol, panel status kapal & pelunasan utang (`rescue_debt`), servis pemeliharaan reaktor/fuel/o2/hull (`MaintenanceService`), bangku *upgrade* kapal di ruang mesin (`ShipUpgradeService`), rekreasi hiburan & pembukaan fragmen *lore* berkala (`LoreLog`), jurnal, penyimpanan otomatis (`autosave`), serta `InteractionRouter` dengan verifikasi cakupan aksi dan `PENDING_ACTIONS`.

---

## User Review & Critical Decisions

> [!IMPORTANT]
> Keputusan berikut merangkum pilihan konfirmasi dari tahap klarifikasi serta standar arsitektur Fase 07:
> 1. **Alur Tidur & Animasi**: Mengetuk kasur di *Kamar Ryu* membuka `ChoicePanel` ("Tidur sampai pagi" / "Tidur siang 2 jam" / "Batal") disertai animasi pose tidur karakter, penghitungan jam istirahat, eksekusi pemulihan statistik, transisi *DayRunner*, penyimpanan otomatis (`autosave`), dan ringkasan hari (`DaySummaryPanel`).
> 2. **Status Kapal & Utang Penyelamatan**: Diakses via tab khusus pada popup detail HUD utama, menampilkan vital kapal, level *upgrade*, jumlah kru, dan tombol pelunasan `rescue_debt` dengan kredit pemain.
> 3. **Upgrade Kapal Berbasis Ruang Mesin**: Dikelola secara interaktif langsung dari prop **Bangku Upgrade** (*upgrade_bench*) di *Ruang Mesin* (`ruang_mesin`), mencakup 12+ peningkatan (kargo, *life support*, reaktor, lambung, mesin, kabin).

---

## 1. Overview & Core Concept

- **What It Does**: Menghubungkan setiap prop/interactable di 10 ruangan Saber ke *handler* logika fungsional dan panel sentuh khusus, memastikan tidak ada aksi yang tertinggal (*orphan actions*) berkat `InteractionRouter` dan tes cakupan `test_interaction_coverage.gd`.
- **Target Audience / Persona**: Pemain StarClan di perangkat mobile (*landscape* `480×270`) yang ingin mengelola rutinitas harian kapten Ryu, merawat reaktor kapal, merakit peningkatan, dan membuka misteri *lore* antariksa.

---

## 2. User Experience & Visual Design

- **Panel & Overlay Baru**:
  - `ChoicePanel`: Pilihan aksi bernavigasi tombol besar (>= 36-48 px touch target).
  - `DaySummaryPanel`: Ringkasan hari setelah tidur malam (perubahan stat Ryu, vitals kapal, utang, dan hari baru).
  - `ShipStatusPanel`: Status vital, upgrade level, dan pelunasan `rescue_debt`.
  - `UpgradePanel`: Pembelian 12+ *upgrade* kapal di bangku *upgrade*.
  - `MaintenancePanel`: Servis Fuel, Oksigen, dan Hull menggunakan item kargo secara atomik.
  - `MealPanel`: Memilih makanan/masakan dari kargo untuk dinikmati di meja makan.
  - `JournalPanel`: Menampilkan fragmen lore yang terbuka dan catatan penting.
- **Color Palette & Visuals**: Selaras dengan identitas retro-futuristik *Apollo/NASA* (*deep navy* `#101C2B`, *slate blue* `#172638`, aksen teal `#68B8C4`, dan emas `#FFD94D`).

---

## 3. Technical Architecture & Data Strategy

### Architecture & Component Diagram

```
┌────────────────────────────────────────────────────────────────────────┐
│                        Interactables & ShipWorld                       │
│  User approaches prop -> EventBus.interaction_requested(action, target)│
└────────────────────────────────────┬───────────────────────────────────┘
                                     │ dispatches
                                     ▼
┌────────────────────────────────────────────────────────────────────────┐
│                          InteractionRouter                             │
│  Routes action_id -> Handler (Sleep, Hygiene, Cooking, Upgrade, etc.)  │
└──────┬──────────────────┬─────────────────┬─────────────────┬──────────┘
       │                  │                 │                 │
       ▼                  ▼                 ▼                 ▼
┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐
│ SleepHandler │  │UpgradeService│  │Maint.Service │  │ LoreLog      │
│ & DayRunner  │  │(ship_upgrades)│  │ (Fuel/O2/Hull│  │(lore_fragments│
└──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘
```

- **Persistence Keys (NAMING.md)**:
  - `ship_upgrades` (`ShipUpgrades` model)
  - `lore_log` (`LoreLog` model)
- **Autosave Integration**: `SaveManager.autosave()` dipanggil otomatis setelah tidur malam (jika `Settings.autosave` aktif, *default true*).

---

## 4. Implementation Steps

1. **Part A (Logika & Data Inti)**:
   - `data/ship_upgrades.json`, `data/lore_fragments.json`.
   - `MaintenanceService`, `ShipUpgrades`, `ShipUpgradeService`, `LoreLog`.
   - Perluasan `SaveManager.autosave()` dan `SystemBootstrap`.
2. **Part B (InteractionRouter & Handlers Dasar)**:
   - `InteractionRouter` + daftar `PENDING_ACTIONS` (navigasi, radar, papan_misi, dll.).
   - *Handlers*: `SleepHandler`, `HygieneHandler`, `CookingHandler`, `MealHandler`, `CargoConsoleHandler`, `ShipStatusHandler`, `MaintenanceHandler`, `UpgradeHandler`, `ComfortHandler`, `EntertainmentHandler`.
   - Skena & skrip: `ChoicePanel`, `DaySummaryPanel`, `ToastLayer`.
3. **Part C (Panel Spesifik & Verifikasi Headless)**:
   - `ShipStatusPanel`, `UpgradePanel`, `MaintenancePanel`, `MealPanel`, `JournalPanel`.
   - Tes unit: `test_interaction_coverage.gd`, `test_maintenance.gd`, `test_ship_upgrades.gd`, `test_sleep_flow.gd`, `test_meal_flow.gd`, `test_lore_log.gd`, `test_handlers_headless.gd`.
   - Validator item/upgrade/lore di `tools/validators/`.
