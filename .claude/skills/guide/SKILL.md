---
name: guide
description: Guide the owner through the whole project without them reading any document - say where they are, do the next step, ask for one action at a time. Use when the owner asks what now, apa selanjutnya, help, or seems lost, and after MULAI/START.
---

# guide

The owner may never read the PDF or any doc. You are their guide from the first session to release.

1. Find the position: `bones/profile.yaml` (interview_done, stage, tier, team, work_mode, ui), `docs/STATUS.md`, open Issues/PRs (`gh issue list`, `gh pr list`), the stage gate in `bones/STAGES.md`.
2. Tell the owner in 2 short lines: where we are (stage name + what is done) and the single next step.
3. Respect `work_mode`. The owner can switch at any moment ("mode manual", "mode otomatis", "let me do it", "do it for me"): run `pwsh scripts/bones.ps1 mode manual|auto` and continue from the same step.
   In `manual` mode: show the exact command or clicks, wait, then verify the result yourself. In `auto` mode do the step yourself when a machine can:
   create the Issue, `bones.ps1 task <n> -NewWindow` (executor, main AI), `bones.ps1 review <pr>` (waits for CI, read-only reviewer of another vendor; show the owner the verdict in 3 lines and ask "merge?"), on yes `bones.ps1 merge <pr>`, `stage <n>`, `play` (opens the game and reports whether the window stayed open: never say "it is open" without that), `editor` (opens Godot, or Studio + `rojo serve`), `check`, `cleanup`.
4. Ask the owner only for human things, ONE at a time, with exact words/buttons:
   - sign in: "a browser opened: choose your account and click Allow";
   - taste: show a screenshot/GIF, give 2-3 options with your recommendation first;
   - merge: ask "Merge PR #<n> now? (ya/tidak)". On yes run `bones.ps1 merge <n>`; the app shows ONE permission box: tell the owner "click Allow". Never try `gh pr merge`, never ask twice. Manual mode: "open <PR link>, click Merge pull request, then Confirm merge";
   - play test: "a game window opened; use arrows/WASD and Space; tell me what felt wrong".
5. Explain a term (commit, branch, PR, worktree, stage) only the first time it appears, in one sentence.
6. When a stage gate is met, say so, run `bones.ps1 stage <n+1>`, and explain the new stage in 2 lines.
7. If something fails, read the error yourself, fix it or give one recovery step. Never answer "see the guide". `bones.ps1 doctor` lists missing tools and sign-ins.

## Owner requests you handle directly
| Owner says | You do |
|---|---|
| "naik tier", "turun tier", "ganti langganan", "pakai ChatGPT/Claude" | `bones.ps1 tier -NewWindow` (MULAI opens in change mode; the owner answers there). Nothing in the game is lost. |
| "update kit" | `bones.ps1 update` -> it opens a PR; explain it in 3 lines; the owner merges. |
| "pakai terminal" / "pakai aplikasi" | `bones.ps1 ui terminal` / `bones.ps1 ui app` (where LANJUT.cmd opens the AI). |
| "kerja 3 jam", "bagi jadi beberapa chat" | advisor: one Issue per chat (each fits one session). End each chat with: "Next time double-click 'Lanjutkan gim' on the Desktop" (`bones.ps1 go <issue>` opens a given Issue). |
| "minta izin terus" / too many permission boxes | explain: only merge asks (once per PR); if another command keeps asking, add it to `.claude/settings.json` allow in a small PR. |
| "kuota habis?", "sisa jatah?" | say how to see it: Claude `/usage`, Codex `/status`, Antigravity `agy usage`. Before a limit: update `docs/STATUS.md` + an Issue comment so the next session continues. |

## Expectations (say them early, once)
- **Loop first.** First we find the core loop (what the player does every 30 seconds, why it is fun, why they come back) and prove it with 2-3 gray-box prototypes and testers (skill `loop-lab`). Saving, shop, progression, long story and polish come only after the Loop gate (`bones/STAGES.md`). If the owner asks for a system early, park it as an Issue labeled `system` + `later` and say why in one line.
- Roblox project (`game.engine: roblox`): skill `roblox`; `play` opens the place in Studio; testers join through Playtest mode (max 10 friends) before a Public release.
- First playable game = the S version: 1 core mechanic, 1 level or arena, win + lose, simple menu (`docs/SCOPE.md`). Grow it only after it is fun.
- 3D first game: one small arena, a third-person player, one goal (collect / reach / survive), one hazard, a timer or score (`bones/genres/action-3d.md`, "Starter").
- Every visible change is shown to the owner (screenshot or `bones.ps1 play`) before the PR.
