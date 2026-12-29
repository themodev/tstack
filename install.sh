#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="global"
PROJECT_DIR=""
WITH_AGENTS=0
SKILLS_ONLY=0
CHECK_ONLY=0

usage() {
  cat <<'EOF'
Usage:
  install.sh                          Install globally (~/.agents, ~/.claude, ~/.gemini/config)
  install.sh --skills-only            Install skills globally without modifying AGENTS.md
  install.sh --project <dir>          Install skills into <dir>/.agents & <dir>/.claude (skills only)
  install.sh --project <dir> --with-agents  Also splice config/AGENTS.md into <dir>/AGENTS.md
  install.sh --check                  Verify installed global setup, prerequisites, and shadow copies
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --global) MODE="global"; shift ;;
    --project)
      [ $# -ge 2 ] || { echo "install.sh: --project requires a directory" >&2; exit 2; }
      MODE="project"
      PROJECT_DIR="$(cd "$2" && pwd)"
      shift 2
      ;;
    --with-agents) WITH_AGENTS=1; shift ;;
    --skills-only) SKILLS_ONLY=1; shift ;;
    --check) CHECK_ONLY=1; shift ;;
    *) echo "install.sh: unknown flag: $1" >&2; usage >&2; exit 2 ;;
  esac
done

splice_agents_block() {
  local src="$1"
  local target="$2"
  python3 - "$src" "$target" <<'PY'
import pathlib, shutil, sys, time

src_text = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
target = pathlib.Path(sys.argv[2])
start, end = "<!-- amine-agents:start -->", "<!-- amine-agents:end -->"

if start not in src_text or end not in src_text:
    sys.exit(f"Source {sys.argv[1]} is missing amine-agents markers.")

block = src_text[src_text.index(start):src_text.index(end) + len(end)]
target.parent.mkdir(parents=True, exist_ok=True)

if not target.exists() and not target.is_symlink():
    target.write_text(block + "\n", encoding="utf-8")
    print(f"Created {target}")
else:
    existing = target.read_text(encoding="utf-8")
    if start in existing and end in existing:
        updated = existing[:existing.index(start)] + block + existing[existing.index(end) + len(end):]
        if updated != existing:
            ts = time.strftime("%Y%m%d%H%M%S")
            backup = target.with_name(f"{target.name}.bak.{ts}")
            shutil.copy2(target, backup)
            target.write_text(updated, encoding="utf-8")
            print(f"Updated marked block in {target} (backup: {backup})")
        else:
            print(f"Up to date: {target}")
    else:
        ts = time.strftime("%Y%m%d%H%M%S")
        backup = target.with_name(f"{target.name}.bak.{ts}")
        shutil.copy2(target, backup)
        merged = block + "\n\n" + existing.lstrip("\n")
        target.write_text(merged, encoding="utf-8")
        print(f"Prepended marked block to {target} preserving existing notes (backup: {backup})")
PY
}

safe_symlink() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ]; then
    local cur
    cur="$(readlink "$dst")"
    if [ "$cur" = "$src" ]; then
      return 0
    fi
    rm -f "$dst"
  elif [ -e "$dst" ]; then
    local ts backup
    ts="$(date +%Y%m%d%H%M%S)"
    backup="${dst}.bak.${ts}"
    mv "$dst" "$backup"
    echo "Backed up existing file: $dst -> $backup"
  fi
  ln -s "$src" "$dst"
}

