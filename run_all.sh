#!/usr/bin/env bash
# CC0 1.0. Run all teaching cases, then summarize slacks.
set -uo pipefail
cd "$(dirname "$0")"
for v in baseline setup_fixed hold_fixed both_fixed; do
  for c in slow fast; do
    ./run_lab.sh "$v" "$c" || echo "!! case $v/$c failed (see its tempus.log)"
  done
done
./run_lab.sh baseline slow 2.20 || true
./run_lab.sh baseline fast 2.20 || true
python3 scripts/summarize.py
