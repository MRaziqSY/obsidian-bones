---
name: interview
description: Fallback interview when bones/profile.yaml is missing or interview_done is false and the owner cannot run MULAI.cmd. Writes the profile and opens Issue 1. Use only when MULAI/START was not used.
---

# interview

Normally MULAI.cmd / START.cmd runs this interview WITHOUT any AI quota and writes the profile. Prefer it: ask the owner to double-click `MULAI.cmd`.
Only if they cannot:
1. Follow `bones/INTERVIEW.md`: one question at a time, in the owner's language, recommendation first, "skip" accepted. Keep your messages short (quota).
2. Tier and AI team come from the subscription (`bones/vendors.json` -> `subscriptions`): main AI + reviewer of another vendor.
3. Write `bones/profile.yaml` like `bones/profile.example.yaml` with `interview_done: true`. Private answers (forbidden words, real names) go ONLY to `bones/profile.local.yaml` (git-ignored).
4. Run `pwsh scripts/bones.ps1 sync`, open Issue #1 "Write the Game Soul card".
5. Continue with the `guide` skill.
