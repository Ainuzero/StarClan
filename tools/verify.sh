#!/usr/bin/env bash
# Kontrak 00 Bagian G:
#   urutan: 1 validate_data 2 check_registry 3 lint_gd 4 check_licenses 5 Godot (--import lalu test_runner)
#   -log di build/godot_import.log & build/godot_test.log
#   gagal bila log memuat "SCRIPT ERROR", "Parse Error", atau baris diawali "ERROR:".
#   GODOT_REQUIRED=1 -> tanpa binary godot = gagal.
#   Argumen --no-godot untuk melewatkan langkah 5. Exit code = 0 hanya jika semua langkah lolos.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

NO_GODOT=0
for arg in "$@"; do
  if [ "$arg" = "--no-godot" ]; then
    NO_GODOT=1
  fi
done

mkdir -p build

FAIL=0

run_step() {
  # $1 = nama langkah, sisa arg = perintah
  local name="$1"
  shift
  echo "== [step] $name =="
  if "$@"; then
    echo "== [step] $name => OK =="
  else
    echo "== [step] $name => GAGAL =="
    FAIL=1
  fi
}

echo "== StarClan verify.sh =="
echo "python3: $(python3 --version 2>&1)"
echo "godot: $(command -v godot 2>/dev/null || echo 'unavailable')"
echo

# 1. validate_data.py
run_step "validate_data" python3 tools/validate_data.py

# 2. check_registry.py
run_step "check_registry" python3 tools/check_registry.py

# 3. lint_gd.py
run_step "lint_gd" python3 tools/lint_gd.py

# 4. check_licenses.py
run_step "check_licenses" python3 tools/check_licenses.py

# 4b. audit_palette.py (Fase 02)
if [ -f tools/audit_palette.py ]; then
  run_step "audit_palette" python3 tools/audit_palette.py
fi

# 4c. python unit tests (Fase 02)
if [ -d tools/tests_py ]; then
  run_step "python_tests" python3 -m unittest discover -s tools/tests_py -v
fi

# 5. Godot (opsional / wajib sesuai GODOT_REQUIRED)
if [ "$NO_GODOT" -eq 1 ]; then
  echo "== [step] Godot => DILEWATI (--no-godot) =="
elif ! command -v godot >/dev/null 2>&1; then
  if [ "${GODOT_REQUIRED:-0}" = "1" ]; then
    echo "== [step] Godot => GAGAL (GODOT_REQUIRED=1 tapi godot tak ada) =="
    FAIL=1
  else
    echo "== [step] Godot => DILEWATI (GODOT_LOCAL=unavailable, lanjut CI-only) =="
  fi
else
  echo "== [step] godot --import =="
  if timeout 300 godot --headless --path . --import > build/godot_import.log 2>&1; then
    if grep -qE 'SCRIPT ERROR|Parse Error|^ERROR:' build/godot_import.log; then
      echo "== [step] godot --import => GAGAL (log mengandung error) =="
      cat build/godot_import.log
      FAIL=1
    else
      echo "== [step] godot --import => OK =="
    fi
  else
    echo "== [step] godot --import => GAGAL (exit non-zero / timeout) =="
    cat build/godot_import.log
    FAIL=1
  fi

  echo "== [step] godot --headless test_runner =="
  if timeout 120 godot --headless --path . res://tests/test_runner.tscn > build/godot_test.log 2>&1; then
    if grep -qE 'SCRIPT ERROR|Parse Error|^ERROR:' build/godot_test.log; then
      echo "== [step] godot test_runner => GAGAL (log mengandung error) =="
      cat build/godot_test.log
      FAIL=1
    else
      echo "== [step] godot test_runner => OK =="
    fi
  else
    echo "== [step] godot test_runner => GAGAL (exit non-zero / timeout) =="
    cat build/godot_test.log
    FAIL=1
  fi
fi

echo
if [ "$FAIL" -eq 0 ]; then
  echo "== VERIFY: SEMUA LANGKAH LOLOS =="
  exit 0
else
  echo "== VERIFY: ADA LANGKAH YANG GAGAL =="
  exit 1
fi
