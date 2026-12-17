# obsidian-bones

**A game-dev starter kit where AI builds the game with you - and guides you through every step.** It is *not* an Obsidian (note app) plugin:
the name means light, sharp "obsidian bones" instead of heavy "calcium bones" - few rules, owned by you, easy to change.

Godot 4.8 by default (Unity 6.7 LTS and Unreal 5.9 notes in `engines/`), any genre, 2D or 3D (`bones/genres/`).
Your main AI works in its own desktop app (Claude Desktop, ChatGPT/Codex or Antigravity); a second AI of another vendor reviews every change for free.

## What you need
- Windows 10/11 and an internet connection.
- **One AI subscription (~$20/month): Claude Pro (recommended), ChatGPT Plus or Google AI Pro.** There is no free tier: free AI quotas are too small to build a game.
- A free GitHub account (MULAI helps you make one) and, for the free reviewer, any Google account.

## Start (one double-click, then just answer)
1. Download: **Code -> Download ZIP** on this page (or the ZIP from the [latest release](https://github.com/MRaziqSY/obsidian-bones/releases/latest)), extract it anywhere.
2. Double-click **`MULAI.cmd`** (Indonesian; `START.cmd` is the same in English). It:
   - asks your tier and subscription, shows a **download checklist** and installs what is missing - **automatically** or with a **manual** step-by-step guide (type `o` or `m` at any prompt to switch, as often as you like);
   - signs you in to GitHub and your AI, and **tests that each AI answers**;
   - asks a **short interview** (2D/3D, idea, hours per week...) without using any AI quota, and can resume if you stop;
   - creates **your own game repository** in `%USERPROFILE%\Games\<name>`, Issue #1, and a Desktop shortcut **"Lanjutkan gim / Continue game"**;
   - opens your AI's desktop app in the project with the first message ready to paste (Ctrl+V, Enter).
3. From then on, the AI guides you. You never need to read anything. Lost? Type **apa selanjutnya? / what now?**

Tomorrow and every day after: double-click the **Desktop shortcut** (or `LANJUT.cmd` / `CONTINUE.cmd` in your project). The AI continues from where you stopped.

## What to expect
- First playable game = the **S version**: 1 core mechanic, 1 level or arena, win and lose, a simple menu - about 2-4 weeks at 6-10 hours/week. It grows after that.
- Every change goes Issue -> pull request -> review by another AI vendor -> **you** click Merge. You decide; the AIs propose.
- Limits are real: subscriptions have 5-hour and weekly quotas. The AI saves its progress after every task, so a later session (or another AI) continues.

## Change anything later
| You want | Do |
|---|---|
| Another tier or subscription (e.g. Claude -> ChatGPT, Normal -> Magnum) | MULAI.cmd -> 2, or tell the AI "ganti tier" / "change tier" |
| Automatic <-> manual | tell the AI "mode manual" / "mode otomatis" |
| Desktop app <-> terminal window | tell the AI "pakai terminal" / "pakai aplikasi" |
| The newest kit version | MULAI.cmd -> 4, or tell the AI "update kit" (arrives as a pull request; your game is not touched) |
| Missing tools / sign-in problems | MULAI.cmd -> 3 |

## What is inside
| Path | What |
|---|---|
| `AGENTS.md` (+ `CLAUDE.md` = `@AGENTS.md`) | the only rule file for every AI, <= 6 KB, checked by CI |
| `bones/` | `vendors.json` (tools, subscriptions, tiers), interview, stages 0-8, budgets, lessons, 31 skills, MCP catalog, genre modules with starter recipes, setup |
| `scripts/bones.ps1` | `go`, `task`, `review`, `post-review`, `merge`, `cleanup`, `tier`, `update`, `ui`, `mode`, `stage`, `sync`, `status`, `check`, `doctor`, `bench`, `soak`, `play`, `editor`, `disclosure` |
| `docs/` | Game Soul card, one-page GDD, scope ladder, risk map, glossary, ADRs, STATUS, playtest form |
| `assets/LEDGER.csv` | where every asset came from (license, AI tool) - CI rejects assets without a row |
| `game/` | Godot 4.8 sample: one 2D and one 3D scene, GdUnit4 tests, benchmark and soak scenes |
| `.github/` | Issue/PR templates; workflows `ci`, `kit` (Windows setup simulation), `perf`, `soak`, `release`, `vendor-watch` |

## Normal or Magnum
| Tier | Cost | Team |
|---|---|---|
| Normal | ~$20/month | Duo: your main AI writes, a free AI of another vendor reviews |
| Magnum | ~$220+/month | Team: Claude + Codex (+ Antigravity), main app Claude or ChatGPT, parallel executors, cross-vendor review |
Details: `bones/tiers.md`. The human owner approves every merge.

## Guide (PDF) - optional
You do not need to read anything: the AI guides you. For people who like reading (or for an observer of a first test):
| | Indonesian | English |
|---|---|---|
| 1-page Start Card | [obsidian-bones_Kartu_Mulai_ID.pdf](https://github.com/MRaziqSY/obsidian-bones/releases/latest/download/obsidian-bones_Kartu_Mulai_ID.pdf) | [obsidian-bones_Start_Card_EN.pdf](https://github.com/MRaziqSY/obsidian-bones/releases/latest/download/obsidian-bones_Start_Card_EN.pdf) |
| Full guide | [obsidian-bones_Panduan_ID.pdf](https://github.com/MRaziqSY/obsidian-bones/releases/latest/download/obsidian-bones_Panduan_ID.pdf) | [obsidian-bones_Guide_EN.pdf](https://github.com/MRaziqSY/obsidian-bones/releases/latest/download/obsidian-bones_Guide_EN.pdf) |

## License
MIT - Copyright (c) 2026 Muhammad Raziq Syuhada.
Third-party tools keep their own licenses (Godot: MIT; GdUnit4: MIT; Godot Editor MCP: MIT).
