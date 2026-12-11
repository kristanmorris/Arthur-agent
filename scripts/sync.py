#!/usr/bin/env python3
"""Sync Arthur Agent skills and setup kits to both GitHub and Google Drive."""

import json
import shutil
import subprocess
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
SKILLS_DIR = REPO_ROOT / "skills"
KIT_DIR = REPO_ROOT / "windows-jarvis-kit"
README_FILE = REPO_ROOT / "README.md"
DRIVE_PARENT_ID = "1uVED57vXArnlSPRRggbyx2PHFZo0KP3t"  # Arthur Agent Skills folder
FOLDER_MIME = "application/vnd.google-apps.folder"


def run(args: list[str], cwd: Path = REPO_ROOT, check: bool = True) -> str:
    """Run command without shell interpolation and return stdout."""
    res = subprocess.run(
        args,
        cwd=cwd,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
    )
    if check and res.returncode != 0:
        cmd_str = " ".join(args)
        print(f"Error running: {cmd_str}\nSTDERR: {res.stderr}\nSTDOUT: {res.stdout}")
        sys.exit(res.returncode)
    return res.stdout.strip()


def parse_frontmatter(skill_file: Path) -> dict:
    """Extract frontmatter name and description from SKILL.md."""
    text = skill_file.read_text(encoding="utf-8")
    default_name = skill_file.stem if skill_file.name != "SKILL.md" else skill_file.parent.name
    meta = {"name": default_name, "description": ""}
    if text.startswith("---"):
        parts = text.split("---", 2)
        if len(parts) >= 3:
            for line in parts[1].strip().splitlines():
                if line.startswith("name:"):
                    meta["name"] = line.split("name:", 1)[1].strip().strip("\"'")
                elif line.startswith("description:"):
                    meta["description"] = line.split("description:", 1)[1].strip().strip("\"'")
    return meta


def discover_skills() -> list[dict]:
    """Discover skills cleanly, keeping flat Obsidian mirrors synced with SKILL.md."""
    skills_by_name: dict[str, dict] = {}
    if not SKILLS_DIR.exists():
        return []

    # Canonical skill directories (<name>/SKILL.md)
    for item in sorted(SKILLS_DIR.iterdir()):
        if not item.is_dir():
            continue
        skill_md = item / "SKILL.md"
        if not skill_md.exists():
            continue

        meta = parse_frontmatter(skill_md)
        name = meta["name"] or item.name

        mirror_md = SKILLS_DIR / f"{name}.md"
        canonical_text = skill_md.read_text(encoding="utf-8")
        if not mirror_md.exists() or mirror_md.read_text(encoding="utf-8") != canonical_text:
            mirror_md.write_text(canonical_text, encoding="utf-8")

        skills_by_name[name] = {
            "name": name,
            "description": meta["description"],
            "path": skill_md,
            "obsidian_path": mirror_md,
            "has_dir": True,
        }

    # Standalone .md skills that don't have a directory
    for item in sorted(SKILLS_DIR.iterdir()):
        if not item.is_file() or not item.name.endswith(".md"):
            continue
        meta = parse_frontmatter(item)
        name = meta["name"] or item.stem
        if name in skills_by_name:
            continue
        skills_by_name[name] = {
            "name": name,
            "description": meta["description"],
            "path": item,
            "obsidian_path": item,
            "has_dir": False,
        }

    return [skills_by_name[k] for k in sorted(skills_by_name.keys(), key=str.lower)]


def update_readme(skills: list[dict]) -> None:
    """Update skills table and setup kit section in README.md."""
    table_rows = []
    for s in skills:
        name = s["name"]
        desc = s["description"] or "Custom skill"
        if s["has_dir"]:
            links = f"[SKILL.md](./skills/{name}/SKILL.md) · [{name}.md](./skills/{name}.md)"
        else:
            links = f"[{name}.md](./skills/{name}.md)"
        table_rows.append(f"| `{name}` | {links} | {desc} | Active |")

    rows_text = "\n".join(table_rows)
    content = f"""# Arthur Agent

A centralized repository for Arthur Agent skills, configurations, and automation workflows.

## Skills Directory

All skills are stored under [`skills/`](./skills) with standard `SKILL.md` definitions and flat Obsidian notes:

| Skill | Files | Description | Status |
|---|---|---|---|
{rows_text}

## Windows Jarvis Setup Kit

Ready-to-run Windows setup for Google Antigravity + desktop/voice MCP servers under [`windows-jarvis-kit/`](./windows-jarvis-kit/README.md):

- [Setup Guide & Reference Directory](./windows-jarvis-kit/README.md)
- [Automated PowerShell Setup (`setup-windows-jarvis.ps1`)](./windows-jarvis-kit/setup-windows-jarvis.ps1)
- [Core MCP Config (`mcp_config.json`)](./windows-jarvis-kit/mcp_config.json)
- [Global Always-On Rule (`jarvis-windows.md`)](./windows-jarvis-kit/jarvis-windows.md)

## Storage & Synchronization

Arthur Agent synchronizes skills and setup kits across two main locations:
1. **GitHub Repository**: [`kristanmorris/Arthur-agent`](https://github.com/kristanmorris/Arthur-agent)
2. **Google Drive Folder**: `Arthur Agent Skills` (`{DRIVE_PARENT_ID}`)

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
"""
    README_FILE.write_text(content, encoding="utf-8")
    print("✓ Updated README.md")


