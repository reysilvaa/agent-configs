#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)

echo "=================================================="
echo "   Unified AI Agent Configuration Installer       "
echo "=================================================="

# Antigravity
GEMINI_HOME="$HOME/.gemini"
CONFIG_HOME="$GEMINI_HOME/config"
mkdir -p "$CONFIG_HOME"
cp "$SCRIPT_DIR/antigravity/GEMINI.md" "$GEMINI_HOME/GEMINI.md"
cp "$SCRIPT_DIR/antigravity/AGENTS.md" "$CONFIG_HOME/AGENTS.md"
for d in rules plugins skills workflows global_workflows; do
  if [ -d "$SCRIPT_DIR/antigravity/config/$d" ]; then
    mkdir -p "$CONFIG_HOME/$d"
    cp -r "$SCRIPT_DIR/antigravity/config/$d/"* "$CONFIG_HOME/$d/"
  fi
done
[ ! -f "$CONFIG_HOME/mcp_config.json" ] && cp "$SCRIPT_DIR/antigravity/config/mcp_config.json" "$CONFIG_HOME/mcp_config.json"

# OpenCode
OC_HOME="$HOME/.config/opencode"
mkdir -p "$OC_HOME/plugins"
for f in AGENTS.md prompt.md tui.json opencode.json; do
  [ -f "$SCRIPT_DIR/opencode/$f" ] && cp "$SCRIPT_DIR/opencode/$f" "$OC_HOME/$f"
done
cp -r "$SCRIPT_DIR/opencode/plugins/"* "$OC_HOME/plugins/"

# Freebuff
FB_HOME="$HOME/.freebuff"
mkdir -p "$FB_HOME"
[ ! -f "$FB_HOME/mcp.json" ] && cp "$SCRIPT_DIR/freebuff/mcp.json" "$FB_HOME/mcp.json"

echo "=================================================="
echo " [✓] All configurations installed successfully!   "
echo "=================================================="
