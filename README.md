# Unified AI Agent Configuration Monorepo

Repository konfigurasi terpusat & siap pakai untuk **Antigravity (AGY)**, **OpenCode**, dan **Freebuff**.

## Ecosystem Highlights

- **Lean-CTX & RTK Engine**: Kompresi output expert-terse, eliminasi filler narasi, navigasi graph, eksekusi shell terproteksi RTK.
- **Universal Anti-AI Watermarks**: Rule & plugin aktif melucuti invisible Unicode (`U+200B-U+200F`, `U+FEFF`, `U+00AD`, `U+2060-U+2064`) dan metadata C2PA/SynthID across all platforms.
- **Ponytail Lazy Senior Dev**: Minimal code enforcement, standard library over dependencies, YAGNI guardrails.
- **Dynamic MCP Orchestration**: Integrasi StitchMCP, GitHub, Lean-CTX, Svelte, dan Lighthouse across platforms.

---

## Directory Structure

```text
agent-configs/
├── antigravity/                 # Antigravity & Gemini IDE
│   ├── GEMINI.md                # Master system directives
│   ├── AGENTS.md                # Agent persona & standards
│   └── config/
│       ├── rules/               # lean-ctx, ponytail, watermarks-remover
│       ├── plugins/             # Antigravity plugins
│       ├── skills/              # 60+ curated engineering skills
│       ├── workflows/           # graphify & custom workflows
│       └── mcp_config.json      # MCP servers setup
├── opencode/                    # OpenCode runtime
│   ├── opencode.json            # Model providers, permissions & MCP
│   ├── AGENTS.md                # Persona standards
│   ├── prompt.md                # System prompts
│   ├── tui.json                 # Terminal UI configuration
│   └── plugins/                 # lean-ctx, rtk, watermarks-remover, graphify
├── freebuff/                    # Freebuff desktop
│   ├── mcp.json                 # Freebuff MCP registry (github, lean-ctx, stitch, etc.)
│   └── AGENTS.md                # Universal monorepo guidelines
├── tools/
│   └── lean-ctx-mcp/            # Universal version-agnostic Lean-CTX MCP wrapper
│       ├── lean-ctx-mcp.sh      # Bash launcher (active project root resolver)
│       ├── lean-ctx-mcp.cmd     # Windows cmd launcher
│       ├── install.sh           # 1-click Freebuff MCP wiring & validation
│       └── README.md            # Comprehensive docs & verification
├── install.bat                  # 1-click Windows batch launcher (double-click)
├── install.ps1                  # 1-click Windows PowerShell installer (with automated backups)
├── install.sh                   # 1-click Linux/macOS installer
└── README.md
```

---

## Quickstart (Siap Pakai)

### Windows (CMD / PowerShell / Double-Click)

```cmd
# 1. Clone repository
git clone https://github.com/reysilvaa/agent-configs.git
cd agent-configs

# 2. Run installer (atau klik ganda install.bat)
install.bat
```

Atau via PowerShell:
```powershell
.\install.ps1
```

### Linux / macOS / WSL

```bash
# 1. Clone repository
git clone https://github.com/reysilvaa/agent-configs.git
cd agent-configs

# 2. Run installer
chmod +x install.sh
./install.sh
```

---

## Credentials Setup

Setelah instalasi selesai, sesuaikan token Anda di file konfigurasi lokal:

1. **Antigravity**: `~/.gemini/config/mcp_config.json`
   - Ganti `YOUR_GOOGLE_API_KEY` dan `YOUR_GITHUB_PERSONAL_ACCESS_TOKEN`.
2. **OpenCode**: `~/.config/opencode/opencode.json`
   - Atur provider API keys (OpenAI / OpenRouter / Anthropic / Gemini).
3. **Freebuff**: `~/.freebuff/mcp.json`
   - Sesuaikan GitHub token dan Google Stitch key.

---

## Lean-CTX MCP Universal Wrapper (`tools/lean-ctx-mcp/`)

Wrapper version-agnostic agar server MCP lean-ctx selalu di-spawn dengan root proyek aktif (bukan direktori `$HOME`). Mencegah tool `ctx_*` terjebak di home directory pada klien seperti Freebuff, Cursor, dan Claude Code.

```bash
# Jalankan installer wrapper untuk Freebuff
bash tools/lean-ctx-mcp/install.sh
```

Fitur wrapper:
- **Zero hardcoded paths**: 100% deteksi runtime via PATH lookup dan multi-runtime node version scan.
- **Tahan upgrade**: Otomatis mendeteksi node/lean-ctx versi terbaru (`sort -V -r`).
- **Mode debug**: `--print-bin` (verifikasi binary) dan `--print-root` (verifikasi root aktif).

