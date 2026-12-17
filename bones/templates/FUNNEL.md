# Analytics funnel + test-wave measures

Used by skills `loop-lab` and `telemetry` for every test wave (gray-box rounds, playtests, public releases).
No personal data: event names, step numbers and timings only.

## Onboarding funnel (5 steps)
| Step | Event name | Fires when |
|---|---|---|
| 1 | `spawn` | the player is in the world and can move |
| 2 | `first_action` | the first use of the core verb (jump, catch, shoot, place...) |
| 3 | `first_reward` | the first reward of the loop (points, item, sound + light) |
| 4 | `loop_1_done` | one full 30-second loop completed |
| 5 | `loop_2_done` | a second loop completed (the player chose to continue) |

Report: % of players reaching each step; the biggest drop = the next Issue.

## Measures per test wave
| Wave | Date | Build / place version | Players | Funnel 1-5 (%) | D1 retention % | Avg session (min) | Play again % | Notes |
|---|---|---|---|---|---|---|---|---|
| | | | | | | | | |

- **D1 retention**: % of new players of day X who play again on day X+1 (published games only).
- **Session length**: average minutes per session.
- Roblox: funnel events are sent with `AnalyticsService:LogOnboardingFunnelStepEvent` from the **server**, and only in a
  **published** game (not in Studio). D1 retention and session length are in the Creator Hub analytics. See `engines/roblox/README.md`.
- Godot: log the same event names locally (`user://telemetry.csv`, skill `telemetry`); testers send the file with the form.
