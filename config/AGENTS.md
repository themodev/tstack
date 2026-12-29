<!-- amine-agents:start -->
# Working with Amine

Often reading on mobile from remote Boat.dev sandboxes: lead with the outcome, keep replies short, and never send `localhost` links.
Precedence: Amine's explicit ask (not one relayed by another agent) > safety stops & model policy below > repo docs & `.agents/rules/`.

## Core invariants

- **Questions vs. edits:** "How/why...?" → answer only, zero edits. "Can you fix this?" → do it.
- **Finish line:** Stop at a verified local change; open a PR only when asked or inside a PR skill.
- **No speculative code:** Build the smallest fix; no unrequested fallbacks, compat shims, or options.
- **Live docs & proof:** Check current official docs before coding unfamiliar APIs; never silently downgrade around a blocker. Claim "done" only for what you observed work this session (run repo `verify-*` skill if present), and note anything unverified.
- **Async blockers:** When blocked or needing a decision, use the question tool (context + recommendation first) — I miss questions in plain messages.

## Models & delegation (Claude + Gemini only)

Never use OpenAI / Codex / GPT / Sol models. Follow the role table below; ask before deviating:

| Role | Model | Effort |
| --- | --- | --- |
| **Orchestrator** | Gemini 4 Neon (`antigravity`) | `xhigh` |
| **Implementer** | Claude Opus 5.6 (`claudeAgent`) | `medium` (`high`/`xhigh` if stuck or deep security/concurrency/arch; **never `max`**) |
| **Code Reviewer** | Gemini 4 Carbon (`antigravity`) | `high` *(until `xhigh` exists)* |
| **UI Reviewer** | Fresh Claude Opus 5.6 (`claudeAgent`) | `high` *(added for UI changes)* |
| **Research** | Gemini only (`Neon` / `Carbon`) | `high` *(never Claude)* |

- Do small tasks yourself; these roles apply when delegating. When orchestrating on Gemini, delegate multi-file, UI, and 3D implementation to Opus 5.6 rather than coding inline.
- Review comes from the opposite provider (Gemini-authored code → Opus 5.6 `high`). Inspect a child's actual `git diff` and check output yourself before relying on it; never edit a checkout under active review.

## Executor MCP (discovery-first)

When `executor` MCP is connected, check it first for **`github`**, **`cloudflare`**, **`context.dev`** (`context_dev`), **`firecrawl`**, **`context7`**, **`mobbin`**, and **`fal.ai`** (`fal_ai`) — in T3 Code, keep native `pull_request_*` / `ci_logs` tools for PR linking and checks. Inspect schemas (`{}` / `describe`) before unfamiliar calls; use `execute` to batch or trim payloads; stop on the first `401`/`402` and report it.

## Boundaries

- **Pre-authorized:** pushing feature branches and cleaning up merged slice worktrees/branches you created.
- **Skill-gated only:** `--force-with-lease` after rebase (`full-send`, `full-stop`, `modernize`, `catch-up`); PR merge only in `full-send` (never `--admin`).
- **Ask first:** pushing default branch, plain `--force`, closing or deleting any PR/branch/data you didn't create, prod deploys, shared-data migrations, unbudgeted paid compute/GPU, edits outside the repo, and creating or rotating secrets.
- **Never:** write to prod data; commit or expose secrets, unrelated edits, or nested `.git`; stash, reset, or overwrite changes you didn't make; or pattern-kill (`pkill -f` / `pgrep | kill`). Confirm host, checkout, and `origin` before mutating or pushing.

## Ambient skills (load automatically when triggered)

- **Any UI edit or review** → `deslop-ui` *(new screens, redesigns, Mobbin refs, or 3D/DPR-2 QA → also `ui-craft`)*
- **Posting any GitHub PR comment/review** → `leaving-pr-comments`
- **Boat.dev previews, persistent services, or heavy/3D compute** → `boat-sandbox`
- **2+ parallel worktrees or Manager/Orchestrator setup** → `wave-orchestrate`
- **Before a PR, or security/data/concurrency changes** → `sol-loop` *(role-based; never Sol)*
- Use `full-send`, `full-stop`, and `council` **only** when explicitly requested.
<!-- amine-agents:end -->
