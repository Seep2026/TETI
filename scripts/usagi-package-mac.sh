#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/usagi-common.sh"

if [[ "$TETI_BUILD_PROFILE" != "release" ]]; then
  printf '[teti] package uses release build; overriding TETI_BUILD_PROFILE=release\n'
  export TETI_BUILD_PROFILE=release
  USAGI_BIN="$USAGI_TARGET_DIR/release/usagi"
fi

if [[ ! -x "$USAGI_BIN" ]]; then
  "$TETI_ROOT/scripts/usagi-build.sh"
fi

require_file "$TETI_GAME/main.lua" "Teti Usagi entry"
mkdir -p "$TETI_ROOT/dist/mac"

out="$TETI_ROOT/dist/mac/teti_pet_proto-macos.zip"

printf '[teti] exporting macOS bundle: %s\n' "$out"
cd "$TETI_ROOT"
"$USAGI_BIN" export "$TETI_GAME" --target macos -o "$out"

printf '[teti] macOS package ready: %s\n' "$out"
