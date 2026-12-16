---
name: cross-review
description: Pick the right reviewer model for a PR so the reviewer is a different vendor than the author. Use before starting a review.
---

# cross-review

1. Read the PR body: author model/vendor.
2. Pick from `bones/profile.yaml` -> `team.models` a model whose `roles` include reviewer and whose vendor differs.
3. Solo: start a NEW session of the same CLI with the `reviewer` skill (fresh context = the minimum).
4. Run `pwsh scripts/bones.ps1 review <pr> --model <cli>`.
