# Danfo Empire: Change rules

Owner: Karris. How giving change works, with worked examples. Every example in section 3 is a test in `tests/run_tests.gd` (`check_rules_examples`). Code: `src/systems/change.gd`. Numbers: `data/game.json` and `data/passengers.json`.

## 1. Rules

1. Money is whole naira (`int`).
2. **Due** = paid − fare. Fares are multiples of ₦50 and passengers pay with ₦100, ₦200, ₦500 or ₦1,000, so the due is always a multiple of ₦50.
3. The player gives change with ₦50, ₦100, ₦200 and ₦500 notes. There is no limit on notes, so any due can be made: there is no "cannot make change" case.
4. Tapping a note adds it. Tapping a note already given takes one of that value back. Taking back a note that was never given does nothing.
5. The passenger is finished the moment the notes given reach or pass the due. Taps after that do nothing.
6. **Exact:** notes given = due. Cash goes up by the fare. Goodwill goes up by the passenger type's `goodwill_exact`.
7. **Overpaid:** notes given > due. Cash goes up by fare − (given − due). That can be zero or negative.
8. **Walked off:** patience runs out first. No cash. Goodwill goes down by the type's `goodwill_walkoff`. Later taps do nothing.
9. **Fake note:** only the Fake-note payer has one; their paid amount shows "(faded note)" and a Reject button appears.
   - Reject: the passenger leaves. No cash. Goodwill changes by `goodwill_rejected_fake`. Notes already given come back.
   - Give change anyway: once the notes given reach or pass the due, all of it is lost (cash goes down by the notes given). The fake note is worth nothing.
   - Reject does nothing for a real note.
10. **Student discount:** Grant lowers the fare by the discount (₦50), so the due goes up by ₦50, and adds `goodwill_grant`. Refuse keeps the fare and adds `goodwill_refuse` (a loss). Either way, notes given before the choice are returned and the change starts again.
11. Cash is only added or taken when the passenger finishes, never note by note.

## 2. Open questions

- **[OPEN]** If two run endings happen at the same moment, which wins? Proposed order: Bus, Goodwill, Park 0, Park 100, Cash. Today the first meter changed is checked first.
- **[OPEN]** Should walking off also cost cash (a refund)? Today it costs Goodwill only.

## 3. Worked examples

Taps: `+100` gives a ₦100 note, `−100` takes one back, `Reject` taps Reject, `walks off` means patience ran out.

| # | Passenger | Paid | Fare | Due | Taps | Result | Cash |
|---|---|---|---|---|---|---|---|
| 1 | Regular | 500 | 350 | 150 | +100 +50 | exact | +350 |
| 2 | Regular | 200 | 150 | 50 | +50 | exact | +150 |
| 3 | Regular | 1000 | 650 | 350 | +200 +100 +50 | exact | +650 |
| 4 | Regular | 500 | 350 | 150 | +100, walks off, +50 | walked off | 0 |
| 5 | Regular | 200 | 150 | 50 | +100 | overpaid | +100 |
| 6 | Regular | 500 | 350 | 150 | +200 | overpaid | +300 |
| 7 | Regular | 1000 | 300 | 700 | +500 +500 | overpaid | 0 |
| 8 | Regular | 1000 | 400 | 600 | +500 +200 | overpaid | +300 |
| 9 | Regular | 500 | 450 | 50 | +100 | overpaid | +400 |
| 10 | Big-note payer | 1000 | 600 | 400 | +500 +500 (second tap ignored) | overpaid | +500 |
| 11 | Regular | 500 | 300 | 200 | +100 −100 +200 | exact | +300 |
| 12 | Big-note payer | 1000 | 350 | 650 | +500 +100 −100 +100 +50 | exact | +350 |
| 13 | Regular | 500 | 350 | 150 | −100 (ignored) +100 +50 | exact | +350 |
| 14 | Fake-note payer | 1000 | 300 | 700 | +500 +200 | accepted fake | −700 |
| 15 | Fake-note payer | 1000 | 300 | 700 | +500 +500 | accepted fake | −1000 |
| 16 | Fake-note payer | 1000 | 400 | 600 | Reject | rejected fake | 0 |
| 17 | Fake-note payer | 1000 | 400 | 600 | +500 Reject | rejected fake | 0 |
| 18 | Regular | 500 | 350 | 150 | Reject (ignored) +100 +50 | exact | +350 |
| 19 | Student, granted | 200 | 150 → 100 | 100 | +100 | exact | +100 |
| 20 | Big-note payer | 1000 | 150 | 850 | +500 +200 +100 +50 | exact | +150 |
