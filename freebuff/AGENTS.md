# AGENTS.md — Rosanti Bike Monorepo

Panduan saat bekerja di `root`.

## Ringkasan & Tujuan

Panduan utama repository Rosanti Bike — rental motor dengan 3 komponen: backend (NestJS), admin (SvelteKit), landing (SvelteKit). Monorepo dengan pnpm workspace.

## Komponen Kunci

- `backend/` — NestJS 11 + Drizzle ORM (API & Background Jobs).
- `admin/` — SvelteKit 2 + Tailwind 4 (Dashboard Operasional).
- `landing/` — SvelteKit 2 + typesafe-i18n (Portal Booking Publik).

## Arsitektur & Stack

### Backend (`backend/`)
- **Stack**: NestJS 11 on Fastify, Drizzle ORM + PostgreSQL, BullMQ + ioredis, wppconnect (WhatsApp).
- **Port**: API 3000, WebSocket 3030 (namespace `/realtime`).
- **Skrip**: `pnpm start:dev` (dev, port 3030), `pnpm start:prod` (pm2-runtime ecosystem file).
- **Migrasi**: `drizzle/` — folder migrasi skema tabel.

### Admin (`admin/`)
- **Stack**: SvelteKit 2 + Svelte 5 Runes (`$state`, `$derived`) + Tailwind 4 + Socket.io-client.
- **Fungsi**: dashboard operasional rental motor.
- **Routes utama**: `(dashboard)`, admin, ai, availability, blog, login, motor, queue, settings, transaksi, whatsapp.
- **Skrip**: `pnpm dev` (vite dev), `pnpm check` (svelte-check), `pnpm lint` (biome check).

### Landing (`landing/`)
- **Stack**: SvelteKit 2 + Tailwind 4 + typesafe-i18n + Zod.
- **Fungsi**: portal booking publik + katalog armada.
- **i18n**: baseLocale `'en'`, locales `['en','id']`, locale routing via `src/routes/[lang]/`.
- **Wajib**: jalankan `pnpm typesafe-i18n` setelah mengubah bahasa untuk regenerate type dictionary.

## Konvensi & Best Practices

- Setiap folder utama memiliki `AGENTS.md` yang merangkum arsitektur di dalamnya.
- Jangan baca file satu per satu, baca `AGENTS.md` di root folder terkait untuk konteks.
- Dilarang menjalankan perintah npm di root. Selalu `cd` ke `backend`, `admin`, atau `landing` terlebih dahulu.

## Deploy & Operasional

- **Deploy backend**: `cd backend && pnpm deploy` → `pnpm build` (rimraf dist && nest build) → start via pm2 ecosystem.
- **Dependency gate** (`scripts/deploy.ts`): smoke test semua prod dependency; `exec` throw jika exit != 0; retry sekali; abort sebelum restart.
- **Architecture rules**:
  - Lighthouse: warna `#525257` (text contrast ≥ 4.5:1 di atas `#f5f5f7`).
  - CSP whitelist: `static.cloudflareinsights.com`.
  - `static/llms.txt` — instant edge delivery.
  - Tidak ada auto git push.

## Bug yang diketahui (dari KB)

- **MODULE_NOT_FOUND `libphonenumber-js/max` + `@huggingface/tasks` di prod**: `class-validator` dan `@huggingface/inference` load saat `require`. Penyebab: `node_modules` server stale/partial. Fix di `scripts/deploy.ts` (smoke test + retry + abort sebelum restart).

## Aturan Universal (Antigravity, Freebuff, OpenCode)

- **Inisialisasi Konteks & Knowledge (MANDATORY)**:
  - Wajib eksekusi `ctx_overview` dan kueri `ctx_knowledge(action="recall", query="...")` atau `ctx_knowledge(action="status")` sebagai langkah PERTAMA di setiap sesi/task berdasarkan direktori proyek aktif.
  - Dilarang membaca file satu per satu atau mengambil keputusan sebelum konteks graph & knowledge memory diinisialisasi.
  - **Selalu Update Knowledge & Anti-Redundansi**: Cek knowledge yang ada terlebih dahulu (`status`/`recall`) sebelum mencatat. Dilarang membuat entri duplikat/redundant atau mencatat cache di luar cakupan proyek. Selalu timpa/perbarui entri terkait via `ctx_knowledge(action="remember", ...)`.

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

- `lean` (default) → hanya 12 tool (lazy core) — Freebuff cuma menampilkan ~12 tool.
- `standard` → ~18 tool.
- `power` → **63 tool di-advertise via MCP** (sisa tool tetap callable via `ctx_call`).

Agar connector lean-ctx di Freebuff menampilkan set lengkap 63 tool
(`ctx_overview`, `ctx_knowledge`, `ctx_plan`, `ctx_review`, `ctx_memory`,
`ctx_repomap`, dll.), pastikan profile `power` aktif di mesin target:

    lean-ctx tools power

Persist di `~/.config/lean-ctx/config.toml` (`tool_profile = "power"`).
Revert kapan saja dengan `lean-ctx tools lean`.

Setelah mengganti profile, manifest tool server berubah → **re-approve ulang
connector lean-ctx di Freebuff** (Settings > MCP) supaya 63 tool muncul
(registri approval `~/.freebuff/mcp.json` berbasis hash manifest).
