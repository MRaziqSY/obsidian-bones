# First interview (stage 0)

Read by the agent in the very first session (skill `interview`). Ask ONE question at a time, in the owner's language,
offer a recommended answer, and accept "skip" (use the recommendation). At the end write `bones/profile.yaml`
(public-safe) and `bones/profile.local.yaml` (private, git-ignored), then open the first Issue.

| # | Question | Goes to | Recommendation |
|---|---|---|---|
| 1 | What name should appear as the author? Which language do you want to talk in? | `owner.display_name`, `owner.language` | your public name; your mother tongue |
| 2 | Your game idea in one sentence ("You are ... who must ... before ..."). | `game.pitch` | - |
| 3 | Genre? 2D or 3D? (pick 1-2 modules from `bones/genres/README.md`) | `game.genre`, `game.dimension`, `game.genre_modules` | 2D for a first game |
| 4 | Target platforms? | `game.platforms` | Windows (+ Web build for playtests) |
| 5 | Engine? Godot (default), Unity, or Unreal? | `game.engine` | Godot 4.8 |
| 6 | Budget tier: Zero ($0), Normal (~$20/month) or Magnum (~$220+/month)? See `bones/tiers.md`. | `tier` | Zero to start |
| 7 | **How many AI models will you use at the same time**, and which apps/CLIs are already installed? (1 = Solo, 2 = Duo, 3+ = Team) | `team.size`, `team.models` | Duo across two vendors |
| 8 | For each model: role (advisor / executor / reviewer), plan, and when its quota resets. | `team.models[*]` | strongest reasoning model = advisor |
| 9 | Hours per week and a target date for the first playable build. | `schedule` | 6-10 h/week, 4 weeks |
| 10 | Experience with Git and code (none / some / a lot)? | `owner.experience` | - |
| 11 | Asset sources: AI, CC0 packs, or made by you? | `assets.sources` | CC0 + one approved sample per class |
| 12 | Which words must NEVER appear in public (real name parts, ID numbers, school, address)? | `profile.local.yaml` -> `forbidden_words` | list at least your ID numbers |
| 13 | Should the game repository be public or private? | `repo.visibility` | private until the first public demo |

After the interview:
1. Run `pwsh scripts/bones.ps1 sync` (roles and MCP for the chosen models).
2. Create Issue #1: "Write the Game Soul card" (`docs/GAME_SOUL.md`) with Done when = "owner approved the card".
3. Tell the owner what to do next in 3 short lines.
