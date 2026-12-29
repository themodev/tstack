---
name: reflect
description: >-
  Persist high-signal lessons from mistakes, corrections, or finished milestones into structural
  checks, lean project AGENTS.md invariants, or domain/verification skills, and prune stale docs.
  Triggers: "reflect", "learn", "remember this", "meditate", "audit docs".
---

# Reflect & Learn (Machine-First)

You are encoding lessons for future agents, not writing a human journal. **Quality bar:** a note
earns its place only if it is **high-signal** (an agent would reliably get this wrong without it),
**high-frequency**, or **high-impact** (getting it wrong wastes hours or money). Prune anything
obsolete or already enforced by code.

## Route Each Lesson Up the Inverse Trust Pyramid

1. **Structural check first (best):** Can architecture, types, a lint rule with an actionable fix
   message, or an AST/boundary test (e.g., `architecture.test.ts` enforcing module boundaries or
   single primitive wrappers) make the mistake impossible? Prefer code over prose.
2. **Repo-wide invariant:** Add a terse, machine-oriented bullet below `<!-- amine-agents:end -->`
   in the repo's `AGENTS.md`. Keep repo `AGENTS.md` lean (`<= 24 KB`); delete or tighten an older
   line whenever you add a new one.
3. **Domain or verification skill:** Push multi-step domain playbooks into
   `<repo>/.agents/skills/<domain>/SKILL.md` (symlinked to `.claude/skills/<domain>`). Once an app
   grows multiple surfaces, scaffold a scoped `<repo>/.agents/skills/verify-<app>/` skill using
   [`references/verify-app-template.md`](references/verify-app-template.md).
4. **Private machine/account notes (anti-public-leak rule):**
   - **Never** write private project names, hostnames, account IDs, preview URLs, or credentials
     into a public skills repo (`~/.tstack`).
   - Machine-local private notes go **below `<!-- amine-agents:end -->` in `~/.agents/AGENTS.md`**
     (automatically loaded by both Claude Code and Antigravity via symlinks, and preserved by
     `install.sh` marker splicing).

## Audit & Prune ("meditate")
When auditing docs, classify each rule as: (a) restates code/types → **delete**, (b) mechanically
enforceable → **convert to lint/type/test & delete prose**, (c) irreducible judgment call → **keep
concise**. Strip duplicated vendored skill references and verify all `.claude/skills/` and
`.claude/rules/` symlinks resolve cleanly.
