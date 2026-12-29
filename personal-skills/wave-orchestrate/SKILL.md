---
name: wave-orchestrate
description: >-
  Orchestrate multi-surface builds in disjoint parallel worktrees and run the two-tier Manager-to-
  Orchestrator thread protocol. Use for 2+ parallel worktrees, parallel craft waves, or Manager/
  Orchestrator setups.
---

# Wave Orchestration & Manager Protocol

Use when coordinating parallel worktree slices or running a lean **Manager** thread over a
dedicated **Orchestrator** thread.

## Manager ↔ Orchestrator Protocol
- **Manager stays lean:** Offload execution, research, reviews, and subagent management to the
  Orchestrator. Manager only aligns with the user, dispatches clear goals, and tracks high-level
  status.
- **Mid-task blockers:** Orchestrator asks the user **directly in its own thread** using the
  harness question tool — never route mid-task questions through the Manager.
- **Compact completion relays:** Only when all assigned work is verified and Orchestrator is idle,
  send the Manager **one ≤15-line phone-scannable summary** via `t3_thread_send` (`mode: "auto"`).
  Put detailed logs in a scratch file and link it — never dump multi-KB reports into Manager.
- **Restart recovery:** If a delegated run stalls silently after a server restart, inspect child
  state directly instead of waiting blindly.

## 5-Phase Parallel Craft Wave
1. **Phase 0 — Doc & Ref Reset:** Resolve doc drift (`AGENTS.md`, `DESIGN.md`) and fetch all
   full-res references *before* spawning builders. For complex multi-slice architecture, run 1
   **Code Reviewer** (`AGENTS.md` role, `high`) Stage 0 pre-flight check before coding.
2. **Phase 1 — Disjoint Parallel Worktrees:** Spawn **Implementer** (`AGENTS.md` role) builders in
   isolated worktrees with explicit **`OWNED`** vs **`DO NOT TOUCH`** path globs, shared contracts,
   and done criteria. Stay in orchestrator mode — do not code features/UI/shaders inline. Give
   clear intent and invariants without over-constraining internal plumbing.
3. **Phase 2 — Seam Integration & Focused PRs:** Integrate related slices on clean branches,
   explicitly audit cross-slice seams and duplication, and split unrelated surfaces into focused
   PRs instead of 200-file mega-PRs.
4. **Phase 3 — Bounded Dual Review + Clauderail:** Run `sol-loop` (max 2–3 rounds, stop on `0`
   blockers/`should`, mechanical `clauderail-check.sh` + diff audit, plus fresh **UI Reviewer**
   when UI changed). Before first production launch of concurrency, telephony, billing, or infra
   systems, run 1 read-only adversarial prod-config & failure-mode audit.
5. **Phase 4 — Proof & Post-Merge Worktree Sweep:** Present inline DPR-2 screenshots for UI work.
   After squash-merging into the default branch, remove completed delegated slice worktrees you
   created (`git worktree remove --force`), delete merged local slice branches (`git branch -D`),
   and run `git worktree prune` (squash merges bypass automatic `worktreeOnMerge` cleanup).
