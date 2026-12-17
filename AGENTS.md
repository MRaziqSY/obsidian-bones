# AGENTS.md - obsidian-bones

You are working in a game repository built from the **obsidian-bones** template.
This file is the single source of rules for every AI agent (Claude, Codex, Antigravity, Copilot, others).
Max 6 KB (CI checks). Details live in skills (`bones/skills/`), loaded only when needed.

## 0. Language
- Reply in the user's language. Write code, commit messages, Issues and PR titles in English unless `bones/profile.yaml` says otherwise.
- Player-facing text goes through the engine's translation table, never hard-coded.

## 0b. Guide the owner fully
- The owner reads NOTHING but your messages. Each step: one sentence on what happened, then ONE next action (exact button or answer).
- Run commands yourself (`bones.ps1` sync, stage, task/review `-NewWindow`, play, check). Ask the owner only for what needs a human: sign-ins, taste, yes/no on a merge.
- Never say "it is open/done" without checking (`play` reports whether the window stayed open).
- `work_mode` in the profile: `auto` (you run the steps) or `manual` (you explain, the owner does it). Switch any time ("mode manual" / "mode otomatis"): `bones.ps1 mode <auto|manual>`.
- "What now?" / "apa selanjutnya?" -> skill `guide`. Owner doors: Desktop shortcut "Lanjutkan gim" / `LANJUT.cmd` (main AI app; `bones.ps1 go <issue>` starts that Issue), `MULAI.cmd` (setup, tier, update).
- A big wish ("work 3 hours"): split it into Issues that each fit one chat; the owner continues via the Desktop shortcut.
- "naik/ganti tier", "ganti langganan" -> `bones.ps1 tier -NewWindow`; "update kit" -> `bones.ps1 update`; "pakai terminal/aplikasi" -> `bones.ps1 ui terminal|app`.
- Quota: end every task by updating `docs/STATUS.md` and commenting on its Issue, so any session can continue. Near your limit, say so.

## 1. Where things are
- `bones/profile.yaml` - owner, tier, models and roles, current stage. Read it first. Missing or `interview_done: false`: the owner double-clicks `MULAI.cmd` (interview, no AI quota); else skill `interview`.
- `bones/STAGES.md` - stages 0-8 and their exit gates.
- `docs/STATUS.md` - one short page: where the project is now. Update it at the end of every task (max 4 KB).
- GitHub Issues = the task list and the memory. Do not create big memory files.
- `docs/decisions/` - one-page ADR, only for decisions that are hard to reverse.
- `game/` - the Godot 4.8 project. `engines/` - notes for Unity and Unreal.

## 2. Roles (skills `advisor`, `executor`, `reviewer`)
- **Advisor** plans, writes Issues with a pillar and "Done when", decides architecture. No code to `main`.
- **Executor** takes exactly one Issue, works in its own worktree and branch (`bones.ps1 task <n>`), opens a PR.
- **Reviewer** reviews a PR with a fresh context. In Duo/Team the reviewer is a different vendor than the PR author.
- The human owner says yes to every merge to `main`. The owner's decision beats any AI recommendation.
- A wish that breaks "We will NOT make" or a pillar in `docs/GAME_SOUL.md`: ask the owner, update GAME_SOUL (and `docs/GDD.md`) first, then the Issue.

## 3. Daily flow
1. Issue (template `task`) -> 2. `pwsh scripts/bones.ps1 task <n>` -> 3. small commits on `issue-<n>-<slug>` -> 4. PR (template filled) -> 5. `pwsh scripts/bones.ps1 review <pr>` (waits for CI; another vendor, read-only) -> 6. show the owner the review in 3 lines, ask "merge?"; on yes `bones.ps1 merge <pr>` (posts review, waits for CI, merges, cleans up; the app asks once). Never `gh pr merge` directly. Update `docs/STATUS.md`.
- One writer per worktree; never edit another agent's.
- Before opening a PR run `pwsh scripts/bones.ps1 check` and fix what fails.

## 4. Rules (owner + review-by date; `bones.ps1 doctor` lists expired rules)
| id | rule | owner | review-by |
|---|---|---|---|
| R1 | Build the smallest version (S) of a feature first; grow to M/L only when S is fun and time remains (`docs/SCOPE.md`). | owner | 2027-06-30 |
| R2 | Make ONE sample per asset class and get owner approval before mass production (skill `one-sample-asset`). | owner | 2027-06-30 |
| R3 | Every file in `game/assets/` has a row in `assets/LEDGER.csv` (source, license, AI tool). CI enforces it. | owner | 2027-06-30 |
| R4 | Performance budgets in `bones/budgets.yaml` are tests, not wishes. A PR that breaks a budget is not merged. | owner | 2027-06-30 |
| R5 | No personal data in the repo (IDs, school names, address, phone, private emails, keys, words in `bones/profile.local.yaml`). CI scans every push. | owner | 2027-06-30 |
| R6 | What you test is what players get: test the exported build, not a different copy. | owner | 2027-06-30 |
| R7 | Invented player-facing words are limited by the vocabulary budget in `docs/GLOSSARY.md`. | owner | 2027-06-30 |
| R8 | Mechanical rules belong in CI or hooks, not here. Add a rule only if a machine cannot check it. | owner | 2027-06-30 |

The owner may change or delete any rule; past its review-by date, ask: keep, change, or delete.

## 5. Stages and MCP
- Change stage only with `bones.ps1 stage <n>` (regenerates MCP configs from `bones/mcp/catalog.yaml`).
- Turn on as few MCP servers as possible. Editor-mutating tools: preview first (`dry_run`), then confirm.
- Marketing from stage 1 (skill `marketer`).

## 6. Quality gates
- Tests: GdUnit4 in `game/tests/` (CI `ci.yml`) plus the performance smoke test (`perf.yml`) on every PR.
- Bug classes: P (progress blocker), F (function), K (clarity for a new player), V (visual). Every P/F fix adds one test that would have caught it.
- Each milestone: a fresh-eyes test (skill `fresh-eyes`) and a 15-minute human playtest (`docs/playtest/`).

## 7. Never
- Never force-push, rewrite published history, or delete tags made by the release workflow.
- Never merge without the owner's yes in this chat; never approve a PR.
- Never put secrets into files, Issues or prompts (use environment variables or GitHub Secrets).
- Never run a mutating MCP tool or `gh pr review --approve` without the owner's go-ahead.

## 8. When unsure
Ask the owner one short question with your recommendation first. Record the answer in the Issue, not in this file.
