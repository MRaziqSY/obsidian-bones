# LESSONS (process lessons; keep under 6 KB, retire old ones - skill `retro`)

Source: a previous 11-day AI-assisted metroidvania project (custom C++ engine, 37 rooms, 5 bosses, 682 logged decisions,
73 bugs of which 59% were clarity/visual). Each weakness below has a counter-measure that EXISTS in this kit.
`pwsh scripts/bones.ps1 check` verifies that every file in the "Counter in this kit" column exists.

| W | Weakness | Root cause | Counter in this kit |
|---|---|---|---|
| W1 | Rules piled up (21 KB always-loaded rule file, lock modes) | every problem got a new rule; none were deleted | `AGENTS.md` (6 KB limit checked by `scripts/lib/checks.ps1`, rules with review-by dates, rule R8) |
| W2 | Too many decisions, scattered | trivial technical choices were logged as decisions | `docs/decisions/README.md` (ADR only when hard to reverse) |
| W3 | Full scope from day 1, very short time | scope fixed before the core was proven fun | `docs/SCOPE.md` (S/M/L ladder + cut list), gate of stage 2 in `bones/STAGES.md` |
| W4 | Look and UI redone many times | no approved visual target | `docs/GAME_SOUL.md` (style frame), `bones/skills/one-sample-asset/SKILL.md` |
| W5 | New players could not read the game | designers knew too much; fresh testers came late | `bones/skills/fresh-eyes/SKILL.md`, `docs/GLOSSARY.md`, bug class K in `.github/ISSUE_TEMPLATE/bug.yml` |
| W6 | Impossible-to-pass rooms | no reachability check from the first room | `game/scripts/reachability.gd`, `game/tests/test_reachability.gd`, `bones/skills/path-bot/SKILL.md` |
| W7 | Combat timing bugs (hitbox vs. animation) | logic and visuals built apart, no frame data view | `bones/skills/frame-data/SKILL.md` |
| W8 | Performance and memory handled last (stalls, 2 GB memory, FPS drop after release) | no budget, no weak-device test, no long run | `bones/budgets.yaml`, `game/bench/benchmark.gd`, `.github/workflows/perf.yml`, `.github/workflows/soak.yml` |
| W9 | Audio loudness re-tuned three times | no loudness standard or meter before production | `bones/skills/audio/SKILL.md` |
| W10 | Text and encoding bugs (double-encoded dash, raw tokens on screen) | strings not centralized | encoding check in `scripts/lib/checks.ps1`, `bones/skills/accessibility/SKILL.md` (pseudo-localization) |
| W11 | Input not fully tested (mouse in menus, Bluetooth gamepad) | no device matrix | `bones/skills/device-matrix/SKILL.md` |
| W12 | Humans tested only at the end of each part | to save the owner's time; problems piled up | `docs/playtest/README.md`, `bones/skills/playtest-report/SKILL.md`, `bones/skills/telemetry/SKILL.md` |
| W13 | Weak tools; screenshots read a different copy than the played build | course limits | rule R6 in `AGENTS.md`, `.github/workflows/release.yml` (one build source), Godot editor MCP in `bones/mcp/catalog.yaml` |
| W14 | Release hygiene (missing tag, personal data in comments, half-done main) | no checklist or scanner from the start | `.github/workflows/ci.yml` (privacy scan), `bones/skills/release-checklist/SKILL.md` |
| W15 | Serial, expensive AI workflow (one executor, juggled accounts) | quota-saving rules blocked parallel work | `scripts/bones.ps1` (task/review worktrees), `bones/skills/reviewer/SKILL.md` (cross-vendor) |
| W16 | Owner was the bottleneck for every taste decision | beginners were protected from files, so all waited on chat | `.github/PULL_REQUEST_TEMPLATE.md`, `bones/skills/advisor/SKILL.md` (decisions as Issues with options) |

Proven good and kept: a short STATUS page, pure logic with tests, one gate script, assets as data, one sample per class,
deterministic route bots, a personal-data scanner, bug classes P/F/K/V, an assist mode, humans judging FEEL once per milestone.

## Ideas I1-I26 (where they live)
I1 role cards + model count: `interview` · I2 private forbidden words: `profile.local.yaml` + `privacy-scan` · I3 Game Soul: `docs/GAME_SOUL.md` ·
I4 scope ladder: `docs/SCOPE.md` · I5 risk map: `docs/RISKS.md` + `risk-prototype` · I6 style frame + vocabulary budget: `docs/GLOSSARY.md` ·
I7 rule expiry: `bones.ps1 doctor` · I8 `fresh-eyes` · I9 `feel-lab` · I10 `path-bot` · I11 `assets/LEDGER.csv` · I12 `content-validator` ·
I13 `frame-data` · I14 `shot-hunter` · I15 `playtest-report` · I16 `telemetry` · I17 `device-matrix` · I18 `perf-budget` + `budgets.yaml` ·
I19 `soak-test` · I20 `profile-checklist` · I21 `balance-sim` · I22 `accessibility` · I23 `build-diet` · I24 `release-checklist` · I25 `marketer` · I26 `retro`.
