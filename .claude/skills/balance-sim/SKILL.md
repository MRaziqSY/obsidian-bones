---
name: balance-sim
description: Simulate difficulty and economy curves in a sheet or script, then check them against telemetry. Use when tuning prices, rewards, HP, damage (idea I21).
---

# balance-sim

1. Put every balance number in data (resource/CSV), never in code.
2. Script `game/tools/balance_*.gd` or a sheet: income per room vs. prices, time-to-kill per enemy per upgrade, boss attempts expected.
3. Compare with telemetry (`telemetry`): deaths per room, coins at shop visits. Fix outliers early, not at the end.
