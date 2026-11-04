#!/usr/bin/env bash
# Restore the newest backup of the workspace client bundle.
set -euo pipefail

PROFILE="${1:-${DSH_PROFILE_DIR:-}}"
if [ -z "$PROFILE" ]; then
  echo "usage: $0 <dsh-profile-dir>" >&2
  exit 2
fi
TARGET="$PROFILE/node_modules/@deepseek-ai/dsh-client-ui-workspace/lib/client.js"
LATEST="$(ls -1t "$TARGET".bak-* 2>/dev/null | head -1 || true)"
if [ -z "$LATEST" ]; then
  echo "no backup found for: $TARGET" >&2
  exit 1
fi
cp -a "$LATEST" "$TARGET"
echo "restored: $TARGET"
echo "from:     $LATEST"
echo "refresh the page (Ctrl+Shift+R)."
