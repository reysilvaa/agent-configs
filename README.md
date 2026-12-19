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
│       ├── skills/              # 56 curated engineering skill modules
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
├── install.sh                   # 1-click Linux/macOS installer (dgn opsi -f/--force)
├── .github/workflows/ci.yml     # CI: JSON valid, secret-scan, machine-path scan, bash -n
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

> **Auto-Sync Upstream**: Saat dijalankan, `install.ps1` dan `install.sh` otomatis mengambil versi `latest` dari GitHub Releases untuk plugin `ponytail` (`DietrichGebert/ponytail`), `lean-ctx` (`yvgude/lean-ctx`), dan `modern-web-guidance-plugin` (`GoogleChrome/modern-web-guidance`) dengan fallback aman jika offline.

---

## Credentials Setup

Setelah instalasi selesai, sesuaikan token Anda di file konfigurasi lokal
(file di repo ini bebas secret — semua kredensial berupa placeholder `YOUR_*`):

1. **Antigravity**: `~/.gemini/config/mcp_config.json`
   - Ganti `YOUR_GITHUB_PERSONAL_ACCESS_TOKEN` dan `YOUR_STITCH_API_KEY`.
2. **OpenCode**: `~/.config/opencode/opencode.json`
   - Ganti `YOUR_B_AI_API_KEY` dengan API key B.ai (atau tambahkan provider lain).
   - Catatan: file ini hanya disalin installer jika belum ada, supaya key lokal Anda
     tidak tertimpa saat install ulang. Timpa paksa dengan `--force`/`-Force`.
3. **Freebuff**: registri approval dikelola via UI **Settings > MCP**
   - `~/.freebuff/mcp.json` berbasis hash dan **per-mesin**; jangan disalin mentah
     antar mesin — regenerate lewat UI di tiap mesin.

> **Keamanan**: jangan commit API key asli (`sk-…`, `AQ.…`, token GitHub) atau path
> absolut mesin ke repo ini — CI akan menolak. Jika key pernah ter-commit ke git
> history, **rotate/revoke key tersebut segera** (menghapus dari HEAD tidak cukup;
> key tetap terbaca dari history).

### Update konfigurasi setelah repo berubah

Jalankan ulang installer untuk menyegarkan file template:

```bash
# Linux / macOS / Git Bash
./install.sh --force
```

```powershell
# Windows (PowerShell)
.\install.ps1 -Force
```

---

## Dukungan Platform (Matrix)

| Komponen | Windows | macOS | Linux |
|---|---|---|---|
| `install.sh` | ✅ (Git Bash / MSYS / CYGWIN) | ✅ | ✅ (XDG-aware) |
| `install.ps1` / `install.bat` | ✅ native | ✅ lewat pwsh (HOME/XDG-aware) | ✅ lewat pwsh (HOME/XDG-aware) |
| Wrapper `lean-ctx-mcp` | ✅ butuh Git Bash; fallback langsung lean-ctx | ✅ | ✅ |
| Template konfigurasi | ✅ | ✅ | ✅ |
| MCP remote (`npx`) | ✅ | ✅ | ✅ |

Pilih jalur instalasi sesuai OS:

- **Windows**: `install.bat` (double-click) / `install.ps1` — atau `install.sh` dalam Git Bash.
- **macOS / Linux**: `./install.sh` (atau `pwsh ./install.ps1` bila PowerShell tersedia).

### Prasyarat

- **Git for Windows (Git Bash)** — wajib untuk mode penuh wrapper di Windows
  (auto-deteksi via `git.exe`; override lokasi bash dengan `OMO_CODEX_GIT_BASH_PATH`).
  Tanpa Git Bash, `lean-ctx-mcp.cmd` tetap berjalan dalam mode fallback: langsung
  memanggil lean-ctx via `LEAN_CTX_BIN` atau PATH (tanpa deteksi root proyek/watchdog).
- **lean-ctx** tersedia di salah satu: PATH (`npm i -g lean-ctx-bin`), env `LEAN_CTX_BIN`,
  atau ditemukan oleh scan multi-runtime wrapper (npm/nvm/fnm/volta/asdf/brew + runtime
  Node aktif di PATH — mencakup instalasi non-standar seperti Laragon selama node-nya di PATH).
- **Node.js ≥ 18** untuk lean-ctx & plugin.
- **rtk** (opsional, direkomendasikan) untuk optimasi perintah shell.

Cek kesehatan cepat:

```bash
bash tools/lean-ctx-mcp/lean-ctx-mcp.sh --doctor
```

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

---

## Verifikasi Skill Terpasang (`tools/check-skills-sync.sh`)

Memastikan skill di `~/.gemini/config/skills` sinkron dengan repo: setiap skill repo terpasang (folder), tidak ada sisa lama (mis. `anti-slop` yang sudah dihapus dari repo), tidak ada dua folder dengan nama skill sama (deteksi duplikat `name:` seperti `anti-slop` vs `install-anti-slop`), dan isi (SKILL.md + aset) identik byte-per-byte.

```bash
# Cek penuh: skill terpasang vs repo (exit 1 jika ada temuan)
bash tools/check-skills-sync.sh

# Self-check repo saja (duplikat nama, SKILL.md) — dipakai CI
bash tools/check-skills-sync.sh --repo-only

# Abaikan folder yang sengaja eksternal (mis. skill graphify yang tidak diship di repo)
bash tools/check-skills-sync.sh --ignore graphify
```

