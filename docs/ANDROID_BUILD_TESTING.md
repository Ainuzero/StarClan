# ANDROID BUILD & TESTING — StarClan

> **Prosedur WAJIB setiap fase.** Tidak ada fase dianggap selesai tanpa BUILD → INSTALL → LAUNCH → MONITORING.

---

## 1. Status Build Saat Ini (28 Des 2026)

| Komponen | Status | Bukti |
|----------|--------|-------|
| Android export preset | **Dikonfigurasi** | arm64-v8a, package `com.starclan.game`, app `StarClan`, debug signing |
| GitHub Actions `.github/workflows/ci.yml` | **LULUS** | Run `52266034579`; verifikasi dan export APK sukses |
| Godot 4.8 + export templates | **Disiapkan oleh workflow** | Unduhan resmi dengan SHA-256 yang diverifikasi |
| Java dan Android SDK | **Disiapkan oleh workflow** | Temurin 17; platform 36, build-tools 36.1.0, NDK 29 |
| Verifikasi lokal | **LULUS** | `GODOT_REQUIRED=1 PATH=/tmp:$PATH bash tools/verify.sh`; 55 tes, 3.115 assert, 0 gagal |
| APK artifact | **Siap diuji** | `star-clan-phase-09-debug-apk`; 27 MB; sudah diunduh ke `build/android/starclan-debug.apk` |
| Integritas APK | **LULUS** | ZIP valid; SHA-256 `349385d607a4a522a4ed73008a0536ffd00c7bf62fdf2afc423b9b8201c5a038` |
| Install, launch, dan monitoring perangkat | **Belum dilakukan** | Menunggu pengujian pada perangkat pengguna |

**Kesimpulan:** APK debug arm64 berhasil dibangun melalui GitHub Actions. Install/launch/monitoring tetap menunggu uji pada perangkat pengguna.

---

## 2. Build APK

### 2.1 Prosedur (WAJIB)

```bash
# 1. Verifikasi otomatis (lokal) — wajib exit 0
bash tools/verify.sh

# 2. Push ke GitHub -> CI otomatis jalan
git push origin main

# 3. (opsional) trigger manual
gh workflow run ci.yml -R Ainuzero/StarClan --ref main

# 4. Pantau
gh run list -R Ainuzero/StarClan --workflow ci.yml
gh run watch <run-id> -R Ainuzero/StarClan --exit-status
gh run view <run-id> -R Ainuzero/StarClan --log
```

Workflow menjalankan `bash tools/verify.sh` dengan Godot diwajibkan, lalu mengimpor proyek dan mengekspor `build/android/starclan-debug.apk`. Job APK hanya berjalan setelah verifikasi hijau.

### 2.2 Aturan APK

| Aturan | Nilai |
|--------|-------|
| Jenis | Android **Debug** APK (tanpa release keystore) |
| Arsitektur | `arm64-v8a` saja |
| Package | `com.starclan.game` |
| Nama aplikasi | `StarClan` |
| Output | `build/android/starclan-debug.apk` |
| Signing | debug keystore (`androiddebugkey` / `android` / pkcs12), dibuat otomatis di CI |

### 2.3 Identitas fase pada artifact

Nama artifact CI **wajib** memuat identitas fase, contoh:
`star-clan-phase-09-debug-apk`.

> **Jangan** commit APK ke Git (`.gitignore` sudah mengabaikan `build/`, `*.apk`).

---

## 3. Install APK

```bash
# Unduh artifact CI ke workspace
gh run download <run-id> -R Ainuzero/StarClan -n star-clan-phase-09-debug-apk -D build/android

# Cek perangkat & paket
pm list packages | grep com.starclan.game

# Install (Shizuku/privileged). -r = reinstall, -d = allow downgrade
pm install -r -d build/android/starclan-debug.apk

# Verifikasi versi & paket
dumpsys package com.starclan.game | grep -E "versionName|versionCode|firstInstallTime|lastUpdateTime"
```

**Aturan:**
- **Jangan** `pm clear`, uninstall, atau menghapus data aplikasi tanpa izin pengguna.
- `pm install -r` mempertahankan data savegame.
- Jika `pm install` gagal, tampilkan error aslinya (tidak boleh diklaim sukses).

---

## 4. Launch Game

```bash
# Pastikan paket terpasang & activity ter-resolve
pm list packages | grep com.starclan.game
cmd package resolve-activity --brief com.starclan.game

# Launch
monkey -p com.starclan.game -c android.intent.category.LAUNCHER 1

# Tunggu proses muncul
sleep 5
ps -A | grep com.starclan.game
```

