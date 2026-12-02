#!/usr/bin/env bash
set -euo pipefail

RTK_BIN="$(command -v rtk 2>/dev/null || true)"
for candidate in "${HOME}/.cargo/bin/rtk" "/opt/homebrew/bin/rtk" "/usr/local/bin/rtk"; do
  if [[ -z "$RTK_BIN" && -x "$candidate" ]]; then
    RTK_BIN="$candidate"
  fi
done

if [[ -z "$RTK_BIN" ]]; then
  exit 0
fi

exec "$RTK_BIN" hook copilot
