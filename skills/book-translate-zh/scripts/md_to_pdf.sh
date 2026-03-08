#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "Usage: $0 <input-md> <output-pdf>" >&2
  exit 1
fi

INPUT="$1"
OUTPUT="$2"
SKILL_DIR="/home/austin/.openclaw/workspace/skills/md2pdf-weasyprint"

mkdir -p "$(dirname "$OUTPUT")"
python3 "$SKILL_DIR/scripts/convert-weasyprint.py" "$INPUT" "$OUTPUT"
echo "Wrote PDF: $OUTPUT"
