# Windows Jarvis Setup Kit (Google Antigravity + MCP)

A verified, copy-pasteable Windows setup kit for turning **Google Antigravity** (App or CLI) into a hands-free **Jarvis** desktop assistant backed by `windows-mcp`, `computer-control-mcp`, and Arthur Agent skills.

> [!IMPORTANT]
> **Local Windows PC vs. Remote Cloud Agent**
> Desktop MCP servers (`windows-mcp`, `computer-control-mcp`, `oriel`, `desktop-control-nexus`) and `/voice live` run **locally on your Windows machine**, not inside a cloud/remote Linux agent session. Run these commands on your physical Windows PC.

---

## What Was Fixed From the Original Draft

| Area | Original Draft Issue | Verified Fix in This Kit |
|---|---|---|
| **Antigravity CLI Install** | `irm https://antigravity.google \| iex` (root HTML page, not a script, and concatenated on one line with `uv`) | `irm https://antigravity.google/cli/install.ps1 \| iex` |
| **Astral `uv` Install** | `irm https://astral.sh \| iex` (root HTML page, not the PowerShell installer) | `powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 \| iex"` |
| **Global Rules Path** | Mentioned `RULES.md` | Antigravity loads modular global rules with YAML frontmatter at `%USERPROFILE%\.gemini\config\rules\jarvis-windows.md` (or standalone always-on `%USERPROFILE%\.gemini\AGENTS.md` / `GEMINI.md`). |
| **MCP Config & Warmup** | No timeout override or cache warmup for `computer-control-mcp` (~70 MB first download) | Uses `%USERPROFILE%\.gemini\config\mcp_config.json` with `"timeoutSeconds": 300` (or `agy mcp add`) and pre-warms `uvx` caches first. |
| **Voice Mode Controls** | Mixed App and CLI shortcuts | **Antigravity CLI:** `F6` / `/voice live`, `F5` / `/voice dictate`, `/voice duplex on` (use headphones). **Antigravity App:** click **Start Voice mode** in empty composer, `Ctrl+M` dictation, `Alt+M` mute mic, `Alt+Shift+M` mute agent. |

---

## Option A: Automated Setup (Recommended)

After pulling `Arthur-agent` to your Windows PC (for example `C:\Users\leofr\OneDrive\Documents\Arthur Agent`), open **PowerShell** and run:

```powershell
cd "C:\Users\leofr\OneDrive\Documents\Arthur Agent\windows-jarvis-kit"
.\setup-windows-jarvis.ps1
```

Preview without making changes first:

```powershell
.\setup-windows-jarvis.ps1 -DryRun
```

