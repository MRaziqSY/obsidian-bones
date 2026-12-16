# Web mode (no CLI): use any AI chat in the browser

Backup mode, for when you cannot install a CLI or desktop app (any chat plan works). You work through GitHub's website (Issues, edit files, Pull Requests)
and paste these prompts into a NEW chat in ChatGPT, Claude, Gemini or Copilot. Honest limits: no MCP automation, no parallel
worktrees, no bots. Godot must still be installed to play the game (MULAI.cmd installs it).

How: open the file on GitHub, click "Raw", copy everything, paste it into the chat, then add your own text where it says <...>.

| Stage | Prompt to paste |
|---|---|
| 0 Interview | `prompt_0_interview.md` |
| 1-8 any task | `prompt_task.md` (one Issue at a time) |
| Review a PR | `prompt_review.md` (use a DIFFERENT AI or a brand-new chat) |
