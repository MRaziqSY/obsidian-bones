# Core loop - <game name>

Copied to `docs/LOOP.md` by skill `loop-lab`. One page. Loop first: no systems before `Gate: PASSED` (bones/STAGES.md).
Gate: OPEN

## 1. Loop canvas (4 layers)
| Layer | Question | Our answer |
|---|---|---|
| 30 seconds | What does the player do again and again? What is the verb, the feedback, the tiny reward? | |
| Session (5-15 min) | What goal does one session have, and how does it end on a high? | |
| Meta (days) | Why come back tomorrow? What grows, unlocks or changes? | |
| Social | Why play with or show it to friends (co-op, rivalry, sharing a moment, a clip worth posting)? | |

Most exciting moment we want testers to name: ...

## 2. Inspiration teardown (patterns, never copies)
| Game | Its 30-second loop | Session hook | Why players return | Pattern we borrow (in our own form) | What we will NOT copy |
|---|---|---|---|---|---|
| | | | | | |

## 3. Gray-box variants (2-3, gray boxes only, no systems)
| Variant | One-line idea | Success measure | Issue (`loop-experiment`) |
|---|---|---|---|
| A | | | # |
| B | | | # |
| C (optional) | | | # |

## 4. Test rounds
Measures per round (targets in `bones/budgets.yaml`): play-again % (`loop_play_again_pct`), average session minutes
(`loop_session_minutes`), most exciting moment named (yes/no per tester), funnel (`bones/templates/FUNNEL.md`), D1 retention when published.

| Round | Date | Variant | Testers | Play again % | Avg session (min) | Moment named | Funnel loop 2 done % | D1 % | Decision |
|---|---|---|---|---|---|---|---|---|---|
| 1 | | | | | | | | | keep / change / drop |

## 5. Gate
Write `Gate: PASSED` at the top (replacing `Gate: OPEN`) only when the owner agrees all stage 2 gate items are true,
with the round number as proof. Then `bones.ps1 stage 3` allows systems.
