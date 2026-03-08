---
name: yt-whisper-transcribe
description: Download YouTube audio, auto-chunk large files, and transcribe via OpenAI GPT-4o-mini-transcribe. Outputs structured markdown with paragraphs.
metadata:
  openclaw:
    emoji: 🎙️
    requires:
      bins: ["yt-dlp", "ffmpeg", "python3", "curl"]
      env: ["OPENAI_API_KEY"]
---

# YouTube Whisper Transcribe (GPT-4o-mini)

This skill handles the end-to-end flow of downloading media and transcribing using OpenAI's cost-effective `gpt-4o-mini-transcribe` model.

## Usage

```bash
skills/yt-whisper-transcribe/scripts/run.sh <URL> <OUTPUT_PATH>
```

## Features & Logic

1.  **Download**: Uses `yt-dlp` to extract audio (mp3).
2.  **Smart Split**: Uses `ffmpeg` to split files >25MB into 20-minute chunks.
3.  **Transcribe**: Calls `/v1/audio/transcriptions` with `model="gpt-4o-mini-transcribe"` and `response_format="text"`.
4.  **Format**: Python script parses the text and splits it into ~2000 character paragraphs with headers (## Part N).

## Experience & Learned Lessons (Auto-Updating)

*See `EXPERIENCE.md` for the cumulative knowledge log.*
