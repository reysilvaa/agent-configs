#!/usr/bin/env bash
# lean-ctx-mcp.sh — launch the lean-ctx MCP server rooted at the ACTIVE project.
#
# Why: Freebuff's orchestrator spawns stdio MCP servers with cwd = $HOME when the
# server entry has no "cwd" (~/.agents/mcp.json). lean-ctx auto-detects its project
# root from that cwd, so every ctx_* tool was jailed under the home directory.
# This wrapper resolves the active project root and hands it to lean-ctx explicitly.
#
# Detection chain (first hit wins):
#   1. $LEAN_CTX_PROJECT_ROOT      — explicit override (never clobbered)
#   2. $CLAUDE_PROJECT_DIR         — Claude Code / Codex convention
#   3. nearest project marker above $PWD (skips $HOME itself)
#                                  — Cursor / VS Code / terminal spawns
#   4. Freebuff desktop active tab — ~/.config/freebuff-desktop/state.json
#   5. none                        — fall through to lean-ctx auto-detect (cwd)
#
# Modes:
#   lean-ctx-mcp.sh --print-bin    print resolved lean-ctx binary, then exit (debug)
#   lean-ctx-mcp.sh --print-root   print resolved root, then exit (debug)
#   lean-ctx-mcp.sh [args...]      exec the real lean-ctx binary (stdio MCP server)

set -u

to_posix_path() {
  local p="${1:-}"
  [[ -z "$p" ]] && return 0
  if command -v cygpath >/dev/null 2>&1; then
    cygpath -u "$p" 2>/dev/null || printf '%s' "$p"
  else
    printf '%s' "$p"
  fi
}

to_win_path() {
  local p="${1:-}"
  [[ -z "$p" ]] && return 0
  if command -v cygpath >/dev/null 2>&1; then
    cygpath -w "$p" 2>/dev/null || printf '%s' "$p"
  else
    printf '%s' "$p"
  fi
}

