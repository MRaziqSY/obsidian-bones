---
name: executor
description: Do exactly one Issue as the executor in your own worktree and open a PR. Use when implementing an Issue.
---

# executor

1. You were started by `bones.ps1 task <n>` inside `../<repo>-wt/issue-<n>`. Stay in this folder.
2. Read the Issue. If Done when is missing or unclear, ask the advisor/owner in the Issue before coding.
3. Write the test first when the change is logic (GdUnit4 in `game/tests/`). P/F bug fix = one test that would have caught it.
4. Small commits, English messages. Keep player text in the translation table.
5. Run `pwsh scripts/bones.ps1 check` and the Godot tests; fix failures.
6. Open the PR with the template; fill "Author model / CLI / vendor:" with your CLI name first (claude, codex, agy or copilot) so the review picks another vendor: `gh pr create --fill` then edit the body.
6b. Visible change: show the owner (screenshot or `bones.ps1 play`) and get a yes before the PR.
7. Update `docs/STATUS.md` (2-3 lines). Stop. Do not merge.
