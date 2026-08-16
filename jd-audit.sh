#!/bin/bash
# JD/PARA structure audit for 01-Waddaya. Run manually any time, or via the monthly-jd-audit scheduled task.
# Flags problems; never auto-fixes (renumbering/archiving is a judgment call, not a script's to make).

set -u
ROOT="$HOME/Desktop/01-Waddaya"
INDEX="$ROOT/00-INDEX.md"
cd "$ROOT" || exit 1

BUCKETS=("10-19 Projects" "20-39 Areas" "40-59 Resources" "60-99 Archive")

echo "=== 1. Index vs disk reconciliation ==="
# Index rows: | ID | Bucket | Name | Notes |  -> field 2=ID, 3=Bucket, 4=Name
INDEX_ENTRIES=$(grep -E '^\| [0-9]{2} \|' "$INDEX" | awk -F'|' '{gsub(/^ +| +$/,"",$2); gsub(/^ +| +$/,"",$4); print $2"|"$4}' | sort)

echo "-- On disk but no matching index row (by number+name): --"
find "${BUCKETS[@]}" -mindepth 1 -maxdepth 1 -type d -print0 | while IFS= read -r -d '' d; do
  base=$(basename "$d")
  num=$(echo "$base" | grep -oE '^[0-9]{2}')
  name=$(echo "$base" | sed -E 's/^[0-9]{2} //')
  if ! printf '%s\n' "$INDEX_ENTRIES" | grep -qxF "${num}|${name}"; then
    echo "  MISSING FROM INDEX or name mismatch: '$base'"
  fi
done

echo "-- In index but not found on disk: --"
printf '%s\n' "$INDEX_ENTRIES" | while IFS='|' read -r num name; do
  [ -z "$num" ] && continue
  if ! find "${BUCKETS[@]}" -mindepth 1 -maxdepth 1 -type d -name "${num} ${name}" | grep -q .; then
    echo "  IN INDEX BUT MISSING ON DISK: $num $name"
  fi
done

echo
echo "=== 2. Depth-cap violations (Bucket/NN Name/plain-subfolder is the legal max) ==="
echo "Known-accepted exceptions (vision/, code-repo-like dirs, RISEPLANE, Marketing/Campaigns, waddaya-itsm-local) are suppressed."
find "${BUCKETS[@]}" -mindepth 4 -type d \
  -not -path "*/27 Vision-and-Strategy/vision/*" \
  -not -path "*/RISEPLANE/*" \
  -not -path "*/Marketing/Campaigns/*" \
  -not -path "*waddaya-itsm-local*" \
  -not -path "*/.git/*" -not -path "*node_modules*" \
  | while read -r d; do
      # skip if any ancestor contains a .git dir (it's a code repo, exempted)
      if find "$d" -maxdepth 0 -exec sh -c 'p="$1"; while [ "$p" != "." ]; do [ -d "$p/.git" ] && exit 0; p=$(dirname "$p"); done; exit 1' _ {} \; 2>/dev/null; then
        continue
      fi
      echo "  NEW VIOLATION: $d"
    done

echo
echo "=== 3. Duplicate JD numbers (should never happen) ==="
find "${BUCKETS[@]}" -mindepth 1 -maxdepth 1 -type d | sed -E 's#.*/([0-9]{2}) .*#\1#' | sort | uniq -d | while read -r n; do
  echo "  DUPLICATE NUMBER: $n"
done

echo
echo "=== 4. Tag hygiene reminder (manual check — tag CLI can't report last-searched date) ==="
echo "Current tags in use (recursive, this tree only — see TAGS.md for the full glossary incl. 07-WorkStation):"
for b in "${BUCKETS[@]}"; do
  tag --list --no-name -R -e "$b" 2>/dev/null
done | tr ',' '\n' | sed 's/^ *//' | grep -v '^$' | sort | uniq -c | sort -rn

echo
echo "=== Audit complete ==="
