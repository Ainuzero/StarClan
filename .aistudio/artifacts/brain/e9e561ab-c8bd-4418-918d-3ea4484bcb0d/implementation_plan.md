# Implementation Plan - Sinkronisasi Penuh StarClan hingga Fase 08B ke GitHub

Rencana ini memastikan seluruh kode, aset, skrip logika, panel UI, sistem narasi, dan konfigurasi build hingga Fase 08B disortir, diverifikasi, dan disinkronkan ke branch `main` pada repositori GitHub `Ainuzero/StarClan`.

## 1. Audit & Sortir Berkas Proyek
- Meninjau seluruh direktori (`src/`, `data/`, `scenes/`, `tests/`, `tools/`, `docs/`) untuk memastikan kelengkapan struktur Godot 4.8 dan aset pixel art.
- Memastikan tidak ada berkas temporer atau sampah yang tidak perlu ikut di-commit.

## 2. Verifikasi Lokal
- Menjalankan skrip validasi data dan linter GDScript: `bash tools/verify.sh --no-godot`.
- Menjalankan `compile_applet` untuk memastikan kompatibilitas build sistem.

## 3. Sinkronisasi & Push ke Branch Utama GitHub
- Mengonfigurasi remote Git dengan kredensial token GitHub pengguna (`Ainuzero/StarClan`).
- Melakukan staging, commit dengan pesan deskriptif, dan push ke branch `main`.
- Memastikan workflow GitHub Actions untuk build APK debug terpicu dengan sukses.
