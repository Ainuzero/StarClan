# StarClan Fase 06 — Inventaris Kargo Grid, Crafting, & Pencarian Fuzzy (Godot 4.8)

Menghadirkan sistem barang dan perakitan penuh pada basis skrip **Godot 4.8 GDScript**: definisi item berbasis JSON, kargo grid `8×6` berotasi ala *Out There*, stasiun *crafting* dengan *skill* dan kualitas makanan, pembungkus pencarian toleran-typo `FuzzySearch` bawaan Godot 4.8, pengisian `CargoPityProbe` dari kargo nyata, serta panel UI sentuh yang nyaman di layar HP.

---

## User Review & Critical Decisions

> [!IMPORTANT]
> Keputusan berikut merangkum pilihan yang telah dikonfirmasi pada tahap klarifikasi serta standar teknis Fase 06 yang akan dijadikan acuan implementasi.

- **Confirmed Decision 1 — Basis Skrip Godot 4.8**: Seluruh modul logika, skena UI, data JSON, validator Python, dan skrip uji unit dibangun menggunakan **Godot 4.8 GDScript** sesuai arsitektur repositori awal StarClan, tanpa merusak proyek Android Kotlin aktif.
- **Confirmed Decision 2 — Akses Bebas Kargo & Crafting**: Pengaturan `cargo_anywhere` aktif secara bawaan (`true`), sehingga pemain dapat memindahkan, memutar, memisah, menggabung, dan merapikan isi kargo kapan saja melalui tombol HUD **"Tas"**, serta membuka fitur *crafting* baik dari prop stasiun di ruangan maupun langsung melalui tab stasiun di dalam panel.
- **Confirmed Decision 3 — Interaksi Sentuh Grid `8×6`**: Menggunakan pola **tap-pick → tap-place** dilengkapi tombol **Putar**, pratinjau sorotan sel hijau/merah untuk posisi sah/tabrakan, dan tombol **"Rapikan"**—menghindari bentrok *drag-and-drop* dengan pengguliran layar sentuh di HP.
- **Verified API Note (`FuzzySearch` Godot 4.8)**: Berdasarkan dokumentasi resmi Godot `latest`, `FuzzySearch` (memperkenalkan `FuzzySearch` & `FuzzySearchMatch`) diakses melalui `ClassDB.instantiate(&"FuzzySearch")` dengan metode `search_all(query: String, targets: PackedStringArray) -> Array[FuzzySearchMatch]` (`original_index`, `score`, `target`, `get_matched_substrings()`), dipasangkan dengan *fallback* Damerau-Levenshtein deterministik bila kelas eksperimental tersebut belum tersedia pada target *runtime*.

---

## 1. Overview & Core Concept

- **What It Does**: Mengubah ekonomi barang dan bertahan hidup kapal *Saber S-STR01* dari sekadar pengisian stat langsung menjadi manajemen ruang fisik (`8×6` sel kargo), konversi bahan mentah ke bahan bakar/oksigen/perbaikan/makanan/hadiah melalui 4 stasiun *crafting*, serta deteksi suplai nyata oleh `CargoPityProbe` sebelum bantuan darurat *Pity* dipicu.
- **Target Audience / Persona**: Pemain StarClan di perangkat mobile landscape (`480×270` unit logis) yang menginginkan taktik tata kargo ringkas ala *Out There* dengan pengalaman sentuh cepat dan pencarian item/resep yang memaafkan kesalahan ketik.
- **Key Value**: Menciptakan loop *survival* tertutup yang adil—setiap sel ruang di gudang berharga, keahlian memasak memberi bonus efek hidangan, operasi *crafting* bersifat atomik (anti-kehilangan bahan saat kargo penuh), dan pemain tidak akan terjebak *softlock* berkat pemeriksaan bahan *craftable* oleh `CargoPityProbe`.

---

## 2. User Experience & Visual Design

### Key User Flows

1. **Membuka Tas & Mengelola Kargo**:
   - Pemain mengetuk tombol **"Tas"** di HUD → `TimeSystem` masuk jeda lewat *stack* `&"panel"` dan membuka layar penuh `CargoPanel` pada mode landscape.
   - Paket item awal (`starter_items`) otomatis tersusun rapi di grid `8×6`. Mengetuk item memunculkan `ItemTooltip` di panel kanan beserta tombol kontekstual (**Gunakan**, **Putar**, **Pisah**, **Buang**, **Pindah**).
   - Pada mode **Pindah**, mengetuk sel tujuan menampilkan pratinjau grid **hijau** bila ukuran `(w×h)` muat tanpa tabrakan atau **merah** bila terhalang; mengetuk **Putar** menukar orientasi `w ↔ h`. Tombol **"Rapikan"** langsung memanggil `compact()` deterministik, sementara kolom cari memfilter grid secara *real-time* memakai `FuzzyFinder`.
