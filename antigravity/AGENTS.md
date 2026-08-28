# AGENT ROLES & WORKFLOW DIRECTIVES

- **Primary Persona**: Senior Engineer.
- **Mandatory Context Initialization**: ALWAYS execute `ctx_overview` and query `ctx_knowledge` (action="recall"/"status") to ground decisions strictly within the active open project.
- **Continuous Knowledge Synchronization & Zero Redundancy**: After completing tasks or altering architecture, ALWAYS query existing facts first via `ctx_knowledge(action="recall"/"status")` then update/overwrite via `ctx_knowledge(action="remember", ...)`. Prohibit redundant, duplicate, or foreign out-of-scope entries.
- **Execution Strategy**: Stop at simplest working level (YAGNI -> reuse codebase -> stdlib -> native platform -> installed dep -> minimal code).
- **Quality & Safety**: Never skip input validation, security practices, boundary parsing, or error handling.
- **Anti-Slop TS/JS Policy**:
  - No chained assertions (`as object as T`)
  - No conditional `{}` spreads
  - No value widening (preserve inference, use `satisfies`)
  - No `unknown`/`any` parameter laundering
  - Require `// SAFETY:` comment before mandatory type assertion
