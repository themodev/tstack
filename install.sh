#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="global"
PROJECT_DIR=""
WITH_AGENTS=0
CHECK_ONLY=0

while [ $# -gt 0 ]; do
  case "$1" in
    --global) MODE="global"; shift ;;
    --project)
      [ $# -ge 2 ] || { echo "install.sh: --project requires <dir>" >&2; exit 2; }
      MODE="project"
      PROJECT_DIR="$(cd "$2" && pwd)"
      shift 2
      ;;
    --with-agents) WITH_AGENTS=1; shift ;;
    --check) CHECK_ONLY=1; shift ;;
    -h|--help)
      echo "Usage: install.sh [--global] [--project <dir> [--with-agents]] [--check]"
      exit 0
      ;;
    *) echo "install.sh: unknown flag: $1" >&2; exit 2 ;;
  esac
done

splice_agents_block() {
  local src="$1" target="$2"
  python3 - "$src" "$target" <<'PY'
import pathlib, shutil, sys, time

src_text = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
target = pathlib.Path(sys.argv[2])
start, end = "<!-- amine-agents:start -->", "<!-- amine-agents:end -->"
if start not in src_text or end not in src_text:
    sys.exit(f"Missing amine-agents markers in {sys.argv[1]}")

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
            backup = target.with_name(f"{target.name}.bak.{time.strftime('%Y%m%d%H%M%S')}")
            shutil.copy2(target, backup)
            target.write_text(updated, encoding="utf-8")
            print(f"Updated {target} (backup: {backup})")
        else:
            print(f"Up to date: {target}")
    else:
        backup = target.with_name(f"{target.name}.bak.{time.strftime('%Y%m%d%H%M%S')}")
        shutil.copy2(target, backup)
        target.write_text(block + "\n\n" + existing.lstrip("\n"), encoding="utf-8")
        print(f"Prepended block to {target} (backup: {backup})")
PY
}

safe_symlink() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ]; then
    [ "$(readlink "$dst")" = "$src" ] && return 0
    rm -f "$dst"
  elif [ -e "$dst" ]; then
    local backup="${dst}.bak.$(date +%Y%m%d%H%M%S)"
    mv "$dst" "$backup"
    echo "Backup: $dst -> $backup"
  fi
  ln -s "$src" "$dst"
}

