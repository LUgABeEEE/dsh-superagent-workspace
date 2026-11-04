#!/usr/bin/env bash
# Apply the workspace-subagent-filter patch to a DSH profile.
set -euo pipefail

PROFILE="${1:-${DSH_PROFILE_DIR:-}}"
if [ -z "$PROFILE" ]; then
  echo "usage: $0 <dsh-profile-dir>   (e.g. ~/.dsh/profiles/web)" >&2
  exit 2
fi
PKG="$PROFILE/node_modules/@deepseek-ai/dsh-client-ui-workspace"
TARGET="$PKG/lib/client.js"
PATCH="$(cd "$(dirname "$0")/.." && pwd)/patches/20261104-workspace-subagent-filter/patch.diff"

[ -f "$TARGET" ] || { echo "not found: $TARGET" >&2; exit 1; }
[ -f "$PATCH" ] || { echo "not found: $PATCH" >&2; exit 1; }
if grep -q "subagentFilter" "$TARGET"; then
  echo "already patched: $TARGET"
  exit 0
fi

BACKUP="$TARGET.bak-$(date +%Y%m%d-%H%M%S)"
cp -a "$TARGET" "$BACKUP"
patch -p1 -d "$PKG" < "$PATCH"
grep -q "subagentFilter" "$TARGET" || { echo "patch applied but marker missing" >&2; exit 1; }
echo "applied: $TARGET"
echo "backup:  $BACKUP"
echo "refresh the page (Ctrl+Shift+R); if the menu does not change, restart dsh-web."
