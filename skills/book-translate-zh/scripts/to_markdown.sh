#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "Usage: $0 <input-file> <output-md>" >&2
  exit 1
fi

INPUT="$1"
OUTPUT="$2"

mkdir -p "$(dirname "$OUTPUT")"
uvx markitdown "$INPUT" -o "$OUTPUT"
echo "Wrote Markdown: $OUTPUT"
