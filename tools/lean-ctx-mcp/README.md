# lean-ctx MCP — root di proyek aktif

Wrapper agar server MCP lean-ctx selalu lahir dengan **root proyek yang sedang
aktif**, bukan direktori home.

## Masalah (root cause)

Freebuff (orchestrator `freebuff-desktop`) me-spawn server MCP stdio dengan
`cwd = entry.cwd ?? $HOME` saat entri tidak mendefinisikan `cwd`:

```js
// orchestrator.js (fingerprintOf)
cwd: value.cwd ?? env2.HOME ?? homedir7(),
```

Entri `lean-ctx` di `~/.agents/mcp.json` tidak punya `cwd`, jadi server
lean-ctx lahir di direktori home (`$HOME`) dan menganggap itu root proyeknya
(PathJail). Semua tool `ctx_*` (`ctx_read`, `ctx_search`, `ctx_tree`, dll.)
ter-kurung di home, bukan di repo.

## Solusi

`lean-ctx-mcp.sh` (dipanggil lewat `lean-ctx-mcp.cmd`) menentukan root proyek
aktif lalu `exec` binary lean-ctx yang asli di direktori itu, plus
`LEAN_CTX_PROJECT_ROOT` (path Windows) sebagai penegas eksplisit.

Urutan deteksi root (yang pertama cocok menang):

1. `LEAN_CTX_PROJECT_ROOT` — override eksplisit (tidak pernah ditimpa)
2. `CLAUDE_PROJECT_DIR` — konvensi Claude Code / Codex
3. Marker proyek terdekat di atas `$PWD` (`.git`, `pubspec.yaml`, `package.json`,
   `go.mod`, dll.; **`$HOME` sendiri dilewati** karena bisa berisi
   `package.json` liar) — menangani spawn Cursor / VS Code / terminal
4. Tab proyek aktif Freebuff dari `~/.config/freebuff-desktop/state.json`
   (`workspace.activeId` → `projectPath`)
5. Tidak ada yang cocok → dibiarkan, lean-ctx auto-detect dari cwd (perilaku lama)

### 2. Penemuan Binary Version-Agnostic (tahan upgrade)

Agar wrapper tidak rusak saat upgrade Node atau lean-ctx, lokasi binary dicari
secara dinamis tanpa hardcode versi atau path mesin:

1. **`$LEAN_CTX_BIN` Override**: Menunjuk langsung ke executable binary atau
   direktori package npm.
2. **Active PATH Lookup (`command -v lean-ctx`)**: Mendeteksi shim aktif npm/pnpm.
   Jika berupa shim script (`.cmd`, `.bat`, `.ps1`, atau POSIX wrapper), wrapper
   otomatis mencari binary executable sibling (`lean-ctx.exe` / `lean-ctx-bin`).
3. **Dynamic Multi-Runtime Scan**: Memindai seluruh root instalasi Node/npm
   global (`npm root -g`), NVM, FNM, Volta, ASDF, Homebrew, dan direktori bin
   lainnya. Kandidat diurutkan secara versi menurun (`sort -V -r`) sehingga versi
   terbaru selalu diprioritaskan.

## Mode Eksekusi (Modes)

- **Default**: Resolusi root proyek aktif, auto-prune memori, dan jalankan binary lean-ctx stdio MCP server dengan **Watchdog Crash Recovery** (restart otomatis jika crash/OOM).
- **`--doctor`**: Diagnosis kesehatan mandiri: Node.js version (>=18), binary resolution, RTK execution guard, workspace `.lean-ctx/` write permission, config `allow_auto_reroot`, dan Freebuff approval registry.
- **`--clean-memory`**: Pembersihan manual cache compiler basi (misal `go-pkg-mod-*` pada non-Go) dan deduplikasi fact fragment di `.lean-ctx/shared-context/`.
- **`--print-bin`**: Menampilkan path absolut binary lean-ctx yang terdeteksi, lalu exit 0.
- **`--print-root`**: Menampilkan root proyek yang di-resolve, lalu exit 0.

