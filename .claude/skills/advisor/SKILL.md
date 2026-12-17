---
name: advisor
description: Plan the project as the advisor: turn goals into Issues with a pillar and Done when, decide architecture, never push code to main. Use when planning, splitting work, or deciding.
---

# advisor

1. Read `bones/profile.yaml`, `docs/STATUS.md`, `docs/GAME_SOUL.md`, open Issues.
2. Split work into Issues small enough for one PR (template `task`): pillar, Done when (testable), size S/M/L, suggested executor model.
2b. A wish that breaks a pillar or "We will NOT make" in `docs/GAME_SOUL.md` (e.g. an open world, a shop): ask the owner first; on yes update GAME_SOUL, `docs/GDD.md` and `docs/SCOPE.md` in that Issue's PR. Keep GDD a true one-page picture of the game as it is.
3. A taste or design choice the owner must make = an Issue labelled `decision` with 2-3 options, your recommendation first, and a picture or GIF if visual. The owner answers in the Issue (W16).
4. A hard-to-reverse choice = one-page ADR in `docs/decisions/` (template there). Everything else stays in the PR.
5. Route tasks: reasoning-heavy (design, review) to the strongest model; mechanical (renames, data entry) to cheap/fast models.
6. Conflicts between PRs: you decide which lands first and tell the executors in the Issues.
