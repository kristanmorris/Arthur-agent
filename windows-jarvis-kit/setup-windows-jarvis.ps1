<#
.SYNOPSIS
    Idempotent Windows setup script for Antigravity + Jarvis MCP servers, rules, and Arthur Agent skills.
.DESCRIPTION
    Compatible with both Windows PowerShell 5.1 and PowerShell 7+.
    Installs uv and Antigravity CLI (agy) if missing, safely merges windows-mcp and
    computer-control-mcp into %USERPROFILE%\.gemini\config\mcp_config.json, installs the
    jarvis-windows.md global rule, syncs Arthur-agent skills into %USERPROFILE%\.gemini\config\skills\,
    and optionally pre-warms uvx tool caches.
#>
[CmdletBinding()]
param(
    [switch]$SkipCliInstall,
    [switch]$SkipUvInstall,
    [switch]$SkipWarmup,
    [switch]$SkipSkillsSync,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Write-Info {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Cyan
}

function Write-Ok {
    param([string]$Message)
    Write-Host "[OK]   $Message" -ForegroundColor Green
}

function Write-Warn {
    param([string]$Message)
    Write-Host "[WARN] $Message" -ForegroundColor Yellow
}

function Add-PathIfPresent {
    param([string]$DirPath)
    if ([string]::IsNullOrWhiteSpace($DirPath)) { return }
    if (Test-Path -LiteralPath $DirPath -PathType Container) {
        $parts = @($env:PATH -split ';' | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
        if ($parts -notcontains $DirPath) {
            $env:PATH = "$DirPath;$env:PATH"
        }
    }
}

function ConvertTo-HashtableRecursive {
    param([Parameter(ValueFromPipeline = $true)]$InputObject)

    if ($null -eq $InputObject) {
        return $null
    }
    if ($InputObject -is [string] -or $InputObject -is [datetime] -or $InputObject.GetType().IsPrimitive -or $InputObject -is [decimal] -or $InputObject.GetType().IsValueType) {
        return $InputObject
    }
    if ($InputObject -is [System.Collections.IDictionary]) {
        $ordered = [ordered]@{}
        foreach ($key in $InputObject.Keys) {
            $ordered[$key] = ConvertTo-HashtableRecursive -InputObject $InputObject[$key]
        }
        return $ordered
    }
    if ($InputObject -is [System.Collections.IEnumerable]) {
        $list = New-Object System.Collections.ArrayList
        foreach ($item in $InputObject) {
            [void]$list.Add((ConvertTo-HashtableRecursive -InputObject $item))
        }
        return ,($list.ToArray())
    }
    if ($InputObject -is [System.Management.Automation.PSCustomObject]) {
        $ordered = [ordered]@{}
        foreach ($prop in $InputObject.PSObject.Properties) {
            $ordered[$prop.Name] = ConvertTo-HashtableRecursive -InputObject $prop.Value
        }
        return $ordered
    }
    return $InputObject
}

function Ensure-Directory {
    param([string]$DirPath)
    if (Test-Path -LiteralPath $DirPath -PathType Container) {
        return
    }
    if ($DryRun) {
        Write-Info "[DryRun] Would create directory: $DirPath"
    } else {
        New-Item -ItemType Directory -Path $DirPath -Force | Out-Null
        Write-Ok "Created directory: $DirPath"
    }
}

function Write-Utf8NoBom {
    param(
        [string]$FilePath,
        [string]$Content
    )
    if ($DryRun) {
        Write-Info "[DryRun] Would write UTF-8 (no BOM) file: $FilePath"
        return
    }
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($FilePath, $Content, $utf8NoBom)
}

Write-Host ""
Write-Host "=== Windows Jarvis Setup (Antigravity + Arthur Agent) ===" -ForegroundColor Magenta
if ($DryRun) {
    Write-Warn "DryRun mode is ON. No files or installations will be modified."
}

# Step 1: Ensure Astral uv / uvx is installed
Add-PathIfPresent "$env:USERPROFILE\.local\bin"
Add-PathIfPresent "$env:USERPROFILE\.cargo\bin"

$uvxCmd = Get-Command uvx -ErrorAction SilentlyContinue
if ($null -ne $uvxCmd) {
    Write-Ok "uvx found at: $($uvxCmd.Source)"
} elseif ($SkipUvInstall) {
    Write-Warn "uvx not found on PATH and -SkipUvInstall was specified."
} else {
    if ($DryRun) {
        Write-Info "[DryRun] Would install Astral uv via: powershell -ExecutionPolicy ByPass -c `"irm https://astral.sh/uv/install.ps1 | iex`""
    } else {
        Write-Info "Installing Astral uv (includes uvx)..."
        & powershell -NoProfile -ExecutionPolicy ByPass -Command "irm https://astral.sh/uv/install.ps1 | iex"
        Add-PathIfPresent "$env:USERPROFILE\.local\bin"
        Add-PathIfPresent "$env:USERPROFILE\.cargo\bin"
        $uvxCmd = Get-Command uvx -ErrorAction SilentlyContinue
        if ($null -ne $uvxCmd) {
            Write-Ok "uvx installed at: $($uvxCmd.Source)"
        } else {
            Write-Warn "uv installed, but uvx is not yet on this session's PATH. Restart your terminal after setup."
        }
    }
}

# Step 2: Ensure Antigravity CLI (agy) is installed
Add-PathIfPresent "$env:LOCALAPPDATA\Programs\antigravity-cli"
Add-PathIfPresent "$env:USERPROFILE\.local\bin"

$agyCmd = Get-Command agy -ErrorAction SilentlyContinue
if ($null -ne $agyCmd) {
    Write-Ok "Antigravity CLI (agy) found at: $($agyCmd.Source)"
} elseif ($SkipCliInstall) {
    Write-Warn "Antigravity CLI (agy) not found on PATH and -SkipCliInstall was specified."
} else {
    if ($DryRun) {
        Write-Info "[DryRun] Would install Antigravity CLI via: irm https://antigravity.google/cli/install.ps1 | iex"
    } else {
        Write-Info "Installing Google Antigravity CLI (agy)..."
        Invoke-Expression (Invoke-RestMethod -Uri "https://antigravity.google/cli/install.ps1")
        Add-PathIfPresent "$env:LOCALAPPDATA\Programs\antigravity-cli"
        Add-PathIfPresent "$env:USERPROFILE\.local\bin"
        $agyCmd = Get-Command agy -ErrorAction SilentlyContinue
        if ($null -ne $agyCmd) {
            Write-Ok "Antigravity CLI (agy) installed at: $($agyCmd.Source)"
        } else {
            Write-Warn "Antigravity CLI installed. Restart your terminal so 'agy' is recognized on PATH."
        }
    }
}

# Step 3: Ensure Antigravity config directories exist
$geminiConfigDir = Join-Path $env:USERPROFILE ".gemini\config"
$rulesDir = Join-Path $geminiConfigDir "rules"
$skillsTargetDir = Join-Path $geminiConfigDir "skills"

Ensure-Directory $geminiConfigDir
Ensure-Directory $rulesDir
Ensure-Directory $skillsTargetDir

# Step 4: Safely merge mcp_config.json
$kitMcpPath = Join-Path $PSScriptRoot "mcp_config.json"
$targetMcpPath = Join-Path $geminiConfigDir "mcp_config.json"

if (-not (Test-Path -LiteralPath $kitMcpPath -PathType Leaf)) {
    throw "Missing template file: $kitMcpPath"
}

$kitRaw = Get-Content -LiteralPath $kitMcpPath -Raw -Encoding UTF8
$kitObj = ConvertTo-HashtableRecursive -InputObject ($kitRaw | ConvertFrom-Json)

$mergedConfig = [ordered]@{}
if (Test-Path -LiteralPath $targetMcpPath -PathType Leaf) {
    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $backupMcpPath = "$targetMcpPath.bak-$timestamp"
    if ($DryRun) {
        Write-Info "[DryRun] Would back up existing mcp_config.json to: $backupMcpPath"
    } else {
        Copy-Item -LiteralPath $targetMcpPath -Destination $backupMcpPath -Force
        Write-Ok "Backed up existing mcp_config.json -> $backupMcpPath"
    }

    $existingRaw = Get-Content -LiteralPath $targetMcpPath -Raw -Encoding UTF8
    if (-not [string]::IsNullOrWhiteSpace($existingRaw)) {
        $existingParsed = ConvertTo-HashtableRecursive -InputObject ($existingRaw | ConvertFrom-Json)
        if ($existingParsed -is [System.Collections.IDictionary]) {
            $mergedConfig = $existingParsed
        }
    }
}

if (-not $mergedConfig.Contains("mcpServers") -or -not ($mergedConfig["mcpServers"] -is [System.Collections.IDictionary])) {
    $mergedConfig["mcpServers"] = [ordered]@{}
}

foreach ($serverName in $kitObj["mcpServers"].Keys) {
    $mergedConfig["mcpServers"][$serverName] = $kitObj["mcpServers"][$serverName]
    Write-Info "Configured MCP server entry: $serverName"
}

$mergedJson = ($mergedConfig | ConvertTo-Json -Depth 10) + "`n"
Write-Utf8NoBom -FilePath $targetMcpPath -Content $mergedJson
if (-not $DryRun) {
    Write-Ok "Updated MCP configuration: $targetMcpPath"
}

# Step 5: Install jarvis-windows.md global rule
$kitRulePath = Join-Path $PSScriptRoot "jarvis-windows.md"
$targetRulePath = Join-Path $rulesDir "jarvis-windows.md"

if (-not (Test-Path -LiteralPath $kitRulePath -PathType Leaf)) {
    throw "Missing rule file: $kitRulePath"
}

if (Test-Path -LiteralPath $targetRulePath -PathType Leaf) {
    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $backupRulePath = "$targetRulePath.bak-$timestamp"
    if ($DryRun) {
        Write-Info "[DryRun] Would back up existing rule to: $backupRulePath"
    } else {
        Copy-Item -LiteralPath $targetRulePath -Destination $backupRulePath -Force
        Write-Ok "Backed up existing rule -> $backupRulePath"
    }
}

if ($DryRun) {
    Write-Info "[DryRun] Would copy $kitRulePath -> $targetRulePath"
} else {
    Copy-Item -LiteralPath $kitRulePath -Destination $targetRulePath -Force
    Write-Ok "Installed global Jarvis rule: $targetRulePath"
}

# Step 6: Sync Arthur Agent skill folders into ~/.gemini/config/skills/
$repoSkillsDir = Join-Path (Split-Path -Parent $PSScriptRoot) "skills"
if ($SkipSkillsSync) {
    Write-Info "Skipping skills sync (-SkipSkillsSync specified)."
} elseif (-not (Test-Path -LiteralPath $repoSkillsDir -PathType Container)) {
    Write-Warn "Repo skills directory not found at: $repoSkillsDir (skipping skills sync)."
} else {
    $skillFolders = Get-ChildItem -LiteralPath $repoSkillsDir -Directory
    foreach ($folder in $skillFolders) {
        $skillMd = Join-Path $folder.FullName "SKILL.md"
        if (Test-Path -LiteralPath $skillMd -PathType Leaf) {
            $destSkillDir = Join-Path $skillsTargetDir $folder.Name
            if ($DryRun) {
                Write-Info "[DryRun] Would sync skill '$($folder.Name)' -> $destSkillDir"
            } else {
                Ensure-Directory $destSkillDir
                Copy-Item -Path (Join-Path $folder.FullName "*") -Destination $destSkillDir -Recurse -Force
                Write-Ok "Synced skill '$($folder.Name)' -> $destSkillDir"
            }
        }
    }
}

# Step 7: Pre-warm uvx caches for windows-mcp and computer-control-mcp
if ($SkipWarmup) {
    Write-Info "Skipping uvx pre-warmup (-SkipWarmup specified)."
} else {
    $uvxCmd = Get-Command uvx -ErrorAction SilentlyContinue
    if ($null -eq $uvxCmd) {
        Write-Warn "Skipping uvx warmup because uvx is not on PATH yet. Restart terminal and run 'uvx windows-mcp --help' and 'uvx computer-control-mcp@latest --help'."
    } elseif ($DryRun) {
        Write-Info "[DryRun] Would run 'uvx windows-mcp --help' and 'uvx computer-control-mcp@latest --help' to warm caches."
    } else {
        Write-Info "Pre-warming uvx cache for windows-mcp..."
        try {
            & uvx windows-mcp --help | Out-Null
            Write-Ok "windows-mcp cache warmed."
        } catch {
            Write-Warn "windows-mcp warmup failed: $($_.Exception.Message)"
        }

        Write-Info "Pre-warming uvx cache for computer-control-mcp@latest (~70 MB first download)..."
        try {
            & uvx computer-control-mcp@latest --help | Out-Null
            Write-Ok "computer-control-mcp cache warmed."
        } catch {
            Write-Warn "computer-control-mcp warmup failed: $($_.Exception.Message)"
        }
    }
}

Write-Host ""
Write-Host "=== Next Steps ===" -ForegroundColor Magenta
Write-Host "1. Restart your PowerShell window and restart the Antigravity App / CLI."
Write-Host "2. Verify MCP servers: run 'agy mcp list' in terminal, or '/mcp' inside Antigravity CLI."
Write-Host "3. Enable Auto or Turbo permissions in Antigravity Settings (or the composer permission picker)."
Write-Host "4. Start Voice Mode:"
Write-Host "   - Antigravity App: Click 'Start Voice mode' in the empty composer (Ctrl+M for dictation)."
Write-Host "   - Antigravity CLI: Press F6 (or run /voice live), put on headphones, and run /voice duplex on."
Write-Host ""
