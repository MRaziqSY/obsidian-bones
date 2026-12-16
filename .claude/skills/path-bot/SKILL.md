---
name: path-bot
description: Prove every level is passable: reachability check from data plus a critical-path bot. Use for every new or changed level (idea I10).
---

# path-bot

1. Levels as data (grid or tilemap). `game/scripts/reachability.gd` checks that every goal is reachable with the real jump height and gap limits; `game/tests/test_reachability.gd` shows the pattern.
2. Add a test per level. A level that fails is not merged (W6).
3. Later: a bot uses the engine MCP (play, send input, screenshot) to walk the critical path nightly and report where it got stuck.
