# First interview (stage 0)

**MULAI.cmd / START.cmd asks these questions itself, without any AI quota**, saves each answer (`logs/interview.json`, so it can resume),
then writes `bones/profile.yaml` (public-safe) and `bones/profile.local.yaml` (private, git-ignored) and opens Issue #1.
The AI uses this list only as a fallback (skill `interview`) when MULAI could not be run: one question at a time, recommendation first.

| # | Question | Goes to | Default |
|---|---|---|---|
| - | Language (asked first) | `owner.language` | Bahasa Indonesia |
| - | Tier and subscription; Magnum: main app (Claude or ChatGPT) | `tier`, `subscription`, `team` (from `bones/vendors.json`) | Normal + Claude Pro |
| 1 | Name shown as the author | `owner.display_name` | your GitHub login |
| 2 | Game idea in one sentence ("You are ... who must ... before ...") | `game.pitch` | empty = the AI helps in Issue #1 |
| 3 | 2D or 3D | `game.dimension` | 2D |
| 4 | Kind of game: 1-2 modules from `bones/genres/` | `game.genre_modules` | platformer-2d (2D) / action-3d (3D) |
| 5 | Platforms | `game.platforms` | Windows + Web |
| 6 | Hours per week | `schedule.hours_per_week` | 8 |
| 7 | Weeks until the first playable version | `schedule.first_playable` | 4 |
| 8 | Experience with Git and code | `owner.experience` | none |
| 9 | Asset sources | `assets.sources` | CC0 + AI + own |
| 10 | Work mode: automatic or manual (switch any time) | `work_mode` | automatic |
| 11 | Words that must never appear in public | `profile.local.yaml` -> `forbidden_words` | - |
| 12 | Private repository? | `repo.visibility` | private |
| 13 | Project / folder name | `repo.name` (folder `%USERPROFILE%\Games\<name>`) | from the pitch |

Engine is Godot 4.8 (Unity/Unreal notes in `engines/`). After the interview MULAI shows the realistic first target (S version) for the hours and weeks given.
