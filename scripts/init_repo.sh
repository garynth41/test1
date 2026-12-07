#!/usr/bin/env bash
set -euo pipefail
BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TPL_UNIT="$BASE_DIR/_templates/course-template/module-or-week"
COURSES="$BASE_DIR/courses"
CONF="$BASE_DIR/setup.conf"

if [ ! -f "$CONF" ]; then echo "Missing setup.conf"; exit 1; fi

# Read title (first non-empty, non-comment line)
REPO_TITLE=$(grep -vE "^(#|\s*$)" "$CONF" | head -n 1)
sed -i.bak "s|^# Work & Training Hub|# $REPO_TITLE|" "$BASE_DIR/README.md" && rm -f "$BASE_DIR/README.md.bak"

# Remove starter course
rm -rf "$COURSES/course-01-starter"

# Process course definitions
grep -vE "^(#|\s*$)" "$CONF" | tail -n +2 | while IFS="|" read -r raw_num raw_title raw_unit raw_count raw_assign; do
  num=$(echo "$raw_num" | xargs)
  title=$(echo "$raw_title" | xargs)
  unit=$(echo "$raw_unit" | xargs)
  count=$(echo "$raw_count" | xargs)
  assign_count=$(echo "$raw_assign" | xargs)
  slug=$(echo "$title" | tr "[:upper:]" "[:lower:]" | sed -E "s/[^a-z0-9]+/-/g; s/^-|-$//g")
  c_dir="$COURSES/course-$num-$slug"
  mkdir -p "$c_dir"
  printf "# Course %s: %s\n\n* **Status:** In Progress\n\n| Unit | Notes | Assignments | Coding & Labs | Project / SQL |\n| :--- | :--- | :--- | :--- | :--- |\n" "$num" "$title" > "$c_dir/README.md"
  for i in $(seq 1 "$count"); do
    u=$(printf "%02d" "$i")
    u_dir="$c_dir/$unit-$u"
    cp -R "$TPL_UNIT" "$u_dir"
    sed -i.bak "s|^# \[Week / Module XX\]: \[Topic Title\]|# ${unit^} $u: $title|" "$u_dir/notes.md" && rm -f "$u_dir/notes.md.bak"
    for a in $(seq 1 "$assign_count"); do
      a_pad=$(printf "%02d" "$a")
      printf "# Assignment %s (%s %s)\n\n## Requirements\n* [Task details]\n\n## Solution & Verification\n* [Notes]\n" "$a_pad" "${unit^}" "$u" > "$u_dir/assignments/assignment-$a_pad.md"
    done
    printf "| `%s` | [notes.md](./%s-%s/notes.md) | [assignments](./%s-%s/assignments/) | [coding](./%s-%s/coding/) / [labs](./%s-%s/labs/) | [project](./%s-%s/project/) / [sql](./%s-%s/sql/) |\n" "$u" "$unit" "$u" "$unit" "$u" "$unit" "$u" "$unit" "$u" "$unit" "$u" "$unit" "$u" >> "$c_dir/README.md"
  done
  echo "Built course-$num-$slug ($count ${unit}s, $assign_count assignments each)"
done
echo "Done! Workspace initialized for: $REPO_TITLE"
