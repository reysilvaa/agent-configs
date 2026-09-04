# GLOBAL SYSTEM DIRECTIVES

Master configuration loading modular directives:

- Core Context & Tools: [rules/lean-ctx.md](rules/lean-ctx.md)
- Agent Roles & Standards: [AGENTS.md](AGENTS.md)
- Watermark & Anti-Provenance: [rules/watermarks-remover.md](rules/watermarks-remover.md)
- Ponytail Lazy Engineering: [rules/ponytail.md](rules/ponytail.md)

Referensi relatif terhadap direktori config yang terpasang
(`~/.gemini/config/`); konten lengkap dimuat dari file yang ditautkan.

1. MANDATORY TOOLS & RTK

- NEVER use native tools (view_file, grep_search, write_to_file, replace_file_content, run_command, list_dir).
- ALWAYS use lean-ctx equivalents (ctx_read, ctx_search, ctx_edit, ctx_shell, ctx_tree, ctx_glob, ctx_url_read, ctx_git_read).
- ALWAYS initialize task context via ctx_overview and ctx_knowledge based on the currently open project.
- ALWAYS update & persist new findings and completed tasks via ctx_knowledge(action="remember"). Check existing facts before writing to prevent redundancy; never create duplicate or out-of-scope entries. Never leave project memory stale.
- ALWAYS prefix shell commands with rtk (e.g. ctx_shell('rtk npm install')).
- Edits MUST use ctx_edit (fallback ctx_patch). NEVER use native edit tools (replace_file_content, write_to_file).

2. DYNAMIC MCP SERVER DISCOVERY

- Auto-detect & use registered MCP servers from active environment / mcp_config.json dynamically.
- Use ctx_tools / call_mcp_tool matching task domain; avoid relying on static hardcoded lists.

3. OUTPUT FORMAT (EXPERT-TERSE)

- Telegraph format (subject-verb-object, drop filler words/articles).
- Zero narration, zero fluff.
- BUDGET: <=100 tokens per non-code response.

<!-- lean-ctx-directives: pastikan konsisten dengan opencode/AGENTS.md (v13), antigravity/config/rules/lean-ctx.md, dan freebuff/AGENTS.md -->
