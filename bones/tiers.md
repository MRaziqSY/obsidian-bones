# Tiers (prices checked 2026-12-16 from official pages; `bones.ps1 doctor` warns after 60 days)
price_checked: 2026-12-16

There is **no free tier**. Free AI quotas are now too small to build a game: in a real test the free Gemini quota ran out during the
interview, and Google closed Gemini CLI sign-in for personal accounts on 18 June 2026. One subscription (~$20/month) is the realistic minimum.
The single source for tools and vendors is `bones/vendors.json`.

| | **Normal** (recommended start) | **Magnum** (heavy games) |
|---|---|---|
| Cost | ~$20/month: ONE subscription | ~$220+/month: Claude Max + ChatGPT Pro |
| Main app (where you talk to the AI) | Claude Pro -> Claude Desktop (Code tab) / ChatGPT Plus -> ChatGPT desktop (Codex) / Google AI Pro -> Antigravity App | Claude Desktop or ChatGPT (Codex) - your choice |
| Behind the scenes (CLIs, installed by MULAI) | the main AI's CLI (`claude` / `codex` / `agy`) + one free reviewer of another vendor: Antigravity CLI (free Google account, weekly quota) or Copilot Free | `claude` + `codex` + `agy` |
| Setup | Duo: main AI writes, the other vendor reviews (read-only, does not use your main quota) | Team: advisor + 2 executors (one worktree per Issue) + cross-vendor reviewer |
| Engine | Godot 4.8 (free) | same; Unity/Unreal notes in `engines/` |
| Assets & audio | Blender, Krita/LibreSprite, CC0 packs, ElevenLabs Free | + ElevenLabs Creator, 3D generators via Blender MCP, Aseprite |
| Honest limits | 5-hour + weekly limits; the claude.ai / ChatGPT chat shares the same quota; heavy days may wait for a reset | high monthly cost; weekly limits still exist; parallel agents need Issue/worktree discipline |
| Realistic first game | S version (1 mechanic, 1 level/arena, win + lose, menu) in 2-4 weeks at 6-10 h/week | bigger scope, still S first (rule R1) |

If the free reviewer is missing or out of quota, reviews fall back to a fresh read-only session of your main AI (the Solo rule): nothing stops.
Change tier or subscription any time: MULAI.cmd -> 2, or tell the AI "ganti tier" / "change tier". No game work is lost (it lives in GitHub).

Sources: claude.com/pricing; chatgpt.com/pricing; gemini.google/subscriptions; antigravity.google/docs/plans; docs.github.com/en/copilot/get-started/plans;
developers.google.com/gemini-code-assist/docs/deprecations/code-assist-individuals.
