# Module: 3D action / adventure

Validators: height-grid / navmesh reachability (`game/scripts/height_reach.gd` pattern; for real levels bake a NavigationMesh and test paths with NavigationServer3D in a GdUnit4 test).
Tests: camera never clips into walls on the critical path; lock-on and targeting readable; fall-out-of-world catch volume.
Budgets: draw calls and triangle count per area; LOD and occlusion set for every large mesh; 3D render fps measured on the real minimum device (CI has no GPU).
Typical risks: camera sickness, scale of levels vs. walking speed, asset volume (use one approved sample per class).

## Starter: a small first 3D game (S version, 2-4 weeks at 6-10 h/week)
Start from `game/scenes/main_3d.tscn`. Build in this order, one Issue each, and play it after every step:
1. Player: a capsule with a third-person follow camera (spring arm), walk + jump, no camera clipping.
2. Arena: one small level made of boxes (blockout); a fall-out-of-world catch volume that respawns the player.
3. Goal: collect N items OR reach a beacon, with an on-screen counter (translation table).
4. Hazard: one moving obstacle or simple enemy that resets the player on touch.
5. Win and lose: a timer or lives; win screen and retry screen; a simple start menu.
6. Feel pass: camera smoothing, jump buffer, sounds for jump/collect/hit (one approved sample each).
7. Look pass: one style (low-poly colors or one CC0 pack), lighting, fog; then export and a 15-minute playtest.
Only then: a second level, more enemies, or upgrades (M/L in `docs/SCOPE.md`).
