#!/bin/sh
# Re-renders every example into gallery/<name>.png and .pdf (run from the repository root after build.sh).
cd "$(dirname "$0")/.."
T=$(mktemp -d)
for f in examples/*.R; do
  b=$(basename "$f" .R); [ "$b" = "showcase_demo" ] && continue
  n=$(echo "$b" | sed 's/_r_or_sql$//; s/^data_//; s/^bio_//; s/^logic_//; s/^math_//')
  mkdir -p "$T/$n" && cp "$f" "$T/$n/s.R"
  ( cd "$T/$n" && Rscript --vanilla s.R > run.log 2>&1 )
  png=$(ls "$T/$n"/nature_figures/*.png 2>/dev/null | head -1)
  if [ -n "$png" ]; then cp "$png" "gallery/$n.png"; cp "${png%.png}.pdf" "gallery/$n.pdf"; echo "ok   $n"; else echo "FAIL $n (see $T/$n/run.log)"; fi
done
