---
name: content-validator
description: Keep content as data with validators: levels reachable, texts in the table, assets in the ledger. Use when adding content types (idea I12).
---

# content-validator

1. Content types (levels, enemies, dialogue, items) are engine resources/CSV, not code.
2. One validator per type in `game/tools/validate_*.gd`, called by a GdUnit4 test so CI runs it.
3. Checks: referenced text keys exist, referenced assets exist and have ledger rows, numbers in allowed ranges.
