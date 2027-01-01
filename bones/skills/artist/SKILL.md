---
name: artist
description: Create or prepare 2D/3D art that follows the style frame and the ledger. Use for sprites, tiles, UI art, 3D models.
---

# artist

1. Read the style frame and palette in `docs/GAME_SOUL.md`. First item of a class -> `one-sample-asset`.
2. Tools by tier: Krita/LibreSprite/Blender (free, every tier), + Aseprite / Blender MCP / 3D generators (Magnum).
3. Export to `game/assets/<class>/`, power-of-two atlases where possible, and add a ledger row (source, license, AI tool + prompt if used).
4. Check it in game at the real resolution, not only in the editor.
5. 3D after reducing faces: check normals and textures, then look from many angles with back faces hidden. Four pictures missed holes that 120 angles found.
6. Effects: give every layer one job (core, shape, separation, direction, contact, detail, fade, light). Hide them one by one and delete a layer that changes nothing. Look at it on a light and on a dark background.
7. An effect needs pictures that change over time (appear, grow, break, vanish). One still picture that only spins and scales looks cheap.
