> **Agent?** Read and follow [`INSTALL.md`](INSTALL.md).

# themodev/tstack

Amine's personal agent setup for [T3 Code](https://github.com/pingdotgg/t3code), Antigravity, and
Claude Code — built on [`t3dotgg/tstack`](https://github.com/t3dotgg/tstack),
[`gwevans/skills`](https://github.com/gwevans/skills/tree/main/skills/deslop-ui), and Poteto's
lean-root / progressive-disclosure workflow.

## Quick start (paste to any agent)

```text
Set up this machine from https://github.com/themodev/tstack
```

Or run manually:

```bash
git clone https://github.com/themodev/tstack.git ~/.tstack
~/.tstack/install.sh
~/.tstack/install.sh --check
```

## What's inside

- **`config/AGENTS.md`** — ultra-lean (~49 lines / <4 KB) global defaults: Claude + Gemini model
  roster, discovery-first Executor MCP pointer, hard safety boundaries, and deterministic ambient
  skill triggers.
- **`config/rules/ui.md`** — path-scoped UI rule (`*.tsx`, `*.jsx`, `*.css`, `*.html`, `*.svelte`,
  `*.vue`) ensuring `deslop-ui` always fires on UI edits.
- **`skills/` (11 skills):**
  - 5 untouched upstream `t3dotgg/tstack` skills: `babysit-pr`, `catch-up`, `file-pr`, `modernize`,
    `takeover`
  - 5 role-referenced `tstack` skills (no OpenAI/Sol, single roster in `AGENTS.md`, bounded loops,
    mechanical Clauderail script): `sol-loop`, `council`, `leaving-pr-comments`, `full-send`,
    `full-stop`
  - Vendored MIT `deslop-ui` (pinned SHA in [`UPSTREAM.lock`](UPSTREAM.lock))
- **`personal-skills/` (5 skills):** `ui-craft`, `wave-orchestrate`, `boat-sandbox`, `reflect`,
  `mcp-authoring`
- **`scripts/check.sh` & `.github/workflows/guardrails.yml`** — CI checks enforcing the `AGENTS.md`
  line/byte cap, banned-model lint, frontmatter validity, executable scripts, and secret scanning.

## Credits & license

MIT — see [`LICENSE`](LICENSE) and [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
