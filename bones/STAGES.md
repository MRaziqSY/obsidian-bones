# Stages 0-8

Change stage with `pwsh scripts/bones.ps1 stage <n>`. A stage is done when every item of its gate is true.
Marketing (stage 7) runs in parallel from stage 1. Idea numbers (I1-I26) are explained in `bones/LESSONS.md`.

| Stage | Exit gate ("done when") | Skills / templates | MCP on (default) |
|---|---|---|---|
| 0 Interview | `profile.yaml` (+ private `profile.local.yaml`), role cards, Issue #1 | interview (I1, I2) | github |
| 1 Pre-production | Game Soul card, S/M/L scope ladder + cut list, risk map, style frame + vocabulary budget, `budgets.yaml` approved by the owner | `docs/GAME_SOUL.md` (I3), `docs/SCOPE.md` (I4), `docs/RISKS.md` (I5), `docs/GLOSSARY.md` (I6), rule review-by dates (I7) | github, context7 (+ firecrawl optional) |
| 2 Prototype | risk-killer prototypes done; gray-box vertical slice playable; feel lab tuned; critical-path bot + reachability check green; first fresh-eyes test | risk-prototype (I5), fresh-eyes (I8), feel-lab (I9), path-bot (I10) | + godot (editor MCP) |
| 3 Production | one sample per asset class approved, then mass production; asset ledger complete; content as data + validators; combat frame data; shot pool filling | one-sample-asset, `assets/LEDGER.csv` (I11), content-validator (I12), frame-data (I13), shot-hunter (I14), artist, audio | + blender / aseprite / elevenlabs (by tier) |
| 4 Test (alpha/beta) | CI green; small playtest per milestone; telemetry + first-10-minutes funnel; device matrix ticked; 0 open P/F bugs | playtest-report (I15), telemetry (I16), device-matrix (I17), tester | godot, playwright (web build) |
| 5 Optimization & polish | all budgets met on the minimum device; 2-4 h soak without memory growth or stalls; profiling checklist done; balance checked with telemetry; accessibility + pseudo-localization pass; build diet | perf-budget (I18), soak-test (I19), profile-checklist (I20), balance-sim (I21), accessibility (I22), build-diet (I23) | godot |
| 6 Release | Windows (+Linux/Web) build from a CI tag; AI disclosure from the ledger; privacy scan green; changelog generated | release-checklist (I24), privacy-scan | github |
| 7 Marketing (parallel from 1) | store/itch page + early wishlists; bilingual devlog per milestone; trailer 16:9 + 9:16 from the shot pool; demo / festival plan | marketer (I25) | github |
| 8 Post-release | patches from crash reports/telemetry; one-page retro; LESSONS updated and pruned | retro (I26) | github |
