---
name: release-checklist
description: Run the release train: tag from CI, changelog, AI disclosure, privacy scan, credits, device matrix. Use before any public build (idea I24).
---

# release-checklist

- [ ] `main` green (ci + perf); 0 open P/F bugs.
- [ ] Device matrix ticked (`device-matrix`); soak test passed (`soak-test`).
- [ ] `pwsh scripts/bones.ps1 check` green (privacy, ledger, encoding).
- [ ] AI disclosure text generated from `assets/LEDGER.csv` (`pwsh scripts/bones.ps1 disclosure`) and pasted into the store page (Steam content survey / itch.io AI field).
- [ ] Credits: engine and library licenses, CC0 authors you want to thank.
- [ ] Version bumped in `game/project.godot` (`config/version`).
- [ ] Owner pushes the tag `vX.Y.Z` (or `vX.Y.Z-rc1` for a pre-release); `release.yml` builds and publishes. Never make tags by hand on another commit, never delete them.
