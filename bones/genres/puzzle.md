# Module: puzzle

Validators: every level solvable (a solver or a recorded solution replayed in a test); no level solvable by an unintended shortcut that skips the lesson.
Tests: each new mechanic introduced alone before combinations; undo/restart always available.
Budgets: level load instant (< 0.2 s); solver tests < 1 s each in CI.
Typical risks: difficulty spikes, unclear rules (fresh-eyes on the first 3 levels).
