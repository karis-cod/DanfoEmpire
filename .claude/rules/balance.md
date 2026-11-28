# Balance rules

- Every number (fares, prices, dues, meter effects, patience, chances) lives in `data/*.json`. No numbers in scripts except 0, 1 and array indexes.
- Money is `int` naira. Never `float`.
- Meters Goodwill, Bus and Park are clamped to 0..100 after every change.
- After any change to numbers, run `godot --headless --path . -s tools/balance_sim.gd` and record the result in `docs/DECISIONS.md`.
- Targets (PRD section 15):
  - A casual player lasts about 4 to 5 days.
  - The best bots reach Day 7 in about 5 to 15% of runs.
  - No upgrade or choice is best in more than about 60% of runs.
  - No event card has a "correct" choice every time.
- Every choice costs something. There is no free option.
- Corruption and bribery never pay off without a cost.