check_setup() {
  local rc=0 sha
  sha="$(git -C "$SCRIPT_DIR" rev-parse --short HEAD 2>/dev/null || echo "untracked")"
  echo "=== themodev/tstack (@ $sha) ==="

  local agents_file="$HOME/.agents/AGENTS.md"
  if [ -f "$agents_file" ] && grep -q "<!-- amine-agents:start -->" "$agents_file" && grep -q "<!-- amine-agents:end -->" "$agents_file"; then
    echo "OK   AGENTS.md: $agents_file ($(wc -l < "$agents_file") lines)"
  else
    echo "WARN AGENTS.md missing/unmarked: $agents_file"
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
  for src_dir in "$SCRIPT_DIR/skills"/*; do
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
  echo "OK   skills: $skill_count (broken: $broken)"

  for script in "$HOME/.agents/skills/babysit-pr/scripts/pr-wait" "$HOME/.agents/skills/sol-loop/scripts/clauderail-check.sh"; do
    if [ -x "$script" ]; then
      echo "OK   +x: $script"
    else
      echo "FAIL not +x: $script"
      rc=1
    fi
  done

  echo "--- Prereqs ---"
  echo "git: $(git --version 2>/dev/null || echo missing) | user=$(git config user.name 2>/dev/null || echo UNSET) <$(git config user.email 2>/dev/null || echo UNSET)>"
  echo "python3: $(python3 --version 2>/dev/null || echo missing)"
  if command -v gh >/dev/null 2>&1; then
    gh auth status >/dev/null 2>&1 && echo "gh: authenticated" || echo "WARN gh: not logged in"
  else
    echo "WARN gh: missing"
  fi
  if [ -f "$HOME/.t3/userdata/settings.json" ]; then
    grep -q "mcp.executor.sh" "$HOME/.t3/userdata/settings.json" && echo "OK   T3 executor MCP configured" || echo "WARN T3 executor MCP missing in settings.json"
  fi

  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    local top
    top="$(git rev-parse --show-toplevel)"
    if [ "$top" != "$SCRIPT_DIR" ]; then
      echo "--- Repo preflight ($top) ---"
      if [ -f "$top/AGENTS.md" ] && grep -q "<!-- amine-agents:start -->" "$top/AGENTS.md"; then
        echo "WARN shadow AGENTS.md block in $top/AGENTS.md"
      fi
      local dupes=()
      for src_dir in "$SCRIPT_DIR/skills"/*; do
        [ -d "$src_dir" ] || continue
        local sname
        sname="$(basename "$src_dir")"
        if [ -d "$top/.agents/skills/$sname" ] || [ -d "$top/.claude/skills/$sname" ]; then
          dupes+=("$sname")
        fi
      done
      [ "${#dupes[@]}" -gt 0 ] && echo "WARN shadow skills (${#dupes[@]}): ${dupes[*]}"
      local origin_url
      origin_url="$(git -C "$top" remote get-url origin 2>/dev/null || true)"
      if [[ "$origin_url" == git@github.com:* ]] && ! ls "$HOME/.ssh/"*.pub >/dev/null 2>&1; then
        echo "WARN SSH origin ($origin_url) with no ~/.ssh/*.pub keys"
      fi
    fi
  fi
  return "$rc"
}

if [ "$CHECK_ONLY" = 1 ]; then
  check_setup
  exit $?
fi

find "$SCRIPT_DIR/skills" -type f -path "*/scripts/*" -exec chmod +x {} + 2>/dev/null || true

if [ "$MODE" = "global" ]; then
  splice_agents_block "$SCRIPT_DIR/config/AGENTS.md" "$HOME/.agents/AGENTS.md"
  safe_symlink "$HOME/.agents/AGENTS.md" "$HOME/.claude/CLAUDE.md"
  safe_symlink "$HOME/.agents/AGENTS.md" "$HOME/.gemini/config/AGENTS.md"

  mkdir -p "$HOME/.agents/skills" "$HOME/.claude/skills" "$HOME/.gemini/config/skills" "$HOME/.claude/rules"
  for src_dir in "$SCRIPT_DIR/skills"/*; do
    [ -d "$src_dir" ] || continue
    name="$(basename "$src_dir")"
    safe_symlink "$src_dir" "$HOME/.agents/skills/$name"
    safe_symlink "$HOME/.agents/skills/$name" "$HOME/.claude/skills/$name"
    safe_symlink "$HOME/.agents/skills/$name" "$HOME/.gemini/config/skills/$name"
  done
  safe_symlink "$SCRIPT_DIR/config/rules/ui.md" "$HOME/.claude/rules/ui.md"
  echo "Global install complete ($SCRIPT_DIR)"
else
  mkdir -p "$PROJECT_DIR/.agents/skills" "$PROJECT_DIR/.claude/skills" "$PROJECT_DIR/.claude/rules"
  for src_dir in "$SCRIPT_DIR/skills"/*; do
    [ -d "$src_dir" ] || continue
    name="$(basename "$src_dir")"
    rm -rf "$PROJECT_DIR/.agents/skills/$name" "$PROJECT_DIR/.claude/skills/$name"
    cp -R "$src_dir" "$PROJECT_DIR/.agents/skills/$name"
    [ -d "$PROJECT_DIR/.agents/skills/$name/scripts" ] && chmod +x "$PROJECT_DIR/.agents/skills/$name/scripts"/* 2>/dev/null || true
    ln -s "../../.agents/skills/$name" "$PROJECT_DIR/.claude/skills/$name"
  done
  cp "$SCRIPT_DIR/config/rules/ui.md" "$PROJECT_DIR/.claude/rules/ui.md"
  if [ "$WITH_AGENTS" = 1 ]; then
    splice_agents_block "$SCRIPT_DIR/config/AGENTS.md" "$PROJECT_DIR/AGENTS.md"
    [ ! -e "$PROJECT_DIR/CLAUDE.md" ] && printf '@AGENTS.md\n' > "$PROJECT_DIR/CLAUDE.md"
  fi
  echo "Project install complete ($PROJECT_DIR, WITH_AGENTS=$WITH_AGENTS)"
fi
