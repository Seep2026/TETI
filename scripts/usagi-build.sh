#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/usagi-common.sh"

print_context
require_file "$USAGI_SRC/Cargo.toml" "Usagi Cargo.toml"
require_tool cargo
require_tool rustc

flag="$(build_flag)"

printf '[teti] building Usagi from source...\n'
if [[ -n "$flag" ]]; then
  cargo build --manifest-path "$USAGI_SRC/Cargo.toml" "$flag"
else
  cargo build --manifest-path "$USAGI_SRC/Cargo.toml"
fi

require_file "$USAGI_BIN" "Usagi binary"
mkdir -p "$TETI_ROOT/.build/bin"
ln -sf "$USAGI_BIN" "$TETI_ROOT/.build/bin/usagi"

printf '[teti] ready: %s\n' "$USAGI_BIN"
printf '[teti] shim:  %s\n' "$TETI_ROOT/.build/bin/usagi"
