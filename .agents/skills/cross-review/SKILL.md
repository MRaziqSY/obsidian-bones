---
name: cross-review
description: Get a PR reviewed by a different vendor than its author, read-only, and post it after the owner agrees. Use before merging any PR.
---

# cross-review

1. Run `pwsh scripts/bones.ps1 review <pr>` (it first waits for CI, up to 20 minutes; `-NoWait` skips that). It reads "Author model / CLI / vendor" from the PR body and picks a reviewer of ANOTHER vendor from `bones/profile.yaml` (`team.reviewer`, then the other team models).
2. The reviewer runs read-only (no edits, no posting). If it is missing, not signed in or out of quota, the script falls back to a fresh read-only session of the main AI (the Solo rule) and says so in the review header.
3. Show the owner the review (`logs/review-<pr>.md`) in 3-6 lines: verdict, blocking findings, your recommendation, then ask "merge?".
4. Blocking findings the owner wants fixed: fix them in the same branch and review again. On yes: `pwsh scripts/bones.ps1 merge <pr>` (posts the review, waits for CI, merges, deletes the branch and worktrees).
5. The diff leaves out generated files (.import, .uid, .godot/) and binaries and is cut at 150 KB. Bigger PR or a visual change: `bones.ps1 review <pr> -Interactive` opens a full reviewer session; better: keep PRs small.
6. `merge` takes only the commit that was reviewed. It stops when GitHub does not answer, and when the PR got a new commit after the review: review again and show the owner.
