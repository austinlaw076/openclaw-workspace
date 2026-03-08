# BOOK_TRANSLATION_WORKFLOW.md

英文書 → 中文 Markdown → PDF / EPUB

## 目前已安裝的 skills

- `pdf-translate`
- `markdown-converter`
- `md2pdf-weasyprint`
- `ebook-to-md`
- `nano-pdf`

## 目前狀態 / 限制

### 已可做
- PDF → 中文 Markdown
- PDF → 中文 PDF
- EPUB → Markdown
- 掃描版 PDF / 圖像型文件 → Markdown（OCR 路線）
- PDF 最後排版微調

### 目前未完全落地
- **Markdown → EPUB**

原因：
- 我檢查過本機，**未裝 `pandoc` / `ebook-convert` / `weasyprint`**
- `pandoc-convert-openclaw` 這個 skill 被安全檢查標記 suspicious，而且 registry 內容與說明不一致，所以**暫不建議強制安裝**

---

# 整體流程

```text
PDF / EPUB
   ↓
抽取內容 / 轉 Markdown
   ↓
翻譯成中文 Markdown
   ↓
輸出：
  - PDF（已可做）
  - EPUB（需再補 pandoc 或 calibre）
```

---

# Workflow A：文字型 PDF → 中文 Markdown → 中文 PDF

## 適用情況
- 原檔是正常文字 PDF（不是掃描圖像）
- 目標是高品質中文翻譯稿

## 推薦技能組合
1. `pdf-translate`
2. `md2pdf-weasyprint`
3. `nano-pdf`（如需最後修 PDF）

## 步驟

### Step 1：用 `pdf-translate` 做主翻譯

輸入：英文 PDF
輸出：
- 中文 Markdown
- 中文 PDF

這個 skill 本身就是 Markdown-first：
- 先抽 PDF 文字
- 再逐節翻譯成中文 Markdown
- 最後轉成 PDF

## 適合輸出
- `book_zh.md`
- `book_zh.pdf`

## 優點
- 最少工序
- 翻譯與排版連在一起
- 特別適合長文檔、書籍、論文

---

# Workflow B：掃描版 PDF / OCR PDF → 中文 Markdown → 中文 PDF

## 適用情況
- PDF 其實是掃描圖
- 原文抽字效果差
- 書中是圖片頁面而不是可選文字

## 推薦技能組合
1. `ebook-to-md`
2. 翻譯成中文 Markdown
3. `md2pdf-weasyprint`

## 步驟

### Step 1：OCR 轉 Markdown

`ebook-to-md` 適合：
- 掃描 PDF
- 圖片頁
- 圖像型 EPUB/PDF

輸出：
- 原文 Markdown

### Step 2：翻譯成中文 Markdown

做法：
- 按章節分段翻譯
- 保留原層級（# / ## / ###）
- 代碼、檔名、專有名詞酌情保留英文

建議命名：
- `book_raw.md`
- `book_zh.md`

### Step 3：轉 PDF

用 `md2pdf-weasyprint` 將 `book_zh.md` 轉成 `book_zh.pdf`

---

# Workflow C：EPUB → 中文 Markdown → 中文 PDF / EPUB

## 適用情況
- 來源是 EPUB 電子書
- 想保留章節結構再翻譯

## 推薦技能組合
1. `markdown-converter` 或 `ebook-to-md`
2. 翻譯成中文 Markdown
3. `md2pdf-weasyprint`（輸出 PDF）
4. `pandoc` / `ebook-convert`（輸出 EPUB）

## 步驟

### Step 1：EPUB 轉 Markdown

優先順序：

#### 選項 A：`markdown-converter`
適合：
- 普通 EPUB
- 追求較乾淨結構

#### 選項 B：`ebook-to-md`
適合：
- EPUB 很亂
- 需要 OCR 路線 / 特殊內容

輸出：
- `book_from_epub.md`

### Step 2：翻譯成中文 Markdown

輸出：
- `book_zh.md`

