# Agent Bootstrap (`themodev/tstack`)

Execute in order. Do not clone inside a project workspace.

## 1. Sync repo
```bash
if [ -d "$HOME/.tstack/.git" ]; then
  git -C "$HOME/.tstack" pull --ff-only
else
  git clone https://github.com/themodev/tstack.git "$HOME/.tstack"
fi
```

## 2. Install globally
```bash
"$HOME/.tstack/install.sh"
```
Splices `config/AGENTS.md` into `~/.agents/AGENTS.md` (preserving private notes below `<!-- amine-agents:end -->`), backs up regular files before symlinking `~/.claude/CLAUDE.md` and `~/.gemini/config/AGENTS.md`, links `skills/*` into `~/.agents/skills`, `~/.claude/skills`, and `~/.gemini/config/skills`, and links `config/rules/ui.md` into `~/.claude/rules/ui.md`.
Use `--project <dir>` (skills only; add `--with-agents` only if asked) only when explicitly asked to install into a repo.

## 3. Wire `executor` MCP (if missing)
- **T3 Code:** call `t3_mcp_server_update` for `executor` → `https://mcp.executor.sh/mcp` (never edit `settings.json`); prompt user for OAuth if required.
- **Claude Code CLI:** `claude mcp add --transport http executor https://mcp.executor.sh/mcp`.

## 4. Verify & report
```bash
"$HOME/.tstack/install.sh" --check
```
Reply with a short receipt: commit SHA, skill count, broken links (`0`), git/`gh` readiness, and any shadow repo `AGENTS.md`/skill copies (ask before removing). Tell user to start a fresh thread or reload skills.
