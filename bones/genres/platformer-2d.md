# Module: 2D platformer / metroidvania

Validators: jump reachability per level (`game/scripts/reachability.gd`: max rise, max gap, headroom, bottomless pits); one test per level.
Tests: frame data for every attack (skill `frame-data`), tell before hit; coyote time and input buffer in the feel lab; map legend readable (fresh-eyes).
Budgets: 60 fps on the minimum device with the busiest room; room load < 0.5 s (stream rooms, never load every sprite at once).
Typical risks: unreachable ledges, invisible climb routes, unreadable boss tells, too many invented words.

## Starter: a small first 2D game (S version, 2-4 weeks at 6-10 h/week)
Start from `game/scenes/main.tscn`. One Issue each, play after every step:
1. Player: run + jump with coyote time and jump buffer (feel lab). 2. One level that passes the reachability test.
3. Goal: reach the exit or collect N items, with a counter. 4. One hazard or enemy. 5. Win and lose screens, a start menu.
6. Feel pass (sounds, small screen shake). 7. Look pass (one style or one CC0 pack), export, 15-minute playtest.
