#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/usagi-common.sh"

if [[ ! -x "$USAGI_BIN" ]]; then
  "$TETI_ROOT/scripts/usagi-build.sh"
fi

require_file "$TETI_GAME/main.lua" "Teti Usagi entry"
mkdir -p "$TETI_ROOT/dist/bundle"

out="$TETI_ROOT/dist/bundle/teti_pet_proto.usagi"

printf '[teti] exporting portable bundle: %s\n' "$out"
cd "$TETI_ROOT"
"$USAGI_BIN" export "$TETI_GAME" --target bundle -o "$out"

printf '[teti] bundle ready: %s\n' "$out"
