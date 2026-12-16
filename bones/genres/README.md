# Genre modules (K16)

The core of obsidian-bones (interview, stages 0-8, roles, Issue -> PR, budgets, asset ledger, fresh-eyes) works for ANY genre, 2D or 3D.
Genre-specific validators, test lists and budgets live here. The interview (question 3) picks one or two modules and writes them to
`bones/profile.yaml` -> `game.genre_modules`. The advisor copies the module's checks into Issues during stages 1-2.

| Module | For | Sample in `game/` |
|---|---|---|
| `platformer-2d.md` | 2D platformer, metroidvania | `scripts/reachability.gd` + `tests/test_reachability.gd`, `scenes/main.tscn` |
| `action-3d.md` | 3D action / adventure | `scripts/height_reach.gd` + `tests/test_height_reach.gd`, `scenes/main_3d.tscn` |
| `puzzle.md` | puzzle games | - |
| `rpg-strategy.md` | RPG, strategy, management | - |
| `narrative.md` | visual novel, narrative | - |
| `shooter.md` | FPS / TPS | - |

3D note: GitHub's free runners have no GPU, so CI runs logic tests and the headless benchmark only.
Measure 3D RENDER performance on a real minimum-spec device (skill `device-matrix`). 3D assets: Blender -> glTF. For heavy 3D, consider Unity or Unreal (`engines/`).
