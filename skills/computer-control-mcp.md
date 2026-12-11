---
name: computer-control-mcp
description: Cross-platform desktop automation MCP server using PyAutoGUI, RapidOCR, and ONNXRuntime for mouse/keyboard control, batched macros, screen text OCR with coordinates, Windows Graphics Capture (WGC) for GPU windows, and a click-through green activity overlay.
---

# computer-control-mcp

**Repository:** [AB498/computer-control-mcp](https://github.com/AB498/computer-control-mcp)

A cross-platform MCP server providing mouse, keyboard, window, screenshot, and RapidOCR capabilities via PyAutoGUI and ONNXRuntime with zero external runtime dependencies.

## When to Use

- Reading text and pixel coordinates from windows or canvases that do not expose UI Automation elements (games, custom renderers, remote viewers, legacy apps).
- Capturing GPU-accelerated windows (Electron apps, browsers with hardware acceleration, media players, OBS, Discord, CAD tools) via Windows Graphics Capture (`use_wgc=True`) instead of getting black GDI screenshots.
- Executing multi-step mouse/keyboard macros and curved pointer paths in a single `execute_actions` call without LLM round-trip latency.
- Pairing with `windows-mcp`: use `windows-mcp` first for native UIA element trees and structured clicks, and fall back to `computer-control-mcp` for OCR reading or GPU-accelerated windows.

## Quick Setup

### Recommended (`uvx`)

> **First-run warmup:** `uvx computer-control-mcp@latest` downloads ~70 MB of Python, RapidOCR, and ONNXRuntime dependencies on first launch. Run it once in a terminal beforehand so MCP client initialization does not time out.

```json
{
  "mcpServers": {
    "computer-control-mcp": {
      "command": "uvx",
      "args": ["computer-control-mcp@latest"],
      "timeoutSeconds": 300
    }
  }
}
```

### Global `pip` Install

```powershell
pip install computer-control-mcp
computer-control-mcp
```

## Complete Tool Reference

### Batch & Sequence Execution

- `execute_actions(actions: List[Dict[str, Any]], fail_fast: bool = True, failsafe: Optional[bool] = None)` — Execute multiple steps in one tool call without round-trip delays.

Supported action dictionaries:
- `move` / `move_mouse`: `{"type": "move", "x": 500, "y": 300, "duration": 0.0}`
- `move_rel`: `{"type": "move_rel", "x_offset": 50, "y_offset": -20}`
- `curve` / `move_curve`: `{"type": "curve", "points": [[x1, y1], [x2, y2]], "interval_ms": 5}`
- `click` / `click_screen`: `{"type": "click", "x": 500, "y": 300, "button": "left", "clicks": 1}`
- `double_click`: `{"type": "double_click", "x": 500, "y": 300}`
- `right_click`: `{"type": "right_click", "x": 500, "y": 300}`
- `mouse_down` / `mouse_up`: `{"type": "mouse_down", "button": "left"}`
- `drag` / `drag_mouse`: `{"type": "drag", "from_x": 100, "from_y": 100, "to_x": 400, "to_y": 400}`
- `scroll`: `{"type": "scroll", "clicks": -5}`
- `type` / `type_text`: `{"type": "type", "text": "Hello world"}`
- `press` / `press_keys`: `{"type": "press", "keys": "enter"}` or `{"type": "press", "keys": ["ctrl", "c"]}`
- `hotkey`: `{"type": "hotkey", "keys": ["ctrl", "shift", "p"]}`
- `key_down` / `key_up`: `{"type": "key_down", "key": "shift"}`
- `wait` / `sleep`: `{"type": "wait", "milliseconds": 250}` or `{"type": "wait", "seconds": 0.5}`
- `activate_window`: `{"type": "activate_window", "title_pattern": "Chrome"}`

### Mouse Control

- `click_screen(x: int, y: int)`
- `move_mouse(x: int, y: int)`
- `drag_mouse(from_x: int, from_y: int, to_x: int, to_y: int, duration: float = 0.5)`
- `mouse_down(button: str = "left")` — `'left'`, `'right'`, or `'middle'`
- `mouse_up(button: str = "left")` — `'left'`, `'right'`, or `'middle'`

### Keyboard Control

- `type_text(text: str)`
- `key_down(key: str)`
- `key_up(key: str)`
- `press_keys(keys: Union[str, List[Union[str, List[str]]]])` — supports single keys, sequences, and key combos

### Screen & Window Management

- `take_screenshot(title_pattern: str = None, use_regex: bool = False, threshold: int = 10, scale_percent_for_ocr: int = None, save_to_downloads: bool = False, use_wgc: bool = False)`
- `take_screenshot_with_ocr(title_pattern: str = None, use_regex: bool = False, threshold: int = 10, scale_percent_for_ocr: int = None, save_to_downloads: bool = False)` — extracts text and bounding coordinates using RapidOCR
- `get_screen_size()`
- `list_windows()`
- `activate_window(title_pattern: str, use_regex: bool = False, threshold: int = 60)`
- `wait_milliseconds(milliseconds: int)`

## Environment Variables

| Variable | Purpose | Example |
|---|---|---|
| `COMPUTER_CONTROL_MCP_SCREENSHOT_DIR` | Override default Downloads folder for saved screenshots | `C:\Users\You\Pictures\Screenshots` |
| `COMPUTER_CONTROL_MCP_OVERLAY` | Set `"0"` to disable the Windows green click-through activity border | `"0"` |
| `COMPUTER_CONTROL_MCP_OVERLAY_TEXT` | Customize the status card title shown on the activity overlay | `"Jarvis is working"` |
| `COMPUTER_CONTROL_MCP_WGC_PATTERNS` | Comma-separated window title patterns that automatically use Windows Graphics Capture | `"obs, discord, game, steam"` |

## Workflow Tips

1. **UIA first, OCR second:** Prefer `windows-mcp` for standard Windows apps and browser DOMs. Switch to `take_screenshot_with_ocr` when controls are unlabelled or rendered inside canvases.
2. **Avoid black screenshots:** Set `use_wgc=True` or configure `COMPUTER_CONTROL_MCP_WGC_PATTERNS` for Electron, Discord, OBS, or GPU-accelerated windows.
3. **Batch multi-step input:** Use `execute_actions` instead of multiple round-trip `move_mouse`/`click_screen`/`type_text` calls when filling non-UIA forms or dragging smoothly.
