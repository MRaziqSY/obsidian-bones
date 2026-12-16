# Unity adapter (Unity 6.7 LTS, checked 2026-12-16)

- License: Unity Personal is free while revenue + funding stay under $200K per 12 months; above that Unity Pro.
- Official AI support: Unity's agent plugin (skills + Unity CLI + MCP server) for Claude Code, Codex and others, free; needs Unity 6.0+. Add it to `bones/mcp/catalog.yaml` as `unity` (stages 2-5) after installing it from Unity's docs.
- Tests: Unity Test Framework (Edit Mode for logic, Play Mode for scenes). CI: use a Unity CI action with a license secret; GPU-less runners run Edit Mode tests only.
- Changes to this kit: replace `game/` with your Unity project, point `ci.yml`/`perf.yml` at Unity test commands, keep everything in `bones/`, `docs/`, `assets/LEDGER.csv`.
