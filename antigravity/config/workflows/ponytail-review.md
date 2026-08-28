---
description: Review code diff for over-engineering, unneeded abstractions, and bloat
---

# Workflow: ponytail-review
**Command:** /ponytail-review
**Description:** Code review focused exclusively on over-engineering. Finds what to delete: reinvented stdlib, unneeded dependencies, speculative abstractions.

## Steps
1. Examine recent code changes or target diff.
2. Flag any over-engineered patterns (redundant helpers, unnecessary wrappers, speculative abstractions).
3. Output format: strictly one line per finding: `[file:line] what to cut -> what replaces it`.