### Step 3A：輸出 PDF

用 `md2pdf-weasyprint`：
- `book_zh.md` → `book_zh.pdf`

### Step 3B：輸出 EPUB

這一步**需要補一個真正的 EPUB 生成器**。

推薦兩條路：

#### 路線 1：Pandoc
```bash
pandoc book_zh.md -o book_zh.epub
```

可加 metadata：
```bash
pandoc book_zh.md -o book_zh.epub \
  --metadata title="中文書名" \
  --metadata author="原作者 / 譯者"
```

#### 路線 2：Calibre
```bash
ebook-convert book_zh.md book_zh.epub
```

---

# 各 skill 最佳分工

## 1. `pdf-translate`
**定位：** PDF 翻譯主力

最適合：
- 文字型 PDF
- 英文書 / 長文檔翻中文
- 直接產生中文 Markdown + PDF

---

## 2. `markdown-converter`
**定位：** 通用輸入標準化

最適合：
- EPUB → Markdown
- PDF / DOCX / HTML → Markdown
- 把不同格式先統一成 Markdown

---

## 3. `ebook-to-md`
**定位：** OCR / 電子書轉 Markdown

最適合：
- 掃描 PDF
- 圖像型文件
- EPUB / MOBI 轉 Markdown

注意：
- 依賴 Baidu OCR
- 只輸出 Markdown

---

## 4. `md2pdf-weasyprint`
**定位：** 中文 Markdown → 中文 PDF

最適合：
- 把最終翻譯稿變成可閱讀 PDF
- 中文排版
- 長文檔輸出

---

## 5. `nano-pdf`
**定位：** PDF 後期微調

最適合：
- 改標題
- 修單頁版面
- 小範圍內容修正

不適合：
- 當主翻譯流程使用

---

# 實務推薦路線

## 如果你的來源主要是 PDF

### 最佳實戰路線
```text
PDF
→ pdf-translate
→ 中文 Markdown
→ 中文 PDF
→ nano-pdf（可選微調）
```

---

## 如果你的來源主要是 EPUB

### 最佳實戰路線
```text
EPUB
→ markdown-converter
→ Markdown
→ 翻譯成中文 Markdown
→ md2pdf-weasyprint → PDF
→ pandoc / ebook-convert → EPUB
```

---

## 如果來源品質很差（掃描圖）

### 最佳實戰路線
```text
掃描 PDF / 圖像
→ ebook-to-md
→ Markdown
→ 翻譯成中文 Markdown
→ md2pdf-weasyprint
```

---

# 建議文件命名

## 輸入
- `book_en.pdf`
- `book_en.epub`

## 中間檔
- `book_raw.md`        # 抽出原文 Markdown
- `book_zh.md`         # 中文翻譯 Markdown

## 輸出
- `book_zh.pdf`
- `book_zh.epub`

---

# 建議翻譯原則

- 按章節分段翻，不要一次過翻整本
- 先保結構，再追求文筆
- 專有名詞首次可中英並列
- 程式碼、命令、檔名通常保留英文
- 圖表 caption 可以翻，但欄位名稱要視乎用途決定
- 每完成一章就落盤到 `.md`

---

# 下一步建議

如果要令呢條 workflow 真正完整到 **可輸出 EPUB**，建議二選一：

## 選項 A：安裝 pandoc（推薦）
優點：
- 最通用
- Markdown → EPUB 最自然
- 之後仲可以支援 docx/html/latex

## 選項 B：安裝 Calibre
優點：
- 對電子書友善
- EPUB / MOBI 相關能力較強

---

# 我建議的最終方案

## 短期（你而家即刻可用）
- PDF：`pdf-translate`
- EPUB：`markdown-converter`
- PDF 輸出：`md2pdf-weasyprint`
- PDF 修補：`nano-pdf`

## 補完後（完整閉環）
- 再安裝 `pandoc` 或 `Calibre`
- 完成：

```text
PDF/EPUB → 中文 Markdown → PDF/EPUB
```
