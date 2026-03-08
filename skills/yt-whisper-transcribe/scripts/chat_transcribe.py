import os
import sys
import json
import base64
import urllib.request
import urllib.error

def transcribe_chunk(file_path, api_key):
    url = "https://api.openai.com/v1/chat/completions"
    
    # Read and encode audio
    with open(file_path, "rb") as audio_file:
        base64_audio = base64.b64encode(audio_file.read()).decode("utf-8")

    # Construct payload
    payload = {
        "model": "gpt-4o-mini",  # Using mini as requested
        "messages": [
            {
                "role": "system",
                "content": "You are a professional transcriber. Transcribe the following audio file verbatim. Do not add any timestamps, speaker labels, or commentary. Output ONLY the raw text."
            },
            {
                "role": "user",
                "content": [
                    {
                        "type": "input_audio",
                        "input_audio": {
                            "data": base64_audio,
                            "format": "mp3"
                        }
                    }
                ]
            }
        ],
        "modalities": ["text"],
        "temperature": 0.2
    }

    headers = {
        "Content-Type": "application/json",
        "Authorization": f"Bearer {api_key}"
    }

    try:
        req = urllib.request.Request(url, data=json.dumps(payload).encode("utf-8"), headers=headers)
        with urllib.request.urlopen(req) as response:
            result = json.load(response)
            content = result["choices"][0]["message"]["content"]
            # Handle refusal or null content
            if content is None and result["choices"][0]["message"].get("refusal"):
                return f"[Refusal: {result['choices'][0]['message']['refusal']}]"
            return content
    except urllib.error.HTTPError as e:
        error_body = e.read().decode()
        print(f"API Error: {e.code} - {error_body}", file=sys.stderr)
        return ""
    except Exception as e:
        print(f"Error: {str(e)}", file=sys.stderr)
        return ""

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python3 chat_transcribe.py <audio_file>")
        sys.exit(1)

    file_path = sys.argv[1]
    api_key = os.environ.get("OPENAI_API_KEY")
    
    if not api_key:
        print("Error: OPENAI_API_KEY not found", file=sys.stderr)
        sys.exit(1)

    print(transcribe_chunk(file_path, api_key))
