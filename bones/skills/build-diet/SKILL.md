---
name: build-diet
description: Shrink and clean the release build. Use before release (idea I23).
---

# build-diet

1. Remove unused assets and debug scenes from the export filter.
2. Compress textures/audio; check the export size against `build_mb` in budgets.
3. Scan the exe with Windows Defender / VirusTotal for false positives before publishing.
4. Record the final download size in the release notes.
