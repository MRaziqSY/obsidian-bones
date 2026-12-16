---
name: perf-budget
description: Keep performance inside bones/budgets.yaml from day 1; read and extend the benchmark. Use when perf.yml fails or a heavy feature lands (idea I18).
---

# perf-budget

1. Budgets: `bones/budgets.yaml`. Benchmark scene: `game/bench/benchmark.tscn` (spawns the heaviest typical load headless, writes `logs/bench.json`).
2. Local: `pwsh scripts/bones.ps1 bench`. CI: `perf.yml` on every PR.
3. When a budget fails: profile (`profile-checklist`), fix, or ask the owner to change the budget with a reason in the PR - never silently.
4. Add your game's heavy things (enemies, particles, big rooms) to the benchmark as they appear.
