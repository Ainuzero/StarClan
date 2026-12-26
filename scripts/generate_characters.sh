#!/bin/bash
# Generate character sprites using tools/character_generator.py

set -euo pipefail

WORKSPACE="/storage/emulated/0/Android/data/com.androidharness.app/files/workspace/starclan"
PYTHON="python3"

# Arguments: --name, --race, --sex, [--gender], --skin-color, --profession, --faction, --role, --seed
while [[ $# -gt 0 ]]; do
  case "$1" in
    --name) NAME="$2"; shift 2;;
    --race) RACE="$2"; shift 2;;
    --sex) SEX="$2"; shift 2;;
    --gender) GENDER="$2"; shift 2;;
    --skin-color) SKINCOLOR="$2"; shift 2;;
    --profession) PROFESSION="$2"; shift 2;;
    --faction) FACTION="$2"; shift 2;;
    --role) ROLE="$2"; shift 2;;
    --seed) SEED="$2"; shift 2;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
  shift
done

echo "Generating character: $NAME ($RACE $SEX)"
$PYTHON "$ROOT/tools/character_generator.py" \
  --name "$NAME" \
  --race "$RACE" \
  --sex "$SEX" \
  --gender "$GENDER" \
  --skin-color "$SKINCOLOR" \
  --profession "$PROFESSION" \
  --faction "$FACTION" \
  --role "$ROLE" \
  --seed "$SEED" > /dev/null

echo "Done."
