# Module: FPS / TPS

Validators: hit registration test (projectile/raycast vs. hitbox data); spawn points reachable on the navmesh.
Tests: input latency (input to muzzle flash) measured with the profiler; mouse sensitivity and invert options; gamepad aim assist toggle.
Budgets: stable 60+ fps on the minimum device in the busiest fight; input-to-frame latency target set in `bones/budgets.yaml`.
Typical risks: motion sickness (FOV option), readability of enemies against the background.
