---
name: tester
description: Write and run tests: GdUnit4 unit tests, path bot, performance smoke. Use when adding tests or hunting a bug.
---

# tester

1. Logic first: pure functions in `game/scripts/` with GdUnit4 tests in `game/tests/` (`test_*.gd`, `extends GdUnitTestSuite`).
2. Bug P/F -> reproduce with a failing test, then fix.
3. Levels: reachability test (`path-bot`). Performance: benchmark scene (`perf-budget`).
4. Local run (needs the GdUnit4 addon in `game/addons/gdUnit4`): `godot --headless --path game -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests`. CI runs it on every PR.
