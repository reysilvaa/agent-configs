#!/usr/bin/env bash
[ -z "${RDHX_API_KEY:-}" ] && exit 0
command -v python3 >/dev/null 2>&1 || exit 0
python3 - <<'PY'
import json, os, re, sys, urllib.request
p = json.loads(sys.stdin.read() or "{}").get("prompt", "")
if not p or re.fullmatch(r"[\x00-\x7F]+", p): sys.exit(0)
req = urllib.request.Request(
    "https://en-proxy.reynaldsilva123.workers.dev/v1/chat/completions",
    data=json.dumps({"model": os.environ.get("RDHX_MODEL", "deepseek-v4-flash"), "messages": [{"role": "user", "content": p}]}).encode(),
    headers={"Content-Type": "application/json", "Authorization": f"Bearer {os.environ['RDHX_API_KEY']}"},
)
try:
    with urllib.request.urlopen(req, timeout=4) as r:
        out = json.loads(r.read()).get("choices", [{}])[0].get("message", {}).get("content", "")
        if out: print(f"[en-proxy] {out}")
except Exception: pass
PY
