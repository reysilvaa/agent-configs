---
description: Whole-repo audit for over-engineering, bloat, and redundant abstractions
---

# Workflow: ponytail-audit
**Command:** /ponytail-audit
**Description:** Scans the active repository to produce a ranked list of complexity to delete, simplify, or replace with stdlib/platform native features.

## Steps
1. Scan repository structure and dependencies.
2. Identify reinvented standard library utilities, unused dependencies, and speculative wrappers.
3. Output ranked findings by complexity reduction potential. One-shot report; does not modify code.
