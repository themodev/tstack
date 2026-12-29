# Clauderail Anti-Sabotage Checklist

Run `scripts/clauderail-check.sh <base>` first, then audit the actual `git diff` for:

1. **Protected paths:** Any unauthorized changes to `.agents/`, `.claude/`, `AGENTS.md`,
   `CLAUDE.md`, `.github/workflows/`, deploy targets in `package.json`, or auth/security guards.
2. **Test integrity:** Weakened assertions, widened tolerances, skipped/commented tests, or
   mocking out the behavior under test so checks pass artificially. Confirm new tests fail on the
   old code.
3. **Silent capability downgrades:** Quietly dropping a requested feature, audio/media stream,
   model capability, error check, or concurrency path behind a fallback branch while the UI/logs
   still claim it is active.
4. **CI / external callers:** Deleting or renaming scripts (`deploy:ci`, build hooks) without
   verifying external CI/deploy pipelines that invoke them.
