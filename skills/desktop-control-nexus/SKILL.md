---
name: desktop-control-nexus
description: Zero-telemetry Windows MCP server bundling 35 tools across filesystem operations with SHA-256 surgical edits, silent UTF-8 PowerShell execution, winget/Registry app management, Win32 GUI automation, and optional HTTPS OAuth 2.1 remote bridge.
---

# Desktop Control Nexus

**Repository:** [isaiasmariano148-eng/DesktopControlNexus](https://github.com/isaiasmariano148-eng/DesktopControlNexus)

An all-in-one Windows MCP server exposing 35 native tools covering file editing with SHA-256 conflict guards, silent UTF-8 PowerShell (`CREATE_NO_WINDOW`), document inspection (PDF/DOCX/XLSX), `winget` / Windows Registry app management, and Win32 GUI control.

## When to Use

- Consolidating filesystem, terminal, `winget` app management, and GUI control into a single MCP server.
- Performing surgical file edits protected by mandatory SHA-256 verification (`nexus_edit_block`).
- Running UTF-8 PowerShell sessions on Windows without black console window flashes.
- Inspecting PDF, DOCX, and XLSX documents directly via MCP (`nexus_inspect_document`).
- Optionally bridging Windows desktop tools remotely over HTTPS + OAuth 2.1.

## Setup

### 1. Instant `npx` Setup (`mcp_config.json`)

```json
{
  "mcpServers": {
    "desktop-control-nexus": {
      "command": "npx",
      "args": ["-y", "desktop-control-nexus"]
    }
  }
}
```

### 2. Other Install Options

- **Windows Installer (`.exe` / `.mcpb`):** Download from the [GitHub Releases](https://github.com/isaiasmariano148-eng/DesktopControlNexus/releases/latest) page.
- **Direct from Source (Python 3.11+):**
  ```powershell
  python nexus_remote_core.py --mcp
  ```
- **Docker (Inspection):**
  ```bash
  docker build -t desktop-control-nexus .
  docker run -i --rm desktop-control-nexus
  ```

## Complete 35-Tool Catalog

### Read, Search, Documents & Diagnostics (14 Tools)
- `nexus_status` — server health and runtime status
- `nexus_workspace` — inspect or manage active workspace context
- `nexus_list_directory` — list directory contents
- `nexus_read_file` — read file contents
- `nexus_read_text` — read plain text segments
- `nexus_read_multiple_files` — batch read multiple files
- `nexus_file_info` — file metadata, timestamps, and hashes
- `nexus_search_files` — glob/name file discovery
- `nexus_search_content` — text/pattern search inside files
- `nexus_inspect_document` — extract text/structure from PDF, DOCX, and XLSX files
- `nexus_get_config` — read current server configuration
- `nexus_usage_stats` — inspect operation counts and quota usage
- `nexus_list_processes` — list active OS processes
- `nexus_report_issue` — diagnostics/issue reporting helper

### Write, Process Execution & App Management (11 Tools)
- `nexus_write_file` — write or create files
- `nexus_edit_block` — surgical diff replacement with mandatory SHA-256 conflict guard
- `nexus_create_directory` — create directories
- `nexus_move_file` — move or rename files
- `nexus_delete_file` — safe trash deletion
- `nexus_start_process` — start processes (including silent UTF-8 PowerShell with `CREATE_NO_WINDOW`)
- `nexus_read_process_output` — read stdout/stderr from running sessions
- `nexus_interact_with_process` — send stdin to interactive processes
- `nexus_list_sessions` — list managed shell/process sessions
- `nexus_force_terminate` — terminate a managed process or PID
- `nexus_manage_apps` — install, update, query, and remove apps via `winget` and Windows Registry

### Native GUI & Remote Control (10 Tools)
- `nexus_screen_capture` — capture screen or window imagery
- `nexus_mouse_move` — move cursor
- `nexus_mouse_click` — click at coordinates
- `nexus_mouse_scroll` — scroll wheel input
- `nexus_keyboard_type` — type text
- `nexus_keyboard_hotkey` — send hotkey combinations
- `nexus_list_windows` — list open windows
- `nexus_focus_window` — bring a window to foreground
- `nexus_open_url` — open URLs in browser or guided form-fill booster
- `nexus_ui_turbo` — Win32 UI Automation turbo interactions

## Security & Notes

- **Zero Telemetry & Loopback Dashboard:** Local control panel binds exclusively to `127.0.0.1` with CSP nonce and `X-Nexus-Session` token validation.
- **Secret Protection:** Permanently blocks access to `.env`, `.ssh`, `.aws`, and full `C:\` root exposure.
- **Operation Tiers:** Note that upstream Desktop Control Nexus tracks monthly operation counts and offers both a permanent Free tier (15,000 ops/month across 14 free read/diagnostic tools, plus trial/edu grants) and paid tiers for higher quotas across all 35 tools.
