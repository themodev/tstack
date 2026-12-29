---
name: council
description: >-
  Bounded multi-model consensus review using the roles in AGENTS.md (Code Reviewer, Orchestrator/
  Architect, and fresh UI/Implementer reviewer). Trigger when the user says "council".
---

# Council

Before auditing, address outstanding PR comments, fix known issues, and run checks (skip fixes to
code being replaced).

Follow the `Models & delegation` table in `AGENTS.md` (if absent, use three strong models across
different providers at `high` effort) and run **three read-only delegates in parallel**:

1. **Code Reviewer** (`AGENTS.md` role, `high`) — correctness, security, concurrency, Clauderail
   diff audit.
2. **Architect / Second Lens** (e.g., Orchestrator model at `high`) — architecture, state
   lifecycles, cross-file seams.
3. **Fresh Opposite-Provider Reviewer** (fresh Implementer/UI Reviewer thread at `high`) — minimal
   diffs, edge cases, and DPR-2 UI craft against `deslop-ui` + `DESIGN.md` when UI changed.

For code reviews or `council N`, ask each delegate for a score out of 10 and require the **3-part
Proof Gate** (*Observed Evidence + Concrete Harm + Net-Minimal Fix*) on every deduction. Tell them
to flag low-value or redundant tests and not deduct for missing permanent tests on narrow fixes or
UI polish when proof is provided.

## Running rounds (bounded — never chase nits)

- **Hard cap: 2–3 rounds max.** Stop as soon as real bugs (`blocker`/`should`) hit `0` or every
  delegate hits the target bar — never loop chasing `10/10` over P3 style nits.
- Verify each delegate's findings against the code as results arrive, but do not edit files until
  all delegates finish the round.
- Fight scope creep: never add tests or helpers just to chase nits or higher scores. If the PR size
  starts to grow meaningfully from review changes, stop immediately and check with the user.

## Reporting

Report all results in the thread using the actual executed model names. If a PR is open, edit the
PR description (do not post a comment) to place this table before the final attribution line:

```markdown
## Council review

Rounds: 2

| Delegate | Round 1 | Round 2 |
| --- | --- | --- |
| <Model A> | 7/10 | 9/10 |
| <Model B> | 8/10 | 9/10 |
| <Model C> | 7/10 | 9/10 |
```

Write `no score` if a delegate omits one; never invent a score.
