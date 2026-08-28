#!/usr/bin/env bash
# install.sh — deploy the lean-ctx MCP wrapper and wire it into Freebuff.
#
# Steps:
#   1. Copy lean-ctx-mcp.{sh,cmd} to ~/.local/bin (must be on PATH)
#   2. Back up + patch ~/.agents/mcp.json: lean-ctx command becomes
#      "cmd.exe /d /s /c <wrapper>" so the MCP server boots at the ACTIVE
#      project root instead of $HOME
#   3. Enable lean-ctx's allow_auto_reroot as a safety net (re-roots when the
#      agent passes absolute paths outside the current jail)
#   4. Print the new lean-ctx launch config + what to re-approve in Freebuff
#
# Rollback: restore ~/.agents/mcp.json from the .bak-* file and run
#   lean-ctx config set allow_auto_reroot false

set -eu

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST_DIR="${LEAN_CTX_INSTALL_DIR:-$HOME/.local/bin}"
MCP="$HOME/.agents/mcp.json"

case "$(uname -s)" in
  CYGWIN*|MINGW*|MSYS*) PLATFORM="windows" ;;
  Darwin*)              PLATFORM="macos" ;;
  Linux*)               PLATFORM="linux" ;;
  *)                    PLATFORM="unknown" ;;
esac

echo "==> detected platform: $PLATFORM"
echo "==> deploying wrapper to $DEST_DIR"
mkdir -p "$DEST_DIR"
cp "$SRC_DIR/lean-ctx-mcp.sh" "$DEST_DIR/lean-ctx-mcp.sh"
chmod +x "$DEST_DIR/lean-ctx-mcp.sh"

if [[ "$PLATFORM" == "windows" ]]; then
  cp "$SRC_DIR/lean-ctx-mcp.cmd" "$DEST_DIR/lean-ctx-mcp.cmd"
  echo "    installed lean-ctx-mcp.sh and lean-ctx-mcp.cmd"
else
  echo "    installed lean-ctx-mcp.sh (POSIX executable)"
fi

if [[ -f "$MCP" ]]; then
  BAK="$MCP.bak-$(date +%Y%m%d-%H%M%S)"
  cp "$MCP" "$BAK"
  echo "==> backing up $MCP -> $BAK"
  python - "$MCP" "$(cygpath -w "$DEST_DIR" 2>/dev/null || printf '%s' "$DEST_DIR")" "$PLATFORM" <<'PYEOF'
import json, os, sys
p, dest, plat = sys.argv[1], sys.argv[2], sys.argv[3]
d = json.load(open(p, encoding='utf-8'))
servers = d.setdefault('mcpServers', {})
if 'lean-ctx' not in servers:
    print("warning: no 'lean-ctx' entry in %s — nothing to patch" % p)
    sys.exit(0)

if plat == 'windows':
    wrapper = os.path.join(dest, 'lean-ctx-mcp.cmd')
    servers['lean-ctx'] = {
        'command': 'cmd.exe',
        'args': ['/d', '/s', '/c', wrapper],
    }
    print("==> [Windows] patched lean-ctx entry in %s -> cmd.exe /d /s /c %s" % (p, wrapper))
else:
    wrapper = os.path.join(dest, 'lean-ctx-mcp.sh')
    servers['lean-ctx'] = {
        'command': 'bash',
        'args': [wrapper],
    }
    print("==> [Linux/macOS] patched lean-ctx entry in %s -> bash %s" % (p, wrapper))

json.dump(d, open(p, 'w', encoding='utf-8'), indent=2)
PYEOF
else
  echo "==> skipping: $MCP not found (no ~/.agents/mcp.json)"
fi

if command -v lean-ctx >/dev/null 2>&1; then
  echo "==> enabling lean-ctx allow_auto_reroot (safety net)"
  lean-ctx config set allow_auto_reroot true >/dev/null 2>&1 || true

  CFG_RAW="$(lean-ctx config path 2>/dev/null | tr -d '\r')"
  CFG_FILE=""
  if [[ -n "$CFG_RAW" ]]; then
    if command -v cygpath >/dev/null 2>&1; then
      CFG_FILE="$(cygpath -u "$CFG_RAW" 2>/dev/null || printf '%s' "$CFG_RAW")"
    else
      CFG_FILE="$CFG_RAW"
    fi
  fi

  if [[ -n "$CFG_FILE" && -f "$CFG_FILE" ]] && grep -Eq 'allow_auto_reroot\s*=\s*true' "$CFG_FILE"; then
    echo "    verified: allow_auto_reroot = true in $CFG_FILE"
  else
    echo "    (hint: verify or edit config file manually: ${CFG_FILE:-~/.config/lean-ctx/config.toml})"
    echo "    ensure [general] contains: allow_auto_reroot = true"
  fi
else
  echo "==> skipping lean-ctx config toggle: lean-ctx CLI not on PATH"
fi

FREEBUFF_REG="$HOME/.freebuff/mcp.json"
if [[ -f "$FREEBUFF_REG" ]]; then
  echo
  echo "==> detected Freebuff client approval registry: $FREEBUFF_REG"
  echo "    NOTE: Freebuff tracks server approvals by launchHash (configKey/launchHash/approvedManifest)."
  echo "    Because the launch command has changed in ~/.agents/mcp.json, the previous hash is now stale."
  echo "    Freebuff will prompt to re-approve the lean-ctx server once in Settings > MCP."
  echo "    (Registry left untouched as approval must be confirmed inside the client UI)."
fi

echo
echo "==> running self-check from \$HOME:"
(
  cd "$HOME" 2>/dev/null || true
  if [[ -x "$DEST_DIR/lean-ctx-mcp.sh" ]]; then
    echo "    [self-check] binary discovery:"
    "$DEST_DIR/lean-ctx-mcp.sh" --print-bin || true
    echo "    [self-check] project root resolution:"
    "$DEST_DIR/lean-ctx-mcp.sh" --print-root || true
  else
    echo "    [self-check] binary discovery (local):"
    "$SCRIPT_DIR/lean-ctx-mcp.sh" --print-bin || true
    echo "    [self-check] project root resolution (local):"
    "$SCRIPT_DIR/lean-ctx-mcp.sh" --print-root || true
  fi
)

echo
echo "Done. Next steps:"
echo "  1. Restart Freebuff (or reopen the project) so the orchestrator respawns"
echo "     the lean-ctx MCP server with the new launch command."
echo "  2. Freebuff will ask to approve the changed lean-ctx launch (new launch"
echo "     hash) — approve it once in the MCP settings."
echo "  3. Verify: run '$DEST_DIR/lean-ctx-mcp.sh --print-root' with cwd=HOME;"
echo "     it should print the active project (from freebuff-desktop state)."
echo "  4. Verify: run '$DEST_DIR/lean-ctx-mcp.sh --print-bin';"
echo "     it should print the resolved lean-ctx executable path."
echo
echo "Rollback: mv $MCP.bak-* back to $MCP, then 'lean-ctx config set allow_auto_reroot false'"
