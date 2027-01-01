---
name: frame-data
description: Keep a frame-data sheet for every attack and test that the tell comes before the hit. Use for combat, bosses, hazards (idea I13).
---

# frame-data

1. Sheet per attack (resource or CSV): startup / active / recovery frames, hitbox size, damage, tell (visual + audio) start frame.
2. Rule test: tell_start + reaction_frames (e.g. 12 at 60 fps) <= active_start for every enemy attack.
3. Debug overlay: draw hitboxes and the current frame number (toggle in debug builds only).
4. Animation and hitbox read the SAME sheet, so they cannot drift (W7).
5. Attach a held tool straight to the hand. When it is let go, take its position at the time of the event, not at the next frame.
6. Timing from a recording: read the presentation time of each frame. Frame number divided by the average rate can be off by 100 ms.