## Fitur Unggulan (Beyond Vanilla Lean-CTX)

1. **Self-Healing Doctor (`--doctor`)**: Pengecekan 1-klik seluruh prasyarat server.
2. **Crash Watchdog**: Melindungi dari OOM / sudden crash; otomatis merestart server stdio (maks. 3 kali) tanpa membuat IDE atau agent macet. Nonaktifkan dengan `LEAN_CTX_NO_WATCHDOG=1`.
3. **Monorepo Sub-Package Scoping**:
   - Tentukan sub-proyek aktif via `LEAN_CTX_ACTIVE_PACKAGE=backend` atau `LEAN_CTX_SCOPE_SUBPROJECT=1`.
   - Mencegah polusi konteks dan mempercepat pembuatan graph.
4. **Auto-Pruning Memory**: Membersihkan residu cache lama dan mendeduplikasi fact files otomatis saat server menyala.

## Peran Registri Konfigurasi Klien

- **`~/.agents/mcp.json` (Launch Manifest)**:
  Sumber peluncuran MCP standar Claude/Freebuff (`mcpServers`). Installer
  mem-patch bagian command server `lean-ctx` agar memanggil wrapper ini:
  ```json
  "lean-ctx": {
    "command": "cmd.exe",
    "args": ["/d", "/s", "/c", "<USER_DIR>/lean-ctx-mcp.cmd"]
  }
  ```
- **`~/.freebuff/mcp.json` (Approval Registry)**:
  Registri keamanan Freebuff berbasis hash (`launchHash` / `approvedManifest`).
  Ketika command di `~/.agents/mcp.json` diubah, hash peluncuran sebelumnya
  menjadi usang (*stale*). Freebuff akan meminta konfirmasi persetujuan
  ulang (*re-approve*) satu kali di antarmuka **Settings > MCP**. Registri ini
  sengaja tidak disentuh oleh installer demi keamanan integritas approval.

## Verifikasi

Uji wrapper langsung dari terminal:

```bash
# 1. Verifikasi deteksi binary
./scripts/lean-ctx-mcp/lean-ctx-mcp.sh --print-bin

# 2. Verifikasi deteksi root dari dalam repo
./scripts/lean-ctx-mcp/lean-ctx-mcp.sh --print-root

# 3. Verifikasi dari $HOME (mensimulasikan spawn client stdio)
(cd "$HOME" && ./scripts/lean-ctx-mcp/lean-ctx-mcp.sh --print-root)

# 4. Verifikasi launcher Windows (jika di Windows)
cmd.exe /d /s /c scripts\lean-ctx-mcp\lean-ctx-mcp.cmd --print-bin
```

## Rollback

Jika ingin mengembalikan konfigurasi semula:

```bash
# 1. Pulihkan file cadangan konfigurasi
mv ~/.agents/mcp.json.bak-* ~/.agents/mcp.json

# 2. Nonaktifkan toggle auto reroot lean-ctx (opsional)
lean-ctx config set allow_auto_reroot false

# 3. Hapus wrapper terpasang
rm -f ~/.local/bin/lean-ctx-mcp.{sh,cmd}
```

## Integrasi Klien Lain

Wrapper ini sepenuhnya generik:

- **Claude Code**:
  ```bash
  claude mcp add lean-ctx -- bash ~/.local/bin/lean-ctx-mcp.sh
  ```
- **Cursor / VS Code (`mcp.json`)**:
  ```json
  {
    "lean-ctx": {
      "command": "bash",
      "args": ["~/.local/bin/lean-ctx-mcp.sh"]
    }
  }
  ```
- **Alternatif env tanpa wrapper**: Set `LEAN_CTX_PROJECT_ROOT` ke root proyek pada entri server MCP klien masing-masing.
