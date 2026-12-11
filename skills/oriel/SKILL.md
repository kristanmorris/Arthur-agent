---
name: oriel
description: Lightweight single-executable (<200 KB) Windows UI Automation MCP server that reads windows as compact text trees, interacts with controls in the background without moving your physical cursor, and replies to every action with per-control change diffs.
---

# oriel

**Repository:** [YordiLorenzo/oriel](https://github.com/YordiLorenzo/oriel)

A single-executable (<200 KB, Apache-2.0) Windows UI Automation MCP server built in C#/.NET Framework that reads windows as concise text trees, performs background control actions without stealing focus or moving your physical mouse, and reports exact UI diffs after every action.

## When to Use

- Operating native Windows apps in the **background** (`invoke`, `set`, `select`, `scroll`) while you continue typing or moving your mouse elsewhere on the PC.
- Getting **sub-second UI automation** (5–20 ms per action, 20–60 ms per tree read) with compact text trees and automatic `+`/`~`/`-` change diffs so the model does not need repeated screenshots.
- Needing a hardened, minimal-footprint binary with **no shell/file tools** and built-in password/terminal protection.

## Install & Uninstall

### 1. Download & Verify

1. Download `oriel.exe` from [YordiLorenzo/oriel Releases](https://github.com/YordiLorenzo/oriel/releases/latest).
2. Verify checksum or build attestation:
   ```powershell
   (Get-FileHash .\oriel.exe).Hash
   gh attestation verify oriel.exe -R YordiLorenzo/oriel
   ```
3. Install without admin rights (copies to `%LOCALAPPDATA%\Programs\oriel\oriel.exe`):
   ```powershell
   .\oriel.exe install
   # Optional: start automatically at Windows sign-in
   .\oriel.exe install --autostart
   ```

### 2. MCP Client Configuration (`mcp_config.json`)

Replace `<YourUsername>` with your Windows username:

```json
{
  "mcpServers": {
    "oriel": {
      "command": "C:\\Users\\<YourUsername>\\AppData\\Local\\Programs\\oriel\\oriel.exe",
      "args": ["mcp"]
    }
  }
}
```

### 3. Remote SSH & VNC Companions

- **Over SSH (Mac/Linux controlling Windows):**
  `ssh '<you>@my-windows-pc' 'C:\Users\<you>\AppData\Local\Programs\oriel\oriel.exe' mcp`
- **oriel-vnc (any VNC desktop):**
  `uvx oriel-vnc` (reads hosts from `~/.config/oriel-vnc/hosts.json`)

### 4. Uninstall

```powershell
& "$env:LOCALAPPDATA\Programs\oriel\oriel.exe" uninstall
```
Removes the executable, logon autostart entry (if present), and `%LOCALAPPDATA%\oriel`.

## Tool Catalog

| Tool | Purpose |
|---|---|
| `windows` | List visible windows (front-first, including dialogs) |
| `tree` | Read a window's named or actionable controls with short refs (e.g. `kqm17`) |
| `find` | Search controls by name substring, including off-screen controls |
| `text` | Read full text from a document or field |
| `wait` | Event-driven wait until a window or control appears (no fixed sleeps) |
| `invoke` | Press, toggle, select, or expand a control by ref or window+name (background) |
| `set` | Fill an edit field or adjust a slider (background) |
| `select` | Pick an item by text in a combo box, list, tab strip, or menu (background) |
| `scroll` | Scroll a control into view or scroll a list/page by page or line (background) |
| `keys` | Send real keystrokes (only after security & focus checks) |
| `click`, `drag` | Send real mouse input on a point or control for canvases/cells |
| `launch` | Start a program, file, or URI and immediately return the new window's tree |
| `window` | Minimize, maximize, restore, move, or resize a window |
| `screenshot` | Capture a single window image for canvases, charts, or games |
| `focus`, `close`, `status` | Bring a window to front, close a window, or check lock/user-idle status |
| `batch` | Execute multiple tool calls in a single round-trip |

## Key Behaviors

- **Background UIA Execution:** `invoke`, `set`, `select`, and `scroll` act via Windows UI Automation without moving your cursor or grabbing keyboard focus. `AutoSetFocus` is disabled to prevent 2-second stalls on busy/locked desktops.
- **Change Diff Replies:** Every mutating call responds with what changed (`+` added, `~` modified, `-` removed, `+ window` new window tree), eliminating redundant re-reads.
- **Closest-Match Hints:** Unmatched control names return the closest available names from the window.

## Security Boundaries & Caveats

- **No Shell or File Tools:** Intentionally omits command execution and filesystem access.
- **Sensitive Surface Blocks:** Password fields, Windows lock screen, sign-in/UAC prompts, credential dialogs, common password managers, and **open terminals** cannot be read or typed into.
- **App Allowlist:** Restrict allowed apps in `%LOCALAPPDATA%\oriel\config.json`.
- **SmartScreen / Smart App Control Caveat:** Because `oriel.exe` is currently unsigned, Edge/SmartScreen may prompt on first run (**More info -> Run anyway**), and Windows **Smart App Control** (when enabled) will block unsigned binaries. Building from source avoids download warnings, though Smart App Control still applies.
