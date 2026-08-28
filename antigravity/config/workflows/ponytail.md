---
description: Activate Ponytail lazy senior developer mode (YAGNI, minimal code, stdlib first)
---

# Workflow: ponytail
**Command:** /ponytail
**Description:** Forces the laziest solution that actually works: shortest diff, standard library over dependencies, deletion over addition.

## Directives
1. Stop at the first rung that holds:
   - Does this need to exist? (YAGNI)
   - Does it already exist in the codebase? Reuse it.
   - Does stdlib / native platform do this? Use it.
   - Does an installed dependency do this? Use it.
   - Can it be one line? Make it one line.
   - Write minimum code that works.
2. Respect trust boundaries: never be lazy about validation, security, or error handling.
3. Mark intentional simplifications with `// ponytail: <ceiling>`.
