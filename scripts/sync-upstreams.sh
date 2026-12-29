#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../UPSTREAM.lock
source "$REPO_ROOT/UPSTREAM.lock"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "=== Checking t3dotgg/tstack (pinned: $TSTACK_SHA) ==="
git clone --quiet --depth 20 "$TSTACK_REPO" "$tmp/tstack"
latest_tstack="$(git -C "$tmp/tstack" rev-parse HEAD)"
echo "Latest upstream HEAD: $latest_tstack"
if [ "$latest_tstack" != "$TSTACK_SHA" ]; then
  git -C "$tmp/tstack" log --oneline "${TSTACK_SHA}..HEAD" 2>/dev/null || git -C "$tmp/tstack" log --oneline -n 10
fi
echo "--- Diff on untouched skills ($TSTACK_UNTOUCHED) vs latest ---"
for s in $TSTACK_UNTOUCHED; do
  diff -ru "$REPO_ROOT/skills/$s" "$tmp/tstack/skills/$s" || true
done

echo ""
echo "=== Checking gwevans/skills deslop-ui (pinned: $DESLOP_SHA) ==="
git clone --quiet --depth 20 --filter=blob:none --sparse "$DESLOP_REPO" "$tmp/gwevans"
git -C "$tmp/gwevans" sparse-checkout set "$DESLOP_PATH"
latest_deslop="$(git -C "$tmp/gwevans" rev-parse HEAD)"
echo "Latest upstream HEAD: $latest_deslop"
diff -ru "$REPO_ROOT/skills/deslop-ui" "$tmp/gwevans/$DESLOP_PATH" || true
