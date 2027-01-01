---
name: accessibility
description: Polish accessibility and localization: remap, subtitles, text size, color-blind safe, assist mode, pseudo-localization. Use in stage 5 (idea I22).
---

# accessibility

1. Options menu: key/button remap, subtitles, text size, screen shake off, color-blind safe palette check, assist mode (slower game / more health).
2. All player text in the translation table (`game/locale/*.csv`). No text in code.
3. Pseudo-localization: Godot Project Settings -> Internationalization -> Pseudolocalization (expand 30-40%, accents). Play and file every cut-off or overlapping text as class V/K.
4. Layout: calculate the room with the longest language, large text, the safe area and the size of a finger. Show hints by the state of the game, after the player has control again, because scenes can be skipped.
5. Numbers that pop up close together are merged so they stay readable. That does not stop double counting: for that every event needs an id.
