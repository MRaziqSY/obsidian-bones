# Module: 2D platformer / metroidvania

Validators: jump reachability per level (`game/scripts/reachability.gd`: max rise, max gap, headroom, bottomless pits); one test per level.
Tests: frame data for every attack (skill `frame-data`), tell before hit; coyote time and input buffer in the feel lab; map legend readable (fresh-eyes).
Budgets: 60 fps on the minimum device with the busiest room; room load < 0.5 s (stream rooms, never load every sprite at once).
Typical risks: unreachable ledges, invisible climb routes, unreadable boss tells, too many invented words.
