#!/usr/bin/env bash
# CC0 1.0. Run one Tempus STA case.
# Usage: ./run_lab.sh <variant> <corner> [period_ns] [--interactive] [--no-spef]
#   variant: baseline | setup_fixed | hold_fixed | both_fixed
#   corner : slow | fast
# Override the tool command if your site needs it, e.g.:
#   TEMPUS_CMD="tempus -no_gui" ./run_lab.sh baseline slow
set -euo pipefail
cd "$(dirname "$0")"

usage() { sed -n '2,7p' "$0"; exit 1; }
[[ $# -ge 2 ]] || usage
VARIANT=$1; CORNER=$2; shift 2
PERIOD=1.50; INTERACTIVE=0; SKIP=0
for a in "$@"; do
  case "$a" in
    --interactive) INTERACTIVE=1 ;;
    --no-spef)     SKIP=1 ;;
    *[0-9]*)       PERIOD=$a ;;
    *) echo "Unknown option: $a"; usage ;;
  esac
done
case "$VARIANT" in baseline|setup_fixed|hold_fixed|both_fixed) ;; *) usage ;; esac
case "$CORNER"  in slow|fast) ;; *) usage ;; esac

TEMPUS_CMD=${TEMPUS_CMD:-"tempus -no_gui"}
TOOL=${TEMPUS_CMD%% *}
if ! command -v "$TOOL" >/dev/null 2>&1; then
  echo "ERROR: '$TOOL' not found in PATH. Source your college Cadence setup first"
  echo "       (ask the lab admin), then check with: which tempus"
  exit 2
fi

TAG="${VARIANT}_${CORNER}_T${PERIOD}"; [[ $SKIP == 1 ]] && TAG="${TAG}_nospef"
mkdir -p "reports/$TAG"
export LAB_VARIANT=$VARIANT LAB_CORNER=$CORNER LAB_PERIOD=$PERIOD \
       LAB_SKIP_SPEF=$SKIP LAB_TAG=$TAG LAB_EXIT=$((1-INTERACTIVE))

echo "== Running: $TAG  (log: reports/$TAG/tempus.log)"
# shellcheck disable=SC2086
$TEMPUS_CMD -files scripts/run_tempus.tcl 2>&1 | tee "reports/$TAG/tempus.log"
echo "== Done. Reports in reports/$TAG/"
ls -1 "reports/$TAG"
