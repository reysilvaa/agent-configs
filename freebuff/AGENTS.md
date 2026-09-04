# AGENTS.md — Freebuff & Unified Agent Config Monorepo (agent-configs)

Panduan saat bekerja di repository `agent-configs` ini (bukan template proyek aplikasi).

## Ringkasan & Tujuan

Repositori konfigurasi terpusat & siap pakai untuk **Antigravity (AGY)**, **OpenCode**, dan **Freebuff**. Semua direktif di sini bersifat *portable*: tanpa path absolut mesin, tanpa API key asli (gunakan placeholder `YOUR_*`), dan konsisten lintas platform.

## Komponen Kunci

- `antigravity/` — GEMINI.md, AGENTS.md, config/{rules,plugins,skills,workflows,mcp_config.json}. Instal ke `~/.gemini/`.
- `opencode/` — opencode.json, AGENTS.md, prompt.md, tui.json, plugins/ (lean-ctx, rtk, graphify, watermarks-remover). Instal ke `~/.config/opencode/`.
- `freebuff/` — mcp.json (registri approval Freebuff). Instal ke `~/.freebuff/mcp.json`.
- `tools/lean-ctx-mcp/` — wrapper universal lean-ctx MCP (root proyek aktif, bukan `$HOME`).
- `install.sh` / `install.ps1` / `install.bat` — installer 1-klik (Linux/macOS & Windows).

## Konvensi & Best Practices

- **Template bebas secret & path mesin**: jangan commit API key asli atau path absolut mesin (contoh: path drive Windows, folder user lokal, URI file ke direktori home). Ganti placeholder `YOUR_*`, lalu isi di salinan lokal setelah instalasi.
- **Satu sumber direktif**: aturan lean-ctx/ponytail/watermark diduplikasi antar platform dengan sengaja (tiap klien tidak punya mekanisme include), tapi harus diubah serentak. Cari penanda `lean-ctx-rules-v13` (kanonik: opencode/AGENTS.md) dan `<!-- lean-ctx-directives` (GEMINI.md), lalu samakan semuanya. Dilarang menumpuk versi lama di file yang sama.
- Jangan baca file satu per satu; baca `AGENTS.md`/README di folder terkait untuk konteks.
- Ubah file konfigurasi hanya lewat repo ini lalu jalankan installer — jangan edit langsung di `~/.gemini`, `~/.config/opencode`, atau `~/.freebuff` (kecuali placeholder kredensial).

## Aturan Universal (Antigravity, Freebuff, OpenCode)

- **Inisialisasi Konteks & Knowledge (MANDATORY)**:
  - Wajib eksekusi `ctx_overview` dan kueri `ctx_knowledge(action="recall", query="...")` atau `ctx_knowledge(action="status")` sebagai langkah PERTAMA di setiap sesi/task berdasarkan direktori proyek aktif.
  - Dilarang membaca file satu per satu atau mengambil keputusan sebelum konteks graph & knowledge memory diinisialisasi.
  - **Selalu Update Knowledge & Anti-Redundansi**: cek knowledge yang ada terlebih dahulu (`status`/`recall`) sebelum mencatat. Dilarang membuat entri duplikat/redundant atau mencatat cache di luar cakupan proyek. Selalu timpa/perbarui entri terkait via `ctx_knowledge(action="remember", ...)`.

- **Watermark & Anti-AI Provenance**:
  - Dilarang menyisipkan invisible Unicode steganography (`U+200B-U+200F`, `U+FEFF`, `U+00AD`, `U+2060-U+2064`, dsb).
  - Wajib normalisasi spasi homoglyph ke ASCII standard `U+0020`.
  - Bersihkan metadata C2PA, SynthID, dan EXIF/XMP provenance pada media atau file yang dihasilkan.

- **Ponytail Lazy Senior Dev Mode (YAGNI & Minimal Code)**:
  - Berhenti di tangga pertama yang terpenuhi: YAGNI -> reuse codebase -> stdlib -> platform native -> dependency terpasang -> minimal code.
  - Prioritaskan penghapusan kode daripada penambahan. Diff terkecil menang; jangan potong kompas pada validasi input, error handling, atau keamanan.
  - Tandai penyederhanaan sengaja dengan komentar `// ponytail: <ceiling>`.

## lean-ctx MCP Tool Profile — Freebuff (PENTING)

lean-ctx 3.10.0 mendaftarkan **78 MCP tools**, tapi jumlah tool yang
di-advertise via `tools/list` dikontrol profile (`lean`/`minimal`/`standard`/`power`):

- `lean` (default) → hanya ~12 tool (lazy core) — Freebuff cuma menampilkan ~12 tool.
- `standard` → ~18 tool.
- `power` → **63 tool di-advertise via MCP** (sisa tool tetap callable via `ctx_call`).

Agar connector lean-ctx di Freebuff menampilkan set lengkap
(`ctx_overview`, `ctx_knowledge`, `ctx_plan`, `ctx_review`, `ctx_memory`,
`ctx_repomap`, dll.), pastikan profile `power` aktif di mesin target:

    lean-ctx tools power

Persist di `~/.config/lean-ctx/config.toml` (`tool_profile = "power"`).
Revert kapan saja dengan `lean-ctx tools lean`.

Setelah mengganti profile, manifest tool server berubah → **re-approve ulang
connector lean-ctx di Freebuff** (Settings > MCP) supaya tool muncul.
Registri approval `~/.freebuff/mcp.json` berbasis hash manifest dan **bersifat
per-mesin** — file `freebuff/mcp.json` di repo ini hanya titik awal; regenerate
di tiap mesin lewat UI Freebuff, jangan disalin mentah antar mesin.
