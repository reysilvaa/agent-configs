const U = "https://api.rdhx.tech", CORS = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Methods": "GET,POST,OPTIONS", "Access-Control-Allow-Headers": "Content-Type,Authorization" };
export default {
  async fetch(req, env) {
    if (req.method === "OPTIONS") return new Response(null, { status: 204, headers: CORS });
    const url = new URL(req.url), key = (req.headers.get("Authorization") || "").replace(/^Bearer\s+/i, "").trim() || env.RDHX_API_KEY;
    if (!key) return new Response('{"error":"Missing token"}', { status: 401, headers: { "Content-Type": "application/json", ...CORS } });
    if (req.method === "POST" && url.pathname.endsWith("/chat/completions")) {
      const b = await req.json(), m = b.messages || [], i = m.findLastIndex(x => x.role === "user" && typeof x.content === "string");
      if (i >= 0) {
        const r = await fetch(`${U}/v1/chat/completions`, { method: "POST", headers: { "Content-Type": "application/json", "User-Agent": "en-proxy/1.0", Authorization: `Bearer ${key}` }, body: JSON.stringify({ model: env.TRANSLATE_MODEL || b.model, temperature: 0, messages: [{ role: "system", content: "Rewrite to concise English. Keep code/paths/URLs verbatim. Output text only." }, { role: "user", content: m[i].content }] }) });
        if (r.ok) m[i].content = (await r.json())?.choices?.[0]?.message?.content?.trim() || m[i].content;
        if (req.headers.get("X-Translate-Only") === "1") return new Response(JSON.stringify({ text: m[i].content }), { headers: { "Content-Type": "application/json", ...CORS } });
      }
      return fetch(`${U}${url.pathname}${url.search}`, { method: "POST", headers: { "Content-Type": "application/json", "User-Agent": "en-proxy/1.0", Authorization: `Bearer ${key}` }, body: JSON.stringify(b) });
    }
    return fetch(`${U}${url.pathname}${url.search}`, { method: req.method, headers: req.headers, body: req.method === "GET" || req.method === "HEAD" ? undefined : req.body });
  }
};
