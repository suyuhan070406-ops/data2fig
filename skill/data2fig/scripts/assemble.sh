#!/bin/sh
# Joins a data2fig script from its parts, checks it is pure ASCII, and can run it once.
#
#   sh assemble.sh OUT.R HEADER.R FIGURE.R        header + the kit + Section 5
#   sh assemble.sh OUT.R TEMPLATE.R               a template holding header and Section 5,
#                                                 split at its "##  5. The figure" banner
#   add  --run [DATA_FILE]  to run OUT.R with Rscript in an empty temporary folder
#   (DATA_FILE is copied there first); the check table, the PDF audit and the folder
#   with the figure files are printed.
#   sh assemble.sh --verify SCRIPT.R             check a finished or edited script: its kit
#                                                 must be references/kit.R unchanged, and no
#                                                 other part may redefine a kit rule or check
#
# The kit is copied byte for byte from references/kit.R, so it is never retyped.
set -e
skill=$(cd "$(dirname "$0")/.." && pwd)
kit="$skill/references/kit.R"

# The checks live in the kit, so a script whose kit was edited, or whose settings or
# Section 5 redefine a kit function or rule (say NATURE$min_pt), could pass while
# breaking a rule. The check itself is in data2fig.R (verify), so it works on Windows too.
verify() { Rscript "$skill/scripts/data2fig.R" verify "$1"; }

if [ "${1:-}" = "--verify" ]; then
  [ $# -ge 2 ] || { sed -n '2,13p' "$0"; exit 2; }
  verify "$2"; exit $?
fi
[ $# -ge 2 ] || { sed -n '2,13p' "$0"; exit 2; }
out=$1; shift
part=$(mktemp -d)
if [ $# -ge 2 ] && [ "$2" != "--run" ]; then
  head_f=$1; body_f=$2; shift 2
else
  t=$1; shift
  n=$(grep -n '^##  5\. ' "$t" | head -1 | cut -d: -f1)
  [ -n "$n" ] || { echo "No '##  5. The figure' banner in $t: give HEADER.R and FIGURE.R instead."; exit 1; }
  # the "## ====" rule just above the banner belongs to Section 5
  if sed -n "$((n - 1))p" "$t" | grep -q '^## ====='; then n=$((n - 1)); fi
  head -n $((n - 1)) "$t" > "$part/header.R"; tail -n +"$n" "$t" > "$part/body.R"
  head_f="$part/header.R"; body_f="$part/body.R"
fi
cat "$head_f" "$kit" "$body_f" | tr -d '\r' > "$out"   # Windows line endings in any part are dropped
rm -rf "$part"
# R source must be pure ASCII (non-ASCII text is written as \u escapes)
bad=$(LC_ALL=C grep -n "[^	 -~$(printf '\r')]" "$out" | head -5 || true)
if [ -n "$bad" ]; then echo "Not ASCII (write these characters as \\u escapes):"; echo "$bad"; exit 1; fi
echo "Assembled $out ($(wc -l < "$out" | tr -d ' ') lines, ASCII)."
verify "$out" || exit 1
if [ "${1:-}" = "--run" ]; then
  run=$(mktemp -d)
  [ -n "${2:-}" ] && cp "$2" "$run/"
  cp "$out" "$run/figure.R"
  ( cd "$run" && Rscript --vanilla figure.R ) || { echo "The script stopped: read the reason above, fix it and run again."; exit 1; }
  echo "Figure files: $run/nature_figures"
fi
