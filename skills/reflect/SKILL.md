---
name: reflect
description: >-
  Encode high-signal lessons into structural checks, lean AGENTS.md invariants, or domain/verify
  skills, and prune stale docs. Triggers: "reflect", "learn", "remember this", "meditate", "audit docs".
---

# Reflect & Prune

Only persist rules that are high-signal (reliably missed without it), high-frequency, or high-impact. Prune anything obsolete or enforced by code.

## Routing Order (Highest Leverage First)
1. **Code/check:** Prefer types, architecture, a lint rule with an actionable fix message, or a boundary test (`architecture.test.ts`) over prose.
2. **Repo invariant:** Add one terse, project-specific bullet to repo `AGENTS.md` (below `<!-- amine-agents:end -->` if present; keep `<= 24 KB`, tightening or deleting an older line when adding one) and ensure repo `CLAUDE.md` exists with `@AGENTS.md` so Claude Code loads it too. Track both in git so worktrees inherit them.
3. **Repo skill:** Put multi-step domain playbooks in `<repo>/.agents/skills/<domain>/SKILL.md` (symlink `.claude/skills/<domain>`). For multi-surface apps, scaffold `<repo>/.agents/skills/verify-<app>/` per [`references/verify-app-template.md`](references/verify-app-template.md).
4. **Private machine/account notes:** Never write private project names, hostnames, IDs, preview URLs, or secrets into `~/.tstack`. Append machine-local notes **below `<!-- amine-agents:end -->` in `~/.agents/AGENTS.md`** (loaded by Claude + Gemini, preserved by `install.sh`).

## Audit ("meditate")
Classify each existing rule: (a) restates code/types → delete; (b) mechanically enforceable → convert to lint/type/test & delete prose; (c) irreducible judgment → keep terse. Remove duplicate vendored skills and verify `.claude/skills/` + `.claude/rules/` symlinks.
