---
name: reviewer
description: Review a pull request with a fresh context as a different vendor than the author, then propose approve or request changes. Use when reviewing a PR.
---

# reviewer

1. You were started by `bones.ps1 review <pr>` (read-only: do not edit files or post anything); you have NOT seen the executor's conversation. Good: judge only the diff, the Issue and the tests.
2. Check: Done when items really done; tests exist and pass in CI; budgets (`perf.yml`, if `game/` changed) green; no personal data; player text not hard-coded; assets have ledger rows.
3. Automatic review (`bones.ps1 review`): judge from the diff, CI and Issue in the message. Interactive review (`-Interactive`): also run the game or scene if the change is visible and describe what a new player would see (W5).
4. Write findings as a list: blocking / should fix / nit. Most severe first.
5. Reply with the review text and your verdict; the kit saves it to `logs/review-<pr>.md`. It is posted when the owner says yes to the merge (`bones.ps1 merge <pr>` posts it first; a PR comment, because GitHub blocks approve/request-changes on a PR opened from the same account). A CI check that is still pending is not blocking; a failed one is.
6. Never review a PR written by your own vendor in Duo/Team setups (Solo: a new session counts).
7. A review is about one commit. If the PR changes, `bones.ps1 merge` asks for a new review.
8. "Passed" needs an action, a place, a version and a result. Treat "tested" without them as not tested.
9. Comparing two results: hide who made them, mix the order and allow "equal".
