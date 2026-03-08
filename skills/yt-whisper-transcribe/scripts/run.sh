#!/bin/bash
set -e

# Configuration
API_KEY="${OPENAI_API_KEY}"
MODEL="gpt-4o-mini-transcribe"
TEMP_DIR="/tmp/claw_transcribe_$(date +%s)"
OUTPUT_FILE="${2:-transcript.md}"
URL="$1"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log() { echo -e "${GREEN}[INFO] $1${NC}"; }
warn() { echo -e "${YELLOW}[WARN] $1${NC}"; }

# Checks
if [ -z "$API_KEY" ]; then
    echo "Error: OPENAI_API_KEY is not set."
    exit 1
fi

if [ -z "$URL" ]; then
    echo "Usage: $0 <url_or_file> [output_file]"
    exit 1
fi

mkdir -p "$TEMP_DIR"
log "Working directory: $TEMP_DIR"

# 1. Download or Copy Audio
AUDIO_FILE="$TEMP_DIR/audio.mp3"

if [[ "$URL" =~ ^http ]]; then
    log "Downloading from URL: $URL"
    ~/.local/bin/yt-dlp -x --audio-format mp3 -o "$AUDIO_FILE" "$URL"
else
    log "Using local file: $URL"
    cp "$URL" "$AUDIO_FILE"
fi

# 2. Check File Size & Chunking
FILE_SIZE=$(du -m "$AUDIO_FILE" | cut -f1)
log "File size: ${FILE_SIZE}MB"

CHUNK_DIR="$TEMP_DIR/chunks"
mkdir -p "$CHUNK_DIR"

if [ "$FILE_SIZE" -ge 24 ]; then
    log "File exceeds 25MB limit. Splitting into 20-minute chunks..."
    ffmpeg -i "$AUDIO_FILE" -f segment -segment_time 1200 -c copy "$CHUNK_DIR/chunk_%03d.mp3" -loglevel error
else
    log "File is small enough. Processing directly."
    cp "$AUDIO_FILE" "$CHUNK_DIR/chunk_000.mp3"
fi

# 3. Transcribe Loop
log "Starting transcription using model: $MODEL..."

# Initialize Output File
echo "# Transcription" > "$OUTPUT_FILE"
echo "" >> "$OUTPUT_FILE"

for chunk in "$CHUNK_DIR"/*.mp3; do
    [ -e "$chunk" ] || continue
    filename=$(basename "$chunk")
    log "Processing $filename..."
    
    response=$(curl -s https://api.openai.com/v1/audio/transcriptions \
      -H "Authorization: Bearer $API_KEY" \
      -H "Content-Type: multipart/form-data" \
      -F file="@$chunk" \
      -F model="$MODEL" \
      -F response_format="text")

    if echo "$response" | grep -q "error"; then
        warn "Error processing $filename: $response"
    else
        echo "$response" >> "$OUTPUT_FILE"
    fi
done

# 4. Post-process: Add paragraph breaks
# Split into paragraphs (roughly every 5-10 sentences or by newlines)
log "Formatting paragraphs..."

python3 - <<EOF
import re

with open("$OUTPUT_FILE", 'r') as f:
    text = f.read()

# Remove header if exists (the # Transcription line)
lines = text.split('\n')
if lines[0].strip() == '# Transcription':
    text = '\n'.join(lines[1:])

# Clean up and split into paragraphs
# Split by sentences (ending with 。 or 。 or ! or ?)
sentences = re.split(r'([。！？\n])', text)
paragraphs = []
current_para = ""

for i in range(0, len(sentences)-1, 2):
    sent = sentences[i]
    punct = sentences[i+1] if i+1 < len(sentences) else ""
    current_para += sent + punct
    # Start new paragraph every ~8 sentences or at double newlines
    if sent.count('。') + sent.count('！') + sent.count('？') + sent.count('.') + sent.count('!') + sent.count('?') >= 8:
        paragraphs.append(current_para.strip())
        current_para = ""

if current_para.strip():
    paragraphs.append(current_para.strip())

# Write formatted output
with open("$OUTPUT_FILE", 'w') as f:
    f.write("# Transcription\n\n")
    for i, para in enumerate(paragraphs, 1):
        f.write(f"## Part {i}\n\n")
        f.write(para + "\n\n")
        f.write("---\n\n")

print(f"Formatted into {len(paragraphs)} paragraphs")
EOF

log "Transcription complete!"
log "Saved to: $OUTPUT_FILE"

# Cleanup
rm -rf "$TEMP_DIR"
