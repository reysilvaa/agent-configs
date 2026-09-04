#!/usr/bin/env bash
#
# check-skills-sync.sh
# Verifikasi skill Gemini/Antigravity yang terpasang terhadap repo:
#   - folder : setiap skill repo harus terpasang; folder terpasang tanpa sumber
#              di repo/plugin diflag sebagai sisa lama (STALE)
#   - nama   : dua folder dengan frontmatter `name:` yang sama dideteksi
#              (kasus klasik: anti-slop vs install-anti-slop)
#   - isi    : folder yang sama dibandingkan byte-per-byte (diff -rq), jadi
#              perubahan SKILL.md atau aset apa pun terdeteksi (OUT-OF-SYNC)
#
# Penggunaan:
#   tools/check-skills-sync.sh                 # cek skill terpasang vs repo
#   tools/check-skills-sync.sh --repo-only     # self-check repo (untuk CI)
#   tools/check-skills-sync.sh --ignore graphify
#   GEMINI_HOME=~/.gemini tools/check-skills-sync.sh
#
# Exit code: 0 = bersih, 1 = ada temuan, 2 = error (path/argumen).

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

REPO_SKILLS="$REPO_ROOT/antigravity/config/skills"
PLUGINS_DIR="$REPO_ROOT/antigravity/config/plugins"
INSTALLED="${GEMINI_HOME:-$HOME/.gemini}/config/skills"

REPO_ONLY=0
VERBOSE=0
IGNORE_LIST=""

