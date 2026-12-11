---
name: whisper-mcp
description: Local offline speech transcription and English translation MCP server using faster-whisper for audio and video files, supporting JSON, text, SRT, and VTT outputs with CPU/CUDA tuning and OS TLS truststore support.
---

# whisper-mcp

**Repository:** [GarfieldHuang/whisper-mcp](https://github.com/GarfieldHuang/whisper-mcp)

A local `faster-whisper` MCP stdio server for offline transcription and English translation of local audio and video files into `json`, `text`, `srt`, or `vtt`.

## When to Use

- Transcribing local recordings, meetings, voice memos, or videos (`mp3`, `wav`, `m4a`, `mp4`, etc.) offline on Windows without sending audio to cloud APIs.
- Translating non-English audio/video files to English text or subtitles (`srt`/`vtt`).
- **Scope note:** `whisper-mcp` processes **local audio and video files** by absolute path; for live microphone voice chat with Antigravity, use `/voice live` (`F6`) or dictation (`F5` / `Ctrl+M`), or pair with `mcp-use-voice-assistant`.

## Windows Setup

### Option 1: Zero-Admin Batch Installer

Clone the repository and double-click `setup.bat`. If Python 3.10+ is missing, it installs user-scoped 64-bit Python and prints the exact paths needed for your MCP client config.

### Option 2: Manual Virtual Environment (64-bit Python 3.10–3.12 recommended)

```bat
git clone https://github.com/GarfieldHuang/whisper-mcp.git
cd whisper-mcp
py -3 -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
```

### Corporate Proxies & Offline Model Cache

- On first call, `faster-whisper` downloads the selected model from HuggingFace. `server.py` invokes `truststore.inject_into_ssl()` so Windows's OS certificate store is used automatically behind corporate MITM proxies (keep `truststore` in `requirements.txt`).
- Set `WHISPER_DOWNLOAD_ROOT` to share pre-fetched models across projects or machines.

## MCP Configuration (`mcp_config.json`)

```json
{
  "mcpServers": {
    "whisper": {
      "command": "D:\\my_project\\whisper-mcp\\.venv\\Scripts\\python.exe",
      "args": ["D:\\my_project\\whisper-mcp\\server.py"],
      "env": {
        "WHISPER_MODEL": "small",
        "WHISPER_DEVICE": "auto",
        "WHISPER_COMPUTE_TYPE": "default"
      }
    }
  }
}
```

### Environment Variables

| Variable | Default / Options | Purpose |
|---|---|---|
| `WHISPER_MODEL` | `small` (`tiny`, `base`, `small`, `medium`, `large-v3`, `turbo`) | Default Whisper model size |
| `WHISPER_DEVICE` | `auto` (`auto`, `cpu`, `cuda`) | Inference compute device |
| `WHISPER_COMPUTE_TYPE` | `default` (`default`, `int8`, `float16`) | Quantization / precision |
| `WHISPER_DOWNLOAD_ROOT` | — | Shared local directory for downloaded HuggingFace models |
| `WHISPER_ZH_CONVERT` | `s2twp` (`s2twp`, `s2tw`, `s2t`, `off`) | OpenCC Simplified-to-Traditional Chinese conversion for `zh` transcription |

## Tool Reference

- `whisper_transcribe` — transcribe a local audio/video file in its source language (or auto-detected language).
- `whisper_translate_to_english` — translate spoken audio/video directly into English.
- `whisper_server_info` — inspect active server defaults (`WHISPER_*` env configuration).

### Parameters

| Parameter | Details |
|---|---|
| `audio_path` | **Required** absolute path to the audio or video file |
| `language` | Language code (`en`, `zh`, `ja`, etc.); empty = auto-detect |
| `model` | `tiny`, `base`, `small`, `medium`, `large-v3`, `turbo` |
| `device` | `auto`, `cpu`, `cuda` |
| `compute_type` | `default`, `int8`, `float16` |
| `beam_size` | `1`–`20` |
| `vad_filter` | Boolean silence filtering (`true` recommended for long recordings) |
| `word_timestamps` | Include per-word timing metadata |
| `initial_prompt` | Seed domain terminology, acronyms, or proper names |
| `output_format` | `json`, `text`, `srt`, or `vtt` |
| `output_path` | Write complete transcription/subtitle output to a local file |
| `zh_convert` | Per-call override for OpenCC Chinese conversion (`s2twp`, `s2tw`, `s2t`, `off`) |

## Hardware Recommendations & Testing

- **CPU-only Windows PC:** `model="small"`, `device="cpu"`, `compute_type="int8"`
- **NVIDIA GPU (CUDA):** `model="large-v3"` or `"turbo"`, `device="cuda"`, `compute_type="float16"`
- **Verify with MCP Inspector:**
  ```bat
  npx @modelcontextprotocol/inspector "D:\my_project\whisper-mcp\.venv\Scripts\python.exe" "D:\my_project\whisper-mcp\server.py"
  ```
