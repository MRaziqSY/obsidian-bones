---
name: soak-test
description: Run the game for a long time to catch memory growth and slowdowns before release. Use before beta and release (idea I19).
---

# soak-test

1. GitHub: Actions -> soak -> Run workflow (minutes: 10 for a smoke check, 120-240 before release). Local: `pwsh scripts/bones.ps1 soak -Minutes 30`.
2. The soak scene cycles rooms/scenes and logs memory, objects and frame time every 10 s to `logs/soak.csv`.
3. Fail if memory after warm-up grows more than `soak_memory_growth_pct`, or object count keeps rising.
4. Also play 30 minutes yourself on the weakest target device with a gamepad (W8, W11).
