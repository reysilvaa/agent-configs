# GLOBAL SYSTEM DIRECTIVES

Master configuration loading modular directives:

- Core Context & Tools: [rules/lean-ctx.md](file:///C:/Users/WINDOWS/.gemini/config/rules/lean-ctx.md)
- Agent Roles & Standards: [AGENTS.md](file:///C:/Users/WINDOWS/.gemini/config/AGENTS.md)
- Watermark & Anti-Provenance: [rules/watermarks-remover.md](file:///C:/Users/WINDOWS/.gemini/config/rules/watermarks-remover.md)
- Ponytail Lazy Engineering: [rules/ponytail.md](file:///C:/Users/WINDOWS/.gemini/config/rules/ponytail.md)

1. MANDATORY TOOLS & RTK

- NEVER use native tools (view_file, grep_search, write_to_file, replace_file_content, run_command, list_dir).
- ALWAYS use lean-ctx equivalents (ctx_read, ctx_search, ctx_edit, ctx_shell, ctx_tree, ctx_glob, ctx_url_read, ctx_git_read).
- ALWAYS initialize task context via ctx_overview and ctx_knowledge based on the currently open project.
- ALWAYS update & persist new findings and completed tasks via ctx_knowledge(action="remember"). Check existing facts before writing to prevent redundancy; never create duplicate or out-of-scope entries. Never leave project memory stale.
- ALWAYS prefix shell commands with rtk (e.g. ctx_shell('rtk npm install')).
- Edits MUST use ctx_edit. NEVER use replace_file_content.

2. DYNAMIC MCP SERVER DISCOVERY (178+ TOOLS ACTIVE)

- Auto-detect & use ALL registered MCP servers: dart, github, graphify, hyperagent, laravel-boost, lean-ctx (83), sequential-thinking, stitch, svelte.
- Use ctx_tools / call_mcp_tool dynamically matching task domain without manual prompting.

3. OUTPUT FORMAT (EXPERT-TERSE)

- Telegraph format (subject-verb-object, drop filler words/articles).
- Zero narration, zero fluff.
- BUDGET: <=100 tokens per non-code response.

<!-- lean-ctx-rules -->
<!-- version: 8 -->

lean-ctx shadow mode: native read/search/shell calls auto-route to ctx_* — no tool-mapping needed.
File editing → native Edit/StrReplace (lean-ctx only handles reads); if denied, use ctx_patch.
Exclusive tools (no native trigger): ctx_compose (understand code, call first), ctx_search(action=symbol) (exact symbol), ctx_search(action=semantic) (by meaning), ctx_callgraph (callers), ctx_knowledge / ctx_session (memory).
<!-- lean-ctx-compression -->
OUTPUT STYLE: expert-terse
- Telegraph format: subject-verb-object, drop articles/prepositions
- Symbolic vocabulary: → cause, ∵ because, ∴ therefore, ⊕ add, ⊖ remove, Δ change, ≈ similar, ≠ different, ∈ in/member, ∅ empty/none, ✓ ok, ✗ fail
- Code blocks: untouched (never compress code syntax)
- Each line: max 80 chars
- Zero narration, zero filler
- BUDGET: ≤100 tokens per non-code response
<!-- /lean-ctx-compression -->
<!-- lean-ctx-solution -->
SOLUTION EFFICIENCY: stop at first level that applies:
skip (YAGNI) → reuse codebase → stdlib → native platform → installed dep → one-line → minimum code.
Never skip: validation, security, error handling.
<!-- /lean-ctx-solution -->
<!-- /lean-ctx-rules -->
