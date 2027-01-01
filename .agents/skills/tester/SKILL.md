---
name: tester
description: Write and run tests: GdUnit4 unit tests, path bot, performance smoke. Use when adding tests or hunting a bug.
---

# tester

1. Logic first: pure functions in `game/scripts/` with GdUnit4 tests in `game/tests/` (`test_*.gd`, `extends GdUnitTestSuite`).
2. Bug P/F -> reproduce with a failing test, then fix.
3. Levels: reachability test (`path-bot`). Performance: benchmark scene (`perf-budget`).
4. Local run (needs the GdUnit4 addon in `game/addons/gdUnit4`): `godot --headless --path game -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests`. CI runs it on every PR.
5. Picking the tests of a change: imports alone find only about half of them. Add modules loaded by name and files that a test reads as text. Before a merge run everything.
6. Is a test sharp? Break the code on purpose (flip a comparison, drop a line) and see if it fails. Close a proven gap with one narrow test, and check that a harmless rewrite of the code still passes.
7. Saves: also test a server that dies halfway, an answer that gets lost, the same request twice, and a file written by the real old version.
8. Report action, place, version and result in one line. Keep passed, skipped, not tested and failed apart: a green job may have run nothing.
