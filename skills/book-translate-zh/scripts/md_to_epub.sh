#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "Usage: $0 <input-md> <output-epub> [title] [author]" >&2
  exit 1
fi

INPUT="$1"
OUTPUT="$2"
TITLE="${3:-}"
AUTHOR="${4:-}"

mkdir -p "$(dirname "$OUTPUT")"

CMD=(pandoc "$INPUT" -o "$OUTPUT" --from gfm)
if [ -n "$TITLE" ]; then
  CMD+=(--metadata "title=$TITLE")
fi
if [ -n "$AUTHOR" ]; then
  CMD+=(--metadata "author=$AUTHOR")
fi

"${CMD[@]}"
echo "Wrote EPUB: $OUTPUT"
