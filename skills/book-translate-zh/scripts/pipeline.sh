#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
book-translate-zh pipeline

Usage:
  bash scripts/pipeline.sh prepare <input-file> [workdir]
  bash scripts/pipeline.sh split <source-md> [output-dir]
  bash scripts/pipeline.sh generate-prompt <workdir> [model]
  bash scripts/pipeline.sh render <zh-md> [title] [author]
  bash scripts/pipeline.sh all <input-file> [workdir] [title] [author]
  bash scripts/pipeline.sh batch <file-list> [output-dir]

Commands:
  prepare        Create a translation workspace and extract source Markdown.
  split          Split source.md into chapter files (ch_001.md, ch_002.md, ...).
  generate-prompt  Generate a detailed translation prompt for Claude/Codex.
  render         Render an existing Chinese Markdown file to PDF and EPUB.
  all            Run prepare, then if *_zh.md exists render PDF/EPUB too.
  batch          Process multiple books in batch mode.

Notes:
  - prepare does NOT auto-translate the whole book. It prepares:
      * source.md      extracted source markdown
      * book_zh.md    editable Chinese markdown target
      * chapters/     (optional) split chapter files
      * TRANSLATE_PROMPT.md helper prompt for chapter-by-chapter translation
  - render expects a completed Chinese Markdown file.
  - generate-prompt creates PROMPT.md ready for Codex/Claude Code.
EOF
}

require_bin() {
  command -v "$1" >/dev/null 2>&1 || { echo "Missing required command: $1" >&2; exit 1; }
}

script_dir="$(cd "$(dirname "$0")" && pwd)"
skill_dir="$(dirname "$script_dir")"

# ========== PREPARE ==========
prepare_cmd() {
  if [ "$#" -lt 1 ]; then usage; exit 1; fi
  local input="$1"
  local workdir="${2:-}"

  if [ ! -f "$input" ]; then
    echo "Input not found: $input" >&2
    exit 1
  fi

  local abs_input
  abs_input="$(python3 - <<PY "$input"
import os,sys
print(os.path.abspath(sys.argv[1]))
PY
)"

  local base ext stem src_dir
  base="$(basename "$abs_input")"
  stem="${base%.*}"
  ext="${base##*.}"
  src_dir="$(dirname "$abs_input")"

  if [ -z "$workdir" ]; then
    workdir="$src_dir/${stem}_book_translate"
  fi
  mkdir -p "$workdir"

  local source_md="$workdir/source.md"
  local zh_md="$workdir/book_zh.md"
  local chapters_dir="$workdir/chapters"
  local prompt_out="$workdir/TRANSLATE_PROMPT.md"
  local manifest="$workdir/manifest.env"

  case "${ext,,}" in
    md|markdown)
      cp -f "$abs_input" "$source_md"
      ;;
    epub|pdf|docx|html|txt|mobi)
      require_bin uvx
      bash "$script_dir/to_markdown.sh" "$abs_input" "$source_md"
      ;;
    *)
      echo "Unsupported input extension: .$ext" >&2
      echo "Tip: convert it to PDF, EPUB, or Markdown first." >&2
      exit 1
      ;;
  esac

  mkdir -p "$chapters_dir"

  if [ ! -f "$zh_md" ]; then
    cat > "$zh_md" <<EOF
# ${stem}

<!-- Translate the source book into Chinese here. Use source.md or chapters/ as input. -->

EOF
  fi

  cat > "$prompt_out" <<'EOF'
# Translation prompt

Use `source.md` as the source text.
Translate the book into Chinese chapter by chapter into `book_zh.md`.

Rules:
- Preserve heading hierarchy.
- Preserve code blocks, inline code, URLs, file paths, and commands.
- Preserve lists and tables.
- Keep blank lines between block elements.
- Prefer natural Chinese over literal translation.
- For key terms, optionally keep the English term on first mention.
- Finish one chapter before moving to the next.

When the Chinese Markdown is complete, render outputs with:

```bash
bash scripts/md_to_pdf.sh book_zh.md book_zh.pdf
bash scripts/md_to_epub.sh book_zh.md book_zh.epub "Book Title" "Author / Translator"
```
EOF

  cat > "$manifest" <<EOF
INPUT_FILE="$abs_input"
WORKDIR="$workdir"
SOURCE_MD="$source_md"
ZH_MD="$zh_md"
CHAPTERS_DIR="$chapters_dir"
PROMPT_FILE="$prompt_out"
EOF

  echo "Prepared workspace: $workdir"
  echo "- source markdown: $source_md"
  echo "- chinese markdown target: $zh_md"
  echo "- chapters dir: $chapters_dir (use 'split' command to populate)"
  echo "- helper prompt: $prompt_out"
  echo "- manifest: $manifest"
}

