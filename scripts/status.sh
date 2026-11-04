#!/usr/bin/env bash
# Report whether the patch is present in a DSH profile.
set -euo pipefail

PROFILE="${1:-${DSH_PROFILE_DIR:-}}"
if [ -z "$PROFILE" ]; then
  echo "usage: $0 <dsh-profile-dir>" >&2
  exit 2
fi
TARGET="$PROFILE/node_modules/@deepseek-ai/dsh-client-ui-workspace/lib/client.js"
[ -f "$TARGET" ] || { echo "not found: $TARGET" >&2; exit 1; }
if grep -q "subagentFilter" "$TARGET"; then
  echo "patched: $TARGET"
else
  echo "not patched: $TARGET"
fi
