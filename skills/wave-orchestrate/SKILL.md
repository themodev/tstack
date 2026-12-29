---
name: wave-orchestrate
description: >-
  Parallel disjoint-worktree build waves and two-tier Manager-to-Orchestrator thread protocol.
  Load for 2+ parallel worktrees, parallel craft waves, or Manager/Orchestrator setups.
---

# Wave Orchestration & Manager Protocol

## Manager ↔ Orchestrator
- **Manager stays lean:** Offload execution, research, reviews, and subagents to Orchestrator; Manager only aligns goals and tracks top-level status.
- **Blockers:** Orchestrator asks user directly in its own thread via the question tool — never route mid-task questions through Manager.
- **Completion relay:** Once all work is verified and Orchestrator is idle, send Manager **one ≤15-line summary** via `t3_thread_send` (`mode: "auto"`). Link scratch files for detailed logs; never paste multi-KB reports.
- **Stall recovery:** After a server restart, inspect child state directly rather than waiting blindly.

## 5-Phase Parallel Wave
1. **Phase 0 (Reset):** Resolve `AGENTS.md`/`DESIGN.md` drift and fetch full-res references before spawning builders. For complex multi-slice architecture, run 1 **Code Reviewer** (`AGENTS.md` role, `high`) pre-flight check.
2. **Phase 1 (Disjoint Worktrees):** Spawn **Implementer** (`AGENTS.md` role) builders in isolated worktrees with explicit `OWNED` vs `DO NOT TOUCH` globs, shared contracts, and done criteria. Do not code features/UI/shaders inline while orchestrating; specify intent/invariants, not internal plumbing.
3. **Phase 2 (Seam Integration):** Integrate related slices cleanly, audit cross-slice seams/duplication, and split unrelated surfaces into focused PRs.
4. **Phase 3 (Dual Review + Clauderail):** Run `sol-loop` (max 2–3 rounds, stop on `0` blockers/`should`, `clauderail-check.sh` + diff audit + fresh **UI Reviewer** when UI changed). Run 1 read-only adversarial prod-config/failure-mode audit before first prod launch of concurrency, telephony, billing, or infra.
5. **Phase 4 (Proof & Worktree Sweep):** Show inline DPR-2 screenshots for UI work. After squash-merging into default branch, clean up completed slice worktrees you created (`git worktree remove --force`), delete merged local slice branches (`git branch -D`), and run `git worktree prune`.
