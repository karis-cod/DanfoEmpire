---
name: balance-sim
description: Run the Danfo Empire balance simulator with several bot policies and report survival rate, average day reached, meter distributions and dominant strategies. Use after changing any number in data/*.json or when asked about balance.
---

# Balance sim

1. Run `godot --headless --path . -s tools/balance_sim.gd` (1,000 runs per bot: greedy, cautious, random). If the tool does not exist yet, say so and stop.
2. Report per bot: share of runs reaching Day 7, average day reached, and the most common run-end reason.
3. Compare with the targets in `.claude/rules/balance.md`. Mark each target pass or fail.
4. Flag any upgrade or event choice that is best in more than about 60% of runs.
5. Suggest at most three number changes, each naming the file and key.
6. When a change is applied, add an entry to `docs/DECISIONS.md` with the before and after results.