What [`setup-windows-jarvis.ps1`](./setup-windows-jarvis.ps1) does:
1. Installs Astral `uv` (`uvx`) and Google Antigravity CLI (`agy`) if missing.
2. Backs up any existing `%USERPROFILE%\.gemini\config\mcp_config.json` and safely merges `windows-mcp` and `computer-control-mcp` (preserving your other servers and writing UTF-8 without BOM).
3. Installs [`jarvis-windows.md`](./jarvis-windows.md) into `%USERPROFILE%\.gemini\config\rules\jarvis-windows.md`.
4. Copies all Arthur Agent skill folders (`../skills/*/`) into `%USERPROFILE%\.gemini\config\skills\` so both Antigravity App and Antigravity CLI load them automatically.
5. Pre-warms `uvx windows-mcp --help` and `uvx computer-control-mcp@latest --help`.

Optional flags: `-SkipCliInstall`, `-SkipUvInstall`, `-SkipWarmup`, `-SkipSkillsSync`, `-DryRun`.

---

## Option B: Manual 4-Step Setup

### Step 1: Install Antigravity CLI and Astral `uv`

Run each command in PowerShell (separate lines), then **restart PowerShell**:

```powershell
irm https://antigravity.google/cli/install.ps1 | iex
powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
```

Pre-warm both MCP servers in your terminal so first-time dependency downloads finish cleanly:

```powershell
uvx windows-mcp --help
uvx computer-control-mcp@latest --help
```

### Step 2: Configure `mcp_config.json`

Edit `%USERPROFILE%\.gemini\config\mcp_config.json` (or in the Antigravity App: **Customizations -> Installed -> MCP Servers -> Copy Config File Path**) and paste [`mcp_config.json`](./mcp_config.json):

```json
{
  "mcpServers": {
    "windows-mcp": {
      "command": "uvx",
      "args": ["windows-mcp", "serve"],
      "timeoutSeconds": 300
    },
    "computer-control-mcp": {
      "command": "uvx",
      "args": ["computer-control-mcp@latest"],
      "timeoutSeconds": 300
    }
  }
}
```

Or register via the CLI directly:

```powershell
agy mcp add windows-mcp -- uvx windows-mcp serve
agy mcp add computer-control-mcp -- uvx computer-control-mcp@latest
agy mcp list
```

> Want `desktop-control-nexus`, `oriel`, or `whisper-mcp` too? See [`mcp_config.extended.json`](./mcp_config.extended.json) (optional servers are pre-populated with `"disabled": true` until you install their binaries/venvs).

### Step 3: Install the Global Jarvis Rule & Verify

Copy [`jarvis-windows.md`](./jarvis-windows.md) to `%USERPROFILE%\.gemini\config\rules\jarvis-windows.md` (it uses `trigger: always_on` frontmatter), then restart Antigravity and paste this prompt into your local chat:

```text
Verify that both windows-mcp and computer-control-mcp are connected and working by listing active Windows applications. Confirm that my global rule jarvis-windows.md is active so you operate as my Windows Jarvis assistant: prefer PowerShell/winget for fast system tasks, use windows-mcp for UI clicks and app navigation, and use computer-control-mcp for OCR/GPU screen reading when UI elements aren't exposed.
```

### Step 4: Autonomy & Hands-Free Voice Mode

- **Permissions:** In Antigravity Settings (or the composer permission selector), choose **Auto** or **Turbo** depending on how much unattended execution you want. Note that destructive commands (`rm`, `sudo`, force-push) still require screen confirmation even in voice mode.
- **Start Voice Mode:**
  - **Antigravity CLI:** Press **`F6`** (or run `/voice live`). Put on headphones and run `/voice duplex on` so you can interrupt Jarvis mid-sentence. (`F5` / `/voice dictate` starts dictation.)
  - **Antigravity App:** Click **Start Voice mode** in the empty message box (`Ctrl+M` for dictation, `Alt+M` to mute mic, `Alt+Shift+M` to mute Jarvis).

---

## Curated Reference Directory

### 1. Core Antigravity Tools & Docs
- [Google Antigravity Download](https://antigravity.google/download) — Windows desktop App, IDE, and CLI installers
- [Antigravity Voice Mode Docs](https://antigravity.google/docs/voice-mode/) — `/voice live` (`F6`), duplex voice, and dictation (`F5` / `Ctrl+M`)
- [Antigravity Settings Docs](https://antigravity.google/docs/settings/) — Permission presets (`Request Review`, `Auto`, `Turbo`) and preferences
- [Antigravity MCP Docs](https://antigravity.google/docs/mcp/) — `mcp_config.json`, `agy mcp`, lazy vs. eager loading, and timeouts
- [Antigravity Rules Docs](https://antigravity.google/docs/rules/) — `AGENTS.md`, `GEMINI.md`, and `~/.gemini/config/rules/*.md`
- [Google Antigravity SDK Overview](https://antigravity.google/docs/sdk/overview/) — Python SDK (`google-antigravity`)
- [Astral uv Documentation](https://docs.astral.sh/uv/) — `uv` and `uvx` package runner

### 2. Windows Desktop Control MCP Repos (With Local Skills)
- [CursorTouch/Windows-MCP](https://github.com/CursorTouch/Windows-MCP) -> Skill: [`windows-mcp`](../skills/windows-mcp/SKILL.md)
- [AB498/computer-control-mcp](https://github.com/AB498/computer-control-mcp) -> Skill: [`computer-control-mcp`](../skills/computer-control-mcp/SKILL.md)
- [isaiasmariano148-eng/DesktopControlNexus](https://github.com/isaiasmariano148-eng/DesktopControlNexus) -> Skill: [`desktop-control-nexus`](../skills/desktop-control-nexus/SKILL.md)
- [YordiLorenzo/oriel](https://github.com/YordiLorenzo/oriel) -> Skill: [`oriel`](../skills/oriel/SKILL.md)

### 3. Custom Voice & Agent Skills Repos (With Local Skills)
- [mcp-use/mcp-use-voice-assistant](https://github.com/mcp-use/mcp-use-voice-assistant) -> Skill: [`mcp-use-voice-assistant`](../skills/mcp-use-voice-assistant/SKILL.md)
- [GarfieldHuang/whisper-mcp](https://github.com/GarfieldHuang/whisper-mcp) -> Skill: [`whisper-mcp`](../skills/whisper-mcp/SKILL.md)
- [Antigravity GitHub Topic](https://github.com/topics/antigravity) — Community skills, plugins, and automation workflows
