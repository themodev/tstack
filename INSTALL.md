# Install (for agents)

This is Amine's personal setup. If your user is not Amine, ask before splicing `config/AGENTS.md`
and install only the skills they want (`./install.sh --skills-only`).

## Steps

1. **Clone or update `~/.tstack`** (never clone inside a project workspace):
   ```bash
   if [ -d "$HOME/.tstack/.git" ]; then
     git -C "$HOME/.tstack" pull --ff-only
   else
     git clone https://github.com/themodev/tstack.git "$HOME/.tstack"
   fi
   ```

2. **Run the idempotent installer** (Global mode by default so every repo and git worktree inherits
   rules and skills automatically without dirtying git):
   ```bash
   "$HOME/.tstack/install.sh"
   ```
   - Splices `config/AGENTS.md` between `<!-- amine-agents:start/end -->` into `~/.agents/AGENTS.md`
     (preserving any private machine notes written *below* `<!-- amine-agents:end -->`).
   - Backs up any pre-existing regular files at `~/.claude/CLAUDE.md` or
     `~/.gemini/config/AGENTS.md` (`*.bak.<timestamp>`) before symlinking them to
     `~/.agents/AGENTS.md`.
   - Symlinks all skills (`skills/*` and `personal-skills/*`) into `~/.agents/skills/`,
     `~/.claude/skills/`, and `~/.gemini/config/skills/`, and symlinks `config/rules/ui.md` into
     `~/.claude/rules/ui.md`.
   - Pass `--project <dir>` only when explicitly asked to install skills into a specific private
     repo (skills only by default; add `--with-agents` only if explicitly requested).

3. **Wire Executor MCP if missing:**
   - **In T3 Code:** If `executor` is not configured, call `t3_mcp_server_update` to register
     `https://mcp.executor.sh/mcp` (never edit `settings.json` directly), then prompt the user to
     sign in if OAuth is needed.
   - **Outside T3 Code (Claude Code CLI):** Run
     `claude mcp add --transport http executor https://mcp.executor.sh/mcp` if missing.

4. **Verify & report:**
   ```bash
   "$HOME/.tstack/install.sh" --check
   ```
   Check and report in a short, phone-scannable receipt:
   - Installed commit SHA, skill count, symlink & script `+x` status
   - Git readiness (`user.name`, `user.email`, `gh auth status`, and SSH-without-keys remote warning
     if inside a repo)
   - Any **stale repo-level copies** of `AGENTS.md` (with `amine-agents` markers) or duplicate
     `tstack` skill folders in the current project that would shadow the global install — list them
     and ask before removing.
   - Remind the user to start a fresh thread (or run `/skills reload`) so everything loads cleanly.
