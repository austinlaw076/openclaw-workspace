---
name: book-translate-zh
description: "Translate English books and long-form documents into Chinese with a Markdown-first workflow. Use when the user wants an English PDF or EPUB translated into Chinese, especially when they want Chinese Markdown as the master output and optionally a final PDF or EPUB. Supports three paths: (1) text PDF to Chinese Markdown/PDF, (2) EPUB to Chinese Markdown/PDF/EPUB, (3) scanned or image-heavy PDF to OCR Markdown, then Chinese Markdown/PDF."
---

# Book Translate Zh

Translate books with **Markdown as the source of truth**. Prefer writing `*_zh.md` first, then render `*_zh.pdf` or `*_zh.epub` from that file.

## Workflow decision tree

- **Input is a normal text PDF** → Use the installed `pdf-translate` skill as the primary path.
- **Input is an EPUB** → Convert to Markdown first with `scripts/to_markdown.sh`, then translate into Chinese Markdown.
- **Input is a scanned/image-heavy PDF** → Use the installed `ebook-to-md` OCR path first, then translate into Chinese Markdown.

## Core workflow

1. Create a working folder near the source file.
2. Produce or obtain a source Markdown file.
3. Translate chapter-by-chapter into `*_zh.md`.
4. Keep structure stable: headings, lists, tables, code fences, block quotes.
5. Only after the Markdown is solid, render outputs:
   - PDF via `scripts/md_to_pdf.sh`
   - EPUB via `scripts/md_to_epub.sh`

Or use the one-click pipeline script to prepare a workspace and later render outputs.

## Translation rules

- Translate **section by section**, not the whole book in one shot.
- Preserve heading hierarchy: `#` / `##` / `###`.
- Preserve code fences, inline code, filenames, commands, URLs, and identifiers.
- Preserve tables and lists instead of flattening them.
- Keep proper blank lines between block elements.
- For important terms, prefer natural Chinese; optionally keep the English term on first mention.
- If the source is noisy OCR, clean structure before polishing style.

## Output conventions

Use these filenames when possible:

- `book_raw.md` — extracted source Markdown
- `book_zh.md` — translated Chinese Markdown
- `book_zh.pdf` — rendered PDF
- `book_zh.epub` — rendered EPUB

## Commands

Convert EPUB/PDF/other supported inputs to Markdown:

```bash
bash scripts/to_markdown.sh input.epub output.md
```

Render Chinese Markdown to PDF:

```bash
bash scripts/md_to_pdf.sh book_zh.md book_zh.pdf
```

Render Chinese Markdown to EPUB:

```bash
bash scripts/md_to_epub.sh book_zh.md book_zh.epub "中文書名" "作者 / 譯者"
```

One-click pipeline:

```bash
# Prepare translation workspace from PDF/EPUB/Markdown
bash scripts/pipeline.sh prepare input.epub

# Render outputs from finished Chinese Markdown
bash scripts/pipeline.sh render /path/to/book_zh.md "中文書名" "作者 / 譯者"

# Prepare workspace, and if book_zh.md is already finished, render PDF/EPUB too
bash scripts/pipeline.sh all input.epub
```

## References

- Read `references/workflow.md` when you need the detailed end-to-end process.
- Read `references/quality-checklist.md` before delivering a final PDF or EPUB.
