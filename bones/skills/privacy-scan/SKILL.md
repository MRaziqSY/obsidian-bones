---
name: privacy-scan
description: Check the repo for personal data and secrets before every push. Use before committing, releasing, or making a repo public.
---

# privacy-scan

1. Run `pwsh scripts/bones.ps1 check` (scan is part of it). CI runs the same scan on every push.
2. Patterns: e-mail addresses, phone numbers, long ID-like digit runs, API keys/tokens, plus every word in `bones/profile.local.yaml` -> `forbidden_words` and in the repo secret `PRIVACY_WORDS` (comma-separated).
3. A hit in history (already pushed) cannot be undone by a new commit: tell the owner, rotate the secret, and ask before any history rewrite.
