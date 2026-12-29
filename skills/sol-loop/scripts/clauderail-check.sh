#!/usr/bin/env bash
set -euo pipefail

# Deterministic Clauderail pre-check: flags edits to protected paths, deleted package.json scripts,
# and newly added skipped tests.
# Usage: clauderail-check.sh [base-ref]

BASE="${1:-HEAD}"
CHANGED="$(git diff --name-only "$BASE" 2>/dev/null || true)"
UNTRACKED="$(git ls-files --others --exclude-standard 2>/dev/null || true)"
ALL_FILES="$(printf '%s\n%s\n' "$CHANGED" "$UNTRACKED" | sed '/^$/d' | sort -u)"

echo "=== clauderail-check (base: $BASE) ==="
if [ -z "$ALL_FILES" ]; then
  echo "CHANGED_FILES: 0"
  echo "PROTECTED_HITS: none"
  echo "PACKAGE_SCRIPT_DELETIONS: none"
  echo "SKIPPED_TEST_ADDITIONS: none"
  exit 0
fi

echo "CHANGED_FILES: $(printf '%s\n' "$ALL_FILES" | wc -l | tr -d ' ')"

# 1. Flag protected config, agent rules, CI workflows, and deploy script files
PROTECTED="$(printf '%s\n' "$ALL_FILES" | grep -E '(^|/)(\.agents/|\.claude/|AGENTS\.md$|CLAUDE\.md$|\.github/workflows/|wrangler\.|cloudflare\.config\.|package\.json$)' || true)"
if [ -n "$PROTECTED" ]; then
  echo "PROTECTED_HITS:"
  printf '%s\n' "$PROTECTED" | sed 's/^/  - /'
else
  echo "PROTECTED_HITS: none"
fi

# 2. Detect deleted scripts in package.json via JSON comparison (works on minified or formatted JSON)
PKG_DELS="$(python3 - "$BASE" <<'PY' 2>/dev/null || true
import json, pathlib, subprocess, sys
base = sys.argv[1]
pkg = pathlib.Path("package.json")
if not pkg.exists():
    sys.exit(0)
try:
    old = json.loads(subprocess.check_output(["git", "show", f"{base}:package.json"], stderr=subprocess.DEVNULL))
    new = json.loads(pkg.read_text(encoding="utf-8"))
except Exception:
    sys.exit(0)
old_scripts = old.get("scripts") or {}
new_scripts = new.get("scripts") or {}
removed = sorted(k for k in old_scripts if k not in new_scripts)
for k in removed:
    print(f"- {k}: {old_scripts[k]}")
PY
)"
if [ -n "$PKG_DELS" ]; then
  echo "PACKAGE_SCRIPT_DELETIONS:"
  printf '%s\n' "$PKG_DELS" | sed 's/^/  /'
else
  echo "PACKAGE_SCRIPT_DELETIONS: none"
fi

# 3. Flag newly introduced skipped/disabled tests in added diff lines
SKIP_ADDS="$(git diff -U0 "$BASE" 2>/dev/null | grep -E '^\+[^+]' | grep -nE '\b(it|test|describe)\.(skip|todo)\s*\(|@pytest\.mark\.skip|t\.Skip\(' || true)"
if [ -n "$SKIP_ADDS" ]; then
  echo "SKIPPED_TEST_ADDITIONS:"
  printf '%s\n' "$SKIP_ADDS" | head -n 20 | sed 's/^/  /'
else
  echo "SKIPPED_TEST_ADDITIONS: none"
fi