def sync_github(commit_msg: str) -> None:
    """Commit and push changes to GitHub."""
    print("→ Syncing to GitHub...")
    run(["git", "add", "."])
    status = run(["git", "status", "--porcelain"])
    if status:
        run(["git", "commit", "-m", commit_msg])
        print(f"✓ Committed: {commit_msg}")
    else:
        print("ℹ No changes to commit in git.")

    run(["git", "push", "-u", "origin", "main"], check=True)
    print("✓ Pushed to GitHub (kristanmorris/Arthur-agent:main)")


def _list_drive_folder(folder_id: str) -> list[dict]:
    raw_json = run(["gdrive", "readonly", "ls", folder_id, "--json"])
    if not raw_json:
        return []
    return json.loads(raw_json)


def _upsert_drive_file(local_path: Path, remote_name: str, parent_id: str, file_lookup: dict[str, str]) -> None:
    if remote_name in file_lookup:
        file_id = file_lookup[remote_name]
        run(["gdrive", "mutate", "update", file_id, str(local_path)])
        print(f"✓ Updated {remote_name} on Drive (ID: {file_id})")
    else:
        out = run(["gdrive", "mutate", "upload", str(local_path), "--parent", parent_id])
        print(f"✓ Uploaded {remote_name} to Drive: {out}")


def sync_drive(skills: list[dict]) -> None:
    """Sync skills, README, and windows-jarvis-kit to Google Drive."""
    print("→ Syncing to Google Drive...")
    drive_items = _list_drive_folder(DRIVE_PARENT_ID)
    file_lookup = {
        item["name"]: item["id"]
        for item in drive_items
        if item.get("name") and item.get("id") and item.get("mimeType") != FOLDER_MIME
    }
    folder_lookup = {
        item["name"]: item["id"]
        for item in drive_items
        if item.get("name") and item.get("id") and item.get("mimeType") == FOLDER_MIME
    }

    tmp_dir = Path("/tmp/arthur_skills_sync")
    tmp_dir.mkdir(parents=True, exist_ok=True)

    # 1. Sync individual skill markdown files
    for s in skills:
        name = s["name"]
        target_name = f"{name}.md"
        staged_path = tmp_dir / target_name
        shutil.copy2(s["path"], staged_path)
        _upsert_drive_file(staged_path, target_name, DRIVE_PARENT_ID, file_lookup)

    # 2. Sync README.md
    readme_staged = tmp_dir / "README.md"
    shutil.copy2(README_FILE, readme_staged)
    _upsert_drive_file(readme_staged, "README.md", DRIVE_PARENT_ID, file_lookup)

    # 3. Sync windows-jarvis-kit subfolder
    if KIT_DIR.exists():
        kit_folder_name = KIT_DIR.name
        subfolder_id = folder_lookup.get(kit_folder_name)
        if not subfolder_id:
            run(["gdrive", "mutate", "mkdir", kit_folder_name, "--parent", DRIVE_PARENT_ID])
            refreshed = _list_drive_folder(DRIVE_PARENT_ID)
            for item in refreshed:
                if item.get("name") == kit_folder_name and item.get("mimeType") == FOLDER_MIME:
                    subfolder_id = item["id"]
                    break
            if not subfolder_id:
                print(f"Error: Created folder '{kit_folder_name}' but could not resolve its Drive ID.")
                sys.exit(1)
            print(f"✓ Created Drive subfolder '{kit_folder_name}' (ID: {subfolder_id})")

        sub_items = _list_drive_folder(subfolder_id)
        sub_lookup = {
            item["name"]: item["id"]
            for item in sub_items
            if item.get("name") and item.get("id") and item.get("mimeType") != FOLDER_MIME
        }

        for kit_file in sorted(KIT_DIR.iterdir()):
            if kit_file.is_file():
                _upsert_drive_file(kit_file, kit_file.name, subfolder_id, sub_lookup)


def main() -> None:
    commit_msg = sys.argv[1] if len(sys.argv) > 1 else "feat(skills): update skills library"
    skills = discover_skills()
    print(f"Discovered {len(skills)} skill(s): {[s['name'] for s in skills]}")
    update_readme(skills)
    sync_github(commit_msg)
    sync_drive(skills)
    print("\nAll skills and setup kits synchronized successfully to GitHub and Google Drive!")


if __name__ == "__main__":
    main()
