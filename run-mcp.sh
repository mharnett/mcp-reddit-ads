#!/bin/bash
# Shared Keychain helper (drak-ops): resolves through the installed package
# location, not a vendored copy — see drak_ops.keychain.keychain_shell_helper_path().
# The first python3 on PATH may lack drak_ops: a project venv (VS Code's Python
# activation) puts its own first, and the helper path came back empty. Try each
# candidate until one imports drak_ops; DRAK_OPS_PYTHONS replaces the list (tests).
DRAK_OPS_PYTHONS="${DRAK_OPS_PYTHONS:-python3 /usr/local/bin/python3 /opt/homebrew/bin/python3}"
HELPER=""
for PY in $DRAK_OPS_PYTHONS; do
  HELPER="$("$PY" -c 'from drak_ops.keychain import keychain_shell_helper_path as p; print(p())' 2>/dev/null || true)"
  [ -n "$HELPER" ] && [ -r "$HELPER" ] && break
  HELPER=""
done
if [ -z "$HELPER" ]; then
  echo "[FATAL] drak_ops helper import failed (tried: $DRAK_OPS_PYTHONS)." >&2
  echo "  A project venv may be active: run 'deactivate' before starting Claude, then /mcp reconnect." >&2
  exit 1
fi
source "$HELPER"

# Pull credentials from Keychain
export REDDIT_CLIENT_ID=$(keychain_get "REDDIT_CLIENT_ID" "reddit-ads-mcp" 2>/dev/null)
export REDDIT_CLIENT_SECRET=$(keychain_get "REDDIT_CLIENT_SECRET" "reddit-ads-mcp" 2>/dev/null)
export REDDIT_REFRESH_TOKEN=$(keychain_get "REDDIT_REFRESH_TOKEN" "reddit-ads-mcp" 2>/dev/null)

if [ -z "$REDDIT_CLIENT_ID" ] || [ -z "$REDDIT_CLIENT_SECRET" ] || [ -z "$REDDIT_REFRESH_TOKEN" ]; then
    echo "[FATAL] Missing Reddit credentials in Keychain" >&2
    exit 1
fi

exec node "$(dirname "$0")/dist/index.js"