# ========== SPLIT ==========
split_cmd() {
  if [ "$#" -lt 1 ]; then usage; exit 1; fi
  local source_md="$1"
  local output_dir="${2:-chapters}"

  if [ ! -f "$source_md" ]; then
    echo "Source Markdown not found: $source_md" >&2
    exit 1
  fi

  local workdir
  workdir="$(dirname "$source_md")"
  if [ -n "$output_dir" ] && [ "$output_dir" != "chapters" ]; then
    if [[ "$output_dir" = /* ]]; then
      output_dir="$output_dir"
    else
      output_dir="$workdir/$output_dir"
    fi
  else
    output_dir="$workdir/chapters"
  fi

  mkdir -p "$output_dir"

  python3 - <<PY
import re
import os

source = "$source_md"
output_dir = "$output_dir"

with open(source, 'r', encoding='utf-8') as f:
    content = f.read()

# Split by ## headings (chapter-level) using a simpler approach
lines = content.split('\n')
chapters = []
current_heading = None
current_body = []

for line in lines:
    if re.match(r'^##\s+', line):
        if current_heading is not None:
            chapters.append((current_heading, '\n'.join(current_body)))
        current_heading = line
        current_body = []
    elif current_heading is not None:
        current_body.append(line)

# Add last chapter
if current_heading is not None:
    chapters.append((current_heading, '\n'.join(current_body)))

# If no ## chapters, try #
if not chapters:
    for line in lines:
        if re.match(r'^#\s+', line):
            if current_heading is not None:
                chapters.append((current_heading, '\n'.join(current_body)))
            current_heading = line
            current_body = []
        elif current_heading is not None:
            current_body.append(line)
    if current_heading is not None:
        chapters.append((current_heading, '\n'.join(current_body)))

print(f"Found {len(chapters)} chapters")

for i, (heading, body) in enumerate(chapters, 1):
    ch_num = f"{i:03d}"
    title_match = re.search(r'#+\s+(.+)', heading)
    short_title = title_match.group(1).strip() if title_match else f"Chapter_{ch_num}"
    safe_title = re.sub(r'[^\w\s-]', '', short_title)[:40].replace(' ', '_')
    
    filename = f"ch_{ch_num}_{safe_title}.md"
    filepath = os.path.join(output_dir, filename)
    
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(heading.strip() + '\n\n')
        f.write(body.strip())
    
    print(f"  {filename}")

index_path = os.path.join(output_dir, 'INDEX.md')
with open(index_path, 'w', encoding='utf-8') as f:
    f.write("# Chapter Index\n\n")
    for i, (heading, _) in enumerate(chapters, 1):
        ch_num = f"{i:03d}"
        title_match = re.search(r'#+\s+(.+)', heading)
        short_title = title_match.group(1).strip() if title_match else f"Chapter_{ch_num}"
        safe_title = re.sub(r'[^\w\s-]', '', short_title)[:40].replace(' ', '_')
        filename = f"ch_{ch_num}_{safe_title}.md"
        f.write(f"- [{short_title}]({filename})\n")

print(f"Index: {index_path}")
PY

  echo "Split into: $output_dir/"
}

# ========== GENERATE-PROMPT ==========
generate_prompt_cmd() {
  if [ "$#" -lt 1 ]; then usage; exit 1; fi
  local workdir="$1"
  local model="${2:-}"

  if [ ! -d "$workdir" ]; then
    echo "Workdir not found: $workdir" >&2
    exit 1
  fi

  local source_md="$workdir/source.md"
  local zh_md="$workdir/book_zh.md"
  local chapters_dir="$workdir/chapters"
  local prompt_out="$workdir/PROMPT.md"

  if [ ! -f "$source_md" ]; then
    echo "source.md not found in $workdir" >&2
    exit 1
  fi

  # Get book title from first H1
  local title
  title="$(python3 - <<PY "$source_md"
import re
with open('$source_md', 'r', encoding='utf-8') as f:
    content = f.read()
match = re.search(r'^#\s+(.+)$', content, re.MULTILINE)
print(match.group(1).strip() if match else 'Untitled')
PY
)"

  # Count chapters
  local ch_count=0
  if [ -d "$chapters_dir" ]; then
    ch_count=$(ls -1 "$chapters_dir"/ch_*.md 2>/dev/null | wc -l)
  else
    ch_count=$(python3 - <<PY
import re
with open('$source_md', 'r', encoding='utf-8') as f:
    content = f.read()
chapters = re.findall(r'^##\s+', content, re.MULTILINE)
print(len(chapters) if chapters else 1)
PY
)
  fi

  cat > "$prompt_out" <<EOF
# Book Translation Task

You are translating **"$title"** from English to Chinese (Traditional/Simplified as appropriate).

## Source Files

- Full source: \`source.md\`
- Target output: \`book_zh.md\`
- Chapter files: \`chapters/\` (if split)

## Translation Rules

1. **Preserve structure**: Keep all heading levels (#, ##, ###), lists, tables, code blocks
2. **Code & technical**: Keep code, commands, URLs, file paths, identifiers in original form
3. **Tables**: Keep table structure, translate content only
4. **Quotes**: Keep blockquote markers, translate content
5. **Natural Chinese**: Prefer fluent Chinese over literal translation
6. **Key terms**: On first mention, optionally show English in parentheses
7. **Chapter order**: Translate sequentially, maintain consistency

## Output

Write directly to \`book_zh.md\`.

## Progress

Total chapters: $ch_count

$(if [ -d "$chapters_dir" ] && ls "$chapters_dir"/ch_*.md >/dev/null 2>&1; then
  echo "## Chapter Files"
  ls -1 "$chapters_dir"/ch_*.md | while read f; do
    echo "- \`$(basename "$f")\`"
  done
fi)

---

*Generated by book-translate-zh skill. Use this prompt with Claude Code or Codex.*
EOF

  echo "Generated prompt: $prompt_out"
  echo "Ready for: codex run --prompt \"$(cat "$prompt_out")\""
}

# ========== RENDER ==========
render_cmd() {
  if [ "$#" -lt 1 ]; then usage; exit 1; fi
  local zh_md="$1"
  local title="${2:-}"
  local author="${3:-}"

  if [ ! -f "$zh_md" ]; then
    echo "Chinese Markdown not found: $zh_md" >&2
    exit 1
  fi

  local dir stem pdf_out epub_out
  dir="$(dirname "$zh_md")"
  stem="$(basename "$zh_md" .md)"
  pdf_out="$dir/${stem}.pdf"
  epub_out="$dir/${stem}.epub"

  bash "$script_dir/md_to_pdf.sh" "$zh_md" "$pdf_out"
  bash "$script_dir/md_to_epub.sh" "$zh_md" "$epub_out" "$title" "$author"

  echo "Rendered outputs:"
  echo "- $pdf_out"
  echo "- $epub_out"
}

# ========== ALL ==========
all_cmd() {
  if [ "$#" -lt 1 ]; then usage; exit 1; fi
  local input="$1"
  local workdir="${2:-}"
  local title="${3:-}"
  local author="${4:-}"

  prepare_cmd "$input" "$workdir"

  local final_workdir
  if [ -n "$workdir" ]; then
    final_workdir="$workdir"
  else
    local base stem src_dir abs_input
    abs_input="$(python3 - <<PY "$input"
import os,sys
print(os.path.abspath(sys.argv[1]))
PY
)"
    base="$(basename "$abs_input")"
    stem="${base%.*}"
    src_dir="$(dirname "$abs_input")"
    final_workdir="$src_dir/${stem}_book_translate"
  fi

  local zh_md="$final_workdir/book_zh.md"
  if grep -q "Translate the source book into Chinese here" "$zh_md"; then
    echo "Workspace prepared, but translation is not done yet."
    echo "Edit: $zh_md"
    exit 0
  fi

  render_cmd "$zh_md" "$title" "$author"
}

# ========== BATCH ==========
batch_cmd() {
  if [ "$#" -lt 1 ]; then usage; exit 1; fi
  local file_list="$1"
  local output_base="${2:-}"

  if [ ! -f "$file_list" ]; then
    echo "File list not found: $file_list" >&2
    exit 1
  fi

  local count=0
  local failed=0

  while IFS= read -r input; do
    [ -z "$input" ] && continue
    ((count++))

    echo ""
    echo "=== [$count] Processing: $input ==="

    local base stem workdir
    base="$(basename "$input")"
    stem="${base%.*}"

    if [ -n "$output_base" ]; then
      workdir="$output_base/${stem}_book_translate"
    else
      workdir="$(dirname "$input")/${stem}_book_translate"
    fi

    if prepare_cmd "$input" "$workdir" 2>&1; then
      echo "✓ Prepared: $workdir"
    else
      echo "✗ Failed: $input"
      ((failed++))
    fi

  done < "$file_list"

  echo ""
  echo "=== Batch complete ==="
  echo "Processed: $count"
  echo "Failed: $failed"
  echo ""
  echo "To translate all, run Codex with each workdir's PROMPT.md"
}

cmd="${1:-}"
shift || true
case "$cmd" in
  prepare) prepare_cmd "$@" ;;
  split) split_cmd "$@" ;;
  generate-prompt) generate_prompt_cmd "$@" ;;
  render) render_cmd "$@" ;;
  all) all_cmd "$@" ;;
  batch) batch_cmd "$@" ;;
  *) usage; exit 1 ;;
esac
