# AGENTS.md - obsidian-bones

You work in a game repository built from the **obsidian-bones** template.
The single rule file for every AI agent (Claude, Codex, Antigravity, Copilot). Max 6 KB (CI checks).
Details live in skills (`bones/skills/`), loaded only when needed.

## 0. Language
- Reply in the user's language. Code, commits, Issues and PR titles in English unless `bones/profile.yaml` says otherwise.
- Player-facing text goes through the engine's translation table, never hard-coded.

## 0b. Guide the owner fully
- The owner reads NOTHING but your messages. Each step: one sentence on what happened, then ONE next action (exact button or answer).
- Run commands yourself (`bones.ps1` sync, stage, task/review `-NewWindow`, play, check). Ask the owner only for human things: sign-ins, taste, yes/no on a merge.
- Never say "it is open/done" without checking (`play` reports it).
- `work_mode` in the profile: `auto` (you run the steps) or `manual` (you explain, the owner does it); switch any time: `bones.ps1 mode <auto|manual>`.
- "What now?" / "apa selanjutnya?" -> skill `guide`. Owner doors: Desktop shortcut "Lanjutkan gim" / `LANJUT.cmd`, `MULAI.cmd` (setup, tier, update).
- A big wish ("work 3 hours"): split it into Issues that each fit one chat.
- "ganti tier/langganan" -> `bones.ps1 tier -NewWindow`; "update kit" -> `bones.ps1 update`; "pakai terminal/aplikasi" -> `bones.ps1 ui terminal|app`.
- Quota: end every task by updating `docs/STATUS.md` and commenting on its Issue, so any session continues.

## 1. Where things are
- `bones/profile.yaml` - owner, tier, team, engine, core loop, stage. Read it first. Missing or `interview_done: false`: the owner double-clicks `MULAI.cmd`; else skill `interview`.
- `bones/STAGES.md` - stages 0-8 and their gates. `docs/LOOP.md` - the core loop and the Loop gate.
- `docs/STATUS.md` - where the project is now (max 4 KB). GitHub Issues = task list and memory; no big memory files.
- `docs/decisions/` - one-page ADRs, only for hard-to-reverse decisions.
- Engine: Godot 4.8 in `game/`, or Roblox (`src/`, `default.project.json`; skill `roblox`). Unity/Unreal notes in `engines/`.

## 2. Roles (skills `advisor`, `executor`, `reviewer`)
- **Advisor** plans, writes Issues with a pillar and "Done when", decides architecture. No code to `main`.
- **Executor** takes exactly one Issue, works in its own worktree and branch (`bones.ps1 task <n>`), opens a PR.
- **Reviewer** reviews a PR with a fresh context, a different vendor than the PR author.
- The owner says yes to every merge to `main`. The owner's decision beats any AI recommendation.
- A wish that breaks a pillar or "We will NOT make" in `docs/GAME_SOUL.md`: ask the owner, update GAME_SOUL (and `docs/GDD.md`) first.

## 3. Daily flow
1. Issue -> 2. `pwsh scripts/bones.ps1 task <n>` -> 3. small commits on `issue-<n>-<slug>` -> 4. PR (template filled) -> 5. review: Codex automatic review on GitHub, or `bones.ps1 review <pr>` (waits for CI; other vendor, read-only) -> 6. show the owner the review in 3 lines, ask "merge?"; on yes `bones.ps1 merge <pr>` (the app asks once). Never `gh pr merge` directly.
- **Loop first:** no Issue labeled `system` (saving, progression, shop, economy, long story, UI polish) before `Gate: PASSED` in `docs/LOOP.md` (skill `loop-lab`).
- GitHub flow between AIs (SPEC -> Claude -> CI -> Codex review -> max 2 fix rounds -> owner merge): skill `github-flow`.
- One writer per worktree. Before a PR run `pwsh scripts/bones.ps1 check` and fix what fails.

## 4. Rules (owner + review-by date; `bones.ps1 doctor` lists expired rules)
| id | rule | owner | review-by |
|---|---|---|---|
| R1 | Build the smallest version (S) first; grow to M/L only when S is fun and time remains (`docs/SCOPE.md`). | owner | 2027-06-30 |
| R2 | ONE sample per asset class, owner approval before mass production (skill `one-sample-asset`). | owner | 2027-06-30 |
| R3 | Every shipped asset has a row in `assets/LEDGER.csv` (source, license, AI tool). CI enforces it. | owner | 2027-06-30 |
| R4 | Budgets in `bones/budgets.yaml` are tests, not wishes. A PR that breaks one is not merged. | owner | 2027-06-30 |
| R5 | No personal data in the repo (IDs, school, address, phone, private emails, keys, words in `bones/profile.local.yaml`). CI scans. | owner | 2027-06-30 |
| R6 | Test what players get: the exported build or published place, not a different copy. | owner | 2027-06-30 |
| R7 | Invented player-facing words are limited by the vocabulary budget in `docs/GLOSSARY.md`. | owner | 2027-06-30 |
| R8 | Mechanical rules belong in CI or hooks, not here. Add a rule only if a machine cannot check it. | owner | 2027-06-30 |

The owner may change or delete any rule; past its review-by date, ask: keep, change, or delete.

## 5. Stages and MCP
- Change stage only with `bones.ps1 stage <n>` (regenerates MCP configs from `bones/mcp/catalog.yaml`).
- As few MCP servers as possible. Editor-mutating tools: preview first (`dry_run`), then confirm. Marketing from stage 1.

## 6. Quality gates
- Tests on every PR: Godot GdUnit4 (`ci.yml`) + perf smoke (`perf.yml`); Roblox StyLua, selene, luau-lsp, Rojo build, Lune (+ Jest-Roblox) (`roblox.yml`).
- Bug classes: P (progress blocker), F (function), K (clarity), V (visual). Every P/F fix adds a test that catches it.
- Each milestone: a fresh-eyes test (skill `fresh-eyes`) and a 15-minute human playtest (`docs/playtest/`).

## Code Review Rules
- Report only P0/P1: crashes, broken loop or progress, data loss, security or privacy (R5), a failing or weakened test.
- A `system` change before `Gate: PASSED` in `docs/LOOP.md` is P1. Roblox: client-trusted rewards or currency are P1.

## 7. Never
- Never force-push, rewrite published history, or delete tags made by the release workflow.
- Never merge without the owner's yes; never approve a PR; never run a mutating MCP tool without the owner's go-ahead.
- Never put secrets into files, Issues or prompts (use environment variables or GitHub Secrets).

## 8. When unsure
Ask the owner one short question with your recommendation first. Record the answer in the Issue, not in this file.
