---
name: profile-checklist
description: Work through the profiling checklist when frame time or memory is over budget. Use in stage 5 (idea I20).
---

# profile-checklist

- [ ] Godot profiler + monitors: which script/process eats the frame?
- [ ] Load asynchronously / in stages (`ResourceLoader.load_threaded_request`), never hundreds of images at once.
- [ ] Texture atlases and compression; mipmaps only for 3D.
- [ ] Object pooling for bullets/particles/enemies.
- [ ] Fewer draw calls (batching, fewer unique materials).
- [ ] Precompile shaders (warm-up scene) to avoid stutter.
- [ ] Free assets when leaving an area; check for leaks with a soak test.
- [ ] Measure before and after on the same device, same scene, same graphics level, and look at processor and GPU time, not at a capped FPS.
- [ ] Write down the fixes that did nothing too, so nobody tries them again.
