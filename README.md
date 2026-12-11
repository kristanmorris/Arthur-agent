# Arthur Agent

A centralized repository for Arthur Agent skills, configurations, and automation workflows.

## Skills Directory

All skills are stored under [`skills/`](./skills) with standard `SKILL.md` definitions and flat Obsidian notes:

| Skill | Files | Description | Status |
|---|---|---|---|
| `computer-control-mcp` | [SKILL.md](./skills/computer-control-mcp/SKILL.md) · [computer-control-mcp.md](./skills/computer-control-mcp.md) | Cross-platform desktop automation MCP server using PyAutoGUI, RapidOCR, and ONNXRuntime for mouse/keyboard control, batched macros, screen text OCR with coordinates, Windows Graphics Capture (WGC) for GPU windows, and a click-through green activity overlay. | Active |
| `desktop-control-nexus` | [SKILL.md](./skills/desktop-control-nexus/SKILL.md) · [desktop-control-nexus.md](./skills/desktop-control-nexus.md) | Zero-telemetry Windows MCP server bundling 35 tools across filesystem operations with SHA-256 surgical edits, silent UTF-8 PowerShell execution, winget/Registry app management, Win32 GUI automation, and optional HTTPS OAuth 2.1 remote bridge. | Active |
| `ecc` | [SKILL.md](./skills/ecc/SKILL.md) · [ecc.md](./skills/ecc.md) | Harness-native engineering system providing structured test-driven development (TDD), implementation planning, code reviews, build repairs, security scanning (AgentShield), and multi-agent coordination. | Active |
| `file-organizer` | [SKILL.md](./skills/file-organizer/SKILL.md) · [file-organizer.md](./skills/file-organizer.md) | Intelligently organizes your files and folders across your computer by understanding context, finding duplicates, suggesting better structures, and automating cleanup tasks. Reduces cognitive load and keeps your digital workspace tidy without manual effort. | Active |
| `mcp-use-voice-assistant` | [SKILL.md](./skills/mcp-use-voice-assistant/SKILL.md) · [mcp-use-voice-assistant.md](./skills/mcp-use-voice-assistant.md) | Open-source Python voice assistant loop combining OpenAI Whisper speech-to-text, multi-provider tool-calling LLMs via MCPAgent, ElevenLabs or pyttsx3 text-to-speech, conversational memory, and pluggable MCP servers. | Active |
| `oriel` | [SKILL.md](./skills/oriel/SKILL.md) · [oriel.md](./skills/oriel.md) | Lightweight single-executable (<200 KB) Windows UI Automation MCP server that reads windows as compact text trees, interacts with controls in the background without moving your physical cursor, and replies to every action with per-control change diffs. | Active |
| `whisper-mcp` | [SKILL.md](./skills/whisper-mcp/SKILL.md) · [whisper-mcp.md](./skills/whisper-mcp.md) | Local offline speech transcription and English translation MCP server using faster-whisper for audio and video files, supporting JSON, text, SRT, and VTT outputs with CPU/CUDA tuning and OS TLS truststore support. | Active |
| `windows-mcp` | [SKILL.md](./skills/windows-mcp/SKILL.md) · [windows-mcp.md](./skills/windows-mcp.md) | Control and automate the Windows operating system using the Windows-MCP server for desktop UI automation, accessibility tree inspection, mouse and keyboard simulation, app management, PowerShell, and system tasks. | Active |

## Windows Jarvis Setup Kit

Ready-to-run Windows setup for Google Antigravity + desktop/voice MCP servers under [`windows-jarvis-kit/`](./windows-jarvis-kit/README.md):

- [Setup Guide & Reference Directory](./windows-jarvis-kit/README.md)
- [Automated PowerShell Setup (`setup-windows-jarvis.ps1`)](./windows-jarvis-kit/setup-windows-jarvis.ps1)
- [Core MCP Config (`mcp_config.json`)](./windows-jarvis-kit/mcp_config.json)
- [Global Always-On Rule (`jarvis-windows.md`)](./windows-jarvis-kit/jarvis-windows.md)

## Storage & Synchronization

Arthur Agent synchronizes skills and setup kits across two main locations:
1. **GitHub Repository**: [`kristanmorris/Arthur-agent`](https://github.com/kristanmorris/Arthur-agent)
2. **Google Drive Folder**: `Arthur Agent Skills` (`1uVED57vXArnlSPRRggbyx2PHFZo0KP3t`)

### Automated Sync

Whenever a skill or kit file is added or updated, run:

```bash
python3 scripts/sync.py "feat(skills): update skills library"
```

This:
- Keeps flat Obsidian `.md` mirrors in sync with `skills/<name>/SKILL.md`
- Regenerates `README.md`
- Commits and pushes changes to GitHub (`main` branch)
- Synchronizes skills, `README.md`, and `windows-jarvis-kit/` directly to Google Drive