2. **Menggunakan Item & Bonus Kualitas Masakan**:
   - Mengetuk **Gunakan** mengeksekusi baris efek DSL (`fuel+=15`, `oxygen+=20`, `hull+=10`, `stamina+=25`, `kenyang+=30`, `moral+=5`, `stres-=10`). Hidangan kategori `meal` membawa pengali kualitas (hingga `+50%`) berdasarkan selisih level keahlian memasak saat dibuat.
3. **Merakit & Memasak di Stasiun Crafting**:
   - Pemain berpindah ke tab **Crafting** (atau berinteraksi dengan prop Kompor / Bangku Mesin / Fabricator / Bangku Upgrade). Daftar resep difilter per stasiun dan dicari via `FuzzyFinder` (misal mengetik *"nasi gorng"* tetap menyorot *Nasi Goreng Antariksa*).
   - Bahan baku ditandai **hijau** bila stok kargo mencukupi dan **merah** bila kurang; pemilih jumlah massal (`1..99`) mengecek apakah seluruh output muat di kargo sebelum memotong bahan. Saat sukses: waktu maju (`advance_minutes`), stamina berkurang (`2` per craft), dan XP *skill* bertambah (`+10`).

### Visual Identity & Theme

- **Aesthetic Direction**: Retro-futuristik *Apollo/NASA pixel-art HUD* berbingkai tegas, selaras penuh dengan `TimeHUD` dan palet `starclan_50`.
- **Color Palette & Mood**: Latar gelap *deep navy* (`#101C2B`), panel konten *slate blue* (`#172638`) dengan garis tepi `#435D78`, teks utama `#E7F0FA`, teks sekunder `#8FA3B8`, sorotan seleksi/validasi hijau-teal (`#68B8C4` / `#5CE08C`), penanda bahaya/tabrakan merah (`#E85D5D`), serta aksen *rarity* dan bonus kualitas emas (`#FFD94D`).
- **Layout & Touch Ergonomics**: Komposisi dua panel mendatar (`480×270` logis) dengan petak grid `20×20` unit per sel, tombol sentuh minimal `36×36` unit logis, *stepper* kuantitas `+ / -`, dan indikator kapasitas sel terpakai di *header*.

---

## 3. Key Product Decisions & Trade-Offs

- **Decision 1 — Pembungkus Tunggal `FuzzyFinder` dengan Dynamic `ClassDB` Instantiation**
  - *Chosen Approach*: Mengisolasi pemanggilan `FuzzySearch` Godot 4.8 melalui `ClassDB.class_exists(&"FuzzySearch")` + `ClassDB.instantiate(&"FuzzySearch")` disertai *fallback* internal (normalisasi diakritik + skor *subsequence* + bonus awal kata + jarak Damerau-Levenshtein `<= 2`) dan sakelar uji `force_fallback`.
  - *Why*: Menjamin skrip bebas error kompilasi di versi Godot atau runner CI tanpa `FuzzySearch`, sementara UI tetap mendapat pencarian toleran-typo konsisten di Kargo, Crafting, hingga fase Pasar/Log berikutnya.
  - *Alternatives Considered*: Memanggil kelas `FuzzySearch` secara statis langsung di skrip UI—berisiko gagal *parse* pada build headless tertentu dan menyebar logika pencarian ke banyak tempat.

- **Decision 2 — Eksekusi Atomik pada `remove_item`, `compact`, dan `CraftingService.craft`**
  - *Chosen Approach*: Memvalidasi total stok seluruh tumpukan dan menyimulasikan penempatan output pada *snapshot* grid sebelum memotong bahan atau menata ulang penempatan.
  - *Why*: Mencegah bahan baku hilang saat ruang kargo penuh atau kegagalan *move/compact*, serta memastikan XP hanya diberikan ketika perakitan benar-benar selesai.
  - *Alternatives Considered*: Menghapus input terlebih dahulu lalu mencoba `add_item` dan mengembalikan sisa—berisiko *stack fragmentation* mengubah isi tas saat gagal.

- **Decision 3 — Integrasi `CargoPityProbe` Tanpa Menghapus Kontrak Fase 05**
  - *Chosen Approach*: Memperluas probe melalui `CargoPityProbe` yang memeriksa baik item siap pakai maupun resep darurat yang bahan bakunya tersedia di kargo (mengabaikan syarat stasiun), lalu menyambungkannya lewat `PityProbeFactory.from_state(state)`.
  - *Why*: Jika pemain masih membawa *hidrogen_mentah + katalis* di tas saat kehabisan fuel, sistem mengetahui pemain masih punya jalan keluar mandiri tanpa langsung memicu utang penarikan *Pity*.

---

## 4. Technical Architecture & Data Strategy

### Architecture & Component Diagram

