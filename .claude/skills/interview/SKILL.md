---
name: interview
description: Run the first-session interview, write bones/profile.yaml and the private profile.local.yaml, then open Issue 1. Use when profile.yaml is missing or the owner says start.
---

# interview

1. Follow `bones/INTERVIEW.md`: one question at a time, in the owner's language, recommendation first, "skip" accepted.
2. Question 7 (how many models) decides Solo/Duo/Team; question 8 makes one role card per model (role, plan, quota reset) - idea I1.
3. Write `bones/profile.yaml` from `bones/profile.example.yaml` with `interview_done: true`. Private answers (forbidden words, real names) go ONLY to `bones/profile.local.yaml` (git-ignored) - idea I2.
4. Run `pwsh scripts/bones.ps1 sync`, open Issue #1 "Write the Game Soul card", and give the owner a 3-line next step.
