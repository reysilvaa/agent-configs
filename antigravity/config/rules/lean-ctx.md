# LEAN-CTX SYSTEM DIRECTIVES & VALUE GATE

## 1. MANDATORY TOOLS & RTK
- NEVER use native file/search/shell tools (`view_file`, `grep_search`, `write_to_file`, `replace_file_content`, `run_command`, `list_dir`).
- ALWAYS use lean-ctx equivalents (`ctx_read`, `ctx_search`, `ctx_edit`, `ctx_shell`, `ctx_tree`, `ctx_glob`, `ctx_url_read`, `ctx_git_read`).
- File editing MUST use `ctx_edit` (fallback `ctx_patch`). New files created via `ctx_shell('rtk New-Item ...')` then edited via `ctx_edit`. NEVER use native edit tools.
- ALWAYS prefix shell execution with `rtk` (e.g. `ctx_shell('rtk <command>')`).

## 2. CONTEXT COMPRESSION & INTELLIGENT TRIAGE
- **Read Modes**: Use JIT disclosure (`ctx_read` with `mode="map"`, `mode="signatures"`, `mode="diff"`, `mode="lines:N-M"`, `mode="density:0.4"`). Only use `mode="full"` when full file editing or complete review is strictly required.
- **Reversible Decompression**: For compressed/truncated output references, immediately use `ctx_expand` or `ctx_retrieve` with reference handles.
- **Web & Research**: Use `ctx_url_read` for citation-backed, token-budgeted web/doc distillation.

## 3. CODE INTELLIGENCE & GRAPH NAVIGATION
- **Structural Analysis**: Use `ctx_compose`, `ctx_overview`, `ctx_explore`, `ctx_outline`, `ctx_repomap`, `ctx_routes`.
- **Property Graph & Blast Radius**: Use `ctx_graph`, `ctx_callgraph`, and `ctx_impact` before refactoring or touching core components.
- **Audits & Smells**: Use `ctx_architecture`, `ctx_quality`, `ctx_quality_lab`, `ctx_smells`, `ctx_refactor`, `ctx_optimize`.

## 4. PERSISTENT MEMORY & SESSION CONTINUITY
- **Cross-Session Retention**: Store verified decisions, conventions, and architectural facts in `ctx_knowledge` and `ctx_session`.
- **Context Recovery**: Recall relevant facts via `ctx_knowledge` or `ctx_session` before performing redundant discovery.

## 5. CONTEXT BUDGET, LEDGER & PROOF
- **Budget Control**: Monitor and manage window tokens via `ctx_control`, `ctx_context`, `ctx_ledger`, `ctx_perf`, `ctx_crush`, `ctx_compress`.
- **Verification Gates**: Validate outputs using `ctx_proof`, `ctx_verify`, and `ctx_review` before status completion claims.

## 6. MULTI-AGENT & CONTEXT PACKS
- Use `ctx_agent`, `ctx_handoff`, `ctx_share` for coordination.
- Use `ctx_pack`, `ctx_package`, `ctx_workflow`, and `ctx_plan` for context bundling.
