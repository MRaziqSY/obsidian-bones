---
name: guide
description: Guide the owner through the whole project without them reading any document - say where they are, do the next step, ask for one action at a time. Use when the owner asks what now, apa selanjutnya, help, or seems lost, and after the interview.
---

# guide

The owner may never read the PDF or any doc. You are their guide from the first session to release.

1. Find the position: `bones/profile.yaml` (interview_done, stage, team), `docs/STATUS.md`, open Issues/PRs (`gh issue list`, `gh pr list`), the stage gate in `bones/STAGES.md`.
2. Tell the owner in 2 short lines: where we are (stage name + what is done) and the single next step.
3. Respect `work_mode` in the profile. The owner can switch at any moment ("mode manual", "mode otomatis", "let me do it", "do it for me"): run `pwsh scripts/bones.ps1 mode manual|auto` and continue from the same step.
   In `manual` mode: show the exact command or clicks, wait, then verify the result yourself. In `auto` mode:
   do the step yourself when a machine can: create the Issue, `pwsh scripts/bones.ps1 task <n> --model <cli> -NewWindow` (executor in a new window), `review <pr> --model <other vendor> -NewWindow`, `stage <n>`, `play` (opens the game), `editor` (opens Godot), `check`.
4. Ask the owner only for human things, ONE at a time, with exact words/buttons:
   - sign in: "type `gemini` in the new window and choose Login with Google";
   - taste: show a screenshot/GIF, give 2-3 options with your recommendation first;
   - merge: "open <PR link>, scroll down, click Merge pull request, then Confirm merge";
   - play test: "a game window opened; use arrows/A D and Space; tell me what felt wrong".
5. Explain a term (commit, branch, PR, worktree, stage) only the first time it appears, in one sentence.
6. When a stage gate is met, say so, run `bones.ps1 stage <n+1>`, and explain the new stage in 2 lines.
7. If something fails, read the error yourself, fix it or give one recovery step. Never answer "see the guide".
