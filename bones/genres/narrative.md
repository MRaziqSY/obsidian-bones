# Module: visual novel / narrative

Validators: every branch reachable and every ending reachable (graph test over the dialogue data); every text key exists in the translation table; no text overflow at the largest font size (pseudo-localization).
Tests: save in any scene and reload; skip/auto/backlog work.
Budgets: text box fits 3 lines at 1280x720; scene load < 0.5 s.
Typical risks: branch explosion (keep a scope ladder per chapter), voice and text out of sync.
