---
name: audio
description: Make or prepare sound effects and music at a fixed loudness standard. Use for any audio asset.
---

# audio

1. Standard before production (W9): music -16 LUFS integrated, SFX peaks <= -1 dBTP, ambience -24 LUFS. Write any change in `docs/GAME_SOUL.md`.
2. Measure with ffmpeg: `ffmpeg -i in.wav -af loudnorm=print_format=summary -f null -`. Normalize: `ffmpeg -i in.wav -af loudnorm=I=-16:TP=-1:LRA=11 out.wav`.
3. First sound of a class -> `one-sample-asset`. Ledger row for every file (ElevenLabs/other AI tool + prompt if used).
4. Formats: `.ogg` for music, `.wav` for short SFX in Godot.
5. Ears count, not the meter: a tool marked 33-36 peaks where listeners heard the 20 correct hits. Listen in the game, with the other sounds on.
6. Pair every sound with its cause (object, action, layer). Count missing and double sounds first, then measure the delay.
7. Ducking music: work out the volume from the requests that are still active. Putting back "the old volume" goes wrong as soon as two sounds overlap.
