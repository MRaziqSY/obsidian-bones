# Template: Claude cloud scheduled task (step 3 and 6 of skill github-flow)

Runs on Anthropic's cloud with your Claude Pro/Max plan, so it works while your PC is off and uses **no GitHub Actions
minutes**. It clones the repo fresh each run and pushes only to branches starting with `claude/`. Local MCP servers
(Studio, Godot) are not available there, so engine checks stay on your PC (step 8). Research preview: run it by hand
2-3 times first.

## Create it (once)
1. Open Claude Code on the web (claude.ai/code) -> **Scheduled tasks** (formerly routines) -> **New**.
2. Repository: your game repo. Model: **Sonnet** (never Fable: it is not in the plan limits).
3. Trigger: a GitHub event "Issue labeled `siap-dikode`" (recommended), or a schedule (at most once per hour).
4. Paste the prompt below. Save. Test: add the label `siap-dikode` to a small Issue that has a merged SPEC.

## Prompt
```
You are the EXECUTOR for this repository (read AGENTS.md first, then the skill executor).
Pick the oldest open Issue with the label "siap-dikode" that has no open PR yet. If none: stop.
Read its SPEC (docs/spek/ or the Issue body) and its "Done when". Loop first: if the Issue is labeled "system" and
docs/LOOP.md does not say "Gate: PASSED", comment that it waits for the Loop gate and stop.
Work on a branch claude/issue-<n>-<slug>. Write tests first for logic. Run the checks the CI runs
(pwsh scripts/bones.ps1 check; Roblox: stylua --check, selene src, lune run tests/run; Godot: GdUnit4 when available).
Open a PR that closes #<n>, fill the PR template (author model: claude cloud task), then stop.
Never merge, never approve, never push to main, at most 30 turns.
```

## Review fixes (optional second task)
Trigger: "Pull request review submitted" by `chatgpt-codex-connector[bot]`. Prompt: judge each Codex finding (a candidate,
not an order), fix only valid ones on the same branch, reply to each finding in one line, and stop after 2 review rounds
on the same PR (count the Codex reviews) with a comment for the owner.
