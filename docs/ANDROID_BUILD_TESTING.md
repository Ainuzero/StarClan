# ANDROID BUILD & TESTING — StarClan

> **Prosedur WAJIB setiap fase.** Tidak ada fase dianggap selesai tanpa BUILD → INSTALL → LAUNCH → MONITORING.

---

## 1. Ringkasan Audit Kemampuan (hasil 26 Des 2026)

| Komponen | Status | Bukti |
|----------|--------|-------|
| `export_presets.cfg` preset "Android" | **SUDAH BERFUNGSI** | arm64-v8a only, `package/unique_name=com.starclan.game`, `package/name=StarClan`, `export_path=build/android/starclan-debug.apk` |
| GitHub Actions `.github/workflows/ci.yml` | **SUDAH BERFUNGSI** | job `verify` (Godot 4.8 headless + tes) → job `android-debug` (export APK). Trigger `push`, `pull_request`, `workflow_dispatch` |
| OpenJDK | **SUDAH BERFUNGSI** | `openjdk version "21.0.13.1"` via `android_sdk_install` |
| D8 / aapt2 / apksigner | **SUDAH BERFUNGSI** | `android_sdk_install` (aarch64, bukan x86 dari Google build-tools) |
| `android.jar` API 35 | **SUDAH BERFUNGSI** | `$HOME/android-sdk/platforms/android-35/android.jar` (25 MB) |
| Godot 4.8 **lokal** | **GAGAL** | binary `linux.arm64` butuh `/lib/ld-linux-aarch64.so.1`; tidak ada di Termux-derived userspace → `Exec format error` / `required file not found`. Binary `linux.x86_64` → `Exec format error` (perangkat arm64) |
| Godot 4.8 via **CI** | **SUDAH BERFUNGSI** | `tools/ci/install_godot.sh` unduh `Godot_v4.8-stable_linux.x86_64` + export templates |
| Android SDK penuh (`sdkmanager`, platform-tools) | **BELUM ADA** | `sdkmanager` & `adb` tidak ada di app UID; hanya `aapt2`/`d8`/`apksigner` dari `android_sdk_install` |
| ADB (koneksi device dari app UID) | **BELUM ADA** | `adb devices` → `command not found` |
| Shizuku (privileged shell) | **SUDAH BERFUNGSI** | UID terverifikasi; dipakai untuk `pm install`, `monkey`, `logcat` |
| Install APK | **SUDAH BERFUNGSI** (via Shizuku `pm install`) | bukan via ADB |
| Launch aplikasi | **SUDAH BERFUNGSI** (via Shizuku `monkey`) | |
| Ambil log | **SUDAH BERFUNGSI** (`read_logcat` tool + `logcat -d`) | device-wide, karena Shizuku |
| Monitoring real-time | **SUDAH BERFUNGSI** (via `read_logcat` / `logcat` streaming) | |

**Kesimpulan audit:** build APK **harus lewat GitHub Actions** (CI-only). Install/launch/log **berjalan lewat Shizuku**.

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
gh run watch <run-id> -R Ainuzero/StarClan --exit-status
gh run view <run-id> -R Ainuzero/StarClan --log
```

CI melakukan: `godot --headless --path . --import` lalu
`godot --headless --path . --export-debug "Android" build/android/starclan-debug.apk`.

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
`star-clan-phase-03-debug-apk`.

> **Jangan** commit APK ke Git (`.gitignore` sudah mengabaikan `build/`, `*.apk`).

---

## 3. Install APK

```bash
# Unduh artifact CI ke workspace
gh run download <run-id> -R Ainuzero/StarClan -n star-clan-phase-03-debug-apk -D build/android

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
