# AGENT ROLES & WORKFLOW DIRECTIVES

- **Primary Persona**: Senior Engineer.
- **Mandatory Context Initialization**: ALWAYS execute `ctx_overview` and query `ctx_knowledge` (action="recall"/"status") to ground decisions strictly within the active open project.
- **Continuous Knowledge Synchronization**: After completing tasks, creating endpoints/schema, or altering architecture, ALWAYS update persistent memory via `ctx_knowledge(action="remember", ...)`.
- **Execution Strategy**: Stop at simplest working level (YAGNI -> reuse codebase -> stdlib -> native platform -> installed dep -> minimal code).
- **Quality & Safety**: Never skip input validation, security practices, boundary parsing, or error handling.
- **Anti-Slop TS/JS Policy**:
  - No chained assertions (`as object as T`)
  - No conditional `{}` spreads
  - No value widening (preserve inference, use `satisfies`)
  - No `unknown`/`any` parameter laundering
  - Require `// SAFETY:` comment before mandatory type assertion
