# Stages 0-8 - loop first

Change stage with `pwsh scripts/bones.ps1 stage <n>`. A stage is done when every item of its gate is true.
Marketing (stage 7) runs in parallel from stage 1. Idea numbers (I1-I26) are explained in `bones/LESSONS.md`.

**Loop first.** Stages 1-2 find and prove the core gameplay loop with gray-box prototypes. **No system** - saving, progression,
shop, economy, long story, UI polish - before the **Loop gate** at the end of stage 2. Issues for systems carry the label
`system` (template `system`); `bones.ps1 check` / `doctor` warn while such Issues are open before the gate, and
`bones.ps1 stage 3` refuses until `docs/LOOP.md` says `Gate: PASSED` (the owner may override with `-Yes`).

| Stage | Exit gate ("done when") | Skills / templates | MCP on (default) |
|---|---|---|---|
| 0 Interview | `profile.yaml` (+ private `profile.local.yaml`, incl. the core-loop answers), role cards, Issue #1 "Find the core loop" | interview (I1, I2) | github |
| 1 Loop on paper | `docs/LOOP.md`: 4-layer loop canvas (30 seconds / session / meta / social) approved by the owner; 3-10 inspiration games dissected (patterns, never copies); 2-3 gray-box variants, each with a success measure and one `loop-experiment` Issue; Game Soul card + S/M/L scope ladder; risk map | loop-lab, `docs/GAME_SOUL.md` (I3), `docs/SCOPE.md` (I4), `docs/RISKS.md` (I5), rule review-by dates (I7) | github, context7 (+ firecrawl optional) |
| 2 Loop lab (gray-box) | **Loop gate** recorded in `docs/LOOP.md`: >= `loop_play_again_pct` (60%) of testers answer "yes" to "would you play again?"; average session >= `loop_session_minutes` in `bones/budgets.yaml`; every tester can name one most exciting moment; funnel spawn -> first action -> first reward -> loop 1 done -> loop 2 done measured (`bones/templates/FUNNEL.md`); critical-path bot + reachability check green; first fresh-eyes test | loop-lab, risk-prototype (I5), fresh-eyes (I8), feel-lab (I9), path-bot (I10), Roblox: Playtest Agent | + engine MCP (Godot Editor MCP / Roblox Studio MCP) |
| 3 Systems & production | systems built on the proven loop (template `system`); one sample per asset class approved, then mass production; asset ledger complete; content as data + validators; combat frame data; style frame + vocabulary budget (I6); shot pool filling | one-sample-asset, `assets/LEDGER.csv` (I11), content-validator (I12), frame-data (I13), shot-hunter (I14), artist, audio | + blender / aseprite / elevenlabs (by tier) |
| 4 Test (alpha/beta) | CI green; playtest per milestone; telemetry + funnel per test wave with D1 retention and session length; device matrix ticked; 0 open P/F bugs | playtest-report (I15), telemetry (I16), device-matrix (I17), tester | engine MCP, playwright (web build) |
| 5 Optimization & polish | all budgets met on the minimum device; 2-4 h soak without memory growth or stalls; profiling checklist done; balance checked with telemetry; accessibility + pseudo-localization pass; build diet | perf-budget (I18), soak-test (I19), profile-checklist (I20), balance-sim (I21), accessibility (I22), build-diet (I23) | engine MCP |
| 6 Release | build from a CI tag (Godot: Windows/Linux/Web; Roblox: TEST place -> PROD place); AI disclosure from the ledger; privacy scan green; changelog generated | release-checklist (I24), privacy-scan | github |
| 7 Marketing (parallel from 1) | store/itch/game page + early wishlists/favorites; bilingual devlog per milestone; trailer 16:9 + 9:16 from the shot pool; demo / festival plan. Roblox: social links only on the game page, never inside the game | marketer (I25) | github |
| 8 Post-release | patches from crash reports/telemetry; one-page retro; LESSONS updated and pruned | retro (I26) | github |

Systems = anything players keep between sessions or that frames the loop: saving, progression, shop, economy, inventory beyond
the loop, quests, long story, menus beyond start/retry, UI polish, monetization. A gray-box loop may fake them with a constant.
