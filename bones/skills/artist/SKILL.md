---
name: artist
description: Create or prepare 2D/3D art that follows the style frame and the ledger. Use for sprites, tiles, UI art, 3D models.
---

# artist

1. Read the style frame and palette in `docs/GAME_SOUL.md`. First item of a class -> `one-sample-asset`.
2. Tools by tier: Krita/LibreSprite/Blender (free, every tier), + Aseprite / Blender MCP / 3D generators (Magnum).
3. Export to `game/assets/<class>/`, power-of-two atlases where possible, and add a ledger row (source, license, AI tool + prompt if used).
4. Check it in game at the real resolution, not only in the editor.
