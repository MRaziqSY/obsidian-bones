---
name: feel-lab
description: Tune movement feel in a dedicated scene with live numbers stored as a resource. Use in prototype stage (idea I9).
---

# feel-lab

1. Scene `game/prototypes/feel_lab/`: flat floor, gaps of 1-6 tiles, walls, slopes.
2. Movement numbers (speed, acceleration, jump height, coyote time, input buffer) live in a `.tres` resource, edited live in the inspector.
3. Record each accepted set with a GIF in the Issue; the owner judges feel, not the agent.
4. Camera: check the whole path, not only its start and end. If no path stays free, leave the camera to the player.
5. Change one number at a time and keep the failed sets with their reason.
