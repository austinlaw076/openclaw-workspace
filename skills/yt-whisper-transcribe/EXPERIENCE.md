# Experience Log

This file records accumulated experience and edge cases encountered while using this skill. The agent should update this file after significant runs.

## 2026-03-06: Initial Creation
*   **Issue**: OpenAI Whisper API has a strict 25MB file size limit per request.
*   **Solution**: Implemented pre-flight size check. If > 24MB, audio is split into 1200s (20-minute) chunks using `ffmpeg` segment muxer.
*   **Optimization**: Using `mp3` format is generally smaller than `wav`, allowing for longer durations within the 25MB limit.

## 2026-03-06: Switch to gpt-4o-mini
*   **Cost**: User requested `gpt-4o-mini` for transcription due to significantly lower cost ($0.003/min vs $0.006/min).
*   **Model**: Use `gpt-4o-mini-transcribe` via `/v1/audio/transcriptions` endpoint.
*   **Format**: Use `response_format="text"` (verbose_json is not supported by this model).

## 2026-03-06: Paragraph Formatting
*   **User Feedback**: User requested structured paragraphs in the output file.
*   **Solution**: Added Python post-processing to split long text into ~2000 character chunks with "## Part N" headers.
*   **Metadata**: Added video source, title, duration, and model info to the output file header.
