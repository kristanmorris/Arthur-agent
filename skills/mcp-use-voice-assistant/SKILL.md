---
name: mcp-use-voice-assistant
description: Open-source Python voice assistant loop combining OpenAI Whisper speech-to-text, multi-provider tool-calling LLMs via MCPAgent, ElevenLabs or pyttsx3 text-to-speech, conversational memory, and pluggable MCP servers.
---

# mcp-use-voice-assistant

**Repository:** [mcp-use/mcp-use-voice-assistant](https://github.com/mcp-use/mcp-use-voice-assistant)

An open-source Python voice assistant powered by `mcp-use` (`MCPAgent`) that captures live microphone speech, transcribes it with Whisper, invokes connected MCP server tools via any tool-calling LLM, and speaks replies back with ElevenLabs (or offline `pyttsx3` fallback).

## Architecture

```text
Mic Input -> Whisper (STT) -> Tool-Calling LLM + MCPAgent -> ElevenLabs / pyttsx3 (TTS)
                                      |
                                 MCP Servers
                     (windows-mcp, computer-control-mcp, ...)
```

## Prerequisites & Installation

### Prerequisites
1. **Python 3.11+**
2. **uv** (`irm https://astral.sh/uv/install.ps1 | iex` on Windows)
3. **Node.js** (required if running `npx`-based MCP servers)
4. **Audio / PortAudio:**
   - **Windows:** PyAudio wheels include PortAudio automatically.
   - **macOS:** `brew install portaudio`
   - **Ubuntu/Debian:** `sudo apt-get install portaudio19-dev`

### Install from Source

```powershell
git clone https://github.com/mcp-use/mcp-use-voice-assistant.git
cd mcp-use-voice-assistant

uv venv
.venv\Scripts\activate
uv pip install -e .
```

## Configuration

### 1. Environment Variables (`.env`)

Copy `.env.example` to `.env` in the repository root and configure:

```env
# Required for Whisper STT and default GPT model
OPENAI_API_KEY=your-openai-api-key

# Recommended for natural voice synthesis (falls back to pyttsx3 if omitted)
ELEVENLABS_API_KEY=your-elevenlabs-api-key
ELEVENLABS_VOICE_ID=ZF6FPAbjXT4488VcRRnw

# Optional alternative tool-calling LLM providers
ANTHROPIC_API_KEY=your-anthropic-api-key
GROQ_API_KEY=your-groq-api-key

# Model selection
OPENAI_MODEL=gpt-4
# ANTHROPIC_MODEL=claude-3-5-sonnet-20240620
# GROQ_MODEL=llama3-8b-8192

# Voice activity / silence detection
VOICE_SILENCE_THRESHOLD=500
VOICE_SILENCE_DURATION=1.5

# Custom persona
ASSISTANT_SYSTEM_PROMPT="You are Jarvis, a concise Windows desktop assistant..."
```

### 2. Connecting Windows MCP Servers (`mcp_servers.json`)

The assistant loads MCP definitions from `mcp_servers.json` (and substitutes `${ENV_VAR}` placeholders from `.env`). You can wire `windows-mcp` and `computer-control-mcp` directly:

```json
{
  "mcpServers": {
    "windows-mcp": {
      "command": "uvx",
      "args": ["windows-mcp", "serve"]
    },
    "computer-control-mcp": {
      "command": "uvx",
      "args": ["computer-control-mcp@latest"]
    }
  }
}
```

## Running via CLI

```powershell
# Run using uv
uv run python voice_assistant/agent.py

# Or directly inside activated venv
python voice_assistant/agent.py

# Override silence threshold, model, or keys on the command line
python voice_assistant/agent.py `
  --model gpt-4 `
  --silence-threshold 300 `
  --silence-duration 1.5

# View all CLI flags
python voice_assistant/agent.py --help
```

Command-line arguments take precedence over `.env` values. Only LLMs that support tool calling can drive `MCPAgent`.
