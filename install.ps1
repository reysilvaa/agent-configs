# Multi-Agent Configuration Installer (Antigravity, OpenCode, Freebuff)
# Cross-platform: native Windows PowerShell (5.1+) atau pwsh di macOS/Linux.
# Path mengikuti konvensi yang sama dengan install.sh (HOME/XDG/HOME-aware).
[CmdletBinding()]
param (
    [bool]$Antigravity = $true,
    [bool]$OpenCode = $true,
    [bool]$Freebuff = $true,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$RemoteTmp = $null
if ($MyInvocation.MyCommand.Path) {
    $ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
} else {
    $RemoteTmp = Join-Path ([IO.Path]::GetTempPath()) "agent-configs-$(Get-Random)"
    New-Item -ItemType Directory -Path $RemoteTmp -Force | Out-Null
    Write-Host '[>] Downloading agent-configs from GitHub...' -ForegroundColor Cyan
    Invoke-WebRequest 'https://github.com/reysilvaa/agent-configs/archive/refs/heads/main.zip' -OutFile "$RemoteTmp.zip" -UseBasicParsing
    Expand-Archive "$RemoteTmp.zip" -DestinationPath $RemoteTmp -Force
    $ScriptDir = (Get-ChildItem $RemoteTmp -Directory | Select-Object -First 1).FullName
}
$Timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'

function Get-UserHome {
    if ($env:USERPROFILE -and (Test-Path -LiteralPath $env:USERPROFILE)) { return $env:USERPROFILE }
    if ($env:HOME -and (Test-Path -LiteralPath $env:HOME)) { return $env:HOME }
    $fallback = [Environment]::GetFolderPath('UserProfile')
    if ($fallback) { return $fallback }
    throw 'Cannot resolve user home directory — set HOME or USERPROFILE'
}

$UserHome = Get-UserHome
# Windows: env:OS == "Windows_NT" (PS 5.1 & Core). macOS/Linux (pwsh): pakai $IsWindows.
$IsWindowsLike = $false
if ($env:OS -like 'Windows*') { $IsWindowsLike = $true }
elseif ($IsWindows) { $IsWindowsLike = $true }

# Mirror install.sh path resolution
$GeminiHome = if ($env:GEMINI_HOME) { $env:GEMINI_HOME } else { Join-Path $UserHome '.gemini' }
$ConfigHome = Join-Path $GeminiHome 'config'
$OcBase = if ($env:XDG_CONFIG_HOME) { $env:XDG_CONFIG_HOME } else { Join-Path $UserHome '.config' }
$OcHome = Join-Path $OcBase 'opencode'
$OcPlugins = Join-Path $OcHome 'plugins'
$FbHome = Join-Path $UserHome '.freebuff'
$AgentsMcp = Join-Path $UserHome '.agents/mcp.json'
$WrapperDest = if ($env:LEAN_CTX_INSTALL_DIR) { $env:LEAN_CTX_INSTALL_DIR } else { Join-Path $UserHome '.local/bin' }

Write-Host '==================================================' -ForegroundColor Cyan
Write-Host '   Unified AI Agent Configuration Installer       ' -ForegroundColor Cyan
Write-Host "   Home: $UserHome" -ForegroundColor Cyan
Write-Host '   (Antigravity + OpenCode + Freebuff)            ' -ForegroundColor Cyan
Write-Host '==================================================' -ForegroundColor Cyan

# --- 1. Antigravity ---
if ($Antigravity) {
    Write-Host "`n[>] Setting up Antigravity / Gemini IDE..." -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $ConfigHome -Force | Out-Null

    if (Test-Path $ConfigHome) {
        $BackupDir = Join-Path $GeminiHome ('backup-' + $Timestamp)
        Copy-Item -Path $ConfigHome -Destination $BackupDir -Recurse -Force
        Write-Host "[+] Backed up existing config to $BackupDir" -ForegroundColor Gray
        Get-ChildItem -Path $GeminiHome -Directory -Filter 'backup-*' |
            Sort-Object LastWriteTime -Descending |
            Select-Object -Skip 2 |
            Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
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

    # Fetch latest upstream plugins in parallel
    $Upstreams = @(
        @{ Name = 'ponytail'; Repo = 'DietrichGebert/ponytail'; Dirs = @('skills', 'rules') },
        @{ Name = 'lean-ctx'; Repo = 'yvgude/lean-ctx'; Dirs = @('hooks') },
        @{ Name = 'modern-web-guidance-plugin'; Repo = 'GoogleChrome/modern-web-guidance'; Dirs = @('skills') },
        @{ Name = 'agy-fast'; Repo = 'INK-Q/agy-fast'; Dirs = @('rules', 'skills') }
    )
    $Jobs = foreach ($u in $Upstreams) {
        Start-Job -ArgumentList $u, $ConfigHome -ScriptBlock {
            param($u, $ConfigHome)
            try {
                $rel = Invoke-RestMethod "https://api.github.com/repos/$($u.Repo)/releases/latest" -Headers @{ 'User-Agent' = 'agent-config-install' } -ErrorAction Stop
                $tmp = Join-Path ([IO.Path]::GetTempPath()) "up-$($u.Name)-$(Get-Random)"
                New-Item -ItemType Directory -Path $tmp -Force | Out-Null
                Invoke-WebRequest $rel.zipball_url -OutFile "$tmp.zip" -UseBasicParsing
                Expand-Archive "$tmp.zip" -DestinationPath $tmp -Force
                $srcRoot = (Get-ChildItem $tmp -Directory | Select-Object -First 1).FullName
                foreach ($sub in $u.Dirs) {
                    $s = Join-Path $srcRoot $sub
                    $t = Join-Path $ConfigHome ("plugins/$($u.Name)/$sub")
                    if (Test-Path $s) {
                        if (Test-Path $t) { Remove-Item $t -Recurse -Force }
                        Copy-Item $s $t -Recurse -Force
                    }
                }
                Remove-Item "$tmp.zip", $tmp -Recurse -Force -ErrorAction SilentlyContinue
                "[✓] $($u.Name) synced to latest ($($rel.tag_name))"
            } catch {
                "[-] $($u.Name) upstream check skipped (offline/rate-limit)"
            }
        }
    }
    $Jobs | Wait-Job | Receive-Job | ForEach-Object {
        $c = if ($_ -like '[✓]*') { 'Green' } else { 'DarkGray' }
        Write-Host $_ -ForegroundColor $c
    }
    $Jobs | Remove-Job -Force

    # mcp_config.json contains credential placeholders -> only install when missing (or -Force)
    $TargetMcp = Join-Path $ConfigHome 'mcp_config.json'
    $SrcMcp = Join-Path $ScriptDir 'antigravity/config/mcp_config.json'
    if ((-not (Test-Path $TargetMcp)) -or $Force) {
        Copy-Item -Path $SrcMcp -Destination $TargetMcp -Force
        Write-Host '[✓] Antigravity mcp_config.json installed (isi placeholder YOUR_*)' -ForegroundColor Green
    } else {
        Write-Host '[–] Antigravity mcp_config.json exists — skipped (use -Force to overwrite)' -ForegroundColor Gray
    }
}

# --- 2. OpenCode ---
if ($OpenCode) {
    Write-Host "`n[>] Setting up OpenCode..." -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $OcPlugins -Force | Out-Null

    foreach ($f in @('AGENTS.md', 'prompt.md', 'tui.json')) {
        $Src = Join-Path $ScriptDir ('opencode/' + $f)
        if (Test-Path $Src) {
            Copy-Item -Path $Src -Destination (Join-Path $OcHome $f) -Force
            Write-Host "[✓] OpenCode $f installed" -ForegroundColor Green
        }
    }

    # opencode.json holds credential placeholders -> only install when missing (or -Force)
    $TargetOcJson = Join-Path $OcHome 'opencode.json'
    $SrcOcJson = Join-Path $ScriptDir 'opencode/opencode.json'
    if ((-not (Test-Path $TargetOcJson)) -or $Force) {
        Copy-Item -Path $SrcOcJson -Destination $TargetOcJson -Force
        Write-Host '[✓] OpenCode opencode.json installed (isi placeholder YOUR_B_AI_API_KEY)' -ForegroundColor Green
    } else {
        Write-Host '[–] OpenCode opencode.json exists — skipped (use -Force to overwrite)' -ForegroundColor Gray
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
    New-Item -ItemType Directory -Path $FbHome -Force | Out-Null

    $SrcFbAgents = Join-Path $ScriptDir 'freebuff/AGENTS.md'
    if (Test-Path $SrcFbAgents) {
        Copy-Item -Path $SrcFbAgents -Destination (Join-Path $FbHome 'AGENTS.md') -Force
        Write-Host '[✓] Freebuff AGENTS.md installed' -ForegroundColor Green
    }

    # mcp.json adalah registri approval per-mesin -> hanya install saat belum ada (atau -Force)
    $TargetFbMcp = Join-Path $FbHome 'mcp.json'
    $SrcFbMcp = Join-Path $ScriptDir 'freebuff/mcp.json'
    if ((-not (Test-Path $TargetFbMcp)) -or $Force) {
        Copy-Item -Path $SrcFbMcp -Destination $TargetFbMcp -Force
        Write-Host '[✓] Freebuff mcp.json installed' -ForegroundColor Green
    } else {
        Write-Host '[–] Freebuff mcp.json exists — skipped (use -Force to overwrite)' -ForegroundColor Gray
    }
}

# --- 4. Universal Lean-CTX MCP Wrapper (paritas dgn install.sh) ---
if ($Freebuff) {
    Write-Host "`n[>] Deploying Universal Lean-CTX MCP Wrapper..." -ForegroundColor Yellow
    $WrapperSrc = Join-Path $ScriptDir 'tools/lean-ctx-mcp'
    $WrapperSh = Join-Path $WrapperSrc 'lean-ctx-mcp.sh'
    if (Test-Path $WrapperSh) {
        New-Item -ItemType Directory -Path $WrapperDest -Force | Out-Null
        Copy-Item -Path $WrapperSh -Destination $WrapperDest -Force
        if ($IsWindowsLike) {
            Copy-Item -Path (Join-Path $WrapperSrc 'lean-ctx-mcp.cmd') -Destination $WrapperDest -Force
        } else {
            try { & chmod +x (Join-Path $WrapperDest 'lean-ctx-mcp.sh') 2>$null | Out-Null } catch { }
        }
        Write-Host "[✓] Wrapper deployed to $WrapperDest" -ForegroundColor Green

        # Patch ~/.agents/mcp.json: lean-ctx -> wrapper (idempotent, backup dulu)
        if ($IsWindowsLike) {
            $wrapperFile = Join-Path $WrapperDest 'lean-ctx-mcp.cmd'
            $launch = [ordered]@{ command = 'cmd.exe'; args = @('/d', '/s', '/c', $wrapperFile) }
        } else {
            $wrapperFile = Join-Path $WrapperDest 'lean-ctx-mcp.sh'
            $launch = [ordered]@{ command = 'bash'; args = @($wrapperFile) }
        }
        $BackupMcp = $null
        if (Test-Path $AgentsMcp) {
            $BackupMcp = "$AgentsMcp.bak-$Timestamp"
            Copy-Item -Path $AgentsMcp -Destination $BackupMcp -Force
            try {
                $json = Get-Content -Raw -Path $AgentsMcp | ConvertFrom-Json
                $servers = $json.mcpServers
                $hasLeanCtx = ($null -ne $servers) -and ($servers.PSObject.Properties.Name -contains 'lean-ctx')
                if ($hasLeanCtx) {
                    $alreadyPatched = $false
                    $leanCtxArgs = $servers.'lean-ctx'.args
                    if ($null -ne $leanCtxArgs) {
                        foreach ($a in $leanCtxArgs) { if ($a -like '*lean-ctx-mcp*') { $alreadyPatched = $true } }
                    }
                    if ($alreadyPatched) {
                        Write-Host '[–] ~/.agents/mcp.json lean-ctx entry already uses the wrapper — skipped' -ForegroundColor Gray
                    } else {
                        $servers.'lean-ctx' = $launch
                        $json | ConvertTo-Json -Depth 20 | Set-Content -Path $AgentsMcp -Encoding UTF8
                        Write-Host "[✓] lean-ctx entry patched in $AgentsMcp (backup: $BackupMcp)" -ForegroundColor Green
                        Write-Host "  Rollback: restore $AgentsMcp dari $BackupMcp lalu 'lean-ctx config set allow_auto_reroot false'" -ForegroundColor Gray
                    }
                } else {
                    Write-Host "[–] No 'lean-ctx' entry in $AgentsMcp — nothing to patch" -ForegroundColor Gray
                }
            } catch {
                Write-Host "[!] Failed to patch $AgentsMcp : $_" -ForegroundColor Red
            }
        } else {
            Write-Host "[–] $AgentsMcp not found — wrapper installed, launch entry belum dipatch" -ForegroundColor Gray
        }

        # Safety net: allow_auto_reroot (opsional, kalau CLI lean-ctx tersedia)
        try {
            & lean-ctx config set allow_auto_reroot true 2>$null | Out-Null
            Write-Host '[✓] lean-ctx allow_auto_reroot enabled' -ForegroundColor Green
        } catch {
            Write-Host '[–] lean-ctx CLI tidak ditemukan di PATH — skip allow_auto_reroot' -ForegroundColor Gray
        }

        Write-Host "`n  Next: restart client MCP lalu re-approve lean-ctx (launch hash berubah)."
        Write-Host "  Verifikasi: & '$wrapperFile' --print-root ; & '$wrapperFile' --print-bin"
    } else {
        Write-Host '[–] tools/lean-ctx-mcp not found — wrapper deployment skipped' -ForegroundColor Gray
    }
}

Write-Host '==================================================' -ForegroundColor Cyan
Write-Host ' Setup Completed Successfully!                    ' -ForegroundColor Green
Write-Host '==================================================' -ForegroundColor Cyan
