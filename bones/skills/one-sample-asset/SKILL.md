---
name: one-sample-asset
description: Make one sample per asset class, get owner approval, then mass-produce. Use before creating many sprites, sounds, music, tiles or UI pieces.
---

# one-sample-asset

1. Pick the class (e.g. enemy sprite, footstep sound, UI button).
2. Make ONE sample that follows the style frame in `docs/GAME_SOUL.md` and the measure for that class (size in px, loudness in LUFS, palette).
3. Add its ledger row (`assets/LEDGER.csv`, status `sample`).
4. Show it in game (screenshot/GIF) in an Issue labelled `decision`. Wait for the owner.
5. Approved -> write the measures in the Issue, set status `approved`, then produce the rest with the same recipe.
6. Compare two samples at the same moment, camera and loudness. Keep the old one until the owner clearly picks. No answer is not a yes.
7. For a scene: first one sentence of story and 3-5 sketches without effects or text. If the sketches do not tell it, effects will not save it.
