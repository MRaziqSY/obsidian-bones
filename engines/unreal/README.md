# Unreal adapter (Unreal Engine 5.9, checked 2026-12-16)

- License: free; 5% royalty on lifetime gross revenue above $1 million per product.
- Official AI support in 5.9: Unreal MCP, Unreal Assistant, Python automation. Add the MCP to `bones/mcp/catalog.yaml` as `unreal` (stages 2-5).
- Tests: Automation tests / Gauntlet. CI is heavy (large engine, long builds): free GitHub runners are usually too small; use a self-hosted runner or build locally and upload with the release checklist.
- Best for heavy 3D. Keep this kit's process files (`bones/`, `docs/`, `assets/LEDGER.csv`, Issues/PRs) unchanged.
