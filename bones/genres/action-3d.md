# Module: 3D action / adventure

Validators: height-grid / navmesh reachability (`game/scripts/height_reach.gd` pattern; for real levels bake a NavigationMesh and test paths with NavigationServer3D in a GdUnit4 test).
Tests: camera never clips into walls on the critical path; lock-on and targeting readable; fall-out-of-world catch volume.
Budgets: draw calls and triangle count per area; LOD and occlusion set for every large mesh; 3D render fps measured on the real minimum device (CI has no GPU).
Typical risks: camera sickness, scale of levels vs. walking speed, asset volume (use one approved sample per class).
