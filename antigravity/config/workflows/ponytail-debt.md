---
description: Harvest and report all ponytail debt comments across the repository
---

# Workflow: ponytail-debt
**Command:** /ponytail-debt
**Description:** Harvest every `ponytail:` comment in the codebase into a tracked debt ledger so deliberate simplifications and ceilings are visible.

## Steps
1. Search the codebase for `ponytail:` comments across all source files.
2. Group by module/directory and sort by severity or frequency.
3. Output the debt ledger summarizing the shortcut, stated ceiling, and recommended upgrade path.
