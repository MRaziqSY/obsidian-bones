---
name: cross-review
description: Get a PR reviewed by a different vendor than its author, read-only, and post it after the owner agrees. Use before merging any PR.
---

# cross-review

1. Run `pwsh scripts/bones.ps1 review <pr>`. It reads "Author model / CLI / vendor" from the PR body and picks a reviewer of ANOTHER vendor from `bones/profile.yaml` (`team.reviewer`, then the other team models).
2. The reviewer runs read-only (no edits, no posting). If it is missing, not signed in or out of quota, the script falls back to a fresh read-only session of the main AI (the Solo rule) and says so in the review header.
3. Show the owner the review (`logs/review-<pr>.md`) in 3-6 lines: verdict, blocking findings, your recommendation.
4. Only after the owner says yes: `pwsh scripts/bones.ps1 post-review <pr>`. Fix blocking findings in the same branch first if the owner wants.
5. Big PR (diff over 60 KB) or a visual change: `bones.ps1 review <pr> -Interactive` opens a full reviewer session instead.
