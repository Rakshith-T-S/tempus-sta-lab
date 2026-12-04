#!/usr/bin/env python3
"""CC0 1.0. Print the first slack value found in the two teaching-path reports
of every case under reports/. Tolerant to Tempus report formatting differences;
always confirm numbers by opening the actual .rpt file."""
from pathlib import Path
import re
R = Path(__file__).resolve().parent.parent / "reports"
pat = re.compile(r"slack[^\n]*?(-?\d+\.\d+)", re.I)
def slack(f):
    if not f.exists(): return "missing"
    m = pat.search(f.read_text(errors="replace"))
    return m.group(1) if m else "n/a"
rows = sorted(d for d in R.iterdir() if d.is_dir()) if R.exists() else []
if not rows:
    print("No reports yet. Run ./run_lab.sh first."); raise SystemExit
print(f"{'case':38s} {'setup(long)':>12s} {'hold(short)':>12s}")
for d in rows:
    print(f"{d.name:38s} {slack(d/'setup_long_path.rpt'):>12s} {slack(d/'hold_short_path.rpt'):>12s}")
print("\nNegative = violation. Setup matters at 'slow', hold at 'fast'.")
