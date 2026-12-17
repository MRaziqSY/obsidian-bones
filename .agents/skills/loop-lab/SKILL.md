---
name: loop-lab
description: Find and prove the core gameplay loop before any system - 4-layer loop canvas, inspiration teardown (patterns, not copies), 2-3 gray-box variants, success measures and test-round notes, ending in the Loop gate. Use in stages 1-2, for Issue #1 "Find the core loop", and whenever the owner asks "is it fun?".
---

# loop-lab

Loop first: no system (saving, progression, shop, economy, long story, UI polish) before `Gate: PASSED` in `docs/LOOP.md`.
Gray boxes only: plain shapes, one color per role, placeholder sounds. Fake anything else with a constant.

1. **Canvas.** Copy `bones/templates/LOOP.md` to `docs/LOOP.md` if missing. Fill the 4 layers with the owner, one question at a time,
   starting from `game.loop` in `bones/profile.yaml`: 30 seconds (verb -> feedback -> tiny reward), session (goal + high ending),
   meta (why return tomorrow), social (why show or play with friends). Ask for the one moment testers should remember.
2. **Inspiration teardown.** 3-10 games the owner likes or that trend (short-video platforms count). Per game write the pattern
   (loop, hook, return reason), never its names, characters, art, levels or UI. Add "what we will NOT copy".
3. **Variants.** Propose 2-3 gray-box variants that test different answers to the riskiest layer. Each gets a measurable success
   measure (e.g. "first loop done in < 60 s", "play again >= 60%") and one Issue from the template `loop-experiment`.
4. **Build small.** One variant per Issue/PR, smallest S version, logic as pure code with tests (Godot: GdUnit4; Roblox: a pure
   ModuleScript in `src/shared/` tested by Lune). Log the 5 funnel events from `bones/templates/FUNNEL.md` from the first build.
5. **Test rounds.** Per round: 3-10 testers (Roblox: Playtest mode, up to 10 early testers who are friends of the owner), the
   15-minute form in `docs/playtest/`, and these questions: "Would you play again? (yes/no)", "Most exciting moment?",
   "Where were you bored or confused?". Roblox: run the Playtest Agent (Studio MCP) first for a walk-through; it may pass falsely,
   so humans decide. Write one row per round in `docs/LOOP.md` section 4; drop or change variants that miss.
6. **Gate.** When `loop_play_again_pct`, `loop_session_minutes` (`bones/budgets.yaml`), a named moment from every tester and the
   funnel are met, show the owner the round row and ask "Loop gate passed?". On yes write `Gate: PASSED` + the round, then
   `bones.ps1 stage 3`. Only now may Issues with label `system` start.
7. **Never.** No system Issue before the gate (park ideas in an Issue labeled `system` + `later`); no art polish; no copying.
