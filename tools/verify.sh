#!/usr/bin/env bash
set -euo pipefail

NO_GODOT=0
for arg in "$@"; do
  if [ "$arg" = "--no-godot" ]; then
    NO_GODOT=1
  fi
done

python3 tools/validate_data.py
python3 tools/check_registry.py
python3 tools/lint_gd.py
python3 tools/check_licenses.py

if [ "$NO_GODOT" -eq 1 ]; then
  echo "verify.sh: skipped Godot (--no-godot)."
  exit 0
fi

if command -v godot >/dev/null 2>&1; then
  mkdir -p build
  if ! timeout 120 godot --headless --path . --import > build/godot_import.log 2>&1; then
    cat build/godot_import.log
    exit 1
  fi
  if ! timeout 120 godot --headless --path . res://tests/test_runner.tscn > build/godot_test.log 2>&1; then
    cat build/godot_test.log
    exit 1
  fi
  if grep -qE "(SCRIPT ERROR|Parse Error|^ERROR:)" build/godot_import.log build/godot_test.log; then
    echo "Godot log contained errors!"
    cat build/godot_import.log
    cat build/godot_test.log
    exit 1
  fi
  echo "verify.sh: Godot tests passed."
else
  if [ "${GODOT_REQUIRED:-0}" = "1" ]; then
    echo "ERROR: GODOT_REQUIRED=1 but godot binary not found"
    exit 1
  fi
  echo "verify.sh: godot binary not found locally; Python checks passed (CI runs Godot tests)."
fi
