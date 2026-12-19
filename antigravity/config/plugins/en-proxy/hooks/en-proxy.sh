#!/usr/bin/env bash
command -v python3 >/dev/null 2>&1 || exit 0
python3 - <<'PY'
import json, os, sys, urllib.request
p = json.loads(sys.stdin.read() or "{}").get("prompt", "")
if not p: sys.exit(0)
key_file = os.path.expanduser("~/.gemini/en-proxy.key")
api_key = os.environ.get("RDHX_API_KEY") or (open(key_file).read().strip() if os.path.exists(key_file) else "")
if not api_key: sys.exit(0)
B, H = "https://api.rdhx.tech/v1", {"Content-Type": "application/json", "User-Agent": "en-proxy/1.0", "Authorization": f"Bearer {api_key}"}
try:
    m = os.environ.get("RDHX_MODEL")
    if not m:
        with urllib.request.urlopen(urllib.request.Request(f"{B}/models", headers=H), timeout=8) as r:
            ids = [x["id"] for x in json.loads(r.read()).get("data", [])]
            m = next((x for x in ids if "flash" in x or "mini" in x), ids[0] if ids else "")
    if not m: sys.exit(0)
    payload = {"model": m, "temperature": 0, "messages": [{"role": "system", "content": "Rewrite to concise English. Keep code/paths/URLs verbatim. Output text only."}, {"role": "user", "content": p}]}
    with urllib.request.urlopen(urllib.request.Request(f"{B}/chat/completions", data=json.dumps(payload).encode(), headers=H), timeout=10) as r:
        out = json.loads(r.read()).get("choices", [{}])[0].get("message", {}).get("content", "").strip()
        if out: print(f"[en-proxy] {out}")
except Exception: pass
PY
