#!/usr/bin/env bash
set -euo pipefail
BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TPL_COURSE="$BASE_DIR/_templates/course-template"
TPL_UNIT="$TPL_COURSE/module-or-week"
COURSES="$BASE_DIR/courses"
cmd="${1:-}"
if [ "$cmd" = "new-course" ]; then
  num=$(printf "%02d" "$2")
  slug="$3"; unit="$4"; count="$5"
  dest="$COURSES/course-$num-$slug"
  mkdir -p "$dest"
  cp "$TPL_COURSE/README.md" "$dest/README.md"
  for i in $(seq 1 "$count"); do
    u=$(printf "%02d" "$i")
    cp -R "$TPL_UNIT" "$dest/$unit-$u"
  done
  echo "Created course-$num-$slug with $count $unit(s)."
elif [ "$cmd" = "add-unit" ]; then
  folder="$2"; unit="$3"; u=$(printf "%02d" "$4")
  cp -R "$TPL_UNIT" "$COURSES/$folder/$unit-$u"
  echo "Added $unit-$u to $folder."
else
  echo "Usage:"
  echo "  ./scripts/scaffold.sh new-course <num> <slug> <week|module> <count>"
  echo "  ./scripts/scaffold.sh add-unit <course-folder> <week|module> <num>"
fi
