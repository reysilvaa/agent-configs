#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" 2>/dev/null && pwd || true)"
REMOTE_TMP=""
if [ -z "$SCRIPT_DIR" ] || [ ! -d "$SCRIPT_DIR/antigravity" ]; then
  REMOTE_TMP="$(mktemp -d)"
  trap 'rm -rf "$REMOTE_TMP"' EXIT
  echo "[>] Downloading agent-configs from GitHub..."
  curl -fsSL "https://github.com/reysilvaa/agent-configs/archive/refs/heads/main.tar.gz" | tar -xz -C "$REMOTE_TMP"
  SCRIPT_DIR="$(find "$REMOTE_TMP" -mindepth 1 -maxdepth 1 -type d | head -1)"
fi
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
FORCE=0

for arg in "$@"; do
  case "$arg" in
    -f|--force) FORCE=1 ;;
    -h|--help)
      echo "Usage: install.sh [-f|--force]"
      echo "  -f, --force  overwrite files that already exist (default: skip files holding"
      echo "               credential placeholders so local edits are preserved)"
      exit 0 ;;
    *)
      echo "Unknown argument: $arg (supported: -f/--force)" >&2
      exit 1 ;;
  esac
done

# Platform Detection (Windows / Git Bash / macOS / Linux)
case "$(uname -s)" in
  CYGWIN*|MINGW*|MSYS*) OS="windows" ;;
  Darwin*)              OS="macos" ;;
  Linux*)               OS="linux" ;;
  *)                    OS="unknown" ;;
esac

echo "=================================================="
echo "   Unified AI Agent Configuration Installer       "
echo "   Platform: $OS                                  "
echo "=================================================="

# 1. Antigravity / Gemini IDE
echo -e "\n[>] Setting up Antigravity / Gemini IDE..."
GEMINI_HOME="${GEMINI_HOME:-$HOME/.gemini}"
CONFIG_HOME="$GEMINI_HOME/config"
mkdir -p "$CONFIG_HOME"

