---
name: roblox
description: Work in a Roblox project of this kit - Rojo layout, pinned tools, Lune and Jest-Roblox tests, Studio MCP, TEST/PROD places, Roblox testing rules. Use whenever bones/profile.yaml says game.engine roblox or default.project.json exists.
---

# roblox

Full guide: `engines/roblox/README.md`. Loop first still applies (skill `loop-lab`).

1. **Layout.** Pure logic in `src/shared/` (no Roblox API: no `game`, `workspace`, `Instance`), server in `src/server/`, client in
   `src/client/`. Server is the authority; never trust the client for points or items.
2. **Tests first.** Logic -> a Lune test in `tests/run.luau` (`lune run tests/run`). Engine behavior -> a Jest-Roblox spec in
   `tests/jest/*.spec.luau` (runs in CI through Open Cloud only when `ROBLOX_API_KEY` is set).
3. **Before a PR:** `pwsh scripts/bones.ps1 luau` (StyLua, selene, Rojo build, Lune) and `pwsh scripts/bones.ps1 check`.
   Type errors from luau-lsp show in CI (`roblox.yml`); files use `--!strict`.
4. **See it.** `bones.ps1 play` builds and opens the place in Studio; with Studio MCP connected, playtest it yourself
   (virtual input, screenshot), then run the Playtest Agent for a walk-through of the loop. Show the owner a screenshot; the
   owner judges fun. Never say "it works" from code alone.
5. **Geometry made in Studio** (gray boxes placed by hand): `rojo syncback` brings it into files; ask the owner first.
6. **Assets:** one sample per class (R2); 3D via `generate_mesh` / `generate_avatar` with the owner's 2D concept, or Blender
   FBX/GLB; ledger row for each. Uploads are permanent: ask before uploading.
7. **Publishing:** CI saves/publishes the TEST place on `main` (if secrets exist); PROD only from a `v*` tag after the owner's yes.
8. **Roblox rules:** Playtest mode = max 10 early testers (friends, similar age); Public = 16+; under 16 needs Kids & Select;
   social links only on the game page, never in the game; keep AI NPC chat limited (no memory across sessions).
9. **Funnel:** keep the 5 `AnalyticsService:LogOnboardingFunnelStepEvent` steps working (server side; sent only in a published game).
10. **Saves:** write one whole profile, at every valuable event and not only on a timer. Store the oldest game version that may still open it, so the game can go back. Never shorten the list of finished purchases: a forgotten receipt pays twice.
11. **Saving CI minutes:** every job is billed in whole minutes. Documents skip the tests and do not publish TEST (`roblox.yml`, job `scope`). If a test reads a document, take its path out of `DOCUMENTS` there.
12. **Close TEST in Studio while CI runs:** an open TEST place can make the Open Cloud test answer "Server is busy".
