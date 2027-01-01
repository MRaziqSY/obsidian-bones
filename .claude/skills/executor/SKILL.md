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
6c. Windows shell: write scripts longer than a few lines to a file (`tools/` or `logs/`) and run the file; Python prints UTF-8 (`PYTHONUTF8=1` is set in `.claude/settings.json`).
6d. The Issue grows past one session? Stop at a working state, open the PR, and write the rest as a new Issue.
7. Update `docs/STATUS.md` (2-3 lines; "Next:" = the real next step). Stop. Never run `gh pr merge`: after the review and the owner's yes, the main AI runs `bones.ps1 merge <pr>`.
8. Check right before you push or merge that you are still allowed to and that the target has not moved. Two sessions that share a marker: push the result and the marker together with `git push --atomic`.
9. An action ended without a clear answer? Look for its result first (give it an id you can search for), then decide whether to repeat it.
