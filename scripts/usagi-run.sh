#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/usagi-common.sh"

if [[ ! -x "$USAGI_BIN" ]]; then
  "$TETI_ROOT/scripts/usagi-build.sh"
fi

require_file "$TETI_GAME/main.lua" "Teti Usagi entry"

printf '[teti] launching dev runtime...\n'
cd "$TETI_ROOT"
exec "$USAGI_BIN" dev "$TETI_GAME"
