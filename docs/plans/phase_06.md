# Phase 06 Plan — Item Data-Driven, Kargo Grid, Crafting, & FuzzyFinder (Godot 4.8)

## 1. Skema JSON Final

### `data/items.json`
Tabel berformat `{"rows": [...]}` dengan `50` item unik mencakup seluruh 13 kategori (`resource`, `material`, `module`, `food`, `meal`, `trade_good`, `tool`, `fuel`, `oxygen`, `repair`, `gift`, `key`, `consumable`):
- `id`: String snake_case unik.
- `name_key`: `item.<id>.name`, `desc_key`: `item.<id>.desc` (kunci wajib ada di `data/loc/id.json` dan `data/loc/en.json`).
- `category`: salah satu dari 13 kategori standar.
- `size`: `[w, h]` (integer `>= 1`, rotasi menukar `w` dan `h`).
- `stack_max`: `int >= 1`, `base_price`: `int >= 0`, `rarity`: `1..5`.
- `tags`: minimal `1` tag (mis. `logam`, `bahan_bakar`, `makanan`, `alat`, `modul`, `langka`, `manis`, `bunga`).
- `icon`: `"icon.item.<id>"` terdaftar di `data/asset_catalog.json` & `tools/placeholder_specs.json`.
- `use`: array token DSL kompatibel Fase 08 (`"fuel+=15"`, `"oxygen+=20"`, `"hull+=10"`, `"stamina+=25"`, `"kenyang+=30"`, `"kebersihan+=15"`, `"moral+=5"`, `"stres-=10"`).
- `gift_tags`: `{"loved": [], "liked": [], "disliked": []}` — item kategori `gift` wajib memiliki `>= 1` tag pada `loved`/`liked`.

### `data/recipes.json`
Tabel `{"rows": [...]}` dengan `38` resep valid pada 4 stasiun (`kompor`, `bangku_mesin`, `fabricator_base`, `bangku_upgrade`):
- `id`, `name_key` (`recipe.<id>.name`), `station`, `category`, `inputs`: `[{"item", "qty"}]`, `outputs`: `[{"item", "qty"}]`, `minutes`, `skill`: `{"name", "level"}`, `unlock_flag` (`""` atau flag seperti `"romance_ring_unlocked"` untuk `cincin_bintang`).

### `data/balance.json`
Menambah blok:
- `"cargo"`: `{"start_w": 8, "start_h": 6, "max_w": 16, "max_h": 12, "starter_items": [...]}`
- `"crafting"`: `{"xp_per_craft": 10, "stamina_per_craft": 2, "meal_bonus_per_level": 0.10, "meal_bonus_max": 0.50}`

## 2. Verifikasi API `FuzzySearch` Godot 4.8

Berdasarkan dokumentasi resmi Godot `latest` (`class_fuzzysearch.html` & `class_fuzzysearchmatch.html`):
- Kelas: `FuzzySearch` (turunan `RefCounted`, eksperimental di Godot 4.8) dan `FuzzySearchMatch`.
- Metode utama: `search_all(query: String, targets: PackedStringArray) -> Array[FuzzySearchMatch]` (mengembalikan daftar kecocokan terurut skor).
- Properti hasil pada `FuzzySearchMatch`:
  - `original_index: int` (indeks target pada array `targets`, default `-1`)
  - `score: int`
  - `target: String`
  - `get_matched_substrings() -> Array[Vector2i]`
- Implementasi di `FuzzyFinder`: memeriksa `ClassDB.class_exists(&"FuzzySearch")` dan `not force_fallback`, lalu memanggil `ClassDB.instantiate(&"FuzzySearch").call("search_all", query, targets)`. Bila kelas tidak tersedia atau hasil kosong untuk kueri typo berat, jatuh ke *fallback* Damerau-Levenshtein + *subsequence* + bonus awal kata.

## 3. Algoritma Inti (`CargoGrid` & `CraftingService`)

- **`auto_place(item_id, qty)`**:
  1. Memecah `qty` per tumpukan `<= stack_max`.
  2. Memindai sel `y = 0..height-1`, `x = 0..width-1`.
  3. Menguji orientasi normal `(w, h)` terlebih dahulu lalu terotasi `(h, w)` bila `w != h`.
  4. Mengembalikan total `qty` sisa yang gagal ditempatkan.
- **`compact()` (deterministik & konservatif)**:
  1. Mengumpulkan salinan semua penempatan yang ada (`item_id`, `qty`, `quality_mult`, `rotated`), mengurutkan berdasarkan `luas sel menurun (w*h)`, kemudian `item_id` abjad menaik, lalu `qty` menurun.
  2. Mencoba menata ulang seluruh daftar pada grid sementara dari kiri-atas ke kanan-bawah (normal & rotasi).
  3. Hanya mengganti keadaan grid bila **seluruh** item & total kuantitas persis sama (nol kehilangan barang).
- **`CraftingService.craft()` (atomik)**:
  1. Memeriksa `flags`, `station`, `stats.skill_level`, ketersediaan bahan, serta apakah seluruh `outputs` muat setelah simulasi penempatan pada salinan `CargoGrid` setelah bahan `inputs` dilepas.
  2. Bila valid: memotong `inputs`, memasukkan `outputs` (menyertakan bonus kualitas hidangan `+10%` per level di atas syarat resep, maks `+50%`), dan menambah `xp_per_craft = 10` hanya saat sukses.

## 4. Rencana Tes Properti & UI Sentuh

- **Monte Carlo (`test_cargo_grid.gd`)**: `2.000` operasi acak ber-*seed* tetap (`add_item`, `place`, `move`, `split_stack`, `merge_stacks`, `discard`, `compact`, `expand`) sambil memverifikasi invarian tiap langkah (tanpa tumpang tindih, dalam batas grid, `1 <= qty <= stack_max`, konservasi total barang saat `move`/`compact`, round-trip `to_dict`/`from_dict`).
- **UI Sentuh (`CargoPanel` & `CraftingPanel`)**: Grid sel `20×20` unit dasar, tap-pick -> tap-place dengan pratinjau sel hijau/merah, tombol **Putar** dan **Rapikan**, tab/filter stasiun, kuantitas massal `1..99`, serta dukungan `Settings.cargo_anywhere` (default `true`).
- **Risiko**: Lingkungan Linux container tidak menyediakan biner Godot 4.8 lokal (`GODOT_LOCAL=unavailable`), sehingga verifikasi lokal dijalankan lewat `tools/validate_data.py`, `tools/check_registry.py`, `tools/lint_gd.py`, dan `tools/verify.sh --no-godot`, sedangkan eksekusi `tests/test_runner.tscn` berjalan penuh di CI GitHub Actions.
