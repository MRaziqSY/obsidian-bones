---
name: github-flow
description: The 10-step flow with GitHub as the bridge between AIs on subscriptions only - SPEC by the planner (ChatGPT/Astra via a Codex cloud task), code by Claude (cloud task or GitHub Action), CI, Codex automatic review, at most 2 fix rounds, owner merge, Studio check, TEST/PROD, fun test. Use when the owner sets up or runs this flow, or asks how the AIs hand work to each other.
---

# github-flow

Every hand-off is a file or a PR, never a long chat. One AI writes code (Claude); the others plan or review. Subscriptions only:
no API keys for AI, no third-party orchestrator. Run each step by hand 2-3 times before automating it.

## The 10 steps
| # | Step | Who / tool | PC off? | Owner gate |
|---|---|---|---|---|
| 0 | Setup once (below) | owner + Claude | - | yes |
| 1 | Research + loop ideas | ChatGPT Astra (Deep Research) | yes | picks a direction |
| 2 | SPEC `docs/spek/F-xx.md` (Goal / Context / Limits / **Done when**) as a PR | Astra via a Codex cloud task | yes | **merges the SPEC** |
| 3 | Code: label `siap-dikode` on the Issue starts Claude; branch `claude/...`, PR | Claude GitHub Action or cloud task | yes | - |
| 4 | CI: checks + engine tests (Godot: GdUnit4; Roblox: StyLua, selene, luau-lsp, Rojo, Lune, Jest via Open Cloud) | GitHub Actions, Linux | yes | - |
| 5 | Review: Codex automatic review, P0/P1 only, rules from `## Code Review Rules` in AGENTS.md | Codex (ChatGPT plan) | yes | - |
| 6 | Fix: Claude judges each finding (a candidate, not an order), fixes valid ones, **max 2 rounds**, then waits | Claude (Action, `allowed_bots`) | yes | - |
| 7 | Merge to `main` (auto-merge only for label `low-risk` with green CI) | owner | yes | **merge** |
| 8 | Check in the engine: playtest, screenshots, Playtest Agent, assets | Claude on the PC (Studio/Godot MCP) | no | - |
| 9 | Publish: TEST on every merge; PROD from a tag | GitHub Actions + Open Cloud | yes | approves releases |
| 10 | Fun test: humans + D1 retention and session length | owner + testers | - | **is it fun?** |

## Setup once (step 0)
1. **Branch rule:** `pwsh scripts/bones.ps1 protect` (green CI required on `main`, for the owner too, because AIs use the owner's account). Private repos need GitHub Pro: free for students via the GitHub Student Developer Pack. Then auto-merge becomes available.
2. **Labels:** `pwsh scripts/bones.ps1 labels` (`system`, `loop-experiment`, `later`, `siap-dikode`, `low-risk`).
3. **Codex automatic review:** install the GitHub app "ChatGPT Codex Connector" on the repo -> chatgpt.com/settings/code-review -> enable the repo -> turn on **Automatic review**. Needs ChatGPT sign-in (Plus or higher); it uses the plan's code-review usage, not Actions minutes. Manual: comment `@codex review` on a PR.
4. **Claude GitHub Action:** in Claude Code run `/install-github-app` (installs the Claude GitHub App, so its pushes trigger CI), then in a terminal `claude setup-token` (one-year token, uses the Pro/Max plan, runs Sonnet) and save it as the repo secret `CLAUDE_CODE_OAUTH_TOKEN`. The workflow `.github/workflows/claude.yml` is already in the repo: label trigger `siap-dikode`, `--max-turns`, one run at a time, Codex bot in `allowed_bots`, max 2 review-fix rounds. It does nothing until the secret exists.
5. **Claude cloud scheduled task** (no Actions minutes, PC may be off): template `bones/github/claude-cloud-task.md`.
6. **Interactive bridge on the PC:** in Claude Code `/plugin marketplace add openai/codex-plugin-cc`, `/plugin install codex@openai-codex`, `/codex:setup`; then `/codex:review` (read-only) or `/codex:adversarial-review`. Uses the ChatGPT plan. `bones.ps1 review <pr>` stays as the local fallback (any vendor CLI, read-only).
7. **Roblox only:** Studio MCP Quick connect; TEST and PROD universes; secret `ROBLOX_API_KEY` + variables (engines/roblox/README.md).

## Never
- Free-form `@codex <task>` comments on Issues (undocumented, reported silent); only `@codex review`.
- `codex mcp-server` or MCP bridges built on it (removed by OpenAI); `openai/codex-action` (API key billing).
- `ANTHROPIC_API_KEY` in the environment or `claude -p --bare` (both leave the subscription).
- Pushing a `v*` tag or making a release as an AI: it can publish PROD. The owner does that.
- A `paths` filter on a workflow with a required check: the check never starts and the merge waits forever. Filter inside the workflow.
- Review loops longer than 2 rounds; two AIs writing the same branch; automating a step before it worked by hand.

## Model routes (bones/vendors.json `routes`)
ChatGPT: Instant for light discussion, GPT-6.2 Sol daily, GPT-6.3 Astra for big plans, SPECs and important reviews.
Claude: Opus for plans and hard bugs, Sonnet for routine Issues (and every Action/cloud run), Haiku only for subagents.
