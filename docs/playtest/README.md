# 15-minute playtest form (idea I15) - same form every milestone

Build: tag `v...` (the exported build, rule R6). Tester: first name or nickname only. Device + input: ...

1. Before playing: what do you think this game is, from the store image? 
2. Play 15 minutes without help. The observer writes the time of every stop, question or confusion.
3. Where did you first not know what to do? (minute)
4. What was the most fun moment?
5. What looked broken or ugly?
6. One word for how it felt.
7. Would you play again tomorrow? (yes / maybe / no)

Observer: turn every answer into Issues with the skill `playtest-report` (classes P/F/K/V). Attach `user://telemetry.csv` if available.

Loop gate (stages 1-2, skill `loop-lab`): question 7 counts "yes" only (maybe = no) for `loop_play_again_pct`; question 4 is
"the most exciting moment" every tester must name; write the session minutes and the funnel steps
(`bones/templates/FUNNEL.md`) per round into `docs/LOOP.md`. Roblox gray-box rounds: Playtest mode, up to 10 early testers.
