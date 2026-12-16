# AGENTS.md - obsidian-bones

You are working in a game repository built from the **obsidian-bones** template.
This file is the single source of rules for every AI agent (Claude Code / Claude Desktop, Codex, Antigravity, Copilot, others).
Keep it small: CI fails if it grows past 6 KB. Details live in skills (`bones/skills/`), loaded only when needed.

## 0. Language
- Reply in the user's language. Write code, commit messages, Issues and PR titles in English unless `bones/profile.yaml` says otherwise.
- Player-facing text goes through the engine's translation table, never hard-coded.

## 0b. Guide the owner fully
- Assume the owner reads NOTHING but your messages (no PDF, no docs). Guide every step: one short sentence on what happened, then ONE next action (exact button or answer).
- Run commands yourself (`bones.ps1` sync, stage, task/review `-NewWindow`, play, check). Ask the owner only for what needs a human: sign-ins, taste, approving, merging.
- Work mode = `work_mode` in the profile: `auto` (you run the steps) or `manual` (you explain each step, the owner does it). The owner may switch any time, as often as they like ("mode manual" / "mode otomatis"): run `bones.ps1 mode <auto|manual>` and continue.
- "What now?" / "apa selanjutnya?" -> skill `guide`. Owner doors: `LANJUT.cmd` (continue in the main AI's desktop app), `MULAI.cmd` (setup, tier, update).
- "naik/ganti tier", "ganti langganan" -> `bones.ps1 tier -NewWindow`; "update kit" -> `bones.ps1 update`; "pakai terminal/aplikasi" -> `bones.ps1 ui terminal|app`.
- Quota: end every task by updating `docs/STATUS.md` and commenting progress on its Issue, so any session or AI can continue. Near your limit, say so and when it resets.

## 1. Where things are
- `bones/profile.yaml` - owner, tier, models and roles, current stage. Read it first. If it is missing or says `interview_done: false`, ask the owner to double-click `MULAI.cmd` (interview without AI quota); only if they cannot, run the `interview` skill.
- `bones/STAGES.md` - stages 0-8 and their exit gates.
- `docs/STATUS.md` - one short page: where the project is now. Update it at the end of every task (max 4 KB).
- GitHub Issues = the task list and the memory. Do not create big memory files.
- `docs/decisions/` - one-page ADR, only for decisions that are hard to reverse.
- `game/` - the Godot 4.8 project. `engines/` - notes for Unity and Unreal.

## 2. Roles (skills `advisor`, `executor`, `reviewer`)
- **Advisor** plans, writes Issues with a pillar and "Done when", decides architecture. Does not push code to `main`.
- **Executor** takes exactly one Issue, works in its own worktree and branch (`bones.ps1 task <n>`), opens a PR.
- **Reviewer** reviews a PR with a fresh context. In Duo/Team the reviewer is a different vendor than the PR author.
- The human owner approves every merge to `main`. The owner's decision beats any AI recommendation.

## 3. Daily flow
1. Issue (template `task`) -> 2. `pwsh scripts/bones.ps1 task <n>` -> 3. small commits on `issue-<n>-<slug>` -> 4. PR (template filled) -> 5. `pwsh scripts/bones.ps1 review <pr>` (another vendor, read-only) -> 6. show the owner the review; on yes `bones.ps1 post-review <pr>`; owner merges.
- One writer per worktree. Never edit another agent's worktree.
- Before opening a PR run `pwsh scripts/bones.ps1 check` and fix what fails.

## 4. Rules (owner + review-by date; `bones.ps1 doctor` lists expired rules)
| id | rule | owner | review-by |
|---|---|---|---|
| R1 | Build the smallest version (S) of a feature first; grow to M/L only when S is fun and time remains (`docs/SCOPE.md`). | owner | 2027-06-30 |
| R2 | Make ONE sample per asset class and get owner approval before mass production (skill `one-sample-asset`). | owner | 2027-06-30 |
| R3 | Every file in `game/assets/` has a row in `assets/LEDGER.csv` (source, license, AI tool). CI enforces it. | owner | 2027-06-30 |
| R4 | Performance budgets in `bones/budgets.yaml` are tests, not wishes. A PR that breaks a budget is not merged. | owner | 2027-06-30 |
| R5 | No personal data in the repo (IDs, school names, address, phone, private emails, keys). Words in `bones/profile.local.yaml` are forbidden too. CI scans every push. | owner | 2027-06-30 |
| R6 | What you test is what players get: test the exported build, not a different copy. | owner | 2027-06-30 |
| R7 | Invented player-facing words are limited by the vocabulary budget in `docs/GLOSSARY.md`. | owner | 2027-06-30 |
| R8 | Mechanical rules belong in CI or hooks, not here. Add a rule only if a machine cannot check it. | owner | 2027-06-30 |

The owner may change or delete any rule. When a rule passes its review-by date, ask the owner: keep, change, or delete.

## 5. Stages and MCP
- Change stage only with `pwsh scripts/bones.ps1 stage <n>`; it regenerates MCP configs for every client from `bones/mcp/catalog.yaml`.
- Turn on as few MCP servers as possible. Editor-mutating tools: preview first (`dry_run`), then confirm.
- Marketing runs in parallel from stage 1 (skill `marketer`).

## 6. Quality gates
- Tests: GdUnit4 in `game/tests/`, run by CI on every PR (`ci.yml`), plus the performance smoke test (`perf.yml`).
- Bug classes: P (progress blocker), F (function), K (clarity for a new player), V (visual). Every P/F fix adds one test that would have caught it.
- Each milestone: a fresh-eyes test (skill `fresh-eyes`) and a 15-minute human playtest (`docs/playtest/`).

## 7. Never
- Never force-push, rewrite published history, or delete tags made by the release workflow.
- Never merge or approve your own PR.
- Never put secrets into files, Issues or prompts. Secrets live in environment variables or GitHub Secrets.
- Never run a mutating MCP tool or `gh pr review --approve` without the owner's go-ahead.

## 8. When unsure
Ask the owner one short question with your recommendation first. Record the answer in the Issue, not in this file.
