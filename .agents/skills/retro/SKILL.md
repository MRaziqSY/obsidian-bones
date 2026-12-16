---
name: retro
description: Write a one-page retrospective and prune LESSONS so the kit does not grow back into calcium bones. Use after a milestone or release (idea I26).
---

# retro

1. Metrics from GitHub: `gh pr list --state merged --json createdAt,mergedAt` (cycle time), Issues per bug class, revisions per feature.
2. One page in `docs/decisions/retro-<date>.md`: what worked, what hurt, 3 lessons.
3. Add the 3 lessons to `bones/LESSONS.md` and delete lessons nobody needed for 2 milestones (keep it under 6 KB).
4. Review AGENTS.md rules past their review-by date with the owner.
