# obsidian-bones

## [⬇ Unduh / Download: obsidian-bones-setup.cmd](https://github.com/MRaziqSY/obsidian-bones/releases/latest/download/obsidian-bones-setup.cmd)

**Bahasa Indonesia**
1. Klik tautan di atas. Bila browser bertanya, pilih **Simpan / Keep**.
2. Klik dua kali berkas itu (bila Windows bertanya, klik **Run / Jalankan**).
3. Jawab pertanyaannya. Selesai: AI memandu Anda membuat gim.

**English**
1. Click the link above. If your browser asks, choose **Keep**.
2. Double-click the file (if Windows asks, click **Run**).
3. Answer the questions. Done: the AI guides you through making your game.

Windows 10/11, internet, and one AI subscription (~$20/month, Claude Pro recommended). Godot or Roblox. Free GitHub account (it helps you make one).

---

## Untuk yang lebih ahli / For advanced users

**A game-dev starter kit where AI builds the game with you - and guides you through every step.** It is *not* an Obsidian
(note app) plugin: the name means light, sharp "obsidian bones" instead of heavy "calcium bones" - few rules, owned by you.

### What the one file does
`obsidian-bones-setup.cmd` (plain text: open it in Notepad to read it) downloads the newest kit release into
`%USERPROFILE%\obsidian-bones` (an older kit there is kept as `obsidian-bones.old`, your saved answers carry over; a game
project is never touched), then runs **MULAI / START**, which:
- asks tier, subscription and **engine (Godot 4.8 or Roblox)**, shows a download checklist and installs what is missing
  (automatic or manual step by step; switch with `o` / `m` at any prompt);
- signs you in to GitHub and your AI and tests that each AI answers;
- asks a short interview incl. your **core loop** (what the player does every 30 seconds, why it is fun, why they come back),
  without AI quota, resumable;
- creates **your own game repository** in `%USERPROFILE%\Games\<name>`, Issue #1 "Find the core loop", labels, and a Desktop
  shortcut **"Lanjutkan gim / Continue game"**; already have projects? it offers to continue one or update its kit;
- opens your AI's desktop app in the project with the first message ready to paste (Ctrl+V, Enter).
Every day after: double-click the Desktop shortcut. Lost? Type **apa selanjutnya? / what now?**
Alternative without the one file: **Code -> Download ZIP**, extract, double-click `MULAI.cmd` (ID) or `START.cmd` (EN).

### Loop first
Stages 1-2 find and prove the core gameplay loop with 2-3 gray-box prototypes and testers (skill `loop-lab`, `docs/LOOP.md`,
Issue template `loop-experiment`, funnel spawn -> first action -> first reward -> loop 1 -> loop 2, D1 retention, session length).
No system (saving, progression, shop, economy, long story, UI polish; label `system`) before the **Loop gate**: >= 60% of
testers would play again, average session >= the target in `bones/budgets.yaml`, every tester names one exciting moment.
`bones.ps1 check`/`doctor` warn about early `system` Issues; `bones.ps1 stage 3` refuses until `docs/LOOP.md` says `Gate: PASSED`.

### Engines
| Engine | What you get |
|---|---|
| Godot 4.8 (default) | `game/` sample (2D + 3D scenes, GdUnit4 tests, benchmark, soak), CI `ci` + `perf` + `release` (Windows/Linux) |
| Roblox | `engines/roblox/` -> Rokit-pinned Rojo 7.8, StyLua, selene, luau-lsp, Lune, Wally; `src/server`, `src/client`, `src/shared`; Lune logic tests + Jest-Roblox through Open Cloud Luau Execution; CI `roblox.yml`; Studio MCP (Quick connect for Claude Code and Codex); TEST and PROD places; Playtest Agent; testing rules (Playtest max 10 early testers, Public 16+, Kids & Select under 16, social links only on the game page) |

