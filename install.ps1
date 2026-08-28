# Multi-Agent Configuration Installer (Antigravity, OpenCode, Freebuff)
[CmdletBinding()]
param (
    [switch]$Antigravity = $true,
    [switch]$OpenCode = $true,
    [switch]$Freebuff = $true,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$Timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'

Write-Host '==================================================' -ForegroundColor Cyan
Write-Host '   Unified AI Agent Configuration Installer       ' -ForegroundColor Cyan
Write-Host '   (Antigravity + OpenCode + Freebuff)            ' -ForegroundColor Cyan
Write-Host '==================================================' -ForegroundColor Cyan

# --- 1. Antigravity ---
if ($Antigravity) {
    Write-Host "`n[>] Setting up Antigravity / Gemini IDE..." -ForegroundColor Yellow
    $GeminiHome = Join-Path $env:USERPROFILE '.gemini'
    $ConfigHome = Join-Path $GeminiHome 'config'
    New-Item -ItemType Directory -Path $ConfigHome -Force | Out-Null

    if (Test-Path $ConfigHome) {
        $BackupDir = Join-Path $GeminiHome ('backup-' + $Timestamp)
        Copy-Item -Path $ConfigHome -Destination $BackupDir -Recurse -Force
        Write-Host "[+] Backed up existing config to $BackupDir" -ForegroundColor Gray
    }

    Copy-Item -Path (Join-Path $ScriptDir 'antigravity/GEMINI.md') -Destination (Join-Path $GeminiHome 'GEMINI.md') -Force
    Copy-Item -Path (Join-Path $ScriptDir 'antigravity/AGENTS.md') -Destination (Join-Path $ConfigHome 'AGENTS.md') -Force

    $Dirs = @('rules', 'plugins', 'skills', 'workflows', 'global_workflows')
    foreach ($d in $Dirs) {
        $Src = Join-Path $ScriptDir ('antigravity/config/' + $d)
        $Dst = Join-Path $ConfigHome $d
        if (Test-Path $Src) {
            New-Item -ItemType Directory -Path $Dst -Force | Out-Null
            Copy-Item -Path ($Src + '/*') -Destination $Dst -Recurse -Force
            Write-Host "[✓] Antigravity config/$d installed" -ForegroundColor Green
        }
    }

    $TargetMcp = Join-Path $ConfigHome 'mcp_config.json'
    if ((-not (Test-Path $TargetMcp)) -or $Force) {
        Copy-Item -Path (Join-Path $ScriptDir 'antigravity/config/mcp_config.json') -Destination $TargetMcp -Force
        Write-Host '[✓] Antigravity mcp_config.json installed' -ForegroundColor Green
    }
}

# --- 2. OpenCode ---
if ($OpenCode) {
    Write-Host "`n[>] Setting up OpenCode..." -ForegroundColor Yellow
    $OcHome = Join-Path $env:USERPROFILE '.config/opencode'
    $OcPlugins = Join-Path $OcHome 'plugins'
    New-Item -ItemType Directory -Path $OcPlugins -Force | Out-Null

    foreach ($f in @('AGENTS.md', 'prompt.md', 'tui.json', 'opencode.json')) {
        $Src = Join-Path $ScriptDir ('opencode/' + $f)
        if (Test-Path $Src) {
            Copy-Item -Path $Src -Destination (Join-Path $OcHome $f) -Force
            Write-Host "[✓] OpenCode $f installed" -ForegroundColor Green
        }
    }

    $SrcPlugins = Join-Path $ScriptDir 'opencode/plugins'
    if (Test-Path $SrcPlugins) {
        Copy-Item -Path ($SrcPlugins + '/*') -Destination $OcPlugins -Recurse -Force
        Write-Host '[✓] OpenCode plugins installed' -ForegroundColor Green
    }
}

# --- 3. Freebuff ---
if ($Freebuff) {
    Write-Host "`n[>] Setting up Freebuff..." -ForegroundColor Yellow
    $FbHome = Join-Path $env:USERPROFILE '.freebuff'
    New-Item -ItemType Directory -Path $FbHome -Force | Out-Null

    $TargetFbMcp = Join-Path $FbHome 'mcp.json'
    if ((-not (Test-Path $TargetFbMcp)) -or $Force) {
        Copy-Item -Path (Join-Path $ScriptDir 'freebuff/mcp.json') -Destination $TargetFbMcp -Force
        Write-Host '[✓] Freebuff mcp.json installed' -ForegroundColor Green
    }
}

Write-Host '==================================================' -ForegroundColor Cyan
Write-Host ' Setup Completed Successfully!                    ' -ForegroundColor Green
Write-Host '==================================================' -ForegroundColor Cyan
