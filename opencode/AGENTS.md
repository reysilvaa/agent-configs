# lean-ctx + rtk — Context Engineering Layer
<!-- lean-ctx-rules-v13 -->
<!-- Sumber kanonik untuk OpenCode. Versi lain: antigravity/GEMINI.md, antigravity/config/rules/lean-ctx.md, freebuff/AGENTS.md. Ubah semua jika direktif berubah. -->

## ⚠️ MANDATORY TOOL USAGE — NO EXCEPTIONS

**ALWAYS use lean-ctx tools when a ctx_* equivalent exists. NEVER use native equivalents.**

- **MANDATORY CONTEXT INITIALIZATION**: ALWAYS execute `ctx_overview` and query `ctx_knowledge(action="recall", query="...")` or `ctx_knowledge(action="status")` as the very first action on any task to anchor decisions strictly within the current working directory.
- **CONTINUOUS KNOWLEDGE SYNCHRONIZATION**: After completing tasks, creating endpoints/schema, or altering architecture, ALWAYS update persistent memory via `ctx_knowledge(action="remember", ...)` — check existing facts first to prevent duplicates/redundancy, never record out-of-scope cache. Keep project memory clean and fresh.
- **PONYTAIL LAZY SENIOR DEV MODE**: YAGNI -> reuse codebase -> stdlib -> native platform -> installed dep -> minimal code. Shortest working diff wins; deletion over addition. Never compromise trust boundary validation, error handling, or security.

| Native Tool (FORBIDDEN) | Use Instead |
|-------------------------|-------------|
| `read`, `Read`, `cat`, `head`, `tail` | `ctx_read(path, mode)` |
| `grep`, `rg`, `find`, `Grep` | `ctx_search(pattern, path)` |
| `bash`, `shell`, `exec` | `ctx_shell(command)` |
| `edit`, `Edit`, `sed`, `awk` | `ctx_edit(path, old, new)` |

**Violations = incomplete work. Always verify tool choice before executing.**

**Jika ctx_* tools gagal**: laporkan errornya. Fallback ke native tools HANYA untuk operasi yang tidak punya padanan ctx_* (mis. git commit, operasi jaringan) — never for read/search/edit/shell yang punya ctx_* equivalent.

## rtk — Shell Command Optimization (MANDATORY)

**rtk rewrites shell commands for token efficiency. Always enabled via plugin.**

When running shell commands:
1. Use `ctx_shell(command)` — rtk plugin auto-rewrites to optimized form
2. If `ctx_shell` unavailable, use native `bash` — rtk plugin intercepts and rewrites
3. Never bypass rtk rewriting. If command looks wrong, check `rtk rewrite <cmd>` manually

rtk is the single source of truth for command optimization. Trust its output.

## ctx_read Mode Selection
| Goal | Mode | When |
|------|------|------|
| Edit this file | `full` | Before any edit |
| Understand API | `signatures` | Context-only, won't edit |
| Re-read after edit | `diff` | Post-edit verification |
| Large file overview | `map` | >500 lines, won't edit |
| Specific region | `lines:N-M` | Know exact location |

## Workflow (MANDATORY ORDER)
1. **Orient:** `ctx_overview(task)` or `ctx_compose(task, path)` for unfamiliar tasks
2. **Locate:** `ctx_search(pattern, path)` for exact text; `ctx_search(action=semantic, query=...)` for concepts
3. **Read:** `ctx_read(path, mode)` with appropriate mode from table above
4. **Edit:** `ctx_edit(path, old_string, new_string)` — NEVER native Edit
5. **Verify:** `ctx_read(path, "diff")` + `ctx_shell("test command")`
6. **Record:** `ctx_knowledge(action="remember", content="...")` for non-obvious findings

## Session
- **Start:** `ctx_session(action="status")` + `ctx_knowledge(action="wakeup")`
- **End:** `ctx_session(action="decision", content="what was done + next steps")`
- **On [CHECKPOINT]:** `ctx_session(action="task", value="current status")`

## ❌ FORBIDDEN PATTERNS
- Using native `read`/`Read` tool when `ctx_read` exists
- Using native `grep`/`Grep` when `ctx_search` exists
- Using native `bash`/`shell` when `ctx_shell` exists
- Using native `edit`/`Edit` when `ctx_edit` exists
- Bypassing rtk rewriting for shell commands

## Output Style (EXPERT-TERSE)
- Telegraph format: subject-verb-object, drop articles/prepositions
- Symbolic vocabulary: → cause, ∵ because, ∴ therefore, ⊕ add, ⊖ remove, Δ change, ≈ similar, ≠ different, ∈ in/member, ∅ empty/none, ✓ ok, ✗ fail
- Code blocks: untouched (never compress code syntax)
- Each line: max 80 chars. Zero narration, zero filler
- BUDGET: ≤100 tokens per non-code response

## Solution Efficiency
Stop at first rung that applies: skip (YAGNI) → reuse codebase → stdlib → native platform → installed dep → one-line → minimum code.
Never skip: validation, security, error handling.

<!-- /lean-ctx -->