if [ -d "$CONFIG_HOME" ] && [ "$(ls -A "$CONFIG_HOME" 2>/dev/null)" ]; then
  BACKUP_DIR="$GEMINI_HOME/backup-$TIMESTAMP"
  mkdir -p "$BACKUP_DIR"
  cp -r "$CONFIG_HOME"/* "$BACKUP_DIR/" 2>/dev/null || true
  echo "    Backed up existing config to $BACKUP_DIR"
  ls -1dt "$GEMINI_HOME"/backup-* 2>/dev/null | tail -n +3 | xargs -r rm -rf
fi

[ -f "$SCRIPT_DIR/antigravity/GEMINI.md" ] && cp "$SCRIPT_DIR/antigravity/GEMINI.md" "$GEMINI_HOME/GEMINI.md"
[ -f "$SCRIPT_DIR/antigravity/AGENTS.md" ] && cp "$SCRIPT_DIR/antigravity/AGENTS.md" "$CONFIG_HOME/AGENTS.md"

for d in rules plugins skills workflows global_workflows; do
  if [ -d "$SCRIPT_DIR/antigravity/config/$d" ]; then
    mkdir -p "$CONFIG_HOME/$d"
    cp -r "$SCRIPT_DIR/antigravity/config/$d/"* "$CONFIG_HOME/$d/" 2>/dev/null || true
    echo "    [✓] Antigravity config/$d installed"
  fi
done

# Fetch latest upstream plugins in parallel
if command -v curl >/dev/null 2>&1 && command -v tar >/dev/null 2>&1; then
  for spec in "ponytail|DietrichGebert/ponytail|skills rules" "lean-ctx|yvgude/lean-ctx|hooks" "modern-web-guidance-plugin|GoogleChrome/modern-web-guidance|skills" "agy-fast|INK-Q/agy-fast|rules skills"; do
    (
      IFS='|' read -r pname prepo pdirs <<< "$spec"
      tag="$(curl -fsSL "https://api.github.com/repos/$prepo/releases/latest" 2>/dev/null | sed -n 's/.*"tag_name":[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)"
      if [ -n "$tag" ]; then
        tmp="$(mktemp -d)"
        if curl -fsSL "https://api.github.com/repos/$prepo/tarball/$tag" | tar -xz -C "$tmp" 2>/dev/null; then
          sroot="$(find "$tmp" -mindepth 1 -maxdepth 1 -type d | head -1)"
          for sub in $pdirs; do
            if [ -d "$sroot/$sub" ]; then
              rm -rf "$CONFIG_HOME/plugins/$pname/$sub"
              mkdir -p "$CONFIG_HOME/plugins/$pname"
              cp -r "$sroot/$sub" "$CONFIG_HOME/plugins/$pname/$sub"
            fi
          done
          echo "    [✓] $pname synced to latest ($tag)"
        fi
        rm -rf "$tmp"
      fi
    ) &
  done
  wait
fi

# mcp_config.json contains credential placeholders -> only install when missing (or --force)
if [ -f "$SCRIPT_DIR/antigravity/config/mcp_config.json" ] && { [ "$FORCE" = "1" ] || [ ! -f "$CONFIG_HOME/mcp_config.json" ]; }; then
  cp "$SCRIPT_DIR/antigravity/config/mcp_config.json" "$CONFIG_HOME/mcp_config.json"
  echo "    [✓] Antigravity mcp_config.json installed (isi placeholder YOUR_*)"
else
  echo "    [–] Antigravity mcp_config.json exists — skipped (use --force to overwrite)"
fi

# 2. OpenCode
echo -e "\n[>] Setting up OpenCode..."
OC_HOME="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
mkdir -p "$OC_HOME/plugins"

for f in AGENTS.md prompt.md tui.json; do
  if [ -f "$SCRIPT_DIR/opencode/$f" ]; then
    cp "$SCRIPT_DIR/opencode/$f" "$OC_HOME/$f"
    echo "    [✓] OpenCode $f installed"
  fi
done

# opencode.json holds credential placeholders -> only install when missing (or --force)
if [ -f "$SCRIPT_DIR/opencode/opencode.json" ] && { [ "$FORCE" = "1" ] || [ ! -f "$OC_HOME/opencode.json" ]; }; then
  cp "$SCRIPT_DIR/opencode/opencode.json" "$OC_HOME/opencode.json"
  echo "    [✓] OpenCode opencode.json installed (isi placeholder YOUR_B_AI_API_KEY)"
else
  echo "    [–] OpenCode opencode.json exists — skipped (use --force to overwrite)"
fi

if [ -d "$SCRIPT_DIR/opencode/plugins" ]; then
  cp -r "$SCRIPT_DIR/opencode/plugins/"* "$OC_HOME/plugins/" 2>/dev/null || true
  echo "    [✓] OpenCode plugins installed"
fi

# 3. Freebuff
echo -e "\n[>] Setting up Freebuff..."
FB_HOME="$HOME/.freebuff"
mkdir -p "$FB_HOME"

if [ -f "$SCRIPT_DIR/freebuff/AGENTS.md" ]; then
  cp "$SCRIPT_DIR/freebuff/AGENTS.md" "$FB_HOME/AGENTS.md"
  echo "    [✓] Freebuff AGENTS.md installed"
fi

if [ -f "$SCRIPT_DIR/freebuff/mcp.json" ] && { [ "$FORCE" = "1" ] || [ ! -f "$FB_HOME/mcp.json" ]; }; then
  cp "$SCRIPT_DIR/freebuff/mcp.json" "$FB_HOME/mcp.json"
  echo "    [✓] Freebuff mcp.json installed"
else
  echo "    [–] Freebuff mcp.json exists — skipped (use --force to overwrite)"
fi

# 4. Universal Lean-CTX MCP Wrapper
if [ -f "$SCRIPT_DIR/tools/lean-ctx-mcp/install.sh" ]; then
  echo -e "\n[>] Deploying Universal Lean-CTX MCP Wrapper ($OS)..."
  chmod +x "$SCRIPT_DIR/tools/lean-ctx-mcp/lean-ctx-mcp.sh"
  chmod +x "$SCRIPT_DIR/tools/lean-ctx-mcp/install.sh"
  bash "$SCRIPT_DIR/tools/lean-ctx-mcp/install.sh"
fi

echo -e "\n=================================================="
echo " [✓] All configurations installed successfully!   "
echo "=================================================="
