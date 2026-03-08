# Workflow

## A. Text PDF → Chinese Markdown → PDF

1. Use the installed `pdf-translate` skill first.
2. Treat the generated Chinese Markdown as the canonical editable output.
3. If needed, re-render with:
   - `bash scripts/md_to_pdf.sh book_zh.md book_zh.pdf`
   - `bash scripts/md_to_epub.sh book_zh.md book_zh.epub "Title" "Author / Translator"`

## B. EPUB → Chinese Markdown → PDF/EPUB

1. Extract Markdown:
   - `bash scripts/to_markdown.sh input.epub book_raw.md`
2. Translate into `book_zh.md` chapter by chapter.
3. Render outputs:
   - PDF: `bash scripts/md_to_pdf.sh book_zh.md book_zh.pdf`
   - EPUB: `bash scripts/md_to_epub.sh book_zh.md book_zh.epub "Title" "Author / Translator"`

## C. Scanned PDF → OCR Markdown → Chinese Markdown

1. Use the installed `ebook-to-md` route for OCR-heavy files.
2. Normalize headings and paragraph breaks.
3. Translate into `book_zh.md`.
4. Render PDF/EPUB from the Chinese Markdown.

## Pipeline helper

Use the bundled helper when you want one command to scaffold the workspace:

```bash
bash scripts/pipeline.sh prepare input.epub
```

This creates:
- `source.md`
- `book_zh.md`
- `TRANSLATE_PROMPT.md`
- `manifest.env`

When translation is done:

```bash
bash scripts/pipeline.sh render book_zh.md "Title" "Author / Translator"
```

## Practical advice

- Translate 1 chapter at a time for long books.
- Save after every chapter.
- For books with footnotes, preserve numbering consistently.
- For illustrations/tables, keep concise captions unless the user wants full localization.
- If EPUB output matters, add title/author metadata when calling `md_to_epub.sh`.
