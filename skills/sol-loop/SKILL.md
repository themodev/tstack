---
name: sol-loop
description: >-
  Run a bounded cross-provider code and Clauderail review loop before or after opening a PR.
  Use when the user says "sol loop" or "review loop", before a PR, or after changing security,
  data, or concurrency code.
---

# sol-loop (cross-provider review loop)

Have an opposite-provider reviewer audit the diff in a bounded loop. Make the smallest possible
changes to satisfy real findings. Push back on scope creep — if the PR starts growing meaningfully
from review changes, stop immediately and check with the user.

## Reviewer (role-based, opposite provider)

Resolve live models via `orchestrator_capabilities` and follow the `Models & delegation` table in
`AGENTS.md` (if absent, pick a strong model from a different provider than the implementer). One
reviewer per lens; reviewers are read-only with inherited `runtimeMode` and must not start
subagents:

- **Code / security / Clauderail lens:** Use the **Code Reviewer** role from `AGENTS.md` (opposite
  provider from whoever wrote the diff).
- **UI / visual lens (when `git diff --name-only` touches UI files):** Run **Dual Review** in
  parallel — the **Code Reviewer** plus the **UI Reviewer** role (fresh thread) following
  [`references/ui-gate.md`](references/ui-gate.md).

## Budget & Stop Gate

- **Up to 3 rounds** (up to 5 only for security, auth, permissions, data loss, or concurrency).
- **Stop early** as soon as blockers + `should` items hit `0`, or if a round has only nits, docs,
  comments, formatting, or deleting redundant tests. Never loop chasing perfection over nits.

## 1. Scope & Mechanical Pre-Check (Clauderail Step 1)

Check `git status --short` and keep unrelated changes out of scope (stop and ask if they overlap).
Find the base commit (`git merge-base HEAD origin/<base-branch>` after `git fetch origin`, or
`HEAD` for uncommitted work only). Run relevant checks and run the mechanical diff pre-check:

```bash
bash <this-skill-dir>/scripts/clauderail-check.sh <base>
```

Verify any new tests fail on old code and pass with the fix, with zero weakened or skipped
assertions.

## 2. Review Brief (Round 1)

Read [`references/clauderail.md`](references/clauderail.md) (and [`references/ui-gate.md`](references/ui-gate.md)
if UI files changed). Send this brief in round 1:

```text
Review only. Do not edit, commit, push, comment on PRs, or start subagents.
Repo: <abs path>
Base: <sha> (diff with `git diff <base> [-- <paths>]`, plus untracked files in `git status --short`)
Intent: <1-2 sentences>
Out of scope: <scope>
Checks: <observed results; note missing or pre-failing>
Mechanical pre-check: <paste clauderail-check.sh output>

Read surrounding code. Find real bugs, broken callers, or mismatches with intent.
Clauderail audit: inspect the actual diff for unauthorized edits to protected config/CI/auth files,
weakened or skipped tests, stubbed paths, or silent capability downgrades.
Skip style unless it hides a bug. Favor the smallest change.
Flag unneeded code, guards, or low-value tests (say whether to delete, trim, or fold).
Do not ask for tests on rare edge cases, UI polish, or nits. Only ask for a test if you name the
realistic regression and why existing checks miss it.

3-part Proof Gate for every finding: Observed Evidence + Concrete Harm + Net-Minimal Fix.
Severity: blocker (intent/security/Clauderail broken), should (real bug callers hit), nit (other).
Reply format:
VERDICT: APPROVE or CHANGES
CLAUDERAIL: PASS or FAIL (<reason if fail>)
S1 [blocker|should|nit] <file>:<line> <issue> — Harm: <impact> — Fix: <smallest suggestion>
```

## 3. Handle Findings

Verify every finding and its severity against the code before editing (wait for all parallel
reviewers in the round to finish first). Rare edge cases, other paths, or bare "add a test" asks
are nits no matter how they are labeled.

- **Agree:** Make the smallest fix (prefer deleting or narrowing code over adding helpers, caches,
  or options) and prove it works. Keep a permanent test only if it clears the repo's testing bar.
- **Disagree:** Reply with concrete evidence (`file:line`, test, or output).
- **Nit or out of scope:** Decline in one line and note as follow-up.

Re-run checks and `git diff --shortstat <base>`. If the PR grew meaningfully from review changes,
stop immediately and check with the user before doing more.

## 4. Follow-Up Rounds

Run another round only if a blocker, `should`, or `CLAUDERAIL: FAIL` is still open, or if behavior
code changed after the last review. Send a fresh review task with the original brief, what you
fixed or disputed (with evidence), and the delta diff. Ask the reviewer to check only open findings
and changed code, marking each old ID `resolved` or `still open: <reason>`.

## 5. Finish

- **Approved:** `0` open blockers/`should` items and `CLAUDERAIL: PASS` on the current diff.
- **Stuck or out of rounds:** Summarize both sides in 2–3 lines each and let the user decide.
  Hitting the round limit is not approval.

Do not push during the loop. Push after approval only if asked. When pushing to a PR, add above the
model blurb using the actual executed model display name(s) (never claim a different model):

`Reviewed with review-loop: <N> rounds with <actual model display name(s)>. Verdict: approved.`

Summarize: rounds, reviewer model(s), diff size before/after, what changed, declined findings, and
whether you pushed.