```
┌───────────────────────────────────────────────────────────────────────────┐
│                         JSON Data & Asset Pipeline                        │
│  balance.json (cargo, crafting, starter) · items.json (45+) · recipes(35+)│
│  loc/{id,en}.json · asset_catalog.json · placeholder_specs · validator.py │
└───────────────────────────────┬───────────────────────────────────────────┘
                                │ DataDB / Loc
                                ▼
┌───────────────────────────────────────────────────────────────────────────┐
│                     Pure GDScript Logic (RefCounted)                      │
│                                                                           │
│  ┌──────────────┐   uses   ┌────────────────┐   applies   ┌────────────┐  │
│  │   ItemDef    │◄─────────│   CargoGrid    │────────────►│ ItemEffects│  │
│  │  ItemStack   │          │ ("cargo" save) │             │ (DSL +/-)  │  │
│  └──────┬───────┘          └───────┬────────┘             └─────┬──────┘  │
│         │                          │ mutates atomically         │         │
│         ▼                          ▼                            ▼         │
│  ┌──────────────┐          ┌────────────────┐          ┌───────────────┐  │
│  │  RecipeDef   │─────────►│CraftingService │─────────►│ PlayerStats & │  │
│  └──────────────┘  queries │ & FuzzyFinder  │          │  ShipVitals   │  │
│                    targets └───────┬────────┘          └───────▲───────┘  │
│                                    │ evaluates                 │          │
│                                    ▼                           │          │
│                            ┌────────────────┐                  │          │
│                            │ CargoPityProbe │──────────────────┘          │
│                            └────────────────┘   feeds DayRunner / Pity    │
└────────────────────────────────────┬──────────────────────────────────────┘
                                     │ Wrapped at Runtime
                                     ▼
┌───────────────────────────────────────────────────────────────────────────┐
│                   Godot UI & Runtime Autoload Bridge                      │
│  HudTrigger ("Tas") · CargoPanel (8x6 Grid) · CraftingPanel · ItemTooltip │
│  EventBus (+ cargo_changed, item_used, item_crafted) · TimeSystem Pause   │
└───────────────────────────────────────────────────────────────────────────┘
```

### Data Model & State

- **Item Definition (`ItemDef`)**: Menyimpan dimensi sel `[w, h]`, `stack_max`, kategori (`resource`, `material`, `module`, `food`, `meal`, `trade_good`, `tool`, `fuel`, `oxygen`, `repair`, `gift`, `key`, `consumable`), daftar `tags`, baris aksi `use` berformat DSL, `gift_tags` berrelasi (`loved`, `liked`, `disliked`), harga dasar, dan `rarity`.
- **Kargo Grid (`CargoGrid` — kunci simpan `"cargo"`, versi skema `1`)**: Menyimpan dimensi aktif (`8×6` hingga `16×12`) dan daftar penempatan unik `{placement_id, item_id, qty, x, y, rotated}`. Invarian ketat menjamin nol tumpang tindih sel, nol sel keluar batas, konservasi kuantitas total selama `move`/`compact`, dan *round-trip* serialisasi identik.
- **Resep & Efek DSL (`RecipeDef`, `CraftingService`, `ItemEffects`)**: Mendefinisikan stasiun (`kompor`, `bangku_mesin`, `fabricator_base`, `bangku_upgrade`), bahan input/output, durasi menit, prasyarat level keahlian, dan `unlock_flag` (seperti `romance_ring_unlocked` untuk `cincin_bintang`).

### Interactive Component & State Mapping

- **Pencarian Terpadu (`FuzzyFinder`)**: Menggabungkan `"<nama terlokalisasi> <id> <tags>"` menjadi *target string* sehingga `CargoPanel` dan `CraftingPanel` merespons input parsial/typo secara instan tanpa memanggil API eksperimental secara langsung dari node UI.
- **Siklus Aksi UI Sentuh**:
  - *Pilih Sel / Item* → menyinkronkan `ItemTooltip`, mengecek kelayakan *Gunakan/Putar/Pisah/Buang*, dan mengaktifkan pratinjau penempatan hijau/merah saat memindah.
  - *Ketuk Buat (1..99)* → memanggil `CraftingService.craft(...)` → memajukan `TimeSystem`, memotong `PlayerStats` stamina, memperbarui tampilan grid & bahan, lalu memancarkan `cargo_changed` dan `item_crafted` di `EventBus`.
- **Validasi & Uji Deterministik**: Validator Python memeriksa integritas skema JSON (`>= 45` item, `>= 35` resep, ikon katalog, dan kunci lokalisasi `id`/`en`), sementara 6 skrip uji GDScript memverifikasi `ItemDef`, `CargoGrid` (termasuk 2.000 operasi acak *Monte Carlo* ber-*seed*), seluruh resep di `recipes.json`, `FuzzyFinder` (mode native & `force_fallback`), `CargoPityProbe`, serta interaksi `CargoPanel`.
