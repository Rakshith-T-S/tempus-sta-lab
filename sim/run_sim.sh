#!/usr/bin/env bash
# CC0 1.0. Optional functional check with Icarus Verilog (if installed).
set -euo pipefail
cd "$(dirname "$0")/.."
command -v iverilog >/dev/null || { echo "iverilog not installed; skipping"; exit 0; }
for v in baseline setup_fixed hold_fixed both_fixed; do
  iverilog -g2012 -s tb -o /tmp/sta_${v}.vvp sim/cell_models.v netlist/${v}.v sim/tb.v
  printf '%-12s ' "$v"; vvp -n /tmp/sta_${v}.vvp | grep -E 'PASS|FAIL'
done