**Pemeriksaan setelah launch:**
1. Proses `com.starclan.game` masih hidup → tidak force close.
2. Logcat tidak memuat `FATAL EXCEPTION`, `AndroidRuntime`, `SCRIPT ERROR`, `Parse Error`.
3. Tidak ada error resource (`res://` not found).
4. Orientasi: landscape (`window/handheld/orientation=4`).

```bash
# Cek crash
logcat -d -b crash | tail -50
logcat -d | grep -iE "FATAL|AndroidRuntime|SCRIPT ERROR" | tail -30
```

---

## 5. Monitoring Tes Manual

Saat pengguna playing, **jangan** menutup game, jangan rebuild, jangan ubah kode kecuali diminta.

```bash
# Real-time (AndroidHarness: pakai tool read_logcat dengan package_name=com.starclan.game)
logcat | grep --line-buffered -iE "com.starclan.game|SCRIPT ERROR|FATAL|AndroidRuntime"
```

**Yang dipantau:**
- Crash / force close → `FATAL EXCEPTION`, `AndroidRuntime`
- Error GDScript → `SCRIPT ERROR`, `Parse Error`, `ERROR:`
- Resource hilang → `res://` not found, `Cannot load`
- Masalah input → `TouchGestureClassifier` / `Ryu` / `ActionButton` warning
- Performa → `FPS:` dari scene Uji Visual, GC spike, `Stalled`

**Pisahkan fakta vs dugaan.** Catat: waktu (timestamp), jenis error, potongan log, konteks kejadian.

**Monitoring real-time TIDAK tersedia?** Ambil log setelah sesi selesai:
```bash
logcat -d -v time | tail -500 > build/logcat_after_test.log
```

**Mengakhiri sesi:** minta laporan dari pengguna
(apa yangWORKS, apa yang rusak, kecepatan jalan, ukuran tombol, rasa kamera).

---

## 6. Troubleshooting

| Gejala | Penyebab | Solusi |
|--------|---------|--------|
| CI `verify` gagal: `Failed to load script ... Parse error` | Merge conflict marker `<<<<<<< HEAD` ter-commit | `grep -rn "^<<<<<<<" --include="*.gd" .` lalu perbaiki manual |
| CI `verify` gagal: `Cannot open file ... .godot` | `godot --import` belum jalan | pastikan step `Import project resources` di workflow |
| `Exec format error` saat jalankan godot | Binary x86_64 di perangkat arm64 | unduh `Godot_v4.8-stable_linux.arm64.zip` |
| `required file not found` saat jalankan godot arm64 | `/lib/ld-linux-aarch64.so.1` tidak ada | **tidak bisa** di Termux → pakai CI |
| `pm install` `INSTALL_FAILED_*` | signature/versi beda | gunakan `-r -d`; uninstall versi lama **hanya dengan izin** |
| `adb: command not found` | platform-tools tidak ada di app UID | pakai Shizuku `pm`/`monkey`/`logcat` |
| Game launch lalu langsung close | crash saat boot | `logcat -d -b crash`, perbaiki, rebuild, reinstall |
| APK tidak ada di artifact | job `android-debug` gagal (butuh job `verify` hijau) | perbaiki `verify` dulu |

---

## 7. Checklist Tiap Fase

- [ ] 1. Implementasi fase
- [ ] 2. `bash tools/verify.sh` exit 0
- [ ] 3. Build APK (CI) → artifact `star-clan-phase-NN-debug-apk`
- [ ] 4. Install APK (`pm install -r`) → verifikasi versi & paket
- [ ] 5. Launch game → proses hidup, tidak crash
- [ ] 6. Monitoring selama tes manual pengguna
- [ ] 7. Kumpulkan feedback + log
- [ ] 8. Perbaiki bug
- [ ] 9. Verify → build → install → tes ulang
- [ ] 10. Laporan akhir fase (bukti command + exit code, lokasi & ukuran APK, status install, status launch, status monitoring, file diubah, kendala)
- [ ] **Berhenti & tunggu persetujuan pengguna sebelum fase berikutnya**

---

## 8. Referensi

- `tools/verify.sh` — verifikasi otomatis (validate_data, check_registry, lint_gd, check_licenses, audit_palette, python_tests, Godot headless)
- `tools/ci/install_godot.sh` — unduh Godot 4.8 + export templates
- `tools/ci/setup_android.sh` — SDK, debug keystore, editor settings
- `.github/workflows/ci.yml` — pipeline CI
- `docs/PROGRESS.md` — progres per fase