usage() {
  cat <<'EOF'
Verifikasi skill Gemini/Antigravity yang terpasang terhadap repo.

Cek yang dilakukan:
  MISSING             skill ada di repo tapi belum terpasang
  STALE               folder terpasang yang tidak ada di repo/plugin (sisa lama,
                      mis. anti-slop yang sudah dihapus dari repo)
  OUT-OF-SYNC         folder sama tapi isi berbeda (SKILL.md/aset berubah di repo)
  PLUGIN-OUT-OF-SYNC  skill plugin (config/plugins/*/skills) beda dari sumbernya
  DUPLICATE-NAME      dua folder dengan nama skill sama (kasus anti-slop vs
                      install-anti-slop) — dicek termasuk skill eksternal via symlink
  BROKEN-SYMLINK      symlink skill eksternal yang putus
  NO-SKILL.MD / NO-FRONTMATTER   folder tanpa SKILL.md / tanpa 'name:'

Penggunaan:
  $0                      cek skill terpasang vs repo
  $0 --repo-only          self-check repo (duplikat nama + SKILL.md), untuk CI
  $0 --ignore graphify    jangan flag folder yang sengaja eksternal
  $0 -v                   tampilkan juga entri yang sudah sinkron

Opsi:
  --repo-dir DIR        folder skills di repo   (default: antigravity/config/skills)
  --installed-dir DIR   folder skill terpasang  (default: $GEMINI_HOME/config/skills)
  --plugins-dir DIR     folder plugin di repo   (default: antigravity/config/plugins)
  --ignore NAMES        folder yang diabaikan (pisahkan dengan spasi/koma)
  --repo-only           hanya cek repo, tanpa folder terpasang
  -v, --verbose         cetak juga entri yang sudah sinkron
  -h, --help            bantuan ini

Exit code: 0 = bersih, 1 = ada temuan, 2 = error.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --repo-dir)      REPO_SKILLS="$2"; shift 2 ;;
    --installed-dir) INSTALLED="$2"; shift 2 ;;
    --plugins-dir)   PLUGINS_DIR="$2"; shift 2 ;;
    --ignore)        IGNORE_LIST="$IGNORE_LIST $(printf '%s' "$2" | tr ',' ' ')"; shift 2 ;;
    --repo-only)     REPO_ONLY=1; shift ;;
    -v|--verbose)    VERBOSE=1; shift ;;
    -h|--help)       usage; exit 0 ;;
    *) echo "Argumen tidak dikenal: $1" >&2; usage >&2; exit 2 ;;
  esac
done

FAIL=0
FOUND=0

report() { echo "$1"; FOUND=$((FOUND + 1)); FAIL=1; }

is_ignored() {
  local n
  for n in $IGNORE_LIST; do [ "$n" = "$1" ] && return 0; done
  return 1
}

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

# record_name <folder> <label> — cek SKILL.md + name:, kumpulkan untuk deteksi duplikat
record_name() {
  local nm
  if [ ! -f "$1/SKILL.md" ]; then
    report "NO-SKILL.MD  $2 (folder tanpa SKILL.md)"
    return
  fi
  nm="$(sed -n 's/^name:[[:space:]]*//p' "$1/SKILL.md" | head -1 | tr -d '\r"')"
  if [ -z "$nm" ]; then
    report "NO-FRONTMATTER  $2 (SKILL.md tanpa 'name:')"
  else
    printf '%s\t%s\n' "$nm" "$2" >>"$TMP"
  fi
}

report_dups() {
  local out
  out="$(awk -F'\t' 'NF==2 { k[$1]=k[$1] (k[$1]?" dan ":"") $2; c[$1]++ }
                   END { for (x in c) if (c[x] > 1) print x "\t" k[x] }' "$TMP")"
  if [ -n "$out" ]; then
    while IFS=$'\t' read -r name folders; do
      report "DUPLICATE-NAME  $name — folder: $folders"
    done <<<"$out"
  fi
}

# ---------------------------------------------------------------- repo-only
if [ "$REPO_ONLY" = "1" ]; then
  [ -d "$REPO_SKILLS" ] || { echo "Repo skills tidak ditemukan: $REPO_SKILLS" >&2; exit 2; }
  echo "== Self-check repo: $REPO_SKILLS (+ config/plugins/*/skills) =="

  for d in "$REPO_SKILLS"/*/; do
    [ -d "$d" ] || continue
    b="$(basename "$d")"
    is_ignored "$b" && continue
    record_name "$d" "config/skills/$b"
  done
  for p in "$PLUGINS_DIR"/*/skills/; do
    [ -d "$p" ] || continue
    pkg="$(basename "$(dirname "$p")")"
    for d in "$p"*/; do
      [ -d "$d" ] || continue
      b="$(basename "$d")"
      is_ignored "$b" && continue
      record_name "$d" "plugins/$pkg/skills/$b"
    done
  done
  report_dups

  echo
  if [ "$FAIL" -eq 0 ]; then
    echo "OK: tidak ada duplikat nama skill / folder tanpa SKILL.md di repo."
  else
    echo "Ada $FOUND temuan di repo — perbaiki sebelum commit."
  fi
  exit "$FAIL"
fi

# ------------------------------------------------------------ installed mode
[ -d "$REPO_SKILLS" ] || { echo "Repo skills tidak ditemukan: $REPO_SKILLS" >&2; exit 2; }
[ -d "$INSTALLED" ]  || { echo "Skill terpasang tidak ditemukan: $INSTALLED" >&2; exit 2; }

echo "== Membandingkan skill terpasang dengan repo =="
echo "   repo:      $REPO_SKILLS"
echo "   terpasang: $INSTALLED"
[ -n "$IGNORE_LIST" ] && echo "   diabaikan: $IGNORE_LIST"

# 1) Setiap skill repo harus terpasang & identik
for d in "$REPO_SKILLS"/*/; do
  [ -d "$d" ] || continue
  b="$(basename "$d")"
  is_ignored "$b" && continue
  if [ ! -e "$INSTALLED/$b" ]; then
    report "MISSING  $b (ada di repo, belum terpasang — jalankan install.sh)"
    continue
  fi
  if diff -rq "$d" "$INSTALLED/$b" >/dev/null 2>&1; then
    [ "$VERBOSE" = "1" ] && echo "   OK  $b (identik)"
  else
    report "OUT-OF-SYNC  $b (isi repo != terpasang — re-install dengan --force)"
    diff -rq "$d" "$INSTALLED/$b" 2>/dev/null | sed 's/^/       /'
  fi
done

# 2) Setiap entri terpasang: cek symlink putus, sisa lama, skill plugin, dan nama
for entry in "$INSTALLED"/*; do
  if [ ! -e "$entry" ]; then
    report "BROKEN-SYMLINK  $(basename "$entry") -> $(readlink "$entry")"
    continue
  fi
  [ -d "$entry" ] || continue
  b="$(basename "$entry")"
  is_ignored "$b" && continue

  if [ -L "$entry" ]; then
    # skill eksternal via symlink (mis. dari ~/.agents/skills) — bukan bagian repo
    [ "$VERBOSE" = "1" ] && echo "   OK  $b (symlink eksternal -> $(readlink "$entry"))"
    record_name "$entry" "$b"
    continue
  fi

  if [ ! -e "$REPO_SKILLS/$b" ]; then
    # bukan dari config/skills → cek sumber plugin, kalau tidak ada → sisa lama
    psrc=""
    for p in "$PLUGINS_DIR"/*/skills/; do
      [ -d "$p/$b" ] && { psrc="$p/$b"; break; }
    done
    if [ -n "$psrc" ]; then
      if diff -rq "$psrc" "$entry" >/dev/null 2>&1; then
        [ "$VERBOSE" = "1" ] && echo "   OK  $b (skill plugin, identik dengan $psrc)"
      else
        report "PLUGIN-OUT-OF-SYNC  $b (sumber: $psrc)"
        diff -rq "$psrc" "$entry" 2>/dev/null | sed 's/^/       /'
      fi
    else
      report "STALE  $b (tidak ada di repo config/skills maupun plugin — sisa lama?)"
    fi
  fi
  record_name "$entry" "$b"
done

report_dups

echo
if [ "$FAIL" -eq 0 ]; then
  echo "OK: semua skill terpasang sinkron dengan repo ($FOUND temuan)."
else
  echo "Ada $FOUND temuan — perbaiki (re-install --force / hapus sisa) lalu jalankan ulang."
fi
exit "$FAIL"