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
# breaking a rule. verify() refuses such a script.
verify() {
  f=$1; k=$(wc -l < "$kit" | tr -d ' ')
  st=$(tr -d '\r' < "$f" | grep -n '^##  Nature figure kit for R' | head -1 | cut -d: -f1)
  [ -n "$st" ] || { echo "KIT CHECK FAIL: $f has no data2fig kit."; return 1; }
  st=$((st - 1))
  if ! tr -d '\r' < "$f" | tail -n +"$st" | head -n "$k" | cmp -s - "$kit"; then
    echo "KIT CHECK FAIL: the kit inside $f differs from references/kit.R. Rebuild the script"
    echo "with assemble.sh and change only the settings header or Section 5."
    return 1
  fi
  # every kit function and rule; fmt_p only formats P values, so a figure may define its own
  names=$( { grep -o -E '^[A-Za-z_.][A-Za-z0-9_.]* *<- *function' "$kit" | sed 's/ *<-.*//'
             grep -o -E '^(NATURE|DOC|NATURE_FONT_RE|FONT|nature_pal|nature_series|MINUS|cvd_matrix|UNITLESS|KIT_VERSION) *<-' "$kit" | sed 's/ *<-.*//'
           } | grep -v -x -E 'fmt_p' | sort -u | sed 's/\./\\./g' | paste -sd'|' -)
  pat='^[0-9]+: [[:space:]]*('"$names"')[[:space:]]*(<<?-|=[^=]|(\$|\[)[^#]*<<?-)'
  bad=$(tr -d '\r' < "$f" | awk -v a="$st" -v b=$((st + k)) '(NR < a || NR >= b) { print "line " NR ": " $0 }' |
        sed 's/^line //' | grep -E "$pat" | sed 's/^/line /' | head -5 || true)
  if [ -n "$bad" ]; then
    echo "KIT CHECK FAIL: these lines redefine a kit function or rule (the checks would no longer hold):"
    echo "$bad"; return 1
  fi
  echo "Kit check: PASS (kit unchanged; no kit function or rule redefined)."
}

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