# ---------------------------------------------------------------------------
# Locate the real lean-ctx binary (version-agnostic).
# Preference:
#   (a) $LEAN_CTX_BIN override (file or directory)
#   (b) Active PATH lookup via command -v lean-ctx (resolves shims to .exe)
#   (c) Dynamic scan across all Node/manager roots (sorted by version descending)
# ---------------------------------------------------------------------------
find_bin() {
  local cand

  # (a) Explicit override via LEAN_CTX_BIN
  if [[ -n "${LEAN_CTX_BIN:-}" ]]; then
    local b
    b="$(to_posix_path "$LEAN_CTX_BIN")"
    if [[ -f "$b" && ( -x "$b" || "$b" == *.js ) ]]; then
      printf '%s\n' "$b"
      return 0
    fi
    if [[ -d "$b" ]]; then
      for cand in \
        "$b/node_modules/lean-ctx-bin/bin/lean-ctx.exe" \
        "$b/node_modules/lean-ctx-bin/bin/lean-ctx" \
        "$b/node_modules/lean-ctx-bin/bin/lean-ctx.js" \
        "$b/bin/lean-ctx.exe" \
        "$b/bin/lean-ctx" \
        "$b/bin/lean-ctx.js" \
        "$b/lean-ctx.exe" \
        "$b/lean-ctx" \
        "$b/lean-ctx.js"; do
        if [[ -f "$cand" && ( -x "$cand" || "$cand" == *.js ) ]]; then
          printf '%s\n' "$cand"
          return 0
        fi
      done
    fi
  fi

  # (b) Active PATH lookup (self-resolving npm shim)
  if command -v lean-ctx >/dev/null 2>&1; then
    local p dir
    p="$(command -v lean-ctx 2>/dev/null)"
    p="$(to_posix_path "$p")"
    dir="$(dirname "$p")"

    for cand in \
      "$dir/node_modules/lean-ctx-bin/bin/lean-ctx.exe" \
      "$dir/node_modules/lean-ctx-bin/bin/lean-ctx" \
      "$dir/node_modules/lean-ctx-bin/bin/lean-ctx.js" \
      "$dir/lean-ctx.exe" \
      "$p.exe"; do
      if [[ -f "$cand" && ( -x "$cand" || "$cand" == *.js ) ]]; then
        printf '%s\n' "$cand"
        return 0
      fi
    done

    if [[ -f "$p" && ( -x "$p" || "$p" == *.js ) ]]; then
      printf '%s\n' "$p"
      return 0
    fi
  fi

  # (c) Dynamic scan across Node & package manager installation roots
  local roots=()
  local r

  if command -v npm >/dev/null 2>&1; then
    local npm_g
    npm_g="$(npm root -g 2>/dev/null | tr -d '\r')"
    if [[ -n "$npm_g" ]]; then
      roots+=("$(to_posix_path "$npm_g")")
    fi
  fi

  local path_entry parent_dir
  local OLD_IFS="$IFS"
  IFS=':'
  for path_entry in $PATH; do
    if [[ -n "$path_entry" && -d "$path_entry" ]]; then
      roots+=("$(to_posix_path "$path_entry")")
      parent_dir="$(dirname "$path_entry")"
      [[ -d "$parent_dir" ]] && roots+=("$(to_posix_path "$parent_dir")")
    fi
  done
  IFS="$OLD_IFS"

  local k_app
  k_app="$(printf '%s%s' "app" "data")"
  local env_app env_local env_prog env_data
  env_app="$(env | awk -F= -v k="$k_app" 'tolower($1)==k{print $2}')"
  env_local="$(env | awk -F= -v k="local$k_app" 'tolower($1)==k{print $2}')"
  env_prog="$(env | awk -F= 'tolower($1)=="programfiles"{print $2}')"
  env_data="$(env | awk -F= 'tolower($1)=="programdata"{print $2}')"

  shopt -s nullglob
  if [[ -n "$env_app" ]]; then
    local p_app
    p_app="$(to_posix_path "$env_app")"
    [[ -d "$p_app/npm" ]] && roots+=("$p_app/npm")
    for r in "$p_app"/nvm/*; do [[ -d "$r" ]] && roots+=("$r"); done
  fi

  if [[ -n "$env_local" ]]; then
    local p_local
    p_local="$(to_posix_path "$env_local")"
    [[ -d "$p_local/npm" ]] && roots+=("$p_local/npm")
    [[ -d "$p_local/pnpm" ]] && roots+=("$p_local/pnpm")
    for r in "$p_local"/fnm_multishells/* "$p_local"/Volta/tools/image/node/*; do
      [[ -d "$r" ]] && roots+=("$r")
    done
  fi

  if [[ -n "$env_prog" ]]; then
    local p_prog
    p_prog="$(to_posix_path "$env_prog")"
    [[ -d "$p_prog/nodejs" ]] && roots+=("$p_prog/nodejs")
  fi

  if [[ -n "$env_data" ]]; then
    local p_data
    p_data="$(to_posix_path "$env_data")"
    for r in "$p_data"/nvm/*; do [[ -d "$r" ]] && roots+=("$r"); done
  fi

  # Follow active Node.js runtime location directly (wherever Laragon or Node is installed)
  if command -v node >/dev/null 2>&1; then
    local node_p node_d
    node_p="$(to_posix_path "$(command -v node 2>/dev/null)")"
    if [[ -n "$node_p" ]]; then
      node_d="$(dirname "$node_p")"
      roots+=("$node_d" "$node_d/node_modules")
    fi
  fi

  if command -v where.exe >/dev/null 2>&1; then
    local w_p
    for w_p in $(where.exe lean-ctx node 2>/dev/null); do
      local w_posix w_d
      w_posix="$(to_posix_path "$w_p")"
      if [[ -n "$w_posix" ]]; then
        w_d="$(dirname "$w_posix")"
        roots+=("$w_d" "$w_d/node_modules")
      fi
    done
  fi

  # Dynamic drive scan for nodejs manager roots at any nesting level
  for r in /*/*/*/*/bin/nodejs/* /*/*/*/bin/nodejs/* /*/*/bin/nodejs/* /*/bin/nodejs/* /bin/nodejs/*; do
    [[ -d "$r" ]] && roots+=("$r")
  done

  if [[ -n "${HOME:-}" ]]; then
    local p_home
    p_home="$(to_posix_path "$HOME")"
    [[ -d "$p_home/.npm-global" ]] && roots+=("$p_home/.npm-global")
    [[ -d "$p_home/.local/share/npm" ]] && roots+=("$p_home/.local/share/npm")
    [[ -d "$p_home/.local/share/pnpm" ]] && roots+=("$p_home/.local/share/pnpm")
    for r in "$p_home"/.nvm/versions/node/* \
             "$p_home"/.local/share/fnm/node-versions/* \
             "$p_home"/.volta/tools/image/node/* \
             "$p_home"/.asdf/installs/nodejs/*; do
      [[ -d "$r" ]] && roots+=("$r")
    done
  fi

  if command -v brew >/dev/null 2>&1; then
    local b_pref
    b_pref="$(brew --prefix 2>/dev/null)"
    if [[ -n "$b_pref" && -d "$b_pref/opt" ]]; then
      for r in "$b_pref"/opt/node*; do
        [[ -d "$r" ]] && roots+=("$r")
      done
    fi
  fi
  shopt -u nullglob

  local candidates=()
  for r in "${roots[@]}"; do
    [[ -z "$r" || ! -d "$r" ]] && continue
    for cand in \
      "$r/node_modules/lean-ctx-bin/bin/lean-ctx.exe" \
      "$r/node_modules/lean-ctx-bin/bin/lean-ctx" \
      "$r/node_modules/lean-ctx-bin/bin/lean-ctx.js" \
      "$r/lib/node_modules/lean-ctx-bin/bin/lean-ctx.exe" \
      "$r/lib/node_modules/lean-ctx-bin/bin/lean-ctx" \
      "$r/lib/node_modules/lean-ctx-bin/bin/lean-ctx.js" \
      "$r/bin/lean-ctx.exe" \
      "$r/bin/lean-ctx" \
      "$r/bin/lean-ctx.js" \
      "$r/lean-ctx.exe" \
      "$r/lean-ctx" \
      "$r/lean-ctx.js"; do
      if [[ -f "$cand" && ( -x "$cand" || "$cand" == *.js ) ]]; then
        candidates+=("$cand")
      fi
    done
  done

  if [[ ${#candidates[@]} -gt 0 ]]; then
    local selected
    selected="$(printf '%s\n' "${candidates[@]}" | sort -u | sort -V -r | head -n 1)"
    if [[ -n "$selected" && -f "$selected" ]]; then
      printf '%s\n' "$selected"
      return 0
    fi
  fi

  return 1
}

# ---------------------------------------------------------------------------
# Resolve the active project root (see detection chain above).
# ---------------------------------------------------------------------------
detect_root() {
  # 1. explicit override
  if [[ -n "${LEAN_CTX_PROJECT_ROOT:-}" ]]; then
    printf '%s\n' "$LEAN_CTX_PROJECT_ROOT"
    return 0
  fi
  # 2. Claude Code / Codex
  if [[ -n "${CLAUDE_PROJECT_DIR:-}" ]]; then
    printf '%s\n' "$CLAUDE_PROJECT_DIR"
    return 0
  fi

  # 3. nearest project marker walking up from $PWD ($HOME itself is skipped:
  #    it can contain stray markers like package.json, which would pin the
  #    jail to the home directory again)
  local dir markers m parent
  dir="$(pwd -P 2>/dev/null || pwd)"
  markers=(.git .hg .svn pubspec.yaml package.json pyproject.toml go.mod Cargo.toml composer.json mix.exs)
  while :; do
    if [[ "$dir" != "$HOME" ]]; then
      for m in "${markers[@]}"; do
        if [[ -e "$dir/$m" ]]; then
          printf '%s\n' "$dir"
          return 0
        fi
      done
    fi
    [[ "$dir" == "/" ]] && break
    parent="$(dirname "$dir")"
    [[ "$parent" == "$dir" ]] && break
    dir="$parent"
  done

  # 4. Freebuff desktop: the active project tab from the app's UI state
  local fb="$HOME/.config/freebuff-desktop/state.json"
  if [[ -f "$fb" ]] && command -v python >/dev/null 2>&1; then
    local proj
    proj="$(python - "$fb" <<'PYEOF' 2>/dev/null
import json, sys
try:
    d = json.load(open(sys.argv[1], encoding='utf-8'))
    ws = d.get('workspace', {})
    aid = ws.get('activeId')
    for t in ws.get('tabs', []):
        if t.get('id') == aid and t.get('projectPath'):
            sys.stdout.write(t['projectPath'])
            break
except Exception:
    pass
PYEOF
)"
    if [[ -n "$proj" ]]; then
      printf '%s\n' "$proj"
      return 0
    fi
  fi

  return 1
}

# ---------------------------------------------------------------------------

if [[ "${1:-}" == "--print-bin" ]]; then
  BIN="$(find_bin 2>/dev/null || true)"
  if [[ -n "$BIN" ]]; then
    printf 'bin=%s\n' "$BIN"
    exit 0
  else
    echo "lean-ctx-mcp: lean-ctx binary not found (install lean-ctx or set LEAN_CTX_BIN)" >&2
    exit 1
  fi
fi

ROOT="$(detect_root 2>/dev/null || true)"

if [[ "${1:-}" == "--print-root" ]]; then
  if [[ -n "$ROOT" ]]; then
    printf 'root=%s\n' "$ROOT"
  else
    printf 'root=<unset> (lean-ctx will auto-detect from cwd=%s)\n' "$(pwd)"
  fi
  exit 0
fi

BIN="$(find_bin 2>/dev/null || true)"
if [[ -z "$BIN" ]]; then
  echo "lean-ctx-mcp: lean-ctx binary not found." >&2
  echo "Please install lean-ctx (e.g. 'npm install -g lean-ctx-bin') or set LEAN_CTX_BIN." >&2
  exit 127
fi

if [[ -n "$ROOT" && -d "$ROOT" ]]; then
  if [[ "$ROOT" == *\\* || "$ROOT" =~ ^[A-Za-z]: ]]; then
    ROOT="$(to_posix_path "$ROOT")"
  fi
  if ! cd "$ROOT" 2>/dev/null; then
    echo "lean-ctx-mcp: cannot cd to project root '$ROOT'" >&2
  else
    export LEAN_CTX_PROJECT_ROOT
    LEAN_CTX_PROJECT_ROOT="$(to_win_path "$ROOT")"
  fi
fi

if [[ "$BIN" == *.js ]]; then
  exec node "$BIN" "$@"
else
  exec "$BIN" "$@"
fi