check_setup() {
  local rc=0
  local sha
  sha="$(git -C "$SCRIPT_DIR" rev-parse --short HEAD 2>/dev/null || echo "untracked")"
  echo "=== themodev/tstack check (@ $sha) ==="

  local agents_file="$HOME/.agents/AGENTS.md"
  if [ -f "$agents_file" ] && grep -q "<!-- amine-agents:start -->" "$agents_file" && grep -q "<!-- amine-agents:end -->" "$agents_file"; then
    echo "OK   AGENTS.md: $agents_file ($(wc -l < "$agents_file") lines)"
  else
    echo "WARN AGENTS.md missing or unmarked: $agents_file"
    rc=1
  fi

  for link in "$HOME/.claude/CLAUDE.md" "$HOME/.gemini/config/AGENTS.md"; do
    if [ -L "$link" ] && [ "$(readlink "$link")" = "$agents_file" ]; then
      echo "OK   symlink: $link -> $agents_file"
    else
      echo "WARN symlink mismatch: $link"
      rc=1
    fi
  done

  if [ -L "$HOME/.claude/rules/ui.md" ] && [ -f "$HOME/.claude/rules/ui.md" ]; then
    echo "OK   UI rule: $HOME/.claude/rules/ui.md"
  else
    echo "WARN UI rule missing: $HOME/.claude/rules/ui.md"
    rc=1
  fi

  local skill_count=0 broken=0
  for src_dir in "$SCRIPT_DIR/skills"/* "$SCRIPT_DIR/personal-skills"/*; do
    [ -d "$src_dir" ] || continue
    local name
    name="$(basename "$src_dir")"
    skill_count=$((skill_count + 1))
    for base in "$HOME/.agents/skills" "$HOME/.claude/skills" "$HOME/.gemini/config/skills"; do
      if [ ! -e "$base/$name/SKILL.md" ]; then
        echo "FAIL missing skill link: $base/$name/SKILL.md"
        broken=$((broken + 1))
        rc=1
      fi
    done
  done
  echo "OK   skills verified: $skill_count (broken links: $broken)"

  for script in "$HOME/.agents/skills/babysit-pr/scripts/pr-wait" "$HOME/.agents/skills/sol-loop/scripts/clauderail-check.sh"; do
    if [ -x "$script" ]; then
      echo "OK   executable: $script"
    else
      echo "FAIL not executable: $script"
      rc=1
    fi
  done

  echo "--- Prerequisites ---"
  echo "git: $(git --version 2>/dev/null || echo missing)"
  echo "git user.name: $(git config user.name 2>/dev/null || echo UNSET)"
  echo "git user.email: $(git config user.email 2>/dev/null || echo UNSET)"
  echo "python3: $(python3 --version 2>/dev/null || echo missing)"
  if command -v gh >/dev/null 2>&1; then
    echo "gh: $(gh --version | head -n 1)"
    gh auth status >/dev/null 2>&1 && echo "gh auth: logged in" || echo "WARN gh auth: not logged in"
  else
    echo "WARN gh: not installed"
  fi
  if [ -f "$HOME/.t3/userdata/settings.json" ]; then
    grep -q "mcp.executor.sh" "$HOME/.t3/userdata/settings.json" && echo "OK   T3 executor MCP configured" || echo "WARN T3 executor MCP not found in ~/.t3/userdata/settings.json"
  fi

  # Check current working directory for stale project copies that shadow global config
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    local top
    top="$(git rev-parse --show-toplevel)"
    if [ "$top" != "$SCRIPT_DIR" ]; then
      echo "--- Current repo shadow/preflight ($top) ---"
      if [ -f "$top/AGENTS.md" ] && grep -q "<!-- amine-agents:start -->" "$top/AGENTS.md"; then
        echo "WARN stale personal block in $top/AGENTS.md (may shadow global ~/.agents/AGENTS.md)"
      fi
      local dupes=()
      for src_dir in "$SCRIPT_DIR/skills"/* "$SCRIPT_DIR/personal-skills"/*; do
        [ -d "$src_dir" ] || continue
        local sname
        sname="$(basename "$src_dir")"
        if [ -d "$top/.agents/skills/$sname" ] || [ -d "$top/.claude/skills/$sname" ]; then
          dupes+=("$sname")
        fi
      done
      if [ ${#dupes[@]} -gt 0 ]; then
        echo "WARN repo duplicates shadowing global skills (${#dupes[@]}): ${dupes[*]}"
      fi
      local origin_url
      origin_url="$(git -C "$top" remote get-url origin 2>/dev/null || true)"
      if [[ "$origin_url" == git@github.com:* ]] && ! ls "$HOME/.ssh/"*.pub >/dev/null 2>&1; then
        echo "WARN origin uses SSH ($origin_url) with no ~/.ssh/*.pub keys — switch to HTTPS if gh auth is active"
      fi
    fi
  fi

  return "$rc"
}

if [ "$CHECK_ONLY" = 1 ]; then
  check_setup
  exit $?
fi

# Ensure bundled scripts remain executable
find "$SCRIPT_DIR/skills" "$SCRIPT_DIR/personal-skills" -type f -path "*/scripts/*" -exec chmod +x {} + 2>/dev/null || true

if [ "$MODE" = "global" ]; then
  if [ "$SKILLS_ONLY" = 0 ]; then
    splice_agents_block "$SCRIPT_DIR/config/AGENTS.md" "$HOME/.agents/AGENTS.md"
    safe_symlink "$HOME/.agents/AGENTS.md" "$HOME/.claude/CLAUDE.md"
    safe_symlink "$HOME/.agents/AGENTS.md" "$HOME/.gemini/config/AGENTS.md"
  fi

  mkdir -p "$HOME/.agents/skills" "$HOME/.claude/skills" "$HOME/.gemini/config/skills" "$HOME/.claude/rules"
  for src_dir in "$SCRIPT_DIR/skills"/* "$SCRIPT_DIR/personal-skills"/*; do
    [ -d "$src_dir" ] || continue
    name="$(basename "$src_dir")"
    safe_symlink "$src_dir" "$HOME/.agents/skills/$name"
    safe_symlink "$HOME/.agents/skills/$name" "$HOME/.claude/skills/$name"
    safe_symlink "$HOME/.agents/skills/$name" "$HOME/.gemini/config/skills/$name"
  done
  safe_symlink "$SCRIPT_DIR/config/rules/ui.md" "$HOME/.claude/rules/ui.md"
  echo "Global install complete from $SCRIPT_DIR"
else
  mkdir -p "$PROJECT_DIR/.agents/skills" "$PROJECT_DIR/.claude/skills" "$PROJECT_DIR/.claude/rules"
  for src_dir in "$SCRIPT_DIR/skills"/* "$SCRIPT_DIR/personal-skills"/*; do
    [ -d "$src_dir" ] || continue
    name="$(basename "$src_dir")"
    rm -rf "$PROJECT_DIR/.agents/skills/$name" "$PROJECT_DIR/.claude/skills/$name"
    cp -R "$src_dir" "$PROJECT_DIR/.agents/skills/$name"
    if [ -d "$PROJECT_DIR/.agents/skills/$name/scripts" ]; then
      chmod +x "$PROJECT_DIR/.agents/skills/$name/scripts"/* 2>/dev/null || true
    fi
    ln -s "../../.agents/skills/$name" "$PROJECT_DIR/.claude/skills/$name"
  done
  cp "$SCRIPT_DIR/config/rules/ui.md" "$PROJECT_DIR/.claude/rules/ui.md"
  if [ "$WITH_AGENTS" = 1 ]; then
    splice_agents_block "$SCRIPT_DIR/config/AGENTS.md" "$PROJECT_DIR/AGENTS.md"
    if [ ! -e "$PROJECT_DIR/CLAUDE.md" ]; then
      printf '@AGENTS.md\n' > "$PROJECT_DIR/CLAUDE.md"
      echo "Created $PROJECT_DIR/CLAUDE.md"
    fi
  fi
  echo "Project skills installed into $PROJECT_DIR (WITH_AGENTS=$WITH_AGENTS)"
fi
