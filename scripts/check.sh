#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

fail=0
err() { echo "FAIL: $*" >&2; fail=1; }
ok()  { echo "OK:   $*"; }

# 1. config/AGENTS.md size & marker budget
agents="config/AGENTS.md"
lines="$(wc -l < "$agents")"
bytes="$(wc -c < "$agents")"
if [ "$lines" -gt 55 ] || [ "$bytes" -gt 4200 ]; then
  err "$agents exceeds budget: ${lines} lines / ${bytes} bytes (max 55 lines / 4200 bytes)"
else
  ok "$agents within budget (${lines} lines / ${bytes} bytes)"
fi
grep -q "<!-- amine-agents:start -->" "$agents" && grep -q "<!-- amine-agents:end -->" "$agents" \
  || err "$agents missing amine-agents markers"

# 2. Shell script syntax & executable bits
for shf in install.sh scripts/*.sh skills/*/scripts/*.sh personal-skills/*/scripts/*.sh; do
  [ -e "$shf" ] || continue
  bash -n "$shf" || err "bash syntax error in $shf"
  [ -x "$shf" ] || err "not executable: $shf"
done
[ -x "skills/babysit-pr/scripts/pr-wait" ] || err "skills/babysit-pr/scripts/pr-wait is not executable"
ok "shell syntax & executable scripts verified"

# 3. Validate YAML frontmatter on all skills
python3 - <<'PY' || fail=1
import pathlib, re, sys

skills = sorted(list(pathlib.Path("skills").glob("*/SKILL.md")) + list(pathlib.Path("personal-skills").glob("*/SKILL.md")))
if len(skills) < 16:
    print(f"FAIL: expected >= 16 skills, found {len(skills)}", file=sys.stderr)
    sys.exit(1)

bad = 0
for p in skills:
    txt = p.read_text(encoding="utf-8")
    m = re.match(r"^---\n(.*?)\n---\n", txt, re.S)
    if not m:
        print(f"FAIL: missing YAML frontmatter in {p}", file=sys.stderr)
        bad += 1
        continue
    fm = m.group(1)
    if not re.search(r"^name:\s*\S+", fm, re.M) or not re.search(r"^description:\s*\S+", fm, re.M):
        print(f"FAIL: missing name or description in {p}", file=sys.stderr)
        bad += 1
if bad:
    sys.exit(1)
print(f"OK:   valid frontmatter across {len(skills)} skills")
PY

# 4. Positive OpenAI / GPT / Codex / Sol model routing guard (ignores explicit prohibitions & sol-loop id)
python3 - <<'PY' || fail=1
import pathlib, re, sys

# Catch concrete OpenAI/GPT/Codex/Sol model IDs or positive routing asks outside untouched upstream docs
pattern = re.compile(r"\b(gpt-[0-9a-z.-]+|o[134]-?(mini|pro|preview)?|codex-mini|use openai'?s|gpt sol)\b", re.I)
allow = re.compile(r"(never use|never write|never claim|no openai|ban|prohibit|instead of|replace|override|not sol|never sol|@codex)", re.I)

targets = list(pathlib.Path("config").rglob("*.md")) + list(pathlib.Path("personal-skills").rglob("*.md"))
# Check patched tstack skills + vendored deslop-ui (skip original upstream body below override block only if marked)
for name in ["council", "full-send", "full-stop", "leaving-pr-comments", "sol-loop", "deslop-ui"]:
    targets.extend(pathlib.Path("skills", name).rglob("*.md"))

hits = []
for p in sorted(set(targets)):
    for lineno, line in enumerate(p.read_text(encoding="utf-8").splitlines(), 1):
        if pattern.search(line) and not allow.search(line):
            hits.append(f"{p}:{lineno}: {line.strip()}")

if hits:
    print("FAIL: positive OpenAI/GPT/Codex/Sol reference found:", file=sys.stderr)
    for h in hits:
        print("  " + h, file=sys.stderr)
    sys.exit(1)
print("OK:   no positive OpenAI/GPT/Codex/Sol routing references")
PY

# 5. Public repo hygiene: no hardcoded /home/<user> paths or token patterns
python3 - <<'PY' || fail=1
import pathlib, re, sys

secret_pat = re.compile(
    r"(/home/[a-zA-Z0-9_-]+/|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|sk-[A-Za-z0-9]{20,}|AIza[0-9A-Za-z_-]{20,}|xox[baprs]-[A-Za-z0-9-]{10,})"
)
hits = []
for p in sorted(pathlib.Path(".").rglob("*")):
    if not p.is_file() or ".git" in p.parts:
        continue
    if p.as_posix() == "scripts/check.sh":
        continue
    try:
        txt = p.read_text(encoding="utf-8")
    except UnicodeDecodeError:
        continue
    for lineno, line in enumerate(txt.splitlines(), 1):
        if secret_pat.search(line):
            hits.append(f"{p}:{lineno}: {line.strip()[:120]}")

if hits:
    print("FAIL: leaked path or secret pattern detected:", file=sys.stderr)
    for h in hits:
        print("  " + h, file=sys.stderr)
    sys.exit(1)
print("OK:   public hygiene & secret pattern scan clean")
PY

exit "$fail"