### AIs and GitHub as the bridge (skill `github-flow`)
Every change: Issue -> pull request -> review by another vendor -> **you** click Merge. On subscriptions only, no API keys:
ChatGPT/Astra writes SPECs (Codex cloud task) -> Claude codes (Claude GitHub Action with label `siap-dikode` and
`claude setup-token`, or a Claude cloud scheduled task) -> CI on Linux -> **Codex automatic review** (`## Code Review Rules` in
AGENTS.md) -> at most 2 fix rounds -> you merge -> check in the engine -> TEST/PROD -> fun test.
Interactive bridge: plugin `codex-plugin-cc` in Claude Code (`/codex:review`); local fallback `bones.ps1 review <pr>`.
`bones.ps1 protect` requires green CI on `main` (private repos: GitHub Pro, free with the Student Developer Pack); auto-merge only for `low-risk` PRs.

### What to expect
- First playable game = the **S version** of a proven loop: 1 core mechanic, 1 level or arena, win and lose, a simple menu.
- Subscriptions have 5-hour and weekly limits. The AI saves progress after every task, so a later session (or another AI) continues.

### Change anything later
| You want | Do |
|---|---|
| Another tier or subscription | MULAI.cmd -> 2, or tell the AI "ganti tier" / "change tier" |
| Automatic <-> manual | tell the AI "mode manual" / "mode otomatis" |
| Desktop app <-> terminal window | "pakai terminal" / "pakai aplikasi" |
| The newest kit version | double-click the one file again (projects: it offers "update kit"), or tell the AI "update kit" (a pull request; your game is not touched) |
| Missing tools / sign-in problems | MULAI.cmd -> 3 |

### What is inside
| Path | What |
|---|---|
| `AGENTS.md` (+ `CLAUDE.md` = `@AGENTS.md`) | the only rule file for every AI, <= 6 KB, checked by CI |
| `bones/` | `vendors.json` (tools, engines, subscriptions, model routes), interview, stages 0-8 (loop first), budgets, lessons, 34 skills, MCP catalog, genre modules, templates (LOOP, FUNNEL), GitHub templates, setup + the one-file starter |
| `scripts/bones.ps1` | `go`, `task`, `review`, `post-review`, `merge`, `cleanup`, `tier`, `update`, `ui`, `mode`, `stage`, `sync`, `status`, `check`, `doctor`, `engine`, `luau`, `labels`, `protect`, `bench`, `soak`, `play`, `editor`, `disclosure` |
| `docs/` | Game Soul card, one-page GDD, scope ladder, risk map, glossary, ADRs, STATUS, playtest form |
| `assets/LEDGER.csv` | where every asset came from (license, AI tool) - CI rejects assets without a row |
| `game/` | Godot 4.8 sample (removed when you pick Roblox) |
| `engines/` | `roblox/` module (README + template), Unity and Unreal notes |
| `.github/` | Issue templates `task`, `bug`, `playtest`, `loop-experiment`, `system`; workflows `ci`, `kit`, `perf`, `soak`, `release`, `roblox`, `claude`, `vendor-watch` |

### Normal or Magnum
| Tier | Cost | Team |
|---|---|---|
| Normal | ~$20/month | Duo: your main AI writes, a free AI of another vendor reviews |
| Magnum | ~$220+/month | Team: Claude + Codex (+ Antigravity), parallel executors, cross-vendor review |
Details: `bones/tiers.md`. The owner approves every merge.

### Guide (PDF) - optional
| | Indonesian | English |
|---|---|---|
| 1-page Start Card | [obsidian-bones_Kartu_Mulai_ID.pdf](https://github.com/MRaziqSY/obsidian-bones/releases/latest/download/obsidian-bones_Kartu_Mulai_ID.pdf) | [obsidian-bones_Start_Card_EN.pdf](https://github.com/MRaziqSY/obsidian-bones/releases/latest/download/obsidian-bones_Start_Card_EN.pdf) |
| Full guide | [obsidian-bones_Panduan_ID.pdf](https://github.com/MRaziqSY/obsidian-bones/releases/latest/download/obsidian-bones_Panduan_ID.pdf) | [obsidian-bones_Guide_EN.pdf](https://github.com/MRaziqSY/obsidian-bones/releases/latest/download/obsidian-bones_Guide_EN.pdf) |

### License
MIT - Copyright (c) 2026 Muhammad Raziq Syuhada.
Third-party tools keep their own licenses (Godot: MIT; GdUnit4: MIT; Godot Editor MCP: MIT; Rojo, Rokit, StyLua, selene, luau-lsp, Lune, Wally, Jest-Roblox: see their repositories).
