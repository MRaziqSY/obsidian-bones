# Roblox module (engine choice next to Godot)

Pick it in MULAI/START (step 1: "Engine? 2 = Roblox"), or in an existing project: `pwsh scripts/bones.ps1 engine roblox`.
It copies `engines/roblox/template/` into your repo, removes the Godot sample (`game/`) and sets `game.engine: roblox`.
Facts checked 2026-12-17 (official docs and release pages listed at the end). Agents: the short version is skill `roblox`.

## 1. Tools (pinned with Rokit)
`rokit.toml` pins the same versions for you, Claude, Codex and CI: **Rojo 7.8.0** (syncs files <-> Studio), **StyLua 2.7.0**
(format), **selene 0.33.0** (lint), **luau-lsp 1.71.0** (type check), **Lune 0.11.2** (offline tests), **Wally 0.3.2**
(Jest packages). MULAI installs Rokit; then in the project folder: `rokit install`. Studio: https://create.roblox.com/landing.

## 2. Project layout (Rojo)
| Path | In Roblox | What goes there |
|---|---|---|
| `src/shared/` | ReplicatedStorage.Shared | **pure** ModuleScripts: the loop logic, numbers, state machines (no Roblox API -> testable by Lune) |
| `src/server/` | ServerScriptService.Server | server scripts: world, rules, analytics funnel |
| `src/client/` | StarterPlayer.StarterPlayerScripts.Client | input, camera, UI |
| `tests/run.luau` | - | Lune tests of `src/shared` (every commit, free, seconds) |
| `tests/jest/` | ReplicatedStorage.Tests (test place) | Jest-Roblox tests that need the engine |
| `scripts/roblox/` | - | Open Cloud: `cloud_test.py` (Jest in the TEST place), `publish.py` (TEST / PROD) |

The sample is a gray-box loop (collect orbs -> deliver at the base -> points, funnel events). Replace it in Issue #1 / skill `loop-lab`.
`pwsh scripts/bones.ps1 play` builds `build/game.rbxl` and opens it in Studio; `editor` also starts `rojo serve` (Studio: Rojo -> Connect).
`pwsh scripts/bones.ps1 luau` runs format, lint, build and Lune tests on your PC.

## 3. CI (`.github/workflows/roblox.yml`, Linux runner)
Format (StyLua) -> lint (selene) -> type check (luau-lsp + Rojo sourcemap) -> `rojo build` -> Lune tests. Then, **only when the
secret `ROBLOX_API_KEY` exists**: Jest-Roblox inside the TEST place through Open Cloud Luau Execution (one task per run;
limits: 5 tasks per minute per key and per IP, 5 minutes, no physics) and, on `main`, publish to the TEST place.
Repository variables: `ROBLOX_TEST_UNIVERSE_ID`, `ROBLOX_TEST_PLACE_ID`, `ROBLOX_PROD_UNIVERSE_ID`, `ROBLOX_PROD_PLACE_ID`.
A tag `v*` (release.yml) publishes the PROD place. The API key: Creator Hub -> Open Cloud -> API Keys, owned by you, scopes
`universe-places:write` and `universe.place.luau-execution-session:write`, limited to the two universes; it expires after
60 days unused. Never commit it. Places with unions, SurfaceAppearance, EditableImage/EditableMesh or BaseWrap cannot be
updated by API: publish those from Studio.

## 4. Two universes: TEST and PROD
Create two experiences in Creator Hub: **TEST** (CI saves and publishes every merge; your testers play here) and **PROD**
(only tagged releases). Same code, separate players and data stores, so a broken build never reaches real players.

## 5. Studio MCP (per stage, catalog `roblox_studio`)
Studio has a built-in MCP server. In Studio: Assistant -> settings -> MCP -> **Quick connect** for Claude Code and Codex CLI.
Stages 2-5. It can playtest with virtual input, take screenshots, run the **Playtest Agent** (walks the loop and returns
Pass/Fail; runs on Roblox's side, so it costs no AI tokens; it can pass falsely, so humans still decide), generate assets and
call Open Cloud (`open_cloud_invoke`). Keep the access preset on Safe or Balanced. Never enable Money and monetization,
Player consequences or Secrets for agents. Uploaded assets are permanent.

## 6. Assets (rule R2: one sample per asset class first)
- 2D concepts from ChatGPT (gpt-image-2) or your own drawings -> straight into UI images, icons, textures, thumbnails.
- 3D: Studio `generate_mesh` / `generate_avatar` (Studio MCP) with the 2D concept as reference, or Blender -> FBX/GLB import.
- Every asset gets a row in `assets/LEDGER.csv` (source, license, AI tool).

## 7. Testing with players (Roblox rules that shape the plan)
- **Playtest mode**: up to **10 early testers**, who must be your friends and close to your age (or Trusted Friends). Use it for gray-box rounds.
- **Public** release reaches age-checked players **16+** by default (one content question; you need an age check yourself).
- Players **under 16** need **Roblox Kids & Select** (ID verification, 2FA, full questionnaire, an evaluation by active
  age-verified players). Prepare it before a big push to a young audience.
- **Social links only on the game page** (Experience Details, profile, Communities), never inside the game. A general
  "Links on our game's page" is allowed. Video posts link to the game, not the other way round.
- AI chat NPCs: keep them limited (no memory across sessions); extended AI interaction forces an 18+ rating.

## 8. Measure every test wave
Funnel (`bones/templates/FUNNEL.md`): spawn -> first action -> first reward -> loop 1 done -> loop 2 done, sent with
`AnalyticsService:LogOnboardingFunnelStepEvent` from the server (only in a published game). Plus **D1 retention** and
**average session length** in Creator Hub analytics, written per wave into `docs/LOOP.md` / the funnel table.

## Sources (checked 2026-12-17)
rojo-rbx/rojo, rojo-rbx/rokit, JohnnyMorganz/StyLua, Kampfkarren/selene, JohnnyMorganz/luau-lsp, lune-org/lune, Roblox/jest-roblox
(GitHub releases); create.roblox.com/docs: studio/mcp, studio/mcp-open-cloud, cloud/reference/features/luau-execution,
cloud/guides/usage-place-publishing, cloud/auth/api-keys, production/publishing/publish-experiences-and-places,
production/publishing/kids-and-select, production/analytics/funnel-events, generative-AI.
