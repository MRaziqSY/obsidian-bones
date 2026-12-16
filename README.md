# obsidian-bones

**A game-dev starter template for working with several AI models at once.** It is *not* an Obsidian (note app) plugin:
the name means light, sharp "obsidian bones" instead of heavy "calcium bones" - few rules, owned by you, easy to change.

Godot 4.8 by default (Unity 6.7 LTS and Unreal 5.9 notes in `engines/`), any genre, 2D or 3D (`bones/genres/`).
Works with Claude Code, Codex, Gemini CLI and GitHub Copilot through one `AGENTS.md`, shared Agent Skills, and one MCP catalog.

## Start in 3 steps (Windows 10/11)
1. Click **Use this template -> Create a new repository** (or, if you have no Git yet: **Code -> Download ZIP**, extract it).
2. Double-click **`MULAI.cmd`** (Indonesian for "start"; `START.cmd` is the same). Pick a language and a tier; it shows a **download checklist** for that tier (Git, GitHub CLI, PowerShell 7, uv, Node.js, Godot 4.8, the AI CLIs) and installs what is missing **automatically** or guides you **manually**, step by step. Your game project starts only when every required item is ticked; then it logs you in to GitHub, creates your repo from the template if you came from the ZIP, and runs `bones.ps1 init`.
3. When MULAI asks **"Open the AI guide now?"**, press Enter. The AI opens in a new window and guides you through EVERYTHING from there (interview, tasks, playing the game, merging). You never need to read the guide; whenever you are lost, type **what now?** (Already set up? Open your AI in the repo folder and type: **start the interview**.)

No CLI at all? Use the web mode: `bones/web/README.md`.

## What is inside
| Path | What |
|---|---|
| `AGENTS.md` (+ `CLAUDE.md` = `@AGENTS.md`, `.gemini/settings.json`) | the only rule file, <= 6 KB, checked by CI |
| `bones/` | interview, stages 0-8, tiers (Zero / Normal / Magnum), budgets, lessons, 31 skills, MCP catalog, genre modules, web prompts, setup |
| `scripts/bones.ps1` | `init`, `doctor`, `stage`, `sync`, `task`, `review`, `status`, `check`, `bench`, `soak`, `disclosure` |
| `docs/` | Game Soul card, one-page GDD, scope ladder, risk map, glossary, ADRs, STATUS, playtest form |
| `assets/LEDGER.csv` | where every asset came from (license, AI tool) - CI rejects assets without a row |
| `game/` | Godot 4.8 sample: one 2D and one 3D scene, GdUnit4 tests, benchmark and soak scenes |
| `.github/` | Issue/PR templates; workflows `ci`, `perf`, `soak`, `release` |

## Solo, Duo or Team
| Setup | Models | Rule |
|---|---|---|
| Solo | 1 | advisor -> executor -> reviewer in separate sessions |
| Duo | 2 vendors | a PR is always reviewed by the vendor that did not write it |
| Team | 3+ | advisor + parallel executors (one worktree per Issue) + cross-vendor reviewer |
The human owner approves every merge.

## Guide (PDF) - optional
You do not need to read anything: the AI guides you. For people who like reading (or for an observer of a first test):
| | Indonesian | English |
|---|---|---|
| 1-page Start Card | [obsidian-bones_Kartu_Mulai_ID.pdf](https://github.com/MRaziqSY/obsidian-bones/releases/download/v0.1.0/obsidian-bones_Kartu_Mulai_ID.pdf) | [obsidian-bones_Start_Card_EN.pdf](https://github.com/MRaziqSY/obsidian-bones/releases/download/v0.1.0/obsidian-bones_Start_Card_EN.pdf) |
| Full guide (23 pages) | [obsidian-bones_Panduan_ID.pdf](https://github.com/MRaziqSY/obsidian-bones/releases/download/v0.1.0/obsidian-bones_Panduan_ID.pdf) | [obsidian-bones_Guide_EN.pdf](https://github.com/MRaziqSY/obsidian-bones/releases/download/v0.1.0/obsidian-bones_Guide_EN.pdf) |

Automatic or manual? Both, any time: in MULAI type `o` (automatic) or `m` (manual) at any prompt; while working, tell the AI "mode manual" / "mode otomatis" (`bones.ps1 mode manual|auto`).

## License
MIT - Copyright (c) 2026 Muhammad Raziq Syuhada.
Third-party tools keep their own licenses (Godot: MIT; GdUnit4: MIT; Godot Editor MCP: MIT).
